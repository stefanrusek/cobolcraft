---
spile: ticket
id: CC-0098
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0103, CC-0104, CC-0105]
  supersedes: []
implementation:
  branch: 011-lane-mobsmooth
  pr:
---

# CC-0098: Mobs move in every frame

## Summary
A mob that walks in a standard world is drawn moving in every frame: its position, the direction its body faces, the direction its head faces and its leg swing change by equal amounts from frame to frame while it walks at a steady pace. The same holds for other players, and for boats, rafts, minecarts, experience orbs and fishing bobbers.

## User Stories

### As a Player, I want a walking mob to move in every frame
- Given a mob walking at a steady pace in a standard world
- When the game draws frames faster than 20 a second
- Then the mob is at a new place in every frame, each frame the same distance on from the last

### As a Player, I want a turning mob to turn in every frame
- Given a mob that turns its body and its head while it walks
- When the game draws frames faster than 20 a second
- Then its body and its head are turned a little further in every frame, each frame by the same angle

### As a Player, I want a walking mob's legs to swing evenly
- Given a mob walking at a steady pace
- When its legs are drawn
- Then the swing has the same strength in every client tick

## Functional Requirements
- FR-001 (all stories): the client moves an entity towards a received position and rotation as docs/protocol/44-residual-mob-questions-8-vehicles-and-projectiles.md section 15 describes: the stepped handler for every living entity but the shulker (15.5; 3 steps, 2 for the allay, the mannequin and the player), the linear handler for boats, rafts, minecarts, experience orbs and fishing bobbers (15.4), no handler for the other types (15.1).
- FR-002 (second story): Rotate Head turns a living entity's head over 3 client ticks (15.6.1).
- FR-003 (all stories): Teleport Entity to a position at most 64 blocks away is interpolated for a type with a handler; farther away the entity is there at once (15.2).
- FR-004 (all stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Operator play-test, 2026-12-01: "the mobs movement is choppy".
>
> Current behaviour, measured headless on origin/main 72ccdb8e by client/tests/acc_cc0098_mob_motion.cob (a cow of a standard world that gets Move Entity Pos Rot and Rotate Head every third client tick, 1229/4096 block and 22.5 degrees each; 5 frames a tick; the last 45 of 150 frames): 36 of the 45 frames draw the cow where the frame before drew it; the largest step of one frame is 0.18 block where an even walk is 0.02; body and head turn 13.5 degrees in one frame and 0 in 36; the walk animation speed goes between 0.1837 and 0.5102 where an even walk holds 0.4001. Log: /Users/stefanrusek/Code/gatefast-logs/mobsmooth/red-acc_cc0098_mob_motion.log.
>
> Cause: the client put a received position and rotation into the entity at once (client/src/entities-replica.cob) and drew it between the state one tick ago and that state (client/src/smooth.cob). The core sends a standard mob's movement on its type's update interval, every third tick (core/src/entities.cob ENTITY-MOVE; docs/protocol/18-mob-framework.md section 9.2; core/tests/test_mob_18_9_interval.cob), so the entity moved during one tick in three.
>
> Chosen values, not from the documents: a Teleport Entity to a position more than 64 blocks away puts the entity there at once and also ends an interpolation that is under way (44-8 section 15.2 says the entity is there at once and does not say what happens to a running interpolation); the stepped handler's queue holds 8 steps, and a step that arrives while 8 are queued takes the place of the last one, whose ticks grow by the new one's (44-8 section 15.5 gives the queue no bound).
>
> The replica row is longer than 1024 bytes with the interpolation state; the areas that keep a whole row for the local player's figure (client/src/local-figure.cob, entities-render.cob, preview.cob) are 2048 bytes.
>
> Operator recordings, 2026-12-01 (/Users/stefanrusek/Code/gatefast-logs/mobsmooth/videos/cc.mov, the client before this ticket's change, and mc.mov, the reference client at the same place). In 40 frames in a row of cc.mov (from 7.5 s, contact sheet cc_sheet_a.jpg) a sheep faces three directions about a quarter turn apart, each change from one frame to the next, and its place changes between frames 10 and 11 and between frames 26 and 27; in 40 frames in a row of mc.mov (from 7.2 s, mc_sheet_a.jpg) a sheep's place and direction change a little in every frame. With a steady camera, 48 of 85 frames of cc.mov (from 7.33 s) and 19 of 68 frames of mc.mov (from 7.12 s) equal the frame before at 96 x 54 pixels.
>
> Not part of this ticket, recorded in CC-0103: the body yaw of 44-8 section 15.7, the vehicle the local player rides, the shift of an interpolation target (15.3 (a)), the displays' teleport_duration, Entity Position Sync, the shulker's head turn, the stand-in entity types of a cobolcraft world, the entity hitboxes of F3+B, and the one yaw the core keeps for a mob's body and head.
