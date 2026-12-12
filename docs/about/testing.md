# Testing

Every behaviour in CobolCraft is covered by tests that were written before the code, run against real dependencies,
and together execute every line of production code. This page describes the rules, the tools that enforce them, and
where the project stands against them today. Counts are from [by-the-numbers.md](by-the-numbers.md).

## The rules

They come from the Spec-Driven Development amendment in the constitution
([`.specify/memory/constitution.md`](../../.specify/memory/constitution.md), section 4) and from the COBOL conventions
skill ([`.claude/skills/cobolcraft-cobol/SKILL.md`](../../.claude/skills/cobolcraft-cobol/SKILL.md)).

- **Test first.** Constitution 4.1: "All features MUST be developed test-first. Tests MUST be written before, or in the
  same increment as, the implementation they verify." The amendment itself does not require a failing run to be
  observed. The project's own convention is stricter. The skill says: "Red, then green, every time. Write the test
  task, build and run it, and see its new cases FAIL (or fail to link because the entry point doesn't exist yet) before
  writing the implementation task." Commits record the red run, for example "red 10/13, green 13/13" (`95fa1fbe`) or
  "red: test_feat_35_6_6 case 7" (`8bebf5cf`). Because agents in different worktrees share one git stash, the skill
  describes how to go red without `git stash`: save the production change as a patch, check out the old file, run the
  test, apply the patch.
- **No test doubles.** Tests use real sockets, the real GPU, a real window and real zlib. Constitution 4.1 makes
  introducing a double for an external dependency "an operator decision, never an agent's"; none has been introduced.
  Server tests drive the host with a real loopback client; client tests that download resource packs run against a real
  HTTP server started by the test (`tools/testsrv/testsrv.py`); client tests that need the window open one.
- **100% line coverage.** Constitution 4.2: "100% test coverage MUST be maintained for all production code." The only
  exclusions are generated code and test infrastructure.
- **Acceptance tests for every acceptance criterion.** Each acceptance criterion of a spec has an `acc_` test whose case
  names contain `acceptance US<n>-<scenario>` and Given/When/Then.
- **Contract tests on both sides of every seam.** Each interface between packages has `contract_` tests on the producing
  and the consuming side, against the shared contract.
- **No skip mechanisms.** Constitution 4.1: "A test that cannot run is a test that was never written. Skip mechanisms
  are forbidden." (See "Known gaps" below for where the repository does not meet this yet.)

## The kinds of tests

Test programs are named by kind. The package Makefiles only build files with these prefixes.

| Kind | Name | Count | What it shows |
|---|---|---:|---|
| Acceptance | `acc_<story>_<topic>` | 618 | A spec's acceptance criterion holds |
| Contract | `contract_<seam>_<side>` | 42 | One side of a package boundary matches the contract |
| Implementation | `test_<unit>` | 2,515 | A unit works; covers the code acceptance tests do not reach |

That is 3,175 test programs, holding 1,406,128 lines of test COBOL. Of the acceptance tests, 62 are **convergence**
tests in `tests/convergence/`: they run real client instances against one real core, frame by frame, either through the
single-player host or through the server program's loop on a loopback port (`tests/convergence/convharness.cob`). More
contract tests are generated at every run by `tools/gen/gen_contract.py` from the seam tables in `contract/cases/`.
Wire fixtures, the captured bytes of 233 packets in `contract/fixtures/wire/`, are what both sides of the protocol are
checked against.

A test program prints one line per case, `TEST <case> PASS` or `TEST <case> FAIL expected=<x> observed=<y>`, through the
test library (`tools/testlib/TESTLIB.cpy` for COBOL, `tools/testlib/testlib.h` for C). A `<test>.stdin` file is fed to the
program; a `<test>.expect` file turns it into one case that checks the exit status and error output (for fatal paths).

## The tools

| Command | What it does |
|---|---|
| `make test` | Builds and runs every package's tests, then the convergence tests; prints `passed N failed M` |
| `make coverage` | Runs the tests instrumented (`cobc --coverage`, `clang --coverage`), then `tools/coverage.py` prints `UNCOVERED <file>:<line>` for every production line never executed and fails if there is one |
| `make gate` | Lint, build, coverage with the convergence tests, and the tools package's tests |
| `make gate-<package>` | The same for one package |
| `make cover-changed SINCE=<ref>` | A branch's check of its own work: only the production lines changed since `<ref>` must be executed. Intermediate, never a gate |
| `make gate-tables` | The generated registry copybooks match the generator and the documents |
| `make gate-contract` | Wire fixtures parse, header and copybooks compile, contract probes |

`tools/runtests.py` is the runner (Python standard library only). It builds incrementally and in parallel (`JOBS`, default
every processor). With more than one job, each test program runs in its own sandbox: a copy-on-write copy of the
repository folders with its own `build/`, so tests can use fixed scratch names. A program with a failing case in the
parallel pass is run once more afterwards, alone in the repository root, and only that run counts, so that cases that
measure time are judged on a quiet machine.

Gates run at the default `FPFAST=1` build, the arithmetic overlay described in
[cobol-for-a-game.md](cobol-for-a-game.md).

## How many cases

Case counts come from running the tests. The recorded ones:

- **v0.2.2, 2026-11-28** (release notes; full gate at `f83d85d3`): every package plus convergence with coverage,
  144,622 cases passed, 0 failed, 0 uncovered lines; lint 0 failed; contract gate and tools tests passed.
- **Pull request #17, 2026-12-05** (its description; measured at `3aacb86a`): proto 1,787, core 42,375, server 167,
  client 94,469 passed, 0 failed; convergence 572 passed, 1 failed (`acc_f2us1_real_data`, which needs generated packs
  that were not on that machine); `make cover-changed` 148,142 passed, 0 failed, 0 uncovered changed lines.

## The cross-play test

`tools/tests/test_crossplay_vanilla_join.py` (CC-0217) is a regression test for the vanilla client joining a CobolCraft
server. It starts the real `build/bin/cobolcraft-server` on a standard world and connects over a real socket with a client
that sends exactly what the documents say the vanilla 26.3 client sends: handshake and login, configuration, the
known-packs echo, keep-alive replies, and the minimum play traffic. The console then gives the player every recipe, so
the full Recipe Book Add packet is sent. Every clientbound play packet of the join is read by a strict decoder written
from `docs/protocol/` (05a, 05b, 06) that must consume each packet exactly.

It was written after a real vanilla client disconnected with "Failed to decode packet
clientbound/minecraft:recipe_book_add": the server announced 1,709 recipe entries and sent 120. In the gate of pull
request #17 it ran and decoded 952 play packets. Three packet types have no decoder in it yet (Commands, Login, Set
Entity Data); the test lists them instead of checking them. See [cross-play.md](cross-play.md).

## Known gaps

These are recorded in the repository; this page states them as they are.

- **Coverage of the client.** The description of pull request #17 records that `make gate-client` lists 121 uncovered lines
  (108 in `client/src/sp-proc.cob`, 10 in `sp-host.cob`, 2 in `screens/connecting.cob`, 1 in `screenshot.cob`), the same
  lines it lists on `main` at `72ccdb8e`.
- **Tests that need the user's jar.** Tests that need the generated vanilla packs read them from `CC_GENERATED_DIR`.
  Without it, the real-data tests of the core pass without checking anything (the skill says to check the passed count),
  the cross-play test is skipped, and the convergence test `acc_f2us1_real_data` fails. No jar is committed, so a fresh
  clone cannot run these.
- **Look and feel.** What a frame looks like, and whether a fix feels right in play, is checked by the operator, not by a
  test. Tickets wait in the `unverified` status for that (52 at this writing).
