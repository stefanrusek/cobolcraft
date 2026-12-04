---
spile: ticket
id: CC-0182
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0180]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0182: Opening another world starts every feature's running state again

## Summary
When a world is left and another one is opened without quitting the game, nothing of the first world's running state (projectiles, portal cooldowns, mob state) acts in the second.

## User Stories

### As a Player, I want a world I open after leaving another one to behave as it does after a fresh start of the game
- Given I played in one world and left it to the title screen
- When I open another world
- Then nothing that was going on in the first world (a thrown object, a mob's state, a cooldown) shows or acts in the second

## Functional Requirements
- The state a world holds while it is open, and what of it is saved, is described per feature in docs/protocol and docs/design. No single section lists it; not located when this ticket was written.

## Notes
> [!NOTE]
> Found on 2026-12-03 (branch 024-lane-endsave) while fixing CC-0180. Measured for the dragon fight only: after a standard world, a world without the End opened in the same run kept counting fight ticks on the earlier world's dimension row (core/tests/test_fight_reset.cob, 45 ticks counted in 40 ticks plus the 5 before; fixed by FIGHT-RESET in CC-0180).
>
> Read, not tested: CORE-WORLD-OPEN (core/src/api.cob) empties CORE-WORLD, CORE-CONNS, CORE-PLAYERS, CORE-CHUNKS, CORE-ENTITIES, CORE-VIEWS, CORE-KNOWN, CORE-KNOWN-EXTRA, CORE-ACCESS, CORE-EXTRA, PORTAL-POI, PORTAL-PLAYERS and CORE-MAPS, and calls BR-TREE-RESET and FIGHT-RESET; WORLD-RESET calls L32-CACHE-RESET, BE-RESET and GEN-QUEUE-RESET. 133 copybooks of core/copy declare EXTERNAL records. Among those not emptied there: PJ-STATE (PROJSTATE.cpy, the thrown objects and the dragon's row, keyed by entity id), END-TRAVEL-STATE (ENDTRAVEL.cpy, per player row, keyed by the player's entity id), WC-STATE (WCSTATE.cpy, per mob row) and DG-STATE apart from its entity id (DRAGSTATE.cpy). Entity ids start again in a newly opened world.
>
> Not investigated: which of these records are emptied by other means (on first use, by an epoch or owner check), and what a player sees.
