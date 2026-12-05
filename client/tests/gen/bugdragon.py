#!/usr/bin/env python3
"""Expected values of acc_bugdragon_model and acc_bugdragon_death (CC-0157), written from the document text alone:
docs/protocol/34-entity-models-7-nether-end-bosses.md sections 1.1 (part pose), 1.2 (boxes), 1.5 (the generator of the death
rays), 8.3 (the parts of the ender dragon), 8.4 (setupAnim), 8.5 (the pose) and 8.6 (the death rays); the composition of
rotationXYZ is that of 12-client-rendering.md section 6.7 (Rx Ry Rz). Writes client/tests/BUGDRAGON.cpy.

Usage: python3 client/tests/gen/bugdragon.py > client/tests/BUGDRAGON.cpy
"""
import math

DEG = 0.017453292

# 8.3: part, parent, pivot, x rotation, boxes (origin, size, tex, mirrored), in the order of the table.
PARTS = []


def part(name, parent, pivot, xrot, boxes):
    PARTS.append({"name": name, "parent": parent, "pivot": list(pivot), "rot": [xrot, 0.0, 0.0], "boxes": boxes})


part("head", "root", (0, 20, -62), 0, [
    ((-6, -1, -24), (12, 5, 16), (176, 44), False),
    ((-8, -8, -10), (16, 16, 16), (112, 30), False),
    ((-5, -12, -4), (2, 4, 6), (0, 0), True),
    ((-5, -3, -22), (2, 2, 4), (112, 0), True),
    ((3, -12, -4), (2, 4, 6), (0, 0), True),
    ((3, -3, -22), (2, 2, 4), (112, 0), True)])
part("jaw", "head", (0, 4, -8), 0, [((-6, 0, -16), (12, 4, 16), (176, 65), False)])
SEGMENT = [((-5, -5, -5), (10, 10, 10), (192, 104), False), ((-1, -9, -3), (2, 4, 6), (48, 0), False)]
for i in range(5):
    part("neck%d" % i, "root", (0, 20, -12 - 10 * i), 0, SEGMENT)
for i in range(12):
    part("tail%d" % i, "root", (0, 10, 60 + 10 * i), 0, SEGMENT)
part("body", "root", (0, 20, 8), 0, [
    ((-12, -16, -16), (24, 24, 64), (0, 0), False),
    ((-1, -22, -10), (2, 6, 12), (220, 53), False),
    ((-1, -22, 10), (2, 6, 12), (220, 53), False),
    ((-1, -22, 30), (2, 6, 12), (220, 53), False)])
part("left_wing", "body", (12, -15, -6), 0, [
    ((0, -4, -4), (56, 8, 8), (112, 88), True), ((0, 0, 2), (56, 0, 56), (-56, 88), True)])
part("left_wing_tip", "left_wing", (56, 0, 0), 0, [
    ((0, -2, -2), (56, 4, 4), (112, 136), True), ((0, 0, 2), (56, 0, 56), (-56, 144), True)])


def legs(side, sign):
    part(side + "_front_leg", "body", (12 * sign, 0, -6), 1.3, [((-4, -4, -4), (8, 24, 8), (112, 104), False)])
    part(side + "_front_leg_tip", side + "_front_leg", (0, 20, -1), -0.5, [((-3, -1, -3), (6, 24, 6), (226, 138), False)])
    part(side + "_front_foot", side + "_front_leg_tip", (0, 23, 0), 0.75, [((-4, 0, -12), (8, 4, 16), (144, 104), False)])
    part(side + "_hind_leg", "body", (16 * sign, -4, 34), 1.0, [((-8, -4, -8), (16, 32, 16), (0, 0), False)])
    part(side + "_hind_leg_tip", side + "_hind_leg", (0, 32, -4), 0.5, [((-6, -2, 0), (12, 32, 12), (196, 0), False)])
    part(side + "_hind_foot", side + "_hind_leg_tip", (0, 31, 4), 0.75, [((-9, 0, -20), (18, 6, 24), (112, 0), False)])


legs("left", 1)
part("right_wing", "body", (-12, -15, -6), 0, [
    ((-56, -4, -4), (56, 8, 8), (112, 88), False), ((-56, 0, 2), (56, 0, 56), (-56, 88), False)])
part("right_wing_tip", "right_wing", (-56, 0, 0), 0, [
    ((-56, -2, -2), (56, 4, 4), (112, 136), False), ((-56, 0, 2), (56, 0, 56), (-56, 144), False)])
legs("right", -1)


def posed(flap):
    """8.4 with a flight history whose 64 samples are equal (every wrapped difference and every offset is 0)."""
    p = {q["name"]: {"parent": q["parent"], "pivot": list(q["pivot"]), "rot": list(q["rot"])} for q in PARTS}
    w = flap * 2 * math.pi
    p["jaw"]["rot"][0] = (math.sin(w) + 1) * 0.2
    s = math.sin(w - 1) + 1
    f = (s * s + 2 * s) * 0.05
    p["root"] = {"parent": None, "pivot": [0.0, (f - 2) * 16, -48.0], "rot": [f * 2 * DEG, 0.0, 0.0]}
    x, y, z = 0.0, 20.0, -12.0
    for i in range(5):
        n = p["neck%d" % i]
        n["rot"] = [math.cos(i * 0.45 + w) * 0.15, 0.0, 0.0]
        n["pivot"] = [x, y, z]
        x -= math.sin(n["rot"][1]) * math.cos(n["rot"][0]) * 10
        y += math.sin(n["rot"][0]) * 10
        z -= math.cos(n["rot"][1]) * math.cos(n["rot"][0]) * 10
    p["head"]["pivot"] = [x, y, z]
    p["head"]["rot"] = [0.0, 0.0, 0.0]
    p["body"]["rot"][2] = 0.0
    lw = p["left_wing"]["rot"]
    lw[0] = 0.125 - math.cos(w) * 0.2
    lw[1] = -0.25
    lw[2] = -(math.sin(w) + 0.125) * 0.8
    p["left_wing_tip"]["rot"][2] = (math.sin(w + 2) + 0.5) * 0.75
    p["right_wing"]["rot"] = [lw[0], -lw[1], -lw[2]]
    p["right_wing_tip"]["rot"][2] = -p["left_wing_tip"]["rot"][2]
    for side in ("left", "right"):
        p[side + "_hind_leg"]["rot"][0] = 1.0 + f * 0.1
        p[side + "_hind_leg_tip"]["rot"][0] = 0.5 + f * 0.1
        p[side + "_hind_foot"]["rot"][0] = 0.75 + f * 0.1
        p[side + "_front_leg"]["rot"][0] = 1.3 + f * 0.1
        p[side + "_front_leg_tip"]["rot"][0] = -0.5 - f * 0.1
        p[side + "_front_foot"]["rot"][0] = 0.75 + f * 0.1
    acc = 0.0
    x, y, z = 0.0, 10.0, 60.0
    for i in range(12):
        t = p["tail%d" % i]
        acc += math.sin(i * 0.45 + w) * 0.05
        t["rot"] = [acc, 180 * DEG, 0.0]
        t["pivot"] = [x, y, z]
        y += math.sin(t["rot"][0]) * 10
        z -= math.cos(t["rot"][1]) * math.cos(t["rot"][0]) * 10
        x -= math.sin(t["rot"][1]) * math.cos(t["rot"][0]) * 10
    return p


def rot_x(v, a):
    return (v[0], v[1] * math.cos(a) - v[2] * math.sin(a), v[1] * math.sin(a) + v[2] * math.cos(a))


def rot_y(v, a):
    return (v[0] * math.cos(a) + v[2] * math.sin(a), v[1], -v[0] * math.sin(a) + v[2] * math.cos(a))


def rot_z(v, a):
    return (v[0] * math.cos(a) - v[1] * math.sin(a), v[0] * math.sin(a) + v[1] * math.cos(a), v[2])


def to_entity(pose, name, v):
    """1.1 (a part: translate by its pivot, rotate X first, then Y, then Z) up to the root, then 8.5 with yaw(7) = 0 and
    y(5) = y(10): translate (0, 0, 1), scale (-1, -1, 1), translate (0, -1.501, 0), in blocks from the entity position."""
    while name is not None:
        q = pose[name]
        v = rot_z(rot_y(rot_x(v, q["rot"][0]), q["rot"][1]), q["rot"][2])
        v = (v[0] + q["pivot"][0], v[1] + q["pivot"][1], v[2] + q["pivot"][2])
        name = q["parent"]
    v = (v[0] / 16, v[1] / 16 - 1.501, v[2] / 16)
    return (-v[0], -v[1], v[2] + 1)


def faces(box):
    """1.2: the six faces in the order DOWN, UP, WEST, NORTH, EAST, SOUTH, each four (corner, u, v) with u and v in texels."""
    (x, y, z), (w, h, d), (u, v), mirror = box
    x0, x1, y0, y1, z0, z1 = x, x + w, y, y + h, z, z + d
    if mirror:
        x0, x1 = x1, x0
    c = {"A": (x0, y0, z0), "B": (x1, y0, z0), "C": (x1, y1, z0), "D": (x0, y1, z0),
         "E": (x0, y0, z1), "F": (x1, y0, z1), "G": (x1, y1, z1), "H": (x0, y1, z1)}
    table = [("FEAB", u + d, u + d + w, v, v + d), ("CDHG", u + d + w, u + d + 2 * w, v, v + d),
             ("AEHD", u, u + d, v + d, v + d + h), ("BADC", u + d, u + d + w, v + d, v + d + h),
             ("FBCG", u + d + w, u + 2 * d + w, v + d, v + d + h), ("EFGH", u + 2 * d + w, u + 2 * d + 2 * w, v + d, v + d + h)]
    out = []
    for corners, u_min, u_max, v_min, v_max in table:
        uv = [(u_max, v_min), (u_min, v_min), (u_min, v_max), (u_max, v_max)]
        out.append([(c[corners[k]], uv[k][0], uv[k][1]) for k in range(4)])
    return out


def cuboids(flap, only=None):
    pose = posed(flap)
    index = 0
    for q in PARTS:
        for n, box in enumerate(q["boxes"]):
            index += 1
            if only is not None and not q["name"].startswith(only):
                continue
            values = []
            for face in faces(box):
                for corner, u, v in face:
                    values += list(to_entity(pose, q["name"], corner)) + [u / 256, v / 256]
            yield index, "%s %d" % (q["name"], n + 1), values


class Random:
    """1.5: the 48-bit linear congruential generator."""

    def __init__(self, seed):
        self.state = (seed ^ 25214903917) & ((1 << 48) - 1)

    def next_float(self):
        self.state = (self.state * 25214903917 + 11) & ((1 << 48) - 1)
        return (self.state >> 24) * 5.9604645e-8


def mat_mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)] for i in range(3)]


def mat_xyz(a, b, c):
    """rotationXYZ(a, b, c) = Rx(a) Ry(b) Rz(c)."""
    rx = [[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]]
    ry = [[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]]
    rz = [[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]]
    return mat_mul(mat_mul(rx, ry), rz)


def rays(death_time):
    """8.6 inside the pose of 8.5 pass 3 (translate (0, -1, -2) inside the dragon's pose, yaw(7) = 0, y(5) = y(10)): the
    nine vertices of each ray as (x, y, z from the entity position, alpha, red, green, blue)."""
    p = death_time / 200
    g = min((p - 0.8) / 0.2, 1) if p > 0.8 else 0.0
    rng = Random(432)
    count = math.floor(((p + p * p) / 2) * 60)
    m = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
    out = []
    for _ in range(count):
        r = [rng.next_float() for _ in range(8)]
        q = mat_mul(mat_xyz(r[0] * 2 * math.pi, r[1] * 2 * math.pi, r[2] * 2 * math.pi),
                    mat_xyz(r[3] * 2 * math.pi, r[4] * 2 * math.pi, r[5] * 2 * math.pi + p * math.pi / 2))
        m = mat_mul(m, q)
        length = r[6] * 20 + 5 + g * 10
        width = r[7] * 2 + 1 + g * 2
        h = math.sqrt(3) / 2 * width
        o = (0.0, 0.0, 0.0)
        a = (-h, length, -0.5 * width)
        b = (h, length, -0.5 * width)
        c = (0.0, length, width)
        for v in (o, a, b, o, b, c, o, c, a):
            w = [sum(m[i][k] * v[k] for k in range(3)) for i in range(3)]
            w = (w[0], w[1] - 1 - 1.501, w[2] - 2)
            w = (-w[0], -w[1], w[2] + 1)
            if v is o:
                out.append(list(w) + [1 - g, 1.0, 1.0, 1.0])
            else:
                out.append(list(w) + [0.0, 1.0, 0.0, 1.0])
    return out


def main():
    entries = [(1, i, n, v) for i, n, v in cuboids(0.0)]
    entries += [(2, i, n, v) for i, n, v in cuboids(0.25, "left_wing")]
    entries += [(2, i, n, v) for i, n, v in cuboids(0.25, "right_wing")]
    print("*> Generated by client/tests/gen/bugdragon.py from the document text (34-7 sections 1.1, 1.2, 1.5, 8.3 to 8.6). Do not edit.")
    print("*> BX-ENTRY: the cuboids of the ender dragon in the order of the table of 8.3: set 1 at flapTime 0 (all 65), set 2 at")
    print("*> flapTime 0.25 (the eight cuboids of the wings); the number of the cuboid in that order; per face (DOWN, UP, WEST,")
    print("*> NORTH, EAST, SOUTH) four vertices (x y z in blocks from the entity position, u v as fractions of the image).")
    print(" 78 BX-COUNT VALUE %d." % len(entries))
    print(" 01 BX-NAME-DATA.")
    for s, i, n, v in entries:
        print('    05 FILLER PIC X(28) VALUE "%d%03d%s".' % (s, i, n))
    print(" 01 BX-NAME-TABLE REDEFINES BX-NAME-DATA.")
    print("    05 BX-ENTRY OCCURS %d TIMES." % len(entries))
    print("       10 BX-SET PIC 9.")
    print("       10 BX-CUBOID PIC 999.")
    print("       10 BX-NAME PIC X(24).")
    print(" 01 BX-VALUE-DATA.")
    for s, i, n, v in entries:
        for x in v:
            print("    05 FILLER FLOAT-LONG VALUE %.7f." % x)
    print(" 01 BX-VALUE-TABLE REDEFINES BX-VALUE-DATA.")
    print("    05 BX-E OCCURS %d TIMES." % len(entries))
    print("       10 BX-F OCCURS 6 TIMES.")
    print("          15 BX-P OCCURS 4 TIMES.")
    print("             20 BX-V FLOAT-LONG OCCURS 5 TIMES.")
    print("*> RY-SET: the death rays of 8.6 at dragonDeathTime 100 (22 rays), 180 (51) and 200 (60): per vertex x y z in blocks from")
    print("*> the entity position, alpha, red, green, blue.")
    sets = [(t, rays(t)) for t in (100, 180, 200)]
    print(" 01 RY-COUNT-DATA.")
    for t, r in sets:
        print("    05 FILLER BINARY-LONG VALUE %d." % t)
        print("    05 FILLER BINARY-LONG VALUE %d." % len(r))
    print(" 01 RY-COUNT-TABLE REDEFINES RY-COUNT-DATA.")
    print("    05 RY-SET OCCURS 3 TIMES.")
    print("       10 RY-TIME BINARY-LONG.")
    print("       10 RY-VERTICES BINARY-LONG.")
    print(" 01 RY-VALUE-DATA.")
    for t, r in sets:
        for v in r:
            for x in v:
                print("    05 FILLER FLOAT-LONG VALUE %.7f." % x)
        for _ in range((540 - len(r)) * 7):
            print("    05 FILLER FLOAT-LONG VALUE 0.")
    print(" 01 RY-VALUE-TABLE REDEFINES RY-VALUE-DATA.")
    print("    05 RY-S OCCURS 3 TIMES.")
    print("       10 RY-VERTEX OCCURS 540 TIMES.")
    print("          15 RY-V FLOAT-LONG OCCURS 7 TIMES.")


if __name__ == "__main__":
    main()
