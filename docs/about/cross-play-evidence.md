# Cross-play evidence

This is the written record of the cross-play sessions of 2026-12-05 and 2026-12-06. They were observed in play by the
operator, and the logs were read by the coordinating agent on 2026-12-05 and 2026-12-06. No ticket or automated test
covers the direction "CobolCraft client joins a vanilla server"; this file is its record. The direction "vanilla client
joins a CobolCraft server" also has the regression test `tools/tests/test_crossplay_vanilla_join.py` (CC-0217; see
[testing.md](testing.md)). [cross-play.md](cross-play.md) explains how to repeat these sessions.

## Vanilla client joins a world hosted by the CobolCraft client

- **When:** 2026-12-05, about 20:50 local time.
- **Build:** `3aacb86a`, the head of branch `019-integration`, now in `main` (pull request #17) and the head for release
  v0.3.0.
- **What happened:** the operator opened a world in the CobolCraft client as player "Alice" and opened it to others
  (Open to Others on the pause menu). A vanilla Minecraft 26.3 client (Prism Launcher 12.0.0, Java 25.0.1) joined as
  BackTickMC, played, was teleported with `/tp`, and left normally. No disconnect report was written.
- **Before the fix:** earlier the same day, before CC-0217, the vanilla client disconnected while decoding the
  clientbound `recipe_book_add` packet ("readerIndex 2622 exceeds writerIndex 2622"). CC-0217 fixed the Recipe Book Add
  packet, which announced more entries than it held.

## CobolCraft client joins the vanilla dedicated server

- **When:** 2026-12-06, 07:41:52 to 07:45:21 local time.
- **Build:** the CobolCraft client, release build, same head (`3aacb86a`).
- **Server:** Mojang's official 26.3 dedicated server (`server.jar`, SHA-1
  `33680f5f2ac32864d6d7cf5e56a705fdb3e05f4c`) with `online-mode=false`, `white-list=false` and
  `enforce-secure-profile=false`.
- **Server log:** `Alice[/127.0.0.1:60819] logged in with entity id 395`, then `Alice lost connection: Disconnected`
  (the client closed the connection).
- **Also logged:** `Player Alice standing on air - force-sending blocks below`, 11 times during the session. The cause has
  not been investigated.

## Vanilla LAN worlds

A vanilla LAN world (a world opened to LAN by the vanilla client) answers a login with an Encryption Request whose
"Should authenticate" field is true, even when the vanilla client was launched offline. CobolCraft has no Microsoft
sign-in, so it cannot join such a world. At present the CobolCraft client waits until the server times it out, rather
than saying why.
