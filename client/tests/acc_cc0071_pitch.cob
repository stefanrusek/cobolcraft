*> Acceptance test (CC-0071, the vibrant mode's water reflections while the look goes down). A real hosted superflat world of the
*> standard content set with the generated vanilla pack (CC_GENERATED_DIR; the grass at y -61), random ticks off; the console puts a
*> pool of water (45 by 44 cells) into the grass layer and a wall of stone (7 wide, 6 high) behind its far side, right of the middle.
*> The eye hangs 1.6 blocks above the grass over the pool's near end (yaw 0). In the vibrant mode, through the real window and
*> MoltenVK (no test double), with the hand and the HUD in the frame, one screenshot is taken for every pitch from 0 to 60 degrees
*> down in steps of 2, at midnight (tick 18000) and at noon (tick 6000). tests/fixtures/png_region.py (mode `steps`) measures the
*> mean colour of a rectangle of the water left of the middle (below the horizon at every pitch, above the chat lines, clear of the
*> crosshair and of the wall's mirror image) in every picture: between two neighbouring pitches the colour changes by no more than
*> the bound (the sum over red, green and blue of the change of the means, in tenths of a level of 255: 50 at midnight, 150 at noon).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0071-PITCH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"pitch".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-pitch".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 23.
 01 WS-FOLDER              PIC X(80) VALUE "Lake".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Lake".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-EX                  PIC -(6)9.
 01 WS-EZ                  PIC -(6)9.
 01 WS-EY                  PIC -(6)9.
 01 WS-LINE                PIC X(257).
 01 WS-BLOCK               PIC X(100).
 01 WS-COMMAND             PIC X(400).
 01 WS-STATUS              BINARY-LONG.
 01 WS-ID                  PIC X(80).
 01 WS-ID-LENGTH           BINARY-LONG.
 01 WS-SPRITE              BINARY-LONG.
 01 WS-PX                  BINARY-LONG.
 01 WS-PY                  BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-OPAQUE              BINARY-LONG.
 01 WS-SHARE               FLOAT-LONG.
 01 WS-SHARE-SAPLING       FLOAT-LONG.
 01 WS-SHARE-SMALL         FLOAT-LONG.
 01 WS-REACH               FLOAT-LONG.
 01 WS-LOW                 PIC 9(6).
 01 WS-HIGH                PIC 9(6).
 01 WS-RECT                PIC X(40).
 01 B-ATLAS                PIC X(1073741824) BASED.
 01 WS-ROW                 BINARY-LONG.
 01 WS-SEC                 BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-MARKED              BINARY-LONG.
 01 WS-PLAIN               BINARY-LONG.
 01 WS-ALPHA-X             PIC X(4).
 01 WS-ALPHA REDEFINES WS-ALPHA-X FLOAT-SHORT.
 01 WS-MODE-NAME           PIC X(8).
 01 WS-BOUNDS              PIC X(24).
 01 B-MESH                 PIC X(1073741824) BASED.
 01 WS-PITCH               BINARY-LONG.
 01 WS-PITCH-TEXT          PIC 99.
 01 WS-TIME                BINARY-LONG.
 01 WS-TIME-TEXT           PIC 9(5).
 01 WS-ROUND               BINARY-LONG.
 01 WS-PATH                PIC X(300).
 01 WS-NAMES               PIC X(200).
 01 WS-POS                 BINARY-LONG.
 78 RECT-WATER             VALUE "100 262 330 58".
 01 WS-BOUND               PIC 9(4).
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
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     CALL "PACKS-RELOAD" USING CLIENT-STATE
     CALL STATIC "cc_win_open" USING BY VALUE WS-W BY VALUE WS-H BY REFERENCE WS-TITLE
         BY VALUE WS-HIDDEN RETURNING WS-RC
     CALL STATIC "cc_vk_init" RETURNING WS-RC
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0071 pitch: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The scene: the pool from 1 to 44 cells in front of the player's cell, the wall behind it.
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule random_tick_speed 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE "minecraft:water" TO WS-BLOCK
     COMPUTE WS-PX = WS-BX - 22
     COMPUTE WS-I = WS-BX + 22
     COMPUTE WS-Z = WS-BZ + 1
     COMPUTE WS-OPAQUE = WS-BZ + 44
     MOVE -61 TO WS-PY
     MOVE -61 TO WS-N
     PERFORM FILL-BLOCKS
     MOVE "minecraft:stone" TO WS-BLOCK
     COMPUTE WS-PX = WS-BX - 12
     COMPUTE WS-I = WS-BX - 6
     COMPUTE WS-Z = WS-BZ + 46
     COMPUTE WS-OPAQUE = WS-BZ + 47
     MOVE -60 TO WS-PY
     MOVE -55 TO WS-N
     PERFORM FILL-BLOCKS
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     CALL "WORLD-DIRTY-ALL" USING CLIENT-STATE
     MOVE 1 TO CL-CAM-SET
     COMPUTE CL-CAM-X = WS-BX + 0.5
     MOVE -58.4 TO CL-CAM-Y
     COMPUTE CL-CAM-Z = WS-BZ + 4
     MOVE 0 TO CL-CAM-YAW
     MOVE 0 TO CL-CAM-PITCH
     PERFORM VARYING WS-ROUND FROM 1 BY 1 UNTIL WS-ROUND > 2
         MOVE 18000 TO WS-TIME
         IF WS-ROUND = 2
             MOVE 6000 TO WS-TIME
         END-IF
         MOVE WS-TIME TO WS-TIME-TEXT
*>       The bound: 5 levels at midnight, 15 at noon.
         MOVE 50 TO WS-BOUND
         IF WS-ROUND = 2
             MOVE 150 TO WS-BOUND
         END-IF
         MOVE LOW-VALUES TO WS-LINE
         STRING "time set " WS-TIME-TEXT DELIMITED BY SIZE INTO WS-LINE
         CALL "CORE-CONSOLE" USING WS-LINE
         PERFORM 60 TIMES
             CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
             CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
         END-PERFORM
         MOVE SPACES TO WS-NAMES
         MOVE 1 TO WS-POS
         PERFORM VARYING WS-PITCH FROM 0 BY 2 UNTIL WS-PITCH > 60
             MOVE WS-PITCH TO CL-CAM-PITCH
             MOVE WS-PITCH TO WS-PITCH-TEXT
             PERFORM 4 TIMES
                 CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
                 CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
             END-PERFORM
             MOVE SPACES TO WS-PATH
             STRING WS-DIR(1:WS-DIR-LENGTH) "/t" WS-TIME-TEXT "-p" WS-PITCH-TEXT ".png" X"00" DELIMITED BY SIZE INTO WS-PATH
             CALL STATIC "cc_vk_screenshot" USING BY REFERENCE WS-PATH RETURNING WS-RC
             MOVE CC-AGAIN TO WS-RC
             PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 200 OR WS-RC NOT = CC-AGAIN
                 CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
                 CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
                 CALL STATIC "cc_vk_screenshot_result" RETURNING WS-RC
             END-PERFORM
             STRING "p" WS-PITCH-TEXT " " DELIMITED BY SIZE INTO WS-NAMES WITH POINTER WS-POS
         END-PERFORM
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0071 pitch: When the look goes down from 0 to 60 degrees in steps of 2 at tick " WS-TIME-TEXT
             " Then the water's colour changes by no more than " WS-BOUND " tenths of a level between two neighbouring steps"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE RECT-WATER TO WS-RECT
         PERFORM RUN-STEPS
     END-PERFORM

     CALL "SP-STOP" USING CLIENT-STATE
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.

*> fill WS-PX WS-PY WS-Z to WS-I WS-N WS-OPAQUE with WS-BLOCK.
 FILL-BLOCKS.
     MOVE LOW-VALUES TO WS-LINE
     MOVE WS-PX TO WS-EX
     MOVE WS-PY TO WS-EY
     MOVE WS-Z TO WS-EZ
     STRING "fill " FUNCTION TRIM(WS-EX) " " FUNCTION TRIM(WS-EY) " " FUNCTION TRIM(WS-EZ) " " DELIMITED BY SIZE INTO WS-LINE
     MOVE WS-I TO WS-EX
     MOVE WS-N TO WS-EY
     MOVE WS-OPAQUE TO WS-EZ
     MOVE LOW-VALUES TO WS-COMMAND
     STRING WS-LINE DELIMITED BY LOW-VALUE FUNCTION TRIM(WS-EX) " " FUNCTION TRIM(WS-EY) " " FUNCTION TRIM(WS-EZ) " " FUNCTION TRIM(WS-BLOCK)
         DELIMITED BY SIZE INTO WS-COMMAND
     MOVE WS-COMMAND(1:257) TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE.

*> The colour of the rectangle WS-RECT in the pictures of the time WS-TIME-TEXT changes by at most WS-BOUND between neighbouring pitches.
 RUN-STEPS.
     MOVE LOW-VALUES TO WS-COMMAND
     STRING "python3 client/tests/fixtures/png_region.py steps " WS-DIR(1:WS-DIR-LENGTH) " t" WS-TIME-TEXT "- " FUNCTION TRIM(WS-RECT) " "
         WS-BOUND " " FUNCTION TRIM(WS-NAMES) " >> " WS-DIR(1:WS-DIR-LENGTH) "/compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
     PERFORM RUN-COMMAND.

 RUN-COMMAND.
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0071-PITCH.

 COPY CLTEST.
