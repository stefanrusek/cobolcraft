# Writing a 3D game in COBOL

CobolCraft's game logic is GnuCOBOL 3.2: 541,885 lines of production COBOL in 1,139 source files, plus 31,507 lines of
copybooks ([by-the-numbers.md](by-the-numbers.md)). This page describes what that is like, from the project's own
conventions and the compiler problems found along the way. The working reference for agents is the
`cobolcraft-cobol` skill, [`.claude/skills/cobolcraft-cobol/SKILL.md`](../../.claude/skills/cobolcraft-cobol/SKILL.md);
most of what follows is taken from it.

## The build

- **Free format.** Every compile uses `-free -debug -std=default -fstatic-call` (`tools/package.mk`). Fixed format
  breaks past column 72, so the project never used it. Comments are `*>`.
- **`-fstatic-call`** is required: without it, a `CALL "X"` does not pull program X out of a package's `.a` archive.
  Calls to C use `CALL STATIC`.
- **Release builds** (`make build RELEASE=1`) swap `-debug` for `-O2` (operator decision, 2026-11-13). Gates and
  coverage stay on `-debug`, which checks subscripts and argument sizes at run time.
- **Program names are global.** Once the client linked the core, a client program named like a core program became a
  duplicate symbol at link time. The client's `WORLD-CHUNK-LOAD` was renamed `REPLICA-CHUNK-LOAD`.

## Fixed-size tables with declared capacities

There is no dynamic allocation in the game logic. Every table has a size fixed at compile time, named as a constant
(level-78 items) next to the table:

```cobol
 78 CORE-MAX-CONNS          VALUE 64.
 78 CORE-MAX-PLAYERS        VALUE 64.
 78 CORE-MAX-DIMS           VALUE 5.
 78 CORE-MAX-CHUNKS         VALUE 4096.
```

(`core/copy/CORESTATE.cpy`.) An `OCCURS` table cannot sit at level 01, so each one is wrapped in a group. When a table
grows, the `OCCURS` literal and every count that depends on it change together. The skill records one case where a row
inserted in the middle of a client model table, instead of at the end, broke 30 tests.

The core's state is a set of `EXTERNAL` records that every core program can see (see
[how-it-works.md](how-it-works.md)). An edit to `CORESTATE.cpy` recompiles all of the core, so agents batch new fields
into one edit.

## Small programs instead of paragraphs

COBOL programs can share one source file (one `PROGRAM-ID` each, closed by `END PROGRAM`). The project uses that heavily:
the production source holds 11,851 `PROGRAM-ID` paragraphs. Part of the reason is the 100% line-coverage gate: gcov
reports the `END PROGRAM` line of a program with trailing performed paragraphs as never executed. So the convention is to
keep logic inline, prefer several small programs to paragraphs, and put every failure branch on its own lines so that
coverage shows whether it ran. When a program must keep performed paragraphs, its main flow ends with `GO TO MAIN-EXIT`
and the last paragraph is `MAIN-EXIT. CONTINUE.`, so the run falls off the end and the line counts.

## Recursion

A COBOL program is not reentrant unless it is declared `IS RECURSIVE`. CobolCraft uses that in 25 source files, nearly
all of them readers of tree-shaped data: worldgen and feature JSON nodes, tags, shapes, the built-in registry writer
(`git grep -l 'IS RECURSIVE' -- '*.cob'`). Elsewhere, walks over nested data use an explicit stack in a fixed table; for
example `client/src/item-nbt.cob` skips NBT tags "with an explicit stack of 16 levels (no recursion)", and the recipe
book's matching search uses augmenting paths with an explicit stack.

## Compiler pitfalls found

These are recorded in the skill, each found by a failing test or a wrong value in play. Several produce wrong results
with no warning.

- **Nested subscripts with arithmetic inside an intrinsic's arguments** can be miscompiled:
  `FUNCTION MIN(C(R, F), MX(I(R, T) + 1) - C(R, T))` gives a wrong value, silently. Move the inner parts into fields first.
- **Reference modification by a subscripted item** is miscompiled in comparisons and `DISPLAY`:
  `IF CD-NAME(I)(1:CD-NAME-LENGTH(I)) = …` compares the length's digits. Move every offset and length that is a table
  element into a plain field first.
- **A table element with a literal index used as a subscript in a comparison**, `IF A(B(9)) = 1`, does not compile
  under `-debug`: the generated C has an empty argument, and the error comes from clang, not `cobc`.
- **Division inside an intrinsic is not truncated**: `FUNCTION MOD(R / 1681, 8)` takes the MOD of a fraction.
- **`COMPUTE x = a / 4 + b / 4`** truncates only the final result, and a division in a sum truncates toward zero, so the
  floor of a negative coordinate is wrong; use `DIVIDE … GIVING` or `FUNCTION INTEGER`.
- **64-bit literal arithmetic** overflows silently: `2 ** 64` is 0. Large constants go in `VALUE` clauses.
- **`IF … ELSE IF … END-IF`** with one `END-IF` leaves the outer `IF` open until the next period, so even a `GOBACK` after
  it belongs to the `ELSE`. Use `EVALUATE`.
- **`STRING … DELIMITED BY SPACE`** applies to every source before it that has no `DELIMITED` phrase of its own,
  literals included.
- **Numeric literals passed `BY REFERENCE`** arrive as binary items, so a `PIC 99` parameter reads garbage.
- **Comparing two `FLOAT-LONG` items is fuzzy** (relative tolerance 1e-7, so 29999985 equals 29999984); limits are
  compared as scaled 64-bit integers.
- **A LINKAGE item longer than the caller's argument** aborts at run time under `-debug`. Variable-size areas are passed as
  a one-byte `PIC X` and read through a `BASED` view.
- **`BINARY-LONG` is native byte order** (little-endian on arm64), unlike `PIC 9 BINARY`; network-order fields of a C
  struct are read as bytes.
- **No directory listing** in GnuCOBOL 3.2 (`C$LIST-DIRECTORY` is missing), so the C layer provides `cc_fs_list`.
- **A test that ends through C `exit` in the middle of a program** skews gcov's line counts for that program. Each fatal
  call sits in its own small check program.
- **Threads.** GnuCOBOL shares each program's storage and the runtime's call state across threads; a two-thread
  experiment aborted four runs of four. Concurrency is done with processes
  ([`docs/design/generation-worker.md`](../design/generation-worker.md)).

## Performance work

A `-debug` GnuCOBOL build calls its runtime library for many ordinary statements. The skill lists what does, checked by
reading the generated C (`cobc -C`): any `COMPUTE`, `DIVIDE` or `FUNCTION`; a literal moved to a binary item; a LINKAGE
item or table element used as a subscript; a `MOVE` between items of different types. Moves between items of one type,
`ADD`/`SUBTRACT` of plain items and table reads with plain subscripts compile to machine arithmetic. Hot code (the
mesher, the world block lookup) is written to stay on that side. 72 commit subjects start with `perf`
(`git log --oneline | grep -c '^[0-9a-f]* perf'`). Some of the changes:

- **The arithmetic overlay (FPFAST).** libcob computes every expression in multi-precision decimal and loads a float
  operand through a string of digits. `shim/src/cc_fpfast.c` takes those calls over at compile time (`-D` defines on the C
  that `cobc` generates) and does float arithmetic in IEEE double and binary-integer expressions in 64-bit integers,
  passing every other case back to libcob (commits `858d45e5`, `b5d118a9`; CC-0074). The COBOL source does not change;
  `FPFAST=0` builds it on libcob alone. When it was introduced, a few results changed at the last digit and were made
  explicit: armour absorption now rounds to thousandths ("10 damage at 20 armor is 2.000, not 1.999").
- **`SIN` and `COS` are slow** (about 90 µs a call, per the skill), so world generation remembers results that repeat.
- **Quadratic buffers.** Shifting a large buffer byte by byte after every partial read is quadratic; the protocol buffer
  keeps a read offset (`PB-POS`) instead.
- **Tables in place of arithmetic.** The mesher reads cull classes, corner positions and face light from tables instead
  of `COMPUTE` (commit `4735df91`). `WORLD-GET-BLOCK` reads the last chunk without a lookup; the commit records it as 23
  times faster and the mesher 33% cheaper (`0c7a6d6f`).
- **Caching baked meshes.** Keeping the baked mesh of every mob took the recorded frame cost of 70 mobs from 364 ms to
  11 ms (`d2d5a50b`).
- **Processes for parallel work.** World generation runs in worker processes, and single-player runs the world in a
  child server process. The v0.2.2 release notes record, on an M1 MacBook Air, load-in seconds below 50 frames per
  second of 67 to 79 in process and 1 to 2 with the child process.

The operator reports 60 frames per second on an M4 Pro with the default (vibrant) lighting mode.

## Where C was unavoidable

The C layer is 4,843 lines ([how-it-works.md](how-it-works.md) has the table). It exists where a C library cannot be
called cleanly from COBOL:

- **Callbacks**: GLFW's window and input callbacks.
- **Struct layouts and large APIs**: Vulkan (`cc_vk.c`, 1,932 lines, the largest file).
- **Return values COBOL cannot receive**: a C `double` return; hence `cc_f64.c`, whose functions pass operands and
  results by reference.
- **Missing arithmetic**: unsigned 64-bit wrap-around (`cc_u64.c`), which `COMPUTE` would do through decimals.
- **Process and socket plumbing**: `fork` and pipes, `posix_spawn`, polling.
- **The arithmetic overlay**, which adapts the runtime's own calls.

The libraries themselves (zlib for compression, OpenSSL for SHA-1, MD5 and TLS, GLFW, Vulkan) are called as they are.
Everything else, including PNG and ZIP parsing, JSON, SHA-256, NBT, the protocol, world generation, meshing, the UI and
every game rule, is COBOL.
