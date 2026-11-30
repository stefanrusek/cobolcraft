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
  branch:
  pr:
---

# CC-0081: The gate runs tests in tiers and only the cheap tiers count for coverage

## Summary
Test programs are split into three tiers by cost. Tier 1 is unit tests. Tier 2 is in-game tests on one dedicated server and one superflat world. Tier 3 is end-to-end tests that generate a spawn area (a real world open) or need the client, and convergence tests. The 100 % line coverage rule (constitution 4.2) stays, but only tier 1 and tier 2 runs count for it. Tier 3 runs on the normal, uninstrumented build and is pass or fail only. A test goes in the cheapest tier that can express it, the tier is detected from source, and the runner gets three fixes. Tests of world generation are tier 1 unit tests on a generator-only fixture. Operator decisions of 2026-11-29 (D1, D2, D3, D7, D8) and 2026-11-30.

## User Stories

### As a Contributor, I want each test in the cheapest tier that can express it
- Given a new test
- When I choose where it goes
- Then it is a unit test unless a unit test cannot express it, and then a tier 2 test unless that cannot either
- And every tier 2 and tier 3 test has a header line saying why it cannot be a cheaper test

### As a Contributor, I want to test world generation without opening a world
- Given a test of terrain, structures or biomes for a seed
- When I write it
- Then I use the generator-only fixture: no world folder, no open, no save
- And the fixture sets the generator up for the seed and generates the chunks the test names
- And the test is a tier 1 unit test and counts for coverage

### As a Contributor, I want lint to reject a tier 2 or tier 3 test with no reason
- Given a tier 2 or tier 3 test with no header line that says why it cannot be a cheaper test
- When lint runs
- Then lint fails and names the test

### As a Contributor, I want coverage to come from the cheap tiers only
- Given the full gate
- When it measures coverage
- Then only tier 1 and tier 2 runs count toward the 100 % line rule
- And tier 3 programs run on the normal build, report pass or fail, and add nothing to coverage

### As a Contributor, I want the runner to find a program's tier from its source
- Given a test program
- When the runner or lint reads its source
- Then generating a spawn area or needing the client puts it in tier 3, a test data pack puts it in tier 2, and anything else puts it in tier 1

### As a Contributor, I want a hung test program stopped
- Given a test program that does not finish
- When it runs longer than its time budget
- Then the runner stops it and reports it as failed
- And a tier 1 program that exceeds its time budget fails the gate

### As a Contributor, I want two runner calls in one build root not to break each other
- Given a runner call with more than one job in a build root
- When a second call starts in the same build root
- Then the first call keeps its `build/sandbox`

### As a Contributor, I want a program that runs no cases not to pass
- Given a test program that reports passed 0 and failed 0
- When the runner sees the result
- Then the program does not pass silently
- And `acc_f2us1_real_data` run without `COBOLCRAFT_GENERATED` is the known example

## Functional Requirements
- FR-001: There are three tiers. Tier 1: unit tests, cheap. Tier 2: in-game tests, many tests in one dedicated server process on one superflat world. Tier 3: end-to-end tests, meaning tests that generate a spawn area or need the client, and convergence tests. World generation is not tier 3 by nature. The expensive part of a world test is the spawn area that a normal world open generates (spawn search plus the chunks around it), not generation as such. More tiers may be added between these later.
- FR-002: A test is tier 3 only if it generates a spawn area or needs the client. Generating a spawn area means a real world open without the stand-in: a call to `TEST-OPEN-WORLD`, `TEST-OPEN-WORLD-IN`, `PT-OPEN`, `PT-OPEN-IN`, or `CORE-WORLD-OPEN` directly, in a program that does not interpose `WORLDSIM-NEW-WORLD-SPAWN`, or the single-player host (`SP-OPEN`, `CV-HOST-OPEN`). Needing the client means a convergence test. The rule stays mechanical: it is detectable from source.
- FR-002a: A program that opens a world with the stand-in `core/tests/NOSPAWN.cpy` (a test-owned replacement of `WORLDSIM-NEW-WORLD-SPAWN`, so the open generates no chunk) is not tier 3 for that reason. It generates only the chunks it asks for.
- FR-002b: There is a generator-only test fixture: no world folder, no open, no save. It sets the generator up for a seed and generates the named chunks for the test. Tests of world generation (terrain, structures, biomes for a seed) are written on it. They are tier 1 unit tests and count for coverage.
- FR-003: The 100 % line coverage rule of constitution 4.2 is kept. Coverage counts tier 1 and tier 2 runs only.
- FR-004: Tier 3 programs run on the normal (uninstrumented) build. They report pass or fail. They never count for coverage.
- FR-005: Constitution Testing section and the `cobolcraft-cobol` skill say: a test goes in the cheapest tier that can express it.
- FR-006: Every tier 2 and tier 3 test carries a header line saying why it cannot be a cheaper test. Lint rejects one without it.
- FR-007: The tier of a test program is detected from source and needs no manual list: a spawn-area open or a convergence test (FR-002) means tier 3, a test data pack means tier 2, everything else means tier 1.
- FR-008: A tier 1 program has a time budget. The gate enforces it. The value is not decided (see Open questions).
- FR-009: The runner stops a program that runs past its time limit and reports it as failed. Two programs ran 38 minutes without being stopped.
- FR-010: Concurrent runner calls with `--jobs` above 1 in the same build root must not delete each other's `build/sandbox`. A second call currently deletes it under the first.
- FR-011: A test program that runs zero cases must not pass silently. `acc_f2us1_real_data` currently reports passed 0, failed 0, exit 0 when `COBOLCRAFT_GENERATED` is not set.

## Open questions
- The time budget for a tier 1 program (FR-008) is not decided.
- The time limit after which the runner stops a hung program (FR-009) is not decided, and whether it differs per tier.
- Tier 2 does not exist until CC-0084 is done. Until then no program is tier 2, and a test that is neither a unit test nor a spawn-area test has no home.
- The build and start-up cost of the unit tier is not solved by tiers alone. Each test is its own compiled and linked program (see Notes). How to lower it is not decided.
- How a program that runs zero cases is told apart from one that is skipped on purpose is not decided.

## Notes
- Measured 2026-11-28 and 2026-11-29. Linux container core run: 961 world-opening core programs took 15,676 s, the other 1,133 took 2,845 s. Mac gate: 86 minutes at JOBS=7 under load, 28,802 s summed over 2,958 programs. 133 world templates were generated.
- Operator, on why tier 3 never counts: "when they count they encourage agents to write needlessly expensive end-to-end tests".
- Evidence for rule 1 of the narrowing: 183 core tests already `COPY core/tests/NOSPAWN.cpy`. 133 of them finish in under 10 s in the Linux container, mean 23 s. The slow ones are slow by the number of chunks they request (`test_cmd_locate_gen` 521 s).
- Measured context: in the container's gate-core run about 750 s of 5,280 s was building. Each test is its own compiled and linked program, about 2,900 in all. Core's 1,133 non-world programs average 2.5 s each, slowest 44 s. The cause is not yet measured. Start-up table loading is suspected.
- Operator's remark: the unit tier's own build and start-up cost is not solved by tiers alone.
- A line covered only by a tier 2 test needs no unit test. Tier 2 counts for coverage (decided 2026-11-30).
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
- About 114 programs generate a standard spawn area (`PT-OPEN`, or `"standard"` without the stand-in); with convergence they are tier 3.
- Limits of the measurement: 46 unit cases fail in this container (missing inputs such as the Faithful pack, a writable-folder check as
  root), and the window and Vulkan shim code does not run here, so part of the shim and client gap is the container's, not the suite's.
