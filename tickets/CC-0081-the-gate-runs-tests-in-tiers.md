---
spile: ticket
id: CC-0081
type: feature
status: ready
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-29
relations:
  depends_on: []
  relates_to: [CC-0080]
  supersedes: []
implementation:
  branch: claude/gate-performance-optimization-6gg3ms
  pr:
---

# CC-0081: The gate runs tests in four tiers and only the cheap tiers count for coverage

## Summary
Test programs are split into four tiers by cost. Tier 1 is unit tests that open no world. Tier 2 is in-game tests on one dedicated server and one superflat world. Tier 3 is cheap-world tests: a program that opens a world but generates no standard spawn area. Tier 4 is expensive end-to-end tests: a program that generates a standard spawn area, the single-player host, or a convergence test with the client. A save-and-reopen test on a world with no standard spawn area is tier 3, because the tier follows the world's cost only. The 100 % line coverage rule (constitution 4.2) stays and is enforced over tiers 1 to 3 from the start. The transition is a shrinking baseline: the lines tiers 1 to 3 leave uncovered at the switch are recorded in a committed file, the check fails only on uncovered lines not in it, and the file can only shrink. Tier 4 runs on the normal, uninstrumented build and is pass or fail only. A test goes in the cheapest tier that can express it, the tier is detected from source, tier 1 and tier 3 programs have a time budget, and the runner gets fixes for hung programs, zero-case programs and shared sandboxes. Tests of world generation are tier 1 unit tests on a generator-only fixture. Existing programs get one standard header line per mechanical class in bulk. Programs that print one PASS line when the exported data pack is missing become explicit skips. Operator decisions of 2026-11-29 (D1, D2, D3, D7, D8) and 2026-11-30.

## User Stories

### As a Contributor, I want each test in the cheapest tier that can express it
- Given a new test
- When I choose where it goes
- Then it is a unit test unless a unit test cannot express it, then a tier 2 test, then a tier 3 test, and a tier 4 test only if none of those can
- And every tier 2, tier 3 and tier 4 test has a header line saying why it cannot be a cheaper tier

### As a Contributor, I want to test world generation without opening a world
- Given a test of terrain, structures or biomes for a seed
- When I write it
- Then I use the generator-only fixture: no world folder, no open, no save
- And the fixture sets the generator up for the seed and generates the chunks the test names
- And the test is a tier 1 unit test and counts for coverage

### As a Contributor, I want lint to reject a test above tier 1 with no reason
- Given a tier 2, tier 3 or tier 4 test with no header line that says why it cannot be a cheaper tier
- When lint runs
- Then lint fails and names the test

### As a Contributor, I want coverage to come from the cheap tiers only
- Given the full gate
- When it measures coverage
- Then tier 1, tier 2 and tier 3 runs count toward the 100 % line rule
- And tier 4 programs run on the normal build, report pass or fail, and add nothing to coverage

### As a Contributor, I want the coverage rule to hold from the switch through a shrinking baseline
- Given the lines that tiers 1 to 3 leave uncovered at the switch, recorded in a committed baseline file
- When the gate's coverage check runs
- Then it fails only on an uncovered line that is not in the baseline
- And an entry may be removed and never added, and a baseline that grew versus the merge base is rejected
- And an entry whose line is now covered or gone must be removed, and the check says so
- And the gate report prints the baseline's line count

### As a Contributor, I want the runner to find a program's tier from its source
- Given a test program
- When the runner or lint reads its source
- Then a standard spawn-area open, the single-player host or a convergence test puts it in tier 4
- And a save-and-reopen test on a world with no standard spawn area is tier 3
- And a world open with no standard spawn area puts it in tier 3, a test data pack puts it in tier 2, and anything else puts it in tier 1

### As a Contributor, I want to see which tier 3 programs could become tier 2 tests
- Given tier 3 programs
- When I run the runner or read its report
- Then every tier 3 program is flagged as a candidate for conversion to tier 2 (CC-0085)
- And the runner or report can list the candidates

### As a Contributor, I want a tier 1 or tier 3 program kept within a time budget
- Given a tier 1 or tier 3 program
- When it runs on the reference Mac
- Then it finishes within 30 s, enforced with a margin so a loaded machine does not fail the gate
- And a program over budget must get cheaper, or be justified and moved to tier 4

### As a Contributor, I want a hung test program stopped
- Given a test program that does not finish
- When a tier 1 or tier 3 program runs for 5 minutes, or a tier 2 or tier 4 program runs for 30 minutes
- Then the runner stops it and counts it as failed
- And the report says it was stopped for time

### As a Contributor, I want two runner calls in one build root not to break each other
- Given a runner call with more than one job in a build root
- When a second call starts in the same build root
- Then the first call keeps its `build/sandbox`

### As a Contributor, I want a program that runs no cases not to pass
- Given a test program that reports passed 0 and failed 0
- When the runner sees the result
- Then the program fails unless it printed an explicit skip line with a reason through the test library
- And the runner lists every skip with its reason in the summary
- And in a gate run any skip fails the gate
- And every program that prints one PASS line when the exported data pack is missing (about 61 found on the Mac, more by source grep) becomes an explicit skip, listed in the summary, failing a gate run
- And `acc_f2us1_real_data` run without `COBOLCRAFT_GENERATED` is a known example

### As a Contributor, I want to know where a unit program's time goes
- Given the unit tier
- When the measuring task runs
- Then it reports where a typical unit program's time goes (process start, content table loading, the assertions) and what the test build costs on the Mac
- And the fix is a separate ticket minted with those numbers
- And nothing is changed on a guess

## Functional Requirements
- FR-001: There are four tiers. Tier 1, unit: opens no world, counts for coverage, budget 30 s per program. Tier 2, in-game: test blocks on one dedicated server and one superflat world (CC-0084, does not exist yet), counts for coverage. Tier 3, cheap-world: a program that opens a world but generates no standard spawn area, counts for coverage, same 30 s budget. Tier 4, expensive end-to-end: generates a standard-world spawn area, the single-player host, convergence with the client; normal (uninstrumented) build, pass or fail, never counts for coverage.
- FR-002: A program is tier 4 if it generates a standard spawn area, uses the single-player host, or is a convergence test. A save-and-reopen test on a world with no standard spawn area is tier 3. Generating a standard spawn area means a call to `TEST-OPEN-WORLD`, `TEST-OPEN-WORLD-IN`, `PT-OPEN`, `PT-OPEN-IN`, or `CORE-WORLD-OPEN` directly with world type standard, in a program that does not interpose `WORLDSIM-NEW-WORLD-SPAWN`, or the single-player host (`SP-OPEN`, `CV-HOST-OPEN`). The rule stays mechanical: it is detectable from source.
- FR-002a: A program that opens a world and generates no standard spawn area is tier 3. That covers superflat, the fast `cobolcraft` world type, the stand-in `core/tests/NOSPAWN.cpy` (a test-owned replacement of `WORLDSIM-NEW-WORLD-SPAWN`, so the open generates no chunk), and the predecessor pattern of the generator-only fixture. It generates only the chunks it asks for.
- FR-002b: There is a generator-only test fixture: no world folder, no open, no save. It sets the generator up for a seed and generates the named chunks for the test. Tests of world generation (terrain, structures, biomes for a seed) are written on it. They are tier 1 unit tests and count for coverage.
- FR-003: The 100 % line coverage rule of constitution 4.2 is kept and is enforced over tiers 1 to 3 from the start. It is not suspended. The measured gap is about 5,900 lines (see Notes). The transition is the shrinking baseline: a committed file of the lines uncovered at the switch, the check fails only on lines not in it, an entry may be removed and never added, a stale entry must be removed, and the gate report prints its line count. CC-0082 empties it.
- FR-004: Tier 4 programs run on the normal (uninstrumented) build. They report pass or fail. They never count for coverage.
- FR-005: Constitution Testing section and the `cobolcraft-cobol` skill say: a test goes in the cheapest tier that can express it.
- FR-006: Every tier 2, tier 3 and tier 4 program carries a header line saying why it cannot be a cheaper tier. Lint rejects one without it. Existing programs get one standard line per mechanical class, added by a script in bulk, worded as a standard, unreviewed reason. Lint accepts it, and the runner or lint can count the programs still carrying one. CC-0082 deletes the test, moves it down, or replaces the line with a real reason.
- FR-007: The tier of a test program is detected from source and needs no manual list.
- FR-007a: Every tier 3 program is flagged as a candidate for conversion to tier 2 as soon as tier 2 is possible (CC-0085). The runner or report can list the candidates.
- FR-008: A tier 1 or tier 3 program has a time budget of 30 s, measured on the reference Mac (M4 Pro, quiet). The gate enforces it with a margin so a loaded machine does not fail the gate. The spec proposes the margin value. A program over budget must get cheaper, or be justified and moved to tier 4.
- FR-009: The runner stops a tier 1 or tier 3 program at 5 minutes and a tier 2 or tier 4 program at 30 minutes. A stopped program counts as failed and the report says it was stopped for time. Two programs ran 38 minutes without being stopped.
- FR-010: Concurrent runner calls with `--jobs` above 1 in the same build root must not delete each other's `build/sandbox`. A second call currently deletes it under the first.
- FR-011: A test program that runs zero cases fails unless it printed an explicit skip line with a reason through the test library. The runner lists every skip with its reason in the summary. In a gate run any skip fails the gate. The programs that print one PASS line and stop when the data pack (`vanilla-data/pack.mcmeta` under `CC_GENERATED_DIR` / `COBOLCRAFT_GENERATED`) is missing become explicit skips; the shared places are the check in the tests and `core/tests/PORTALTEST.cpy`. Constitution 4.1 forbids skip mechanisms, so today's silent passes are a standing violation. A committed stand-in data pack is out of scope and an operator decision. `acc_f2us1_real_data` currently reports passed 0, failed 0, exit 0 when `COBOLCRAFT_GENERATED` is not set.
- FR-012: One measuring task inside this ticket profiles where a typical unit program's time goes (process start, content table loading, the assertions) and what the test build costs on the Mac. The fix is a separate ticket minted with the numbers. Candidates for it: several tests linked into one program, tables loaded once and shared, a lower debug level for tests. Nothing is changed on a guess.

## Open questions
- Tier 2 does not exist until CC-0084 is done. Until then no program is tier 2, and a test that is neither a unit test nor a world test has no home.

## Notes
- Measured 2026-11-28 and 2026-11-29. Linux container core run: 961 world-opening core programs took 15,676 s, the other 1,133 took 2,845 s. Mac gate: 86 minutes at JOBS=7 under load, 28,802 s summed over 2,958 programs. 133 world templates were generated.
- Operator, on why tier 3 never counts: "when they count they encourage agents to write needlessly expensive end-to-end tests".
- Evidence for rule 1 of the narrowing: 183 core tests already `COPY core/tests/NOSPAWN.cpy`. 133 of them finish in under 10 s in the Linux container, mean 23 s. The slow ones are slow by the number of chunks they request (`test_cmd_locate_gen` 521 s).
- Measured context: in the container's gate-core run about 750 s of 5,280 s was building. Each test is its own compiled and linked program, about 2,900 in all. Core's 1,133 non-world programs average 2.5 s each, slowest 44 s. The cause is not yet measured. Start-up table loading is suspected.
- Operator's remark: the unit tier's own build and start-up cost is not solved by tiers alone.
- A line covered only by a tier 2 test needs no unit test. Tier 2 counts for coverage (decided 2026-11-30).
- Measured context for tier numbers: in the measurement below, "programs that open no world" are tier 1, the 871 programs that open a world without a standard spawn area are tier 3, and the about 114 programs that generate a standard spawn area are tier 4.
- CC-0080 (world templates) lowers the cost of tier 3 but does not change the tiers.

### Coverage gap measurement (2026-11-30, Linux container, gcc coverage build, 2 CPUs, 4 jobs)

- Programs that open no world at all (1,888 of 2,865; all packages): 68,141 production lines uncovered in 419 files, 66,492 of them in core
  (core: 211,357 executable lines, 69.1 % covered). Largest: `cmds-*.cob` (about 10,000), `be-31-*.cob`, features, structures, redstone,
  portals. Wall 2,480 s from a clean build, of which the tests sum to 4,793 s (about 1,200 s at 4 jobs); the rest is building.
- Adding the world-opening programs that generate no standard spawn area (871: the `NOSPAWN.cpy` users and those on the fast world type or
  superflat): 5,863 lines uncovered (core 4,515, shim 984 of which `cc_vk.c` 754, client 263, server 82, extract 10, formats 7, content 2).
  Largest in core: `portal-39*.cob` (about 1,050), `redstone-live*.cob` (about 900), `brush-use.cob` 372, `raid-io.cob` 256, `portals.cob`
  203, `end-gateway.cob` 124. These 871 programs sum to 9,476 s; 31 of them take 60 s or more and sum to 5,225 s (`test_cmd_locate_gen`
  801 s, `test_struct_jigsaw_real` 491 s, `test_cmd_locate_equiv` 324 s, `test_struct_tpl_real` 290 s).
- About 114 programs generate a standard spawn area (`PT-OPEN`, or `"standard"` without the stand-in); with convergence they are tier 4.
- Limits of the measurement: 46 unit cases fail in this container (missing inputs such as the Faithful pack, a writable-folder check as
  root), and the window and Vulkan shim code does not run here, so part of the shim and client gap is the container's, not the suite's.
