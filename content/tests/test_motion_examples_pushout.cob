*> Implementation test of MOTION-PUSH-OUT (content/src/motion-travel.cob): the push out of suffocating blocks of
*> docs/protocol/59-player-movement-simulation.md section 4.4, on the test world of MOWORLD.cpy with the standard set (the box is
*> 0.6 wide: w = 0.21). The probes, the side chosen and the velocity set are worked from the section by hand.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-PUSHOUT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-PX                   FLOAT-LONG.
 01 WS-PZ                   FLOAT-LONG.
 01 WS-WANT-X               FLOAT-LONG.
 01 WS-WANT-Z               FLOAT-LONG.
 01 WS-BLOCK                BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM NEW-PLAYER
*>   59 section 4.4 "Worked": x 10.9, z 5.5, the column x 11 suffocates, x 10 is free: the probes at x 11.11 are in the cell,
*>   the nearest free side is WEST (offset 0.11).
     MOVE WS-STONE TO WS-BLOCK
     MOVE 11 TO WS-CX
     MOVE 64 TO WS-CY
     MOVE 5 TO WS-CZ
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4 worked: x 10.9 beside a suffocating column at x 11: vx is set to -0.1, vy and vz are kept" TO WS-NAME
     MOVE 10.9 TO WS-PX
     MOVE 5.5 TO WS-PZ
     MOVE -0.1 TO WS-WANT-X
     MOVE 0.02 TO WS-WANT-Z
     PERFORM CHECK-PUSH
*>   The column counts from the box's bottom to its top (64 to 65.8): a block at head height suffocates, one above the head does not.
     CALL "TEST-MOWORLD-RESET"
     MOVE 65 TO WS-CY
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: a suffocating block at head height (y 65) pushes as well" TO WS-NAME
     PERFORM CHECK-PUSH
     CALL "TEST-MOWORLD-RESET"
     MOVE 66 TO WS-CY
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: a block above the box (y 66) does nothing" TO WS-NAME
     MOVE 0.03 TO WS-WANT-X
     PERFORM CHECK-PUSH
*>   A block that does not suffocate (an oak fence: no full cube).
     CALL "TEST-MOWORLD-RESET"
     MOVE WS-FENCE TO WS-BLOCK
     MOVE 64 TO WS-CY
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: a block that does not suffocate (oak fence) does nothing" TO WS-NAME
     PERFORM CHECK-PUSH
*>   EAST: x 10.1, the column x 9 suffocates: the probes at x 9.89 have EAST nearest (1 - 0.89 = 0.11).
     CALL "TEST-MOWORLD-RESET"
     MOVE WS-STONE TO WS-BLOCK
     MOVE 9 TO WS-CX
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: x 10.1 beside a suffocating column at x 9: vx is set to +0.1 (EAST, distance 1 - offset)" TO WS-NAME
     MOVE 10.1 TO WS-PX
     MOVE 0.1 TO WS-WANT-X
     PERFORM CHECK-PUSH
*>   NORTH: x 10.5, z 5.9, the column z 6 suffocates: offset in z 0.11 (WEST is 0.29 away).
     CALL "TEST-MOWORLD-RESET"
     MOVE 10 TO WS-CX
     MOVE 6 TO WS-CZ
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: z 5.9 beside a suffocating column at z 6: vz is set to -0.1 (NORTH), vx is kept" TO WS-NAME
     MOVE 10.5 TO WS-PX
     MOVE 5.9 TO WS-PZ
     MOVE 0.03 TO WS-WANT-X
     MOVE -0.1 TO WS-WANT-Z
     PERFORM CHECK-PUSH
*>   SOUTH: z 5.1, the column z 4 suffocates.
     CALL "TEST-MOWORLD-RESET"
     MOVE 4 TO WS-CZ
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: z 5.1 beside a suffocating column at z 4: vz is set to +0.1 (SOUTH)" TO WS-NAME
     MOVE 5.1 TO WS-PZ
     MOVE 0.1 TO WS-WANT-Z
     PERFORM CHECK-PUSH
*>   Two probes, two axes: x 10.9, z 5.9 with the columns (10, 6) and (11, 5): the first probe sets vz (NORTH 0.11), the third vx (WEST 0.11).
     CALL "TEST-MOWORLD-RESET"
     MOVE 6 TO WS-CZ
     PERFORM PUT-BLOCK
     MOVE 11 TO WS-CX
     MOVE 5 TO WS-CZ
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: two probes in two suffocating cells set vx -0.1 and vz -0.1" TO WS-NAME
     MOVE 10.9 TO WS-PX
     MOVE 5.9 TO WS-PZ
     MOVE -0.1 TO WS-WANT-X
     MOVE -0.1 TO WS-WANT-Z
     PERFORM CHECK-PUSH
*>   A side whose neighbour suffocates is not taken: inside (11, 5) with all four neighbours suffocating nothing changes.
     CALL "TEST-MOWORLD-RESET"
     PERFORM PUT-BLOCK
     MOVE 10 TO WS-CX
     PERFORM PUT-BLOCK
     MOVE 12 TO WS-CX
     PERFORM PUT-BLOCK
     MOVE 11 TO WS-CX
     MOVE 4 TO WS-CZ
     PERFORM PUT-BLOCK
     MOVE 6 TO WS-CZ
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: inside a cell whose four neighbours suffocate nothing changes" TO WS-NAME
     MOVE 11.5 TO WS-PX
     MOVE 5.5 TO WS-PZ
     MOVE 0.03 TO WS-WANT-X
     MOVE 0.02 TO WS-WANT-Z
     PERFORM CHECK-PUSH
*>   With the WEST neighbour suffocating the nearest free side is taken: x 11.2, z 5.5 in (11, 5), (10, 5) suffocates:
*>   the probes at x 10.99 are in (10, 5), whose free sides are NORTH and SOUTH (0.29: the first probe z 5.71, SOUTH 0.29;
*>   the second z 5.29, NORTH 0.29); the probes at x 11.41 in (11, 5) have EAST (0.59) against NORTH and SOUTH (0.29).
     CALL "TEST-MOWORLD-RESET"
     MOVE 5 TO WS-CZ
     PERFORM PUT-BLOCK
     MOVE 10 TO WS-CX
     PERFORM PUT-BLOCK
     MOVE "pushout 59 4.4: later probes overwrite earlier ones on the same axis: the last probe (z 5.71) sets vz +0.1" TO WS-NAME
     MOVE 11.2 TO WS-PX
     MOVE 5.5 TO WS-PZ
     MOVE 0.03 TO WS-WANT-X
     MOVE 0.1 TO WS-WANT-Z
     PERFORM CHECK-PUSH
     STOP RUN.

 PUT-BLOCK.
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-BLOCK.

 CHECK-PUSH.
     MOVE WS-PX TO MO-X
     MOVE 64 TO MO-Y
     MOVE WS-PZ TO MO-Z
     MOVE 0.03 TO MO-VX
     MOVE 0.05 TO MO-VY
     MOVE 0.02 TO MO-VZ
     CALL "MOTION-PUSH-OUT" USING MO-STATE MW-WORLD
     MOVE SPACES TO TL-CASE
     STRING FUNCTION TRIM(WS-NAME) ": vx" DELIMITED BY SIZE INTO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-WANT-X * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VX * 10000000
     PERFORM ASSERT-N
     MOVE SPACES TO TL-CASE
     STRING FUNCTION TRIM(WS-NAME) ": vy" DELIMITED BY SIZE INTO TL-CASE
     MOVE 500000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VY * 10000000
     PERFORM ASSERT-N
     MOVE SPACES TO TL-CASE
     STRING FUNCTION TRIM(WS-NAME) ": vz" DELIMITED BY SIZE INTO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-WANT-Z * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VZ * 10000000
     PERFORM ASSERT-N.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-PUSHOUT.
 COPY TESTSTATE.
 COPY MOWORLD.
