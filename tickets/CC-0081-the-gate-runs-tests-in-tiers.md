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
Test programs are split into three tiers by cost. Tier 1 is unit tests. Tier 2 is in-game tests on one dedicated server and one superflat world. Tier 3 is end-to-end tests that open or generate a real world, and convergence tests. The 100 % line coverage rule (constitution 4.2) stays, but only tier 1 and tier 2 runs count for it. Tier 3 runs on the normal, uninstrumented build and is pass or fail only. A test goes in the cheapest tier that can express it, the tier is detected from source, and the runner gets three fixes. Operator decisions of 2026-11-29 (D1, D2, D3, D7, D8).

## User Stories

### As a Contributor, I want each test in the cheapest tier that can express it
- Given a new test
- When I choose where it goes
- Then it is a unit test unless a unit test cannot express it, and then a tier 2 test unless that cannot either
- And every tier 2 and tier 3 test has a header line saying why it cannot be a cheaper test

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
- Then a call to a world-opening helper puts it in tier 3, a test data pack puts it in tier 2, and anything else puts it in tier 1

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
- FR-001: There are three tiers. Tier 1: unit tests, cheap. Tier 2: in-game tests, many tests in one dedicated server process on one superflat world. Tier 3: end-to-end tests, meaning tests that open or generate a real world and convergence tests. More tiers may be added between these later.
- FR-002: Tier 3 covers a test that calls any of these: `TEST-OPEN-WORLD`, `TEST-OPEN-WORLD-IN`, `PT-OPEN`, `PT-OPEN-IN`, `CORE-WORLD-OPEN` directly, or the single-player host (`SP-OPEN`, `CV-HOST-OPEN`). It also covers convergence tests.
- FR-003: The 100 % line coverage rule of constitution 4.2 is kept. Coverage counts tier 1 and tier 2 runs only.
- FR-004: Tier 3 programs run on the normal (uninstrumented) build. They report pass or fail. They never count for coverage.
- FR-005: Constitution Testing section and the `cobolcraft-cobol` skill say: a test goes in the cheapest tier that can express it.
- FR-006: Every tier 2 and tier 3 test carries a header line saying why it cannot be a cheaper test. Lint rejects one without it.
- FR-007: The tier of a test program is detected from source and needs no manual list: a call to a helper of FR-002 means tier 3, a test data pack means tier 2, everything else means tier 1.
- FR-008: A tier 1 program has a time budget. The gate enforces it. The value is not decided (see Open questions).
- FR-009: The runner stops a program that runs past its time limit and reports it as failed. Two programs ran 38 minutes without being stopped.
- FR-010: Concurrent runner calls with `--jobs` above 1 in the same build root must not delete each other's `build/sandbox`. A second call currently deletes it under the first.
- FR-011: A test program that runs zero cases must not pass silently. `acc_f2us1_real_data` currently reports passed 0, failed 0, exit 0 when `COBOLCRAFT_GENERATED` is not set.

## Open questions
- The time budget for a tier 1 program (FR-008) is not decided.
- The time limit after which the runner stops a hung program (FR-009) is not decided, and whether it differs per tier.
- Tier 2 does not exist until CC-0084 is done. Until then no program is tier 2, and a test that is neither a unit test nor a world test has no home.
- Coverage counts tier 1 and tier 2. It is not decided whether a line covered only by a tier 2 test needs a unit test as well (CC-0082 backfills lines uncovered by tier 1).
- How a program that runs zero cases is told apart from one that is skipped on purpose is not decided.

## Notes
- Measured 2026-11-28 and 2026-11-29. Linux container core run: 961 world-opening core programs took 15,676 s, the other 1,133 took 2,845 s. Mac gate: 86 minutes at JOBS=7 under load, 28,802 s summed over 2,958 programs. 133 world templates were generated.
- Operator, on why tier 3 never counts: "when they count they encourage agents to write needlessly expensive end-to-end tests".
- CC-0080 (world templates) lowers the cost of tier 3 but does not change the tiers.
