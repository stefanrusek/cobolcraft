*> Implementation test of an opening shulker box lid on the motion engine (specs/003-vanilla-movement tasks T261;
*> docs/protocol/59 section 10.5 with its worked example; 31 part 1 sections 13.2, 13.5 and 14 example 6; 51 section 3.8.8):
*> MOTION-SHULKER after a tick that raised the lid (MOVING-TICK), the mover kind shulker (a stuck multiplier scales the move, the
*> velocity is zeroed; the move is recorded for the next tick's pass) and the collision shape of a shulker box cell from its lid
*> record.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOVING-EXAMPLES-SHULKER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 COPY CTMOVING.
 01 WS-BOX-UP               BINARY-LONG.
 01 WS-BOX-EAST             BINARY-LONG.
 01 WS-ENDED                BINARY-LONG.
 01 WS-NOTICE               BINARY-LONG.
 01 WS-HALF                 FLOAT-LONG.
 01 WS-HEIGHT               FLOAT-LONG.
 01 WS-BX                   FLOAT-LONG.
 01 WS-BY                   FLOAT-LONG.
 01 WS-BZ                   FLOAT-LONG.
 01 WS-HIT                  BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-BOX-UP
     MOVE "facing=east" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-BOX-EAST

*>   Worked 59 10.5 "shulker lid": standing on a box that faces up, the first opening tick (progress 0 to 0.1f) moves the
*>   player up 0.1100000 (slab height 0.1f plus 0.01); velocity unchanged, onGround false.
     MOVE 0 TO WS-CX WS-CZ
     MOVE 64 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-BOX-UP
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 65 TO MO-Y
     MOVE 1 TO MO-ON-GROUND
     MOVE -0.0784 TO MO-VY
     MOVE 0.05 TO MO-VZ
     PERFORM LID-UP
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     CALL "MOTION-SHULKER" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "shulker 59 10.5 worked lid: the first opening tick moves the player up 0.1100000" TO TL-CASE
     MOVE 65.11 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "shulker 59 10.5 worked lid: the velocity is unchanged (vy -0.0784)" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "shulker 59 10.5 worked lid: the velocity is unchanged (vz 0.05)" TO TL-CASE
     MOVE 0.05 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "shulker 59 10.5 worked lid: onGround is false" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-ON-GROUND TO WS-GOT
     PERFORM NEAR
     MOVE "shulker 59 9.2: the shulker move is recorded for the next tick's pass (1 record)" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE MO-REC-COUNT TO WS-GOT
     PERFORM NEAR
*>   With a pending cobweb multiplier (0.25, 0.05, 0.25): the move is 0.0055000 up and the velocity becomes (0, 0, 0).
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 65 TO MO-Y
     MOVE 1 TO MO-ON-GROUND
     MOVE -0.0784 TO MO-VY
     MOVE 0.05 TO MO-VZ
     MOVE 0.25 TO MO-STUCK-X MO-STUCK-Z
     MOVE 0.05 TO MO-STUCK-Y
     PERFORM LID-UP
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     CALL "MOTION-SHULKER" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "shulker 59 10.5 worked lid: with a pending cobweb multiplier the move is 0.0055000 up" TO TL-CASE
     MOVE 65.0055 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "shulker 59 10.5 worked lid: with a pending multiplier the velocity becomes (0, 0, 0)" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(MO-VX) + FUNCTION ABS(MO-VY) + FUNCTION ABS(MO-VZ)
     PERFORM NEAR
*>   The second opening tick (0.1 to 0.2): a player still on the first slab's top (y 65.11) is inside the new slab and rises
*>   by 0.11 again; one who stands above the slab (y 65.3) is not moved.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 65.11 TO MO-Y
     PERFORM LID-UP
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     CALL "MOTION-SHULKER" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "shulker 31-1 13.5: the second opening tick moves a player in its slab up 0.11 again (65.22)" TO TL-CASE
     MOVE 65.22 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE 65.3 TO MO-Y
     CALL "MOTION-SHULKER" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "shulker 31-1 13.5: a player above the swept slab is not moved" TO TL-CASE
     MOVE 65.3 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
*>   A spectator is not moved; a closing lid moves nobody.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 65 TO MO-Y
     MOVE 1 TO MO-SPECTATOR
     PERFORM LID-UP
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     CALL "MOTION-SHULKER" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "shulker: a spectator in the slab is not moved" TO TL-CASE
     MOVE 65 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-SPECTATOR
     MOVE 3 TO MV-STATUS
     MOVE 1 TO MV-PROGRESS MV-PROGRESS-OLD
     MOVE 65.45 TO MO-Y
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     CALL "MOTION-SHULKER" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "shulker 31-1 13.2: a closing lid moves nobody" TO TL-CASE
     MOVE 65.45 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR

*>   A player beside the lid of a box that faces east: the box's east face is x 1; the first slab is x 1 to 1.1; a player whose
*>   box starts at x 1.05 is moved east 0.11.
     CALL "TEST-MOWORLD-RESET"
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-BOX-EAST
     PERFORM NEW-PLAYER
     MOVE 1.35 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     PERFORM LID-UP
     MOVE WS-BOX-EAST TO MV-STATE
     MOVE 5 TO MV-FACING
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     CALL "MOTION-SHULKER" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "shulker 31-1 13.5: a player beside a lid that opens east is moved east 0.11 (1.35 to 1.46)" TO TL-CASE
     MOVE 1.46 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   The collision shape of the box's cell comes from its lid record (51 section 3.8.8): at progress 0.5 the cube is 0.25
*>   higher; without a record it is the full cube.
     CALL "TEST-MOWORLD-RESET"
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-BOX-UP
     PERFORM NEW-PLAYER
     PERFORM LID-UP
     MOVE 0.5 TO MV-PROGRESS
     MOVE 0.4 TO MV-PROGRESS-OLD
     CALL "TEST-MOVING-SET" USING MV-RECORD
     SET MW-MOVING-PROGRAM TO ENTRY "TEST-MOVING-CELL"
     MOVE 0.1 TO WS-HALF
     MOVE 0.1 TO WS-HEIGHT
     MOVE 0.5 TO WS-BX WS-BZ
     MOVE 65.1 TO WS-BY
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "shulker 51 3.8.8: a box 0.1 above the cell of a lid at 0.5 meets the lid (the cube is 0.25 higher)" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     MOVE 65.3 TO WS-BY
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "shulker 51 3.8.8: a box 0.3 above the cell is above the lid" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     INITIALIZE MV-RECORD
     CALL "TEST-MOVING-SET" USING MV-RECORD
     MOVE 65.1 TO WS-BY
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "shulker 51 3.8.8: without a lid record the cell is the full cube (nothing 0.1 above it)" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     MOVE 64.5 TO WS-BY
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "shulker 51 3.8.8: without a lid record a box inside the cell meets the full cube" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     STOP RUN.

*> The lid of a box that faces up in cell (0, 64, 0), opening, before its first tick.
 LID-UP.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-SHULKER TO MV-KIND
     MOVE 0 TO MV-X MV-Z
     MOVE 64 TO MV-Y
     MOVE WS-BOX-UP TO MV-STATE
     MOVE 1 TO MV-FACING
     MOVE 1 TO MV-STATUS MV-OPEN-COUNT.

 COPY MOTICK.
 END PROGRAM TEST-MOVING-EXAMPLES-SHULKER.
 COPY MOMOVING.
 COPY TESTSTATE.
 COPY MOWORLD.
