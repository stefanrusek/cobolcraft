*> Implementation test of the motion engine in water (docs/protocol/59 section 2.2 steps 5 and 7 with 29a section 8: heights, eyes, the
*> current, the fall reset in water, the halved fall distance in lava; 59 section 6.3 swim up and sink; the worked rows of the table of
*> 59 section 7.4; 59 section 7.7 with 53 section 9.1 the pitch steering of a swimmer; 53 section 9.2 the branch choice). The pool is
*> water sources at x -1 to 1, y 10 to 29, z 0 to 40 over a stone floor at y 9.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-WATER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-LAVA                 BINARY-LONG.
 01 WS-W1                   BINARY-LONG.
 01 WS-W2                   BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM BUILD-WORLD
     MOVE 1 TO WS-FLUIDS
     MOVE SPACES TO WS-LIST2
*>   The fluid update (59 section 2.2 step 5; 29a sections 8.2 and 8.3).
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 10 TO MO-Y
     MOVE 5 TO MO-FALL-DISTANCE
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "water 59 2.2 step 5: standing on the floor of the pool the Player is in water, the eyes in water" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-IN-WATER * 10 + MO-EYES-WATER
     PERFORM ASSERT-N
     MOVE "water 59 2.2 step 5: the water height is the top of the highest cell the box touches above the feet (29a 8.2: 2)" TO TL-CASE
     MOVE 2 TO WS-WANT
     MOVE MO-WATER-HEIGHT TO WS-GOT
     PERFORM NEAR
     MOVE "water 59 2.2 step 5: an update that finds the Player in water resets the fall distance" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "water 59 2.2 step 5: still water adds nothing to the velocity" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(MO-VX) + FUNCTION ABS(MO-VY) + FUNCTION ABS(MO-VZ)
     PERFORM NEAR
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 81.5 TO MO-Z
     MOVE 10 TO MO-Y
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "water 29a 8.3: in water flowing toward +z (levels 0, 1, 2) the current adds 0.014 to vz" TO TL-CASE
     MOVE 0.014 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 61.5 TO MO-Z
     MOVE 10 TO MO-Y
     MOVE 5 TO MO-FALL-DISTANCE
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "water 59 2.2 step 7: in lava the fall distance is halved (5 to 2.5), the Player in lava" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MO-IN-LAVA = 1 AND MO-IN-WATER = 0 AND MO-FALL-DISTANCE = 2.5
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
*>   The vertical rows of the table of 59 section 7.4.
     PERFORM NEW-SWIMMER
     MOVE "water 59 7.4: sinking, no keys" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "0 -0.005 -0.009 -0.0122 -0.01476" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 100 TO WS-N
     PERFORM RUN-TICKS
     MOVE "water 59 7.4: sinking, no keys: toward -0.025 a tick" TO WS-NAME
     MOVE "-0.025" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-SWIMMER
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "water 59 7.4 and 6.3: jump held, deep water" TO WS-NAME
     MOVE "0.04 0.067 0.0886 0.10588 0.119704" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-SWIMMER
     MOVE 1 TO MO-SHIFT
     MOVE "water 59 7.4 and 6.3: shift held, not swimming" TO WS-NAME
     MOVE "-0.04 -0.077 -0.1066 -0.13028 -0.149224" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-SWIMMER
     MOVE 1 TO MO-SLOW-FALLING
     MOVE "water 59 7.4: Slow Falling, sinking" TO WS-NAME
     MOVE "0 -0.003 -0.003025 -0.003045 -0.003061" TO WS-LIST
     PERFORM RUN-LIST
*>   The horizontal rows.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 10 TO MO-Y
     PERFORM SETTLE
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "water 59 7.4: wading on the floor, forward, no sprint" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.0196 0.03528 0.047824" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 100 TO WS-N
     PERFORM RUN-TICKS
     MOVE "water 59 7.4: wading: toward 0.098 a tick" TO WS-NAME
     MOVE "0.098" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-SWIMMER
     MOVE 1 TO MO-SPRINTING MO-SWIMMING
     MOVE 0.13000001 TO WS-F
     MOVE WS-F TO MO-ATTR-SPEED
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "water 59 7.4: swimming with sprint, level look" TO WS-NAME
     MOVE "0.0196 0.03724 0.053116" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 150 TO WS-N
     PERFORM RUN-TICKS
     MOVE "water 59 7.4: swimming with sprint: toward 0.196 a tick" TO WS-NAME
     MOVE "0.196" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "water 53 9.1: a level look keeps the swimmer at its height (y 15)" TO TL-CASE
     MOVE 15 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     PERFORM NEW-SWIMMER
     MOVE 1 TO MO-SPRINTING MO-SWIMMING MO-DOLPHIN
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "water 59 7.4: Dolphin's Grace, sprinting" TO WS-NAME
     MOVE "0.0196 0.038416 0.0564794" TO WS-LIST
     PERFORM RUN-LIST
*>   The pitch steering of a swimmer (53 section 9.1; the vertical drag 0.8 of 59 section 7.4 step 7, no falling adjustment while sprinting).
     PERFORM NEW-SWIMMER
     MOVE 1 TO MO-SPRINTING MO-SWIMMING
     MOVE 90 TO MO-PITCH
     MOVE "water 53 9.1: swimming, looking straight down (k 0.085): -0.085, then -0.068 + (-1 + 0.068) x 0.085" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "-0.085 -0.14722" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-SWIMMER
     MOVE 1 TO MO-SPRINTING MO-SWIMMING
     MOVE -90 TO MO-PITCH
     MOVE "water 53 9.1: swimming, looking straight up under water (k 0.06): 0.06, then 0.048 + (1 - 0.048) x 0.06" TO WS-NAME
     MOVE "0.06 0.10512" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-SWIMMER
     MOVE 29.2 TO MO-Y
     MOVE 1 TO MO-SPRINTING MO-SWIMMING
     MOVE -90 TO MO-PITCH
     MOVE "water 53 9.1: looking up at the surface without jump (no fluid 0.9 above the feet): no steering" TO WS-NAME
     MOVE "0" TO WS-LIST
     PERFORM RUN-LIST
*>   The branch choice (53 section 9.2; 59 section 7.1): a flying Player in water travels by the flight rule.
     PERFORM NEW-SWIMMER
     MOVE 1 TO MO-FLYING
     MOVE 0.05 TO WS-F
     MOVE WS-F TO MO-FLY-SPEED
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "water 53 9.2: a flying Player in water is not in the fluid branch: forward from rest" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.049 0.09359" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

*> A Player at rest in the middle of the pool (y 15), off the ground.
 NEW-SWIMMER.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 15 TO MO-Y.

 BUILD-WORLD.
     MOVE "lava" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-LAVA
     MOVE "water" TO WS-KEY
     MOVE "level=1" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-W1
     MOVE "level=2" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-W2
     PERFORM VARYING WS-CX FROM -1 BY 1 UNTIL WS-CX > 1
         PERFORM VARYING WS-CZ FROM 0 BY 1 UNTIL WS-CZ > 40
             MOVE 9 TO WS-CY
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
             PERFORM VARYING WS-CY FROM 10 BY 1 UNTIL WS-CY > 29
                 CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   Lava two deep at z 60 to 62; water flowing toward +z at z 80 to 82.
     MOVE 0 TO WS-CX
     PERFORM VARYING WS-CZ FROM 60 BY 1 UNTIL WS-CZ > 62
         MOVE 9 TO WS-CY
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
         MOVE 10 TO WS-CY
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LAVA
         MOVE 11 TO WS-CY
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LAVA
     END-PERFORM
     PERFORM VARYING WS-CZ FROM 80 BY 1 UNTIL WS-CZ > 82
         MOVE 9 TO WS-CY
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     END-PERFORM
     MOVE 10 TO WS-CY
     MOVE 80 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
     MOVE 81 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-W1
     MOVE 82 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-W2.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-WATER.
 COPY TESTSTATE.
 COPY MOWORLD.
