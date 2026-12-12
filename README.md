# CobolCraft

CobolCraft is a game client and game server compatible with Minecraft Java Edition 26.3, written in COBOL.

It speaks Minecraft 26.3's network protocol, so a vanilla client can join a CobolCraft world and the CobolCraft client
can join a vanilla server. It has a Vulkan renderer with three lighting modes. The game logic is GnuCOBOL 3.2; a thin C
layer handles the window, Vulkan, sockets, zlib and similar, and holds no game logic.

CobolCraft is an independent, unofficial project. It is not affiliated with or endorsed by Mojang Studios or Microsoft.
It ships no Mojang code or assets: to play Minecraft content you need your own copy of the Minecraft 26.3 client jar,
from which CobolCraft builds its data on your machine.

![A village at sunrise, with light shafts through the trees, in the vibrant lighting mode](docs/about/images/village-sunrise.jpg)

| | |
|---|---|
| ![A village farm with the sky reflected in its water channel](docs/about/images/farm-reflection.jpg) | ![The sun setting over snowy peaks](docs/about/images/mountain-sunset.jpg) |
| ![Light shafts over a frozen lake in a snowy forest](docs/about/images/frozen-lake-light-shafts.jpg) | ![An autumn forest reflected in a lake, seen from a boat](docs/about/images/boat-autumn-lake.jpg) |
| ![Sunlight through the trees onto lilacs in a forest clearing](docs/about/images/forest-clearing-lilacs.jpg) | ![An activated End portal in a stronghold](docs/about/images/end-portal.jpg) |

![The Ender Dragon circling the End's towers, with a caged end crystal](docs/about/images/end-dragon-crystal.jpg)

All screenshots are from the CobolCraft client, taken in play: the autumn lake on 2026-12-03 during play-testing,
the forest clearing on 2026-12-09 with a play-test build after v0.3.0, the others on 2026-12-07 with the v0.3.0
release build.

## What is unusual about it

**The language.** 541,885 lines of production COBOL in 1,139 source files, plus 31,507 lines of copybooks, run a 3D
game: world generation, chunk meshing, lighting, mobs, redstone, combat, crafting, the protocol and the user interface.
The C layer is 16 files and 4,843 lines. [What writing a game in COBOL is like](docs/about/cobol-for-a-game.md).

**The process.** The game's behaviour comes from a clean-room reverse-engineering process. A reader agent studies the
shipped game jar and writes only prose, tables and data schemas. A separate reviewer agent checks that text for copied
code and for gaps, and sends it back until it is clean. Implementers work from those documents alone and never see the
jar. Everything is written test-first, with no test doubles (real sockets, GPU, window and zlib), behind a 100%
line-coverage gate. The reference documents are 172 files and 133,790 lines in [`docs/protocol/`](docs/protocol/README.md).
[How the clean-room process works](docs/about/clean-room-process.md).

CobolCraft was built in about one month (first commit 2026-11-04) with Claude Code. The operator directed the work and
play-tested it; agents wrote the documents, the tests and the code under those rules.

## What works

The operator puts it at about 75% of Minecraft 26.3, focused on the core game and progression:

- start a world, mine, craft, smelt, trade with villagers;
- survival and creative, health and hunger, combat, mobs and their behaviour;
- world generation of the overworld, the Nether and the End, with structures;
- the Nether, the ender dragon, end cities;
- redstone, block entities, commands;
- single-player, opening a world to others, and a dedicated server;
- the vanilla save format, resource packs, and three lighting modes (beta, vanilla and vibrant). Vibrant is the default;
  the operator reports 60 frames per second on an M4 Pro.

**Cross-play** was confirmed in play on 2026-12-05 and 2026-12-06: an unmodified vanilla 26.3 client joined a world
hosted by CobolCraft, and CobolCraft joined a vanilla dedicated server running with `online-mode=false`.
[Cross-play](docs/about/cross-play.md).

## What is missing

- **Sound.** The game jar contains no audio files; the launcher downloads them separately. CobolCraft plays no sound.
- **Microsoft sign-in.** CobolCraft cannot join online-mode servers or vanilla LAN worlds.
- **The rest of the game.** Open work is tracked as tickets in [`tickets/`](tickets/) (see the
  [view](tickets/views/cobolcraft-view.md)).
- **Other platforms.** macOS on Apple silicon (arm64) only, for now.

## Quick start

### From a release

Download the macOS arm64 archive from the [releases](https://github.com/stefanrusek/cobolcraft/releases) page, then:

```sh
brew install gnucobol glfw vulkan-loader molten-vk openssl@3 gmp
./cobolcraft --name YourName --gamedir <folder>
```

Keep `cobolcraft-server` next to `cobolcraft`: single-player runs the world in it. See `README.txt` in the archive.

### From source

Install the Xcode command line tools and [Homebrew](https://brew.sh), then:

```sh
xcode-select --install
brew install gnucobol glfw molten-vk vulkan-loader vulkan-headers glslang openssl@3 pkg-config
make bootstrap   # checks the prerequisites, creates build/, compiles the shaders
make             # builds build/bin/cobolcraft and build/bin/cobolcraft-server
make test        # runs the tests
```

### Minecraft content from your own jar

Without a jar the game runs its own small invented content set (the "cobolcraft" world type). For Minecraft 26.3 content
(the "standard" world type), point the extraction tool at your own client jar:

```sh
build/bin/cobolcraft-extract --jar <minecraft-26.3-client.jar> --game-dir <gamedir>
build/bin/cobolcraft --name YourName --gamedir <gamedir>
```

It writes a data pack and a resource pack to `<gamedir>/generated/`. Nothing from the jar is ever committed to this
repository.

### Running a server

```sh
mkdir -p ~/cobolcraft-server && cd ~/cobolcraft-server
<repo>/build/bin/cobolcraft-server
```

It writes `cobolcraft-server.conf` with defaults on first start and keeps its world in `./world/`.
[Server configuration and console commands](docs/about/running.md#running-the-server).

## Documentation

| Document | What it covers |
|---|---|
| [How it works](docs/about/how-it-works.md) | Packages, client and server, single-player, the C layer, rendering and lighting, data from your jar |
| [The clean-room process](docs/about/clean-room-process.md) | Reader, reviewer and implementer roles; contamination; examples from the history |
| [Writing a game in COBOL](docs/about/cobol-for-a-game.md) | Fixed tables, small programs, compiler pitfalls, performance work, where C was needed |
| [Testing](docs/about/testing.md) | Test-first, no doubles, the coverage gate, the runner, the cross-play test |
| [By the numbers](docs/about/by-the-numbers.md) | Line, file, test, ticket and commit counts, each with the command that measures it |
| [Cross-play](docs/about/cross-play.md) | Vanilla client and server interop, its limits, and swapping sides to triage bugs |
| [Building, running and testing](docs/about/running.md) | Every command, server configuration and console, client options and controls, writing tests |
| [Protocol and behaviour reference](docs/protocol/README.md) | The clean-room documents implementers work from |
| [Design documents](docs/design/README.md) | What CobolCraft decides for itself |
| [Constitution](.specify/memory/constitution.md) | The project's principles and development rules |
