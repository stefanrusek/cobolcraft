*> Implementation test of the input of the motion engine (content/src/motion-travel.cob): the move vector of
*> docs/protocol/59-player-movement-simulation.md section 3.1, the modifiers of section 3.2 with its table of results, the
*> input-to-velocity step of section 3.3 with its worked example, and the sine table of docs/protocol/39-portals.md section 6.3
*> (the worked values for 90, -90 and 45 degrees). Values are compared to 7 decimals (one unit of the seventh is allowed).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-INPUT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CTMOTION.
 01 WS-MX                   BINARY-LONG.
 01 WS-MZ                   BINARY-LONG.
 01 WS-X                    FLOAT-LONG.
 01 WS-Z                    FLOAT-LONG.
 01 WS-ITEM                 FLOAT-LONG.
 01 WS-SLOW                 BINARY-LONG.
 01 WS-SNEAK                FLOAT-LONG.
 01 WS-ACCEL                FLOAT-LONG.
 01 WS-F                    FLOAT-SHORT.
 01 WS-ANGLE                FLOAT-LONG.
 01 WS-SIN                  FLOAT-LONG.
 01 WS-COS                  FLOAT-LONG.
 01 WS-WANT                 FLOAT-LONG.
 01 WS-GOT                  FLOAT-LONG.
 PROCEDURE DIVISION.
*>   3.1: the move vector.
     MOVE 0 TO WS-MX
     MOVE 1 TO WS-MZ
     CALL "MOTION-KEY-VECTOR" USING WS-MX WS-MZ WS-X WS-Z
     MOVE "input 59 3.1: forward only: x 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE WS-X TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.1: forward only: z 1" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     MOVE 1 TO WS-MX
     MOVE 1 TO WS-MZ
     CALL "MOTION-KEY-VECTOR" USING WS-MX WS-MZ WS-X WS-Z
     MOVE "input 59 3.1: forward and left: x 0.7071068 (the float of 1 / sqrt32(2))" TO TL-CASE
     MOVE 0.7071068 TO WS-WANT
     MOVE WS-X TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.1: forward and left: z equals x" TO TL-CASE
     MOVE WS-X TO WS-WANT
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.1: forward and left: the value is a single-precision number (narrowing leaves it unchanged)" TO TL-CASE
     MOVE WS-X TO WS-F
     MOVE WS-F TO WS-WANT
     COMPUTE TL-EXPECTED-N = 0
     COMPUTE TL-OBSERVED-N ROUNDED = (WS-X - WS-WANT) * 1.0E15
     PERFORM ASSERT-N
     MOVE -1 TO WS-MX
     MOVE -1 TO WS-MZ
     CALL "MOTION-KEY-VECTOR" USING WS-MX WS-MZ WS-X WS-Z
     MOVE "input 59 3.1: backward and right: x -0.7071068" TO TL-CASE
     MOVE -0.7071068 TO WS-WANT
     MOVE WS-X TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.1: backward and right: z -0.7071068" TO TL-CASE
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO WS-MX
     MOVE 0 TO WS-MZ
     MOVE 5 TO WS-X WS-Z
     CALL "MOTION-KEY-VECTOR" USING WS-MX WS-MZ WS-X WS-Z
     MOVE "input 59 3.1: no key (or both of a pair): the vector is (0, 0)" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(WS-X) + FUNCTION ABS(WS-Z)
     PERFORM NEAR

*>   3.2: the table of results.
     MOVE 0 TO WS-X
     MOVE 1 TO WS-Z
     MOVE 1 TO WS-ITEM
     MOVE 0 TO WS-SLOW
     MOVE 0.3 TO WS-SNEAK
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "input 59 3.2: forward: (0, 0.98): x" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE WS-X TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.2: forward: (0, 0.98): z" TO TL-CASE
     MOVE 0.98 TO WS-WANT
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     MOVE 1 TO WS-MX
     MOVE 1 TO WS-MZ
     CALL "MOTION-KEY-VECTOR" USING WS-MX WS-MZ WS-X WS-Z
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "input 59 3.2: forward and left: (0.7071067, 0.7071067), the square correction caps the length at 1: x" TO TL-CASE
     MOVE 0.7071067 TO WS-WANT
     MOVE WS-X TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.2: forward and left: z" TO TL-CASE
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO WS-X
     MOVE 1 TO WS-Z
     MOVE 1 TO WS-SLOW
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "input 59 3.2: forward, sneaking (sneaking speed 0.3): (0, 0.294)" TO TL-CASE
     MOVE 0.294 TO WS-WANT
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     CALL "MOTION-KEY-VECTOR" USING WS-MX WS-MZ WS-X WS-Z
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "input 59 3.2: forward and left, sneaking: (0.294, 0.294): x" TO TL-CASE
     MOVE 0.294 TO WS-WANT
     MOVE WS-X TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.2: forward and left, sneaking: z" TO TL-CASE
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO WS-X
     MOVE 1 TO WS-Z
     MOVE 0 TO WS-SLOW
     MOVE 0.2 TO WS-ITEM
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "input 59 3.2: forward, using a default item (0.2): (0, 0.196)" TO TL-CASE
     MOVE 0.196 TO WS-WANT
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     CALL "MOTION-KEY-VECTOR" USING WS-MX WS-MZ WS-X WS-Z
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "input 59 3.2: forward and left, using a default item: (0.196, 0.196): x" TO TL-CASE
     MOVE 0.196 TO WS-WANT
     MOVE WS-X TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.2: forward and left, using a default item: z" TO TL-CASE
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
*>   The direction (1, 0.5) has the distance 1.118034 to the unit square: a vector (0.5, 0.25) with no multiplier but 0.98 has the
*>   length 0.5478367, u = (0.8944272, 0.4472136), m = 0.5478367 x 1.118034 = 0.6125: the result is (0.5478367, 0.2739183).
     MOVE 0.5 TO WS-X
     MOVE 0.25 TO WS-Z
     MOVE 1 TO WS-ITEM
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "input 59 3.2: distance to the unit square 1.118034 for the direction (1, 0.5): (0.5, 0.25) gives x 0.5478367" TO TL-CASE
     MOVE 0.5478367 TO WS-WANT
     MOVE WS-X TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.2: the direction (1, 0.5): z 0.2739183" TO TL-CASE
     MOVE 0.2739183 TO WS-WANT
     MOVE WS-Z TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO WS-X WS-Z
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "input 59 3.2: a zero vector passes unchanged" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(WS-X) + FUNCTION ABS(WS-Z)
     PERFORM NEAR

*>   The sine table (39 section 6.3), called with f32(degrees x 0.017453292f).
     MOVE 90 TO WS-ANGLE
     CALL "MOTION-SINCOS" USING WS-ANGLE WS-SIN WS-COS
     MOVE "sine table 39 6.3: 90 degrees: sine 1.0 exactly" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (WS-SIN - 1) * 1.0E15
     PERFORM ASSERT-N
     MOVE "sine table 39 6.3: 90 degrees: cosine 1.2246468e-16, not 0 (in units of 1e-22)" TO TL-CASE
     MOVE 1224647 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-COS * 1.0E22
     PERFORM ASSERT-N
     MOVE -90 TO WS-ANGLE
     CALL "MOTION-SINCOS" USING WS-ANGLE WS-SIN WS-COS
     MOVE "sine table 39 6.3: -90 degrees (a negative index wraps): sine -1.0 exactly" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (WS-SIN + 1) * 1.0E15
     PERFORM ASSERT-N
     MOVE "sine table 39 6.3: -90 degrees: cosine 0.0 exactly" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-COS * 1.0E23
     PERFORM ASSERT-N
     MOVE 45 TO WS-ANGLE
     CALL "MOTION-SINCOS" USING WS-ANGLE WS-SIN WS-COS
     MOVE "sine table 39 6.3: 45 degrees: sine 0.7071067690849304 (in units of 1e-12)" TO TL-CASE
     MOVE 707106769085 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-SIN * 1.0E12
     PERFORM ASSERT-N
     MOVE "sine table 39 6.3: 45 degrees: cosine equals sine" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (WS-SIN - WS-COS) * 1.0E15
     PERFORM ASSERT-N

*>   3.3: turning the input into velocity.
     INITIALIZE MO-STATE
     MOVE 90 TO MO-YAW
     MOVE 0 TO WS-X
     MOVE 1 TO WS-Z
     MOVE 0 TO WS-SLOW
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE WS-X TO MO-STRAFE
     MOVE WS-Z TO MO-FORWARD
     MOVE 0.1 TO WS-F
     MOVE WS-F TO WS-ACCEL
     CALL "MOTION-RELATIVE" USING MO-STATE WS-ACCEL
     MOVE "input 59 3.3 worked: yaw 90, forward on ordinary ground: the velocity gains -0.098 on x" TO TL-CASE
     MOVE -0.098 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.3 worked: yaw 90: nothing on y" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.3 worked: yaw 90: nothing on z" TO TL-CASE
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE -90 TO MO-YAW
     MOVE 0 TO MO-VX MO-VZ
     CALL "MOTION-RELATIVE" USING MO-STATE WS-ACCEL
     MOVE "input 59 3.3: yaw -90 (the table index of a negative yaw): forward gains +0.098 on x" TO TL-CASE
     MOVE 0.098 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.3: yaw -90: z exactly 0 (the cosine entry is 0.0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VZ * 1.0E23
     PERFORM ASSERT-N
     MOVE 0 TO MO-YAW
     MOVE 0 TO MO-VX MO-VZ
     MOVE 1 TO MO-STRAFE MO-FORWARD
     CALL "MOTION-RELATIVE" USING MO-STATE WS-ACCEL
     MOVE "input 59 3.3: an impulse longer than 1 is normalised: (1, 1) at yaw 0 and 0.1 gains 0.0707107 on x" TO TL-CASE
     MOVE 0.0707107 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "input 59 3.3: (1, 1) at yaw 0: 0.0707107 on z" TO TL-CASE
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-VX MO-VZ
     MOVE 0.5 TO MO-STRAFE
     MOVE 0 TO MO-FORWARD
     CALL "MOTION-RELATIVE" USING MO-STATE WS-ACCEL
     MOVE "input 59 3.3: a strafe impulse 0.5 at yaw 0 and 0.1 gains 0.05 on x (left is +x at yaw 0)" TO TL-CASE
     MOVE 0.05 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE 0.25 TO MO-VX
     MOVE 0.0003 TO MO-STRAFE
     MOVE 0 TO MO-FORWARD
     CALL "MOTION-RELATIVE" USING MO-STATE WS-ACCEL
     MOVE "input 59 3.3: an impulse of squared length under 1.0E-7 adds nothing" TO TL-CASE
     MOVE 0.25 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     STOP RUN.

 NEAR.
     COMPUTE TL-EXPECTED-N ROUNDED = WS-WANT * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GOT * 10000000
     IF FUNCTION ABS(TL-EXPECTED-N - TL-OBSERVED-N) <= 1
         MOVE TL-EXPECTED-N TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-MOTION-EXAMPLES-INPUT.
