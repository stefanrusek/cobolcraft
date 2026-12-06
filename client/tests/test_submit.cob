*> Implementation test of client/src/submit.cob and CL-RUN of client/src/loop.cob against the real
*> window and MoltenVK (no test double, research R9; shim-abi.md §8, §9): the atlases are uploaded
*> through cc_vk_texture and the changed meshes through cc_vk_mesh (the upload marks are then
*> cleared), the draws are recorded in render-list order inside a presented frame; a run of CL-RUN
*> ends through the window's close-requested event.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-SUBMIT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"test_submit".
 01 WS-W                   BINARY-LONG VALUE 320.
 01 WS-H                   BINARY-LONG VALUE 240.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-MODE-WAS            BINARY-LONG.
 01 WS-QUERY               BINARY-LONG VALUE -1.
 01 WS-BYTES               BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-PATH                PIC X(256)
     VALUE "contract/fixtures/wire/play-s2c-2e-level-chunk-with-light-spawn.hex".
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-ID                  BINARY-LONG.
 01 WS-UPLOADS             BINARY-LONG.
 01 WS-DRAWS               BINARY-LONG.
 01 WS-MARK1               PIC 9.
 01 WS-I                   BINARY-LONG.
 01 WS-PRES                PIC 9.
 01 WS-MARK2               PIC 9.
 PROCEDURE DIVISION.
     CALL "SYSTEM" USING "rm -rf build/client-test-submit"
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE "Alice" TO CL-NAME
     MOVE 5 TO CL-NAME-LENGTH
     MOVE "build/client-test-submit" TO CL-GAME-DIR
     MOVE 24 TO CL-GAME-DIR-LENGTH
     CALL "CL-START" USING CLIENT-STATE
*>   The player's mode here is the vanilla mode (the default is vibrant, CC-0216): the frames of "another mode" below are its frames.
     CALL "TEST-LIGHT-VANILLA" USING CLIENT-STATE
     CALL STATIC "cc_win_open" USING BY VALUE WS-W BY VALUE WS-H BY REFERENCE WS-TITLE
         BY VALUE WS-HIDDEN RETURNING WS-RC
     CALL STATIC "cc_vk_init" RETURNING WS-RC
     MOVE SCR-WORLD TO SM-SCREEN
     MOVE 256 TO PL-HEIGHT
     MOVE 3 TO RG-BIOMES
     MOVE 4.5 TO PL-X
     MOVE 54 TO PL-Y
     MOVE 8.5 TO PL-Z
     MOVE -90 TO PL-YAW
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "TEST-LOAD-HEX" USING WS-PATH PB-BUFFER
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
     CALL "REPLICA-CHUNK-LOAD" USING CLIENT-STATE PB-BUFFER
     MOVE 1 TO PL-SLOT-COUNT(1)
     MOVE 1 TO PL-SLOT-ITEM(1)
     CALL "TEST-STEP" USING CLIENT-STATE
     MOVE RL-UPLOAD-COUNT TO WS-UPLOADS
     MOVE RL-DRAW-COUNT TO WS-DRAWS
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE "submit atlases and meshes are uploaded (marks cleared) and the frame's draws are "
         & "recorded and presented" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "1 uploads draws 0000" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     IF WS-PRESENTED = 1
         MOVE "1" TO TL-OBSERVED
     END-IF
     IF WS-UPLOADS > 1
         STRING FUNCTION TRIM(TL-OBSERVED) " uploads" DELIMITED BY SIZE INTO TL-OBSERVED
     END-IF
     IF WS-DRAWS > 1
         STRING FUNCTION TRIM(TL-OBSERVED) " draws" DELIMITED BY SIZE INTO TL-OBSERVED
     END-IF
     STRING FUNCTION TRIM(TL-OBSERVED) " " AT-UPLOAD(1) AT-UPLOAD(2) AT-UPLOAD(3) AT-UPLOAD(4)
         DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   An animated cell whose frame changed goes up alone (cc_vk_texture_update) and its mark clears; a
*>   whole atlas upload clears the marks too.
     MOVE 1 TO AN-COUNT
     MOVE 1 TO AN-SPRITE(1) AN-DIRTY(1)
     MOVE 16 TO AN-FRAME-W(1) AN-FRAME-H(1)
     ALLOCATE 1024 CHARACTERS INITIALIZED RETURNING AN-OUT(1)
     MOVE 0 TO AT-UPLOAD(1)
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE AN-DIRTY(1) TO WS-MARK1
     MOVE 1 TO AN-DIRTY(1) AT-UPLOAD(1)
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE AN-DIRTY(1) TO WS-MARK2
     FREE AN-OUT(1)
     MOVE 0 TO AN-COUNT
     MOVE "submit an animated cell is updated alone and its mark cleared; a whole atlas upload clears "
         & "the marks too" TO TL-CASE
     MOVE "0 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     STRING WS-MARK1 " " WS-MARK2 DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The glint textures (54 section 19.3): textures 5 and 6 go up when marked (the item glint 8 x 8 with a mip chain, the armour glint 2 x 2 without) and the marks clear; the frame is
*>   presented with the glint offset set.
     ALLOCATE 256 CHARACTERS INITIALIZED RETURNING GT-ITEM-ADDR
     ALLOCATE 16 CHARACTERS INITIALIZED RETURNING GT-ARMOR-ADDR
     MOVE 8 TO GT-ITEM-W GT-ITEM-H
     MOVE 2 TO GT-ARMOR-W GT-ARMOR-H
     MOVE 1 TO AT-UPLOAD(6) AT-UPLOAD(7)
     MOVE 0 TO WS-PRESENTED
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE "submit the marked glint textures are uploaded (marks cleared) and the frame is presented" TO TL-CASE
     MOVE "1 00" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-PRESENTED TO WS-MARK1
     STRING WS-MARK1 " " AT-UPLOAD(6) AT-UPLOAD(7) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     FREE GT-ITEM-ADDR GT-ARMOR-ADDR
     MOVE 0 TO GT-ITEM-W GT-ARMOR-W

*>   The water overlay's texture (57-1 section 1.6a): texture 7 goes up when marked (16 x 16, repeat wrapping, no mip chain) and the mark clears.
     ALLOCATE 1024 CHARACTERS INITIALIZED RETURNING UW-ADDR
     MOVE 16 TO UW-W UW-H
     MOVE 1 TO AT-UPLOAD(8)
     MOVE 0 TO WS-PRESENTED
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE "submit the marked water overlay texture is uploaded (mark cleared) and the frame is presented" TO TL-CASE
     MOVE "1 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-PRESENTED TO WS-MARK1
     STRING WS-MARK1 " " AT-UPLOAD(8) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     FREE UW-ADDR
     MOVE 0 TO UW-W UW-H

*>   The sky of a dimension with sky light at midnight (bug lane bugsky): the sun, the moon, the stars and the clouds (between two fog records, draw slot -2) go through the real
*>   pipelines: the meshes are uploaded, the fog records set cc_vk_fog, and the frame is presented.
     MOVE 1 TO PL-HAS-SKY
     MOVE 18000 TO PL-TIME
     CALL "TEST-STEP" USING CLIENT-STATE
     MOVE 0 TO WS-DRAWS WS-UPLOADS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-DRAW-COUNT
         IF RL-D-SLOT(WS-I) = -2
             ADD 1 TO WS-DRAWS
         END-IF
         IF RL-D-SLOT(WS-I) >= MESH-SLOT-SUN AND RL-D-SLOT(WS-I) <= MESH-SLOT-CLOUDS
             ADD 1 TO WS-UPLOADS
         END-IF
     END-PERFORM
     MOVE 0 TO WS-PRESENTED
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE "submit the sky of a dimension with sky light (sun, moon, stars, clouds between two fog records) is recorded and the frame is presented"
         TO TL-CASE
     MOVE "fog 2 sky 4 presented 1" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-DRAWS TO WS-MARK1
     MOVE WS-UPLOADS TO WS-MARK2
     MOVE WS-PRESENTED TO WS-PRES
     STRING "fog " WS-MARK1 " sky " WS-MARK2 " presented " WS-PRES DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A draw entry with a negative slot is the depth clear before the hand (cc_vk_clear_depth): the frame is still presented.
     ADD 1 TO RL-DRAW-COUNT
     MOVE -1 TO RL-D-SLOT(RL-DRAW-COUNT)
     MOVE 0 TO WS-PRESENTED
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE "submit a draw entry with a negative slot clears the depth buffer and the frame is presented" TO TL-CASE
     MOVE "1" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     IF WS-PRESENTED = 1
         MOVE "1" TO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The vibrant mode (2, CC-LIGHT-VIBRANT) with light in the air (its reach, float 56, set) and a shadow pass: the depth clear before
*>   the hand is where cc_vk_volume runs (it clears the depth itself; a second call in the frame would be fatal), once.
     MOVE CL-LIGHT-MODE TO WS-MODE-WAS
     MOVE 2 TO CL-LIGHT-MODE
     MOVE 1 TO RL-SH-ON
     MOVE 0 TO RL-SH-COUNT
     MOVE 1 TO RL-VB-PARAM(45) RL-VB-PARAM(46) RL-VB-PARAM(57) RL-VB-PARAM(58) RL-VB-PARAM(60)
     MOVE 48 TO RL-VB-PARAM(56)
     MOVE 1 TO RL-DRAW-COUNT
     MOVE -1 TO RL-D-SLOT(1)
     MOVE 0 TO WS-PRESENTED
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE "submit in the vibrant mode with light in the air a negative slot runs the air pass in place of the depth clear and the frame is presented" TO TL-CASE
     MOVE "1" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     IF WS-PRESENTED = 1
         MOVE "1" TO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The water reflections (float 24, the strength, set): the first translucent section draw of the list is where cc_vk_scene runs,
*>   once (a second call in the frame would be fatal): two translucent section draws, then the depth clear.
     MOVE 1 TO RL-VB-PARAM(24)
     MOVE 3 TO RL-DRAW-COUNT
     COMPUTE RL-D-SLOT(1) = MESH-SLOT-BASE + 1
     COMPUTE RL-D-SLOT(2) = MESH-SLOT-BASE + 3
     MOVE 5 TO RL-D-PIPELINE(1) RL-D-PIPELINE(2)        *> CC-PIPE-TRANSLUCENT-CULL
     MOVE 0 TO RL-D-TEX(1) RL-D-TEX(2)
     MOVE -1 TO RL-D-SLOT(3)
     MOVE 0 TO WS-PRESENTED
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE "submit in the vibrant mode with reflections the scene copy runs once before the first translucent section draw and the frame is presented" TO TL-CASE
     MOVE "1" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     IF WS-PRESENTED = 1
         MOVE "1" TO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A vibrant frame with reflections and no translucent section draw, then a vanilla frame with one: the copy a frame did not run is
*>   not owed by the next frame (cc_vk_scene outside the HDR pass would be fatal).
     MOVE 1 TO RL-DRAW-COUNT
     MOVE -1 TO RL-D-SLOT(1)
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE 1 TO CL-LIGHT-MODE
     COMPUTE RL-D-SLOT(1) = MESH-SLOT-BASE + 1
     MOVE 0 TO WS-PRESENTED
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE WS-PRESENTED TO WS-RC
     MOVE 2 TO CL-LIGHT-MODE
     MOVE -1 TO RL-D-SLOT(1)
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     MOVE WS-RC TO WS-PRESENTED
     MOVE "submit a vanilla frame with a translucent section draw after a vibrant frame without one runs no scene copy and is presented" TO TL-CASE
     MOVE "1" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     IF WS-PRESENTED = 1
         MOVE "1" TO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO RL-VB-PARAM(24)
*>   The float targets of the HDR pass exist while the mode is vibrant only (cc_vk_hdr_targets; -1 asks for their bytes): a frame of
*>   another mode frees them.
     CALL STATIC "cc_vk_hdr_targets" USING BY VALUE WS-QUERY RETURNING WS-BYTES
     MOVE "submit after a frame of the vibrant mode the shim holds the float targets (their bytes above 0)" TO TL-CASE
     MOVE "1" TO TL-EXPECTED
     MOVE "0" TO TL-OBSERVED
     IF WS-BYTES > 0
         MOVE "1" TO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-MODE-WAS TO CL-LIGHT-MODE
     MOVE 0 TO RL-SH-ON RL-VB-PARAM(56)
     MOVE 0 TO RL-DRAW-COUNT
     CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     CALL STATIC "cc_vk_hdr_targets" USING BY VALUE WS-QUERY RETURNING WS-BYTES
     MOVE "submit after a frame of another mode the float targets are freed (0 bytes)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE WS-BYTES TO TL-OBSERVED-N
     MOVE 0 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "T" TO TL-MODE

     CALL "TEST-CLOSE-REQUEST"
     CALL "CL-RUN" USING CLIENT-STATE
     MOVE "submit CL-RUN runs frames until the window's close-requested event ends the run"
         TO TL-CASE
     MOVE "quit" TO TL-EXPECTED
     MOVE "running" TO TL-OBSERVED
     IF CL-QUIT = 1 AND CL-FRAMES > 0
         MOVE "quit" TO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.
 END PROGRAM TEST-SUBMIT.
 COPY CLTEST.
