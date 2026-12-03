*> Acceptance test (CC-0071, the vibrant mode's second shadow map; client/src/shadow.cob, the world shaders): a real hosted world made
*> from a seed with the view distance 7, a turf platform 39 above the player's place B with a greystone wall 6 blocks tall and 5 long
*> at x -6, seen from 72 blocks to the north and 30 above the platform (yaw 0, pitch 22.62 degrees down: looking +Z, the picture's
*> right is -X) through the real window and MoltenVK (no test double); the pictures are those of the comparison facility
*> (light-shots.cob), read back by tests/fixtures/png_region.py. The wall and the ground east of it are 70 to 74 blocks from the eye
*> along the first shadow map's first axis (half extent 64): only the second map holds them. In the afternoon the wall's shadow lies
*> east of it: the platform at x -5 to -1, z -2 to 2 is the rectangle (422, 238) 10 x 4 of a picture 854 x 480; the platform at the
*> same x, z -9 to -5 (lit) is (422, 250) 10 x 5.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0071-FAR.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY COREAPI.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"far".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-far".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 21.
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
 01 WS-ARGS                PIC X(200).
 01 WS-SEVEN               BINARY-LONG VALUE 7.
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
     MOVE SP-SETTINGS TO CORE-SETTINGS
     MOVE 7 TO CS-VIEW-DISTANCE
     MOVE CORE-SETTINGS TO SP-SETTINGS
*>   the render distance setting 7: the view distance of the hosted world (CC-0170)
     CALL "TEST-RENDER-DISTANCE" USING CLIENT-STATE WS-SEVEN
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
     MOVE "acceptance CC-0071 far: Given a world made from the seed lightfound is open" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT


*>   The scene, from the player's place B.
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-BY = FUNCTION INTEGER(PL-Y)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE "-12 39 -12 12 39 12 cobolcraft:turf" TO WS-A
     PERFORM RUN-FILL
     MOVE "-6 40 -2 -6 45 2 cobolcraft:greystone" TO WS-A
     PERFORM RUN-FILL
     MOVE 1 TO CL-CAM-SET
     COMPUTE CL-CAM-X = WS-BX - 3
     COMPUTE CL-CAM-Y = WS-BY + 70
     COMPUTE CL-CAM-Z = WS-BZ - 72
     MOVE 0 TO CL-CAM-YAW
     MOVE 22.62 TO CL-CAM-PITCH
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     MOVE "far" TO WS-RUN
     MOVE 10000 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0071 far: Given the eye 72 blocks north of the wall Then the wall's place is outside the first shadow map (first axis clip above 1) and inside the second" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 11 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(RL-SH-LIGHT(9) * 70 + RL-SH-LIGHT(13)) > 1
         ADD 10 TO TL-OBSERVED-N
     END-IF
     IF FUNCTION ABS(RL-SH-FAR-LIGHT(9) * 74 + RL-SH-FAR-LIGHT(13)) < 0.85
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0071 far: Given vibrant and a wall beyond the first shadow map Then the ground east of the wall (its shadow) is at most 0.8 of the lit ground beside it" TO TL-CASE
     MOVE "far/vibrant.png 422 238 10 4 far/vibrant.png 422 250 10 5 0 800" TO WS-ARGS
     PERFORM RUN-EDGE
     MOVE "acceptance CC-0071 far: Given vanilla and the far wall Then both places are equally bright (within 5 %)" TO TL-CASE
     MOVE "far/vanilla.png 422 238 10 4 far/vanilla.png 422 250 10 5 950 1050" TO WS-ARGS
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

*> The comparison of png_region.py (picture and rectangle A, picture and rectangle B, the range of 1000 x mean A / mean B: WS-ARGS, the
*> pictures under the game directory) succeeds (the case TL-CASE).
 RUN-EDGE.
     MOVE LOW-VALUES TO WS-COMMAND
     STRING "cd " WS-DIR(1:WS-DIR-LENGTH) " && python3 ../../client/tests/fixtures/png_region.py " FUNCTION TRIM(WS-ARGS)
         " >> compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0071-FAR.

 COPY CLTEST.
