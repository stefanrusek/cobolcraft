# Feature Specification: Test tiers

**Feature Branch**: `claude/gate-performance-optimization-6gg3ms`

**Created**: 2026-11-30

**Status**: Draft, awaiting operator approval

**Ticket**: CC-0081

**Input**: CC-0081, with the operator decisions of 2026-11-30: four tiers; a 30 s budget for tier 1 and tier 3
programs; stop times for hung programs; a program that runs zero cases fails unless it prints a skip line with a
reason; the 100 % coverage rule enforced over tiers 1 to 3 from the start; a measuring task for the unit tier's build
and start-up cost; the runner fault with shared sandboxes fixed. Revised with these operator decisions of 2026-11-30:
the coverage transition is a shrinking baseline; existing programs get one standard header line per mechanical class
in bulk; tier 4 follows the world's cost only (a save-and-reopen test on a world with no standard spawn area is tier 3);
the programs that print one PASS line when the exported data pack is missing become explicit skips that fail a gate
run; the 60 s enforced limit stays as an assumption for the operator to confirm.

## Background *(non-normative)*

Measured 2026-11-28 to 2026-11-30 (details in CC-0081 Notes):

- Linux container core run: 961 world-opening core programs took 15,676 s. The other 1,133 took 2,845 s.
- Mac gate: 86 minutes at JOBS=7 under load, 28,802 s summed over 2,958 programs.
- Programs that open no world: 1,888 of 2,865. Programs that open a world but generate no standard spawn area: 871.
  Programs that generate a standard spawn area: about 114.
- 183 core programs already `COPY core/tests/NOSPAWN.cpy`. 133 of them finish in under 10 s. The slow ones are slow
  by the number of chunks they request.
- If only the programs that open no world count for coverage, 68,141 production lines are uncovered. If the 871
  cheap-world programs count too, 5,863 lines are uncovered (core 4,515, shim 984, client 263, server 82, extract 10,
  formats 7, content 2).
- Two test programs ran 38 minutes without being stopped. A second `runtests.py` call in a build root deletes the
  sandboxes of the first.
- Silent skips. Research on the Mac found 61 core programs (40 directly, 21 through `core/tests/PORTALTEST.cpy`) that
  print one PASS line and stop when the exported data pack is missing (`vanilla-data/pack.mcmeta` under
  `CC_GENERATED_DIR` or `COBOLCRAFT_GENERATED`; default `/tmp/cc-test/generated`). 461 assertion call sites collapse
  into those 61 passes, and `tools/runtests.py` does not count them. Constitution 4.1 forbids skip mechanisms, so this
  is a standing violation. A grep of `core/tests` on 2026-11-30 finds the shared patterns: the check
  `CBL_CHECK_FILE_EXIST` on `.../vanilla-data/pack.mcmeta` followed by a one-case "no generated packs here, skipped"
  assertion and `STOP RUN`, written out in each program (191 programs have the check; 246 programs carry the case text
  `no generated packs here, skipped`), and `PT-OPEN` / `PT-OPEN-IN` in `core/tests/PORTALTEST.cpy`, which does the same
  check and returns a skip flag that 64 programs test (61 of them with that case text). The two counts differ from the
  Mac research, and the plan reconciles them by running every program with the data directory pointed at an empty
  folder. `acc_f2us1_real_data` is one case of the same problem, with passed 0, failed 0, exit 0.
- Coverage today: 5,863 production lines are uncovered over tiers 1 to 3. This spec records them in a shrinking
  baseline at the switch (FR-019) instead of failing the gate on them.
- `core/tests/GENFIXTURE.cpy` (`TEST-GEN-FIXTURE`) is the nearest thing to a generator fixture today. It still opens a
  world through `TEST-OPEN-WORLD`.

Operator, on why the expensive tier never counts: "when they count they encourage agents to write needlessly
expensive end-to-end tests".

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Each test sits in the cheapest tier that can express it (Priority: P1)

A Contributor writes a test. The test is a unit test unless a unit test cannot express it. Then it is an in-game test
(when tier 2 exists), then a cheap-world test, and only then an expensive end-to-end test. Every program above tier 1
says in a header line why it cannot be a cheaper tier, and lint rejects one that does not.

**Why this priority**: The tiers and the rule behind them are the whole feature. Everything else enforces or measures
them.

**Independent Test**: Add a tier 3 program without a header line. Lint fails and names it. Add the line. Lint passes.

**Acceptance Scenarios**:

1. **Given** a test program, **When** the runner or lint reads its source, **Then** it gets exactly one tier, 1 to 4,
   by the rules of FR-002 to FR-004, with no manual list.
2. **Given** a tier 2, tier 3 or tier 4 program with no header line giving a reason, **When** lint runs, **Then** lint
   fails and names the program.
3. **Given** a tier 1 program, **When** lint runs, **Then** it needs no header line.
4. **Given** an existing program above tier 1 that carries the standard header line of its mechanical class (FR-020),
   **When** lint runs, **Then** lint accepts it, and the runner or lint can count the programs that still carry a
   standard line.

---

### User Story 2 - The gate counts coverage from tiers 1 to 3 only (Priority: P1)

A Contributor runs the full gate. Tiers 1 and 3 run on the instrumented build and the coverage check judges them against the baseline of FR-019.
Tier 4 runs on the normal build and reports pass or fail. Tier 2 has a slot that is empty until CC-0084.

**Why this priority**: This is the gate change that makes the gate cheaper without dropping the 100 % rule.

**Independent Test**: Run `make gate` on the reference Mac. The report shows the instrumented phase (tiers 1 and 3)
and the tier 4 phase separately, each with its own time. Change a line that only a tier 4 program reaches; the
coverage check reports it uncovered.

**Acceptance Scenarios**:

1. **Given** a full gate run, **When** the tests run, **Then** tier 1 and tier 3 programs run instrumented, tier 4
   programs run on the normal build, and the report shows the two phases and their times separately.
2. **Given** a production line that only a tier 4 program executes, **When** the coverage check runs, **Then** the
   line is reported uncovered.
3. **Given** the gate before CC-0084, **When** it reports its phases, **Then** it names the tier 2 phase and says that
   no program is in it.
4. **Given** a failing tier 4 program and a passing instrumented phase, **When** the gate ends, **Then** the gate
   fails and both phases are still reported.
5. **Given** `make coverage`, `make gate` and every `make gate-<package>`, **When** they run, **Then** all of them use
   the same phases.
6. **Given** `make cover-changed`, **When** it runs, **Then** it runs tier 1 and tier 3 programs instrumented, and it
   does not count a tier 4 program.

---

### User Story 3 - World generation is tested without opening a world (Priority: P1)

A Contributor writes a test of terrain, structures or biomes for a seed on a generator-only fixture: no world folder,
no open, no save. The test is a tier 1 program and counts for coverage. A few existing generation tests move onto the
fixture to prove it.

**Why this priority**: Generation tests are the main reason world programs are slow, and they are the programs that
the coverage gap depends on.

**Independent Test**: Run a moved test. It passes, creates no world folder, finishes under the budget, and the lines
it covered before are still covered.

**Acceptance Scenarios**:

1. **Given** a seed and chunk positions, **When** a test uses the fixture, **Then** the generator is set up for the
   seed and the named chunks are generated, and no world is created, opened or saved.
2. **Given** a moved test, **When** the runner reads its source, **Then** it is tier 1.
3. **Given** the moved tests, **When** coverage runs before and after the move, **Then** no production line that
   they covered is uncovered after the move.

---

### User Story 4 - A program over its time budget is found (Priority: P1)

A tier 1 or tier 3 program has a budget of 30 s. A program over budget must get cheaper, or be justified and moved
to tier 4.

**Why this priority**: Without a budget the cheap tiers fill up with expensive programs again.

**Independent Test**: Add a program that takes 90 s. The gate fails and names it. A program at 45 s is listed as over
budget and does not fail the gate.

**Acceptance Scenarios**:

1. **Given** a tier 1 or tier 3 program that takes longer than the gate's enforced limit (budget plus margin, FR-009),
   **When** the gate runs, **Then** the gate fails and names the program and its time.
2. **Given** a program between the budget and the enforced limit, **When** the gate runs, **Then** the gate passes on
   that account and lists the program as over budget.
3. **Given** a program over budget, **When** a Contributor moves it to tier 4 with a header line that justifies it,
   **Then** the budget no longer applies to it.

---

### User Story 5 - A hung program is stopped (Priority: P1)

The runner stops a tier 1 or tier 3 program at 5 minutes and a tier 2 or tier 4 program at 30 minutes. A stopped
program counts as failed, and the report says it was stopped for time.

**Why this priority**: Two programs ran 38 minutes without a stop, and a hung program blocks a whole gate.

**Independent Test**: Run a program that sleeps forever, with the limits lowered by the test switch. The runner stops
it, the report names it as failed and says stopped for time, and the run goes on.

**Acceptance Scenarios**:

1. **Given** a program that runs past its limit, **When** the limit passes, **Then** the runner stops it and every
   process it started, and counts it as failed.
2. **Given** a stopped program, **When** the report is printed, **Then** it says the program was stopped for time and
   gives the limit.
3. **Given** a stop, **When** other programs are still queued, **Then** they still run.

---

### User Story 6 - A program that runs no cases does not pass (Priority: P1)

A program that reports no cases fails, unless it printed an explicit skip line with a reason through the test
library. The runner lists every skip with its reason. In a gate run any skip fails the gate. This covers the programs
that print one PASS line and stop when the exported data pack is missing (see Background): each becomes an explicit
skip.

**Why this priority**: A program that tests nothing and passes hides a gap. The data-pack programs are the known
case, and `acc_f2us1_real_data` is another.

**Independent Test**: Point the data directory (`CC_GENERATED_DIR` / `COBOLCRAFT_GENERATED`) at an empty folder and run
the programs of the data-pack check. Every one is listed as skipped with its reason, none passes silently, and a gate
run that contains them fails.

**Acceptance Scenarios**:

1. **Given** a program with passed 0 and failed 0 and no skip line, **When** the runner reads the result, **Then** the
   program fails and the report says it ran no cases.
2. **Given** a program that prints a skip line with a reason through the test library, **When** the runner reads the
   result, **Then** it does not fail on that account and the summary lists the skip and its reason.
3. **Given** a gate run, **When** any program skipped, **Then** the gate fails.
4. **Given** a program that prints a skip line and also runs cases, **When** the runner reads the result, **Then**
   the skip is still listed.
5. **Given** the data directory points at an empty folder, **When** a program that checks for
   `vanilla-data/pack.mcmeta` runs (directly, or through `PT-OPEN` / `PT-OPEN-IN` in `core/tests/PORTALTEST.cpy`),
   **Then** it skips through the test library helper, the summary lists it with the reason "data pack missing", and it
   does not count as a pass.
6. **Given** a gate run with the data directory pointed at an empty folder, **When** it ends, **Then** the gate fails
   and the report lists every such program as skipped.

---

### User Story 7 - Two runner calls in one build root do not break each other (Priority: P2)

A Contributor starts a second runner call while a first one is still running in the same build root. Both finish.

**Why this priority**: The fault makes parallel work in one checkout fail in ways that look like test failures.

**Independent Test**: Start two `runtests.py` calls with `--jobs 2` in one build root, the second while the first is
running. Both finish with every program passed.

**Acceptance Scenarios**:

1. **Given** a running call with more than one job, **When** a second call starts in the same build root, **Then** the
   first call keeps its sandboxes and its programs are not affected.
2. **Given** two calls that ran, **When** both end, **Then** each removed only what it made.

---

### User Story 8 - Tier 3 programs are listed as conversion candidates (Priority: P2)

Every tier 3 program is flagged as a candidate for conversion to tier 2 (CC-0085) as soon as tier 2 is possible. The
runner or its report can list them.

**Why this priority**: It keeps the tier 3 pool from becoming permanent. The conversion itself is CC-0085.

**Independent Test**: Ask the runner for the candidate list. It names every tier 3 program and no other.

**Acceptance Scenarios**:

1. **Given** the tree, **When** the candidate list is asked for, **Then** it holds exactly the tier 3 programs.
2. **Given** a program that moves to tier 2 or tier 4 or tier 1, **When** the list is asked for again, **Then** it is
   no longer in it.

---

### User Story 9 - The cost of a unit program is measured before it is fixed (Priority: P2)

A Contributor reads a measurement of where a typical unit program's time goes (process start, content table loading,
the assertions) and what the test build costs on the Mac. The fix is a separate ticket minted with these numbers.

**Why this priority**: The cause of the unit tier's average of 2.5 s is not measured. Nothing is changed on a guess.

**Independent Test**: Read the measurement in CC-0081 Notes. It has the three numbers and the build cost, and a new
ticket exists that cites them.

**Acceptance Scenarios**:

1. **Given** a sample of unit programs on the reference Mac, **When** the measuring task runs, **Then** it records,
   per program, process start, content table loading and assertion time, and the build time of the test programs.
2. **Given** the measurement, **When** the task ends, **Then** a new ticket for the fix exists with the numbers, and
   no test, build or helper was changed by this ticket for that purpose.

---

### User Story 10 - The coverage rule holds from the switch through a shrinking baseline (Priority: P1)

At the switch, the production lines that tiers 1 to 3 leave uncovered are recorded in a committed baseline file. The
coverage check fails only on an uncovered line that is not in the baseline. An entry may be removed and never added.
CC-0082 drives the baseline to empty. The 100 % rule is fully met when the file is empty and removed.

**Why this priority**: It lets the gate enforce the rule from the start without failing on the known gap, and it makes
the gap only able to shrink.

**Independent Test**: Run the gate with the baseline in place. The coverage check passes. Add a new production line no
tier 1 to 3 program executes. It fails. Add an entry for that line to the baseline. The baseline check fails.

**Acceptance Scenarios**:

1. **Given** the committed baseline and no change to coverage, **When** the gate's coverage check runs, **Then** it
   passes.
2. **Given** a new production line that tiers 1 to 3 do not execute and that is not in the baseline, **When** the
   check runs, **Then** it fails and names the line.
3. **Given** a baseline that has an entry the merge base did not have, **When** the check (a tool or lint check) runs,
   **Then** it fails and names the added entry.
4. **Given** a baseline entry whose line is now covered or no longer exists, **When** the check runs, **Then** it
   fails and says the entry must be removed.
5. **Given** a gate run, **When** the report is printed, **Then** it shows the baseline's line count.
6. **Given** a baseline that is empty, **When** the gate runs, **Then** the file is expected to be removed, and the
   rule is met with no baseline.

---

### Edge Cases

- A program matches both a tier 3 and a tier 4 rule (for example it opens a standard world with no stand-in and also a
  superflat one). It is tier 4.
- A program saves a world and opens the saved folder again to compare, on a world with no standard spawn area (for
  example superflat, or a standard world with `NOSPAWN.cpy`). It is tier 3. The tier follows the world's cost only.
- A baseline entry is a line that an unrelated edit moves. The check matches entries so that such an edit does not
  invalidate them (see Assumptions), and an entry whose line is gone must be removed.
- A change removes a baseline entry and adds a new uncovered line in the same file. The new line is not in the
  baseline, so the check fails.
- A program opens a standard world, then interposes `WORLDSIM-NEW-WORLD-SPAWN` through `NOSPAWN.cpy`. It is tier 3,
  not tier 4.
- A program opens no world and runs more than 30 s. It is over budget like any tier 1 program.
- A tier 3 program is also a candidate for tier 2. The flag does not change its tier or its coverage.
- A tier 4 program writes files outside `build/`. It still runs in a sandbox when jobs are above 1.
- A program prints a skip line and exits non-zero. It fails.
- A program is stopped for time while it holds a lock or a server port. The runner stops the whole process group, so
  no child keeps running.
- `--only` names a tier 4 program with `--coverage`. The runner refuses it with a message that says tier 4 never
  counts for coverage.
- The tools package (`make -C tools tests`) compiles nothing and is outside coverage. It has no tier here.
- Before CC-0084 no program is tier 2. A program that needs a server and is not a spawn-area test is tier 4 or tier 3
  by the rules, with a header line.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001 (four tiers)**: There are four tiers.
  - Tier 1, unit: opens no world; counts for coverage; budget 30 s per program.
  - Tier 2, in-game: test blocks on one dedicated server and one superflat world (CC-0084); counts for coverage. No
    program is in it until CC-0084.
  - Tier 3, cheap-world: opens a world and generates no standard spawn area; counts for coverage; budget 30 s.
  - Tier 4, expensive end-to-end: generates a standard-world spawn area, is the single-player host, or is a
    convergence test with the client; runs on the normal (uninstrumented) build; pass or fail; never counts for
    coverage.
- **FR-002 (tier 4 rule)**: The tier follows the world's cost only. A program is tier 4 if and only if one of these
  holds in its source: (a) standard-world spawn-area generation: it calls `TEST-OPEN-WORLD`, `TEST-OPEN-WORLD-IN`,
  `PT-OPEN`, `PT-OPEN-IN` or `CORE-WORLD-OPEN` with world type standard and does not interpose
  `WORLDSIM-NEW-WORLD-SPAWN`; (b) it uses the single-player host (`SP-OPEN`, `CV-HOST-OPEN`); (c) it is in the
  `convergence` package. A save-and-reopen test on a world with no standard spawn area is tier 3. The plan lists the
  exact source patterns. The rule is mechanical.
- **FR-003 (tier 3 rule)**: A program that is not tier 4 and opens a world is tier 3. This covers a superflat world,
  the fast `cobolcraft` world type, a standard world with `core/tests/NOSPAWN.cpy` interposed, and the programs that
  use `TEST-GEN-FIXTURE` today (the predecessor pattern of the fixture).
- **FR-004 (tier 1 rule)**: A program that opens no world is tier 1. A program that uses the generator-only fixture
  (FR-007) is tier 1. Tier 2 programs are the ones CC-0084 defines; this spec only reserves the tier.
- **FR-005 (coverage over tiers 1 to 3)**: The 100 % line rule of constitution 4.2 stays and is enforced over tiers 1
  to 3 from the start. It is not suspended. The transition is the baseline of FR-019. Tier 4 programs add nothing to
  coverage, and their objects are not read by the coverage check.
- **FR-006 (gate phases)**: `make gate`, `make coverage` and every `make gate-<package>` run these phases and report
  each with its own time: (1) tiers 1 and 3 on the instrumented build, then the coverage check against the baseline (FR-019); (2) tier 2 (empty
  until CC-0084; the report names it and says it has no program); (3) tier 4 on the normal build. The gate fails if
  any phase fails. A phase failing does not stop the report of the others.
- **FR-007 (generator-only fixture)**: A test fixture sets up the generator for a seed and generates the chunks a test
  names, with no world folder, no open and no save. Tests of terrain, structures and biomes for a seed are written on
  it. They are tier 1 and count for coverage. At least three existing world generation tests move onto it as proof.
  The rest of the migration is CC-0082.
- **FR-008 (header line and lint)**: Every tier 2, tier 3 and tier 4 program has a header line saying why it cannot be
  a cheaper tier. Lint rejects such a program without it and names the program. Lint needs no line in a tier 1
  program. Lint treats the standard line of FR-020 as a valid header line.
- **FR-009 (time budget)**: A tier 1 or tier 3 program has a budget of 30 s, measured on the reference Mac (M4 Pro,
  quiet). The gate enforces it with a margin so a loaded machine does not fail the gate: a program fails the gate when
  its time in the gate run is above 60 s (twice the budget); a program above 30 s and up to 60 s is listed as over
  budget and does not fail the gate. The margin is an assumption (see Assumptions). A program over budget must get
  cheaper, or be justified in its header line and moved to tier 4.
- **FR-010 (stop times)**: The runner stops a tier 1 or tier 3 program at 5 minutes and a tier 2 or tier 4 program at
  30 minutes, and every process it started. A stopped program counts as failed, and the report says it was stopped
  for time and gives the limit. An environment switch lowers the limits so the stop can be tested.
- **FR-011 (zero cases and skips)**: A program that runs zero cases fails, unless it printed an explicit skip line with
  a reason through the test library. The test library gets one helper for that. The runner lists every skip with its
  reason in the summary. In a gate run any skip fails the gate. Every program that prints one PASS line and stops
  when the exported data pack is missing becomes an explicit skip through that helper. The shared places are the
  data-pack check written out in the tests (`CBL_CHECK_FILE_EXIST` on `vanilla-data/pack.mcmeta` under
  `CC_GENERATED_DIR` / `COBOLCRAFT_GENERATED`, then the case text "no generated packs here, skipped") and `PT-OPEN` /
  `PT-OPEN-IN` in `core/tests/PORTALTEST.cpy`. The plan changes the shared check or the helper so the programs need no
  edit each where it can, lists these skips in the summary, and a gate run that has one fails.
- **FR-012 (sandbox fault)**: A runner call must not delete the sandboxes of another call in the same build root. Each
  call makes and removes only its own. Two concurrent calls with `--jobs` above 1 both finish.
- **FR-013 (conversion candidates)**: The runner flags every tier 3 program as a candidate for conversion to tier 2
  and can list the candidates (CC-0085 does the conversions).
- **FR-014 (tier report)**: The runner prints each program's tier, and its summary gives, per tier, the number of
  programs, their summed time and the phase's wall time. The `--times` output carries the tier.
- **FR-015 (constitution and skill text)**: The constitution (Testing, 4.1 and 4.2) and the `cobolcraft-cobol` skill
  say: a test goes in the cheapest tier that can express it; the four tiers; coverage counts tiers 1 to 3; every program
  above tier 1 carries the header line; a skip is allowed only as the explicit line of FR-011; the coverage transition is the shrinking baseline of FR-019.
  The constitution change
  is an amendment (see Assumptions).
- **FR-016 (measuring task)**: One task inside this ticket profiles where a typical unit program's time goes (process
  start, content table loading, the assertions) and what the test build costs on the reference Mac. The result goes in
  the CC-0081 Notes. The fix is a separate ticket minted with the numbers. Candidates for it: several tests linked into
  one program, tables loaded once and shared, a lower debug level for tests. This ticket changes nothing on a guess.
- **FR-017 (documentation)**: The `tools/runtests.py` module text, `tools/coverage.py` module text, the Makefile
  comments at the gate targets, and the test harness contract
  (`specs/001-cobolcraft-complete/contracts/test-harness.md` and its delta) describe the tiers, the phases, the budget,
  the stop times, the skip rule and the baseline.
- **FR-018 (test infrastructure only)**: The runner, lint, the test library, the fixture and the Makefile are test
  infrastructure (constitution 4.2). This ticket adds no production code. It must work on the reference Mac.

- **FR-019 (coverage baseline)**: At the switch, the production lines that tiers 1 to 3 leave uncovered are recorded
  in a committed baseline file. The plan picks its path and format. The coverage check fails only on an uncovered
  line that is not in the baseline. An entry may be removed and never added: a tool or lint check rejects a baseline
  that grew versus the merge base. An entry whose line is now covered or gone must be removed, and the check says so.
  The baseline's line count is printed in the gate report. CC-0082 drives the baseline to empty. The 100 % rule is
  fully met when the file is empty and removed.
- **FR-020 (standard header line)**: A script adds one standard header line per mechanical class to the existing
  programs above tier 1, in bulk. The wording marks it as a standard, unreviewed reason. CC-0082 deletes the test,
  moves it down, or replaces the line with a real reason. Lint treats the standard line as valid. The runner or lint
  can count the programs that still carry a standard line.

Out of scope, with the ticket that owns each: the purge of redundant tests, the coverage backfill that empties the baseline, and the replacement of each standard
header line (CC-0082);
affected-test selection (CC-0083); tier 2 itself, the dedicated server harness and test blocks (CC-0084); converting
tier 3 programs to tier 2 (CC-0085); the full migration of generation tests to the fixture (CC-0082); the fix for the
unit tier's start-up cost (a new ticket, from FR-016).

### Key Entities

- **Tier**: a number 1 to 4 that the runner and lint derive from a test program's source. It decides the build
  (instrumented or normal), whether the program counts for coverage, the budget and the stop time.
- **Header line**: a comment line in a program above tier 1 that gives the reason it cannot be a cheaper tier.
- **Skip line**: a line a program prints through the test library, with a reason, when it runs no cases on purpose.
- **Generator-only fixture**: test code that sets up the generator for a seed and generates named chunks, with no
  world.
- **Coverage baseline**: a committed file of the uncovered production lines at the switch. It can only shrink.
- **Standard header line**: a bulk-added header line per mechanical class, marked as an unreviewed reason.
- **Conversion candidate**: a tier 3 program flagged for a later move to tier 2.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A full `make gate` on the reference Mac, run alone at the full core count, ends with a report that gives,
  for each phase, its wall time, and for each tier the program count and summed time. The instrumented phase (tiers 1
  and 3) and the tier 4 phase are separate lines. The numbers are recorded in CC-0081 Notes.
- **SC-002**: In that run no tier 1 or tier 3 program takes more than 30 s, or each one that does is listed by name
  with its time. A test program that takes 90 s fails a gate run, and one that takes 45 s is listed and does not.
- **SC-003**: A program that sleeps forever is stopped at its limit plus no more than 10 s (limits lowered by the
  test switch), counted as failed, reported as stopped for time, and the other queued programs still run.
- **SC-004**: A program with passed 0 and failed 0 and no skip line fails. A program with a skip line is listed with
  its reason in the summary, and a gate run that contains it fails. With the data directory pointed at an empty
  folder, every program that checks for the data pack is listed as skipped, none passes silently, and a gate run
  fails.
- **SC-005**: Two `runtests.py` calls with `--jobs 2` started in one build root within 5 s of each other, over at least
  20 programs each, both finish with every program passed.
- **SC-006**: Lint passes over the whole tree after the standard header lines are added (0 rejections), and fails on
  a program above tier 1 with its header line removed. The count of programs still carrying a standard line is
  printed and is the number CC-0082 drives to zero.
- **SC-007**: Every test program has exactly one tier, and the list of tier 4 programs equals the list found by an
  independent search of the sources for the patterns of FR-002 (0 differences). The conversion candidate list equals
  the tier 3 list.
- **SC-008**: At least three world generation tests run on the fixture. Each is tier 1, passes, creates no world
  folder, takes under 30 s, and leaves no production line uncovered that it covered before.
- **SC-009**: A production line executed only by a tier 4 program is reported by the coverage check as uncovered
  unless it is in the baseline. The first full gate run records the baseline (measured gap before this work: about
  5,900 lines).
- **SC-010**: The CC-0081 Notes hold the measuring task's numbers (process start, content table loading, assertion
  time, test build time) and a new ticket for the fix exists and cites them.
- **SC-011**: A reviewer reading the constitution and the `cobolcraft-cobol` skill finds the cheapest-tier rule, the
  four tiers, the coverage scope and the skip rule in each.
- **SC-012**: The gate's coverage check passes with the baseline. Adding a new uncovered line fails it. Adding an
  entry to the baseline fails the baseline check. An entry whose line is covered or gone fails it with a message to
  remove the entry. The baseline's line count is printed in the gate report.

## Assumptions

- The constitution change in FR-015 is an amendment. The operator approves it with this spec. It also narrows the rule
  in 4.1 that forbids skip mechanisms: a skip is allowed only as the explicit, listed line of FR-011, and it fails a
  gate run.
- The enforced limit is twice the budget (60 s). This margin is an assumption of this spec, to be confirmed by the
  operator, who may change it after SC-001 shows how far a loaded machine goes over.
- The budget is checked against the time of the program in the gate's own instrumented run on a quiet reference Mac,
  not against an uninstrumented run. The instrumented build is slower, so the budget is, if anything, stricter than
  30 s of plain run time.
- The header line is a comment line that starts with a fixed marker word, so lint can find it. The plan chooses the
  marker.
- A program that matches rules of two tiers takes the more expensive one.
- The coverage no longer includes the instrumented objects of the convergence programs. The coverage gap measurement
  of 2026-11-30 already leaves them out.
- The coverage transition is the shrinking baseline of FR-019, not a failing check. The gate's coverage check passes
  at the switch. The plan picks the baseline's path and format. The baseline names lines by file and line, and the
  check matches them so that unrelated edits do not break them as well as is practical (for example by also keeping
  the text of the line or its enclosing paragraph and re-finding the entry by it). The plan decides the matching and
  states its limits. Where an entry cannot be matched, the check says so and the entry is removed or re-recorded by
  a removal only, never by an addition.
- The reference Mac is the operator's M4 Pro. Times from the Linux container are context only.
- The tools package and the Python and shell tests under it have no tier here.
- Every program that checks for the exported data pack (the pattern of Background) prints an explicit skip line when
  the pack is missing, and `acc_f2us1_real_data` is handled the same way. The gate sets the data directory, so none of
  them skip in a normal gate run. A gate run that has a skip fails.
- A committed stand-in data pack so these programs run anywhere is out of scope. It is an operator decision
  (constitution: test doubles for external dependencies).
- The standard header lines are added by a script in one bulk commit. The reviewed reasons are CC-0082's work.
- Test-only environment switches (lowered stop limits) are test infrastructure and add no production code.
