*> Acceptance test of CC-0130 (no water is drawn inside a boat's hull), client side, through the real core (a hosted superflat world of the standard
*> content set, joined over the memory connection; no test double). A 9 x 9 pool of water sources replaces the top layer of the ground in front of the
*> player; an oak boat is summoned over it, 3 blocks ahead, facing +Z.
*> docs/protocol/34-8 sections 7.1 and 7.4: the water patch is the hull's bottom box 6 pixels higher (28 x 16 x 3 pixels: 1.75 long, 1 wide, from 0.375
*> to 0.5625 above the boat's origin), drawn in the boat's pose with a depth-only render type when the boat is not under water; a raft has none.
*> 44-8 section 12.1: the water's surface is 0.365625 above the origin of a resting boat, so the patch lies above it.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0130-BOAT-WATER-MASK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY COREAPI.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0130".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Mask".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Mask".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-REASON              PIC X(64) VALUE Z"multiplayer.disconnect.server_shutdown".
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 360.
 01 WS-SMALL               BINARY-LONG VALUE 35.
 01 WS-COUNT               BINARY-LONG.
 01 WS-AREA.
    05 WS-VERTEX OCCURS 360 TIMES.
       10 WS-VX            FLOAT-SHORT.
       10 WS-VY            FLOAT-SHORT.
       10 WS-VZ            FLOAT-SHORT.
       10 FILLER           PIC X(32).
 01 WS-LOW.
    05 WS-LO               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-HIGH.
    05 WS-HI               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-V                   BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-SURFACE             FLOAT-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-AT-ENTITIES         BINARY-LONG.
 01 WS-AT-MASK             BINARY-LONG.
 01 WS-AT-WATER            BINARY-LONG.
 01 WS-MASK-TEX            BINARY-LONG.
 01 WS-UPLOADED            BINARY-LONG.
 01 WS-KEEP-MODE           BINARY-LONG.
 01 WS-MODES-OK            BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0130 Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE Z"time set noon" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The pool: the top layer of the ground, x - 4 to x + 4, z + 2 to z + 10.
     COMPUTE WS-E(1) = WS-BX - 4
     COMPUTE WS-E(2) = WS-GY - 1
     COMPUTE WS-E(3) = WS-BZ + 2
     COMPUTE WS-E(4) = WS-BX + 4
     COMPUTE WS-E(5) = WS-BZ + 10
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(5)) " minecraft:water"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The player at the pool's edge facing +Z, looking 31 degrees down (at the boat).
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 31"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-E(3) = WS-BZ + 3
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:oak_boat " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 100 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "oak_boat"
             MOVE WS-R TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0130 Given an oak boat is summoned over a pool of water Then the client has it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-ROW = 0
         STOP RUN
     END-IF
*>   The mask of the boat, eye at the origin: world coordinates.
     CALL "WATER-MASK-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-VERTEX(1) WS-CAPACITY WS-COUNT
     PERFORM FIND-EXTENT
     MOVE "acceptance CC-0130 Given a boat rests on water When its water mask is built Then it is one box of 36 vertices" TO TL-CASE
     MOVE 36 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0130 Then the box is 1 wide and 1.75 long about the boat's place, along the way the boat faces (to 0.001)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(WS-LO(1) - EN-X(WS-ROW) + 0.5) < 0.001 AND FUNCTION ABS(WS-HI(1) - EN-X(WS-ROW) - 0.5) < 0.001
             AND FUNCTION ABS(WS-LO(3) - EN-Z(WS-ROW) + 0.875) < 0.001 AND FUNCTION ABS(WS-HI(3) - EN-Z(WS-ROW) - 0.875) < 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0130 Then it reaches from 0.375 to 0.5625 above the boat's origin (to 0.001)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(WS-LO(2) - EN-Y(WS-ROW) - 0.375) < 0.001 AND FUNCTION ABS(WS-HI(2) - EN-Y(WS-ROW) - 0.5625) < 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-SURFACE = WS-GY - 1 + 8 / 9
     MOVE "acceptance CC-0130 Then the water's surface (8 / 9 of its cell) lies under the box, less than 0.02 below it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-LO(2) > WS-SURFACE AND WS-LO(2) - WS-SURFACE < 0.02
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The frame: the mask is drawn depth-only after the entity figures and before the translucent meshes (the water), in each lighting mode.
     MOVE CL-LIGHT-MODE TO WS-KEEP-MODE
     MOVE 0 TO WS-MODES-OK
     PERFORM VARYING CL-LIGHT-MODE FROM 0 BY 1 UNTIL CL-LIGHT-MODE > 2
         CALL "TEST-STEP" USING CLIENT-STATE
         PERFORM FIND-DRAWS
         IF WS-AT-ENTITIES > 0 AND WS-AT-MASK > WS-AT-ENTITIES AND WS-AT-WATER > WS-AT-MASK AND WS-MASK-TEX = CC-TEX-UI
             ADD 1 TO WS-MODES-OK
         END-IF
     END-PERFORM
     MOVE WS-KEEP-MODE TO CL-LIGHT-MODE
     MOVE "acceptance CC-0130 When a frame is drawn Then the mask is a depth-only draw after the entities and before every translucent draw, in the 3 lighting modes" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE WS-MODES-OK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0130 Then the frame uploads the mask's 36 vertices" TO TL-CASE
     MOVE 36 TO TL-EXPECTED-N
     MOVE WS-UPLOADED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A hurt boat wobbles (7.4 step 3) and the mask with it: the box is tilted, so it spans more than its 0.1875 of height.
     MOVE 5 TO EN-BHT(WS-ROW)
     MOVE 1 TO EN-BHD(WS-ROW)
     MOVE 20 TO EN-BDM(WS-ROW)
     CALL "WATER-MASK-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-VERTEX(1) WS-CAPACITY WS-COUNT
     PERFORM FIND-EXTENT
     MOVE "acceptance CC-0130 Given the boat is hurt Then the mask is tilted with it (taller than 0.1875 in the world)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-COUNT = 36 AND WS-HI(2) - WS-LO(2) > 0.2
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO EN-BHT(WS-ROW) EN-BDM(WS-ROW)
*>   Over a bubble column the boat rocks about the axis (1, 0, 1) (7.4 step 4).
     MOVE 8 TO EN-BBA(WS-ROW)
     CALL "WATER-MASK-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-VERTEX(1) WS-CAPACITY WS-COUNT
     PERFORM FIND-EXTENT
     MOVE "acceptance CC-0130 Given the boat rocks over a bubble column Then the mask is tilted with it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-COUNT = 36 AND WS-HI(2) - WS-LO(2) > 0.2
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO EN-BBA(WS-ROW)
*>   No room for a box: none is made.
     CALL "WATER-MASK-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-VERTEX(1) WS-SMALL WS-COUNT
     MOVE "acceptance CC-0130 Given the vertex area holds fewer than 36 vertices Then no mask is made" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Under water (7.4 step 7): no mask.
     MOVE 1 TO EN-BUW(WS-ROW)
     CALL "WATER-MASK-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-VERTEX(1) WS-CAPACITY WS-COUNT
     MOVE "acceptance CC-0130 Given the boat is under water Then it has no mask" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO EN-BUW(WS-ROW)
*>   A raft beside the boat has none.
     COMPUTE WS-E(1) = WS-BX + 2
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 6
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:bamboo_raft " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-OK
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "bamboo_raft"
             MOVE 1 TO WS-OK
         END-IF
     END-PERFORM
     CALL "WATER-MASK-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-VERTEX(1) WS-CAPACITY WS-COUNT
     MOVE "acceptance CC-0130 Given a bamboo raft floats beside the boat Then the client has it and only the boat has a mask (36 vertices)" TO TL-CASE
     MOVE 136 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-OK * 100 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 FIND-EXTENT.
     PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 3
         MOVE 1000000 TO WS-LO(WS-D)
         MOVE -1000000 TO WS-HI(WS-D)
     END-PERFORM
     PERFORM VARYING WS-V FROM 1 BY 1 UNTIL WS-V > WS-COUNT
         COMPUTE WS-LO(1) = FUNCTION MIN(WS-LO(1), WS-VX(WS-V))
         COMPUTE WS-HI(1) = FUNCTION MAX(WS-HI(1), WS-VX(WS-V))
         COMPUTE WS-LO(2) = FUNCTION MIN(WS-LO(2), WS-VY(WS-V))
         COMPUTE WS-HI(2) = FUNCTION MAX(WS-HI(2), WS-VY(WS-V))
         COMPUTE WS-LO(3) = FUNCTION MIN(WS-LO(3), WS-VZ(WS-V))
         COMPUTE WS-HI(3) = FUNCTION MAX(WS-HI(3), WS-VZ(WS-V))
     END-PERFORM.

 FIND-DRAWS.
*>   Where the frame's list draws the entity figures, the mask and its first translucent mesh (the water sections come first of those: this client has no
*>   window and no fluid sprites, so its list has the clouds there); the mask's texture and uploaded vertex count.
     MOVE 0 TO WS-AT-ENTITIES WS-AT-MASK WS-AT-WATER WS-MASK-TEX WS-UPLOADED
     PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > RL-DRAW-COUNT
         EVALUATE TRUE
             WHEN RL-D-SLOT(WS-D) = MESH-SLOT-ENTITIES AND RL-D-PIPELINE(WS-D) = CC-PIPE-OPAQUE
                 MOVE WS-D TO WS-AT-ENTITIES
             WHEN RL-D-SLOT(WS-D) = MESH-SLOT-WATER-MASK AND RL-D-PIPELINE(WS-D) = CC-PIPE-DEPTH
                 MOVE WS-D TO WS-AT-MASK
                 MOVE RL-D-TEX(WS-D) TO WS-MASK-TEX
             WHEN (RL-D-PIPELINE(WS-D) = CC-PIPE-TRANSLUCENT-CULL OR RL-D-PIPELINE(WS-D) = CC-PIPE-TRANSLUCENT) AND WS-AT-WATER = 0
                 MOVE WS-D TO WS-AT-WATER
         END-EVALUATE
     END-PERFORM
     PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > RL-UPLOAD-COUNT
         IF RL-U-SLOT(WS-D) = MESH-SLOT-WATER-MASK
             MOVE RL-U-COUNT(WS-D) TO WS-UPLOADED
         END-IF
     END-PERFORM.
 END PROGRAM ACC-CC0130-BOAT-WATER-MASK.
 COPY CLTEST.
