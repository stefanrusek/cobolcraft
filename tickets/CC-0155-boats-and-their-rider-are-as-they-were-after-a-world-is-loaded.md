---
spile: ticket
id: CC-0155
type: bug
status: closed
owner: stefanrusek
resolution: done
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

> [!NOTE]
> Build record (branch 020-lane-boatload, 2026-12-03).
>
> Cause found in the code and shown by the test before the change: (1) a saved boat was recreated on load as a mob (core/src/entity-data.cob ENTITY-NBT-ONE called MOB-SPAWN for every type from the first mob type on), so it had no boat state: Interact did not board it and an attack took the mob damage path and removed it with one hit; (2) the rider link was not saved or restored: no `RootVehicle` was written, a leaving rider stayed linked on the vehicle row, and the player was saved at the seat position (0.4125 below the boat's y) and came back there without riding.
>
> Change: a loaded boat, raft or chest variant is made as a placed one is (BOAT-LOAD); the vehicle of a lone rider is written as the rider's `RootVehicle` in both player-file layouts and left out of its chunk; a leaving rider stops riding and a lone rider's vehicle leaves with the player; on join the `RootVehicle` is loaded and ridden and Set Passengers is sent (core/src/rider-keep.cob, entity-data.cob, players.cob, play.cob, persist-world.cob, player-data.cob, player-keep.cob).
>
> Test: core/tests/acc_cc0155_boat_reload.cob, superflat and standard world: 28 of 38 cases failed before the change, 38 of 38 pass after it. It covers a boat and a tamed, saddled horse. core/tests/test_entity_nbt_3b.cob: its player now is out of the world while the first file is read and saved (setup only; expected values unchanged).
>
> Not built or not checked: the contents of a chest boat across a load; minecarts and other vehicles that are not mobs; a `RootVehicle` longer than 1024 bytes (CC-0159); two or more players on a server; the client window after a reload (operator play-test).
