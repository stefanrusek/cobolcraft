# Feature Specification: Test world templates

**Feature Branch**: `claude/gate-performance-optimization-6gg3ms`

**Created**: 2026-11-28

**Status**: Draft

**Ticket**: CC-0074

**Input**: User description: "The gates take too long; they need to run in about 30 minutes instead of 2+ hours. A test
harness that runs the game, loads the world, then runs tests. For now: a world template on disk (option 2), since it
moves the needle quickly with minimal changes. Templates are built fresh in every full gate run and carried over
between intermediate runs. Validate with a template-on run of the suite only; decide then whether a template-off
comparison is needed. Step 2 (a later ticket): check whether the random-seed tests need a random world or test chunk
generation, and whether the tests can consolidate on a single seed."

## Background *(non-normative)*

Measured 2026-11-28, coverage build (debug, `--coverage`) of `004-perf-frame`, Linux container with the generated
packs of the 26.3 client jar:

- `test_game_event` runs 240 s; opening its world (`PT-OPEN`) takes 222 s, the join 0.15 s, its cases the rest.
- 88 % of the open is chunk generation of the spawn area (`WORLDSIM-NEW-WORLD-SPAWN` → `WORLD-CHUNK-LOAD` →
  `GEN-STANDARD-INSTALL`: density functions, surface rules, ores, noise). Loading the data pack is about 1 %.
- The same world, saved once with `CORE-SAVE` and opened again through `CORE-WORLD-OPEN` (which loads an existing
  world folder instead of creating one), opens in 3.2 s. The saved folder is about 100 KB.

On the operator's machine (M4 Pro, JOBS=6) the gate's test programs take 31,239 s in all; core takes 25,331 s; about
130 programs of 60 s or more take 21,461 s. Of the real-data core test programs, 101 open a standard world with seed
12345 and view distance 2, and 63 open the `PT-OPEN` world (standard, seed "1", view distance 2). They all open it
through the test helper `TEST-OPEN-WORLD-IN` (`core/tests/CORETEST.cpy`), directly or through `TEST-OPEN-WORLD`,
`PT-OPEN` and `PT-OPEN-IN` (`core/tests/PORTALTEST.cpy`).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Real-data test programs share one generated world per set of settings (Priority: P1)

A Contributor runs the full gate. Test programs that open a world with the same settings no longer each generate it:
the first one generates it and saves a template, and the others copy the template and load it.

**Why this priority**: World generation in the test helpers is most of the gate's test time. This story alone is the
step-1 speed-up.

**Independent Test**: Run two real-data test programs that open a world with identical settings, one after the other,
from an empty template store. The first generates its world; the second opens from the template in a few seconds, and
both pass.

**Acceptance Scenarios**:

1. **Given** an empty template store, **When** a test program opens a world through the test helper, **Then** it
   generates the world as today, saves a template of it right after the open, and its cases run on the world it
   generated.
2. **Given** a template for the same world settings, **When** another test program opens a world through the test
   helper, **Then** its world folder is a copy of the template, the world is opened through the game's normal
   load-an-existing-world path, and no spawn-area chunk generation runs for the chunks the template holds.
3. **Given** two test programs with the same world settings starting at the same time and no template yet, **When**
   both open their world, **Then** one generates and saves the template, the other waits for it and then copies it,
   and the world is generated once.
4. **Given** a test program whose world settings differ from every template (another seed, view distance, world type
   or generation switch), **When** it opens its world, **Then** it does not use another setting's template.

---

### User Story 2 - The full gate starts every run with no templates (Priority: P1)

The full gate and the per-package gates build their templates within their own run, so world generation is still run
and covered in every gate run, and a template can never carry a stale world into a gate.

**Why this priority**: The coverage gate (constitution 4.2) needs every world-generation line executed in the
instrumented run it checks, and a gate must judge the current code.

**Independent Test**: Leave templates in the coverage build, run `make gate-core`, and see that the run starts with an
empty template store and that its coverage check passes.

**Acceptance Scenarios**:

1. **Given** templates left by an earlier run, **When** `make gate`, `make coverage` or a `make gate-<package>` starts,
   **Then** every template of that build is removed before the first test program runs.
2. **Given** a gate run with templates, **When** the coverage check runs, **Then** it reports no uncovered line that a
   run without templates covers.

---

### User Story 3 - Intermediate runs carry templates over (Priority: P2)

A Contributor reruns one real-data test program (`runtests.py --only`, `make test`, `make cover-changed`). If nothing
that affects the world changed since a template was made, the program opens from that template in seconds instead of
generating for minutes.

**Why this priority**: It speeds up iteration on a single test a great deal, but the gate does not depend on it.

**Independent Test**: Run one real-data test program twice with `runtests.py --only`; the second run opens its world
from the template. Rebuild the core library with a change, run it again; it generates the world again.

**Acceptance Scenarios**:

1. **Given** a template made by an earlier intermediate run, the same core library and the same generated packs,
   **When** a test program with the same world settings runs, **Then** it opens from the template.
2. **Given** a template made before the core library was rebuilt, or before the generated packs changed, **When** a
   test program with the same world settings runs, **Then** it does not use that template and generates the world.

---

### User Story 4 - A test program can always see a freshly created world (Priority: P2)

A test program whose subject is world creation itself (the created flag, the spawn search, the cost or the output of
generating the spawn area) keeps generating its world every time, and a Contributor can switch templates off for a
whole run to compare.

**Why this priority**: A world loaded from a template is not identical in memory to a freshly created one (random
generator positions, generation queues, spawn search state). Tests that depend on that must not see a template.

**Independent Test**: Mark a test program as opting out and run it twice; it generates its world both times. Run any
real-data test program with templates switched off for the run; it generates its world.

**Acceptance Scenarios**:

1. **Given** a test program marked as opting out, **When** it opens its world, **Then** it neither uses nor saves a
   template.
2. **Given** a run with templates switched off, **When** any test program opens its world, **Then** it neither uses
   nor saves a template.
3. **Given** a world with a random seed (empty seed text), **When** a test program opens it, **Then** it neither uses
   nor saves a template.

---

### User Story 5 - Convergence tests reuse their host's world between intermediate runs (Priority: P3)

The convergence tests open their world through the client's single-player host (`CV-HOST-OPEN`,
`tests/convergence/convharness.cob`) with their own seeds and view distances. They use the same template store, which
helps a rerun of one convergence test; within a gate run they rarely share settings.

**Why this priority**: Small gain inside the gate; useful when iterating on a slow convergence test.

**Independent Test**: Run one convergence test that creates a standard world twice with `runtests.py --only`; the
second run opens the host's world from the template and the test passes.

**Acceptance Scenarios**:

1. **Given** a template for a convergence test's world settings, **When** the test creates its single-player world
   through `CV-HOST-OPEN`, **Then** the host opens a copy of the template through its normal load path and the test
   passes.

### Edge Cases

- A test program dies while generating a template: no partial template is ever used; the next program that needs it
  generates it again, and a waiting program does not wait forever.
- A template is being written while another program wants it: a program sees either no template or a complete one.
- Two sandboxes of the parallel runner (`<build>/sandbox/<n>`) want the same template: they share one store.
- A test program changes globals before opening that affect generation (`GQ-SP-PIN`, `ND-PLACEHOLDER` and the like):
  those values are part of the key.
- A test program opens more than one world, or opens the same folder twice (close and reopen): each open is looked up
  on its own; a reopen of a folder that already holds a world is the game's own load and is not touched.
- The template store is missing or not writable: the program generates its world as today and passes or fails on its
  own merits; a missing template never fails a test.
- Disk use: one template per distinct key per build (about 100 KB each at view distance 2).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The test helper that opens a world for a test program (`TEST-OPEN-WORLD-IN`, and through it
  `TEST-OPEN-WORLD`, `PT-OPEN` and `PT-OPEN-IN`) MUST use the template store as below. Test programs that call
  `CORE-WORLD-OPEN` directly are unchanged.
- **FR-002**: Each template MUST be stored under a key that covers everything that decides the opened world: every
  field of the settings record passed to the open, every test-settable global the open or the spawn-area generation
  reads (at least `GQ-SP-PIN` and `ND-PLACEHOLDER`; the plan lists them all from the code), the identity of the core
  library build the program runs with, and the identity of the generated packs (their manifest). Two opens with any
  difference in these MUST NOT share a template.
- **FR-003**: When no template exists for the key, the helper MUST open the world as today (remove the folder, then
  create the world), then save the world and store a copy of the saved folder as the template for that key, before
  returning to the test program. The test program's own world stays the one it generated.
- **FR-004**: When a template exists for the key, the helper MUST replace the test program's world folder with a copy
  of the template and open it through the game's normal path for an existing world. The open MUST report the world as
  not newly created, as the game does for any existing world.
- **FR-005**: A template MUST become visible only when complete (written elsewhere, then moved into place in one
  step). A program that finds another program generating the same key MUST wait for it and then use the template; if
  the generating program dies, or the wait passes a limit, the waiting program MUST generate the world itself.
- **FR-006**: The template store MUST be one per build root (`<build>/world-templates/`), shared by every test program
  of that build, including programs running in the parallel runner's sandboxes.
- **FR-007**: `make gate`, `make coverage` and every `make gate-<package>` MUST remove all templates of their build
  before running any test program. Intermediate targets and runs (`make test`, `runtests.py` run directly, `--only`,
  `make cover-changed`, `make contract-*`) MUST keep existing templates.
- **FR-008**: A world with a random seed (empty seed text) MUST NOT use or save a template.
- **FR-009**: A test program MUST be able to opt out with a marker in its source that the helper sees at run time; an
  opted-out program MUST NOT use or save a template. The plan identifies the test programs whose subject is world
  creation (the created flag, the spawn search including `GQ-SP-PIN` = 2, the cost or output of spawn-area generation)
  and marks them.
- **FR-010**: An environment switch MUST turn templates off for a whole run (no use, no save), for comparison runs.
- **FR-011**: Any failure to read, copy or write a template MUST fall back to generating the world as today; the
  template mechanism MUST never be the cause of a test failure by itself.
- **FR-012**: `CV-HOST-OPEN` MUST use the same store and key rules for a single-player world it creates, so that the
  host opens a copy of the template through its normal load path (User Story 5).
- **FR-013**: The template mechanism is test infrastructure (constitution 4.2): it lives in the test helpers, the test
  runner and the Makefile, and adds no production code. It MUST work on the operator's macOS machine; it MUST NOT
  rely on anything only the Linux container has.
- **FR-014**: The test runner's documentation (`tools/runtests.py` module text) and the test harness contract
  (`specs/001-cobolcraft-complete/contracts/test-harness.md`, and its delta `specs/002-client-polish/contracts/test-harness-delta.md`, where they describe the runner and the gates) MUST describe the template store, its
  key, when the gates clear it, the opt-out marker and the switch.

### Key Entities

- **World template**: a saved world folder, the copy of a world right after it was opened by the test helper, before
  any test program acted on it. Stored under its key in the build's template store.
- **Template key**: a digest of the world settings, the generation-affecting test globals, the core library build
  identity and the generated packs identity (FR-002).
- **Template store**: `<build>/world-templates/`, one per build root; cleared at the start of every gate run.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In the coverage build, a real-data test program that finds a template for its key opens its world in
  under 10 s (measured 3.2 s for the `PT-OPEN` world in the Linux container; it takes about 220 s today).
- **SC-002**: In one full gate run, each distinct template key is generated at most once (or once more after a
  generating program died).
- **SC-003**: A full gate run with templates passes completely in one go: every test program passes and coverage of
  production code is complete (0 uncovered lines).
- **SC-004**: The total test time of the core package in a full gate run on the operator's machine falls by at least
  half (from 25,331 s), and the gate's wall-clock time is measured and recorded in CC-0074 together with the per-phase
  times, as the input for step 2.
- **SC-005**: An intermediate rerun of one real-data test program, with nothing affecting its world changed, takes no
  more than its test body plus about 10 s.

## Assumptions

- Loading a saved world gives the test programs a starting state their cases accept, except for the programs that
  opt out (FR-009). This is checked by the template-on run of the suite (SC-003) only; a template-off comparison run
  is made only if that run shows failures and the operator decides it is needed.
- The core library build identity and the generated packs identity can be read cheaply at open time (for example the
  library file's size and modification time, and the manifest's content digest); the plan chooses how.
- The gate keeps running at the operator's FPFAST=1 and JOBS settings; changing them is out of scope.
- Out of scope for this step: the fork-server and test-block ideas, the step-2 seed audit and consolidation, the tools
  tests' run time, the client tests, and any change to production code.
