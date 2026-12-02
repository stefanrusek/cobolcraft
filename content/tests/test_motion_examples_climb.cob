*> Implementation test of the climbing rules of the motion engine (docs/protocol/59 section 7.3, with steps 3 and 5 of section 7.2,
*> step 6 of section 7.4 and the worked Slow Falling example of 7.2). A stone floor at y 9 and a stone wall at z 3 (y 10 to 25),
*> x -1 to 21. In the cells z 2 against the wall: a ladder facing north at x 0 (y 10 to 24); ladders at x 4 and x 8 (y 10 to 12)
*> with an open trapdoor at y 13, facing north at x 4 and south at x 8; scaffolding at x 12 (y 10 to 24); a vine at x 16 (y 10 to
*> 24); water at x 19 to 21, y 10 to 24, z 0 to 2 with waterlogged ladders at x 20, z 2.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-CLIMB.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-LADDER               BINARY-LONG.
 01 WS-WLADDER              BINARY-LONG.
 01 WS-TRAP-N               BINARY-LONG.
 01 WS-TRAP-S               BINARY-LONG.
 01 WS-SCAFFOLD             BINARY-LONG.
 01 WS-VINE                 BINARY-LONG.
 01 WS-AT-X                 FLOAT-LONG.
 01 WS-AT-Y                 FLOAT-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM BUILD-WORLD
     MOVE SPACES TO WS-LIST2
     MOVE 3 TO WS-KIND1
     MOVE 5 TO WS-KIND2
*>   The worked ladder rows.
     MOVE 0.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     PERFORM NEW-CLIMBER
     PERFORM SETTLE
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "climb 59 7.3: ladder, pushing into the wall from the floor: up 0, then 0.1176 a tick" TO WS-NAME
     MOVE "0 0.1176 0.1176 0.1176" TO WS-LIST
     MOVE "0.1176 0.1176 0.1176 0.1176" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 15 TO WS-AT-Y
     PERFORM NEW-CLIMBER
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "climb 59 7.3: ladder, jump held, no wall push: the same 0.1176" TO WS-NAME
     MOVE "0 0.1176 0.1176" TO WS-LIST
     MOVE "0.1176 0.1176 0.1176" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 20 TO WS-AT-Y
     PERFORM NEW-CLIMBER
     MOVE 5 TO MO-FALL-DISTANCE
     MOVE "climb 59 7.3: ladder, no keys, falling: -0.15 a tick, stored -0.2254" TO WS-NAME
     MOVE "0 -0.0784 -0.15 -0.15" TO WS-LIST
     MOVE "- - -0.2254 -0.2254" TO WS-LIST2
     PERFORM RUN-LIST
*>   The reset comes before the move (12.2), the move of the tick then adds its own 0.15 (12.1 step 2).
     MOVE "climb 59 7.2 step 3, 12.1: on a climbable the fall distance 5 is reset; the tick's move adds 0.15" TO TL-CASE
     MOVE 0.15 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     PERFORM NEW-CLIMBER
     MOVE 1 TO MO-SHIFT
     MOVE "climb 59 7.3: ladder, shift held: moves 0 each tick, stored -0.0784" TO WS-NAME
     MOVE "0 0 0" TO WS-LIST
     MOVE "-0.0784 -0.0784 -0.0784" TO WS-LIST2
     PERFORM RUN-LIST
     PERFORM NEW-CLIMBER
     MOVE -0.28 TO MO-VZ
     MOVE "climb 59 7.3: ladder, a horizontal velocity 0.28 is clamped to 0.15 before the move" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "-0.15" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 3 TO WS-KIND1
     PERFORM NEW-CLIMBER
     MOVE 1.95 TO MO-Z
     MOVE -0.3 TO MO-VY
     MOVE "climb 59 7.3: the feet cell decides: the box in the ladder's cell, the feet position in the next cell: no clamp" TO WS-NAME
     MOVE "-0.3" TO WS-LIST
     PERFORM RUN-LIST
*>   The worked Slow Falling example of 59 section 7.2.
     MOVE 10 TO WS-AT-Y
     PERFORM NEW-CLIMBER
     MOVE 1 TO MO-SLOW-FALLING
     PERFORM SETTLE
     PERFORM DO-TICK
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "climb 59 7.2: Slow Falling against a ladder: ends with 0.1862, then rises 0.1862 and ends with 0.1176" TO WS-NAME
     MOVE "0 0.1862" TO WS-LIST
     MOVE "0.1862 0.1176" TO WS-LIST2
     PERFORM RUN-LIST
*>   The open trapdoor over a ladder.
     MOVE 4.5 TO WS-AT-X
     MOVE 13 TO WS-AT-Y
     PERFORM NEW-CLIMBER
     MOVE -0.3 TO MO-VY
     MOVE "climb 59 7.3: an open trapdoor facing north over a ladder facing north is climbable (-0.3 clamped to -0.15)" TO WS-NAME
     MOVE "-0.15" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 8.5 TO WS-AT-X
     PERFORM NEW-CLIMBER
     MOVE -0.3 TO MO-VY
     MOVE "climb 59 7.3: an open trapdoor facing south over a ladder facing north is not climbable" TO WS-NAME
     MOVE "-0.3" TO WS-LIST
     PERFORM RUN-LIST
*>   Scaffolding and a vine.
     MOVE 12.5 TO WS-AT-X
     MOVE 15.5 TO WS-AT-Y
     PERFORM NEW-CLIMBER
     MOVE 1 TO MO-SHIFT
     MOVE -0.1 TO MO-VY
     MOVE "climb 59 7.3: scaffolding does not hold a sneaking Player (vy -0.1 kept)" TO WS-NAME
     MOVE "-0.1" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-CLIMBER
     MOVE -0.3 TO MO-VY
     MOVE "climb 59 7.3: scaffolding is a climbable (-0.3 clamped to -0.15)" TO WS-NAME
     MOVE "-0.15" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 16.5 TO WS-AT-X
     PERFORM NEW-CLIMBER
     MOVE -0.3 TO MO-VY
     MOVE "climb 59 7.3: a vine is a climbable (-0.3 clamped to -0.15)" TO WS-NAME
     MOVE "-0.15" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-CLIMBER
     MOVE 1 TO MO-SHIFT
     MOVE -0.1 TO MO-VY
     MOVE "climb 59 7.3: a vine holds a sneaking Player (moves 0)" TO WS-NAME
     MOVE "0" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-CLIMBER
     MOVE 1 TO MO-FLYING
     MOVE -0.3 TO MO-VY
     MOVE "climb 59 7.3: a flying Player is not on a climbable (no clamp)" TO WS-NAME
     MOVE "-0.3" TO WS-LIST
     PERFORM RUN-LIST
*>   The worked water climb-up of 59 section 7.4.
     MOVE 1 TO WS-FLUIDS
     MOVE 20.5 TO WS-AT-X
     MOVE 15 TO WS-AT-Y
     PERFORM NEW-CLIMBER
     MOVE -0.005 TO MO-VY
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "climb 59 7.4: water climb-up on a waterlogged ladder: stored 0.155, then up 0.155 a tick" TO WS-NAME
     MOVE "-0.005 0.155 0.155" TO WS-LIST
     MOVE "0.155 0.155 0.155" TO WS-LIST2
     PERFORM RUN-LIST
     STOP RUN.

*> A Player at rest at (WS-AT-X, WS-AT-Y, 2.5): in the cell against the wall.
 NEW-CLIMBER.
     PERFORM NEW-PLAYER
     MOVE WS-AT-X TO MO-X
     MOVE WS-AT-Y TO MO-Y
     MOVE 2.5 TO MO-Z.

 BUILD-WORLD.
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-LADDER
     MOVE "facing=north,waterlogged=true" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-WLADDER
     MOVE "oak_trapdoor" TO WS-KEY
     MOVE "facing=north,half=bottom,open=true,powered=false,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-TRAP-N
     MOVE "facing=south,half=bottom,open=true,powered=false,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-TRAP-S
     MOVE "scaffolding" TO WS-KEY
     MOVE "bottom=false,distance=0,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SCAFFOLD
     MOVE "vine" TO WS-KEY
     MOVE "east=false,north=false,south=true,up=false,west=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-VINE
     PERFORM VARYING WS-CX FROM -1 BY 1 UNTIL WS-CX > 21
         MOVE 9 TO WS-CY
         PERFORM VARYING WS-CZ FROM -2 BY 1 UNTIL WS-CZ > 3
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
         END-PERFORM
         MOVE 3 TO WS-CZ
         PERFORM VARYING WS-CY FROM 10 BY 1 UNTIL WS-CY > 25
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
         END-PERFORM
     END-PERFORM
     MOVE 2 TO WS-CZ
     PERFORM VARYING WS-CY FROM 10 BY 1 UNTIL WS-CY > 24
         MOVE 0 TO WS-CX
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LADDER
         MOVE 12 TO WS-CX
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SCAFFOLD
         MOVE 16 TO WS-CX
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-VINE
         PERFORM VARYING WS-CX FROM 19 BY 1 UNTIL WS-CX > 21
             PERFORM VARYING WS-CZ FROM 0 BY 1 UNTIL WS-CZ > 2
                 CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
             END-PERFORM
         END-PERFORM
         MOVE 2 TO WS-CZ
         MOVE 20 TO WS-CX
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WLADDER
     END-PERFORM
     PERFORM VARYING WS-CY FROM 10 BY 1 UNTIL WS-CY > 12
         MOVE 4 TO WS-CX
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LADDER
         MOVE 8 TO WS-CX
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LADDER
     END-PERFORM
     MOVE 13 TO WS-CY
     MOVE 4 TO WS-CX
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-TRAP-N
     MOVE 8 TO WS-CX
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-TRAP-S.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-CLIMB.
 COPY TESTSTATE.
 COPY MOWORLD.
