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
  relates_to: [CC-0098]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0103: Entities turn and ride as the reference client draws them

## Summary
A mob turns its head towards what it looks at while its body keeps facing the way it walks, and the body turns a part of the way each tick. The vehicle the player rides, a display entity, a shulker's head and the hitboxes of F3+B are drawn at the place and rotation of the frame, and the entity types of a cobolcraft world move in every frame like those of a standard world.

## User Stories

### As a Player, I want a mob to turn its head without its body
- Given a mob that stands and looks at the player
- When the player walks around it
- Then its head follows the player and its body follows the head only as docs/protocol/44-residual-mob-questions-8-vehicles-and-projectiles.md section 15.7 describes

### As a Player, I want a mob's body to turn over several ticks
- Given a mob that starts to walk in a new direction
- When it is drawn
- Then its body turns three tenths of the remaining way each client tick and stays within 50 degrees of the entity's yaw

### As a Player, I want the vehicle I ride to move in every frame
- Given the player rides a boat, a minecart or a mount
- When the vehicle moves
- Then it is at a new place in every frame

### As a Player, I want hitboxes where the entities are drawn
- Given F3+B shows the entity hitboxes
- When an entity moves
- Then its hitbox is drawn at the place the entity is drawn in that frame

## Functional Requirements
- FR-001 (second story): the client keeps a body yaw per living entity and turns it each client tick as 44-8 section 15.7 steps 1 to 4 describe (towards the walking direction when the entity moved more than 0.05 block in the tick, to the entity's yaw while it swings, three tenths of the difference a tick, within 50 degrees of the entity's yaw); a new living entity's body yaw is the head yaw of its Add Entity; the model is drawn at the body yaw of the frame and the head relative to it (15.7, the renderer's values, with the rule for the rider of a living vehicle).
- FR-002 (first story): the core keeps a head yaw apart from the yaw of a mob and sends it in Rotate Head (18-mob-framework.md, the look control and the body rotation control); a look turns the head, and the body follows by the rules of the body rotation control.
- FR-003 (third story): a vehicle the local player rides and does not steer is moved by its interpolation handler like any other entity (44-8 section 15.2: only a locally authoritative entity is left out); a vehicle the local player steers is moved by the client (44-8 section 3.5 and 18 section 8.4) and reported with Move Vehicle, and its movement packets only set the base of the position codec.
- FR-004 (summary): the client reads Entity Position Sync (05a) and applies it as 44-8 section 15.2 describes.
- FR-005 (summary): a display entity moves to a received position over its teleport_duration ticks with the linear handler (44-8 sections 15.1 and 15.4, 44-9 section 6.2.1).
- FR-006 (summary): Rotate Head of a shulker follows 44-8 section 15.6.1.
- FR-007 (summary): an interpolation target shifts by a movement of the entity between two handler ticks (44-8 section 15.3 (a)).
- FR-008 (summary): the stand-in entity types of a cobolcraft world have the handler of their kind (living: stepped).
- FR-009 (fourth story): HITBOX-MESH is built from the frame's positions.

## Notes
> [!NOTE]
> Current behaviour on branch 011-lane-mobsmooth after CC-0098. The client draws a living entity's body at the entity's yaw (EN-YAW; there is no body yaw). The core keeps one yaw per mob and sends it as the head yaw too (core/src/entities.cob, Add Entity "head yaw (= yaw)" and Rotate Head). In the operator's recording cc.mov of 2026-12-01 (/Users/stefanrusek/Code/gatefast-logs/mobsmooth/videos/, contact sheet cc_sheet_a.jpg, 40 frames from 7.5 s) a sheep's whole body faces the camera for 16 frames between two side views; in mc.mov (mc_sheet_a.jpg) a sheep's body turns a little in every frame.
>
> A scratch core measurement of 2026-12-01 (a sheep spawned by MOB-SPAWN in the test world of MS-TEST-OPEN, 600 core ticks; output /Users/stefanrusek/Code/gatefast-logs/mobsmooth/probe98.out): the sheep moved in ticks 42 to 47, 0.117 block in each; its yaw went from 0 to -90 degrees in tick 42 and to -82.3 in tick 47. The test was not kept.
>
> The movement packets of the vehicle the local player rides (PL-VEHICLE) apply at once and end a running interpolation (client/src/entities-replica.cob); the client sends no Move Vehicle. The client does not read packet 0x23 (Entity Position Sync). A display entity and a shulker have no handler; Rotate Head of a shulker applies at once. The rows of a cobolcraft world keep EN-IP-KIND 0. client/src/render-list.cob calls HITBOX-MESH after SMOOTH-ENTITIES 0, at the tick's positions.
