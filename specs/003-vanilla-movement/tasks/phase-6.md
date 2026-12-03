## Phase 6: US1 slice 4, fluids and climbing


**Goal**: scenarios US1-9 and US1-10: water, lava, swimming, the ledge assist and climbing by the documents; the
fluid velocity path is deleted (gap K2 in part; debt "one velocity").

**Read first**: [contracts/motion-engine.md](../contracts/motion-engine.md); [data-model.md](../data-model.md)
sections 1 to 3; research section 3 ("Corrections": the fluid branch is chosen by touching a liquid; the ledge assist
box). Documents: 59 §2.2 (steps 5 and 7, sink in water), §6.3, §7.1, §7.3 to §7.7; 29a §8 (§8.3 fast lava);
53 §4, §9.1, §9.2; 18 §3.2. Sources: `content/src/motion-travel.cob` (`MOTION-FLUIDS`, `MOTION-TRAVEL`,
`MOTION-JUMP`), `client/src/physics.cob`, `client/copy/CLSTATE.cpy` (`PL-PUSH-X`, `PL-PUSH-Z`).

- [X] T141 [US1] Test: Write `content/tests/test_motion_examples_water.cob`: the fluid update of 59 §2.2 steps 5 and 7 (heights, eyes, currents of 29a §8, the fall reset in water), swim up and sink of 59 §6.3, every worked row of 59 §7.4, the swimming steering of 59 §7.7 and 53 §9.1, and the branch choice of 53 §9.2. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T141-red.txt`
- [X] T142 [US1] Impl: Change `MOTION-FLUIDS` (`content/src/motion-travel.cob`) to 59 §2.2 steps 5 and 7 and 29a §8 (currents into the one velocity, eyes in fluid, fall reset in water) so that the fluid update cases pass; log `evidence/T142-green.txt`
- [X] T143 [US1] Impl: Add swim up and sink (59 §6.3) to `MOTION-JUMP` so that their cases pass; log `evidence/T143-green.txt`
- [X] T144 [US1] Impl: Add the water branch of 59 §7.4 and the swimming steering of 59 §7.7 to `MOTION-TRAVEL` so that the water cases pass; log `evidence/T144-green.txt`
- [X] T145 [US1] Test: Write `content/tests/test_motion_examples_lava.cob`: every worked row of 59 §7.5, with the fast lava rule of 29a §8.3. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T145-red.txt`
- [X] T146 [US1] Impl: Add the lava branch of 59 §7.5 to `MOTION-TRAVEL` so that `test_motion_examples_lava` passes; log `evidence/T146-green.txt`
- [X] T147 [US1] Test: Write `content/tests/test_motion_examples_ledge.cob`: the ledge assist of 59 §7.6 in water and in lava. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T147-red.txt`
- [X] T148 [US1] Impl: Add the ledge assist of 59 §7.6 to `MOTION-TRAVEL` so that `test_motion_examples_ledge` passes; log `evidence/T148-green.txt`
- [X] T149 [US1] Test: Write `content/tests/test_motion_examples_climb.cob`: every rule of 59 §7.3 (climbing, descending, holding with shift, sideways limit, an open trapdoor over a ladder of the same facing, scaffolding not holding a sneaking Player), the feet cell deciding. Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T149-red.txt`
- [X] T150 [US1] Impl: Add the climbing rules of 59 §7.3 to `MOTION-TRAVEL`, reading `BSH-CLIMB` and `BSH-FACING` of the feet cell, so that `test_motion_examples_climb` passes; log `evidence/T150-green.txt`
- [X] T151 [US1] Test: Write `client/tests/acc_f3us1_fluids.cob` ("acceptance US1-9": moving, rising, sinking and swimming in water and in lava follow 59 §7.4, §7.5, §6.3 and §7.7; leaving a pool over its edge follows §7.6). Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T151-red.txt`
- [X] T152 [US1] Impl: Call the fluid steps from `PHYS-TICK` (`client/src/physics.cob`) in the order of 59 §2.2 (fluid update, sink in water) and delete the fluid velocity path with `PL-PUSH-X` and `PL-PUSH-Z` (`client/copy/CLSTATE.cpy`) so that `acc_f3us1_fluids` passes; log `evidence/T152-green.txt`
- [X] T153 [US1] Test: Write `client/tests/acc_f3us1_climb.cob` ("acceptance US1-10": climbing, descending, holding still and moving sideways on a ladder, a vine and scaffolding are limited as 59 §7.3 says). Check: the new cases are run and seen failing (or failing to link) before the next implementation task; log `evidence/T153-red.txt`
- [X] T154 [US1] Impl: Remove the client's own climbing arithmetic from `PHYS-TICK` (`client/src/physics.cob`), the engine's rule remaining, so that `acc_f3us1_climb` passes; log `evidence/T154-green.txt`
- [X] T155 [US1] Impl: Rewrite `client/tests/test_swim.cob` and the other client test programs that assert the superseded fluid or climbing speeds to the documented values; a case is removed only when a named case of this slice covers it. Check: `python3 tools/runtests.py --build build client` reports failing cases only in the knockback programs named in slice 8; log `evidence/T155-green.txt`
  rewriting done by the lane (evidence/T155-green.txt); the whole-suite check left to the sweep agent (lane instruction of 2026-12-01)
- [X] T156 [US1] Test: Write implementation tests `content/tests/test_f3_slice4_cover.cob` and `client/tests/test_f3_slice4_cover.cob` for the changed production lines of this slice that `make cover-changed SINCE=origin/main JOBS=3` lists as never executed. Check: 0 uncovered changed lines; log `evidence/T156-green.txt`
  left to the sweep agent (lane instruction of 2026-12-01)
- [ ] T157 [US1] Gate (dropped by operator decision of 2026-12-01, not run): gate of this slice (plan gate command of the phase: `make gate`; by the lane instruction the full command runs at the terminal phase, T315). Run now, one command at a time, exit status checked directly: `make -C <pkg> lib lint` and `python3 tools/runtests.py --build build <pkg>` for the changed modules (content, client); `python3 tools/gen/gen_contract.py --check`; `make cover-changed SINCE=origin/main JOBS=3` (0 failed, 0 uncovered changed lines). Every contract case that exists passes. Record each command and its real output in `evidence/T157-gate.txt`; commit and push (constitution 5.3, 5.4)
