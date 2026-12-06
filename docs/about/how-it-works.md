# How CobolCraft works

CobolCraft is a game client and a game server for Minecraft Java Edition 26.3 (network protocol 777, world data
version 5023), written in GnuCOBOL 3.2. A thin C layer connects the COBOL to the operating system: the window,
Vulkan, sockets, zlib, TLS and processes. This page describes how the pieces fit together. The counts quoted here are
from [by-the-numbers.md](by-the-numbers.md).

## Packages

The repository is a set of packages. Each one has its own `Makefile`, builds its own library, and has its own tests
in `<package>/tests/`. The top-level `Makefile` lists which package links against which:

| Package | What it is | Links against |
|---|---|---|
| `shim` | The C layer: `libccshim.a`, and the shaders in `shim/shaders/` | (system libraries) |
| `formats` | File-format readers: JSON, PNG, ZIP, CRC-32, SHA-256, regular expressions, directories | `shim` |
| `proto` | The network protocol codec: framing, compression, packet fields, NBT | `shim` |
| `content` | Registries and game data: blocks, items, entities, tags, shapes, recipes, worldgen data loading | `shim`, `proto`, `formats` |
| `extract` | `cobolcraft-extract`, which builds the vanilla data and resource packs from the user's own jar | `shim`, `proto`, `formats`, `content` |
| `core` | The game itself: world, chunks, generation, light, entities, mobs, combat, crafting, commands, saving | `shim`, `proto`, `formats`, `content` |
| `server` | `cobolcraft-server`: the core plus a TCP host and a console | all of the above |
| `client` | `cobolcraft`: the window, input, screens, the replica of the world, meshing and rendering | all of the above |
| `contract` | Shared interface definitions: the C header, the shared COBOL copybooks, and captured wire fixtures | |
| `tools` | Test runner, coverage gate, lint, bootstrap, generators and test libraries (Python and COBOL) | |

`core` is by far the largest package (389,212 production lines), then `client` (142,739).

Shared record layouts live only in `contract/copy/*.cpy` (for example `PROTO.cpy` for protocol buffers and
`CCSHIM.cpy` for the C layer's calls). A package never redefines them. Interfaces between packages are fixed in
`specs/<feature>/contracts/` before the code on either side is written, and each side has `contract_` tests against
them (see [testing.md](testing.md)).

## Client and server

The client and the server speak Minecraft's own protocol to each other, as described in
[`docs/protocol/`](../protocol/README.md). The server owns the world; the client keeps a replica of the chunks and
entities it was sent, draws it, and sends the player's input back. Because both sides follow the same documents,
either side can be swapped for the vanilla game. That is what [cross-play.md](cross-play.md) is about.

**Single-player** runs the world in a second process. The client starts `cobolcraft-server --hosted` from its own
directory and joins it over the loopback interface, so the world's ticks run on another processor core while the client
draws frames. If the server program is missing, the client says so and runs the world inside its own process instead
(`CC_SP_PROCESS=0` selects that on purpose). The design and its reasons are in
[`docs/design/singleplayer-process.md`](../design/singleplayer-process.md). **Open to Others** on the pause menu lets
other players, including vanilla clients, join that world over the network.

**World generation** of the standard world type also runs in separate processes: the game process forks worker
processes and talks to them over pipes; the game loop only sends requests and installs finished chunks. A thread was
tried first and rejected. GnuCOBOL shares each program's WORKING-STORAGE, the EXTERNAL records and the runtime's call
state between all threads of a process; in the experiment recorded in
[`docs/design/generation-worker.md`](../design/generation-worker.md), four of four two-thread runs aborted. A process
gives each worker its own copy of that state.

## State in COBOL: EXTERNAL records and fixed tables

COBOL has no heap objects in the usual sense, so state is laid out in advance.

- **Core state** is a set of `EXTERNAL` records in `core/copy/CORESTATE.cpy` (9 of them). Every core program that copies
  the book sees the same storage, so the records act as the core's global state, one world per process. Capacities are
  named constants: 64 connections, 64 players, 5 dimensions, 4,096 loaded chunks, 36 inventory slots per player, and so
  on. Per-row mob state lives in `core/copy/WCSTATE.cpy`.
- **Client state** is one `CLIENT-STATE` record (`client/copy/CLSTATE.cpy`) passed by reference to every client program.
  Because it is not EXTERNAL, two clients can share one process, which the tests use.
- **Buffers** of variable size are passed as a one-byte `PIC X` item and read through a `BASED` view
  (`proto/src/buffer.cob`), because a LINKAGE item longer than the caller's argument aborts under `-debug`.

[cobol-for-a-game.md](cobol-for-a-game.md) says more about what this is like to work with.

## The C layer

`shim/` is 16 C files, 4,843 lines. The constitution (Principle I) allows C only where calling a C library from COBOL
"cannot be expressed cleanly" (callbacks, struct layouts, variadic functions) and requires it to hold no game or
protocol logic. COBOL calls C libraries directly where it can (`CALL STATIC`).

| File | Lines | What it adapts |
|---|---:|---|
| `cc_vk.c` | 1,932 | Vulkan: device, swapchain, buffers, textures, pipelines, render passes, screenshots |
| `cc_fpfast.c` | 1,354 | The arithmetic overlay that replaces libcob's decimal arithmetic with machine numbers (see below) |
| `cc_wk.c` | 376 | Child processes and pipes (generation workers, the single-player server) |
| `cc_net.c` | 213 | Sockets and polling |
| `cc_f64.c` | 175 | IEEE double functions by reference (COBOL cannot receive a C `double` return value), the set 10 §16 names |
| `cc_win.c` | 128 | The GLFW window and input callbacks |
| `cc_tls.c` | 126 | HTTPS for resource pack downloads (OpenSSL 3) |
| others | 539 | Files, PNG writing, zlib, console, `open`, 64-bit unsigned helpers, fatal exit |

The calls and their edge behaviour are specified in `specs/001-cobolcraft-complete/contracts/shim-abi.md`.

`cc_fpfast.c` is the one part of the C layer that is not a library binding. GnuCOBOL 3.2 compiles every arithmetic
expression to calls into libcob's multi-precision decimal routines, loading a float through a string of digits. With
`FPFAST=1` (the default, set in `tools/package.mk`) the C that `cobc` generates is compiled with `-D` defines that send
those calls to `ccfp_*` functions instead: arithmetic on `FLOAT-LONG` and `FLOAT-SHORT` fields is done in IEEE double, and
expressions of binary integers in 64-bit integers; every other case is passed back to libcob. The COBOL source is the
same either way. The file's header states that it adapts calls only and holds no game logic (CC-0074).

## Rendering and lighting

The client builds meshes for chunk sections and entities in COBOL and hands vertex data to the C layer, which uploads it
and records Vulkan draws. On macOS, Vulkan runs over Metal through MoltenVK. There are 10 shaders (568 lines of GLSL):
the world, an HDR world variant, depth, UI, full-screen passes and the block-breaking overlay.

The **light values** of the world (block light and sky light, propagation and update order) come from the light engine
of [`docs/protocol/32-light-engine.md`](../protocol/32-light-engine.md) (CC-0068). How those values are turned into
pixels is the **lighting mode**, an option (`lightingMode` in `options.txt`, the first button of the options screen):

- **beta**: flat lighting, one brightness per face, no smooth lighting or ambient occlusion, with light levels and a night
  modelled on Minecraft Beta (CC-0069).
- **vanilla**: lighting as [`docs/protocol/12-client-rendering.md`](../protocol/12-client-rendering.md) §1 describes it:
  directional face brightness, smooth lighting with ambient occlusion, and the 16 by 16 light map (CC-0067).
- **vibrant** (the default since CC-0216): the project's own take on the look of Mojang's Vibrant Visuals. It is the one
  part of the game not built from a clean-room document: the operator asked for it to be based on the model's
  recollection of that look (CC-0071, FR-001). It adds sun and moon shadows, tone by the sun's elevation, bloom, light
  in the air and water reflections, on a renderer with several passes (HDR scene target, shadow cascades, bloom, mirror
  pass; CC-0070). The design values are in `client/copy/CLVIBRANT.cpy`.

`--light-shots <folder>` writes one picture per mode of the same view, so the three can be compared (see
[running.md](running.md)).

## World types and data from your own jar

A world has one **world type** for its whole life ([`docs/design/world-types.md`](../design/world-types.md)):

- **standard** is Minecraft 26.3 content: registries, blocks, items, mobs, recipes, loot, tags and world generation. That
  data is not in the repository. `cobolcraft-extract --jar <minecraft-26.3-client.jar> --game-dir <gamedir>` reads your own
  copy of the client jar, checks its SHA-256, and writes a vanilla data pack and resource pack to `<gamedir>/generated/`
  ([`docs/protocol/22-extraction-tool.md`](../protocol/22-extraction-tool.md)). The engines that use that data (world
  generation, mobs, redstone, the light engine and the rest) are COBOL written from the reference documents.
- **cobolcraft** is a small invented content set (`cobolcraft:` namespace) described in
  [`docs/design/standin-content.md`](../design/standin-content.md). It needs no jar and is what the game shows without
  one.

Gameplay rules (health, hunger, damage, movement, commands and so on) are shared by both types; the type selects the
content only. No jar and no generated file is ever committed.

The save format is the vanilla one ([`docs/protocol/07-nbt-and-anvil.md`](../protocol/07-nbt-and-anvil.md) §9 and §10):
a single-player world folder can be copied to a server directory as `world/` and served, and back.

## What is not there

- **Sound.** [`docs/protocol/59-sounds-and-music-1-data-engine-and-music.md`](../protocol/59-sounds-and-music-1-data-engine-and-music.md)
  records that the jar holds no audio files and no `sounds.json`; the launcher supplies them from a separate asset
  folder. CobolCraft plays no sound.
- **Microsoft sign-in.** CobolCraft cannot join online-mode servers (see [cross-play.md](cross-play.md)).
- **Platforms.** It is built and tested on macOS on Apple silicon only.
