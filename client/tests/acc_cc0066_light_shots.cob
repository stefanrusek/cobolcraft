*> Acceptance test (CC-0066 FR-006, the comparison facility; client/src/light-shots.cob): with an output folder set (--light-shots <folder>,
*> --light-shots-time <ticks>) the client writes one screenshot per lighting mode (beta.png, vanilla.png, vibrant.png) of the open world from
*> the fixed camera at the fixed time of day, puts the player's own mode back and ends the run with --screenshot-then-exit. Two runs give equal
*> files; a night run differs from a day run. The world is a real hosted world made from a seed with a small scene built through the console
*> (a roofed room with a lit glowtube inside), the frames go through the real window and MoltenVK (no test double).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0066-LIGHT-SHOTS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"light_shots".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-lightshots".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 28.
 01 WS-FOLDER              PIC X(80) VALUE "Scene".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 5.
 01 WS-NAME                PIC X(64) VALUE "Scene".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-I                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-RUN                 PIC X(8).
 01 WS-TIME                BINARY-LONG.
 01 WS-COMMAND             PIC X(300).
 01 WS-A                   PIC X(100).
 01 WS-B                   PIC X(100).
 01 WS-STATUS              BINARY-LONG.
 01 WS-WAITED              BINARY-LONG VALUE 0.
 01 WS-MODE-NAMES.
    05 FILLER              PIC X(8) VALUE "beta".
    05 FILLER              PIC X(8) VALUE "vanilla".
    05 FILLER              PIC X(8) VALUE "vibrant".
 01 FILLER REDEFINES WS-MODE-NAMES.
    05 WS-MODE-NAME        PIC X(8) OCCURS 3 TIMES.
 PROCEDURE DIVISION.
*>   The command line.
     CALL "CL-INIT" USING CLIENT-STATE
     INITIALIZE CL-ARGS
     MOVE 2 TO AR-COUNT
     MOVE "--name" TO AR-TEXT(1)
     MOVE 6 TO AR-LENGTH(1)
     MOVE "Tester" TO AR-TEXT(2)
     MOVE 6 TO AR-LENGTH(2)
     CALL "ARGS-PARSE" USING CLIENT-STATE CL-ARGS
     MOVE "acceptance CC-0066 light-shots: without the option no folder is set and the time of day is noon (6000)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 6000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = CL-CMP-DIR-LENGTH * 100000 + CL-CMP-TIME
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 6 TO AR-COUNT
     MOVE "--light-shots" TO AR-TEXT(3)
     MOVE 13 TO AR-LENGTH(3)
     MOVE "out/pictures" TO AR-TEXT(4)
     MOVE 12 TO AR-LENGTH(4)
     MOVE "--light-shots-time" TO AR-TEXT(5)
     MOVE 18 TO AR-LENGTH(5)
     MOVE "18000" TO AR-TEXT(6)
     MOVE 5 TO AR-LENGTH(6)
     CALL "ARGS-PARSE" USING CLIENT-STATE CL-ARGS
     MOVE "acceptance CC-0066 light-shots: --light-shots out/pictures --light-shots-time 18000 are read" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "out/pictures 12 18000" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE CL-CMP-DIR-LENGTH TO WS-E(1)
     MOVE CL-CMP-TIME TO WS-E(2)
     STRING CL-CMP-DIR(1:12) " " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A world from a seed, joined; the window and Vulkan.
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
     MOVE "acceptance CC-0066 light-shots: Given a world made from the seed lightfound is open" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The scene, from the player's place B: a turf floor, the space over it empty, a greystone room (walls, back and roof, open towards the
*>   camera) with a lit glowtube in its back corner, a pillar and a clear block outside.
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-BY = FUNCTION INTEGER(PL-Y)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE "-8 -1 -2 8 -1 16 cobolcraft:turf" TO WS-A
     PERFORM RUN-FILL
     MOVE "-8 0 -2 8 8 16 cobolcraft:void" TO WS-A
     PERFORM RUN-FILL
     MOVE "-3 0 8 3 3 13 cobolcraft:greystone" TO WS-A
     PERFORM RUN-FILL
     MOVE "-2 0 8 2 2 12 cobolcraft:void" TO WS-A
     PERFORM RUN-FILL
     MOVE "-2 0 12 -2 0 12 cobolcraft:glowtube[lit=true]" TO WS-A
     PERFORM RUN-FILL
     MOVE "5 0 6 5 2 6 cobolcraft:ledger_tile" TO WS-A
     PERFORM RUN-FILL
     MOVE "-5 0 5 -5 0 5 cobolcraft:lucite" TO WS-A
     PERFORM RUN-FILL
     MOVE 1 TO CL-CAM-SET
     COMPUTE CL-CAM-X = WS-BX + 0.5
     COMPUTE CL-CAM-Y = WS-BY + 2.6
     COMPUTE CL-CAM-Z = WS-BZ + 0.5
     MOVE 0 TO CL-CAM-YAW
     MOVE 8 TO CL-CAM-PITCH
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N

*>   Two day runs and a night run. The player's mode is vibrant; the night run ends the run (--screenshot-then-exit).
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     MOVE "day1" TO WS-RUN
     MOVE 6000 TO WS-TIME
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0066 light-shots: When the facility runs Then it finishes, the player's mode is back and the run goes on" TO TL-CASE
     MOVE "N" TO TL-MODE
     COMPUTE TL-EXPECTED-N = CC-LIGHT-VIBRANT
     COMPUTE TL-OBSERVED-N = CL-CMP-DIR-LENGTH * 1000 + CL-CMP-STEP * 100 + CL-QUIT * 10 + CL-LIGHT-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0066 light-shots: while the frame of a picture is not presented the facility waits (3 pictures, 3 waits)" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE WS-WAITED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0066 light-shots: Then " FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png is written, a PNG file"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE LOW-VALUES TO WS-COMMAND
         STRING 'test "$(head -c 4 ' WS-DIR(1:WS-DIR-LENGTH) "/day1/" FUNCTION TRIM(WS-MODE-NAME(WS-I))
             '.png | tail -c 3)" = PNG' DELIMITED BY SIZE INTO WS-COMMAND
         PERFORM RUN-COMMAND
     END-PERFORM
     MOVE "day2" TO WS-RUN
     PERFORM RUN-SHOTS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0066 light-shots: Given two runs Then their " FUNCTION TRIM(WS-MODE-NAME(WS-I)) " pictures are equal"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE LOW-VALUES TO WS-COMMAND
         STRING "cmp -s " WS-DIR(1:WS-DIR-LENGTH) "/day1/" FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png "
             WS-DIR(1:WS-DIR-LENGTH) "/day2/" FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png" DELIMITED BY SIZE INTO WS-COMMAND
         PERFORM RUN-COMMAND
     END-PERFORM
     MOVE "night" TO WS-RUN
     MOVE 18000 TO WS-TIME
     MOVE 1 TO CL-SHOT-EXIT
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0066 light-shots: with --screenshot-then-exit the run ends after the last picture" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CL-QUIT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0066 light-shots: the " FUNCTION TRIM(WS-MODE-NAME(WS-I)) " picture at night is not the one by day"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE LOW-VALUES TO WS-COMMAND
         STRING "! cmp -s " WS-DIR(1:WS-DIR-LENGTH) "/day1/" FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png "
             WS-DIR(1:WS-DIR-LENGTH) "/night/" FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png" DELIMITED BY SIZE INTO WS-COMMAND
         PERFORM RUN-COMMAND
     END-PERFORM
*>   A folder that cannot be made (its parent does not exist): no picture, one ERROR line per mode, and the facility still finishes.
     MOVE 0 TO CL-QUIT CL-SHOT-EXIT
     MOVE "none/sub" TO WS-RUN
     PERFORM RUN-SHOTS
     MOVE "acceptance CC-0066 light-shots: a folder that cannot be written gives no picture and the facility finishes" TO TL-CASE
     MOVE LOW-VALUES TO WS-COMMAND
     MOVE CL-CMP-DIR-LENGTH TO WS-E(1)
     STRING "test ! -e " WS-DIR(1:WS-DIR-LENGTH) "/none && test " FUNCTION TRIM(WS-E(1)) " = 0" DELIMITED BY SIZE INTO WS-COMMAND
     PERFORM RUN-COMMAND
     CALL "SP-STOP" USING CLIENT-STATE
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.

*> fill with the six coordinates of WS-A relative to B.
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

*> One run of the facility into <game directory>/<WS-RUN> at the time WS-TIME, frame by frame through the real window.
 RUN-SHOTS.
     MOVE SPACES TO CL-CMP-DIR
     STRING WS-DIR(1:WS-DIR-LENGTH) "/" FUNCTION TRIM(WS-RUN) DELIMITED BY SIZE INTO CL-CMP-DIR
     COMPUTE CL-CMP-DIR-LENGTH = WS-DIR-LENGTH + 1 + FUNCTION LENGTH(FUNCTION TRIM(WS-RUN))
     MOVE WS-TIME TO CL-CMP-TIME
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 6000 OR CL-CMP-DIR-LENGTH = 0
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
*>       A frame that is not presented while a picture is asked for: the facility waits for the shim (WS-WAITED counts those frames).
         IF CL-CMP-PENDING = 1
             CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
             ADD CL-CMP-PENDING TO WS-WAITED
         END-IF
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     END-PERFORM.

*> The shell command WS-COMMAND succeeds (the case TL-CASE).
 RUN-COMMAND.
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0066-LIGHT-SHOTS.

 COPY CLTEST.
