*> Implementation test of the honey block (docs/protocol/59 section 10.4, the honey rows of sections 8.3 and 8.4; 44 part x1
*> section 2 for the two entry values): when the Player slides and the velocity the slide sets, through the block effect pass;
*> the worked fall beside a honey wall tick by tick; walking on honey and the jump from honey.
*> The honey wall is the column (0, y, 1): its shape starts at z 1.0625, so the Player at z 0.7625 touches it and its box
*> reaches 0.0625 into the honey's cells.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-HONEY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM WALL-WORLD
     MOVE -0.5 TO MO-VY
     MOVE 0.1 TO MO-VX
     MOVE 0.2 TO MO-VZ
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "honey 59 10.4: entering with vy -0.5 (old -0.4302041): vy = new(-0.05) = -0.1274" TO TL-CASE
     MOVE -0.1274 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "honey 59 10.4: entering with vy -0.5: vx 0.1 x k 0.1162239" TO TL-CASE
     MOVE 0.0116224 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "honey 59 10.4: entering with vy -0.5: vz 0.2 x k 0.1162239" TO TL-CASE
     MOVE 0.0232448 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "honey 59 10.4: a slide sets the fall distance to 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE -0.2 TO MO-VY
     MOVE 0.1 TO MO-VX
     PERFORM PASS-STILL
     MOVE "honey 59 10.4: vy -0.2 (old -0.1241, not under -0.13): vy -0.1274" TO TL-CASE
     MOVE -0.1274 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "honey 59 10.4: vy -0.2: the horizontal velocity stays" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE -0.1 TO MO-VY
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "honey 59 10.4: vy -0.1 (old -0.022, not under -0.08): no slide" TO TL-CASE
     MOVE -0.1 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "honey 59 10.4: no slide leaves the fall distance" TO TL-CASE
     MOVE 3 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE -0.5 TO MO-VY
     MOVE 1 TO MO-ON-GROUND
     PERFORM PASS-STILL
     MOVE "honey 59 10.4: on ground: no slide" TO TL-CASE
     MOVE -0.5 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-ON-GROUND
     MOVE 0.5 TO MO-Z
     PERFORM PASS-STILL
     MOVE "honey 59 10.4: the centre 0.5 from the honey's centre line (not past 0.7375): no slide" TO TL-CASE
     MOVE -0.5 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   The topmost honey cell is y 60: feet at 60.95 are in the cell and above 60.9375.
     MOVE 0.7625 TO MO-Z
     MOVE 60.95 TO MO-Y
     PERFORM PASS-STILL
     MOVE "honey 59 10.4: feet above Y + 0.9375: no slide" TO TL-CASE
     MOVE -0.5 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 60.9 TO MO-Y
     PERFORM PASS-STILL
     MOVE "honey 59 10.4: feet at Y + 0.9: slides" TO TL-CASE
     MOVE -0.1274 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   The same on x: a honey column at (1, y, 0).
     CALL "TEST-MOWORLD-RESET"
     MOVE 1 TO WS-CX
     MOVE 0 TO WS-CZ
     PERFORM VARYING WS-CY FROM 20 BY 1 UNTIL WS-CY > 60
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-HONEY
     END-PERFORM
     PERFORM NEW-PLAYER
     MOVE 0.7625 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 50 TO MO-Y
     MOVE -0.5 TO MO-VY
     PERFORM PASS-STILL
     MOVE "honey 59 10.4: the same test on x: slides" TO TL-CASE
     MOVE -0.1274 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR

*>   10.4 worked: falling beside the wall from vy -0.0784.
     PERFORM WALL-WORLD
     MOVE 1 TO WS-BLOCKS
     MOVE -0.0784 TO MO-VY
     MOVE "honey 59 10.4 worked: falling beside a honey wall" TO WS-NAME
     MOVE "-0.0784 -0.155232 -0.1274 -0.1274 -0.1274" TO WS-LIST
     MOVE "-0.155232 -0.1274 -0.1274 -0.1274 -0.1274" TO WS-LIST2
     MOVE 3 TO WS-KIND1
     MOVE 5 TO WS-KIND2
     PERFORM RUN-LIST

*>   8.3 and 8.4: a honey floor at y 9 (its top at 9.9375).
     CALL "TEST-MOWORLD-RESET"
     MOVE 9 TO WS-CY
     MOVE WS-HONEY TO WS-FLOOR
     MOVE -2 TO WS-Z0
     MOVE 12 TO WS-Z1
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 9.9375 TO MO-Y
     PERFORM SETTLE
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "honey 59 8.4 worked: walking on honey, factor 0.4" TO WS-NAME
     MOVE "0.098 0.1194032 0.1240777 0.1250986" TO WS-LIST
     MOVE 1 TO WS-KIND1
     PERFORM RUN-LIST
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 9.9375 TO MO-Y WS-BASE-Y
     PERFORM SETTLE
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "honey 59 8.4 worked: the jump from honey, power 0.21" TO WS-NAME
     MOVE "0.2100 0.3374 0.3838520 0.3509749 0.2403554 0.0535483 0" TO WS-LIST
     MOVE 4 TO WS-KIND1
     PERFORM RUN-LIST
     MOVE "honey 59 8.4 worked: the jump from honey lands on tick 7" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 WALL-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX
     MOVE 1 TO WS-CZ
     PERFORM VARYING WS-CY FROM 20 BY 1 UNTIL WS-CY > 60
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-HONEY
     END-PERFORM
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 0.7625 TO MO-Z
     MOVE 50 TO MO-Y.

 PASS-STILL.
     MOVE MO-X TO MO-TICK-X
     MOVE MO-Y TO MO-TICK-Y
     MOVE MO-Z TO MO-TICK-Z
     MOVE 0 TO MO-REC-COUNT
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-HONEY.
 COPY TESTSTATE.
 COPY MOWORLD.
