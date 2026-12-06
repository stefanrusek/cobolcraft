---
spile: ticket
id: CC-0153
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0134]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0153: A moving boat is stopped by entities

## Summary
A boat that moves is stopped by every entity that is solid or pushable and is not its passenger: another boat, a minecart, a mob, a player who does not ride it.

## User Stories

### As a Player, I want my boat to be stopped by another boat
- Given I steer a boat toward another boat
- When the boxes meet
- Then my boat stops at the other boat's box

### As a Player, I want a boat not to move into me
- Given a boat that I do not ride
- When it drifts, falls or is put on the water surface at my place
- Then it stops at my box

## Functional Requirements
- FR-001 (all stories): the boat's move takes as colliders the entities of the vehicle rule (docs/protocol/59-player-movement-simulation.md section 8.5.2: solid for the boat or pushable, and not a passenger of the same vehicle; `isPushable` with its replacements), on the client for the boat the local player steers and in the core for every boat it moves (section 8.5.5).
- FR-002 (second story): the boat's snap to the water surface tests the same colliders (section 8.5.3, `floatBoat`; 44-residual-mob-questions-8-vehicles-and-projectiles.md section 3.4 step 1).

## Notes
> [!NOTE]
> State on branch 015-lane-boats (2026-12-02), after CC-0134: the core's BOAT-MOVE (core/src/mob-21-boat.cob) ends a boat's rise at the feet of a player who stands on it (alive, no spectator; the "not on a climbable" term of `isPushable` is not built). Sideways and downward it tests blocks only, as does the re-entry snap of BOAT-FLOAT and the client's RIDE-MOVE (client/src/riding.cob).
