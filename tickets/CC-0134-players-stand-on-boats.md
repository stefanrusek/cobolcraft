---
spile: ticket
id: CC-0134
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0131]
  supersedes: []
implementation:
  branch: 015-lane-boats
  pr:
---

# CC-0134: Players stand on boats

## Summary
A boat is solid for a player who does not ride it: the player stands and walks on it, steps up onto it from the ground, cannot walk through it, and after leaving a boat over water stands on top of it.

## User Stories

### As a Player, I want to stand on a boat
- Given a boat that I do not ride
- When I fall or step onto it
- Then I stand on top of its box and am on the ground

### As a Player, I want a boat to stop me
- Given a boat that I do not ride, beside me on the ground
- When I walk into its side
- Then I step up onto it when its top is at most 0.6 above my feet, and am stopped by it otherwise

### As a Player, I want to stand on the boat I left
- Given I ride a boat over water
- When I leave it
- Then I stand on top of the boat

## Functional Requirements
- FR-001 (all stories): the motion engine takes the boxes of the solid entities as colliders of a move, of the box-is-free tests and of the step-up heights, beside the block shapes (docs/protocol/59-player-movement-simulation.md sections 8.5.1, 8.5.3 and 8.5.6; 51 section 6.1 step 1).
- FR-002 (all stories): for a player the solid entities are the boats and rafts it does not ride (section 8.5.2).
- FR-003 (all stories): the client lists them from its replica for the local player's tick; the core lists them for its replay of a player's position packet and for the player's own tick, and counts a boat under the feet as support of a claimed ground flag (sections 8.5.4 and 8.5.5).
- FR-004 (all stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-02 from a play-test of the merged build: "players can stand on boats and dismounting should put me on the boat, instead I fall through it." Recording: "/Users/stefanrusek/Desktop/Screen Recording 2026-12-02 at 8.36.36 PM.mov" (its first seconds show the player under the boat it left).
>
> Behaviour before this ticket (711b96bb), measured by client/tests/acc_cc0134_stand_on_boat.cob through the real core: the motion engine (content/src/motion-move.cob: MOTION-AXIS, MOTION-COLLIDES-BOX, MOTION-STEP-UP) took block shapes and moving blocks only, on the client and in the core, so a player fell through a boat, walked through its side, and after CC-0131 put it on top of the boat it left fell into the water under it. The docs named entity colliders (51 section 6.1 step 1) and listed their rule as not read (59 Open question 3).

> [!NOTE]
> Built on branch 015-lane-boats (2026-12-02).
>
> Docs: 59 section 8.5 (entity colliders), a clean-room round.
> Engine (content): content/src/motion-entities.cob and content/copy/CTMENTITY.cpy (a list of collider boxes for the handle of one world access); content/src/motion-move.cob calls it in MOTION-AXIS, MOTION-COLLIDES-BOX and MOTION-STEP-UP (three calls, nothing else changed there). contract/copy/CTMWORLD.cpy is unchanged.
> Client: PHYS-ENTITY-COLLIDERS (client/src/physics-world.cob) lists the boats and rafts within 8 blocks that the player does not ride, at the start of PHYS-TICK and of RIDE-TICK; the client's world access has the handle -1 (it was 0, which the core's piston code uses).
> Core: BOAT-COLLIDERS and BOAT-UNDER-FEET (core/src/boat-dismount.cob), called by PLAYER-REPLAY (core/src/movement.cob), PLAYER-OWN-TICK (core/src/player-motion.cob) and MOVE-SUPPORTED (core/src/move-check.cob).
> No draw and no upload is added.
>
> Not built: the shulker and the happy ghast as colliders (8.5.2); a boat as the mover, other than the rise of the note below (a boat that moves sideways or down is not stopped by a player or by another boat, on the client's steered boat and in the core: 8.5.2, the vehicle rule); the search box of 8.5.1 (the client lists the boats within 8 blocks, the core those of the dimension); the sneak edge probe and the pose fit count a boat through MOTION-COLLIDES-BOX where the engine's callers use it. Nothing carries a player who stands on a moving boat (8.5.7: the reference does not either).

> [!NOTE]
> Added on branch 015-lane-boats (2026-12-02): a boat does not rise into a player who stands on it.
>
> Core: BOAT-MOVE (core/src/mob-21-boat.cob) ends the rise of a boat at the feet of a player of its dimension who does not ride it, whose box is over the boat's box and whose feet are at or above the boat's top, and sets the boat's vertical speed to 0 (59 section 8.5.2, the vehicle rule; the consequence is marked inferred there). The player counts when alive and no spectator; the "not on a climbable" term of `isPushable` is not built.
> Test: core/tests/test_boat_dismount.cob, the two cases "59 8.5.2" (before the change the first failed: observed 500500, expected 0; the second is the control and passed).
> Not built: the same collider in the boat's re-entry snap (44-8 section 3.4 step 1, 59 section 8.5.3 `floatBoat`), and for a boat that falls onto a player or moves sideways into one.

> [!NOTE]
> Added on branch 015-lane-boats (2026-12-02): the core refuses a position that enters a boat.
>
> Core: BOAT-COLLIDES-NEW (core/src/boat-dismount.cob), called at the end of MOVE-COLLIDES-NEW (core/src/movement.cob): a claimed box that overlaps the box of a boat the player does not ride, when the last accepted box did not, is answered with a teleport to the last accepted position (59 section 8.5.3, `isEntityCollidingWithAnythingNew`, both boxes shrunk by 9.999999747378752E-6).
> Test: core/tests/test_boat_dismount.cob, the two cases "59 8.5.3" (before the change the first failed: observed 90001, the position accepted; expected 103750; the second is the control and passed).
> Follow-up tickets: CC-0152 (shulkers and happy ghasts as colliders), CC-0153 (a boat as the mover against entities).
