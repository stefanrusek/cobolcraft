*> Implementation test of the edge rule and the minor horizontal collision of MOTION-MOVE (content/src/motion-move.cob):
*> docs/protocol/59-player-movement-simulation.md section 8.1 step 4 with the worked examples of docs/protocol/53 section 5.4 (a
*> full block with its top at y 64 in the cell (0, 63, 0); the box is 0.6 wide, H is 0.6), the conditions of 53 section 5.1, and
*> 59 section 5.4 with its worked angles (a wall on the +x side, collided movement (0, 0.2), forward held).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-EDGE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-PX                   FLOAT-LONG.
 01 WS-PZ                   FLOAT-LONG.
 01 WS-DX                   FLOAT-LONG.
 01 WS-DY                   FLOAT-LONG VALUE 0.
 01 WS-DZ                   FLOAT-LONG.
 01 WS-WANT-X               FLOAT-LONG.
 01 WS-WANT-Z               FLOAT-LONG.
 01 WS-SHIFT                BINARY-LONG VALUE 1.
 01 WS-FLY                  BINARY-LONG VALUE 0.
 01 WS-GROUND               BINARY-LONG VALUE 1.
 01 WS-FALLEN               FLOAT-LONG VALUE 0.
 01 WS-YAW                  FLOAT-LONG.
 01 WS-MINOR                BINARY-LONG.
 01 WS-FWD                  FLOAT-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM NEW-PLAYER
     MOVE 0 TO WS-CX WS-CZ
     MOVE 63 TO WS-CY
     PERFORM PUT-STONE
     MOVE "edge 53 5.4: toward +x, dx 0.5 from min x 0.6: reduced to 0.35" TO WS-NAME
     MOVE 0.9 TO WS-PX
     MOVE 0.5 TO WS-PZ
     MOVE 0.5 TO WS-DX
     MOVE 0 TO WS-DZ
     MOVE 0.35 TO WS-WANT-X
     MOVE 0 TO WS-WANT-Z
     PERFORM CHECK-EDGE
     MOVE "edge 53 5.4: not beyond the edge, dx 0.2: unchanged" TO WS-NAME
     MOVE 0.2 TO WS-DX
     MOVE 0.2 TO WS-WANT-X
     PERFORM CHECK-EDGE
     MOVE "edge 53 5.4: slow approach, dx 0.065 from min x 0.94: 0.015" TO WS-NAME
     MOVE 1.24 TO WS-PX
     MOVE 0.065 TO WS-DX
     MOVE 0.015 TO WS-WANT-X
     PERFORM CHECK-EDGE
     MOVE "edge 53 5.4: dx 0.065 from min x 0.985: 0" TO WS-NAME
     MOVE 1.285 TO WS-PX
     MOVE 0 TO WS-WANT-X
     PERFORM CHECK-EDGE
     MOVE "edge 53 5.4: toward -x symmetric, dx -0.5 from max x 0.4: -0.35" TO WS-NAME
     MOVE 0.1 TO WS-PX
     MOVE -0.5 TO WS-DX
     MOVE -0.35 TO WS-WANT-X
     PERFORM CHECK-EDGE
     MOVE "edge 53 5.4: corner, delta (0.5, 0.5) from box min (0.6, 0.6): (0.35, 0.35)" TO WS-NAME
     MOVE 0.9 TO WS-PX WS-PZ
     MOVE 0.5 TO WS-DX WS-DZ
     MOVE 0.35 TO WS-WANT-X WS-WANT-Z
     PERFORM CHECK-EDGE
*>   The conditions of 53 section 5.1.
     MOVE 0.5 TO WS-PZ
     MOVE 0 TO WS-DZ WS-WANT-Z
     MOVE 0.5 TO WS-WANT-X
     MOVE "edge 53 5.1: without shift the delta is unchanged" TO WS-NAME
     MOVE 0 TO WS-SHIFT
     PERFORM CHECK-EDGE
     MOVE 1 TO WS-SHIFT
     MOVE "edge 53 5.1: flying the delta is unchanged" TO WS-NAME
     MOVE 1 TO WS-FLY
     PERFORM CHECK-EDGE
     MOVE 0 TO WS-FLY
     MOVE "edge 53 5.1: a rising delta (y 0.1) is unchanged" TO WS-NAME
     MOVE 0.1 TO WS-DY
     PERFORM CHECK-EDGE
     MOVE 0 TO WS-DY
     MOVE "edge 53 5.1: a piston's move is never clamped" TO WS-NAME
     MOVE MO-KIND-PISTON TO WS-MKIND
     PERFORM CHECK-EDGE
     MOVE MO-KIND-OWN TO WS-MKIND
     MOVE "edge 53 5.1: off the ground with ground within H below (fall distance 0) the delta is clamped" TO WS-NAME
     MOVE 0 TO WS-GROUND
     MOVE 0.35 TO WS-WANT-X
     PERFORM CHECK-EDGE
     MOVE "edge 53 5.1: off the ground with a fall distance of 0.6 (not below H) the delta is unchanged" TO WS-NAME
     MOVE 0.6 TO WS-FALLEN
     MOVE 0.5 TO WS-WANT-X
     PERFORM CHECK-EDGE
     MOVE 0 TO WS-FALLEN
     MOVE 1 TO WS-GROUND
*>   Drop heights (53 section 5.4): a full block one lower beside the edge (top 63.0) does not stop the clamp.
     MOVE 1 TO WS-CX
     MOVE 62 TO WS-CY
     PERFORM PUT-STONE
     MOVE "edge 53 5.4: ground one block lower beside the edge (drop 1.0): clamps to 0.35" TO WS-NAME
     MOVE 0.35 TO WS-WANT-X
     PERFORM CHECK-EDGE
*>   L-shaped floor: cells (0, 0), (1, 0), (0, 1), none at (1, 1); box min (0.8, 0.8); delta (0.4, 0.4): (0.15, 0.15).
     CALL "TEST-MOWORLD-RESET"
     MOVE 63 TO WS-CY
     MOVE 0 TO WS-CX WS-CZ
     PERFORM PUT-STONE
     MOVE 1 TO WS-CX
     PERFORM PUT-STONE
     MOVE 0 TO WS-CX
     MOVE 1 TO WS-CZ
     PERFORM PUT-STONE
     MOVE "edge 53 5.4: L-shaped floor, delta (0.4, 0.4) from box min (0.8, 0.8): (0.15, 0.15)" TO WS-NAME
     MOVE 1.1 TO WS-PX WS-PZ
     MOVE 0.4 TO WS-DX WS-DZ
     MOVE 0.15 TO WS-WANT-X WS-WANT-Z
     PERFORM CHECK-EDGE
*>   The minor horizontal collision (59 section 5.4): a floor and a wall on the +x side (the cells x 1), the box touching it.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-SHIFT
     PERFORM VARYING WS-CZ FROM -1 BY 1 UNTIL WS-CZ > 2
         MOVE 0 TO WS-CX
         MOVE 63 TO WS-CY
         PERFORM PUT-STONE
         MOVE 1 TO WS-CX
         PERFORM VARYING WS-CY FROM 63 BY 1 UNTIL WS-CY > 65
             PERFORM PUT-STONE
         END-PERFORM
     END-PERFORM
     MOVE 0.1 TO WS-DX
     MOVE 0.2 TO WS-DZ
     MOVE 0.98 TO WS-FWD
     MOVE "minor 59 5.4 worked: yaw -5 degrees against a wall on +x, collided (0, 0.2): minor" TO WS-NAME
     MOVE -5 TO WS-YAW
     MOVE 1 TO WS-MINOR
     PERFORM CHECK-MINOR
     MOVE "minor 59 5.4 worked: yaw -7.9: minor" TO WS-NAME
     MOVE -7.9 TO WS-YAW
     PERFORM CHECK-MINOR
     MOVE "minor 59 5.4 worked: yaw -8.1: not minor" TO WS-NAME
     MOVE -8.1 TO WS-YAW
     MOVE 0 TO WS-MINOR
     PERFORM CHECK-MINOR
     MOVE "minor 59 5.4 worked: yaw -30: not minor" TO WS-NAME
     MOVE -30 TO WS-YAW
     PERFORM CHECK-MINOR
     MOVE "minor 59 5.4: without impulses (d under the threshold): not minor" TO WS-NAME
     MOVE -5 TO WS-YAW
     MOVE 0 TO WS-FWD
     PERFORM CHECK-MINOR
     MOVE "minor 59 5.4: a collided movement under the threshold (the whole request stopped): not minor" TO WS-NAME
     MOVE 0.98 TO WS-FWD
     MOVE 0 TO WS-DZ
     PERFORM CHECK-MINOR
     MOVE "minor 59 5.4: no horizontal collision: not minor" TO WS-NAME
     MOVE 0 TO WS-DX
     MOVE 0.2 TO WS-DZ
     PERFORM CHECK-MINOR
     STOP RUN.

 PUT-STONE.
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE.

 CHECK-EDGE.
     PERFORM NEW-PLAYER
     MOVE WS-PX TO MO-X
     MOVE 64 TO MO-Y
     MOVE WS-PZ TO MO-Z
     MOVE WS-GROUND TO MO-ON-GROUND
     MOVE WS-SHIFT TO MO-SHIFT
     MOVE WS-FLY TO MO-FLYING
     MOVE WS-FALLEN TO MO-FALL-DISTANCE
     MOVE WS-DX TO WS-V(1)
     MOVE WS-DY TO WS-V(2)
     MOVE WS-DZ TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE SPACES TO TL-CASE
     STRING FUNCTION TRIM(WS-NAME) ": x moved" DELIMITED BY SIZE INTO TL-CASE
     MOVE WS-WANT-X TO WS-WANT
     COMPUTE WS-GOT = MO-X - WS-PX
     PERFORM NEAR
     MOVE SPACES TO TL-CASE
     STRING FUNCTION TRIM(WS-NAME) ": z moved" DELIMITED BY SIZE INTO TL-CASE
     MOVE WS-WANT-Z TO WS-WANT
     COMPUTE WS-GOT = MO-Z - WS-PZ
     PERFORM NEAR.

 CHECK-MINOR.
     PERFORM NEW-PLAYER
     MOVE 0.7 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE WS-YAW TO MO-YAW
     MOVE WS-FWD TO MO-FORWARD
     MOVE WS-DX TO WS-V(1)
     MOVE 0 TO WS-V(2)
     MOVE WS-DZ TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE SPACES TO TL-CASE
     STRING FUNCTION TRIM(WS-NAME) DELIMITED BY SIZE INTO TL-CASE
     MOVE WS-MINOR TO TL-EXPECTED-N
     MOVE MO-MINOR TO TL-OBSERVED-N
     PERFORM ASSERT-N.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-EDGE.
 COPY TESTSTATE.
 COPY MOWORLD.
