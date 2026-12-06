---
spile: ticket
id: CC-0131
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0130, CC-0103]
  supersedes: []
implementation:
  branch: 015-lane-boats
  pr:
---

# CC-0131: The player rides a boat

## Summary
A player who uses a boat sits in it, steers it with the movement keys and leaves it with the sneak key.

## User Stories

### As a Player, I want to get into a boat
- Given a boat within my reach that has a free seat, and I do not sneak
- When I use it
- Then I sit on its seat and my view turns to its bow

### As a Player, I want to steer the boat I sit in
- Given I am the first passenger of a boat
- When I hold forward, back, left or right
- Then the boat moves and turns as docs/protocol/44-residual-mob-questions-8-vehicles-and-projectiles.md section 3.5 says, I stay on its seat, and the server has the boat and me at the same place

### As a Player, I want to leave the boat
- Given I ride a boat
- When I press sneak
- Then the ride ends and I am at the boat's dismount location: on free ground 1.27 blocks the way I look when there is such ground, else on top of the boat

## Functional Requirements
- FR-001 (first story): on Set Passengers that names the local player the client keeps the player's place in the passenger list; a player new to a boat takes the boat's yaw (44-8 section 16.1).
- FR-002 (first and second story): while the vehicle is a boat or raft the client tick puts the player on the seat (boat position + seat point - (0, 0.6, 0)), with no movement of its own, and holds the player's yaw within 105 degrees of the boat's (section 16.2).
- FR-003 (second story): the boat whose first passenger is the local player is simulated by the client in the order of section 3.2 step 6 (status, floatBoat, controlBoat, move), with the inputs of the rider's tick before; movement packets for it only set the base of the position codec (sections 15.2 and 16.6).
- FR-004 (second story): each tick of a ride the client sends Paddle Boat (the first passenger), Move Player Rot, Move Vehicle (the first passenger) and no Move Player with a position (section 16.3).
- FR-005 (second story): a clientbound Move Vehicle snaps the steered boat when it is more than 9.999999747378752E-6 away and is answered with a Move Vehicle (section 16.5).
- FR-006 (third story): the sneak key is reported with Player Input; the ride ends on the client when Set Passengers no longer names the player (section 16.4).
- FR-008 (third story): the core puts a player who leaves a boat at the location of 44-8 section 16.10 and sends Player Position after Set Passengers (section 16.4 steps 4 to 6).
- FR-007 (all stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-02 from a play-test of the local merge bc36b61e (release build, world "New World (2)"): "I still can't get into boats"; earlier builds had the same fault.
>
> Behaviour before this ticket (bc36b61e), measured through the real core by client/tests/acc_cc0131_board_boat.cob: the client sent Interact, the core seated the player (BOAT-USE, core/src/mob-21-boat.cob) and sent Set Passengers, and the client kept the vehicle's id (PL-VEHICLE, client/src/hud-packets.cob, used for the mount hearts only). The client tick then ran the player's own movement (PHYS-TICK, client/src/loop.cob) and the Move Player selection: the player stayed where it stood (3 blocks from the seat in the test) and walked on, the core ignored its position reports (core/src/movement.cob), and no Move Vehicle was sent, so the boat never moved. The fault is on main; the lanes of the merge did not change it.

> [!NOTE]
> Built on branch 015-lane-boats (2026-12-02).
>
> Docs: 44-8 section 16 (the local player as a passenger), a clean-room round (commit 75b258a5).
> Client: client/src/riding.cob (RIDE-TICK, RIDE-SEND, RIDE-VEHICLE-READ and the boat's status, float, control and move), called from client/src/loop.cob in place of PHYS-TICK and CLP-MOVE-SEND while the vehicle is a boat or raft; client/src/hud-packets.cob (Set Passengers), client/src/proto-packet.cob (clientbound Move Vehicle), client/src/protocol-play.cob (CLP-MOVE-VEHICLE, CLP-PADDLE-BOAT), client/src/entities-replica.cob (the steered boat's movement packets set the codec base only; the boat of a passenger who does not steer is interpolated). This is FR-003 of CC-0103 for boats and rafts.
> Core: no change.
>
> Not built: the previous-tick yaw on boarding (16.1), the clamp at each mouse turn (the clamp runs once a tick), the hands-busy flag, bubble columns (3.7), the lily pad and the margin cells of the ground friction scan (3.3), the pushing and loading of other entities (3.2 step 10), the rider's Player Input flags other than shift. A vehicle that is no boat keeps the behaviour of before (its packets move it; the player is not seated and sends no Move Vehicle).
> At that commit (690233b2) the core ended a ride in place (MOB-RIDE-STOP, core/src/mob-18-ride.cob): no Player Position on leaving and no dismount location, so the player who left was at the seat, inside the boat's box, 0.4125 below the boat's origin.
> Not covered by a test: the statuses under water, under flowing water and in air and the re-entry from the air.

> [!NOTE]
> Follow-up of 2026-12-02 on the same branch: the overlay message of boarding (RIDE-OVERLAY: the text mount.onboard with the name of the sneak key, 16.1 step 5) and client/tests/acc_cc0131_boat_kinds.cob: a bamboo raft, an oak chest boat, the core's Move Vehicle correction (the raft's replica row is put 12 blocks off by the test) and the second seat (the core cannot seat a second player in a hosted test world, so that Set Passengers is built with the protocol encoders and read by the client). Minecarts and mounts are CC-0133.

> [!NOTE]
> The dismount location (2026-12-02, same branch). Docs: 44-8 section 16.10 (the escape vector, the two candidate cells, the floor height, the poses, the fallback), a second clean-room round; the old text of 3.9 named the wrong cell for the water test.
> Core: core/src/boat-dismount.cob (BOAT-FLOOR-HEIGHT, BOAT-DISMOUNT-POINT, BOAT-LEAVE), called when the shift key ends a ride in a boat (MOB-RIDE-INPUT, core/src/mob-18-ride.cob) and when a boat under water for 60 ticks ejects its riders (BOAT-STEP, core/src/mob-21-boat.cob): Player Position after Set Passengers, the position absolute and every other relative flag set. contract/copy/COREAPI.cpy is unchanged.
> Tests: core/tests/test_boat_dismount.cob; the leaving cases of client/tests/acc_cc0131_board_boat.cob (over water: the top of the boat's box; on land: 1.2722768 ahead on the ground, and the core has the player there).
> Not built: the pose the rule sets (the core's pose update chooses the pose), the world border of the test, the Player Position of boarding (16.1 step 2), the location of a rider whose boat is destroyed (16.4 step 5: BOAT-HURT ends that ride in place). A vehicle that is no boat still ends its ride in place (CC-0133).
