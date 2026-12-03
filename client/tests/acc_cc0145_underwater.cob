*> Acceptance test (CC-0145, the view with the eye under water). A real hosted superflat world of the standard content set with the
*> generated vanilla pack (CC_GENERATED_DIR; the grass at y -61), random ticks off; the console digs a trench of water (5 wide, 3 deep,
*> 22 long) down to the bedrock, closes its far end with a wall of white concrete and puts a block of white concrete beside the near
*> end, then teleports the player onto the trench's floor (feet at y -63, the eye at y -61.38, 1.27 under the water's surface) facing
*> along the trench. The eye gets under water through the server's teleport and the client's own fluid update (PL-EYES-WATER is not
*> written here). Seen at noon through the real window and MoltenVK (no test double), in each of the three lighting modes:
*>   - the fog RENDER-LIST-BUILD hands to the shim is the water fog (12 section 3.3): the colour visual/water_fog_color (#050533 where
*>     no biome overrides it), strength 1, the start visual/water_fog_start_distance (-8). The end is visual/water_fog_end_distance
*>     (96) times max(0.25, water vision); no document gives the water vision's value (CC-0145), so the end is printed (an INFO
*>     line) and not asserted;
*>   - in the picture the far wall (20.5 blocks from the eye) is bluer than the near block (2.5 blocks): the fog's share grows with
*>     the distance (tests/fixtures/png_region.py mirror: the redness of the far wall minus that of the near block, at least 2
*>     levels of 255 lower).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0145-UNDERWATER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"underwater".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-underwater".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 28.
 01 WS-FOLDER              PIC X(80) VALUE "Trench".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 6.
 01 WS-NAME                PIC X(64) VALUE "Trench".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 6.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-A                   PIC X(100).
 01 WS-B                   PIC X(60).
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-COMMAND             PIC X(400).
 01 WS-STATUS              BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-MODE-NAMES          PIC X(24) VALUE "beta    vanilla vibrant ".
 01 WS-MODE-NAME REDEFINES WS-MODE-NAMES PIC X(8) OCCURS 3 TIMES.
 01 WS-F1                  PIC -9.9999.
 01 WS-F2                  PIC -9.9999.
 01 WS-F3                  PIC -9.9999.
 01 WS-F4                  PIC -9.9999.
 01 WS-F5                  PIC -(4)9.99.
 01 WS-F6                  PIC -(4)9.99.
 01 WS-PX                  PIC -(6)9.99.
 01 WS-PZ                  PIC -(6)9.99.
 78 RECT-FAR               VALUE "412 232 30 20".
 78 RECT-NEAR              VALUE "120 200 60 60".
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
     MOVE "acceptance CC-0145 underwater: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The scene, relative to the player's cell: the trench, the far wall, the near block; then the player onto the trench's floor.
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule random_tick_speed 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE "-2 -63 -1 2 -61 20 minecraft:water" TO WS-A
     PERFORM RUN-FILL
     MOVE "-2 -63 21 2 -61 21 minecraft:white_concrete" TO WS-A
     PERFORM RUN-FILL
     MOVE "2 -63 3 2 -61 3 minecraft:white_concrete" TO WS-A
     PERFORM RUN-FILL
     COMPUTE WS-PX = WS-BX + 0.5
     COMPUTE WS-PZ = WS-BZ + 0.5
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Tester " FUNCTION TRIM(WS-PX) " -63 " FUNCTION TRIM(WS-PZ) " 0 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0145 underwater: Given the player stands on the floor of a trench of water 3 deep Then its eye is in water" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-EYES-WATER TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE SPACES TO CL-CMP-DIR
     STRING WS-DIR(1:WS-DIR-LENGTH) "/trench" DELIMITED BY SIZE INTO CL-CMP-DIR
     COMPUTE CL-CMP-DIR-LENGTH = WS-DIR-LENGTH + 7
     MOVE 6000 TO CL-CMP-TIME
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 6000 OR CL-CMP-DIR-LENGTH = 0
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         IF CL-CMP-PENDING = 1
             CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         END-IF
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     END-PERFORM

     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         COMPUTE CL-LIGHT-MODE = WS-I - 1
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0145 underwater: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws with the eye under water Then the fog handed to the shim is the water fog"
             " (#050533, strength 1, from -8)" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE WS-F1 ROUNDED = RL-FOG(1)
         COMPUTE WS-F2 ROUNDED = RL-FOG(2)
         COMPUTE WS-F3 ROUNDED = RL-FOG(3)
         COMPUTE WS-F4 ROUNDED = RL-FOG(4)
         COMPUTE WS-F5 ROUNDED = RL-FOG(5)
         COMPUTE WS-F6 ROUNDED = RL-FOG(6)
         MOVE SPACES TO TL-OBSERVED
         STRING WS-F1 " " WS-F2 " " WS-F3 " " WS-F4 " " WS-F5 DELIMITED BY SIZE INTO TL-OBSERVED
         MOVE " 0.0196  0.0196  0.2000  1.0000    -8.00" TO TL-EXPECTED
         DISPLAY "INFO water fog end " FUNCTION TRIM(WS-MODE-NAME(WS-I)) " " WS-F6
         MOVE "T" TO TL-MODE
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0145 underwater: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws a white wall 20.5 blocks away under water Then it is bluer than a white block 2.5 blocks away (2 levels of 255 or more)"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE LOW-VALUES TO WS-COMMAND
         STRING "python3 client/tests/fixtures/png_region.py mirror " WS-DIR(1:WS-DIR-LENGTH) " trench "
             FUNCTION TRIM(WS-MODE-NAME(WS-I)) " " RECT-FAR " " RECT-NEAR " -2550 -20 >> " WS-DIR(1:WS-DIR-LENGTH) "/compare.txt"
             DELIMITED BY SIZE INTO WS-COMMAND
         PERFORM RUN-COMMAND
     END-PERFORM

     CALL "SP-STOP" USING CLIENT-STATE
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.

*> fill with the six coordinates of WS-A, x and z relative to the player's cell.
 RUN-FILL.
     MOVE SPACES TO WS-B
     UNSTRING WS-A DELIMITED BY SPACE INTO WS-E(1) WS-E(2) WS-E(3) WS-E(4) WS-E(5) WS-E(6) WS-B
     COMPUTE WS-E(1) = FUNCTION NUMVAL(WS-E(1)) + WS-BX
     COMPUTE WS-E(3) = FUNCTION NUMVAL(WS-E(3)) + WS-BZ
     COMPUTE WS-E(4) = FUNCTION NUMVAL(WS-E(4)) + WS-BX
     COMPUTE WS-E(6) = FUNCTION NUMVAL(WS-E(6)) + WS-BZ
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " " FUNCTION TRIM(WS-E(5)) " " FUNCTION TRIM(WS-E(6)) " " FUNCTION TRIM(WS-B)
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE.

 RUN-COMMAND.
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0145-UNDERWATER.

 COPY CLTEST.
