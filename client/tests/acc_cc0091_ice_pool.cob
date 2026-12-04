*> CC-0091 (operator play-test of 2026-12-01: "the water next to the ice is source blocks, but renders flowing": a pool of 2 x 2 water sources in a ring of ice is drawn
*> flowing, the same pool in a ring of grass blocks is drawn still). The pool is x 6 to 7, z 6 to 7 at y 5, the ring the twelve cells around it (x 5 to 8, z 5 to 8); below
*> the sixteen cells lies stone ("on stone") or water sources ("over water": an ice sheet on open water). The rings: ice, grass blocks, glass, oak leaves, grass blocks with
*> ice on one side of the pool (north, east, south, west), and no ring (air).
*> 29a section 1.4: a neighbour without fluid adds to the flow vector only when its block is not in the block tag blocks_fluid_flow (section 9: #blocks_motion and
*> #all_signs) and the cell below it holds the same fluid; 10.3: with a zero flow vector the top is the still sprite with the whole sprite (u0 v0, u0 v1, u1 v1, u1 v0 for
*> NW, SW, SE, NE). 10.2: a solid neighbour is left out of the corner heights, so the top of a source in such a ring is flat at 8 / 9 - 0.001.
*> The cases run three times: the set holds no tag blocks_fluid_flow (the client then takes isSolid of the state, ST-SOLID); the tag holds the ring blocks; the tag holds them
*> without ice (the ice ring over water then lets the flow through, as the rule says of a block outside the tag).
*> MESH-FLUID is called for each pool cell; the top is the first quad that is not vertical and lies above the middle of the cell (front copy: corners NW, NE, SE, SW).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0091-ICE-POOL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CELLS.
 COPY CONTENT.
 COPY CLFLUID.
 COPY TESTLIB.
 01 WS-ROW                 BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO-Z              BINARY-LONG VALUE 0.
 01 WS-X                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-WY                  BINARY-LONG.
 01 WS-LY                  BINARY-LONG VALUE 5.
 01 WS-CY                  BINARY-LONG VALUE 5.
 01 WS-CELL                BINARY-LONG.
 01 WS-KEYSTR              PIC X(112).
 01 WS-ID                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-BLOCK-ROW           PIC X(819).
 01 WS-BLOCKS.
    05 WS-B-ID             BINARY-LONG OCCURS 5 TIMES.
    05 WS-B-STATE          BINARY-LONG OCCURS 5 TIMES.
 01 WS-KEYS                PIC X(80) VALUE "ice             grass_block     glass           oak_leaves      stone".
 01 WS-KEY-TABLE REDEFINES WS-KEYS.
    05 WS-KEY              PIC X(16) OCCURS 5 TIMES.
 01 WS-WATER               BINARY-LONG.
 01 WS-REGISTRY            PIC X(48) VALUE "block".
 01 WS-TAG                 PIC X(112) VALUE "minecraft:blocks_fluid_flow".
 01 WS-MEMBERS.
    05 WS-MEMBER           BINARY-LONG OCCURS 5 TIMES.
 01 WS-COUNT               BINARY-LONG.
 01 WS-PHASE               BINARY-LONG.
 01 WS-LAYOUT              BINARY-LONG.
 01 WS-DEPTH               BINARY-LONG.
 01 WS-RING                BINARY-LONG.
 01 WS-SIDE                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-HEIGHT              BINARY-LONG VALUE 384.
 01 WS-Q                   BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-MATCH               BINARY-LONG.
 01 WS-FLAT                BINARY-LONG.
 01 WS-INSIDE              BINARY-LONG.
 01 WS-THOUSANDTHS         BINARY-LONG.
 01 WS-STILL               BINARY-LONG.
 01 WS-FLOW                BINARY-LONG.
 01 WS-SPRITE-ID           PIC X(80).
 01 WS-SPRITE-LENGTH       BINARY-LONG.
 01 WS-U16                 FLOAT-SHORT.
 01 WS-V16                 FLOAT-SHORT.
 01 WS-K-0                 FLOAT-SHORT VALUE 0.
 01 WS-K-16                FLOAT-SHORT VALUE 16.
 01 WS-KV-0                FLOAT-SHORT VALUE 0.
 01 WS-KV-16               FLOAT-SHORT VALUE 16.
 01 WS-U0                  FLOAT-SHORT.
 01 WS-V0                  FLOAT-SHORT.
 01 WS-U1                  FLOAT-SHORT.
 01 WS-V1                  FLOAT-SHORT.
 01 WS-FU0                 FLOAT-SHORT.
 01 WS-FV0                 FLOAT-SHORT.
 01 WS-FU1                 FLOAT-SHORT.
 01 WS-FV1                 FLOAT-SHORT.
 01 WS-EU                  FLOAT-SHORT.
 01 WS-EV                  FLOAT-SHORT.
 01 WS-MINY                FLOAT-LONG.
 01 WS-DU                  FLOAT-LONG.
 01 WS-DV                  FLOAT-LONG.
 01 WS-PHASES              PIC X(48) VALUE "no tag          tag             tag without ice".
 01 WS-PHASE-TABLE REDEFINES WS-PHASES.
    05 WS-PHASE-NAME       PIC X(16) OCCURS 3 TIMES.
 01 WS-LAYOUTS             PIC X(180) VALUE "ice                 grass blocks        glass               oak leaves          grass, ice north    "
     & "grass, ice east     grass, ice south    grass, ice west     air                 ".
 01 WS-LAYOUT-TABLE REDEFINES WS-LAYOUTS.
    05 WS-LAYOUT-NAME      PIC X(20) OCCURS 9 TIMES.
 01 WS-DEPTHS              PIC X(20) VALUE "on stone  over water".
 01 WS-DEPTH-TABLE REDEFINES WS-DEPTHS.
    05 WS-DEPTH-NAME       PIC X(10) OCCURS 2 TIMES.
 01 WS-DX                  PIC 9.
 01 WS-DZ                  PIC 9.
 01 WS-HEAD                PIC X(120).
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "PACK-STACK-INIT" USING CLIENT-STATE
     ADD 1 TO PK-COUNT
     INITIALIZE PK-PACK(PK-COUNT)
     MOVE 1 TO PK-KIND(PK-COUNT)
     MOVE 3 TO PK-LEVEL(PK-COUNT)
     MOVE "generated/vanilla" TO PK-ID(PK-COUNT)
     MOVE 17 TO PK-ID-LENGTH(PK-COUNT)
     MOVE "client/tests/fixtures/mini-ice" TO PK-ROOT(PK-COUNT)
     MOVE 30 TO PK-ROOT-LENGTH(PK-COUNT)
     CALL "PACK-STACK-OPEN" USING CLIENT-STATE
     CALL "PACK-SOURCE-FILES" USING CLIENT-STATE PK-COUNT
     ADD 1 TO PK-COUNT
     INITIALIZE PK-PACK(PK-COUNT)
     MOVE 1 TO PK-KIND(PK-COUNT)
     MOVE 3 TO PK-LEVEL(PK-COUNT)
     MOVE "file/mini-water" TO PK-ID(PK-COUNT)
     MOVE 15 TO PK-ID-LENGTH(PK-COUNT)
     MOVE "client/tests/fixtures/mini-water" TO PK-ROOT(PK-COUNT)
     MOVE 32 TO PK-ROOT-LENGTH(PK-COUNT)
     CALL "PACK-STACK-OPEN" USING CLIENT-STATE
     CALL "PACK-SOURCE-FILES" USING CLIENT-STATE PK-COUNT
     CALL "ATLAS-BUILD" USING CLIENT-STATE
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 0 TO ST-READY MB-CREDIT-ON
     MOVE 384 TO PL-HEIGHT
     MOVE -64 TO PL-MIN-Y
     MOVE 1 TO PL-HAS-SKY
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 5
         MOVE SPACES TO WS-KEYSTR
         MOVE WS-KEY(WS-S) TO WS-KEYSTR
         CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
         MOVE WS-ID TO WS-B-ID(WS-S)
         CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-STATE WS-STATUS
         MOVE WS-STATE TO WS-B-STATE(WS-S)
     END-PERFORM
     MOVE SPACES TO WS-KEYSTR
     MOVE "water" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-WATER WS-STATUS
*>   The two water sprites of the atlas: the still one's corners, the flowing one's rectangle.
     MOVE "minecraft:block/water_still" TO WS-SPRITE-ID
     MOVE 27 TO WS-SPRITE-LENGTH
     CALL "ATLAS-FIND" USING CLIENT-STATE WS-SPRITE-ID WS-SPRITE-LENGTH WS-STILL
     MOVE "minecraft:block/water_flow" TO WS-SPRITE-ID
     MOVE 26 TO WS-SPRITE-LENGTH
     CALL "ATLAS-FIND" USING CLIENT-STATE WS-SPRITE-ID WS-SPRITE-LENGTH WS-FLOW
     MOVE "N" TO TL-MODE
     MOVE "CC-0091 pool: the atlas holds the still and the flowing water sprite (2 found)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-STILL > 1
         ADD 1 TO TL-OBSERVED-N
     END-IF
     IF WS-FLOW > 1 AND WS-FLOW NOT = WS-STILL
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF TL-OBSERVED-N NOT = 2
         MOVE 0 TO CT-OPEN
         STOP RUN
     END-IF
     CALL "ATLAS-UV" USING CLIENT-STATE WS-STILL WS-K-0 WS-KV-0 WS-U0 WS-V0
     CALL "ATLAS-UV" USING CLIENT-STATE WS-STILL WS-K-16 WS-KV-16 WS-U1 WS-V1
     CALL "ATLAS-UV" USING CLIENT-STATE WS-FLOW WS-K-0 WS-KV-0 WS-FU0 WS-FV0
     CALL "ATLAS-UV" USING CLIENT-STATE WS-FLOW WS-K-16 WS-KV-16 WS-FU1 WS-FV1
     COMPUTE WS-WY = 5 + PL-MIN-Y
     PERFORM VARYING WS-PHASE FROM 1 BY 1 UNTIL WS-PHASE > 3
         IF WS-PHASE > 1
*>           The tag: the ring blocks and stone; in phase 3 without ice (member 1).
             MOVE 0 TO WS-COUNT
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 5
                 IF WS-PHASE = 2 OR WS-S > 1
                     ADD 1 TO WS-COUNT
                     MOVE WS-B-ID(WS-S) TO WS-MEMBER(WS-COUNT)
                 END-IF
             END-PERFORM
             CALL "TAG-PUT" USING WS-REGISTRY WS-TAG WS-COUNT WS-MEMBERS WS-STATUS
         END-IF
         MOVE 0 TO ST-READY
         CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
         PERFORM VARYING WS-LAYOUT FROM 1 BY 1 UNTIL WS-LAYOUT > 9
             PERFORM VARYING WS-DEPTH FROM 1 BY 1 UNTIL WS-DEPTH > 2
                 IF WS-PHASE < 3 OR (WS-LAYOUT = 1 AND WS-DEPTH = 2)
                     PERFORM BUILD-SCENE
                     PERFORM CHECK-POOL
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE 0 TO CT-OPEN
     STOP RUN.

*> The scene of WS-LAYOUT and WS-DEPTH in a new chunk row.
 BUILD-SCENE.
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-ZERO WS-ZERO-Z WS-ROW
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
     MOVE ALL X"FF" TO CE-SKYS
     PERFORM VARYING WS-CELL FROM 1 BY 1 UNTIL WS-CELL > 12288
         MOVE 0 TO CE-STATE(WS-CELL)
     END-PERFORM
     PERFORM VARYING WS-X FROM 5 BY 1 UNTIL WS-X > 8
         PERFORM VARYING WS-Z FROM 5 BY 1 UNTIL WS-Z > 8
*>           Below: stone, or water sources on stone.
             COMPUTE WS-Y = WS-WY - 2
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-B-STATE(5)
             COMPUTE WS-Y = WS-WY - 1
             MOVE WS-B-STATE(5) TO WS-STATE
             IF WS-DEPTH = 2
                 MOVE WS-WATER TO WS-STATE
             END-IF
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
*>           The pool, and the ring cell of the layout: 1 to 4 one block, 5 to 8 grass blocks with ice on the side north, east, south, west of the pool, 9 none.
             MOVE WS-WATER TO WS-STATE
             IF WS-X = 5 OR WS-X = 8 OR WS-Z = 5 OR WS-Z = 8
                 MOVE WS-LAYOUT TO WS-RING
                 IF WS-LAYOUT > 4
                     MOVE 2 TO WS-RING
                     COMPUTE WS-SIDE = WS-LAYOUT - 4
                     IF WS-X > 5 AND WS-X < 8 AND ((WS-SIDE = 1 AND WS-Z = 5) OR (WS-SIDE = 3 AND WS-Z = 8))
                         MOVE 1 TO WS-RING
                     END-IF
                     IF WS-Z > 5 AND WS-Z < 8 AND ((WS-SIDE = 2 AND WS-X = 8) OR (WS-SIDE = 4 AND WS-X = 5))
                         MOVE 1 TO WS-RING
                     END-IF
                 END-IF
                 MOVE 0 TO WS-STATE
                 IF WS-LAYOUT < 9
                     MOVE WS-B-STATE(WS-RING) TO WS-STATE
                 END-IF
             END-IF
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-WY WS-Z WS-STATE
         END-PERFORM
     END-PERFORM.

*> The four pool cells: the top quad of each.
 CHECK-POOL.
     PERFORM VARYING WS-X FROM 6 BY 1 UNTIL WS-X > 7
         PERFORM VARYING WS-Z FROM 6 BY 1 UNTIL WS-Z > 7
             CALL "MESH-FLUID" USING CLIENT-STATE WS-ROW WS-X WS-CY WS-Z WS-LY WS-HEIGHT WS-WATER FLUID-OUT
             MOVE 0 TO WS-TOP
             PERFORM VARYING WS-Q FROM 1 BY 1 UNTIL WS-Q > FO-COUNT OR WS-TOP > 0
                 COMPUTE WS-MINY = FUNCTION MIN(FO-Y(WS-Q, 1), FO-Y(WS-Q, 2), FO-Y(WS-Q, 3), FO-Y(WS-Q, 4))
                 IF WS-MINY > 5.5 AND FO-X(WS-Q, 1) NOT = FO-X(WS-Q, 3) AND FO-Z(WS-Q, 1) NOT = FO-Z(WS-Q, 3)
                     MOVE WS-Q TO WS-TOP
                 END-IF
             END-PERFORM
             MOVE 0 TO WS-MATCH WS-FLAT WS-INSIDE
             IF WS-TOP > 0
                 PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 4
*>                   The still corner of the vertex: u0 at x 0, u1 at x 1; v0 at z 0, v1 at z 1.
                     MOVE WS-U0 TO WS-EU
                     IF FO-X(WS-TOP, WS-C) > WS-X + 0.5
                         MOVE WS-U1 TO WS-EU
                     END-IF
                     MOVE WS-V0 TO WS-EV
                     IF FO-Z(WS-TOP, WS-C) > WS-Z + 0.5
                         MOVE WS-V1 TO WS-EV
                     END-IF
                     COMPUTE WS-DU = FUNCTION ABS(FO-U(WS-TOP, WS-C) - WS-EU)
                     COMPUTE WS-DV = FUNCTION ABS(FO-V(WS-TOP, WS-C) - WS-EV)
                     IF WS-DU < 0.00001 AND WS-DV < 0.00001
                         ADD 1 TO WS-MATCH
                     END-IF
                     COMPUTE WS-THOUSANDTHS ROUNDED = (FO-Y(WS-TOP, WS-C) - 5) * 1000
                     IF WS-THOUSANDTHS = 888
                         ADD 1 TO WS-FLAT
                     END-IF
                     IF FO-U(WS-TOP, WS-C) > WS-FU0 AND FO-U(WS-TOP, WS-C) < WS-FU1 AND FO-V(WS-TOP, WS-C) > WS-FV0
                             AND FO-V(WS-TOP, WS-C) < WS-FV1
                         ADD 1 TO WS-INSIDE
                     END-IF
                 END-PERFORM
             END-IF
             COMPUTE WS-DX = WS-X
             COMPUTE WS-DZ = WS-Z
             MOVE SPACES TO WS-HEAD
             STRING "acceptance CC-0091 pool (" FUNCTION TRIM(WS-PHASE-NAME(WS-PHASE)) ") Given a ring of " FUNCTION TRIM(WS-LAYOUT-NAME(WS-LAYOUT)) " "
                 FUNCTION TRIM(WS-DEPTH-NAME(WS-DEPTH)) " When the source " WS-DX " " WS-DZ " is meshed Then " DELIMITED BY SIZE INTO WS-HEAD
             MOVE "N" TO TL-MODE
             MOVE 4 TO TL-EXPECTED-N
             EVALUATE TRUE
                 WHEN WS-LAYOUT = 9 AND WS-DEPTH = 1
*>                   No ring on stone: nothing beside the pool holds water below it, so the top is still (the corners are not flat: the air counts 0.0).
                     MOVE SPACES TO TL-CASE
                     STRING FUNCTION TRIM(WS-HEAD) " the top is the still sprite, whole (4 corners)" DELIMITED BY SIZE INTO TL-CASE
                     MOVE WS-MATCH TO TL-OBSERVED-N
                     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
                 WHEN (WS-LAYOUT = 9 AND WS-DEPTH = 2) OR WS-PHASE = 3
*>                   Air, or a block outside the tag, over the same fluid: the flow vector is not zero.
                     MOVE SPACES TO TL-CASE
                     STRING FUNCTION TRIM(WS-HEAD) " the top is the flowing sprite (4 corners inside it)" DELIMITED BY SIZE INTO TL-CASE
                     MOVE WS-INSIDE TO TL-OBSERVED-N
                     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
                 WHEN OTHER
                     MOVE SPACES TO TL-CASE
                     STRING FUNCTION TRIM(WS-HEAD) " the top is the still sprite, whole (4 corners)" DELIMITED BY SIZE INTO TL-CASE
                     MOVE WS-MATCH TO TL-OBSERVED-N
                     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
                     MOVE SPACES TO TL-CASE
                     STRING FUNCTION TRIM(WS-HEAD) " the four corners of the top are at 0.888" DELIMITED BY SIZE INTO TL-CASE
                     MOVE WS-FLAT TO TL-OBSERVED-N
                     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
             END-EVALUATE
         END-PERFORM
     END-PERFORM.
 END PROGRAM ACC-CC0091-ICE-POOL.
