*> Implementation test of the effects and attributes inside the motion engine (docs/protocol/59 section 11.2 with the worked
*> examples of 11.2 and 11.3): Jump Boost in the ground jump, Levitation and Slow Falling in travel with their fall reset each
*> tick (12.2), Dolphin's Grace in water (7.4), the water movement efficiency (7.4; the Depth Strider rows) and the movement
*> efficiency in the block speed factor (8.3; the Soul Speed row). A stone floor at y 63 (z -1 to 1), a soul sand floor at y 63
*> (x 10, z -2 to 60), a pool of water (x 19 to 21, z 0 to 40, y 10 to 29 over stone).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-EFFECTS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-LEVEL                BINARY-LONG.
 01 WS-THIRD                FLOAT-SHORT VALUE 0.33333334.
 01 WS-E                    FLOAT-SHORT.
 01 WS-STEADY.
    05 FILLER               PIC X(10) VALUE "0.1606557".
    05 FILLER               PIC X(10) VALUE "0.1945849".
    05 FILLER               PIC X(10) VALUE "0.2158591".
    05 FILLER               PIC X(10) VALUE "0.1348006".
    05 FILLER               PIC X(10) VALUE "0.1606557".
    05 FILLER               PIC X(10) VALUE "0.1798165".
 01 WS-STEADY-TABLE REDEFINES WS-STEADY.
    05 WS-STEADY-ROW        PIC X(10) OCCURS 6 TIMES.
 01 WS-ROMAN                PIC X(9) VALUE "I  II III".
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM BUILD-WORLD

*>   11.2 worked, Jump Boost II from flat ground (power 0.62).
     PERFORM GROUND-PLAYER
     MOVE 0 TO MO-VY
     MOVE 1 TO MO-JUMP-BOOST
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "effects 59 11.2 worked: Jump Boost II from flat ground" TO WS-NAME
     MOVE 4 TO WS-KIND1
     MOVE "0.6200 1.1492 1.5894160 1.9424278 2.2099792 2.3937797 2.4955041 2.5167941" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 0 TO WS-HOLD-JUMP
     MOVE 8 TO WS-N
     PERFORM RUN-TICKS
     MOVE "effects 59 11.2 worked: Jump Boost II lands on tick 16" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   11.2 worked, Levitation I and II standing on the ground (vy -0.0784).
     PERFORM GROUND-PLAYER
     MOVE 0 TO MO-LEVITATION
     MOVE 5 TO MO-FALL-DISTANCE
     MOVE "effects 59 11.2 worked: Levitation I standing on the ground" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "0 0.0098 0.0174832 0.0235068 0.0282294" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "effects 59 12.2: Levitation resets the fall distance each tick" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 200 TO WS-N
     PERFORM RUN-TICKS
     MOVE "effects 59 11.2 worked: Levitation I: toward 0.0453704 a tick" TO WS-NAME
     MOVE "0.0453704" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM GROUND-PLAYER
     MOVE 1 TO MO-LEVITATION
     MOVE "effects 59 11.2 worked: Levitation II standing on the ground" TO WS-NAME
     MOVE "0 0.0196 0.0349664 0.0470137" TO WS-LIST
     PERFORM RUN-LIST

*>   11.2 worked, Slow Falling: the jump, and the free fall from rest with the fall distance of 12.2 (only the last move).
     PERFORM GROUND-PLAYER
     MOVE 0 TO MO-VY
     MOVE 1 TO MO-SLOW-FALLING
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "effects 59 11.2 worked: the jump under Slow Falling" TO WS-NAME
     MOVE "0.42 0.3332 0.248136 0.1647733 0.0830778 0.0030163 -0.0754441 -0.0837352 -0.0918605 -0.0998233" TO WS-LIST
     MOVE 5 TO WS-KIND2
     MOVE "- - - - - -0.0754441 -0.0837352" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 0 TO WS-HOLD-JUMP
     MOVE 6 TO WS-N
     PERFORM RUN-TICKS
     MOVE "effects 59 11.2 worked: the jump under Slow Falling is in the air on tick 16" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM DO-TICK
     MOVE "effects 59 11.2 worked: the jump under Slow Falling lands on tick 17" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 200 TO MO-Y
     MOVE 1 TO MO-SLOW-FALLING
     MOVE 9 TO MO-FALL-DISTANCE
     MOVE "effects 59 11.2 worked: Slow Falling, free fall from rest" TO WS-NAME
     MOVE "0 -0.0098 -0.019404 -0.0288159" TO WS-LIST
     MOVE 7 TO WS-KIND2
     MOVE "0 0.0098 0.019404 0.0288159" TO WS-LIST2
     PERFORM RUN-LIST
*>   The limit (the difference to it shrinks by 0.98f a tick): from vy -0.4899 at y 400, after 600 ticks.
     MOVE 400 TO MO-Y
     MOVE -0.4899 TO MO-VY
     MOVE 600 TO WS-N
     PERFORM RUN-TICKS
     PERFORM DO-TICK
     MOVE "effects 59 11.2 worked: Slow Falling: toward -0.49 a tick (the document's two decimals)" TO TL-CASE
     MOVE -49 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (MO-Y - WS-PREV-Y) * 100
     PERFORM ASSERT-N

*>   7.4 table: Dolphin's Grace, sprinting (the water drag 0.96f).
     PERFORM NEW-SWIMMER
     MOVE 1 TO MO-SPRINTING MO-SWIMMING MO-DOLPHIN
     MOVE 0.13000001 TO WS-F
     MOVE WS-F TO MO-ATTR-SPEED
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "effects 59 7.4: Dolphin's Grace, sprinting" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.0196 0.038416 0.0564794" TO WS-LIST
     PERFORM RUN-LIST

*>   11.3 worked: Depth Strider I, II, III (water movement efficiency f32(0.33333334f + 0.33333334f x (L - 1))) wading on the
*>   floor and off the ground: the steady displacement after 100 ticks.
     PERFORM VARYING WS-LEVEL FROM 1 BY 1 UNTIL WS-LEVEL > 3
         PERFORM NEW-SWIMMER
         MOVE 10 TO MO-Y
         PERFORM SETTLE
         PERFORM SET-STRIDER
         MOVE SPACES TO WS-NAME
         STRING "effects 59 11.3 worked: Depth Strider " FUNCTION TRIM(WS-ROMAN(WS-LEVEL * 3 - 2:3))
             " wading on the floor, steady" DELIMITED BY SIZE INTO WS-NAME
         MOVE WS-STEADY-ROW(WS-LEVEL) TO WS-LIST
         PERFORM RUN-STEADY
     END-PERFORM
     PERFORM VARYING WS-LEVEL FROM 1 BY 1 UNTIL WS-LEVEL > 3
         PERFORM NEW-SWIMMER
         PERFORM SET-STRIDER
         MOVE SPACES TO WS-NAME
         STRING "effects 59 11.3 worked: Depth Strider " FUNCTION TRIM(WS-ROMAN(WS-LEVEL * 3 - 2:3))
             " off the ground, steady" DELIMITED BY SIZE INTO WS-NAME
         MOVE WS-STEADY-ROW(WS-LEVEL + 3) TO WS-LIST
         PERFORM RUN-STEADY
     END-PERFORM

*>   11.3 worked: Soul Speed III on soul sand: movement speed 0.1615, movement efficiency 1 (the block speed factor is 1; 8.3).
     PERFORM NEW-PLAYER
     MOVE 10.5 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE 0.1615 TO WS-F
     MOVE WS-F TO MO-ATTR-SPEED
     MOVE 1 TO MO-ATTR-EFFICIENCY
     MOVE "effects 59 11.3 worked: Soul Speed III on soul sand, steady" TO WS-NAME
     MOVE "0.3486124" TO WS-LIST
     PERFORM RUN-STEADY
*>   Without the efficiency the soul sand's factor 0.4 stays (8.4 worked: 0.1250986 x 1.615 at this speed).
     PERFORM NEW-PLAYER
     MOVE 10.5 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 64 TO MO-Y
     PERFORM SETTLE
     MOVE 0.1615 TO WS-F
     MOVE WS-F TO MO-ATTR-SPEED
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE 100 TO WS-N
     PERFORM RUN-TICKS
     PERFORM DO-TICK
     MOVE "effects 59 8.3: the same speed without the movement efficiency is slower than 0.3486124" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MO-Z - WS-PREV-Z < 0.25
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     STOP RUN.

 SET-STRIDER.
     COMPUTE WS-E = WS-THIRD + WS-THIRD * (WS-LEVEL - 1)
     MOVE WS-E TO MO-ATTR-WATER.

*> Forward held for 100 ticks, then the displacement of the next tick against WS-LIST.
 RUN-STEADY.
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE 100 TO WS-N
     PERFORM RUN-TICKS
     MOVE 1 TO WS-KIND1
     PERFORM RUN-LIST
     MOVE 0 TO WS-HOLD-FORWARD.

 GROUND-PLAYER.
     MOVE 0 TO WS-HOLD-FORWARD WS-HOLD-JUMP
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y WS-BASE-Y
     PERFORM SETTLE.

 NEW-SWIMMER.
     MOVE 0 TO WS-HOLD-FORWARD WS-HOLD-JUMP
     PERFORM NEW-PLAYER
     MOVE 20.5 TO MO-X
     MOVE 0.5 TO MO-Z
     MOVE 15 TO MO-Y.

 BUILD-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 1 TO WS-FLUIDS
     MOVE 63 TO WS-CY
     MOVE WS-STONE TO WS-FLOOR
     MOVE -1 TO WS-Z0
     MOVE 1 TO WS-Z1
     PERFORM LAY-Z
     MOVE 10 TO WS-CX
     PERFORM VARYING WS-CZ FROM -2 BY 1 UNTIL WS-CZ > 60
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SOUL
     END-PERFORM
     PERFORM VARYING WS-CX FROM 19 BY 1 UNTIL WS-CX > 21
         PERFORM VARYING WS-CZ FROM 0 BY 1 UNTIL WS-CZ > 40
             MOVE 9 TO WS-CY
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
             PERFORM VARYING WS-CY FROM 10 BY 1 UNTIL WS-CY > 29
                 CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
             END-PERFORM
         END-PERFORM
     END-PERFORM.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-EFFECTS.
 COPY TESTSTATE.
 COPY MOWORLD.
