*> Acceptance test of CC-0089 (falling leaf particles; docs/protocol/42-particles-6 sections 1.1, 1.2, 2.1, 3.4; 42-particles-4 section 8; 42-particles-1
*> sections 4.3, 4.4, 8.4; 43 section 2.1), against the generated vanilla pack (CC_GENERATED_DIR) and the standard content set, with the real replica,
*> shape tables, tint sources, particle store and mesher. Expected numbers are computed here from the documents: the binomial bounds are the mean plus
*> and minus five standard deviations of the documented chance, the path of a leaf is integrated from the formulas of 42-1 section 8.4.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0089-FALLING-LEAVES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CELLS.
 COPY CONTENT.
 COPY CLPCL.
 COPY CLPCLX.
 COPY CLPSTORE.
 COPY CLTINTQ.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-GEN                 PIC X(256).
 01 WS-ROOT                PIC X(256).
 01 WS-ROW                 BINARY-LONG.
 01 WS-PACK                BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-KEYSTR              PIC X(112).
 01 WS-ID                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-BLOCK-ROW           PIC X(819).
 01 WS-OAK                 BINARY-LONG.
 01 WS-CHERRY              BINARY-LONG.
 01 WS-SPRUCE              BINARY-LONG.
 01 WS-BIRCH               BINARY-LONG.
 01 WS-AZALEA              BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-SLAB                BINARY-LONG.
 01 WS-WATER               BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-STATE               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG VALUE 5.
 01 WS-BY                  BINARY-LONG VALUE 110.
 01 WS-BZ                  BINARY-LONG VALUE 5.
 01 WS-BELOW               BINARY-LONG VALUE 109.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-TOTAL               BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-SMIN                BINARY-LONG.
 01 WS-SMAX                BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-CLASS               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-ZERO-1              FLOAT-LONG VALUE 0.
 01 WS-ZERO-2              FLOAT-LONG VALUE 0.
 01 WS-ZERO-3              FLOAT-LONG VALUE 0.
 01 WS-RAD                 FLOAT-LONG VALUE 0.017453292519943295.
 01 WS-F                   FLOAT-LONG.
 01 WS-T                   FLOAT-LONG.
 01 WS-EX                  FLOAT-LONG.
 01 WS-EY                  FLOAT-LONG.
 01 WS-EZ                  FLOAT-LONG.
 01 WS-EXD                 FLOAT-LONG.
 01 WS-EYD                 FLOAT-LONG.
 01 WS-EZD                 FLOAT-LONG.
 01 WS-EROT                FLOAT-LONG.
 01 WS-EACC                FLOAT-LONG.
 01 WS-EROLL               FLOAT-LONG.
 01 WS-PERIOD              FLOAT-LONG.
 01 WS-ERR                 FLOAT-LONG.
 01 WS-MAXERR              FLOAT-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-ARGB                BINARY-DOUBLE.
 01 WS-CH                  BINARY-DOUBLE.
 01 WS-ER                  FLOAT-LONG.
 01 WS-EG                  FLOAT-LONG.
 01 WS-EB                  FLOAT-LONG.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-YAW                 FLOAT-LONG VALUE 0.
 01 WS-PITCH               FLOAT-LONG VALUE 0.
 01 WS-KEEP-X              FLOAT-SHORT OCCURS 6 TIMES.
 01 WS-KEEP-Y              FLOAT-SHORT OCCURS 6 TIMES.
 01 WS-KEEP-Z              FLOAT-SHORT OCCURS 6 TIMES.
 01 WS-KIND-SKY            BINARY-LONG VALUE 0.
 01 WS-KIND-BLOCK          BINARY-LONG VALUE 1.
 01 WS-LY                  BINARY-LONG.
 01 WS-LX                  BINARY-LONG.
 01 WS-LZ                  BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-EDIT                PIC -(11)9.
 01 WS-BIOME               BINARY-LONG VALUE 0.
 01 WS-GRASS               BINARY-LONG.
 01 WS-FENCE               BINARY-LONG.
 01 WS-TALL                BINARY-LONG.
 01 WS-CAVE                BINARY-LONG.
 01 WS-SHAPE-ID            BINARY-LONG.
 01 WS-SHAPE-SUM           BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 128.
 01 WS-COLOUR-INT          BINARY-LONG.
 01 WS-BYTE                BINARY-LONG VALUE 0.
 01 WS-SPREAD              FLOAT-SHORT VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-BIOME-T             COMP-2 VALUE 0.8.
 01 WS-BIOME-D             COMP-2 VALUE 0.4.
 01 WS-BIOME-WATER         BINARY-DOUBLE VALUE 4282349284.
 01 WS-NONE-1              BINARY-DOUBLE VALUE -1.
 01 WS-NONE-2              BINARY-DOUBLE VALUE -1.
 01 WS-NONE-3              BINARY-DOUBLE VALUE -1.
 01 WS-BIOME-MOD           PIC X(16) VALUE "none".
 PROCEDURE DIVISION.
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO WS-ROOT
     STRING FUNCTION TRIM(WS-GEN) "/vanilla-resources" DELIMITED BY SIZE INTO WS-ROOT
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "PACK-STACK-INIT" USING CLIENT-STATE
     ADD 1 TO PK-COUNT OF PK-STATE
     MOVE PK-COUNT OF PK-STATE TO WS-PACK
     INITIALIZE PK-PACK(WS-PACK)
     MOVE 1 TO PK-KIND(WS-PACK)
     MOVE 3 TO PK-LEVEL(WS-PACK)
     MOVE "generated/vanilla" TO PK-ID(WS-PACK)
     MOVE 17 TO PK-ID-LENGTH(WS-PACK)
     MOVE WS-ROOT TO PK-ROOT(WS-PACK)
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-ROOT)) TO PK-ROOT-LENGTH(WS-PACK)
     CALL "PACK-STACK-OPEN" USING CLIENT-STATE
     CALL "PACK-SOURCE-FILES" USING CLIENT-STATE WS-PACK
     CALL "ATLAS-BUILD" USING CLIENT-STATE
     CALL "TINT-MAPS-LOAD" USING CLIENT-STATE
     CALL "PARTICLE-ATLAS-BUILD" USING CLIENT-STATE
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 0 TO ST-READY MB-CREDIT-ON
     CALL "MODELS-BAKE" USING CLIENT-STATE
     CALL "BSH-BUILD"
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE 384 TO PL-HEIGHT
     MOVE -64 TO PL-MIN-Y
     MOVE 1 TO PL-HAS-SKY
     MOVE 0.5 TO PL-X PL-Z
     MOVE 100 TO PL-Y
     MOVE "oak_leaves" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-OAK
     MOVE "cherry_leaves" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-CHERRY
     MOVE "spruce_leaves" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-SPRUCE
     MOVE "birch_leaves" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-BIRCH
     MOVE "azalea_leaves" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-AZALEA
     MOVE "stone" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-STONE
     MOVE "stone_slab" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-SLAB
     MOVE "water" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-WATER
     MOVE "short_grass" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-GRASS
     MOVE "oak_fence" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-FENCE
     MOVE "tall_grass" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-TALL
     MOVE "cave_air" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-CAVE
     PERFORM CLEAR-WORLD
     MOVE "N" TO TL-MODE

*>   The six leaf particle types have a provider class, and the pack's sprite sets are loaded (42-1 section 2: 12, 12, 4, 4, 4, 12).
     MOVE 0 TO WS-TOTAL
     PERFORM VARYING WS-TYPE FROM 41 BY 1 UNTIL WS-TYPE > 46
         CALL "PARTICLE-CLASS" USING WS-TYPE WS-CLASS WS-KIND
         ADD WS-CLASS TO WS-TOTAL
     END-PERFORM
     MOVE "acceptance CC-0089 FR-005: Given the particle types 41 to 46, When their class is asked, Then each has the falling leaves class 8"
         TO TL-CASE
     MOVE 48 TO TL-EXPECTED-N
     MOVE WS-TOTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0089 FR-006: Given the vanilla pack, When the particle atlas is built, Then the leaf types hold 12 12 4 4 4 12 sprites"
         TO TL-CASE
     MOVE 121204040412 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PRA-COUNT(42) * 10000000000 + PRA-COUNT(43) * 100000000 + PRA-COUNT(44) * 1000000
         + PRA-COUNT(45) * 10000 + PRA-COUNT(46) * 100 + PRA-COUNT(47)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Oak leaves with air below: 20000 block steps, chance 0.01: mean 200, standard deviation sqrt(20000 x 0.01 x 0.99) = 14.07, bound 130 to 270.
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-OAK
     MOVE WS-OAK TO WS-STATE
     MOVE 20000 TO WS-N
     PERFORM RUN-STEPS
     MOVE "acceptance CC-0089 FR-003: Given oak leaves over air, When 20000 block steps run, Then 130 to 270 leaves appear (chance 0.01)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-TOTAL >= 130 AND WS-TOTAL <= 270
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-TOTAL TO WS-EDIT
     DISPLAY "INFO oak leaves spawned " WS-EDIT " in 20000 steps"
     MOVE "acceptance CC-0089 FR-003: Given those leaves, When they appear, Then each is at y - 0.05 inside the block's column, lifetime 300" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0089 FR-006: Given those leaves, When their sprites are drawn, Then the indexes span 0 to 11" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-SMAX - WS-SMIN
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A block with a full top face below (stone; leaves): nothing. A bottom slab below (its top face is not full): leaves, 5000 steps, mean 50, bound 15 to 85.
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BELOW WS-BZ WS-STONE
     MOVE 5000 TO WS-N
     PERFORM RUN-STEPS
     MOVE "acceptance CC-0089 FR-003: Given oak leaves over stone, When 5000 block steps run, Then no leaf appears" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-TOTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BELOW WS-BZ WS-OAK
     PERFORM RUN-STEPS
     MOVE "acceptance CC-0089 FR-003: Given oak leaves over oak leaves, When 5000 block steps run, Then no leaf appears" TO TL-CASE
     MOVE WS-TOTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BELOW WS-BZ WS-SLAB
     PERFORM RUN-STEPS
     MOVE "acceptance CC-0089 FR-003: Given oak leaves over a bottom slab, When 5000 block steps run, Then 15 to 85 leaves appear" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-TOTAL >= 15 AND WS-TOTAL <= 85
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Water and short grass below have no collision shape, so no full face: leaves appear over both (mean 50 each, bound 15 to 85).
     MOVE 0 TO WS-K
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BELOW WS-BZ WS-WATER
     PERFORM RUN-STEPS
     IF WS-TOTAL >= 15 AND WS-TOTAL <= 85
         ADD 1 TO WS-K
     END-IF
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BELOW WS-BZ WS-GRASS
     PERFORM RUN-STEPS
     IF WS-TOTAL >= 15 AND WS-TOTAL <= 85
         ADD 1 TO WS-K
     END-IF
     MOVE "acceptance CC-0089 FR-003: Given oak leaves over water, then over short grass, When 5000 block steps run each, Then 15 to 85 leaves"
         TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE WS-K TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Tall grass and cave air below are blocks (not the void state 0, not a fluid) whose collision shape is the empty shape 0 of the shape tables: its up
*>   face is not full, so leaves appear over both (mean 50 each, bound 15 to 85).
     CALL "BSH-COLL-ID" USING WS-TALL WS-SHAPE-ID
     MOVE WS-SHAPE-ID TO WS-SHAPE-SUM
     CALL "BSH-COLL-ID" USING WS-CAVE WS-SHAPE-ID
     ADD WS-SHAPE-ID TO WS-SHAPE-SUM
     MOVE 0 TO WS-K
     IF WS-TALL NOT = 0 AND WS-CAVE NOT = 0 AND WS-TALL NOT = WS-CAVE AND WS-SHAPE-SUM = 0
         ADD 1 TO WS-K
     END-IF
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BELOW WS-BZ WS-TALL
     PERFORM RUN-STEPS
     IF WS-TOTAL >= 15 AND WS-TOTAL <= 85
         ADD 1 TO WS-K
     END-IF
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BELOW WS-BZ WS-CAVE
     PERFORM RUN-STEPS
     IF WS-TOTAL >= 15 AND WS-TOTAL <= 85
         ADD 1 TO WS-K
     END-IF
     MOVE "acceptance CC-0089 FR-003: Given oak leaves over tall grass, then over cave air (collision shape 0), When 5000 block steps run each, Then 15 to 85 leaves"
         TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE WS-K TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BELOW WS-BZ WS-AIR

*>   Spruce sheds nothing; cherry has chance 0.1: 5000 steps, mean 500, standard deviation 21.2, bound 394 to 606.
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-SPRUCE
     MOVE WS-SPRUCE TO WS-STATE
     PERFORM RUN-STEPS
     MOVE "acceptance CC-0089 FR-004: Given spruce leaves over air, When 5000 block steps run, Then no leaf appears" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-TOTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-CHERRY
     MOVE WS-CHERRY TO WS-STATE
     PERFORM RUN-STEPS
     MOVE "acceptance CC-0089 FR-004: Given cherry leaves over air, When 5000 block steps run, Then 394 to 606 petals appear (chance 0.1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-TOTAL >= 394 AND WS-TOTAL <= 606
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0089 FR-007: Given a cherry petal, When it appears, Then it is type 41 with the colour 1, 1, 1" TO TL-CASE
     MOVE 41111 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PQ-TYPE(WS-H) * 1000 + PC-RCOL * 100 + PC-GCOL * 10 + PC-BCOL
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The tint: an oak leaf has the colour the block has in the world at its place (43 section 2.1), a birch leaf the constant FF80A755, an azalea leaf
*>   the fixed FF70922D (42-4 section 8.4).
*>   The cells hold biome 0; it is given the climate of plains (43 section 5: temperature 0.8, downfall 0.4, no foliage override), whose foliage
*>   colour from the colormap is 77AB2F.
     CALL "TINT-BIOME-SET" USING WS-BIOME WS-BIOME-T WS-BIOME-D WS-BIOME-WATER WS-NONE-1 WS-NONE-2 WS-NONE-3 WS-BIOME-MOD
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-OAK
     MOVE WS-OAK TO WS-STATE
     PERFORM RUN-UNTIL-ONE
     INITIALIZE TINT-QUERY
     MOVE "oak_leaves" TO TQ-NAME
     MOVE 1 TO TQ-MODE
     MOVE WS-BX TO TQ-X
     MOVE WS-BY TO TQ-Y
     MOVE WS-BZ TO TQ-Z
     MOVE CL-TINT-RADIUS TO TQ-RADIUS
     CALL "TINT-BLOCK-COLOR" USING CLIENT-STATE TINT-QUERY
     MOVE TQ-COLOUR TO WS-ARGB
     PERFORM SPLIT-ARGB
     MOVE WS-ARGB TO WS-EDIT
     DISPLAY "INFO oak leaves colour in the world " WS-EDIT
     MOVE "acceptance CC-0089 FR-007: Given oak leaves, When a leaf falls from them, Then it has the block's colour of that place" TO TL-CASE
     PERFORM ASSERT-COLOUR
     MOVE 4286032687 TO WS-ARGB
     PERFORM SPLIT-ARGB
     MOVE "acceptance CC-0089 FR-007: Given oak leaves in the plains climate, When a leaf falls, Then it has the foliage colour 77AB2F" TO TL-CASE
     PERFORM ASSERT-COLOUR
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BIRCH
     MOVE WS-BIRCH TO WS-STATE
     PERFORM RUN-UNTIL-ONE
     MOVE 4286621525 TO WS-ARGB
     PERFORM SPLIT-ARGB
     MOVE "acceptance CC-0089 FR-007: Given birch leaves, When a leaf falls from them, Then it has the colour 80A755" TO TL-CASE
     PERFORM ASSERT-COLOUR
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-AZALEA
     MOVE WS-AZALEA TO WS-STATE
     PERFORM RUN-UNTIL-ONE
     MOVE 4285567533 TO WS-ARGB
     PERFORM SPLIT-ARGB
     MOVE "acceptance CC-0089 FR-004: Given azalea leaves, When a leaf falls from them, Then it has the fixed colour 70922D" TO TL-CASE
     PERFORM ASSERT-COLOUR
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-AIR

*>   The sampler (42-6 section 1.2): a plane of cherry leaves three above the player's block, air below. A sample lands on the plane with probability
*>   (16 - 3) / 256 at radius 16 and (32 - 3) / 1024 at radius 32, so 667 x (13/256 + 29/1024) x 0.1 = 5.276 petals a tick; 200 ticks: mean 1055.2,
*>   standard deviation sqrt(200 x 667 x (0.005078 x 0.994922 + 0.002832 x 0.997168)) = 32.4, bound 893 to 1217.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 0 TO WS-TOTAL
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 20
         CALL "ANIMATE-TICK" USING CLIENT-STATE
         ADD PQ-LIVE TO WS-TOTAL
         CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     END-PERFORM
     MOVE "acceptance CC-0089 FR-002: Given no leaves near the player, When 20 animate ticks run, Then no leaf appears" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-TOTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 103 TO WS-Y
     PERFORM VARYING WS-X FROM -32 BY 1 UNTIL WS-X > 31
         PERFORM VARYING WS-Z FROM -32 BY 1 UNTIL WS-Z > 31
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-CHERRY
         END-PERFORM
     END-PERFORM
     MOVE 0 TO WS-TOTAL
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 200
         CALL "ANIMATE-TICK" USING CLIENT-STATE
         ADD PQ-LIVE TO WS-TOTAL
         CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     END-PERFORM
     MOVE WS-TOTAL TO WS-EDIT
     DISPLAY "INFO cherry plane spawned " WS-EDIT " in 200 animate ticks"
     MOVE "acceptance CC-0089 FR-002: Given a plane of cherry leaves 3 above, When 200 animate ticks run, Then 893 to 1217 petals appear" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-TOTAL >= 893 AND WS-TOTAL <= 1217
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM CLEAR-WORLD

*>   The path of a tinted leaf in open air over its life (42-1 section 8.4 with the numbers of 42-4 section 8.2: gravity 0.07 x 1.2 x 0.0025, wind 10,
*>   swirl, fall speed 0.021), integrated here from the particle's drawn values and compared after every tick.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 46 TO WS-TYPE
     MOVE 0.5 TO WS-FX WS-FZ
     MOVE 150 TO WS-FY
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-FX WS-FY WS-FZ WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     MOVE PQ-LAST TO WS-H
     PERFORM LOAD-PARTICLE
     MOVE "acceptance CC-0089 FR-005: Given a tinted leaf, When it is made, Then lifetime 300, gravity 0.00021, size 0.1 or 0.15, yd -0.021" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PC-LIFETIME = 300 AND FUNCTION ABS(PC-GRAVITY - 0.00021) < 0.000000001
             AND (FUNCTION ABS(PC-QUAD-SIZE - 0.1) < 0.000000001 OR FUNCTION ABS(PC-QUAD-SIZE - 0.15) < 0.000000001)
             AND FUNCTION ABS(PC-YD + 0.021) < 0.000000001 AND PC-XD = 0 AND PC-ZD = 0
             AND FUNCTION ABS(FUNCTION ABS(PX-ROT-SPEED) - 30 * WS-RAD) < 0.000000001
             AND FUNCTION ABS(FUNCTION ABS(PX-SPIN-ACC) - 5 * WS-RAD) < 0.000000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE PX-SWIRL-PERIOD TO WS-PERIOD
     COMPUTE WS-F = (WS-PERIOD / WS-RAD - 1000) / 3000
     MOVE "acceptance CC-0089 FR-005: Given that leaf, When its swirl period is read, Then its draw f lies in 0 to 1" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-F >= 0 AND WS-F < 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE PC-X TO WS-EX
     MOVE PC-Y TO WS-EY
     MOVE PC-Z TO WS-EZ
     MOVE 0 TO WS-EXD WS-EZD WS-EROLL WS-MAXERR
     MOVE -0.021 TO WS-EYD
     MOVE PX-ROT-SPEED TO WS-EROT
     MOVE PX-SPIN-ACC TO WS-EACC
*>   The first engine tick inserts the queued particle (42-1 section 5.5); the next 300 move it.
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 300
         CALL "PARTICLES-TICK" USING CLIENT-STATE
         PERFORM LOAD-PARTICLE
         COMPUTE WS-T = WS-K / 300
         COMPUTE WS-EXD = WS-EXD + WS-T * FUNCTION COS(WS-T * WS-PERIOD) * 10 * 0.0024999999441206455
         COMPUTE WS-EZD = WS-EZD + WS-T * FUNCTION SIN(WS-T * WS-PERIOD) * 10 * 0.0024999999441206455
         COMPUTE WS-EYD = WS-EYD - 0.00021
         COMPUTE WS-EROT = WS-EROT + WS-EACC / 20
         COMPUTE WS-EROLL = WS-EROLL + WS-EROT / 20
         ADD WS-EXD TO WS-EX
         ADD WS-EYD TO WS-EY
         ADD WS-EZD TO WS-EZ
         COMPUTE WS-ERR = FUNCTION ABS(PC-X - WS-EX) + FUNCTION ABS(PC-Y - WS-EY) + FUNCTION ABS(PC-Z - WS-EZ)
             + FUNCTION ABS(PC-ROLL - WS-EROLL)
         IF WS-ERR > WS-MAXERR
             MOVE WS-ERR TO WS-MAXERR
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0089 FR-005: Given that leaf in open air, When 300 ticks pass, Then position and roll follow the documented formulas"
         TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-MAXERR < 0.000000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-EDIT = WS-EY * 1000
     DISPLAY "INFO leaf y x 1000 after 300 ticks " WS-EDIT " (from 150000)"
     MOVE "acceptance CC-0089 FR-005: Given that leaf, When 300 ticks have passed, Then it is alive, and the next tick removes it" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PQ-LIVE * 10
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     ADD PQ-LIVE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A cherry petal: gravity 0.25 x 1.2 x 0.0025, size 0.05 or 0.075, no fall speed, flow away with wind 2: after the first tick
*>   xd = cos(radians(60 f)) x 2 x (1/300)^1.25 x 0.0024999999441206455 and yd = -0.00075.
     MOVE 41 TO WS-TYPE
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-FX WS-FY WS-FZ WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     MOVE PQ-LAST TO WS-H
     PERFORM LOAD-PARTICLE
     COMPUTE WS-F = (PX-SWIRL-PERIOD / WS-RAD - 1000) / 3000
     COMPUTE WS-EXD = FUNCTION COS(WS-F * 60 * WS-RAD) * 2 * ((1 / 300) ** 1.25) * 0.0024999999441206455
     COMPUTE WS-EZD = FUNCTION SIN(WS-F * 60 * WS-RAD) * 2 * ((1 / 300) ** 1.25) * 0.0024999999441206455
     MOVE 0 TO WS-BAD
     IF FUNCTION ABS(PC-GRAVITY - 0.00075) > 0.000000001 OR PC-YD NOT = 0
             OR (FUNCTION ABS(PC-QUAD-SIZE - 0.05) > 0.000000001 AND FUNCTION ABS(PC-QUAD-SIZE - 0.075) > 0.000000001)
         ADD 1 TO WS-BAD
     END-IF
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     PERFORM LOAD-PARTICLE
     IF FUNCTION ABS(PC-XD - WS-EXD) > 0.000000000001 OR FUNCTION ABS(PC-ZD - WS-EZD) > 0.000000000001
             OR FUNCTION ABS(PC-YD + 0.00075) > 0.000000000001
         ADD 1 TO WS-BAD
     END-IF
     MOVE "acceptance CC-0089 FR-005: Given a cherry petal, When it is made and ticked once, Then its numbers are those of 42-4 section 8.2" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Landing: a leaf 1.5 above a stone block comes to rest on its top (y 121) and is removed in that tick, long before its lifetime ends.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 0 TO WS-X WS-Z
     MOVE 120 TO WS-Y
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STONE
     MOVE 46 TO WS-TYPE
     MOVE 121.5 TO WS-FY
     PERFORM FALL-ONE
     MOVE "acceptance CC-0089 FR-005: Given a leaf 1.5 above stone, When it falls, Then it is removed on the ground at y 121 within 100 ticks"
         TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PQ-LIVE = 0 AND WS-TICKS < 100 AND PC-ON-GROUND = 1 AND FUNCTION ABS(PC-Y - 121) < 0.000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-TICKS TO WS-EDIT
     DISPLAY "INFO leaf landed after ticks " WS-EDIT
*>   Water has no collision shape (42-1 section 4.4: block collision shapes): the leaf falls through it.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-WATER
     PERFORM FALL-ONE
     MOVE "acceptance CC-0089 FR-005: Given a leaf 1.5 above water, When 100 ticks pass, Then it is alive below the water cell" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF PQ-LIVE = 1 AND PC-Y < 120
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A bottom slab is entered and holds the leaf at its top, y 120.5; a fence in the cell below reaches half a block up into the leaf's cell
*>   (51: its collision shape is 24 pixels high) and holds the leaf at y 121.5.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-SLAB
     MOVE 120.9 TO WS-FY
     PERFORM FALL-ONE
     MOVE "acceptance CC-0089 FR-005: Given a leaf 0.4 above a bottom slab, When it falls, Then it is removed on the slab at y 120.5" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF PQ-LIVE = 0 AND PC-ON-GROUND = 1 AND FUNCTION ABS(PC-Y - 120.5) < 0.000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-FENCE
     MOVE 121.6 TO WS-FY
     PERFORM FALL-ONE
     MOVE "acceptance CC-0089 FR-005: Given a leaf above a fence post, When it falls, Then it is removed on the post at y 121.5" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF PQ-LIVE = 0 AND PC-ON-GROUND = 1 AND FUNCTION ABS(PC-Y - 121.5) < 0.000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-AIR

*>   The light and the quad: a leaf in a cell of sky light 3 and block light 7 is a lit vertex of block 7 x 16 and sky 3 x 16 (shim-abi section 9:
*>   block + 256 x sky), in every lighting mode; its side is twice its quad size; a roll of 90 degrees turns the corner (+1, -1) onto (+1, +1).
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 150 TO WS-FY
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-FX WS-FY WS-FZ WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     MOVE PQ-LAST TO WS-H
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     PERFORM LOAD-PARTICLE
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW
     COMPUTE WS-LY = FUNCTION INTEGER(PC-Y) - PL-MIN-Y
     COMPUTE WS-LX = FUNCTION INTEGER(PC-X)
     COMPUTE WS-LZ = FUNCTION INTEGER(PC-Z)
     MOVE 3 TO WS-LEVEL
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-KIND-SKY WS-LY WS-LX WS-LZ WS-LEVEL
     MOVE 7 TO WS-LEVEL
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-KIND-BLOCK WS-LY WS-LX WS-LZ WS-LEVEL
     MOVE 0 TO WS-EYE(1) WS-EYE(3)
     MOVE 150 TO WS-EYE(2)
     MOVE 0 TO WS-TOTAL
     PERFORM VARYING CL-LIGHT-MODE FROM 0 BY 1 UNTIL CL-LIGHT-MODE > 2
         CALL "PARTICLES-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-YAW WS-PITCH
         IF RL-PT-COUNT = 6 AND RL-PT-B(1) = 12400 AND RL-PT-B(6) = 12400 AND RL-PT-SKY(1) = -65536
             ADD 1 TO WS-TOTAL
         END-IF
     END-PERFORM
     MOVE 1 TO CL-LIGHT-MODE
     MOVE "acceptance CC-0089 FR-008: Given a leaf in a cell of sky 3 and block 7, When it is meshed in each of the three modes, Then lit 12400"
         TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE WS-TOTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0089 FR-007: Given that tinted leaf, When it is meshed, Then the vertex colour is the particle's colour" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(RL-PT-R(1) - PC-RCOL) < 0.00001 AND FUNCTION ABS(RL-PT-G(1) - PC-GCOL) < 0.00001
             AND FUNCTION ABS(RL-PT-BLUE(1) - PC-BCOL) < 0.00001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PC-ROLL PC-OROLL
     MOVE PCL TO PQ-DATA(WS-H)
     CALL "PARTICLES-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-YAW WS-PITCH
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
         MOVE RL-PT-X(WS-I) TO WS-KEEP-X(WS-I)
         MOVE RL-PT-Y(WS-I) TO WS-KEEP-Y(WS-I)
         MOVE RL-PT-Z(WS-I) TO WS-KEEP-Z(WS-I)
     END-PERFORM
     COMPUTE WS-ERR = FUNCTION SQRT((WS-KEEP-X(1) - WS-KEEP-X(2)) ** 2 + (WS-KEEP-Y(1) - WS-KEEP-Y(2)) ** 2
         + (WS-KEEP-Z(1) - WS-KEEP-Z(2)) ** 2)
     MOVE "acceptance CC-0089 FR-006: Given a leaf without roll, When it is meshed, Then the side of its square is twice its quad size" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(WS-ERR - 2 * PC-QUAD-SIZE) < 0.00001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE PC-ROLL = 90 * WS-RAD
     MOVE PC-ROLL TO PC-OROLL
     MOVE PCL TO PQ-DATA(WS-H)
     CALL "PARTICLES-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-YAW WS-PITCH
     COMPUTE WS-ERR = FUNCTION ABS(RL-PT-X(1) - WS-KEEP-X(2)) + FUNCTION ABS(RL-PT-Y(1) - WS-KEEP-Y(2))
         + FUNCTION ABS(RL-PT-Z(1) - WS-KEEP-Z(2))
     MOVE "acceptance CC-0089 FR-006: Given a roll of 90 degrees, When the leaf is meshed, Then its first corner is where the second was" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ERR < 0.00001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The colour option of a tinted leaf made without one stays white until PARTICLE-TINT-LAST sets it (the Level Particles packet path).
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-FX WS-FY WS-FZ WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     MOVE PQ-LAST TO WS-H
     MOVE 4278255360 TO WS-ARGB
     CALL "PARTICLE-TINT-LAST" USING WS-ARGB
     PERFORM LOAD-PARTICLE
     PERFORM SPLIT-ARGB
     MOVE "acceptance CC-0089 FR-007: Given a tinted leaf, When the colour option FF00FF00 is applied, Then its colour is 0, 1, 0" TO TL-CASE
     PERFORM ASSERT-COLOUR
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "PARTICLE-TINT-LAST" USING WS-ARGB
     MOVE "acceptance CC-0089 FR-007: Given no particle made, When a colour option is applied, Then nothing is made or changed" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PQ-LIVE + PQ-LAST
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A Level Particles packet (05a 0x30) of tinted_leaves with the colour option FF3366CC (the Int -13408564), one particle beside the player.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-TYPE
     MOVE -13408564 TO WS-COLOUR-INT
     CALL "PB-PUT-INT" USING PB-BUFFER WS-COLOUR-INT
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-BYTE
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-BYTE
     MOVE 101 TO WS-FY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-FX
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-FY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-FZ
     PERFORM 6 TIMES
         CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-SPREAD
     END-PERFORM
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ONE
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-BYTE
     MOVE 0 TO PB-POS
     CALL "PARTICLES-READ" USING CLIENT-STATE PB-BUFFER
     MOVE PQ-LAST TO WS-H
     IF WS-H = 0
         MOVE 1 TO WS-H
     END-IF
     PERFORM LOAD-PARTICLE
     MOVE 4281558732 TO WS-ARGB
     PERFORM SPLIT-ARGB
     MOVE "acceptance CC-0089 FR-007: Given a Level Particles packet of tinted_leaves with colour 3366CC, When read, Then a leaf of that colour"
         TO TL-CASE
     PERFORM ASSERT-COLOUR
     MOVE "acceptance CC-0089 FR-007: Given that packet, When read, Then one particle of type 46 is queued" TO TL-CASE
     MOVE 146 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PQ-LIVE * 100 + PQ-TYPE(WS-H)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 FIND-STATE.
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-STATE WS-STATUS
     MOVE SPACES TO WS-KEYSTR.

 CLEAR-WORLD.
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     PERFORM VARYING WS-CX FROM -2 BY 1 UNTIL WS-CX > 1
         PERFORM VARYING WS-CZ FROM -2 BY 1 UNTIL WS-CZ > 1
             CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW
             SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
             MOVE ALL X"FF" TO CE-SKYS
             PERFORM VARYING WS-CELL FROM 1 BY 1 UNTIL WS-CELL > 98304
                 MOVE 0 TO CE-STATE(WS-CELL)
             END-PERFORM
         END-PERFORM
     END-PERFORM.

*> WS-N block steps of the leaves cell (WS-BX, WS-BY, WS-BZ) of state WS-STATE: WS-TOTAL leaves; WS-BAD counts those not at y - 0.05 inside the column
*> with lifetime 300 and no horizontal velocity; WS-SMIN and WS-SMAX the sprite indexes met; WS-H the last slot, its record in PCL.
 RUN-STEPS.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 0 TO WS-TOTAL WS-BAD WS-SMAX WS-H
     MOVE 99 TO WS-SMIN
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         MOVE 0 TO PQ-LAST
         CALL "LEAVES-ANIMATE" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-STATE
         IF PQ-LAST > 0
             ADD 1 TO WS-TOTAL
             MOVE PQ-LAST TO WS-H
             PERFORM LOAD-PARTICLE
             IF FUNCTION ABS(PC-Y - (WS-BY - 0.05)) > 0.000000001 OR PC-X < WS-BX OR PC-X >= WS-BX + 1
                     OR PC-Z < WS-BZ OR PC-Z >= WS-BZ + 1 OR PC-LIFETIME NOT = 300 OR PC-XD NOT = 0 OR PC-ZD NOT = 0
                 ADD 1 TO WS-BAD
             END-IF
             MOVE FUNCTION MIN(WS-SMIN, PC-SPRITE) TO WS-SMIN
             MOVE FUNCTION MAX(WS-SMAX, PC-SPRITE) TO WS-SMAX
             IF PQ-LIVE >= 500
                 CALL "PARTICLES-CLEAR" USING CLIENT-STATE
             END-IF
         END-IF
     END-PERFORM.

 RUN-UNTIL-ONE.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 0 TO PQ-LAST
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5000 OR PQ-LAST > 0
         CALL "LEAVES-ANIMATE" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-STATE
     END-PERFORM
     MOVE PQ-LAST TO WS-H
     PERFORM LOAD-PARTICLE.

 LOAD-PARTICLE.
     MOVE PQ-DATA(WS-H)(1:240) TO PCL
     MOVE PQ-EXTRA(WS-H)(1:84) TO PCLX.

 SPLIT-ARGB.
     COMPUTE WS-CH = WS-ARGB / 65536
     COMPUTE WS-ER = FUNCTION MOD(WS-CH, 256) / 255
     COMPUTE WS-CH = WS-ARGB / 256
     COMPUTE WS-EG = FUNCTION MOD(WS-CH, 256) / 255
     COMPUTE WS-EB = FUNCTION MOD(WS-ARGB, 256) / 255.

 ASSERT-COLOUR.
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(PC-RCOL - WS-ER) < 0.000001 AND FUNCTION ABS(PC-GCOL - WS-EG) < 0.000001 AND FUNCTION ABS(PC-BCOL - WS-EB) < 0.000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> A leaf of WS-TYPE made at (0.5, WS-FY, 0.5) and ticked until it is gone or 100 ticks have passed: WS-TICKS, its last record in PCL.
 FALL-ONE.
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-FX WS-FY WS-FZ WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     MOVE PQ-LAST TO WS-H
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     PERFORM VARYING WS-TICKS FROM 0 BY 1 UNTIL WS-TICKS >= 100 OR PQ-LIVE = 0
         CALL "PARTICLES-TICK" USING CLIENT-STATE
     END-PERFORM
     PERFORM LOAD-PARTICLE.
 END PROGRAM ACC-CC0089-FALLING-LEAVES.
