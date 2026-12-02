---
description: "Task list for Movement That Matches Minecraft"
---

# Tasks: Movement That Matches Minecraft

**Input**: Design documents from `specs/003-vanilla-movement/`: [plan.md](plan.md), [spec.md](spec.md),
[research.md](research.md) (R1 to R25; section 5 "Drift against main (2026-12-01)"), [data-model.md](data-model.md),
[contracts/](contracts/), [quickstart.md](quickstart.md), [spikes/](spikes/); constitution
`.specify/memory/constitution.md` (project Principles I and II with SDD amendment v6.3.0).

**Prerequisites**: plan.md and spec.md (required); research, data-model and the four contracts are binding inputs.
**Tasks gate (constitution 1.3)**: the mechanical search for the clarification-marker token over
`specs/003-vanilla-movement`, `docs/` and `.specify/memory` on 2026-12-01 found it only in the constitution's own
text; no marker is open. The plan's questions Q-1 to Q-12 are answered (plan "Operator decisions").

**Tests**: REQUIRED (constitution 4.1, 4.2). A test task and the implementation task that makes it pass are separate
tasks, the test first (5.1 rule 3). No test double; the E2E inventory is empty (plan "E2E inventory").

**Execution mode**: **standard** (plan "Execution mode"; constitution 3.6). Phases: Setup, Foundational, US1 in the
plan's 11 slices in order (one phase file per slice), Polish. Workspace bootstrap: `make bootstrap`.

**Layout**: this file is the index. Each phase is a file under [tasks/](tasks/), linked where the phase stands
(`tools/tasks.py`; `python3 tools/tasks.py status specs/003-vanilla-movement --open` counts open tasks). Read the
index and the file of the phase you work on, not the whole list. Each phase file names the documents, contract
sections, sources and tests its executor reads.

## Format: `- [ ] [ID] [Story?] Description`

- **[US1]**: every task of phases 3 to 13 (the feature has one story). Setup, Foundational and Polish carry no label.
- No task is marked [P]: the lane runs one runner call at a time in one build root.
- **Test:** a test task: one test program written or extended. Its new cases are run and seen failing (or failing
  to link) before the implementation task that follows; the real output of that run is saved as
  `specs/003-vanilla-movement/evidence/<ID>-red.txt`.
- **Impl:** an implementation task: one change, checked by the named test or command passing; the real output is
  saved as `evidence/<ID>-green.txt`.
- **Verify:** a verification-only task (review, search, read; effective size 0, constitution 5.1 rule 1).
- **Gate:** the phase's or slice's gate task (effective size 0; constitution 5.4). Every other task is one
  independently verifiable change (effective size 1).

## Conventions every task inherits

- Lane rules: `/Users/stefanrusek/Code/cobolcraft/scratchpad/handoffs/move003-rules.md` (worktree, git, trailer,
  ticket ids from CC-0103 upward, token cap). Read `.claude/skills/cobolcraft-cobol/SKILL.md` before writing COBOL
  or a package Makefile.
- **Game values are never written in task text and never invented in code**: each task cites the document section
  its values come from (`docs/protocol/`, `docs/design/`; Principle II, FR-001). "59 §n" is always
  `docs/protocol/59-player-movement-simulation.md` (a second document carries number 59 since the merge with main).
  A value a document lacks, or a test that contradicts the rule text, stops the slice: record the gap in the
  evidence and report it (FR-002: a clean-room round comes first). The jar is never read.
- **Tests first and seen failing**: run the new cases before the implementation task and save the run. Evidence is
  the command's real output, captured when it runs, never hand-written. A test task whose cases pass at once because
  earlier tasks already built the behaviour saves that passing run under the same name and says so in its first
  line; a failing run is never fabricated (constitution 4.1), and the implementation task that follows then changes
  nothing.
- Test names: `acc_f3us1_<slug>` (case names carry "acceptance US1-<n>" with Given, When, Then), `contract_<seam>_<side>`,
  `test_<unit>`. Expected values are transcribed from the documents. A new test never passes for lack of an input:
  it fails loudly. A test asserting superseded behaviour is rewritten to the documented value in the slice that
  changes the behaviour; a case is removed only when a named new case covers what it verified.
- 100 % line coverage of changed production lines; no coverage-ignore, lint-disable or skipped test is added (5.4).
- `contract/copy/COREAPI.cpy` is not changed. A task that cannot be done without changing it stops and is reported
  as a blocker.
- New program names are checked against the built archives (`nm`) before they are fixed: names are global across
  linked packages (plan "Project Structure"; research 5.3).
- Deferred work becomes a `draft` ticket (constitution 1.4). CC-0057 to CC-0063 and CC-0065 stay `draft`.
- **Intermediate runs (lane instruction)**: at the end of a phase or slice only the changed modules' lints and tests
  run, with `make cover-changed SINCE=origin/main JOBS=3` for the changed lines; unchanged modules need no rerun.
  The full `make gate`, the convergence tests as a whole, `make build` and the lints of every package run at the
  terminal phase (Phase 14). Each `Gate:` task states the plan's gate command of its phase and the commands that
  run now. `FPFAST=1` (the default) only. Export `CC_GENERATED_DIR=/Users/stefanrusek/Code/cobolcraft/scratchpad/integ2/gen`
  for test runs. Never two runner calls in one build root at once; check exit status directly, not through a pipe.
- A commit is made per task or small batch with the task marked `[X]` in the same commit, and at every phase
  boundary after its Gate (constitution 5.3). A completion mark is valid only with its check observed (5.1).

## Staging of contract tests

The four contracts are frozen documents (constitution 3.3). Foundational materializes their copybooks, fixtures and
profile rows, the entries that carry code moved with unchanged behaviour, and the contract test programs of the
sides that Foundational changes. A contract case whose subject a slice builds is written at the head of that slice,
before its implementation, so that every contract case that exists passes at every gate (5.4 item 3). Where each
contract test program is created and extended:

| Program | Created | Extended |
|---|---|---|
| `content/tests/contract_move_blocks_content.cob` (the name `contract_movement_blocks_content` exceeds cobc's base name limit) | Phase 2 | Phase 3 |
| `client/tests/contract_movement_blocks_client.cob` | Phase 2 | Phase 3 |
| `core/tests/contract_movement_blocks_core.cob` | Phase 2 | Phases 3, 8 |
| `content/tests/contract_motion_engine_content.cob` | Phase 2 | Phase 8 (`MOTION-FALL`); the entries of phases 4 to 7 are asserted against the worked examples by the `test_motion_examples_*` programs |
| `client/tests/contract_motion_engine_client.cob` | Phase 2 | Phase 4 |
| `core/tests/contract_motion_engine_core.cob` | Phase 2 | Phase 10 |
| `content/tests/contract_moving_blocks_content.cob` | Phase 2 | Phase 11 |
| `core/tests/contract_moving_blocks_core.cob` | Phase 2 | Phase 11 |
| `client/tests/contract_moving_blocks_client.cob` | Phase 11 | |
| `client/tests/contract_motion_wire_client.cob` | Phase 4 | Phases 5, 9, 10, 11, 12 |
| `core/tests/contract_motion_wire_core.cob` | Phase 10 | Phase 12; `contract/cases/wire-core.tsv` row in Phase 9 |

## Traceability

| Criterion | Test programs | Phase |
|---|---|---|
| US1-1 | `acc_f3us1_walk` | 4 |
| US1-2 | `acc_f3us1_stop` | 4 |
| US1-3 | `acc_f3us1_onto_ice` | 4 |
| US1-4 | `acc_f3us1_ice_slide` | 4 |
| US1-5 | `acc_f3us1_jump` | 4 |
| US1-6 | `acc_f3us1_air_steer` | 4 |
| US1-7 | `acc_f3us1_sprint_jump` | 4, 5 |
| US1-8 | `acc_f3us1_sneak` | 5 |
| US1-9 | `acc_f3us1_fluids` | 6 |
| US1-10 | `acc_f3us1_climb` | 6 |
| US1-11 | `acc_f3us1_fly` | 5 |
| US1-12, SC-002 | `acc_f3us1_world_types` | 13 |
| US1-13, SC-004 | `acc_f3us1_no_pullback`; `acc_f3us1_move_send` | 13; 4 |
| US1-14 | `acc_f3us1_start_stop_turn` | 13 |
| US1-15 | `acc_f3us1_blocks` | 7 |
| US1-16 | `acc_f3us1_effects`, `acc_f3us1_attributes`, `acc_f3us1_effects_live` | 9 |
| US1-17 | `acc_f3us1_fall_damage` | 8 |
| US1-18 | `acc_f3us1_pistons`, `acc_f3us1_shulker`, `acc_f3us1_server_moving_blocks`, `acc_f3us1_pistons_live` | 11 |
| US1-19 | `acc_f3us1_effect_falls`; the fall cases of `acc_f3us1_effects` | 9 |
| US1-20 | `acc_f3us1_lift_server`, `acc_f3us1_lift_client`, `acc_f3us1_lift_live`; `acc_f3us1_move_send` | 12; 4 |
| Edge: lands without being hurt | `acc_f3us1_landing` | 4 |
| Edge: damage takes momentum | `acc_f3us1_damage_momentum` (core and convergence) | 10 |
| Edge: runs into a wall | `acc_f3us1_wall` | 4 |
| Edge: push from a hit or explosion | `acc_f3us1_push`, `acc_f3us1_server_velocity` | 10 |
| Edge: after the server moves a Player | `acc_f3us1_server_move`, `acc_f3us1_teleport_confirm` | 10 |
| Edge: ice back onto ordinary ground | `acc_f3us1_leave_ice` | 4 |
| SC-001 | `test_motion_examples_*`, `test_moving_examples_*`, `acc_f3us1_worked_examples` (client, core), the coverage check | 4 to 11; 13 |
| SC-003 | operator-manual task (quickstart section 4) | 14 |
| FR-001 | every task cites its sections; the closing search | all; 14 |
| FR-002 | the stop rule of the conventions | all |

| Gap (plan "Empirical gap analysis") | Phase |
|---|---|
| C1 | 3 |
| C2 | 2 (`BSH-COLL-AT`), 3, 11 |
| C3 | 2 |
| C4 | 2 |
| K1, K3 (input), K4, K5, K10, K11 | 4 |
| K2 | 4 (direct step, ice), 6 (fluid), 10 (knockback) |
| K3 (push-out), K7 | 5 |
| K6 | 7 |
| K8, K14, K15, K16, K19 | 10 |
| K9 | 9 |
| K12 | 3 |
| K13 | 2 |
| K17, K18 | 11 |
| S1 | 2, 3 |
| S2 | 8 |
| S3, S4 | 3 |
| S5, S10 | 9 |
| S6, S8, S9, S11, S20 to S23 | 10 |
| S12, S13, S14, S18 | 11 |
| S15, S16 | 12 |
| T1 | 9 (the first convergence test) |
| T2 | 13 |
| S7, S17, S19, P1, V1 | no task (plan: nothing to fix) |

| Debt survey row | Phase |
|---|---|
| The four skipping convergence tests | 4 |
| `physics.cob` oversized, header | 2, 4 |
| `EXPLODE-READ` in the physics file | 10 |
| Fuzzy float comparisons | 4 |
| `block-shapes.cob` mixes shapes with lists | 3 |
| Old movement constants | 4; closing search 14 |
| `physics-bounce.cob` copies a registry row | 2 |
| The straw bed | 3, 8 |
| `BE-SHULKER-TICK` dead code | 11 |
| The farmland lift zeroes momentum | 12 |
| Player Position handling in the dispatcher | 10 |
| Three places build a teleport | 10 |
| The 64-entry shulker render list | 11 |
| Direct-step, ice, knockback and fluid paths | 4, 6, 10 |
| Movement rules in client and core | 2, 4 to 10 |
| Block knowledge in three packages | 2, 3 |
| Player box and eye height twice | 3 |
| Fall start beside a fall distance | 8 |
| Each hit computes its velocity | 10 |
| Piston and shulker arithmetic twice | 2, 11 |
| Tickets CC-0044, CC-0024, CC-0029 | 14 |

## Dependencies

Phases run in file order; each needs the Gate of the one before. Inside the story: slice 1 needs Foundational;
slices 2 to 5 build the engine and the client tick in order; slice 6 needs slices 1 and 5 (`BSH-FALL-ON`, the fall
bookkeeping); slice 7 needs 2 and 6; slice 8 needs 2 to 7; slice 9 needs 8 (the server motion record); slice 10
needs 8 (the teleport entry); slice 11 needs all. The story is the MVP: there is no smaller shippable increment
(plan "Execution mode").

## Phases

- [Phase 1: Setup (shared test helpers)](tasks/phase-1.md)
- [Phase 2: Foundational (contracts materialized, code moved behind them unchanged)](tasks/phase-2.md)
- [Phase 3: US1 slice 1, block tables, shapes that depend on the Player, pose box](tasks/phase-3.md)
- [Phase 4: US1 slice 2, move step, air travel, jump, tick order, input, Move Player send rule](tasks/phase-4.md)
- [Phase 5: US1 slice 3, sneak, sprint, flight, push-out](tasks/phase-5.md)
- [Phase 6: US1 slice 4, fluids and climbing](tasks/phase-6.md)
- [Phase 7: US1 slice 5, block effect pass, geyser, client fall bookkeeping](tasks/phase-7.md)
- [Phase 8: US1 slice 6, server fall distance and landing damage](tasks/phase-8.md)
- [Phase 9: US1 slice 7, effects, enchantments, attributes and their fall rules](tasks/phase-9.md)
- [Phase 10: US1 slice 8, server velocity, damage, hits, explosions, respawn, teleports and their confirmation](tasks/phase-10.md)
- [Phase 11: US1 slice 9, pistons and shulker boxes (server first, then the client)](tasks/phase-11.md)
- [Phase 12: US1 slice 10, growing blocks lift the Player](tasks/phase-12.md)
- [Phase 13: US1 slice 11, cross-checks](tasks/phase-13.md)
- [Phase 14: Polish and the terminal gate](tasks/phase-14.md)

## Task counts

| Phase | First | Last | Tasks |
|---|---|---|---|
| Phase 1: Setup (shared test helpers) | T001 | T015 | 15 |
| Phase 2: Foundational (contracts materialized, code moved behind them unchanged) | T016 | T054 | 39 |
| Phase 3: US1 slice 1, block tables, shapes that depend on the Player, pose box | T055 | T079 | 25 |
| Phase 4: US1 slice 2, move step, air travel, jump, tick order, input, Move Player send rule | T080 | T116 | 37 |
| Phase 5: US1 slice 3, sneak, sprint, flight, push-out | T117 | T140 | 24 |
| Phase 6: US1 slice 4, fluids and climbing | T141 | T157 | 17 |
| Phase 7: US1 slice 5, block effect pass, geyser, client fall bookkeeping | T158 | T182 | 25 |
| Phase 8: US1 slice 6, server fall distance and landing damage | T183 | T195 | 13 |
| Phase 9: US1 slice 7, effects, enchantments, attributes and their fall rules | T196 | T215 | 20 |
| Phase 10: US1 slice 8, server velocity, damage, hits, explosions, respawn, teleports and their confirmation | T216 | T254 | 39 |
| Phase 11: US1 slice 9, pistons and shulker boxes (server first, then the client) | T255 | T285 | 31 |
| Phase 12: US1 slice 10, growing blocks lift the Player | T286 | T297 | 12 |
| Phase 13: US1 slice 11, cross-checks | T298 | T309 | 12 |
| Phase 14: Polish and the terminal gate | T310 | T315 | 6 |
| Total | T001 | T315 | 315 |
