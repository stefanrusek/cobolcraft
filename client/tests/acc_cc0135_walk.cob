*> Acceptance test (CC-0135, the planar water mirror while the view bobs). The scene of acc_cc0071_planar: a real hosted superflat world of
*> the standard content set with the generated vanilla pack (CC_GENERATED_DIR), a pool of water (9 by 8 cells) in the grass layer and a
*> wall of red concrete (3 wide, 4 high) behind its far side, seen at noon by a fixed camera (--camera: CL-CAM-SET) from 1.6 blocks above
*> the grass down onto the pool (yaw 0, pitch 50: no part of the wall is in the picture) through the real window and MoltenVK (no test
*> double). The player then walks backwards (the S key held), so the view bobs (VIEW-POSE: the bob of 53 section 15.2 is on the world view
*> in every camera mode); six pictures of the vibrant mode are taken, one every second tick of the walk, and measured by
*> tests/fixtures/png_region.py: in each of them the water in front of the wall is redder than the water beside it (the mirror image of
*> the wall that is not in the picture), as in the picture taken at rest.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0135-WALK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"walk".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-walk".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 22.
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
 01 WS-K                   PIC 9.
 01 WS-TRIES               BINARY-LONG.
 01 WS-KEY                 BINARY-LONG VALUE CC-KEY-S.
 01 WS-KIND                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-PATH                PIC X(128).
 01 WS-BOB                 PIC 9.999.
 78 RECT-MIRROR            VALUE "400 20 54 60".
 78 RECT-BESIDE            VALUE "520 20 54 60".
 78 RECT-SKY               VALUE "520 100 54 60".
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
     MOVE "acceptance CC-0135 walk: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The scene: the pool from 2 to 9 cells in front of the player's cell, the wall behind it.
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule random_tick_speed 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule advance_time false" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "time set 6000" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE "minecraft:water" TO WS-BLOCK
     COMPUTE WS-PX = WS-BX - 4
     COMPUTE WS-I = WS-BX + 4
     COMPUTE WS-Z = WS-BZ + 2
     COMPUTE WS-OPAQUE = WS-BZ + 9
     MOVE -61 TO WS-PY
     MOVE -61 TO WS-N
     PERFORM FILL-BLOCKS
     MOVE "minecraft:red_concrete" TO WS-BLOCK
     COMPUTE WS-PX = WS-BX - 1
     COMPUTE WS-I = WS-BX + 1
     COMPUTE WS-Z = WS-BZ + 10
     MOVE WS-Z TO WS-OPAQUE
     MOVE -60 TO WS-PY
     MOVE -57 TO WS-N
     PERFORM FILL-BLOCKS
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 1 TO CL-CAM-SET
     COMPUTE CL-CAM-X = WS-BX + 0.5
     MOVE -58.4 TO CL-CAM-Y
     COMPUTE CL-CAM-Z = WS-BZ - 1
     MOVE 0 TO CL-CAM-YAW
     MOVE 50 TO CL-CAM-PITCH
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     MOVE SPACES TO CL-CMP-DIR
     STRING WS-DIR(1:WS-DIR-LENGTH) "/lake" DELIMITED BY SIZE INTO CL-CMP-DIR
     COMPUTE CL-CMP-DIR-LENGTH = WS-DIR-LENGTH + 5
     MOVE 6000 TO CL-CMP-TIME
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 6000 OR CL-CMP-DIR-LENGTH = 0
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         IF CL-CMP-PENDING = 1
             CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         END-IF
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     END-PERFORM

     MOVE "acceptance CC-0135 walk: Given the vibrant picture at rest shows the wall's mirror image in the water (15 levels of 255 or more redder than beside it)" TO TL-CASE
     MOVE "vibrant" TO WS-MODE-NAME
     MOVE "150 2550" TO WS-BOUNDS
     PERFORM RUN-MIRROR

*>   The walk: the S key goes down and stays down; a picture every second tick from the eighth on.
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-KIND
     MOVE 7 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE SPACES TO WS-COMMAND
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 6
         CALL "TEST-TICKS" USING CLIENT-STATE WS-TWO
         IF WS-K = 1
             MOVE "acceptance CC-0135 walk: Given the player walks Then the view bobs (bob amount 0.05 or more)" TO TL-CASE
             MOVE "N" TO TL-MODE
             MOVE 1 TO TL-EXPECTED-N
             MOVE 0 TO TL-OBSERVED-N
             IF PL-BOB >= 0.05 AND CL-LIGHT-MODE = CC-LIGHT-VIBRANT
                 MOVE 1 TO TL-OBSERVED-N
             END-IF
             CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         END-IF
         COMPUTE WS-BOB ROUNDED = PL-BOB
         DISPLAY "walk picture " WS-K " bob " WS-BOB
         MOVE LOW-VALUES TO WS-PATH
         STRING WS-DIR(1:WS-DIR-LENGTH) "/lake/walk" WS-K ".png" DELIMITED BY SIZE INTO WS-PATH
         CALL STATIC "cc_vk_screenshot" USING BY REFERENCE WS-PATH RETURNING WS-RC
         MOVE CC-AGAIN TO WS-RC
         PERFORM VARYING WS-TRIES FROM 1 BY 1 UNTIL WS-TRIES > 20 OR WS-RC NOT = CC-AGAIN
             CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
             CALL STATIC "cc_vk_screenshot_result" RETURNING WS-RC
         END-PERFORM
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0135 walk: When the view bobs (picture " WS-K " of the walk) Then the water before the wall is redder than beside it (15 levels of 255 or more)"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE SPACES TO WS-MODE-NAME
         STRING "walk" WS-K DELIMITED BY SIZE INTO WS-MODE-NAME
         MOVE "150 2550" TO WS-BOUNDS
         PERFORM RUN-MIRROR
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

*> The redness of the mirror rectangle minus that of the rectangle beside it in the WS-MODE-NAME picture is within WS-BOUNDS (tenths).
 RUN-MIRROR.
     MOVE LOW-VALUES TO WS-COMMAND
     STRING "python3 client/tests/fixtures/png_region.py mirror " WS-DIR(1:WS-DIR-LENGTH) " lake " FUNCTION TRIM(WS-MODE-NAME) " "
         RECT-MIRROR " " RECT-BESIDE " " FUNCTION TRIM(WS-BOUNDS) " >> " WS-DIR(1:WS-DIR-LENGTH) "/compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
     PERFORM RUN-COMMAND.

 RUN-COMMAND.
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0135-WALK.

 COPY CLTEST.
