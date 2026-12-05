"""Cross-play regression test (CC-0217): a vanilla-shaped 26.3 client joins the dedicated server over real sockets.

The client sends exactly what docs/protocol says the vanilla client sends (02 handshake and login, 03 configuration,
05c "Minimum required serverbound traffic"): Intention with protocol 777 and intent 2, Hello with the name and the
offline UUID, Login Acknowledged, brand "vanilla" and Client Information, the known-packs echo, Keep Alive and Pong
replies, Finish Configuration, Accept Teleportation, Chunk Batch Received, Player Loaded and Client Tick End. Once in
play the console gives the player every recipe, so the full Recipe Book Add (05b 0x4B) is sent.

Every clientbound play packet of the join is then read by a strict decoder written from docs/protocol (05a, 05b, 06),
which must consume each packet exactly. Packets without a decoder here (Login 0x32, Commands 0x10, Set Entity Data
0x65 and any id not in DECODERS) are listed by the test, not checked.

Needs build/bin/cobolcraft-server (make build) and the generated vanilla packs (CC_GENERATED_DIR, as the core's
real-data tests); without the packs the test is skipped.
"""
import hashlib
import os
import shutil
import socket
import struct
import subprocess
import tempfile
import time
import unittest
import zlib

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SERVER = os.path.join(REPO, "build", "bin", "cobolcraft-server")
GENERATED = os.environ.get("CC_GENERATED_DIR", "/tmp/cc-test/generated")
NAME = "Vanilla26"


def varint(n):
    n &= 0xFFFFFFFF
    out = b""
    while True:
        b = n & 0x7F
        n >>= 7
        if n:
            out += bytes([b | 0x80])
        else:
            return out + bytes([b])


def string(s):
    s = s.encode()
    return varint(len(s)) + s


def read_varint(b, p):
    v = shift = 0
    while True:
        c = b[p]
        p += 1
        v |= (c & 0x7F) << shift
        shift += 7
        if not c & 0x80:
            return v, p


class Reader:
    """Strict reader: any read past the end raises, so a short packet fails."""

    def __init__(self, b):
        self.b = b
        self.p = 0

    def raw(self, n):
        if self.p + n > len(self.b):
            raise ValueError("read of %d bytes at %d passes the end (%d)" % (n, self.p, len(self.b)))
        self.p += n
        return self.b[self.p - n:self.p]

    def u8(self):
        return self.raw(1)[0]

    def varint(self, limit=5):
        v = shift = 0
        for _ in range(limit):
            c = self.u8()
            v |= (c & 0x7F) << shift
            shift += 7
            if not c & 0x80:
                return v
        raise ValueError("VarInt longer than %d bytes" % limit)

    def varlong(self):
        return self.varint(10)

    def string(self):
        return self.raw(self.varint()).decode()

    def boolean(self):
        v = self.u8()
        if v > 1:
            raise ValueError("Boolean byte %d" % v)
        return v

    def fixed(self, fmt):
        return struct.unpack(">" + fmt, self.raw(struct.calcsize(">" + fmt)))

    def nbt(self, tag):
        # 07 network NBT payloads.
        if tag in (1, 2, 3, 4, 5, 6):
            self.raw({1: 1, 2: 2, 3: 4, 4: 8, 5: 4, 6: 8}[tag])
        elif tag == 7:
            self.raw(self.fixed("i")[0])
        elif tag == 8:
            self.raw(self.fixed("H")[0])
        elif tag == 9:
            element = self.u8()
            for _ in range(self.fixed("i")[0]):
                self.nbt(element)
        elif tag == 10:
            while True:
                element = self.u8()
                if element == 0:
                    break
                self.raw(self.fixed("H")[0])
                self.nbt(element)
        elif tag == 11:
            self.raw(4 * self.fixed("i")[0])
        elif tag == 12:
            self.raw(8 * self.fixed("i")[0])
        else:
            raise ValueError("NBT tag type %d" % tag)

    def holder_set(self):
        # 00 §10.3.
        selector = self.varint()
        if selector == 0:
            self.string()
        else:
            for _ in range(selector - 1):
                self.varint()

    def component_patch(self):
        added, removed = self.varint(), self.varint()
        if added or removed:
            raise NotImplementedError("DataComponentPatch with %d added, %d removed" % (added, removed))

    def item_stack(self):
        # 00 §12.1, optional form.
        if self.varint() > 0:
            self.varint()
            self.component_patch()

    def slot_display(self):
        # 05b SlotDisplay.
        kind = self.varint()
        if kind in (0, 1):
            return
        if kind == 2:
            self.slot_display()
        elif kind == 3:
            self.slot_display()
            self.varint()
        elif kind == 4:
            self.varint()
        elif kind == 5:
            self.varint()
            self.varint()
            self.component_patch()
        elif kind == 6:
            self.holder_set()
        elif kind in (7, 9):
            self.slot_display()
            self.slot_display()
        elif kind == 8:
            self.slot_display()
            self.slot_display()
            if self.varint() == 0:
                self.string()
                self.nbt(self.u8())
                self.boolean()
        elif kind == 10:
            for _ in range(self.varint()):
                self.slot_display()
        else:
            raise ValueError("SlotDisplay type %d" % kind)

    def light_data(self):
        # 06 §7.
        masks = [int.from_bytes(self.raw(self.varint()), "little") for _ in range(4)]
        if masks[0] & masks[2] or masks[1] & masks[3]:
            raise ValueError("a light index is in a mask and its empty mask")
        for mask in masks[:2]:
            count = self.varint()
            if count != bin(mask).count("1"):
                raise ValueError("%d light arrays for %d mask bits" % (count, bin(mask).count("1")))
            for _ in range(count):
                if self.varint() != 2048:
                    raise ValueError("a light array is not 2048 bytes")
                self.raw(2048)

    def lp_vec3(self):
        # 00 §4.6.
        first = self.u8()
        if first:
            self.raw(5)
            if first & 4:
                self.varint()


def recipe_book_add(r):
    # 05b 0x4B, RecipeDisplayEntry, RecipeDisplay.
    count = r.varint()
    for _ in range(count):
        r.varint()
        kind = r.varint()
        if kind in (0, 1):
            if kind == 1:
                r.varint()
                r.varint()
            for _ in range(r.varint()):
                r.slot_display()
            slots = 2
        elif kind == 2:
            slots = 4
        elif kind == 3:
            slots = 3
        elif kind == 4:
            slots = 5
        else:
            raise ValueError("RecipeDisplay type %d" % kind)
        for _ in range(slots):
            r.slot_display()
        if kind == 2:
            r.varint()
            r.fixed("f")
        r.varint()
        r.varint()
        if r.boolean():
            for _ in range(r.varint()):
                r.holder_set()
        r.u8()
    r.boolean()
    return count


def update_recipes(r):
    # 05b 0x88, RecipePropertySet, SelectableRecipeEntry.
    for _ in range(r.varint()):
        r.string()
        for _ in range(r.varint()):
            r.varint()
    for _ in range(r.varint()):
        r.holder_set()
        r.slot_display()


def set_time(r):
    r.fixed("q")
    for _ in range(r.varint()):
        r.varint()
        r.varlong()
        r.fixed("ff")


def player_info_update(r):
    # 05a 0x47.
    actions = r.u8()
    for _ in range(r.varint()):
        r.raw(16)
        if actions & 1:
            r.string()
            properties = r.varint()
            if properties > 16:
                raise ValueError("%d profile properties" % properties)
            for _ in range(properties):
                r.string()
                r.string()
                if r.boolean():
                    r.string()
        if actions & 2 and r.boolean():
            raise NotImplementedError("chat session data")
        if actions & 4:
            r.varint()
        if actions & 8:
            r.boolean()
        if actions & 16:
            r.varint()
        if actions & 32 and r.boolean():
            r.nbt(r.u8())
        if actions & 64:
            r.varint()
        if actions & 128:
            r.boolean()


def container_set_content(r):
    r.varint()
    r.varint()
    for _ in range(r.varint()):
        r.item_stack()
    r.item_stack()


def set_equipment(r):
    r.varint()
    while True:
        slot = r.u8()
        r.item_stack()
        if not slot & 0x80:
            break


def move_entity_pos(r):
    r.varint()
    steps = r.varint() >> 1
    if steps == 0:
        r.fixed("hhh")
    for _ in range(steps):
        r.varint()
        r.fixed("hhh")


def move_entity_pos_rot(r):
    move_entity_pos(r)
    r.raw(2)


def chunk_with_light(r):
    # 06 §2, §3, §7.
    r.fixed("ii")
    for _ in range(r.varint()):
        if r.varint() not in (1, 4, 5):
            raise ValueError("a heightmap type the server does not send")
        for _ in range(r.varint()):
            r.fixed("q")
    sections = r.varint()
    if sections > 2097152:
        raise ValueError("section buffer over 2 MiB")
    r.raw(sections)
    for _ in range(r.varint()):
        r.u8()
        r.fixed("h")
        r.varint()
        tag = r.u8()
        if tag:
            r.nbt(tag)
    r.light_data()


def section_blocks_update(r):
    r.fixed("q")
    for _ in range(r.varint()):
        r.varlong()


DECODERS = {
    0x01: lambda r: (r.varint(), r.raw(16), r.varint(), r.fixed("ddd"), r.lp_vec3(), r.raw(3), r.varint()),
    0x08: lambda r: (r.fixed("q"), r.varint()),
    0x0B: lambda r: r.varint(),
    0x0C: lambda r: None,
    0x12: container_set_content,
    0x22: lambda r: r.fixed("ib"),
    0x27: lambda r: (r.u8(), r.fixed("f")),
    0x2D: lambda r: r.fixed("q"),
    0x2E: chunk_with_light,
    0x31: lambda r: (r.varint(), r.varint(), r.light_data()),
    0x36: move_entity_pos,
    0x37: move_entity_pos_rot,
    0x39: lambda r: (r.varint(), r.boolean(), r.raw(2)),
    0x41: lambda r: (r.u8(), r.fixed("ff")),
    0x47: player_info_update,
    0x49: lambda r: (r.varint(), r.fixed("dddddd"), r.fixed("ff"), r.fixed("i")),
    0x4B: recipe_book_add,
    0x4D: lambda r: [r.boolean() for _ in range(8)],
    0x4E: lambda r: [r.varint() for _ in range(r.varint())],
    0x55: lambda r: (r.varint(), r.raw(1)),
    0x56: section_blocks_update,
    0x60: lambda r: (r.varint(), r.varint()),
    0x63: lambda r: (r.string(), r.fixed("q"), r.fixed("ff")),
    0x68: set_equipment,
    0x6B: lambda r: r.varint(),
    0x73: set_time,
    0x80: lambda r: (r.varint(), r.fixed("dddddd"), r.fixed("ff"), r.fixed("i"), r.boolean()),
    0x88: update_recipes,
}


class Connection:
    def __init__(self, port):
        self.sock = socket.create_connection(("127.0.0.1", port), timeout=60)
        self.threshold = -1
        self.buffer = b""

    def send(self, packet_id, body=b""):
        data = varint(packet_id) + body
        if self.threshold >= 0:
            data = varint(len(data)) + zlib.compress(data) if len(data) >= self.threshold else varint(0) + data
        self.sock.sendall(varint(len(data)) + data)

    def receive(self):
        while True:
            try:
                length, p = read_varint(self.buffer, 0)
                if len(self.buffer) - p >= length:
                    data = self.buffer[p:p + length]
                    self.buffer = self.buffer[p + length:]
                    if self.threshold >= 0:
                        size, q = read_varint(data, 0)
                        data = zlib.decompress(data[q:]) if size else data[q:]
                    packet_id, q = read_varint(data, 0)
                    return packet_id, data[q:]
            except IndexError:
                pass
            chunk = self.sock.recv(65536)
            if not chunk:
                raise EOFError("the server closed the connection")
            self.buffer += chunk


@unittest.skipUnless(os.path.exists(os.path.join(GENERATED, "vanilla-data", "pack.mcmeta")),
                     "no generated vanilla packs (CC_GENERATED_DIR)")
@unittest.skipUnless(os.path.exists(SERVER), "no build/bin/cobolcraft-server (make build)")
class VanillaJoin(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp(prefix="cobolcraft-crossplay-")
        self.addCleanup(shutil.rmtree, self.dir, True)
        probe = socket.socket()
        probe.bind(("127.0.0.1", 0))
        self.port = probe.getsockname()[1]
        probe.close()
        with open(os.path.join(self.dir, "cobolcraft-server.conf"), "w") as conf:
            conf.write("port=%d\nworld-type=standard\ngenerated-dir=%s\n" % (self.port, GENERATED))
        self.log = open(os.path.join(self.dir, "server.log"), "w+")
        self.server = subprocess.Popen([SERVER], cwd=self.dir, stdin=subprocess.PIPE, stdout=self.log,
                                       stderr=subprocess.STDOUT)
        self.addCleanup(self.stop_server)
        deadline = time.time() + 120
        while time.time() < deadline and "Ready:" not in self.server_log():
            time.sleep(0.2)
        self.assertIn("Ready:", self.server_log())

    def server_log(self):
        self.log.flush()
        with open(self.log.name) as f:
            return f.read()

    def stop_server(self):
        if self.server.poll() is None:
            try:
                self.server.stdin.write(b"stop\n")
                self.server.stdin.flush()
                self.server.wait(60)
            except (BrokenPipeError, subprocess.TimeoutExpired):
                self.server.kill()
                self.server.wait()
        self.server.stdin.close()
        self.log.close()

    def console(self, line):
        self.server.stdin.write(line.encode() + b"\n")
        self.server.stdin.flush()

    def join(self):
        """The vanilla-shaped join; returns the play packets received (id, body) and the phase reached."""
        c = Connection(self.port)
        offline = hashlib.md5(("OfflinePlayer:" + NAME).encode()).digest()
        c.send(0x00, varint(777) + string("127.0.0.1") + struct.pack(">H", self.port) + varint(2))
        c.send(0x00, string(NAME) + offline)
        phase = "login"
        play = []
        given_at = None
        loaded = False
        deadline = time.time() + 90
        while time.time() < deadline:
            if given_at is not None and time.time() > given_at + 8:
                break
            packet_id, body = c.receive()
            if phase == "login":
                if packet_id == 0x03:
                    c.threshold = read_varint(body, 0)[0]
                elif packet_id == 0x02:
                    c.send(0x03)
                    phase = "configuration"
                    c.send(0x02, string("minecraft:brand") + string("vanilla"))
                    c.send(0x00, string("en_us") + bytes([12]) + varint(0) + b"\x01" + bytes([0x7F]) + varint(1)
                           + b"\x00\x01" + varint(0))
                else:
                    self.fail("login packet 0x%02X: %r" % (packet_id, body[:200]))
            elif phase == "configuration":
                if packet_id == 0x0F:
                    c.send(0x07, body)
                elif packet_id == 0x04:
                    c.send(0x04, body)
                elif packet_id == 0x05:
                    c.send(0x05, body)
                elif packet_id == 0x03:
                    c.send(0x03)
                    phase = "play"
                elif packet_id == 0x02:
                    self.fail("configuration Disconnect: %r" % body[:200])
            else:
                play.append((packet_id, body))
                if packet_id == 0x2D:
                    c.send(0x1C, body)
                elif packet_id == 0x3E:
                    c.send(0x2D, body)
                elif packet_id == 0x20:
                    self.fail("play Disconnect: %r" % body[:200])
                elif packet_id == 0x49:
                    r = Reader(body)
                    teleport = r.varint()
                    x, y, z = r.fixed("ddd")
                    r.fixed("ddd")
                    yaw, pitch = r.fixed("ff")
                    c.send(0x00, varint(teleport) + struct.pack(">dddff", x, y, z, yaw, pitch))
                elif packet_id == 0x0B:
                    c.send(0x0B, struct.pack(">f", 9.0))
                    if not loaded:
                        c.send(0x2C)
                        loaded = True
                        self.console("recipe give %s *" % NAME)
                        given_at = time.time()
                    c.send(0x0D)
        c.sock.close()
        return phase, play

    def test_vanilla_shaped_join_reaches_play_and_every_packet_decodes(self):
        phase, play = self.join()
        self.assertEqual(phase, "play")
        self.assertIn(0x49, [p for p, _ in play], "no Player Position")
        failures = []
        unchecked = set()
        book_sizes = []
        for packet_id, body in play:
            decoder = DECODERS.get(packet_id)
            if decoder is None:
                unchecked.add(packet_id)
                continue
            r = Reader(body)
            try:
                result = decoder(r)
                if r.p != len(body):
                    raise ValueError("%d of %d bytes left over" % (len(body) - r.p, len(body)))
            except NotImplementedError:
                unchecked.add(packet_id)
                continue
            except ValueError as error:
                failures.append("0x%02X: %s" % (packet_id, error))
                continue
            if packet_id == 0x4B:
                book_sizes.append(result)
        print("crossplay: %d play packets, not decoded here: %s" % (
            len(play), " ".join("0x%02X" % p for p in sorted(unchecked))))
        self.assertEqual(failures, [])
        self.assertTrue(book_sizes and max(book_sizes) > 1000, "no full Recipe Book Add: %r" % book_sizes)
        self.assertIn("%s joined" % NAME, self.server_log())


if __name__ == "__main__":
    unittest.main()
