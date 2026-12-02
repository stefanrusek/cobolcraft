*> Implementation test of MOTION-MOVE and its parts (content/src/motion-move.cob) through a test world (MOWORLD.cpy) of the standard
*> set: the order of docs/protocol/59-player-movement-simulation.md section 8.1 (the stuck multiplier, the collision flags with
*> their tolerance, on-ground, the supporting block of docs/protocol/30 part 8 section 14.1.3 with the fence rule of the legacy cell
*> and the below-affecting cell of docs/protocol/44 part 1 section 4.4), the restitution of 59 section 8.2 with its worked example,
*> the block speed factor of 59 section 8.3 with the worked rows of 8.4, and the worked example of docs/protocol/51 section 6.1.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-MOVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-SLAB                 BINARY-LONG.
 01 WS-X0                   BINARY-LONG.
 01 WS-X1                   BINARY-LONG.
 01 WS-FACTOR               FLOAT-LONG.
 01 WS-SAVED-FLAGS          BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE "stone_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SLAB

*>   8.2 worked: v = (0.2, -0.0784, 0.15) on the ground into a wall on +x: after restitution (0, 0, 0.15).
     PERFORM FLOOR-WORLD
     MOVE 3 TO WS-CX
     MOVE 0 TO WS-CZ
     PERFORM VARYING WS-CZ FROM -1 BY 1 UNTIL WS-CZ > 2
         MOVE 64 TO WS-CY
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
         MOVE 65 TO WS-CY
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     END-PERFORM
     PERFORM NEW-PLAYER
     MOVE 2.65 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 0.2 TO MO-VX WS-V(1)
     MOVE -0.0784 TO MO-VY WS-V(2)
     MOVE 0.15 TO MO-VZ WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.2 worked: into a wall on +x: vx 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.2 worked: vy 0" TO TL-CASE
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.2 worked: vz 0.15 (the speed along the wall is kept)" TO TL-CASE
     MOVE 0.15 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.1 step 8: the wall: horizontal collision 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-HCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 59 8.1 step 8: the floor under a downward request: vertical collision 1" TO TL-CASE
     MOVE MO-VCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 59 8.1 step 8: on ground 1" TO TL-CASE
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 59 8.1 step 5: the collided movement is 0.05 on x" TO TL-CASE
     MOVE 0.05 TO WS-WANT
     MOVE MO-MOVE-X TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.1 step 5: the collided movement is 0.15 on z" TO TL-CASE
     MOVE 0.15 TO WS-WANT
     MOVE MO-MOVE-Z TO WS-GOT
     PERFORM NEAR
     MOVE "move 30 part 8 14.1.3: the supporting block is the floor cell (2, 63, 0) (x x 10000 + y x 100 + z)" TO TL-CASE
     MOVE 26300 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-SUPPORT * (MO-SUPPORT-X * 10000 + MO-SUPPORT-Y * 100 + MO-SUPPORT-Z)
     PERFORM ASSERT-N
*>   The tolerance: 0.000004 before the wall, 0.00001 asked: the difference 0.000006 is under 9.999999747378752E-6.
     PERFORM NEW-PLAYER
     MOVE 2.699996 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 0.00001 TO MO-VX WS-V(1)
     MOVE -0.0784 TO MO-VY WS-V(2)
     MOVE 0 TO MO-VZ WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.1 step 8: a difference under 9.999999747378752E-6 counts as equal: horizontal collision 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-HCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 59 8.1 step 8: under the tolerance: vx is kept (in 1e-10)" TO TL-CASE
     MOVE 100000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VX * 1.0E10
     PERFORM ASSERT-N
*>   A requested y of 0 on the ground.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE 0.1 TO WS-V(1)
     MOVE 0 TO WS-V(2) WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.1 step 8: requested y 0 on the floor: vertical collision 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-VCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 59 8.1 step 8: requested y 0: on ground 0" TO TL-CASE
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 30 part 8 14.1.3: not on the ground: the supporting block is cleared" TO TL-CASE
     COMPUTE TL-OBSERVED-N = MO-SUPPORT + MO-SUPPORT-NONE
     PERFORM ASSERT-N
*>   A ceiling: a block over the head (the box top is 65.8), 0.3 asked upward.
     MOVE 0 TO WS-CX WS-CZ
     MOVE 66 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y
     MOVE 0 TO WS-V(1) WS-V(3)
     MOVE 0.3 TO WS-V(2) MO-VY
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.1 step 8: a ceiling: vertical collision 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-VCOLL TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 59 8.1 step 8: a ceiling: on ground 0 (not from below)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 59 8.2: a collision from above without bounciness: vy 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.1 step 5: the ceiling: collided 0.2 up" TO TL-CASE
     MOVE 0.2 TO WS-WANT
     MOVE MO-MOVE-Y TO WS-GOT
     PERFORM NEAR

*>   The supporting block: the cell nearest the position; equal distances: the smaller position.
     PERFORM FLOOR-WORLD
     PERFORM NEW-PLAYER
     MOVE 1.9 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE "move 30 part 8 14.1.3: box over the cells x 1 and 2 at x 1.9: the supporting block is x 1 (nearest centre)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-SUPPORT * MO-SUPPORT-X
     PERFORM ASSERT-N
     PERFORM NEW-PLAYER
     MOVE 2 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE "move 30 part 8 14.1.3: at x 2.0 the centres of x 1 and x 2 are equally near: the smaller position, x 1" TO TL-CASE
     COMPUTE TL-OBSERVED-N = MO-SUPPORT * MO-SUPPORT-X
     PERFORM ASSERT-N
     MOVE 1 TO WS-CX
     MOVE 63 TO WS-CY
     MOVE 0 TO WS-CZ WS-FLOOR
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-FLOOR
     PERFORM NEW-PLAYER
     MOVE 1.9 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE "move 30 part 8 14.1.3: with air in the cell x 1 the box at x 1.9 rests on x 2" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-SUPPORT * MO-SUPPORT-X
     PERFORM ASSERT-N
*>   The second search (the strip where the entity stood before the move) and the no-block flag.
     PERFORM NEW-PLAYER
     MOVE 4.5 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 64 TO MO-Y
     MOVE 1 TO MO-ON-GROUND
     MOVE 2 TO MO-MOVE-X
     CALL "MOTION-SUPPORT" USING MO-STATE MW-WORLD
     MOVE "move 30 part 8 14.1.3: nothing under the box, no-block flag 0, moved 2 on x: the block under the old place, x 2" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-SUPPORT * MO-SUPPORT-X
     PERFORM ASSERT-N
     MOVE 0 TO MO-MOVE-X
     CALL "MOTION-SUPPORT" USING MO-STATE MW-WORLD
     MOVE "move 30 part 8 14.1.3: both searches empty: no supporting block" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-SUPPORT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 30 part 8 14.1.3: both searches empty: the no-block flag is 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-SUPPORT-NONE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 2 TO MO-MOVE-X
     CALL "MOTION-SUPPORT" USING MO-STATE MW-WORLD
     MOVE "move 30 part 8 14.1.3: with the no-block flag 1 an empty first search is taken at once" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-SUPPORT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO MO-ON-GROUND
     CALL "MOTION-SUPPORT" USING MO-STATE MW-WORLD
     MOVE "move 30 part 8 14.1.3: not on the ground: the no-block flag is 0" TO TL-CASE
     MOVE MO-SUPPORT-NONE TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   The two "on" cells.
     PERFORM FLOOR-WORLD
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE 1 TO WS-WHICH
     CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-OX WS-OY WS-OZ
     MOVE "move 30 part 8 14.1.3: on stone at y 64: the legacy cell is y 63" TO TL-CASE
     MOVE 63 TO TL-EXPECTED-N
     MOVE WS-OY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO WS-CX WS-CZ
     MOVE 64 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-FENCE
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 65.5 TO MO-Y
     PERFORM SETTLE
     MOVE "move 30 part 8 14.1.3: on a fence post (top 65.5): on ground" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move 30 part 8 14.1.3: on a fence post: the supporting block is the fence cell y 64" TO TL-CASE
     MOVE 64 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-SUPPORT * MO-SUPPORT-Y
     PERFORM ASSERT-N
     MOVE 1 TO WS-WHICH
     CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-OX WS-OY WS-OZ
     MOVE "move 30 part 8 14.1.3: the fence rule: the legacy cell is the fence cell y 64 (not floor(65.5 - 0.2) = 65)" TO TL-CASE
     MOVE WS-OY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO WS-WHICH
     CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-OX WS-OY WS-OZ
     MOVE "move 44 part 1 4.4: on a fence post: the below-affecting cell is y floor(65.5 - 0.500001) = 64" TO TL-CASE
     MOVE WS-OY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM NEW-PLAYER
     MOVE 1.5 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 64.3 TO MO-Y
     MOVE 1 TO WS-WHICH
     CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-OX WS-OY WS-OZ
     MOVE "move 30 part 8 14.1.3: no supporting block at y 64.3: the legacy cell holds (x, y - 0.2, z): (1, 64, 0)" TO TL-CASE
     MOVE 16400 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-OX * 10000 + WS-OY * 100 + WS-OZ
     PERFORM ASSERT-N
     MOVE 0 TO WS-WHICH
     CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-OX WS-OY WS-OZ
     MOVE "move 44 part 1 4.4: no supporting block at y 64.3: the below-affecting cell holds (x, y - 0.500001, z): (1, 63, 0)" TO TL-CASE
     MOVE 16300 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-OX * 10000 + WS-OY * 100 + WS-OZ
     PERFORM ASSERT-N

*>   8.2: restitution from below. Slime (restitution 1): stored vy -0.5, 0.3 above it: q = 0.6, (0.6 x 0.08 + 0.5) x (1 + 0.6 x
*>   (0.98f - 1)) = 0.5414240.
     PERFORM SLIME-FALL
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.2: landing on slime at -0.5 after 0.3: vy 0.5414240" TO TL-CASE
     MOVE 0.5414240 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "move contract section 3: the landing output: landed 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "move contract section 3: the landing cell's state is the slime block" TO TL-CASE
     MOVE WS-SLIME TO TL-EXPECTED-N
     MOVE MO-LAND-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM SLIME-FALL
     MOVE 1 TO MO-SHIFT
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.2: landing on slime with shift held: vy 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM SLIME-FALL
     MOVE -0.5 TO WS-V(2)
     MOVE -0.08 TO MO-VY
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.2: the stored vy decides, not the request: -vy 0.08 is not above the gravity: vy 0" TO TL-CASE
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM SLIME-FALL
     MOVE BSH-FLAGS(WS-SLIME + 1) TO WS-SAVED-FLAGS
     ADD BSH-FLAG-NO-BOUNCE TO BSH-FLAGS(WS-SLIME + 1)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE WS-SAVED-FLAGS TO BSH-FLAGS(WS-SLIME + 1)
     MOVE "move 59 8.2: a landing cell whose state has the suppress-bounce bit: vy 0" TO TL-CASE
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM SLIME-FALL
     MOVE 1 TO MO-SLOW-FALLING
     MOVE -0.05 TO MO-VY
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.2: the effective gravity 0.01 of Slow Falling: -vy 0.05 bounces: (0.06 + 0.05) x (1 + 6 x (0.98f - 1)) = 0.0968" TO TL-CASE
     MOVE 0.0968 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR

*>   8.3: the block speed factor (the worked rows of 8.4).
     MOVE WS-SOUL TO WS-FLOOR
     PERFORM FACTOR-WALK
     MOVE "move 59 8.4 worked: walking on soul sand (feet inside its cell, f 0.4)" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.098 0.1194032 0.1240777 0.1250986" TO WS-LIST
     PERFORM RUN-LIST
     MOVE WS-HONEY TO WS-FLOOR
     PERFORM FACTOR-WALK
     MOVE "move 59 8.4 worked: walking on a honey block (f 0.4): the same numbers" TO WS-NAME
     MOVE "0.098 0.1194032 0.1240777 0.1250986" TO WS-LIST
     PERFORM RUN-LIST
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     MOVE 63 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SOUL
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64.2 TO MO-Y
     CALL "MOTION-SPEED-FACTOR" USING MO-STATE MW-WORLD WS-FACTOR
     MOVE "move 59 8.3: feet in an air cell (factor 1.0) over soul sand: the below-affecting cell's 0.4" TO TL-CASE
     MOVE 0.4 TO WS-WANT
     MOVE WS-FACTOR TO WS-GOT
     PERFORM NEAR
     MOVE 0.5 TO MO-ATTR-EFFICIENCY
     CALL "MOTION-SPEED-FACTOR" USING MO-STATE MW-WORLD WS-FACTOR
     MOVE "move 59 8.4 worked: soul sand with movement_efficiency 0.5: f 0.7" TO TL-CASE
     MOVE 0.7 TO WS-WANT
     MOVE WS-FACTOR TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-ATTR-EFFICIENCY
     MOVE 64 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
     CALL "MOTION-SPEED-FACTOR" USING MO-STATE MW-WORLD WS-FACTOR
     MOVE "move 59 8.4 worked: feet in a water cell above soul sand: f 1.0 (water's factor)" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE WS-FACTOR TO WS-GOT
     PERFORM NEAR
     MOVE WS-SOUL TO WS-FLOOR
     PERFORM FACTOR-WALK
     MOVE 1 TO MO-FLYING
     MOVE 0.1 TO MO-VZ WS-V(3)
     MOVE 0 TO WS-V(1) WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.3: not applied while flying: vz 0.1 stays" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR

*>   8.1 step 3: the stuck multiplier; step 1: no-physics.
     CALL "TEST-MOWORLD-RESET"
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y
     MOVE 0.25 TO MO-STUCK-X MO-STUCK-Z
     MOVE 0.05 TO MO-STUCK-Y
     MOVE 0.2 TO MO-VX MO-VZ WS-V(1) WS-V(3)
     MOVE -0.4 TO MO-VY WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.1 step 3: stuck multiplier (0.25, 0.05, 0.25): the request (0.2, -0.4, 0.2) moves 0.05 on x" TO TL-CASE
     MOVE 0.05 TO WS-WANT
     MOVE MO-MOVE-X TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.1 step 3: stuck multiplier: moves -0.02 on y" TO TL-CASE
     MOVE -0.02 TO WS-WANT
     MOVE MO-MOVE-Y TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.1 step 3: stuck multiplier: the velocity is set to (0, 0, 0)" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(MO-VX) + FUNCTION ABS(MO-VY) + FUNCTION ABS(MO-VZ)
     PERFORM NEAR
     MOVE "move 59 8.1 step 3: stuck multiplier: cleared" TO TL-CASE
     COMPUTE WS-GOT = MO-STUCK-X + MO-STUCK-Y + MO-STUCK-Z
     PERFORM NEAR
     PERFORM FLOOR-WORLD
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y
     MOVE 1 TO MO-SPECTATOR MO-ON-GROUND MO-HCOLL
     MOVE 0 TO WS-V(1) WS-V(3)
     MOVE -1.5 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 59 8.1 step 1: a spectator moves through the floor: y 62.5" TO TL-CASE
     MOVE 62.5 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.1 step 1: a spectator: all collision flags clear" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-HCOLL + MO-VCOLL + MO-MINOR
     PERFORM ASSERT-N

*>   51 section 6.1 worked: on the ground at y 0, box x 0.35 to 0.95, a bottom slab in the cell x 1, m = (0.2, 0, 0): (0.2, 0.5, 0).
     CALL "TEST-MOWORLD-RESET"
     MOVE -1 TO WS-CY
     MOVE WS-STONE TO WS-FLOOR
     MOVE -1 TO WS-X0
     MOVE 3 TO WS-X1
     MOVE -1 TO WS-Z0
     MOVE 1 TO WS-Z1
     PERFORM LAY-BOX
     MOVE 1 TO WS-CX
     MOVE 0 TO WS-CY WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SLAB
     PERFORM NEW-PLAYER
     MOVE 0.65 TO MO-X
     MOVE 0 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 0.2 TO WS-V(1) MO-VX
     MOVE 0 TO WS-V(2) WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "move 51 6.1 worked: the bottom slab: the collided movement is 0.2 on x" TO TL-CASE
     MOVE 0.2 TO WS-WANT
     MOVE MO-MOVE-X TO WS-GOT
     PERFORM NEAR
     MOVE "move 51 6.1 worked: the bottom slab: 0.5 on y" TO TL-CASE
     MOVE 0.5 TO WS-WANT
     MOVE MO-MOVE-Y TO WS-GOT
     PERFORM NEAR
     MOVE "move 59 8.1 step 8: the step-up: no horizontal collision, vx kept" TO TL-CASE
     MOVE 0.2 TO WS-WANT
     COMPUTE WS-GOT = MO-VX + MO-HCOLL
     PERFORM NEAR
     MOVE "move 59 8.1 step 8: the step-up: requested y 0 differs from collided 0.5: vertical collision 1, on ground 0" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-VCOLL * 10 + MO-ON-GROUND
     PERFORM ASSERT-N
     STOP RUN.

 FLOOR-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 63 TO WS-CY
     MOVE WS-STONE TO WS-FLOOR
     MOVE 0 TO WS-X0
     MOVE 3 TO WS-X1
     MOVE -1 TO WS-Z0
     MOVE 2 TO WS-Z1
     PERFORM LAY-BOX.

 LAY-BOX.
     PERFORM VARYING WS-CX FROM WS-X0 BY 1 UNTIL WS-CX > WS-X1
         PERFORM VARYING WS-CZ FROM WS-Z0 BY 1 UNTIL WS-CZ > WS-Z1
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-FLOOR
         END-PERFORM
     END-PERFORM.

*> A player 0.3 above a slime block, falling at -0.5.
 SLIME-FALL.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     MOVE 63 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SLIME
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64.3 TO MO-Y
     MOVE 0 TO WS-V(1) WS-V(3)
     MOVE -0.5 TO WS-V(2) MO-VY.

*> A floor of WS-FLOOR (soul sand or honey, lower than a cell) and a player settled on it.
 FACTOR-WALK.
     CALL "TEST-MOWORLD-RESET"
     MOVE 63 TO WS-CY
     MOVE -2 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y
     PERFORM 6 TIMES
         PERFORM DO-TICK
     END-PERFORM
     MOVE 0 TO WS-TOTAL
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-MOVE.
 COPY TESTSTATE.
 COPY MOWORLD.
