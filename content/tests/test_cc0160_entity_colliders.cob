*> Implementation test of the entity colliders of the motion engine (content/src/motion-entities.cob; CC-0160) through the engine's
*> own entry points (MOTION-MOVE, MOTION-AXIS, MOTION-COLLIDES-BOX, MOTION-CAN-FALL of content/src/motion-move.cob), over the test
*> world of content/tests/MOWORLD.cpy with the standard set. Every expected value is worked from
*> docs/protocol/59-player-movement-simulation.md section 8.5 (and docs/protocol/51-block-shapes.md section 6.1 for the step):
*>   8.5 "Worked (computed): falling onto a boat" and "walking onto a boat on the ground": positions, collided movement, flags,
*>     supporting block, landing.
*>   8.5.1 rule 3 (the candidates are the entities of the level), rule 6 (a box with an edge under 1.0E-7 stops nothing; an empty
*>     list stops nothing).
*>   8.5.3 (in the axis clipping an entity box behaves as one box of a block shape, tolerance 1.0E-7; the pose fit and the sneak
*>     edge probe count entity colliders).
*>   8.5.4 (standing on an entity: on ground, empty supporting block; a sideways stop is a horizontal collision).
*>   8.5.6 (step-up onto an entity: the top of a collider at most 0.6 above the feet is a candidate height; higher is a wall).
*> The player is 0.6 wide and 1.8 high (53 section 2.1). The level of the test is the world access handle 7; 8 is another level.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-CC0160-ENTITY-COLLIDERS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 EC-LEVEL               BINARY-LONG VALUE 7.
 01 EC-OTHER               BINARY-LONG VALUE 8.
 01 EC-SLAB                BINARY-LONG.
 01 EC-BOX.
    05 EC-B                FLOAT-LONG OCCURS 6 TIMES.
 01 EC-AXIS                BINARY-LONG.
 01 EC-DIST                FLOAT-LONG.
 01 EC-BLOCKED             BINARY-LONG.
 01 EC-FX                  FLOAT-LONG.
 01 EC-FY                  FLOAT-LONG.
 01 EC-FZ                  FLOAT-LONG.
 01 EC-HALF                FLOAT-LONG VALUE 0.3.
 01 EC-HEIGHT              FLOAT-LONG VALUE 1.8.
 01 EC-HIT                 BINARY-LONG.
 01 EC-ZERO-X              FLOAT-LONG VALUE 0.
 01 EC-ZERO-Z              FLOAT-LONG VALUE 0.
 01 EC-DROP                FLOAT-LONG VALUE 0.6.
 01 EC-FALL                BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE EC-LEVEL TO MW-HANDLE
     MOVE "stone_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS EC-SLAB
     MOVE MO-KIND-OWN TO WS-MKIND

*>   8.5 worked, falling onto a boat. Player at (10.5, 63.2, 10.5), not on the ground, m = (0, -0.5, 0). Boat box x 9.8125 to
*>   11.1875, y 62.523 to 63.0855, z 9.8125 to 11.1875. No block shape above y 62.523: a bottom slab (top 62.5) lies in the legacy
*>   cell (10, 62, 10). Step 2: the gap is 63.2 - 63.0855 = 0.1145, r = (0, -0.1145, 0). Step 4: the feet at 63.0855. Step 5:
*>   horizontalCollision false, verticalCollision true, onGround true. Step 6: the supporting block is empty, onGroundNoBlocks true.
*>   Step 7: the fall distance at the landing is 0.1145, the block of the landing is that of the legacy cell (63.0855 - 0.2 =
*>   62.8855: cell (10, 62, 10)), the distance is then 0. Step 8: the stored vy becomes 0.
     CALL "TEST-MOWORLD-RESET"
     MOVE 10 TO WS-CX
     MOVE 62 TO WS-CY
     MOVE 10 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ EC-SLAB
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM ADD-AIR-BOAT
     PERFORM FALL-HALF
     MOVE "cc0160 colliders: 59 8.5 worked fall onto a boat: the feet stop on the boat's top, y 63.0855" TO TL-CASE
     MOVE 63.0855 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked fall onto a boat: the collided movement's y is -0.1145 (the gap)" TO TL-CASE
     MOVE -0.1145 TO WS-WANT
     MOVE MO-MOVE-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked fall step 5: horizontal 0, vertical 1, on ground 1 (011)" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     PERFORM FLAGS-N
     MOVE "cc0160 colliders: 59 8.5 worked fall step 6 (8.5.4): supporting block empty, the no-block flag 1 (01)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM SUPPORT-N
     MOVE "cc0160 colliders: 59 8.5 worked fall step 7: the move reports a landing" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "cc0160 colliders: 59 8.5 worked fall step 7: the fall distance at the landing is 0.1145" TO TL-CASE
     MOVE 0.1145 TO WS-WANT
     MOVE MO-LAND-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked fall step 7 (8.5.4): the landing block is the legacy cell's (10, 62, 10), the slab" TO TL-CASE
     MOVE EC-SLAB TO TL-EXPECTED-N
     MOVE MO-LAND-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "cc0160 colliders: 59 8.5 worked fall step 7: the fall distance is 0 after the landing" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked fall step 8: the stored vy becomes 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR

*>   8.5.1 rule 6, last sentence: an empty candidate list gives the empty list. The same fall with no collider: r = (0, -0.5, 0),
*>   the player ends at y 62.7 (the last paragraph of the worked example).
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM FALL-HALF
     MOVE "cc0160 colliders: 59 8.5.1 rule 6: an emptied list stops nothing: the same fall ends at y 62.7" TO TL-CASE
     MOVE 62.7 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.1 rule 6: an emptied list: horizontal 0, vertical 0, on ground 0 (000)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM FLAGS-N

*>   8.5.1 rule 6: a box with any edge shorter than 1.0E-7 gives an empty shape (it stops nothing). The boat's footprint with the
*>   top plane only, 5.0E-8 thick (y 63.0855 to 63.08550005): the fall is not stopped, y 62.7.
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM SET-AIR-BOAT
     MOVE 63.0855 TO EC-B(2)
     MOVE 63.08550005 TO EC-B(5)
     CALL "MOTION-ENTITIES-ADD" USING EC-LEVEL EC-BOX
     PERFORM FALL-HALF
     MOVE "cc0160 colliders: 59 8.5.1 rule 6: a box 5.0E-8 thick in y is an empty shape: the fall ends at y 62.7" TO TL-CASE
     MOVE 62.7 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
*>   The same rule beside a full box: the thin box is left out and the boat listed after it still stops the fall at 63.0855.
     PERFORM ADD-AIR-BOAT
     PERFORM FALL-HALF
     MOVE "cc0160 colliders: 59 8.5.1 rule 6: the boat listed after the thin box still stops the fall at y 63.0855" TO TL-CASE
     MOVE 63.0855 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR

*>   8.5.1 rule 3: the candidates are the entities of the level. A boat of another level (handle 8) listed while the list is that
*>   of level 7 is no collider of level 7: the fall ends at y 62.7.
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM SET-AIR-BOAT
     CALL "MOTION-ENTITIES-ADD" USING EC-OTHER EC-BOX
     PERFORM FALL-HALF
     MOVE "cc0160 colliders: 59 8.5.1 rule 3: a boat of another level is not listed for this level: the fall ends at y 62.7" TO TL-CASE
     MOVE 62.7 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
*>   The boat of level 7 is no collider for a mover of level 8 (the world access handle 8): the fall ends at y 62.7.
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM ADD-AIR-BOAT
     MOVE EC-OTHER TO MW-HANDLE
     PERFORM FALL-HALF
     MOVE EC-LEVEL TO MW-HANDLE
     MOVE "cc0160 colliders: 59 8.5.1 rule 3: a mover of another level is not stopped by this level's boat: y 62.7" TO TL-CASE
     MOVE 62.7 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR

*>   8.5 worked, walking onto a boat on the ground (8.5.6; 51 section 6.1). Full blocks with tops at y 63 (cells y 62). Player on
*>   the ground at (9.4, 63, 10.5), box x 9.1 to 9.7. Boat box x 9.8125 to 11.1875, y 63.0 to 63.5625, z 9.8125 to 11.1875.
*>   m = (0.2, -0.0784, 0). Step 2: r = (0.1125, 0, 0). Step 4: candidates {0.5625}. Steps 5, 6: v = (0.2, 0.5625, 0) wins.
*>   Step 7: the position (9.6, 63.5625, 10.5). Step 8: horizontalCollision false, verticalCollision true, onGround true.
*>   Step 9: the supporting block is empty, onGroundNoBlocks true.
     PERFORM LAY-FLOOR
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM SET-GROUND-BOAT
     CALL "MOTION-ENTITIES-ADD" USING EC-LEVEL EC-BOX
     PERFORM STAND-WEST
     MOVE -0.0784 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "cc0160 colliders: 59 8.5 worked walk onto a boat step 7 (8.5.6): the full 0.2 is moved, x 9.6" TO TL-CASE
     MOVE 9.6 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked walk onto a boat step 7 (8.5.6): the feet are on the boat's top, y 63.5625" TO TL-CASE
     MOVE 63.5625 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked walk step 6: the collided movement's x is 0.2" TO TL-CASE
     MOVE 0.2 TO WS-WANT
     MOVE MO-MOVE-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked walk step 6: the collided movement's y is 0.5625 (the candidate height)" TO TL-CASE
     MOVE 0.5625 TO WS-WANT
     MOVE MO-MOVE-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked walk step 8, m.y -0.0784: horizontal 0, vertical 1, on ground 1 (011)" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     PERFORM FLAGS-N
     MOVE "cc0160 colliders: 59 8.5 worked walk step 9 (8.5.4): supporting block empty, the no-block flag 1 (01)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM SUPPORT-N

*>   Step 8, second sentence: with m.y = 0 the collided movement is the same, the vertical flags are true and false and onGround is
*>   false for this tick; the next tick's downward movement lands on the boat and sets it.
     PERFORM STAND-WEST
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "cc0160 colliders: 59 8.5 worked walk step 8, m.y 0: the same step, y 63.5625" TO TL-CASE
     MOVE 63.5625 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked walk step 8, m.y 0: horizontal 0, vertical 1, on ground 0 (010)" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     PERFORM FLAGS-N
     MOVE 0 TO WS-V(1) WS-V(3)
     MOVE -0.0784 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "cc0160 colliders: 59 8.5 worked walk step 8: the next downward movement is stopped by the boat's top, y 63.5625" TO TL-CASE
     MOVE 63.5625 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5 worked walk step 8: that movement lands: horizontal 0, vertical 1, on ground 1 (011)" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     PERFORM FLAGS-N

*>   8.5.4 and 8.5.3: standing on the boat (the feet only touch its top, tolerance 1.0E-7 on the other axes), the player walks on:
*>   m = (0.2, -0.0784, 0) from (9.6, 63.5625, 10.5) moves the full 0.2 and stays on the ground at the boat's top.
     MOVE 0.2 TO WS-V(1)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "cc0160 colliders: 59 8.5.3: the boat under the feet does not stop a sideways move: x 9.6 to 9.8" TO TL-CASE
     MOVE 9.8 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.4: walking on the boat the feet stay at its top, y 63.5625" TO TL-CASE
     MOVE 63.5625 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.4: walking on the boat: horizontal 0, vertical 1, on ground 1 (011)" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     PERFORM FLAGS-N

*>   8.5.6, last sentence: a collider whose top is more than 0.6 above the feet is a wall (no candidate at or below H). The boat's
*>   footprint with the top at 63.7 (0.7 above the feet): r = (0.1125, 0, 0) stays, x 9.5125, y 63. 8.5.4: a sideways stop by an
*>   entity box sets horizontalCollision as a wall does; restitution (8.2): the collided axis loses its speed.
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM SET-GROUND-BOAT
     MOVE 63.7 TO EC-B(5)
     CALL "MOTION-ENTITIES-ADD" USING EC-LEVEL EC-BOX
     PERFORM STAND-WEST
     MOVE -0.0784 TO WS-V(2)
     MOVE 0.2 TO MO-VX
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "cc0160 colliders: 59 8.5.6: a collider top 0.7 above the feet is a wall: x stops at the gap, 9.5125" TO TL-CASE
     MOVE 9.5125 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.6: a collider top 0.7 above the feet: no step, y 63" TO TL-CASE
     MOVE 63 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.6: the wall: the collided movement's x is 0.1125" TO TL-CASE
     MOVE 0.1125 TO WS-WANT
     MOVE MO-MOVE-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.4: a sideways stop by an entity box: horizontal 1, vertical 1, on ground 1 (111)" TO TL-CASE
     MOVE 111 TO TL-EXPECTED-N
     PERFORM FLAGS-N
     MOVE "cc0160 colliders: 59 8.5.4 (8.2): the stopped x axis loses its speed, vx 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR

*>   8.5.1 rule 6 on a horizontal axis: the boat's west face only, 5.0E-8 thick in x (9.8125 to 9.81250005), stops nothing: the
*>   full 0.2 is moved on the floor, x 9.6, y 63, no horizontal collision.
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM SET-GROUND-BOAT
     MOVE 9.81250005 TO EC-B(4)
     CALL "MOTION-ENTITIES-ADD" USING EC-LEVEL EC-BOX
     PERFORM STAND-WEST
     MOVE -0.0784 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "cc0160 colliders: 59 8.5.1 rule 6: a box 5.0E-8 thick in x is an empty shape: the walk moves the full 0.2, x 9.6" TO TL-CASE
     MOVE 9.6 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.1 rule 6: the thin box in x: horizontal 0, vertical 1, on ground 1 (011), on the floor" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     PERFORM FLAGS-N

*>   8.5.1 rule 3 with the step (8.5.6): the boat of level 7 gives a mover of level 8 neither a stop nor a candidate height. A
*>   full block in the cell (10, 63, 10) (x 10 to 11, y 63 to 64). The mover of level 8 at (9.4, 63, 10.5) on the ground,
*>   m = (0.5, -0.0784, 0): the boat does not stop it; the block stops it after 10 - 9.7 = 0.3; the block's candidate height is
*>   1.0 > 0.6 and the boat's top is no candidate: no step, x 9.7, y 63. (With the boat as a collider the stop would be at 0.1125
*>   and the candidate 0.5625 would win with 0.3: y 63.5625.)
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM SET-GROUND-BOAT
     CALL "MOTION-ENTITIES-ADD" USING EC-LEVEL EC-BOX
     MOVE 10 TO WS-CX
     MOVE 63 TO WS-CY
     MOVE 10 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     MOVE EC-OTHER TO MW-HANDLE
     PERFORM STAND-WEST
     MOVE 0.5 TO WS-V(1)
     MOVE -0.0784 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE EC-LEVEL TO MW-HANDLE
     MOVE "cc0160 colliders: 59 8.5.1 rule 3: a mover of another level passes the boat's side and stops at the block, x 9.7" TO TL-CASE
     MOVE 9.7 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.6, 8.5.1 rule 3: another level's boat gives no candidate height: no step, y 63" TO TL-CASE
     MOVE 63 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
*>   The mover of level 7 in the same place: the boat stops it at 0.1125; the candidate 0.5625 moves 0.3 (to the block's side,
*>   which is 0.4375 higher than the feet on the boat), 0.09 > 0.01265625: the step wins, (9.7, 63.5625).
     PERFORM STAND-WEST
     MOVE 0.5 TO WS-V(1)
     MOVE -0.0784 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "cc0160 colliders: 59 8.5.6: this level's mover steps onto the boat and stops at the block behind it, x 9.7" TO TL-CASE
     MOVE 9.7 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.6: this level's mover ends on the boat's top, y 63.5625" TO TL-CASE
     MOVE 63.5625 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.6: stepped and stopped by the block: horizontal 1, vertical 1, on ground 1 (111)" TO TL-CASE
     MOVE 111 TO TL-EXPECTED-N
     PERFORM FLAGS-N

*>   8.5.3: in the axis clipping an entity box behaves exactly as one box of a block shape, same tolerance (1.0E-7 on the other
*>   two axes; 51 section 6). No blocks. One collider K: x 2 to 3, y 64 to 65, z 0 to 1. One axis at a time (MOTION-AXIS).
     CALL "TEST-MOWORLD-RESET"
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     PERFORM SET-K
     CALL "MOTION-ENTITIES-ADD" USING EC-LEVEL EC-BOX
     PERFORM NEW-PLAYER
*>   Toward -x: the player at (3.5, 64, 0.5), box x 3.2 to 3.8, asks -0.5: the gap to K's east face is 0.2: x 3.3, stopped.
     MOVE 3.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO EC-AXIS
     MOVE -0.5 TO EC-DIST
     CALL "MOTION-AXIS" USING MO-STATE MW-WORLD EC-AXIS EC-DIST EC-BLOCKED
     MOVE "cc0160 colliders: 59 8.5.3 clip toward -x: the box is clipped to the gap 0.2, x 3.5 to 3.3" TO TL-CASE
     MOVE 3.3 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.3 clip toward -x: the move was stopped short (blocked 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE EC-BLOCKED TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   Touching K's east face and asking -0.5 again: the gap is 0, nothing is moved.
     CALL "MOTION-AXIS" USING MO-STATE MW-WORLD EC-AXIS EC-DIST EC-BLOCKED
     MOVE "cc0160 colliders: 59 8.5.3 clip: a box touching the collider's face moves 0 toward it, x stays 3.3" TO TL-CASE
     MOVE 3.3 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.3 clip: touching and moving toward: stopped short (blocked 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE EC-BLOCKED TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   Touching K's east face and asking +0.5 (away): free.
     MOVE 0.5 TO EC-DIST
     CALL "MOTION-AXIS" USING MO-STATE MW-WORLD EC-AXIS EC-DIST EC-BLOCKED
     MOVE "cc0160 colliders: 59 8.5.3 clip: a box touching the collider's face moves away in full, x 3.3 to 3.8" TO TL-CASE
     MOVE 3.8 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.3 clip: moving away: not stopped (blocked 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE EC-BLOCKED TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   The tolerance on the other axes: the player at (3.5, 64, 1.3), box z 1.0 to 1.6, only touches K's south face (z 1): K does
*>   not stop its move of -1.0 along x.
     MOVE 3.5 TO MO-X
     MOVE 1.3 TO MO-Z
     MOVE -1 TO EC-DIST
     CALL "MOTION-AXIS" USING MO-STATE MW-WORLD EC-AXIS EC-DIST EC-BLOCKED
     MOVE "cc0160 colliders: 59 8.5.3 clip tolerance: a box only touching the collider in z passes it along x, 3.5 to 2.5" TO TL-CASE
     MOVE 2.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.3 clip tolerance: touching in z: not stopped (blocked 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE EC-BLOCKED TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   Toward +x from the west: the player at (1.2, 64, 0.5), box x 0.9 to 1.5, asks +1.0: the gap to K's west face is 0.5: x 1.7.
     MOVE 1.2 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 1 TO EC-DIST
     CALL "MOTION-AXIS" USING MO-STATE MW-WORLD EC-AXIS EC-DIST EC-BLOCKED
     MOVE "cc0160 colliders: 59 8.5.3 clip toward +x: the box is clipped to the gap 0.5, x 1.2 to 1.7" TO TL-CASE
     MOVE 1.7 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.3 clip toward +x: stopped short (blocked 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE EC-BLOCKED TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   Upward under K: the player at (2.5, 62, 0.5), box y 62 to 63.8, asks +0.5: the gap to K's bottom (64) is 0.2: y 62.2.
     MOVE 2.5 TO MO-X
     MOVE 62 TO MO-Y
     MOVE 2 TO EC-AXIS
     MOVE 0.5 TO EC-DIST
     CALL "MOTION-AXIS" USING MO-STATE MW-WORLD EC-AXIS EC-DIST EC-BLOCKED
     MOVE "cc0160 colliders: 59 8.5.3 clip upward: the head is stopped by the collider's bottom, y 62 to 62.2" TO TL-CASE
     MOVE 62.2 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.3 clip upward: stopped short (blocked 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE EC-BLOCKED TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   A collider the box already overlaps has no face ahead of the box: the player at (2.5, 64, 0.5), box x 2.2 to 2.8 inside K,
*>   asks +1.0 along x and moves it in full (as inside a box of a block shape).
     MOVE 64 TO MO-Y
     MOVE 1 TO EC-AXIS
     MOVE 1 TO EC-DIST
     CALL "MOTION-AXIS" USING MO-STATE MW-WORLD EC-AXIS EC-DIST EC-BLOCKED
     MOVE "cc0160 colliders: 59 8.5.3 clip: a collider the box already overlaps does not stop it, x 2.5 to 3.5" TO TL-CASE
     MOVE 3.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "cc0160 colliders: 59 8.5.3 clip: already overlapped: not stopped (blocked 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE EC-BLOCKED TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   8.5.3, the pose fit: the pose box itself must overlap the collider; a boat touching the feet or the head does not prevent a
*>   pose, a boat overlapping the pose box does. K as above; the standing box (0.6 wide, 1.8 high) at x 2.5, z 0.5.
     MOVE 2.5 TO EC-FX
     MOVE 0.5 TO EC-FZ
     MOVE 65 TO EC-FY
     MOVE "cc0160 colliders: 59 8.5.3 pose fit: the feet touch the collider's top (y 65): the box is free" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM HIT-N
     MOVE 62.2 TO EC-FY
     MOVE "cc0160 colliders: 59 8.5.3 pose fit: the head touches the collider's bottom (feet 62.2, top 64): the box is free" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM HIT-N
     MOVE 64.5 TO EC-FY
     MOVE "cc0160 colliders: 59 8.5.3 pose fit: the feet inside the collider (y 64.5): the box is not free" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM HIT-N
     MOVE 62.7 TO EC-FY
     MOVE "cc0160 colliders: 59 8.5.3 pose fit: the head inside the collider (feet 62.7, top 64.5): the box is not free" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM HIT-N
     MOVE 3.3 TO EC-FX
     MOVE 64.5 TO EC-FY
     MOVE "cc0160 colliders: 59 8.5.3 pose fit: the box beside the collider, touching its east face (x 3.0): free" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM HIT-N
*>   8.5.1 rule 3: for a box of another level (handle 8) the collider of level 7 does not exist: the overlapping box is free.
     MOVE 2.5 TO EC-FX
     MOVE EC-OTHER TO MW-HANDLE
     MOVE "cc0160 colliders: 59 8.5.1 rule 3, 8.5.3: a box of another level overlapping this level's collider is free" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM HIT-N
     MOVE EC-LEVEL TO MW-HANDLE
     MOVE "cc0160 colliders: 59 8.5.3: the same box in this level is not free" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM HIT-N

*>   8.5.3, the sneak edge probe (53 section 5.2: the footprint, from the feet down by the drop): an entity collider inside the
*>   probe counts as ground exactly as a block does. No blocks. The player over K at x 2.5, z 0.5, the drop 0.6.
     PERFORM NEW-PLAYER
     MOVE 2.5 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 65.5 TO MO-Y
     MOVE "cc0160 colliders: 59 8.5.3 edge probe: feet 65.5, the collider's top (65) is within the drop 0.6: cannot fall" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM FALL-N
     MOVE 65.7 TO MO-Y
     MOVE "cc0160 colliders: 59 8.5.3 edge probe: feet 65.7, the collider's top is 0.7 below, past the drop: can fall" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM FALL-N
     MOVE 65.5 TO MO-Y
     CALL "MOTION-ENTITIES-CLEAR" USING EC-LEVEL
     MOVE "cc0160 colliders: 59 8.5.3 edge probe: feet 65.5 with the list emptied: nothing below, can fall" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM FALL-N
     STOP RUN.

*> The boat of the worked fall in EC-BOX: x 9.8125 to 11.1875, y 62.523 to 63.0855, z 9.8125 to 11.1875.
 SET-AIR-BOAT.
     MOVE 9.8125 TO EC-B(1) EC-B(3)
     MOVE 11.1875 TO EC-B(4) EC-B(6)
     MOVE 62.523 TO EC-B(2)
     MOVE 63.0855 TO EC-B(5).

 ADD-AIR-BOAT.
     PERFORM SET-AIR-BOAT
     CALL "MOTION-ENTITIES-ADD" USING EC-LEVEL EC-BOX.

*> The boat of the worked walk in EC-BOX: x 9.8125 to 11.1875, y 63.0 to 63.5625, z 9.8125 to 11.1875.
 SET-GROUND-BOAT.
     MOVE 9.8125 TO EC-B(1) EC-B(3)
     MOVE 11.1875 TO EC-B(4) EC-B(6)
     MOVE 63 TO EC-B(2)
     MOVE 63.5625 TO EC-B(5).

*> The collider K in EC-BOX: x 2 to 3, y 64 to 65, z 0 to 1.
 SET-K.
     MOVE 2 TO EC-B(1)
     MOVE 64 TO EC-B(2)
     MOVE 0 TO EC-B(3)
     MOVE 3 TO EC-B(4)
     MOVE 65 TO EC-B(5)
     MOVE 1 TO EC-B(6).

*> The worked fall: a new player at (10.5, 63.2, 10.5), not on the ground, vy -0.5, moved by (0, -0.5, 0).
 FALL-HALF.
     PERFORM NEW-PLAYER
     MOVE 10.5 TO MO-X
     MOVE 63.2 TO MO-Y
     MOVE 10.5 TO MO-Z
     MOVE -0.5 TO MO-VY
     MOVE 0 TO WS-V(1) WS-V(3)
     MOVE -0.5 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND.

*> The floor of the worked walk: an emptied world with full blocks in the cells x 8 to 11, y 62, z 9 to 11 (tops at y 63).
 LAY-FLOOR.
     CALL "TEST-MOWORLD-RESET"
     MOVE 62 TO WS-CY
     PERFORM VARYING WS-CX FROM 8 BY 1 UNTIL WS-CX > 11
         PERFORM VARYING WS-CZ FROM 9 BY 1 UNTIL WS-CZ > 11
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
         END-PERFORM
     END-PERFORM.

*> The start of the worked walk: a new player on the ground at (9.4, 63, 10.5); the vector (0.2, 0, 0).
 STAND-WEST.
     PERFORM NEW-PLAYER
     MOVE 9.4 TO MO-X
     MOVE 63 TO MO-Y
     MOVE 10.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 0.2 TO WS-V(1)
     MOVE 0 TO WS-V(2) WS-V(3).

*> The flags of the last move as horizontal collision, vertical collision, on ground (three digits) against TL-EXPECTED-N.
 FLAGS-N.
     COMPUTE TL-OBSERVED-N = MO-HCOLL * 100 + MO-VCOLL * 10 + MO-ON-GROUND
     PERFORM ASSERT-N.

*> The supporting block of the last move as found, no-block flag (two digits) against TL-EXPECTED-N.
 SUPPORT-N.
     COMPUTE TL-OBSERVED-N = MO-SUPPORT * 10 + MO-SUPPORT-NONE
     PERFORM ASSERT-N.

*> The standing box with the feet at (EC-FX, EC-FY, EC-FZ): MOTION-COLLIDES-BOX against TL-EXPECTED-N.
 HIT-N.
     MOVE -1 TO EC-HIT
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD EC-FX EC-FY EC-FZ EC-HALF EC-HEIGHT EC-HIT
     MOVE EC-HIT TO TL-OBSERVED-N
     PERFORM ASSERT-N.

*> The edge probe of the player's footprint, not shifted, for the drop 0.6: MOTION-CAN-FALL against TL-EXPECTED-N.
 FALL-N.
     MOVE -1 TO EC-FALL
     CALL "MOTION-CAN-FALL" USING MO-STATE MW-WORLD EC-ZERO-X EC-ZERO-Z EC-DROP EC-FALL
     MOVE EC-FALL TO TL-OBSERVED-N
     PERFORM ASSERT-N.

 COPY MOTICK.
 END PROGRAM TEST-CC0160-ENTITY-COLLIDERS.
 COPY TESTSTATE.
 COPY MOWORLD.
