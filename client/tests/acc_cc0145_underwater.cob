*> Acceptance test (CC-0145, the water fog with the eye under water). A real hosted superflat world of the standard content set with
*> the generated vanilla pack (CC_GENERATED_DIR; the grass at y -61), random ticks off; the console digs a trench of water (5 wide,
*> 3 deep, 22 long, 8 blocks beside the player) down to the bedrock, closes its far end with a wall of white concrete and puts a block of
*> white concrete beside the near end, then teleports the player onto the trench's floor (feet at y -63, the eye at y -61.38, 1.27
*> under the water's surface) facing along the trench. The eye gets under water through the server's teleport and the client's own
*> fluid update, and the water vision grows through the client's own ticks (neither field is written here). Through the real window
*> and MoltenVK (no test double), in each of the three lighting modes, at the worked examples of docs/protocol/12-client-rendering.md
*> section 3.3g (plains data: the superflat world's biome has no water fog entry):
*>   - example 1, the first tick with the eye in water (counter 1, water vision 0.006): the fog RENDER-LIST-BUILD hands to the shim
*>     is the colour (0.020078, 0.020078, 0.2048), strength 1, start -8, end 24;
*>   - example 2, 100 ticks: (0.066667, 0.066667, 0.68), end 57.6; example 3, 200 ticks: (0.072941, 0.072941, 0.744), end 65.28;
*>     example 4, 600 ticks: (0.098039, 0.098039, 1.0), end 96;
*>   - in the screenshot of example 1 the far wall (20.5 blocks from the eye, fog value 28.5 / 32 = 0.89) has taken most of the fog
*>     colour against the near block (2.5 blocks, fog value 10.5 / 32 = 0.33): the share (0.89 - 0.33) / (1 - 0.33) = 0.84
*>     (tests/fixtures/png_region.py fogshare); in the screenshot of example 4 (fog values 28.5 / 104 = 0.27 and 10.5 / 104 = 0.10)
*>     the share is 0.19. The beta and the vanilla mode write the fogged colour as it is; the vibrant mode maps it through its tone
*>     curve, so its bounds are wider.
*> The pictures are whole frames (the HUD and the hand are in them), taken on frames without a client tick (the frame clock stands
*> still), so the water vision of a picture is that of its example.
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
 01 WS-EVENTS              PIC X(24).
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-NO-MS               BINARY-LONG VALUE 0.
 01 WS-R                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-SECTIONS            BINARY-LONG.
 01 WS-DIRTY               BINARY-LONG.
 01 WS-CLEAN               BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-PATH                PIC X(200).
 01 WS-SHOTS               PIC X(200).
 01 WS-STAGE               PIC X(12).
 01 WS-EXAMPLE             PIC X(60).
 01 WS-WANT                PIC X(60).
 01 WS-FOG-RGB             PIC X(12).
 01 WS-BOUNDS              PIC X(12).
 01 WS-BOUNDS-VIBRANT      PIC X(12).
 78 RECT-FAR               VALUE "390 222 30 12".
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

*>   The scene, relative to the player's cell (8 to 12 blocks beside it): the trench, the far wall, the near block.
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule random_tick_speed 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "time set 6000" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule advance_time false" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE "8 -63 -1 12 -61 20 minecraft:water" TO WS-A
     PERFORM RUN-FILL
     MOVE "8 -63 21 12 -61 21 minecraft:white_concrete" TO WS-A
     PERFORM RUN-FILL
     MOVE "12 -63 3 12 -61 3 minecraft:white_concrete" TO WS-A
     PERFORM RUN-FILL
*>   The chat lines of the commands have faded after 240 ticks.
     MOVE 240 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0145 underwater: Given the player stands beside a trench of water Then its eye is not in water" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-EYES-WATER TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO WS-SHOTS
     STRING WS-DIR(1:WS-DIR-LENGTH) "/shots" X"00" DELIMITED BY SIZE INTO WS-SHOTS
     CALL "CBL_CREATE_DIR" USING WS-SHOTS
     MOVE 0 TO RETURN-CODE

*>   Onto the trench's floor: the first client tick whose fluid update finds the eye in water is example 1.
     COMPUTE WS-PX = WS-BX + 10.5
     COMPUTE WS-PZ = WS-BZ + 0.5
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-PX) " -63 " FUNCTION TRIM(WS-PZ) " 0 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 100 OR PL-EYES-WATER = 1
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     END-PERFORM
     MOVE "acceptance CC-0145 underwater: Given the player is teleported onto the floor of a trench of water 3 deep Then its eye is in water" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-EYES-WATER TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "example 1, the first tick in water" TO WS-EXAMPLE
     MOVE " 0.0201  0.0201  0.2048  1.0000    -8.00    24.00" TO WS-WANT
     PERFORM CHECK-FOG
     MOVE "submerged" TO WS-STAGE
     MOVE "5 5 52" TO WS-FOG-RGB
     MOVE "700 950" TO WS-BOUNDS
     MOVE "500 1100" TO WS-BOUNDS-VIBRANT
     PERFORM TAKE-PICTURES
     MOVE 99 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "example 2, 100 ticks in water" TO WS-EXAMPLE
     MOVE " 0.0667  0.0667  0.6800  1.0000    -8.00    57.60" TO WS-WANT
     PERFORM CHECK-FOG
     MOVE 100 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "example 3, 200 ticks in water" TO WS-EXAMPLE
     MOVE " 0.0729  0.0729  0.7440  1.0000    -8.00    65.28" TO WS-WANT
     PERFORM CHECK-FOG
     MOVE 400 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "example 4, 600 ticks in water" TO WS-EXAMPLE
     MOVE " 0.0980  0.0980  1.0000  1.0000    -8.00    96.00" TO WS-WANT
     PERFORM CHECK-FOG
     MOVE "grown" TO WS-STAGE
     MOVE "25 25 255" TO WS-FOG-RGB
     MOVE "100 300" TO WS-BOUNDS
     MOVE "-100 450" TO WS-BOUNDS-VIBRANT
     PERFORM TAKE-PICTURES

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

*> The fog of the frame in each lighting mode is WS-WANT (the worked example WS-EXAMPLE of 12 section 3.3g).
 CHECK-FOG.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         COMPUTE CL-LIGHT-MODE = WS-I - 1
         CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0145 underwater: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws with the eye under water (" FUNCTION TRIM(WS-EXAMPLE)
             ") Then the fog handed to the shim is that example's colour, strength 1, start -8 and end" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE WS-F1 ROUNDED = RL-FOG(1)
         COMPUTE WS-F2 ROUNDED = RL-FOG(2)
         COMPUTE WS-F3 ROUNDED = RL-FOG(3)
         COMPUTE WS-F4 ROUNDED = RL-FOG(4)
         COMPUTE WS-F5 ROUNDED = RL-FOG(5)
         COMPUTE WS-F6 ROUNDED = RL-FOG(6)
         MOVE SPACES TO TL-OBSERVED
         STRING WS-F1 " " WS-F2 " " WS-F3 " " WS-F4 " " WS-F5 " " WS-F6 DELIMITED BY SIZE INTO TL-OBSERVED
         MOVE WS-WANT TO TL-EXPECTED
         MOVE "T" TO TL-MODE
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM.

*> One screenshot per lighting mode as <game directory>/shots/<WS-STAGE>-<mode>.png, on frames without a client tick, and the fog's
*> share in the far wall against the near block (fog colour WS-FOG-RGB, bounds WS-BOUNDS, for the vibrant mode WS-BOUNDS-VIBRANT).
 TAKE-PICTURES.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         COMPUTE CL-LIGHT-MODE = WS-I - 1
         CALL "WORLD-DIRTY-ALL" USING CLIENT-STATE
         CALL "WORLD-SECTIONS" USING CLIENT-STATE WS-SECTIONS
         MOVE 0 TO WS-CLEAN
         PERFORM VARYING WS-FRAMES FROM 1 BY 1 UNTIL WS-FRAMES > 6000 OR WS-CLEAN >= 20
             CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENTS WS-ZERO WS-NO-MS
             CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
             MOVE 0 TO WS-DIRTY
             PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > WR-COUNT OR WS-DIRTY = 1
                 IF WR-USED(WS-R) = 1
                     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > WS-SECTIONS OR WS-DIRTY = 1
                         MOVE WR-DIRTY(WS-R, WS-S) TO WS-DIRTY
                     END-PERFORM
                 END-IF
             END-PERFORM
             IF WS-DIRTY = 1
                 MOVE 0 TO WS-CLEAN
             ELSE
                 ADD 1 TO WS-CLEAN
             END-IF
         END-PERFORM
         MOVE SPACES TO WS-PATH
         STRING WS-DIR(1:WS-DIR-LENGTH) "/shots/" FUNCTION TRIM(WS-STAGE) "-" FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png" X"00"
             DELIMITED BY SIZE INTO WS-PATH
         CALL STATIC "cc_vk_screenshot" USING BY REFERENCE WS-PATH RETURNING WS-RC
         MOVE CC-AGAIN TO WS-RC
         PERFORM VARYING WS-FRAMES FROM 1 BY 1 UNTIL WS-FRAMES > 200 OR WS-RC NOT = CC-AGAIN
             CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENTS WS-ZERO WS-NO-MS
             CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
             CALL STATIC "cc_vk_screenshot_result" RETURNING WS-RC
         END-PERFORM
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0145 underwater: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws a white wall 20.5 blocks away under water (" FUNCTION TRIM(WS-STAGE)
             ") Then the fog's share in it against a white block 2.5 blocks away is within that example's bounds"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE LOW-VALUES TO WS-COMMAND
         IF WS-I = 3
             MOVE WS-BOUNDS-VIBRANT TO WS-BOUNDS
         END-IF
         STRING "python3 client/tests/fixtures/png_region.py fogshare " WS-DIR(1:WS-DIR-LENGTH) "/shots/" FUNCTION TRIM(WS-STAGE) "-"
             FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png " RECT-FAR " " RECT-NEAR " " FUNCTION TRIM(WS-FOG-RGB) " " FUNCTION TRIM(WS-BOUNDS)
             " >> " WS-DIR(1:WS-DIR-LENGTH) "/compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
         PERFORM RUN-COMMAND
     END-PERFORM.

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
