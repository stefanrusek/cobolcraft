---
spile: ticket
id: CC-0132
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0131, CC-0103]
  supersedes: []
implementation:
  branch: 015-lane-boats
  pr:
---

# CC-0132: The boat I steer turns in every frame

## Summary
While a player steers a boat through a turn, the view and the boat turn in every frame, together, and a turn of the head past the limit is held at once.

## User Stories

### As a Player, I want a smooth turn in a boat
- Given I steer a boat and hold left or right
- When frames are drawn between two client ticks
- Then my view and the boat's model have turned a little more in every frame, by the same angle

### As a Player, I want my head held at the limit when I turn it
- Given I ride a boat
- When I turn my view more than 105 degrees from its bow
- Then the view is held at 105 degrees in that frame

## Functional Requirements
- FR-001 (first story): the yaw that the ride tick adds to the rider with the boat's deltaRotation (docs/protocol/44-residual-mob-questions-8-vehicles-and-projectiles.md sections 3.6 and 16.2) is drawn between the previous tick and the current one by the frame's partial tick, as the boat's model is (section 15.3: the previous-tick rotation).
- FR-002 (second story): the clamp of section 3.6 step 3 runs in every frame in which the rider may have turned (16.2: onPassengerTurned), and in the ride tick.
- FR-003 (both stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-02 from a play-test of the merged build: "straight is great. turning is choppy." Recording: "/Users/stefanrusek/Desktop/Screen Recording 2026-12-02 at 8.36.36 PM.mov"; frames in gatefast-logs/boats/frames-play/ (turn-60fps.jpg: 24 consecutive frames at 60 a second from 12.5 s, the view changes every third frame).
>
> Behaviour before this ticket (421b31b1), measured by client/tests/acc_cc0132_boat_turn_frames.cob through the real core with frames 10 ms apart: the boat's model turned in every frame (the replica's previous-tick yaw, SMOOTH-ENTITIES); the view (CAMERA-PLACE) took PL-YAW, which RIDE-SEAT (client/src/riding.cob) raised by deltaRotation once a tick, so the view stood still in 32 of 40 frames and stepped at each tick, against a boat that turned smoothly. The clamp ran in the ride tick only: a view 150 degrees from the bow stayed there until the next tick.

> [!NOTE]
> Built on branch 015-lane-boats (2026-12-02).
>
> Client: PL-RIDE-DYAW (client/copy/CLSTATE.cpy) keeps the yaw the last ride tick added; CAMERA-PLACE (client/src/camera.cob) draws the view (1 - partial tick) x that short of PL-YAW while the player steers a boat; RIDE-TURNED (client/src/riding.cob), called every frame after the look input (client/src/loop.cob), clamps at once.
> No draw and no upload is added. The block target (RAYCAST) and the packets keep the tick's yaw.
