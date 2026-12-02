---
spile: ticket
id: CC-0103
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0098, CC-0104, CC-0105]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0103: Entities turn and ride as the reference client draws them

## Summary
The vehicle the player rides, a display entity, a shulker's head and the hitboxes of F3+B are drawn at the place and rotation of the frame, and the entity types of a cobolcraft world move in every frame like those of a standard world.

## User Stories

### As a Player, I want the vehicle I ride to move in every frame
- Given the player rides a boat, a minecart or a mount
- When the vehicle moves
- Then it is at a new place in every frame

### As a Player, I want hitboxes where the entities are drawn
- Given F3+B shows the entity hitboxes
- When an entity moves
- Then its hitbox is drawn at the place the entity is drawn in that frame

## Functional Requirements
- FR-003 (first story): a vehicle the local player rides and does not steer is moved by its interpolation handler like any other entity (44-8 section 15.2: only a locally authoritative entity is left out); a vehicle the local player steers is moved by the client (44-8 section 3.5 and 18 section 8.4) and reported with Move Vehicle, and its movement packets only set the base of the position codec.
- FR-004 (summary): the client reads Entity Position Sync (05a) and applies it as 44-8 section 15.2 describes.
- FR-005 (summary): a display entity moves to a received position over its teleport_duration ticks with the linear handler (44-8 sections 15.1 and 15.4, 44-9 section 6.2.1).
- FR-006 (summary): Rotate Head of a shulker follows 44-8 section 15.6.1.
- FR-007 (summary): an interpolation target shifts by a movement of the entity between two handler ticks (44-8 section 15.3 (a)).
- FR-008 (summary): the stand-in entity types of a cobolcraft world have the handler of their kind (living: stepped).
- FR-009 (second story): HITBOX-MESH is built from the frame's positions.

## Notes
> [!NOTE]
> The head yaw the core keeps for a mob (FR-002 of this ticket as drafted) is CC-0104; the body yaw the client keeps for a living entity (FR-001 as drafted) is CC-0105. The requirement numbers FR-003 to FR-009 are kept.
>
> Current behaviour on branch 011-lane-mobsmooth after CC-0098. The client draws a living entity's body at the entity's yaw (EN-YAW; there is no body yaw). The core keeps one yaw per mob and sends it as the head yaw too (core/src/entities.cob, Add Entity "head yaw (= yaw)" and Rotate Head). In the operator's recording cc.mov of 2026-12-01 (/Users/stefanrusek/Code/gatefast-logs/mobsmooth/videos/, contact sheet cc_sheet_a.jpg, 40 frames from 7.5 s) a sheep's whole body faces the camera for 16 frames between two side views; in mc.mov (mc_sheet_a.jpg) a sheep's body turns a little in every frame.
>
> A scratch core measurement of 2026-12-01 (a sheep spawned by MOB-SPAWN in the test world of MS-TEST-OPEN, 600 core ticks; output /Users/stefanrusek/Code/gatefast-logs/mobsmooth/probe98.out): the sheep moved in ticks 42 to 47, 0.117 block in each; its yaw went from 0 to -90 degrees in tick 42 and to -82.3 in tick 47. The test was not kept.
>
> The movement packets of the vehicle the local player rides (PL-VEHICLE) apply at once and end a running interpolation (client/src/entities-replica.cob); the client sends no Move Vehicle. The client does not read packet 0x23 (Entity Position Sync). A display entity and a shulker have no handler; Rotate Head of a shulker applies at once. The rows of a cobolcraft world keep EN-IP-KIND 0. client/src/render-list.cob calls HITBOX-MESH after SMOOTH-ENTITIES 0, at the tick's positions.
