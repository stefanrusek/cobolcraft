*> Acceptance test (CC-0146, the first-person water overlay; docs/protocol/57-client-closures-1-rendering-and-animation.md sections 1.5
*> and 1.6a). A real hosted superflat world of the standard content set with the generated vanilla pack (CC_GENERATED_DIR, which holds
*> textures/misc/underwater.png; the grass at y -61), random ticks off, noon; the console digs a trench of water (5 wide, 3 deep, 22
*> long, 8 blocks beside the player) down to the bedrock with a wall and a block of white concrete, then teleports the player onto the
*> trench's floor facing along it (yaw 0, pitch 0). The eye gets under water through the server's teleport and the client's own fluid
*> update (PL-EYES-WATER is not written here). Through the real window and MoltenVK (no test double), in each of the three lighting
*> modes:
*>   - the render list holds one draw of the overlay's mesh (MESH-SLOT-HAND-WATER) with the UI pipeline and texture 7 (CC-TEX-SCREEN),
*>     after the hand's draws and before the UI's; the quad's texture coordinates are (4, 4), (0, 4), (0, 0), (4, 0) (yaw 0, pitch 0), its
*>     alpha 25 / 255 and its channels floor(b0 x 255) / 255 for the raw brightness the level gives at the eye's cell;
*>   - after 600 ticks in water (the water vision at its cap, so the fog no longer changes) a screenshot is taken; the console then
*>     makes the player a spectator (section 1.6a: a spectator draws no overlay; the list then holds no overlay draw) and the same
*>     frame is taken again. Over the near block's face the first picture is the second laid over with the texture at alpha
*>     25 / 255 x the texels' alpha (135 or 146 of 255: about 0.053) and tinted by the light at the eyes: its blue less red is that of
*>     the second picture x 0.947 plus (255 - 40) x 0.053 x b0, about 7 levels at the raw brightness 13 of the eye's cell
*>     (tests/fixtures/png_region.py tint: 4 to 11 levels).
*> Out of the water again (in creative mode, teleported back onto the grass) the list holds no such draw.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0146-WATER-OVERLAY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"overlay".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-wateroverlay".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 30.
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
 01 WS-FOUND               BINARY-LONG.
 01 WS-PIPE-SEEN           BINARY-LONG.
 01 WS-TEX-SEEN            BINARY-LONG.
 01 WS-ORDER               BINARY-LONG.
 01 WS-CLEAR-AT            BINARY-LONG.
 01 WS-UI-AT               BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-BRIGHT              BINARY-LONG.
 01 WS-CHANNEL             BINARY-LONG.
 01 WS-LEVEL               FLOAT-LONG.
 01 WS-CURVE               FLOAT-LONG.
 01 WS-D1                  PIC 9.
 01 WS-D2                  PIC 9.
 01 WS-D3                  PIC 9.
 01 WS-D4                  PIC 9.
 01 WS-D5                  PIC 9.
 01 WS-D6                  PIC 9.
 01 WS-D7                  PIC 9.
 01 WS-D8                  PIC 9.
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
*>   The FOV Effects option at 0 (fovEffectScale, 53 section 8.1): a spectator's flight then leaves the field of view as it is, so the two
*>   pictures below show the same view.
     MOVE 0 TO CL-FOV-EFFECT
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0146 overlay: Given a superflat world of the standard content set is open" TO TL-CASE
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
     MOVE "acceptance CC-0146 overlay: Given the player stands beside a trench of water Then its eye is not in water" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-EYES-WATER TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO WS-SHOTS
     STRING WS-DIR(1:WS-DIR-LENGTH) "/shots" X"00" DELIMITED BY SIZE INTO WS-SHOTS
     CALL "CBL_CREATE_DIR" USING WS-SHOTS
     MOVE 0 TO RETURN-CODE

*>   Onto the trench's floor: the eye is in water from the first client tick whose fluid update finds it there.
     COMPUTE WS-PX = WS-BX + 10.5
     COMPUTE WS-PZ = WS-BZ + 0.5
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-PX) " -63 " FUNCTION TRIM(WS-PZ) " 0 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 100 OR PL-EYES-WATER = 1
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     END-PERFORM
     MOVE "acceptance CC-0146 overlay: Given the player is teleported onto the floor of a trench of water 3 deep Then its eye is in water" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-EYES-WATER TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   600 ticks in water: the water vision is at its cap and the light of the changed cells has long arrived.
     MOVE 600 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         COMPUTE CL-LIGHT-MODE = WS-I - 1
         CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
         PERFORM FIND-DRAWS
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0146 overlay: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws with the eyes under water in first person Then the list has one overlay draw (the UI pipeline, texture 7), after the hand's depth clear and before the UI's draw"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE "N" TO TL-MODE
         MOVE 1271 TO TL-EXPECTED-N
         COMPUTE TL-OBSERVED-N = WS-FOUND * 1000 + WS-PIPE-SEEN * 100 + WS-TEX-SEEN * 10 + WS-ORDER
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0146 overlay: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws it at yaw 0 and pitch 0 Then the quad's texture coordinates are (4, 4), (0, 4), (0, 0), (4, 0), its alpha 25 / 255 and its channels those of the light at the eye's cell"
             DELIMITED BY SIZE INTO TL-CASE
         PERFORM QUAD-TEXT
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
     MOVE "overlay" TO WS-STAGE
     PERFORM TAKE-PICTURES
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamemode spectator Alice" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         COMPUTE CL-LIGHT-MODE = WS-I - 1
         CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
         PERFORM FIND-DRAWS
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0146 overlay: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws for a spectator with the eyes under water Then the list has no overlay draw (31: spectator, eyes in water, none)"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE "N" TO TL-MODE
         MOVE 31 TO TL-EXPECTED-N
         COMPUTE TL-OBSERVED-N = PL-MODE * 10 + PL-EYES-WATER + WS-FOUND * 100
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
     MOVE "plain" TO WS-STAGE
     PERFORM TAKE-PICTURES
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0146 overlay: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws the overlay Then the picture is the spectator's picture laid over with the texture (blue less red 4 to 11 levels above 0.947 x the spectator's)"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE LOW-VALUES TO WS-COMMAND
         STRING "python3 client/tests/fixtures/png_region.py tint " WS-DIR(1:WS-DIR-LENGTH) "/shots/overlay-"
             FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png " WS-DIR(1:WS-DIR-LENGTH) "/shots/plain-" FUNCTION TRIM(WS-MODE-NAME(WS-I)) ".png "
             RECT-NEAR " 40 110 >> " WS-DIR(1:WS-DIR-LENGTH) "/compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
         PERFORM RUN-COMMAND
     END-PERFORM

*>   Out of the water: in creative mode again, back onto the grass beside the trench.
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamemode creative Alice" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-PX = WS-BX + 0.5
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-PX) " -60 " FUNCTION TRIM(WS-PZ) " 0 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 100 OR PL-EYES-WATER = 0
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         COMPUTE CL-LIGHT-MODE = WS-I - 1
         CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
         PERFORM FIND-DRAWS
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0146 overlay: When the " FUNCTION TRIM(WS-MODE-NAME(WS-I))
             " mode draws with the eyes out of water again in creative mode Then the list has no overlay draw (100: creative, eyes out, none)" DELIMITED BY SIZE INTO TL-CASE
         MOVE "N" TO TL-MODE
         MOVE 100 TO TL-EXPECTED-N
         COMPUTE TL-OBSERVED-N = WS-FOUND + PL-EYES-WATER * 10 + PL-MODE * 100
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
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

*> The overlay's draws of the list: WS-FOUND their number, WS-PIPE-SEEN and WS-TEX-SEEN the pipeline and texture of the last, WS-ORDER 1
*> when it comes after a depth clear (slot -1: the hand pass) and before the UI's draw.
 FIND-DRAWS.
     MOVE 0 TO WS-FOUND WS-PIPE-SEEN WS-TEX-SEEN WS-ORDER WS-CLEAR-AT WS-UI-AT WS-AT
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > RL-DRAW-COUNT
         EVALUATE RL-D-SLOT(WS-R)
             WHEN -1
                 MOVE WS-R TO WS-CLEAR-AT
             WHEN MESH-SLOT-UI
                 MOVE WS-R TO WS-UI-AT
             WHEN MESH-SLOT-HAND-WATER
                 ADD 1 TO WS-FOUND
                 MOVE WS-R TO WS-AT
                 MOVE RL-D-PIPELINE(WS-R) TO WS-PIPE-SEEN
                 MOVE RL-D-TEX(WS-R) TO WS-TEX-SEEN
         END-EVALUATE
     END-PERFORM
     IF WS-AT > 0 AND WS-CLEAR-AT > 0 AND WS-CLEAR-AT < WS-AT AND WS-AT < WS-UI-AT
         MOVE 1 TO WS-ORDER
     END-IF.

*> The quad as text (the corners' texture coordinates, alpha, red) and what section 1.6a gives for the raw brightness of the eye's cell.
 QUAD-TEXT.
     COMPUTE WS-CX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-CY = FUNCTION INTEGER(PL-Y + 1.62)
     COMPUTE WS-CZ = FUNCTION INTEGER(PL-Z)
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE WS-CX WS-CY WS-CZ WS-BRIGHT
     COMPUTE WS-LEVEL = WS-BRIGHT / 15
     COMPUTE WS-CURVE = WS-LEVEL / (4 - 3 * WS-LEVEL)
     COMPUTE WS-CHANNEL = FUNCTION INTEGER(WS-CURVE * 255)
     COMPUTE WS-F1 ROUNDED = WS-CHANNEL / 255
     MOVE SPACES TO TL-EXPECTED
     STRING "4 4 0 4 0 0 4 0  0.0980 " WS-F1 DELIMITED BY SIZE INTO TL-EXPECTED
     DISPLAY "INFO raw brightness at the eye's cell " WS-BRIGHT " channel " WS-CHANNEL
     MOVE RL-HW-U(1) TO WS-D1
     MOVE RL-HW-V(1) TO WS-D2
     MOVE RL-HW-U(2) TO WS-D3
     MOVE RL-HW-V(2) TO WS-D4
     MOVE RL-HW-U(3) TO WS-D5
     MOVE RL-HW-V(3) TO WS-D6
     MOVE RL-HW-U(6) TO WS-D7
     MOVE RL-HW-V(6) TO WS-D8
     COMPUTE WS-F2 ROUNDED = RL-HW-A(1)
     COMPUTE WS-F3 ROUNDED = RL-HW-R(1)
     MOVE SPACES TO TL-OBSERVED
     STRING WS-D1 " " WS-D2 " " WS-D3 " " WS-D4 " " WS-D5 " " WS-D6 " " WS-D7 " " WS-D8 " " WS-F2 " " WS-F3
         DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "T" TO TL-MODE.

*> One screenshot per lighting mode as <game directory>/shots/<WS-STAGE>-<mode>.png, on frames without a client tick.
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
     END-PERFORM.

 RUN-COMMAND.
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0146-WATER-OVERLAY.

 COPY CLTEST.
