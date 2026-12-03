---
spile: ticket
id: CC-0163
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0163: A mob step never reads the world with dimension 0

## Summary
In a standard world, while a player joins, the core at times ends with `subscript of 'DM-MIN-Y' out of bounds: 0`
(`core/src/world.cob` line 321, `WORLD-GET-BLOCK`): the physics of a mob's step asks for a block with dimension 0. The
fault was seen in convergence tests that run beside other test programs and not when the same test ran alone.

## User Stories

### As a Player, I want a standard world to keep running while mobs are stepped, so that the game does not end while I join.
- Given a standard world with mobs near the spawn
- When the core steps the mobs during the join
- Then no step reads the world with a dimension outside the dimension table

## Functional Requirements
- FR-1: The cause of the entity row with dimension 0 in `MOB-PHYSICS` is found and recorded here.
- FR-2: `STDMOB-STEP` does not call `MOB-PHYSICS` for a row in that state, by the rule the cause gives.
- FR-3: A test in `core/tests` reproduces the state without depending on other programs running beside it.

## Notes
> [!NOTE]
> Current behaviour, the same call chain each time: `MOBS-TICK` (mobs.cob:1004), `MOB-STEP` (mobs.cob:873), `STDMOB-STEP`
> (stdmobs.cob:1844), `MOB-PHYSICS` (mobs.cob:713), `FLUID-TOUCHES-WATER` (breath.cob:210), `FLUID-CELL`
> (fluids-world-29a.cob:172), `WORLD-GET-BLOCK` (world.cob:321). Seen on `019-integration`, 2026-12-03:
> `tests/convergence/acc_f2us2_world_type` at 1c4d340b (exit 1 in the run with 3 jobs and in the runner's rerun; passed
> 3 of 3 alone afterwards; log `gatefast-logs/integ019/p1/convergence.log`) and `tests/convergence/acc_bugmesh_distance`
> at 4a183f2a (passed in the rerun; `gatefast-logs/integ019/p4/convergence.log`). Seen before on `003-lane-sweep` in
> `acc_f2us12_dimensions` (scratchpad/handoffs/move003-sweep-3.md). The lines of the chain in `mobs.cob` and
> `stdmobs.cob` are on origin/main. The cause was not looked for.

## Source
Found by the gate run on the first integration branch (`019-integration`), handoff `scratchpad/handoffs/integ019-1.md`.
