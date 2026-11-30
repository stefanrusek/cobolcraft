*> Acceptance test (CC-0071, the vibrant mode's shadows stand still; client/src/shadow.cob): a real hosted world made from a seed, the
*> player moved to (1000.5, 200, 1000.5) on a turf platform there, a greystone ledge one block high along Z west of the player, seen
*> straight down from 4 blocks above the platform through the real window and MoltenVK (no test double); the pictures are those of the
*> comparison facility (light-shots.cob), read back by tests/fixtures/png_region.py (modes still and shift). With the camera's yaw 0
*> and pitch 90 the picture's right is the world's -X (west) and a block of the platform is 85.7 pixels (854 x 480, 70 degrees). In
*> the afternoon the ledge's shadow lies to the east of it; its edge crosses the rectangle (345, 230) 160 x 20 from top to bottom. Over
*> eight ticks the sun moves 0.12 degrees and the edge of a one-block ledge's shadow 0.004 block (0.4 pixel).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0071-STILL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"still".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-still".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 23.
 01 WS-FOLDER              PIC X(80) VALUE "Scene".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 5.
 01 WS-NAME                PIC X(64) VALUE "Scene".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-PX                  PIC -(6)9.9.
 01 WS-PZ                  PIC -(6)9.9.
 01 WS-LINE                PIC X(257).
 01 WS-RUN                 PIC X(12).
 01 WS-TIME                BINARY-LONG.
 01 WS-COMMAND             PIC X(400).
 01 WS-A                   PIC X(100).
 01 WS-B                   PIC X(100).
 01 WS-STATUS              BINARY-LONG.
 01 WS-KIND                PIC X(8) VALUE SPACES.     *> the mode of png_region.py: still or shift
 01 WS-T                   BINARY-LONG.
 01 WS-DIGIT               PIC 9.
 01 WS-STEPS               BINARY-LONG.
 01 WS-DIR-X               FLOAT-LONG.
 01 WS-ARGS                PIC X(200).
 78 RECT-EDGE              VALUE "345 230 160 20".
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     INITIALIZE CL-ARGS
     MOVE 2 TO AR-COUNT
     MOVE "--name" TO AR-TEXT(1)
     MOVE 6 TO AR-LENGTH(1)
     MOVE "Tester" TO AR-TEXT(2)
     MOVE 6 TO AR-LENGTH(2)
     CALL "ARGS-PARSE" USING CLIENT-STATE CL-ARGS
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     CALL STATIC "cc_win_open" USING BY VALUE WS-W BY VALUE WS-H BY REFERENCE WS-TITLE
         BY VALUE WS-HIDDEN RETURNING WS-RC
     CALL STATIC "cc_vk_init" RETURNING WS-RC
     MOVE SCR-CREATE-WORLD TO SM-SCREEN
     MOVE "lightfound" TO SM-EDIT-SEED
     MOVE 10 TO SM-EDIT-SEED-LENGTH
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0071 still: Given a world made from the seed lightfound is open" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT


*>   The scene: the player to the place far from the world's origin, the platform under them, the ledge.
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice 1000.5 230 1000.5" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-BX WS-BY WS-BZ
     MOVE "988 199 988 1012 199 1012 cobolcraft:turf" TO WS-A
     PERFORM RUN-FILL
     MOVE "1002 200 990 1002 200 1010 cobolcraft:greystone" TO WS-A
     PERFORM RUN-FILL
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice 1000.5 200 1000.5" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0071 still: Given the player stands on the platform at (1000.5, 200, 1000.5)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 111 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-X > 1000.4 AND PL-X < 1000.6 AND PL-Z > 1000.4 AND PL-Z < 1000.6
         ADD 100 TO TL-OBSERVED-N
     END-IF
     IF PL-Y > 199.99 AND PL-Y < 200.01
         ADD 10 TO TL-OBSERVED-N
     END-IF
     IF PL-ON-GROUND = 1
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO CL-CAM-SET
     MOVE 1004 TO CL-CAM-X
     MOVE 204 TO CL-CAM-Y
     MOVE 1000.5 TO CL-CAM-Z
     MOVE 0 TO CL-CAM-YAW
     MOVE 90 TO CL-CAM-PITCH
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE

*>   Eight consecutive ticks of the afternoon, the camera still.
     PERFORM VARYING WS-T FROM 0 BY 1 UNTIL WS-T > 7
         MOVE WS-T TO WS-DIGIT
         MOVE SPACES TO WS-RUN
         STRING "t" WS-DIGIT DELIMITED BY SIZE INTO WS-RUN
         COMPUTE WS-TIME = 9100 + WS-T
         PERFORM RUN-SHOTS
         IF WS-T = 0
             MOVE RL-SH-DIR(1) TO WS-DIR-X
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0071 still: Given the afternoon (ticks 9100 to 9107) the sun stands in the west, 50 to 60 degrees up, and has moved between the first and the last tick" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 111 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF RL-SH-DIR(1) < 0
         ADD 100 TO TL-OBSERVED-N
     END-IF
     IF RL-SH-DIR(2) > 0.766 AND RL-SH-DIR(2) < 0.866
         ADD 10 TO TL-OBSERVED-N
     END-IF
     IF RL-SH-DIR(1) < WS-DIR-X
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0071 still: Given a still camera When eight ticks pass Then the ledge's shadow edge never moves back (0.3 pixel) and moves 1.5 pixels at most (the sun's own 0.4)" TO TL-CASE
     MOVE "still" TO WS-KIND
     MOVE "30 150 t0 t1 t2 t3 t4 t5 t6 t7" TO WS-ARGS
     PERFORM RUN-EDGE

*>   The camera moved by parts of a block and turned a little, at the first tick again: the edge stays where it is in the world.
     MOVE 1004.3 TO CL-CAM-X
     MOVE "movex" TO WS-RUN
     MOVE 9100 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 still: When the camera moves 0.3 block east Then the edge moves 25.7 pixels to the right in the picture (within 0.5)" TO TL-CASE
     MOVE "shift" TO WS-KIND
     MOVE "-2621 -2521 t0 movex" TO WS-ARGS
     PERFORM RUN-EDGE
     MOVE 1004 TO CL-CAM-X
     MOVE 1000.8 TO CL-CAM-Z
     MOVE "movez" TO WS-RUN
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 still: When the camera moves 0.3 block along the ledge Then the edge keeps its place in the picture (within 0.5 pixel)" TO TL-CASE
     MOVE "-50 50 t0 movez" TO WS-ARGS
     PERFORM RUN-EDGE
     MOVE 1000.5 TO CL-CAM-Z
     MOVE 2 TO CL-CAM-YAW
     MOVE "yaw" TO WS-RUN
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 still: When the camera turns 2 degrees Then the edge keeps its place in the picture's middle rows (within 0.5 pixel)" TO TL-CASE
     MOVE "-50 50 t0 yaw" TO WS-ARGS
     PERFORM RUN-EDGE

     CALL "SP-STOP" USING CLIENT-STATE
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.

 RUN-FILL.
     MOVE SPACES TO WS-B
     UNSTRING WS-A DELIMITED BY SPACE INTO WS-E(1) WS-E(2) WS-E(3) WS-E(4) WS-E(5) WS-E(6) WS-B
     COMPUTE WS-E(1) = FUNCTION NUMVAL(WS-E(1)) + WS-BX
     COMPUTE WS-E(2) = FUNCTION NUMVAL(WS-E(2)) + WS-BY
     COMPUTE WS-E(3) = FUNCTION NUMVAL(WS-E(3)) + WS-BZ
     COMPUTE WS-E(4) = FUNCTION NUMVAL(WS-E(4)) + WS-BX
     COMPUTE WS-E(5) = FUNCTION NUMVAL(WS-E(5)) + WS-BY
     COMPUTE WS-E(6) = FUNCTION NUMVAL(WS-E(6)) + WS-BZ
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " " FUNCTION TRIM(WS-E(5)) " " FUNCTION TRIM(WS-E(6)) " " FUNCTION TRIM(WS-B)
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE.

 RUN-SHOTS.
     MOVE SPACES TO CL-CMP-DIR
     STRING WS-DIR(1:WS-DIR-LENGTH) "/" FUNCTION TRIM(WS-RUN) DELIMITED BY SIZE INTO CL-CMP-DIR
     COMPUTE CL-CMP-DIR-LENGTH = WS-DIR-LENGTH + 1 + FUNCTION LENGTH(FUNCTION TRIM(WS-RUN))
     MOVE WS-TIME TO CL-CMP-TIME
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 6000 OR CL-CMP-DIR-LENGTH = 0
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         IF CL-CMP-PENDING = 1
             CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         END-IF
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     END-PERFORM.

*> The edge measurement WS-KIND of png_region.py over the rectangle RECT-EDGE with the arguments WS-ARGS succeeds (the case TL-CASE).
 RUN-EDGE.
     MOVE LOW-VALUES TO WS-COMMAND
     STRING "python3 client/tests/fixtures/png_region.py " FUNCTION TRIM(WS-KIND) " " WS-DIR(1:WS-DIR-LENGTH) " " RECT-EDGE " "
         FUNCTION TRIM(WS-ARGS) " >> " WS-DIR(1:WS-DIR-LENGTH) "/compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0071-STILL.

 COPY CLTEST.
