*> Implementation test of the fall bookkeeping of the move (docs/protocol/59 sections 12.1, 12.2 and 12.3): the client fall mode
*> (accumulation, the landing output group), the server mode (no accumulation, no landing reset), the resets and reductions the
*> engine applies in a move or a tick (water, lava, Slow Falling, Levitation) and the clip reset of a long move.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-FALL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-WEB                  BINARY-LONG.
 01 WS-LAVA                 BINARY-LONG.
 01 WS-PUT                  BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE SPACES TO WS-PROPS
     MOVE "cobweb" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-WEB
     MOVE "lava" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-LAVA

*>   12.1 worked: a drop of exactly 10 blocks from rest onto stone (its top at y 10).
     PERFORM FLOOR-WORLD
     MOVE 20 TO MO-Y
     MOVE "fall 59 12.1 worked: a drop of 10 blocks" TO WS-NAME
     MOVE "0 0.0784000 0.2336320 0.4641594 0.7684762 1.1451067 - - - - - - - - - - 9.6670672" TO WS-LIST
     MOVE 7 TO WS-KIND1
     PERFORM RUN-LIST
     PERFORM DO-TICK
     MOVE "fall 59 12.1 worked: tick 18 lands (landed flag)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "fall 59 12.1 worked: the landing output has the distance 10.0" TO TL-CASE
     MOVE 10 TO WS-WANT
     MOVE MO-LAND-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "fall 59 12.1 worked: the landing cell's state is the stone" TO TL-CASE
     MOVE WS-STONE TO TL-EXPECTED-N
     MOVE MO-LAND-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "fall 59 12.1 step 3: the distance returns to 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   An upward move does not accumulate.
     PERFORM FLOOR-WORLD
     MOVE 20 TO MO-Y
     MOVE 2 TO MO-FALL-DISTANCE
     MOVE 0.3 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.1 step 2: an upward move leaves the distance" TO TL-CASE
     MOVE 2 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   The server mode: the move only resets.
     PERFORM FLOOR-WORLD
     MOVE 20 TO MO-Y
     MOVE 1 TO MO-FALL-MODE
     MOVE 5 TO MO-FALL-DISTANCE
     MOVE -0.5 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.1: fall mode 1 (the server's tick): a downward move does not accumulate" TO TL-CASE
     MOVE 5 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 10.2 TO MO-Y
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.1: fall mode 1: a landing does not reset the distance" TO TL-CASE
     MOVE 5 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR

*>   12.2: water. Distance 20 entering water: 0 in the same move.
     PERFORM FLOOR-WORLD
     MOVE 0 TO WS-CX WS-CZ
     MOVE 10 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
     MOVE 11.5 TO MO-Y
     MOVE 20 TO MO-FALL-DISTANCE
     MOVE -0.9 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.2 worked: distance 20 entering water: 0 in the same move" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   12.2: lava. Distance 10: the base tick makes it 5, a downward move of 0.04 makes it 5.04, the next base tick 2.52.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     PERFORM VARYING WS-CY FROM 10 BY 1 UNTIL WS-CY > 14
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LAVA
     END-PERFORM
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 12 TO MO-Y
     MOVE 10 TO MO-FALL-DISTANCE
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "fall 59 12.2 worked: distance 10 in lava: the base tick makes it 5" TO TL-CASE
     MOVE 5 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO WS-V(1) WS-V(3)
     MOVE -0.04 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.2 worked: a downward move of 0.04 that tick makes it 5.04" TO TL-CASE
     MOVE 5.04 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "fall 59 12.2 worked: the next base tick makes it 2.52" TO TL-CASE
     MOVE 2.52 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   12.2: Slow Falling and Levitation: 0 before every travel, so the distance is only the last move.
     PERFORM FLOOR-WORLD
     MOVE 40 TO MO-Y
     MOVE 5 TO MO-FALL-DISTANCE
     MOVE -0.5 TO MO-VY
     MOVE 1 TO MO-SLOW-FALLING
     PERFORM DO-TICK
     MOVE "fall 59 12.2: Slow Falling: the distance after a tick is that tick's move (0.5)" TO TL-CASE
     MOVE 0.5 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     PERFORM FLOOR-WORLD
     MOVE 40 TO MO-Y
     MOVE 5 TO MO-FALL-DISTANCE
     MOVE -0.5 TO MO-VY
     MOVE 0 TO MO-LEVITATION
     PERFORM DO-TICK
     MOVE "fall 59 12.2: Levitation: the distance after a tick is that tick's move (0.5)" TO TL-CASE
     MOVE 0.5 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR

*>   12.3: the clip reset. A cobweb in the cell (0, 29, 0), the Player at y 30.
     MOVE WS-WEB TO WS-PUT
     MOVE 29 TO WS-CY
     PERFORM CLIP-WORLD
     MOVE -1.2 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.3 worked: distance 20, a move of -1.2 crossing a cobweb: reset, then 1.2" TO TL-CASE
     MOVE 1.2 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     PERFORM CLIP-WORLD
     MOVE -0.9 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.3: a move of -0.9 (squared length under 1) crossing a cobweb: 20.9" TO TL-CASE
     MOVE 20.9 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     PERFORM CLIP-WORLD
     MOVE 1 TO MO-FALL-MODE
     MOVE -1.2 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.3: fall mode 1: the clip resets too: 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 27 TO WS-CY
     PERFORM CLIP-WORLD
     MOVE -1.2 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.3: a move of -1.2 that crosses no resetting block: 21.2" TO TL-CASE
     MOVE 21.2 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   The ray is at most 8 long: a move of -10 from y 30 reaches a cobweb in cell 23, not one in cell 21.
     MOVE 23 TO WS-CY
     PERFORM CLIP-WORLD
     MOVE -10 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.3: a move of -10 with a cobweb 7 cells down: reset, then 10" TO TL-CASE
     MOVE 10 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 21 TO WS-CY
     PERFORM CLIP-WORLD
     MOVE -10 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.3: a move of -10 with a cobweb 9 cells down (past the ray of 8): 30" TO TL-CASE
     MOVE 30 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   Water counts by its fluid shape (a source is 8/9 high): the ray to y 28.95 stays above the water of cell 28.
     MOVE WS-WATER TO WS-PUT
     MOVE 28 TO WS-CY
     PERFORM CLIP-WORLD
     MOVE -1.05 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.3: a ray ending above a water source's top (28.95 over 28.889): 21.05" TO TL-CASE
     MOVE 21.05 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   A level move of 2 through a water cell, ending clear of it.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX
     MOVE 30 TO WS-CY
     MOVE 1 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE -0.5 TO MO-Z
     MOVE 30.5 TO MO-Y
     MOVE 20 TO MO-FALL-DISTANCE
     MOVE 0 TO WS-V(1) WS-V(2)
     MOVE 3 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "fall 59 12.3: a level move of 3 through a water cell, ending outside the water: 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "fall 59 12.3: that move ends outside the water" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-IN-WATER TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 FLOOR-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 9 TO WS-CY
     MOVE WS-STONE TO WS-FLOOR
     MOVE -1 TO WS-Z0
     MOVE 1 TO WS-Z1
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 0 TO WS-V(1) WS-V(3).

 CLIP-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-PUT
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 30 TO MO-Y
     MOVE 20 TO MO-FALL-DISTANCE
     MOVE 0 TO WS-V(1) WS-V(3).

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-FALL.
 COPY TESTSTATE.
 COPY MOWORLD.
