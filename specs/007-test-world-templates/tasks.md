# Tasks: Test world templates (CC-0074)

Spec: [spec.md](spec.md). Plan: [plan.md](plan.md). Test infrastructure only: no production source changes.

## Phase 1: the mechanism (US1, US2, US4)

- [ ] T001 [US1] `tools/testlib/worldtpl.sh` with `fetch` and `store` per plan D2 (portable macOS/Linux).
- [ ] T002 [US1] `core/tests/WORLDTPL.cpy` (plan D3) and the template path in `TEST-OPEN-WORLD-IN`
  (`core/tests/CORETEST.cpy`) per plan D1, with the fallback of FR-011 and the conditions of FR-008 and FR-010.
- [ ] T003 [US2] `Makefile`: clear `$(COVBUILD)/world-templates` in `coverage` and `GATE_RULE` (plan D5).
- [ ] T004 [US4] Audit (plan D4, FR-002, FR-009): globals set before a templated open → key; seam programs and
  programs whose subject is world creation → `MOVE 1 TO WT-FRESH`. List every program changed and why in this file.
- [ ] T005 [US1] `tools/runtests.py`: portable sandbox copy and the module text; the harness contract delta section
  (plan D6, FR-014).
- [ ] T006 Verify in the Linux container per plan Verification (all but `make gate-core`), record results here.

## Phase 2: convergence host (US5)

- [ ] T007 [US5] `CV-HOST-OPEN` per plan D7, or a report of why it is deferred.

## Phase 3: terminal verification

- [ ] T008 `make gate-core` in the Linux container with templates: passes in one go, 0 uncovered (SC-003 for core);
  core test time recorded.
- [ ] T009 Full `make gate` on the operator's Mac; wall and per-phase times into CC-0074 (SC-003, SC-004). Operator.
