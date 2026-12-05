*> Acceptance test (CC-0216): a client started with no options file (no test selects a lighting mode here) draws the world in the
*> vibrant mode in each standard dimension: the overworld of Login, the Nether and the End of Respawn (the dimension types and packets of
*> the wire fixtures; the Nether has no sky light, so its frame has no shadow pass). In each dimension the player stands on a greystone
*> floor of 48 x 48 blocks and the fixed camera looks straight down at it from 4 blocks above; a frame is presented through the real
*> window and MoltenVK (no test double) and its screenshot differs over the middle of the picture from the screenshot of the same view
*> with the floor taken away (client/tests/fixtures/png_region.py differs), so the terrain is in the picture.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0216-DEFAULT-DIMENSIONS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 78 RECT-FLOOR             VALUE "327 140 200 200".
 01 WS-TITLE               PIC X(20) VALUE Z"default_dimensions".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-SERVER              BINARY-LONG.
 01 WS-FIXTURE             PIC X(256).
 01 WS-STAGE               PIC X(16).
 01 WS-STATE               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-SECTIONS            BINARY-LONG.
 01 WS-DIRTY               BINARY-LONG.
 01 WS-CLEAN               BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-EVENTS              PIC X(24).
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-NO-MS               BINARY-LONG VALUE 0.
 01 WS-SHOTS               PIC X(200).
 01 WS-PICTURE             PIC X(16).
 01 WS-PATH                PIC X(300).
 01 WS-COMMAND             PIC X(400).
 01 WS-STATUS              BINARY-LONG.
 01 WS-D1                  PIC 9.
 01 WS-D2                  PIC 9.
 01 WS-D3                  PIC 9.
 01 WS-D4                  PIC 9.
 PROCEDURE DIVISION.
*>   A default start: no options file, no lighting mode selected.
     CALL "SYSTEM" USING "rm -rf build/client-test-cc0216-dims"
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE "Alice" TO CL-NAME
     MOVE 5 TO CL-NAME-LENGTH
     MOVE "build/client-test-cc0216-dims" TO CL-GAME-DIR
     MOVE 29 TO CL-GAME-DIR-LENGTH
     CALL "CL-START" USING CLIENT-STATE
     CALL STATIC "cc_win_open" USING BY VALUE WS-W BY VALUE WS-H BY REFERENCE WS-TITLE
         BY VALUE WS-HIDDEN RETURNING WS-RC
     CALL STATIC "cc_vk_init" RETURNING WS-RC
     MOVE "build/client-test-cc0216-dims/shots" & X"00" TO WS-SHOTS
     CALL "CBL_CREATE_DIR" USING WS-SHOTS
     MOVE 0 TO RETURN-CODE

*>   The standard dimension types, then Login into the overworld.
     CALL "NET-BUFFERS-INIT" USING CLIENT-STATE WS-CONN
     CALL "TEST-LOOPBACK" USING CLIENT-STATE WS-CONN WS-SERVER
     MOVE PH-CONFIG TO CN-PHASE(WS-CONN)
     MOVE "contract/fixtures/wire/config-s2c-07-registry-data-worldgen-biome.hex" TO WS-FIXTURE
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-FIXTURE
     MOVE "contract/fixtures/wire/config-s2c-07-registry-data-dimension-type-standard.hex" TO WS-FIXTURE
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-FIXTURE
     MOVE PH-PLAY TO CN-PHASE(WS-CONN)
     MOVE "contract/fixtures/wire/play-s2c-32-login-all-dimensions-standard.hex" TO WS-FIXTURE
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-FIXTURE
     MOVE SCR-WORLD TO SM-SCREEN
     MOVE 1 TO CL-CAM-SET
     MOVE 0.5 TO CL-CAM-X CL-CAM-Z
     MOVE 14 TO CL-CAM-Y
     MOVE 0 TO CL-CAM-YAW
     MOVE 90 TO CL-CAM-PITCH

     MOVE "overworld" TO WS-STAGE
     PERFORM SHOW-DIMENSION
     MOVE "acceptance CC-0216 Given a default start in the overworld at noon When a frame is drawn Then it is presented (1) in the "
         & "vibrant mode (2) with sky light (1) and a shadow pass (1)" TO TL-CASE
     MOVE "minecraft:overworld 1 2 1 1" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0216 Given a default start in the overworld Then the floor is in the picture (it differs from the view "
         & "without the floor by 2 levels of 255 or more)" TO TL-CASE
     PERFORM COMPARE-PICTURES

     MOVE "contract/fixtures/wire/play-s2c-54-respawn-the-nether-standard.hex" TO WS-FIXTURE
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-FIXTURE
     MOVE "nether" TO WS-STAGE
     PERFORM SHOW-DIMENSION
     MOVE "acceptance CC-0216 Given a default start and a Respawn into the Nether When a frame is drawn Then it is presented (1) in "
         & "the vibrant mode (2) without sky light (0) and without a shadow pass (0)" TO TL-CASE
     MOVE "minecraft:the_nether 1 2 0 0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0216 Given a default start in the Nether Then the floor is in the picture (it differs from the view "
         & "without the floor by 2 levels of 255 or more)" TO TL-CASE
     PERFORM COMPARE-PICTURES

     MOVE "contract/fixtures/wire/play-s2c-54-respawn-the-end-standard.hex" TO WS-FIXTURE
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-FIXTURE
     MOVE "end" TO WS-STAGE
     PERFORM SHOW-DIMENSION
     MOVE "acceptance CC-0216 Given a default start and a Respawn into the End When a frame is drawn Then it is presented (1) in "
         & "the vibrant mode (2)" TO TL-CASE
     MOVE "minecraft:the_end 1 2" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED(22:)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0216 Given a default start in the End Then the floor is in the picture (it differs from the view "
         & "without the floor by 2 levels of 255 or more)" TO TL-CASE
     PERFORM COMPARE-PICTURES

     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.

*> The player loaded at (0.5, 10, 0.5) of the dimension entered, at noon; the picture <stage>-floor.png with the greystone floor (y 0 to
*> 9, blocks -16 to 31), then <stage>-empty.png with the floor taken away. TL-OBSERVED: "<dimension> <presented> <lighting mode> <sky
*> light> <shadow pass>" of the frame with the floor.
 SHOW-DIMENSION.
     MOVE 1 TO PL-LOADED PL-POSITIONED PL-ON-GROUND PL-SENT-FLAGS
     MOVE 0 TO LL-REASON
     MOVE 6000 TO PL-TIME
     MOVE 20 TO PL-HEALTH
     MOVE 0.5 TO PL-X PL-Z PL-SENT-X PL-SENT-Z
     MOVE 10 TO PL-Y PL-SENT-Y
     MOVE 0 TO PL-YAW PL-PITCH PL-SENT-YAW PL-SENT-PITCH
     MOVE 2 TO WS-STATE
     PERFORM FILL-FLOOR
     MOVE "floor" TO WS-PICTURE
     PERFORM TAKE-PICTURE
     MOVE WS-PRESENTED TO WS-D1
     MOVE CL-LIGHT-MODE TO WS-D2
     MOVE PL-HAS-SKY TO WS-D3
     MOVE RL-SH-ON TO WS-D4
     MOVE 0 TO WS-STATE
     PERFORM FILL-FLOOR
     MOVE "empty" TO WS-PICTURE
     PERFORM TAKE-PICTURE
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(PL-DIM-NAME) " " WS-D1 " " WS-D2 " " WS-D3 " " WS-D4 DELIMITED BY SIZE INTO TL-OBSERVED.

 FILL-FLOOR.
     PERFORM VARYING WS-X FROM -16 BY 1 UNTIL WS-X > 31
         PERFORM VARYING WS-Z FROM -16 BY 1 UNTIL WS-Z > 31
             PERFORM VARYING WS-Y FROM 0 BY 1 UNTIL WS-Y > 9
                 CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
             END-PERFORM
         END-PERFORM
     END-PERFORM.

*> Frames without a client tick until no section has waited for meshing for 20 frames, then the screenshot
*> <game directory>/shots/<stage>-<picture>.png.
 TAKE-PICTURE.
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
     STRING "build/client-test-cc0216-dims/shots/" FUNCTION TRIM(WS-STAGE) "-" FUNCTION TRIM(WS-PICTURE) ".png" X"00"
         DELIMITED BY SIZE INTO WS-PATH
     CALL STATIC "cc_vk_screenshot" USING BY REFERENCE WS-PATH RETURNING WS-RC
     MOVE CC-AGAIN TO WS-RC
     PERFORM VARYING WS-FRAMES FROM 1 BY 1 UNTIL WS-FRAMES > 200 OR WS-RC NOT = CC-AGAIN
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENTS WS-ZERO WS-NO-MS
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
         CALL STATIC "cc_vk_screenshot_result" RETURNING WS-RC
     END-PERFORM.

*> The two pictures of the stage differ over the floor's rectangle by 20 tenths of a level or more (the case TL-CASE).
 COMPARE-PICTURES.
     MOVE LOW-VALUES TO WS-COMMAND
     STRING "python3 client/tests/fixtures/png_region.py differs build/client-test-cc0216-dims/shots/" FUNCTION TRIM(WS-STAGE)
         "-floor.png build/client-test-cc0216-dims/shots/" FUNCTION TRIM(WS-STAGE) "-empty.png " RECT-FLOOR
         " 20 >> build/client-test-cc0216-dims/compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0216-DEFAULT-DIMENSIONS.

 COPY CLTEST.
