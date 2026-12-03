*> Acceptance test of CC-0130 in the vibrant lighting mode, through the real core, the real window and the GPU (no test double): a hosted superflat
*> world of the standard content set with a pool of water and an oak boat on it, seen from above the pool's edge. The frames of the vibrant mode have
*> the HDR pass and, over level water, the mirror pass (CC-0071): the boat's water mask is a depth-only draw of the HDR pass and is no draw of the
*> mirror pass, which has no depth-only pipeline (shim-abi section 9).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0130-BOAT-VIBRANT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"boat".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0130v".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 25.
 01 WS-FOLDER              PIC X(80) VALUE "Mask".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Mask".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-D                   BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-MIRRORED            BINARY-LONG.
 01 WS-MASKED              BINARY-LONG.
 01 WS-BOTH                BINARY-LONG.
 01 WS-HAS-MASK            BINARY-LONG.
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
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0130 vibrant: Given a superflat world of the standard content set is open in a window" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE Z"time set noon" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The pool in the grass layer (y -61), 2 to 10 cells in front of the player; the boat 5 cells in front.
     COMPUTE WS-E(1) = WS-BX - 4
     COMPUTE WS-E(3) = WS-BZ + 2
     COMPUTE WS-E(4) = WS-BX + 4
     COMPUTE WS-E(5) = WS-BZ + 10
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " -61 " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " -61 " FUNCTION TRIM(WS-E(5)) " minecraft:water"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE WS-BX TO WS-E(1)
     COMPUTE WS-E(3) = WS-BZ + 5
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:oak_boat " FUNCTION TRIM(WS-E(1)) ".5 -60 " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 1 TO CL-CAM-SET
     COMPUTE CL-CAM-X = WS-BX + 0.5
     MOVE -58.4 TO CL-CAM-Y
     COMPUTE CL-CAM-Z = WS-BZ + 0.5
     MOVE 0 TO CL-CAM-YAW
     MOVE 25 TO CL-CAM-PITCH
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
*>   120 frames, a client tick each: the water is meshed, the boat arrives and settles, the mirror plane is voted.
     MOVE 0 TO WS-FRAMES WS-MIRRORED WS-MASKED WS-BOTH
     PERFORM 120 TIMES
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         MOVE 0 TO WS-HAS-MASK
         PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > RL-DRAW-COUNT
             IF RL-D-SLOT(WS-D) = MESH-SLOT-WATER-MASK AND RL-D-PIPELINE(WS-D) = CC-PIPE-DEPTH
                 MOVE 1 TO WS-HAS-MASK
             END-IF
         END-PERFORM
         ADD WS-HAS-MASK TO WS-MASKED
         ADD RL-MR-ON TO WS-MIRRORED
         IF WS-HAS-MASK = 1 AND RL-MR-ON = 1
             ADD 1 TO WS-BOTH
         END-IF
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
         ADD WS-PRESENTED TO WS-FRAMES
     END-PERFORM
     MOVE "acceptance CC-0130 vibrant: When 120 frames are drawn in the vibrant mode Then frames have the boat's water mask and the mirror pass together" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-BOTH > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0130 vibrant: Then every frame is presented" TO TL-CASE
     MOVE 120 TO TL-EXPECTED-N
     MOVE WS-FRAMES TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "SP-STOP" USING CLIENT-STATE
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.
 END PROGRAM ACC-CC0130-BOAT-VIBRANT.
 COPY CLTEST.
