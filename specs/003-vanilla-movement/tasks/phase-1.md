## Phase 1: Setup (shared test helpers)


**Purpose**: the shared test helpers of plan "Infrastructure setup": a block state by key and properties, the tag
data a test reads, a test world for the engine and the resolver, a test course, a key sequence driver, a powered
piston and an opened shulker box. No production file changes in this phase.

**Read first**: [plan.md](../plan.md) "Infrastructure setup" and "Risks" (the tag row); [research.md](../research.md)
section 5.1 (where the existing helpers live); [contracts/motion-engine.md](../contracts/motion-engine.md) section 2
(the cell program's parameters); `client/tests/CLTEST.cpy` (`TEST-PLAY`, `TEST-TICKS`, `TEST-KEY-TICK`,
`TEST-SET-BLOCK`), `core/tests/CORETEST.cpy` (`TEST-OPEN-WORLD`), `client/tests/test_physics_shapes.cob` (how a test
finds a state of the standard set without a jar), `core/tests/acc_wrapb_piston_push.cob` (a live piston in a test),
`tools/testlib/TESTLIB.cpy`.

- [X] T001 Test: Write `content/tests/test_f3_state_of.cob`: cases that `TEST-STATE-OF` returns the state id of a block key with a property text under each content set (one state with properties, one without) and that an unknown key or property makes the calling case fail with the key in its output line. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T001-red.txt`
- [X] T002 Impl: Create `tools/testlib/TESTSTATE.cpy` with program `TEST-STATE-OF` (block key, property text, state id out; loud failure) so that `test_f3_state_of` passes; log `evidence/T002-green.txt`
- [X] T003 Test: Write `content/tests/test_f3_tag_need.cob`: cases that `TEST-TAG-NEED` puts a block key into a named block tag through `TAG-PUT` when the open set lacks it, and that a test asking for a tag it cannot set fails loudly with the tag name. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T003-red.txt`
- [X] T004 Impl: Add program `TEST-TAG-NEED` to `tools/testlib/TESTSTATE.cpy` so that `test_f3_tag_need` passes; log `evidence/T004-green.txt`
- [X] T005 Test: Write `content/tests/test_f3_moworld.cob`: cases that the test world answers a set cell with its state and loaded 1, an unset cell with state 0 and loaded 1, a cell marked unloaded with loaded 0, and is empty after a reset (parameters of contracts/motion-engine.md section 2: handle, block x, y, z, state out, loaded out). Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T005-red.txt`
- [X] T006 Impl: Create `content/tests/MOWORLD.cpy` with programs `TEST-MOWORLD-RESET`, `TEST-MOWORLD-SET`, `TEST-MOWORLD-UNLOAD` and the cell program `TEST-MOWORLD-CELL` so that `test_f3_moworld` passes; log `evidence/T006-green.txt`
- [X] T007 Test: Write `client/tests/test_f3_course.cob`: cases that `TEST-COURSE-STRIP` lays a strip of one named state over a stated range of replica cells at a stated height and that `TEST-COURSE-AT` puts the Player at a stated position standing on it. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T007-red.txt`
- [X] T008 Impl: Create `client/tests/CLMOVE.cpy` with programs `TEST-COURSE-STRIP` and `TEST-COURSE-AT` (built on `TEST-SET-BLOCK`) so that `test_f3_course` passes; log `evidence/T008-green.txt`
- [X] T009 Test: Write `client/tests/test_f3_keys_run.cob`: cases that `TEST-KEYS-RUN` plays a table of (tick, key code, down or up) rows through `TEST-KEY-TICK` and `TEST-TICKS` and returns the Player's position after every tick in a table. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T009-red.txt`
- [X] T010 Impl: Add program `TEST-KEYS-RUN` to `client/tests/CLMOVE.cpy` so that `test_f3_keys_run` passes; log `evidence/T010-green.txt`
- [X] T011 Test: Write `core/tests/test_f3_piston_helper.cob`: cases that `TEST-PISTON-POWER` places a piston of a stated kind and facing with a power source in an opened test world and that the piston's block event has been raised after the next server tick. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T011-red.txt`
- [X] T012 Impl: Create `core/tests/COREMOVE.cpy` with program `TEST-PISTON-POWER` so that `test_f3_piston_helper` passes; log `evidence/T012-green.txt`
- [X] T013 Test: Write `core/tests/test_f3_shulker_helper.cob`: cases that `TEST-SHULKER-OPEN` places a shulker box of a stated facing with its block entity and opens it (open count 1), and closes it again on request. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T013-red.txt`
- [X] T014 Impl: Add program `TEST-SHULKER-OPEN` to `core/tests/COREMOVE.cpy` so that `test_f3_shulker_helper` passes; log `evidence/T014-green.txt`
- [ ] T015 Gate (dropped by operator decision of 2026-12-01, not run): gate of this phase (plan gate command of the phase: `make gate-tools && make gate-content && make gate-client && make gate-core`; by the lane instruction the full command runs at the terminal phase, T315). Run now, one command at a time, exit status checked directly: `make -C <pkg> lib lint` and `python3 tools/runtests.py --build build <pkg>` for the changed modules (tools, content, client, core); `python3 tools/gen/gen_contract.py --check`; `make cover-changed SINCE=origin/main JOBS=3` (0 failed, 0 uncovered changed lines). Every contract case that exists passes. Record each command and its real output in `evidence/T015-gate.txt`; commit and push (constitution 5.3, 5.4)
