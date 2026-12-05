*> Implementation test of the step-on part of the block effect pass (docs/protocol/59 sections 9.1 and 10.3): on ground the
*> step-on hook of the block at the legacy cell; the slime block multiplies vx and vz by 0.4 + |vy| x 0.2 when |vy| is under 0.1
*> and shift is not held. A floor at y 9 along z, the Player on it at y 10.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-SLIME.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE WS-SLIME TO WS-FLOOR
     PERFORM STAND
     PERFORM PASS-STILL
     MOVE "slime 59 10.3: on ground, vy -0.0784: vx 0.1 x 0.41568" TO TL-CASE
     MOVE 0.041568 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "slime 59 10.3: on ground, vy -0.0784: vz 0.2 x 0.41568" TO TL-CASE
     MOVE 0.083136 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "slime 59 10.3: vy is unchanged" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM STAND
     MOVE 0.05 TO MO-VY
     PERFORM PASS-STILL
     MOVE "slime 59 10.3: vy +0.05: vx 0.1 x 0.41" TO TL-CASE
     MOVE 0.041 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     PERFORM STAND
     MOVE 1 TO MO-SHIFT
     PERFORM PASS-STILL
     MOVE "slime 59 10.3: shift held: vx stays 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     PERFORM STAND
     MOVE -0.1 TO MO-VY
     PERFORM PASS-STILL
     MOVE "slime 59 10.3: |vy| 0.1 is not under 0.1: vx stays 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     PERFORM STAND
     MOVE 0 TO MO-ON-GROUND
     PERFORM PASS-STILL
     MOVE "slime 59 9.1: not on ground: no step-on, vx stays 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     PERFORM STAND
     MOVE 1 TO MO-FLYING
     PERFORM PASS-STILL
     MOVE "slime 59 9.1: no flight test in the step-on call: vx 0.1 x 0.41568" TO TL-CASE
     MOVE 0.041568 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     PERFORM STAND
     MOVE 1 TO MO-SPECTATOR
     PERFORM PASS-STILL
     MOVE "slime 59 9.1: not for a spectator: vx stays 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE WS-STONE TO WS-FLOOR
     PERFORM STAND
     PERFORM PASS-STILL
     MOVE "slime 59 9.1: on stone: vx stays 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
*>   10.3 worked: walking on slime.
     MOVE WS-SLIME TO WS-FLOOR
     PERFORM STAND
     MOVE 0 TO MO-VX MO-VZ
     MOVE 1 TO WS-BLOCKS
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "slime 59 10.3 worked: walking on slime" TO WS-NAME
     MOVE "0.0413438 0.0538550 0.0576411 0.0587868" TO WS-LIST
     MOVE 1 TO WS-KIND1
     PERFORM RUN-LIST
     PERFORM 40 TIMES
         PERFORM DO-TICK
     END-PERFORM
     MOVE "slime 59 10.3 worked: walking on slime tends to 0.0592840" TO TL-CASE
     MOVE 0.0592840 TO WS-WANT
     COMPUTE WS-GOT = MO-Z - WS-PREV-Z
     PERFORM NEAR
     STOP RUN.

 STAND.
     CALL "TEST-MOWORLD-RESET"
     MOVE 9 TO WS-CY
     MOVE -2 TO WS-Z0
     MOVE 12 TO WS-Z1
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 10 TO MO-Y
     MOVE 0 TO WS-BLOCKS
     PERFORM SETTLE
     MOVE 0.1 TO MO-VX
     MOVE 0.2 TO MO-VZ.

 PASS-STILL.
     MOVE MO-X TO MO-TICK-X
     MOVE MO-Y TO MO-TICK-Y
     MOVE MO-Z TO MO-TICK-Z
     MOVE 0 TO MO-REC-COUNT
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-SLIME.
 COPY TESTSTATE.
 COPY MOWORLD.
