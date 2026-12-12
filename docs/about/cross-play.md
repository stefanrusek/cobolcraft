# Cross-play with vanilla Minecraft

CobolCraft speaks Minecraft Java Edition 26.3's own network protocol (protocol 777), written down in
[`docs/protocol/`](../protocol/README.md). So either half can be replaced by the vanilla game: a vanilla client can play
on a CobolCraft server, and the CobolCraft client can play on a vanilla server. Both directions were confirmed in play on
2026-12-05 and 2026-12-06; the observations are recorded in [cross-play-evidence.md](cross-play-evidence.md).

## What works

| Direction | Status |
|---|---|
| Vanilla 26.3 client joins a world hosted by the CobolCraft client (Open to Others) | Confirmed in play, 2026-12-05: joined, played, was teleported with `/tp`, left normally |
| Vanilla 26.3 client joins `cobolcraft-server` | Covered by the regression test `tools/tests/test_crossplay_vanilla_join.py` (CC-0217), a client that sends what the vanilla client sends; earlier, pull request #3 ("a vanilla 26.3 client can join and play a standard world") |
| CobolCraft client joins Mojang's dedicated server with `online-mode=false` | Confirmed in play, 2026-12-06: logged in, played, disconnected normally |
| CobolCraft client joins an online-mode server | Not possible: CobolCraft has no Microsoft sign-in |
| CobolCraft client joins a vanilla LAN world | Not possible: a vanilla LAN world asks the joining client to authenticate even when it was launched offline. CobolCraft waits until the server times it out, without saying why |

For a vanilla client to join, the CobolCraft world must be of the **standard** type (Minecraft 26.3 content, built from
your own jar; see [how-it-works.md](how-it-works.md)). A vanilla client cannot play the invented `cobolcraft` world type.

## Swapping one side as a triage tool

Because each half can be swapped for vanilla, a bug seen in play can be placed on one side:

- If a bug **goes away when you use the vanilla client** against the same CobolCraft server or world, it is a bug in the
  CobolCraft **client**.
- If a bug **goes away when you join a vanilla server** with the CobolCraft client, it is a bug in the CobolCraft
  **server** (the core).
- If it stays in both, look at the shared rule in the reference documents first.

The vanilla client is also strict: it disconnects with a decode error when a packet does not match the protocol. That is
how CC-0217 was found: the vanilla client failed to decode `recipe_book_add`, because the server announced 1,709 recipe
entries and sent 120.

## How to run the vanilla dedicated server test

You need your own copy of Minecraft Java Edition 26.3 and Java to run Mojang's server. CobolCraft ships no Mojang files.

1. Download Mojang's 26.3 dedicated server (`server.jar`) into an empty folder and start it once
   (`java -jar server.jar nogui`). It writes `eula.txt` and `server.properties` and stops. Accept the EULA in `eula.txt`.
2. In `server.properties` set:

   ```properties
   online-mode=false
   white-list=false
   enforce-secure-profile=false
   ```

   `online-mode=false` lets a client join without a Microsoft account. `enforce-secure-profile=false` lets a client join
   that has no signed chat profile.
3. Start the server again (`java -jar server.jar nogui`) and wait for it to say it is done loading.
4. Start the CobolCraft client with a game directory where you have built the generated packs (`cobolcraft-extract`, see
   [running.md](running.md)), as for a standard world. The recorded sessions did not try a join without them.

   ```sh
   build/bin/cobolcraft --name Alice --gamedir <your gamedir>
   ```

5. **Multiplayer**, add the server `localhost` (default port 25565), and join. The server log shows
   `Alice[/127.0.0.1:<port>] logged in with entity id <n>`.

## How to run the vanilla client test

1. Host a standard world: either open one in the CobolCraft client and use **Open to Others** on the pause menu (the screen
   shows the address and port), or run `cobolcraft-server` with `world-type=standard` and the generated packs in its
   directory.
2. Start the vanilla 26.3 client from your launcher, add that address as a server, and join. CobolCraft runs in offline
   mode only: it never sends an Encryption Request and gives each player the offline UUID for its name
   ([`docs/protocol/09-cobolcraft-profile.md`](../protocol/09-cobolcraft-profile.md) §1).

The automated version of this direction is `tools/tests/test_crossplay_vanilla_join.py` (see [testing.md](testing.md)). It
needs `build/bin/cobolcraft-server` and the generated packs in `CC_GENERATED_DIR`.
