---
spile: ticket
id: CC-0155
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0131, CC-0134]
  supersedes: []
implementation:
  branch: 020-lane-boatload
  pr:
---

# CC-0155: Boats and their rider are as they were after a world is loaded

## Summary
A boat that was in a world when it was saved is a boat again when the world is opened: it can be boarded and it takes damage as a boat does. A player who left the world while riding a boat rides that boat again on return.

## User Stories

### As a Player, I want to board a boat of a world I opened again
- Given a world saved with a boat in it
- When I open the world again and use the boat
- Then I ride it

### As a Player, I want a boat of a world I opened again to take hits as a boat does
- Given a world saved with a boat in it
- When I open the world again and hit the boat once with an empty hand in survival
- Then the boat is still there, with the damage of one hit

### As a Player, I want to come back riding the boat I left in
- Given I ride a boat alone
- When I save and leave the world and open it again
- Then I ride that boat

## Functional Requirements
- FR-001 (first and second story): an entity of a boat, raft, chest boat or chest raft type read from a saved world is a boat of the core as a newly placed one is (docs/protocol/45-entity-nbt-8-vehicles-projectiles-items.md section 4.1: the type carries everything; docs/protocol/44-residual-mob-questions-8-vehicles-and-projectiles.md sections 2 and 3.9).
- FR-002 (third story): a vehicle with exactly one player passenger is saved in that player's file as `RootVehicle` (`Attach`, `Entity`) and not in the chunk's entity list; on the player's join the vehicle is loaded after the player is placed and the player rides the entity `Attach` names (docs/protocol/45-entity-nbt-1-shared-model-and-entity-base.md sections 7.2 and 7.4; docs/protocol/45-entity-nbt-3-player-and-player-data.md sections 3.3 and 7 step 8).
- FR-003 (third story): a player who leaves while riding stops riding; when the root vehicle had exactly one player passenger the vehicle and its passengers leave the world with the player (45-3 section 3.3).

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-03 from a play-test (singleplayer): "boats are ghosty when you load a world with boats. If I'm in the boat I am under the boat when I return. These boats can't be mounted, and when you left click on them they disappear."
