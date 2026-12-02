*> Implementation test of the flight of the motion engine (content/src/motion-travel.cob: MOTION-FLY-INPUT, the flight branch of
*> MOTION-TRAVEL): docs/protocol/59-player-movement-simulation.md section 6.4 (the vertical input) and section 7.8 with its worked
*> examples, tick by tick: the vertical and horizontal speeds, sprint flight, the glide to a stop and a flying tick that starts on
*> the ground. The flying speed is 0.05 as a single.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-FLIGHT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-Y0                   FLOAT-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM NEW-FLYER
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "flight 59 7.8 worked (vertical): jump held from vy 0" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "0.15 0.24 0.294 0.3264 0.34584 0.357504" TO WS-LIST
     MOVE SPACES TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 60 TO WS-N
     PERFORM RUN-TICKS
     MOVE "flight 59 7.8 worked (vertical): toward 0.375 a tick" TO WS-NAME
     MOVE "0.375" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-FLYER
     MOVE 1 TO MO-SHIFT
     MOVE "flight 59 6.4: shift held from vy 0 descends" TO WS-NAME
     MOVE "-0.15 -0.24 -0.294" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-FLYER
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "flight 59 7.8 worked (horizontal): forward from rest" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.049 0.09359 0.1341669 0.1710919" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 200 TO WS-N
     PERFORM RUN-TICKS
     MOVE "flight 59 7.8 worked (horizontal): toward 0.5444446 a tick" TO WS-NAME
     MOVE "0.5444446" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 1 TO MO-SPRINTING
     MOVE 200 TO WS-N
     PERFORM RUN-TICKS
     MOVE "flight 59 7.8 worked (horizontal): sprinting toward 1.0888892 a tick" TO WS-NAME
     MOVE "1.0888892" TO WS-LIST
     PERFORM RUN-LIST
*>   The glide to a stop: all keys released from vz 0.4954446 and vy 0.225.
     PERFORM NEW-FLYER
     MOVE 0.4954446 TO MO-VZ
     MOVE 0.225 TO MO-VY
     MOVE "flight 59 7.8 worked (release): z moves the stored value, then x 0.91 a tick; y x 0.6 a tick" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.4954446 0.4508546 0.4102777" TO WS-LIST
     MOVE 3 TO WS-KIND2
     MOVE "0.225 0.135 0.081" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE SPACES TO WS-LIST2
     MOVE 52 TO WS-N
     PERFORM RUN-TICKS
     MOVE "flight 59 7.8 worked (release): z totals 5.4742 blocks over 55 ticks (ten-thousandths)" TO TL-CASE
     MOVE 54742 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-TOTAL * 10000
     PERFORM ASSERT-N
     MOVE "flight 59 7.8 worked (release): y totals 0.5568 blocks (ten-thousandths)" TO TL-CASE
     MOVE 5568 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (MO-Y - WS-Y0) * 10000
     PERFORM ASSERT-N
     MOVE "flight 59 7.8 worked (release): the clean-up ends the glide: tick 56 does not move" TO WS-NAME
     MOVE "0" TO WS-LIST
     PERFORM RUN-LIST
*>   A flying tick that starts on the ground: stored (0, -0.0784, 0.1178591) on stone; the toggle has turned flight on and jumped
*>   (vy 0.42); forward and jump held.
     MOVE WS-STONE TO WS-FLOOR
     MOVE 63 TO WS-CY
     MOVE -2 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE 0.05 TO WS-F
     MOVE WS-F TO MO-FLY-SPEED
     MOVE 1 TO MO-FLYING WS-HOLD-JUMP
     MOVE 0.42 TO MO-VY
     MOVE 0.1178591 TO MO-VZ
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "flight 59 7.8 worked (a flying tick that starts on the ground): ground acceleration, then the flying speed" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "0.57 0.492" TO WS-LIST
     MOVE 1 TO WS-KIND2
     MOVE "0.2158591 0.1668591" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE "flight 59 7.8 worked (a flying tick that starts on the ground): stored vy 0.2952 after the second tick" TO TL-CASE
     MOVE 0.2952 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "flight 59 7.8 worked (a flying tick that starts on the ground): stored vz 0.1518418 after the second tick" TO TL-CASE
     MOVE 0.1518418 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
*>   MOTION-FLY-INPUT alone: the keys cancel; the fall distance is reset (59 section 2.2 step 21); nothing without flight.
     PERFORM NEW-FLYER
     MOVE 1 TO MO-JUMPING MO-SHIFT
     MOVE 0.1 TO MO-VY
     MOVE 3 TO MO-FALL-DISTANCE
     CALL "MOTION-FLY-INPUT" USING MO-STATE
     MOVE "flight 59 6.4: jump and shift together leave vy" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "flight 59 2.2 step 21: a flying Player's fall distance is 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-FLYING MO-SHIFT
     MOVE 3 TO MO-FALL-DISTANCE
     CALL "MOTION-FLY-INPUT" USING MO-STATE
     MOVE "flight 59 6.4: not flying, the jump key adds nothing" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "flight 59 2.2 step 21: not flying, the fall distance is kept" TO TL-CASE
     MOVE 3 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     STOP RUN.

 NEW-FLYER.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 100 TO MO-Y WS-Y0
     MOVE 1 TO MO-FLYING
     MOVE 0.05 TO WS-F
     MOVE WS-F TO MO-FLY-SPEED.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-FLIGHT.
 COPY TESTSTATE.
 COPY MOWORLD.
