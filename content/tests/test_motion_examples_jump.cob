*> Implementation test of MOTION-JUMP (content/src/motion-travel.cob) through a test world (MOWORLD.cpy) of the standard set: the
*> jump decision and delay of docs/protocol/59-player-movement-simulation.md section 6.1 (every row of its table), the ground jump
*> of section 6.2 with the sprint push and Jump Boost, the block jump factor of section 8.4 (its worked rows for soul sand and
*> honey), and the jump arc of docs/protocol/13 section 9 and 59 section 7.2 "Worked: jumps" at every tick.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-JUMP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     CALL "TEST-MOWORLD-RESET"
     MOVE WS-STONE TO WS-FLOOR
     MOVE 63 TO WS-CY
     MOVE -2 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-Z

*>   6.1: the decision.
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1: on dry ground, delay 0: ground jump, vy 0.42" TO TL-CASE
     MOVE 0.42 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "jump 59 6.1: the ground jump sets the delay 10" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     MOVE MO-JUMP-DELAY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO MO-VY
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1: on ground with the delay running: nothing (vy stays 0)" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "jump 59 2.2 step 22: the delay counts down by one each tick (9 after the next)" TO TL-CASE
     MOVE 9 TO TL-EXPECTED-N
     MOVE MO-JUMP-DELAY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO MO-JUMPING
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1: jump not held: the delay is set to 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-JUMP-DELAY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING MO-FLYING
     MOVE 5 TO MO-JUMP-DELAY
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1: flying: nothing" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "jump 59 6.1: flying: the delay is cleared" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-JUMP-DELAY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING MO-IN-WATER
     MOVE 0.888889 TO MO-WATER-HEIGHT
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1: standing in a source block of water 1 deep (height 0.888889): vy + 0.04" TO TL-CASE
     MOVE 0.04 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "jump 59 6.1: swimming up sets no delay" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-JUMP-DELAY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING MO-IN-WATER
     MOVE 0.333 TO MO-WATER-HEIGHT
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1: standing in water of height 0.333 on the floor: ground jump" TO TL-CASE
     MOVE 0.42 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING MO-IN-LAVA
     MOVE 0.333 TO MO-LAVA-HEIGHT
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1: standing in lava of height 0.333: ground jump" TO TL-CASE
     MOVE 0.42 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING MO-IN-LAVA
     MOVE 0.9 TO MO-LAVA-HEIGHT
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1 branch 2: on the ground in lava of height 0.9 (above 0.4): swim up, vy + 0.04" TO TL-CASE
     MOVE 0.04 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING MO-IN-WATER
     MOVE 0 TO MO-ON-GROUND
     MOVE 0.2 TO MO-WATER-HEIGHT
     MOVE -0.1 TO MO-VY
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1: in water, off the ground, any height: vy + 0.04 (-0.1 becomes -0.06)" TO TL-CASE
     MOVE -0.06 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING
     MOVE 0 TO MO-ON-GROUND
     MOVE -0.1 TO MO-VY
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.1 branch 4: in the air, dry: nothing" TO TL-CASE
     MOVE -0.1 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR

*>   6.2: the ground jump.
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING MO-SPRINTING
     MOVE 0.05 TO MO-VZ
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.2: sprinting at yaw 0: 0.2 is added on z (0.05 becomes 0.25)" TO TL-CASE
     MOVE 0.25 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "jump 59 6.2: sprinting at yaw 0: nothing on x" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING MO-SPRINTING
     MOVE 90 TO MO-YAW
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.2: sprinting at yaw 90: -0.2 on x (-sin(yaw) x 0.2)" TO TL-CASE
     MOVE -0.2 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING
     MOVE 1 TO MO-JUMP-BOOST
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.2: Jump Boost of amplifier 1 adds 0.1 x 2: power 0.62" TO TL-CASE
     MOVE 0.62 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-JUMPING
     MOVE 1 TO MO-VY
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 6.2: vy is the greater of the power and the old value (1.0 stays)" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR

*>   The jump arc (13 section 9; 59 7.2 "Worked: jumps"), jump held.
     PERFORM GROUND-PLAYER
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "jump arc 59 7.2 / 13 9" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "0.42 0.3332 0.248136 0.1647733 0.0830778 0.0030163 -0.0754441 -0.1523352 -0.2276885 -0.3015347 -0.3739040 -0.1212968" TO WS-LIST
     MOVE 5 TO WS-KIND2
     MOVE "0.3332 0.248136 0.1647733 0.0830778 0.0030163 -0.0754441 -0.1523352 -0.2276885 -0.3015347 -0.3739040 -0.4448260 -0.0784" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE "jump arc 59 7.2: after tick 12 the player is on the ground" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM GROUND-PLAYER
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "jump arc 59 7.2 / 13 9 (jump held: tick 13 jumps again)" TO WS-NAME
     MOVE 4 TO WS-KIND1
     MOVE "0.42 0.7532 1.001336 1.1661093 1.2491871 1.2522033 1.1767593 1.0244241 0.7967356 0.4952009 0.1212968 0 0.42" TO WS-LIST
     PERFORM RUN-LIST

*>   8.4: the block jump factor.
     CALL "TEST-MOWORLD-RESET"
     MOVE WS-HONEY TO WS-FLOOR
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 63.9375 TO MO-Y WS-BASE-Y
     PERFORM SETTLE
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "jump 59 8.4 worked: jump from honey (power 0.21)" TO WS-NAME
     MOVE 4 TO WS-KIND1
     MOVE "0.21 0.3374 0.383852 0.3509749 0.2403554 0.0535483 0" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "jump 59 8.4 worked: jump from honey: lands on tick 7" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "TEST-MOWORLD-RESET"
     MOVE WS-SOUL TO WS-FLOOR
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 63.875 TO MO-Y
     PERFORM SETTLE
     MOVE 1 TO MO-JUMPING
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     MOVE "jump 59 8.4 worked: jump from soul sand: factor 1.0, power 0.42" TO TL-CASE
     MOVE 0.42 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     STOP RUN.

 GROUND-PLAYER.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y WS-BASE-Y
     PERFORM SETTLE
     MOVE 0 TO MO-VY.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-JUMP.
 COPY TESTSTATE.
 COPY MOWORLD.
