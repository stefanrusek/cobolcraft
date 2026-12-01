*> Acceptance test (CC-0071, operator report "bamboo shadow looks wrong": the vibrant mode's shadow of a cut-out block has the shape of
*> what the block's texture shows, not of its whole faces). A real hosted superflat world of the standard content set with the generated
*> vanilla pack (CC_GENERATED_DIR; the grass at y -61), random ticks off; the console places an oak sapling and, three cells further
*> along z, a bamboo three cells high (no leaves, small leaves, small leaves). Seen straight down from 8 blocks above the grass through the
*> real window and MoltenVK (no test double); with the camera's yaw 0 and pitch 90 the picture's right is the world's -X and a block of
*> the ground is 42.86 pixels (854 x 480). At tick 9000 the sun stands in the west: a face one block high shadows cos / sin of the sun's
*> elevation (RL-SH-DIR) blocks of ground to the east. The shadowed ground is measured by tests/fixtures/png_region.py (mode area). The bounds come from the
*> share of opaque texels of the sprites (read from the block atlas): a face of one block by one block at most shadows that share of a
*> block of ground; the sapling has two such faces, each leafy bamboo cell two, and the bamboo's stalk is taken as 3 texels wide at most.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0071-CUTOUT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLARGS.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-TITLE               PIC X(16) VALUE Z"cutout".
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-HIDDEN              BINARY-LONG VALUE 0.
 01 WS-RC                  BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cutout".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Plants".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 6.
 01 WS-NAME                PIC X(64) VALUE "Plants".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 6.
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
 78 RECT-LIT               VALUE "256 219 42 42".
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
     MOVE "acceptance CC-0071 cutout: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The opaque share of the three cut-out sprites.
     MOVE "minecraft:block/oak_sapling" TO WS-ID
     PERFORM READ-SHARE
     MOVE WS-SHARE TO WS-SHARE-SAPLING
     MOVE "minecraft:block/bamboo_small_leaves" TO WS-ID
     PERFORM READ-SHARE
     MOVE WS-SHARE TO WS-SHARE-SMALL
     MOVE "acceptance CC-0071 cutout: Given the sapling's and the bamboo leaves' sprites are on the atlas, each opaque in 5 to 50 percent of its texels" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SHARE-SAPLING > 0.05 AND WS-SHARE-SAPLING < 0.5
         ADD 10 TO TL-OBSERVED-N
     END-IF
     IF WS-SHARE-SMALL > 0.05 AND WS-SHARE-SMALL < 0.5
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The scene: the plants 8 cells east of the player (the player is outside the picture).
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule random_tick_speed 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X) + 8
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE WS-BZ TO WS-Z
     MOVE -60 TO WS-PY
     MOVE "minecraft:oak_sapling" TO WS-BLOCK
     PERFORM SET-BLOCK
     COMPUTE WS-Z = WS-BZ + 3
     MOVE "minecraft:bamboo[leaves=none]" TO WS-BLOCK
     PERFORM SET-BLOCK
     MOVE -59 TO WS-PY
     MOVE "minecraft:bamboo[leaves=small]" TO WS-BLOCK
     PERFORM SET-BLOCK
     MOVE -58 TO WS-PY
     MOVE "minecraft:bamboo[leaves=small]" TO WS-BLOCK
     PERFORM SET-BLOCK
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 1 TO CL-CAM-SET
     COMPUTE CL-CAM-X = WS-BX + 1.5
     MOVE -52 TO CL-CAM-Y
     COMPUTE CL-CAM-Z = WS-BZ + 2
     MOVE 0 TO CL-CAM-YAW
     MOVE 90 TO CL-CAM-PITCH
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     MOVE SPACES TO CL-CMP-DIR
     STRING WS-DIR(1:WS-DIR-LENGTH) "/plants" DELIMITED BY SIZE INTO CL-CMP-DIR
     COMPUTE CL-CMP-DIR-LENGTH = WS-DIR-LENGTH + 7
     MOVE 9000 TO CL-CMP-TIME
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 6000 OR CL-CMP-DIR-LENGTH = 0
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         IF CL-CMP-PENDING = 1
             CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         END-IF
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     END-PERFORM
     MOVE "acceptance CC-0071 cutout: Given tick 9000 the sun stands in the west, 30 to 60 degrees up" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 11 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF RL-SH-DIR(1) < 0
         ADD 10 TO TL-OBSERVED-N
     END-IF
     IF RL-SH-DIR(2) > 0.5 AND RL-SH-DIR(2) < 0.866
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-REACH = FUNCTION SQRT(1 - RL-SH-DIR(2) * RL-SH-DIR(2)) / RL-SH-DIR(2)

*>   The sapling: two faces; at least 0.4 of one face's share is shadowed, at most both faces' shares, a tenth more (the shadow map's
*>   2 x 2 texel filter closes holes of one texel) and 0.05 of a block.
     MOVE "acceptance CC-0071 cutout: When an oak sapling stands in the sun Then its shadow covers no more ground than the opaque texels of its two faces" TO TL-CASE
     COMPUTE WS-LOW = 400 * WS-SHARE-SAPLING * WS-REACH
     COMPUTE WS-HIGH = 2200 * WS-SHARE-SAPLING * WS-REACH + 50
     MOVE "395 272 107 64" TO WS-RECT
     PERFORM RUN-AREA
*>   The bamboo: a stalk three cells high and 3 texels wide at most, two cells of two faces of small leaves each.
     MOVE "acceptance CC-0071 cutout: When a bamboo with leaves stands in the sun Then its shadow covers no more ground than its stalk and the opaque texels of its leaves" TO TL-CASE
     COMPUTE WS-LOW = 400 * WS-SHARE-SMALL * WS-REACH
     COMPUTE WS-HIGH = 1.1 * (3000 * 3 / 16 + 4000 * WS-SHARE-SMALL) * WS-REACH + 50
     MOVE "298 133 215 86" TO WS-RECT
     PERFORM RUN-AREA

     CALL "SP-STOP" USING CLIENT-STATE
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     MOVE 0 TO RETURN-CODE
     STOP RUN.

*> The share of the sprite WS-ID's texels with alpha 26 of 255 or more (0.1, the cut-out threshold), 0 when the sprite is not on the atlas.
 READ-SHARE.
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-ID)) TO WS-ID-LENGTH
     CALL "ATLAS-FIND" USING CLIENT-STATE WS-ID WS-ID-LENGTH WS-SPRITE
     MOVE 0 TO WS-SHARE WS-OPAQUE
     IF WS-SPRITE > 0
         SET ADDRESS OF B-ATLAS TO AT-ADDR
         PERFORM VARYING WS-PY FROM 0 BY 1 UNTIL WS-PY >= AT-SH(WS-SPRITE)
             PERFORM VARYING WS-PX FROM 0 BY 1 UNTIL WS-PX >= AT-SW(WS-SPRITE)
                 COMPUTE WS-I = ((AT-Y(WS-SPRITE) + WS-PY) * AT-W + AT-X(WS-SPRITE) + WS-PX) * 4 + 4
                 IF FUNCTION ORD(B-ATLAS(WS-I:1)) - 1 >= 26
                     ADD 1 TO WS-OPAQUE
                 END-IF
             END-PERFORM
         END-PERFORM
         COMPUTE WS-SHARE = WS-OPAQUE / (AT-SW(WS-SPRITE) * AT-SH(WS-SPRITE))
     END-IF.

 SET-BLOCK.
     MOVE WS-BX TO WS-EX
     MOVE WS-Z TO WS-EZ
     MOVE WS-PY TO WS-EY
     MOVE LOW-VALUES TO WS-LINE
     STRING "setblock " FUNCTION TRIM(WS-EX) " " FUNCTION TRIM(WS-EY) " " FUNCTION TRIM(WS-EZ) " " FUNCTION TRIM(WS-BLOCK)
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE.

*> The shadowed ground inside WS-RECT is between WS-LOW and WS-HIGH thousandths of a block's face (the case TL-CASE).
 RUN-AREA.
     MOVE LOW-VALUES TO WS-COMMAND
     STRING "python3 client/tests/fixtures/png_region.py area " WS-DIR(1:WS-DIR-LENGTH) " plants " FUNCTION TRIM(WS-RECT) " "
         RECT-LIT " 4286 " WS-LOW " " WS-HIGH " >> " WS-DIR(1:WS-DIR-LENGTH) "/compare.txt" DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE 0 TO RETURN-CODE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0071-CUTOUT.

 COPY CLTEST.
