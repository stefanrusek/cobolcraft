*> Implementation test of the changed lines of slice 3 of feature 003 in content/src/motion-move.cob that the example tests do
*> not run: the third loop of the edge rule (MOTION-BACKOFF through MOTION-MOVE; docs/protocol/59-player-movement-simulation.md
*> section 8.1 step 4, docs/protocol/53-player-poses.md section 5.3 step 3) when a component is at most 0.05 and becomes 0.
*> The floor is the L-shaped floor of 53 section 5.4: full blocks with their tops at y 64 in the cells (0, 0), (1, 0) and
*> (0, 1), none at (1, 1); the box is 0.6 wide, H is 0.6; the Player sneaks on the ground. With the box min at (0.97, 0.97)
*> a shift in x alone still overlaps the cell (1, 0) and a shift in z alone the cell (0, 1) (steps 1 and 2 change nothing);
*> a shift of both past x 1 and z 1 lies over the missing cell.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE3-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-PX                   FLOAT-LONG.
 01 WS-PZ                   FLOAT-LONG.
 01 WS-DX                   FLOAT-LONG.
 01 WS-DZ                   FLOAT-LONG.
 01 WS-WANT-X               FLOAT-LONG.
 01 WS-WANT-Z               FLOAT-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     CALL "TEST-MOWORLD-RESET"
     MOVE 63 TO WS-CY
     MOVE 0 TO WS-CX WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     MOVE 1 TO WS-CX
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     MOVE 0 TO WS-CX
     MOVE 1 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     MOVE MO-KIND-OWN TO WS-MKIND

*>   Both components at most 0.05: the probe (0.04, 0.04) has its min at (1.01, 1.01), over the missing cell: x becomes 0, then z.
     MOVE "f3 slice3 cover: 53 5.3 step 3: L floor, delta (0.04, 0.04) from box min (0.97, 0.97): (0, 0)" TO WS-NAME
     MOVE 1.27 TO WS-PX WS-PZ
     MOVE 0.04 TO WS-DX WS-DZ
     MOVE 0 TO WS-WANT-X WS-WANT-Z
     PERFORM CHECK-EDGE
*>   x at most 0.05, z larger: one round makes x 0 and z 0.2 - 0.05; x is 0, so the loop ends.
     MOVE "f3 slice3 cover: 53 5.3 step 3: L floor, delta (0.04, 0.2) from box min (0.97, 0.97): (0, 0.15)" TO WS-NAME
     MOVE 0.04 TO WS-DX
     MOVE 0.2 TO WS-DZ
     MOVE 0 TO WS-WANT-X
     MOVE 0.15 TO WS-WANT-Z
     PERFORM CHECK-EDGE
*>   z at most 0.05, x larger: one round makes x 0.2 - 0.05 and z 0.
     MOVE "f3 slice3 cover: 53 5.3 step 3: L floor, delta (0.2, 0.04) from box min (0.97, 0.97): (0.15, 0)" TO WS-NAME
     MOVE 0.2 TO WS-DX
     MOVE 0.04 TO WS-DZ
     MOVE 0.15 TO WS-WANT-X
     MOVE 0 TO WS-WANT-Z
     PERFORM CHECK-EDGE
*>   The slow approach of 53 section 5.4 on both axes: (0.065, 0.065) from box min (0.985, 0.985): the probe min (1.05, 1.05)
*>   can fall, both become 0.015; the probe min 1.0 plus 1e-7 can still fall; both are at most 0.05, so both become 0.
     MOVE "f3 slice3 cover: 53 5.3 step 3: L floor, delta (0.065, 0.065) from box min (0.985, 0.985): (0, 0)" TO WS-NAME
     MOVE 1.285 TO WS-PX WS-PZ
     MOVE 0.065 TO WS-DX WS-DZ
     MOVE 0 TO WS-WANT-X WS-WANT-Z
     PERFORM CHECK-EDGE
*>   The same delta from box min (0.97, 0.97): both become 0.02, whose probe min (0.99, 0.99) overlaps the floor: the loop stops.
     MOVE "f3 slice3 cover: 53 5.3 step 3: L floor, delta (0.07, 0.07) from box min (0.97, 0.97): (0.02, 0.02)" TO WS-NAME
     MOVE 1.27 TO WS-PX WS-PZ
     MOVE 0.07 TO WS-DX WS-DZ
     MOVE 0.02 TO WS-WANT-X WS-WANT-Z
     PERFORM CHECK-EDGE
     STOP RUN.

 CHECK-EDGE.
     PERFORM NEW-PLAYER
     MOVE WS-PX TO MO-X
     MOVE 64 TO MO-Y
     MOVE WS-PZ TO MO-Z
     MOVE 1 TO MO-ON-GROUND MO-SHIFT
     MOVE WS-DX TO WS-V(1)
     MOVE 0 TO WS-V(2)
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

 COPY MOTICK.
 END PROGRAM TEST-F3-SLICE3-COVER.
 COPY TESTSTATE.
 COPY MOWORLD.
