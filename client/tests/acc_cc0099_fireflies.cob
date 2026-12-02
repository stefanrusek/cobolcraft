*> Acceptance test of CC-0099 (fireflies; docs/protocol/42-particles-4 section 12; 42-particles-6 sections 1.1, 1.2 and 3.4; 32 section 1.2; 33 sections
*> 3.5 and 3.6), against the generated vanilla pack (CC_GENERATED_DIR) and the standard content set, with the real replica, particle store, animate
*> tick and mesher. Expected numbers are computed here from the documents: a sample of radius r picks one given cell with probability 1 / r^3 (each
*> axis ri(r) - ri(r) = 0 with probability 1 / r), so a bush in the player's cell emits 667 x 0.7 x (1 / 16^3 + 1 / 32^3) fireflies a tick on average;
*> the bounds are that mean over the ticks run plus and minus five times its square root.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0099-FIREFLIES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CELLS.
 COPY CONTENT.
 COPY CLPCL.
 COPY CLPSTORE.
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
 01 WS-BUSH                BINARY-LONG.
 01 WS-GRASS               BINARY-LONG.
 01 WS-CAVE                BINARY-LONG.
 01 WS-FILL                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG VALUE 0.
 01 WS-BY                  BINARY-LONG VALUE 100.
 01 WS-BZ                  BINARY-LONG VALUE 0.
 01 WS-N                   BINARY-LONG VALUE 1000.
 01 WS-I                   BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-TOTAL               BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-MEAN                FLOAT-LONG.
 01 WS-LOW                 BINARY-LONG.
 01 WS-HIGH                BINARY-LONG.
 01 WS-TYPE                BINARY-LONG VALUE 126.
 01 WS-CLASS               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-ZERO-1              FLOAT-LONG VALUE 0.
 01 WS-ZERO-2              FLOAT-LONG VALUE 0.
 01 WS-ZERO-3              FLOAT-LONG VALUE 0.
 01 WS-P                   FLOAT-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-E                   FLOAT-LONG.
 01 WS-LIGHT               BINARY-LONG.
 01 WS-BRIGHT              BINARY-LONG.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-YAW                 FLOAT-LONG VALUE 0.
 01 WS-PITCH               FLOAT-LONG VALUE 0.
 01 WS-KIND-SKY            BINARY-LONG VALUE 0.
 01 WS-KIND-BLOCK          BINARY-LONG VALUE 1.
 01 WS-LY                  BINARY-LONG.
 01 WS-LX                  BINARY-LONG.
 01 WS-LZ                  BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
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
     MOVE "firefly_bush" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-BUSH
     MOVE "short_grass" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-GRASS
     MOVE "cave_air" TO WS-KEYSTR
     PERFORM FIND-STATE
     MOVE WS-STATE TO WS-CAVE
     COMPUTE WS-MEAN = WS-N * 667 * 0.7 * (1 / 4096 + 1 / 32768)
     COMPUTE WS-LOW = WS-MEAN - 5 * FUNCTION SQRT(WS-MEAN)
     COMPUTE WS-HIGH = WS-MEAN + 5 * FUNCTION SQRT(WS-MEAN) + 1
     MOVE "N" TO TL-MODE

     CALL "PARTICLE-CLASS" USING WS-TYPE WS-CLASS WS-KIND
     MOVE "acceptance CC-0099 FR-001: Given the particle type firefly (126), When its class is asked, Then it has the firefly class 10" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     MOVE WS-CLASS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0099 FR-001: Given the generated pack, When the particle atlas is built, Then firefly has its one sprite" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PRA-COUNT(127) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Night under the open sky: sky light 15 less the sky darkness 11 of the night plateau (33 section 3.5) is raw brightness 4.
     PERFORM CLEAR-WORLD
     MOVE WS-BUSH TO WS-STATE
     PERFORM SET-BUSH
     MOVE 18000 TO PL-TIME
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-1: Given a firefly bush at night, When 1000 client ticks pass, Then fireflies appear at the documented rate"
         TO TL-CASE
     PERFORM ASSERT-EMITS
     MOVE "acceptance CC-0099 US1-1: Given those fireflies, When made, Then each is within 5 blocks beside and above the bush, lifetime 200 to 300, alpha 0"
         TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Day under the open sky: raw brightness 15 is above 13.
     MOVE 6000 TO PL-TIME
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-2: Given a firefly bush under the open sky at noon, When 1000 client ticks pass, Then no firefly appears" TO TL-CASE
     PERFORM ASSERT-NONE

*>   Day in the shade: sky light 13 gives, sky light 14 does not.
     MOVE 13 TO WS-LEVEL
     PERFORM SET-SKY
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-3: Given a firefly bush with sky light 13 at noon, When 1000 client ticks pass, Then fireflies appear" TO TL-CASE
     PERFORM ASSERT-EMITS
     MOVE 14 TO WS-LEVEL
     PERFORM SET-SKY
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-3: Given a firefly bush with sky light 14 at noon, When 1000 client ticks pass, Then no firefly appears" TO TL-CASE
     PERFORM ASSERT-NONE

*>   Night beside a light: block light 14 does not, block light 13 gives.
     MOVE 15 TO WS-LEVEL
     PERFORM SET-SKY
     MOVE 18000 TO PL-TIME
     MOVE 14 TO WS-LEVEL
     PERFORM SET-BLOCK-LIGHT
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-4: Given a firefly bush with block light 14 at night, When 1000 client ticks pass, Then no firefly appears" TO TL-CASE
     PERFORM ASSERT-NONE
     MOVE 13 TO WS-LEVEL
     PERFORM SET-BLOCK-LIGHT
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-4: Given a firefly bush with block light 13 at night, When 1000 client ticks pass, Then fireflies appear" TO TL-CASE
     PERFORM ASSERT-EMITS
     MOVE 0 TO WS-LEVEL
     PERFORM SET-BLOCK-LIGHT

*>   Dusk: the day track falls from tick 11867 to 13670; sky_light_level 4 + 11 f is 13 or less from tick 12195 (f = (13670 - t) / 1803 <= 9 / 11).
     MOVE 12194 TO PL-TIME
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-5: Given a firefly bush under the open sky at tick 12194, When 1000 client ticks pass, Then no firefly appears" TO TL-CASE
     PERFORM ASSERT-NONE
     MOVE 12195 TO PL-TIME
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-5: Given a firefly bush under the open sky at tick 12195, When 1000 client ticks pass, Then fireflies appear" TO TL-CASE
     PERFORM ASSERT-EMITS

*>   Full rain by day: sky_light_level 11.5625, sky darkness 3, raw brightness 12 (33 section 3.5).
     MOVE 6000 TO PL-TIME
     MOVE 1 TO PL-RAIN
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-6: Given a firefly bush under the open sky at noon in full rain, When 1000 client ticks pass, Then fireflies appear"
         TO TL-CASE
     PERFORM ASSERT-EMITS
     MOVE 0 TO PL-RAIN

*>   No bush, night.
     MOVE 18000 TO PL-TIME
     MOVE 0 TO WS-STATE
     PERFORM SET-BUSH
     PERFORM RUN-TICKS
     MOVE "acceptance CC-0099 US1-7: Given no firefly bush at night, When 1000 client ticks pass, Then no firefly appears" TO TL-CASE
     PERFORM ASSERT-NONE

*>   The raw brightness of a position (32 section 1.2): the larger of the block light and the sky light less the sky darkness; 15 outside the border.
     MOVE 18000 TO PL-TIME
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BRIGHT
     MOVE "acceptance CC-0099 FR-003: Given sky light 15 and no block light at night, When the raw brightness is asked, Then it is 4" TO TL-CASE
     MOVE 4 TO TL-EXPECTED-N
     MOVE WS-BRIGHT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO PL-RAIN PL-THUNDER
     MOVE 6000 TO PL-TIME
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BRIGHT
     MOVE "acceptance CC-0099 FR-003: Given sky light 15 at noon in full thunder, When the raw brightness is asked, Then it is 10" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     MOVE WS-BRIGHT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-RAIN PL-THUNDER
     MOVE 23000 TO PL-TIME
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BRIGHT
     MOVE "acceptance CC-0099 FR-003: Given sky light 15 at tick 23000 (dawn, f = 670 / 1803), When the raw brightness is asked, Then it is 9" TO TL-CASE
     MOVE 9 TO TL-EXPECTED-N
     MOVE WS-BRIGHT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 100 TO PL-TIME
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BRIGHT
     MOVE "acceptance CC-0099 FR-003: Given sky light 15 at tick 100 (f = 1770 / 1803), When the raw brightness is asked, Then it is 15" TO TL-CASE
     MOVE 15 TO TL-EXPECTED-N
     MOVE WS-BRIGHT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 6000 TO PL-TIME
     MOVE 0 TO PL-HAS-SKY
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BRIGHT
     MOVE 1 TO PL-HAS-SKY
     MOVE "acceptance CC-0099 FR-003: Given a dimension without a sky and no block light, When the raw brightness is asked, Then it is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BRIGHT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 18000 TO PL-TIME
     MOVE 30000000 TO WS-X
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE WS-X WS-BY WS-BZ WS-BRIGHT
     MOVE "acceptance CC-0099 FR-003: Given a position at x 30000000 at night, When the raw brightness is asked, Then it is 15" TO TL-CASE
     MOVE 15 TO TL-EXPECTED-N
     MOVE WS-BRIGHT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The life of a firefly in air (42-4 section 12): the tick that inserts it, then its first tick: age 1, alpha fade(1 / lifetime, 0.3, 0.5) = 2 /
*>   lifetime, a new velocity with each component in [-0.05, 0.05).
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 5.5 TO WS-FX WS-FZ
     MOVE 150.5 TO WS-FY
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-FX WS-FY WS-FZ WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     MOVE PQ-LAST TO WS-H
     IF WS-H = 0
         MOVE 1 TO WS-H
     END-IF
     MOVE PQ-DATA(WS-H)(1:240) TO PCL
     MOVE "acceptance CC-0099 US2-1: Given a firefly made in air, When made, Then it is of class 10, lifetime 200 to 300, alpha 0, quad group" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PQ-LAST > 0 AND PQ-CLASS(WS-H) = 10 AND PC-LIFETIME >= 200 AND PC-LIFETIME <= 300 AND PC-ALPHA = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     MOVE PQ-DATA(WS-H)(1:240) TO PCL
     MOVE "acceptance CC-0099 US2-1: Given that firefly, When it has ticked once, Then age 1, alpha 2 / lifetime, each velocity part within 0.05" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     COMPUTE WS-E = 2 / PC-LIFETIME
     IF PQ-LIVE = 1 AND PC-AGE = 1 AND FUNCTION ABS(PC-ALPHA - WS-E) < 0.0000001 AND FUNCTION ABS(PC-XD) <= 0.05 AND FUNCTION ABS(PC-YD) <= 0.05
             AND FUNCTION ABS(PC-ZD) <= 0.05
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Its light (42-4 section 12): (int)(255 x fade(progress, 0.1, 0.3)), progress (age + partial) / lifetime, as the block light of a lit vertex with
*>   no sky light (shim-abi section 9: block + 256 x sky), in every lighting mode, whatever the light of its cell (sky 15 here). The partial tick of a
*>   client that has not stepped is 1.
     MOVE 5 TO WS-EYE(1) WS-EYE(3)
     MOVE 150 TO WS-EYE(2)
     COMPUTE WS-P = (PC-AGE + 1) / PC-LIFETIME
     COMPUTE WS-F = WS-P / 0.3
     COMPUTE WS-LIGHT = FUNCTION INTEGER-PART(255 * WS-F)
     MOVE 0 TO WS-TOTAL
     PERFORM VARYING CL-LIGHT-MODE FROM 0 BY 1 UNTIL CL-LIGHT-MODE > 2
         CALL "PARTICLES-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-YAW WS-PITCH
         IF RL-PT-COUNT = 6 AND RL-PT-B(1) = WS-LIGHT AND RL-PT-B(6) = WS-LIGHT AND RL-PT-SKY(1) = -65536
                 AND FUNCTION ABS(RL-PT-A(1) - PC-ALPHA) < 0.000001
             ADD 1 TO WS-TOTAL
         END-IF
     END-PERFORM
     MOVE 0 TO CL-LIGHT-MODE
     MOVE "acceptance CC-0099 US2-2: Given that firefly, When meshed in each lighting mode, Then six vertices of its own light and alpha" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE WS-TOTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0099 US2-2: Given a firefly of age 1 and lifetime 200 to 300, When meshed, Then its light is 5 to 8 of 255" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-LIGHT >= 5 AND WS-LIGHT <= 8
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A firefly whose block is not air is removed by its tick (short grass has no collision shape, so the firefly enters it).
     MOVE WS-GRASS TO WS-FILL
     PERFORM FILL-CELLS
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-FX WS-FY WS-FZ WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     MOVE "acceptance CC-0099 US2-3: Given a firefly made in short grass, When the tick that inserts it has run, Then it is alive" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PQ-LIVE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     MOVE "acceptance CC-0099 US2-3: Given a firefly in short grass, When it ticks, Then it is removed" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PQ-LIVE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Cave air is air.
     MOVE WS-CAVE TO WS-FILL
     PERFORM FILL-CELLS
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-FX WS-FY WS-FZ WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     CALL "PARTICLES-TICK" USING CLIENT-STATE
     MOVE "acceptance CC-0099 US2-3: Given a firefly in cave air (state other than 0), When it ticks, Then it stays" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-CAVE NOT = 0 AND PQ-LIVE = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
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

*> The cell of the bush (the player's own block) takes WS-STATE.
 SET-BUSH.
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
     COMPUTE WS-CELL = (WS-BY - PL-MIN-Y) * 256 + WS-BZ * 16 + WS-BX + 1
     MOVE WS-STATE TO CE-STATE(WS-CELL).

*> The 27 cells around (5, 150, 5) take WS-FILL; no particles.
 FILL-CELLS.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
     PERFORM VARYING WS-Y FROM 149 BY 1 UNTIL WS-Y > 151
         PERFORM VARYING WS-Z FROM 4 BY 1 UNTIL WS-Z > 6
             PERFORM VARYING WS-X FROM 4 BY 1 UNTIL WS-X > 6
                 COMPUTE WS-CELL = (WS-Y - PL-MIN-Y) * 256 + WS-Z * 16 + WS-X + 1
                 MOVE WS-FILL TO CE-STATE(WS-CELL)
             END-PERFORM
         END-PERFORM
     END-PERFORM.

 SET-SKY.
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW
     COMPUTE WS-LY = WS-BY - PL-MIN-Y
     MOVE WS-BX TO WS-LX
     MOVE WS-BZ TO WS-LZ
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-KIND-SKY WS-LY WS-LX WS-LZ WS-LEVEL.

 SET-BLOCK-LIGHT.
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW
     COMPUTE WS-LY = WS-BY - PL-MIN-Y
     MOVE WS-BX TO WS-LX
     MOVE WS-BZ TO WS-LZ
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-KIND-BLOCK WS-LY WS-LX WS-LZ WS-LEVEL.

*> WS-N animate ticks of the client: WS-TOTAL the fireflies queued; WS-BAD those not of type 126, outside the box of 42-6 section 3.4 (x and z from
*> the bush's - 5 to + 5, y from the bush's to + 5), of a lifetime outside 200 to 300 or of an alpha other than 0.
 RUN-TICKS.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         CALL "ANIMATE-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE PQ-LIVE TO WS-TOTAL
     MOVE 0 TO WS-BAD
     PERFORM VARYING WS-H FROM 1 BY 1 UNTIL WS-H > PQ-MAX
         IF PQ-USED(WS-H) = 1
             MOVE PQ-DATA(WS-H)(1:240) TO PCL
             IF PQ-TYPE(WS-H) NOT = 126 OR PC-X < WS-BX - 5 OR PC-X >= WS-BX + 5 OR PC-Y < WS-BY OR PC-Y >= WS-BY + 5
                     OR PC-Z < WS-BZ - 5 OR PC-Z >= WS-BZ + 5 OR PC-LIFETIME < 200 OR PC-LIFETIME > 300 OR PC-ALPHA NOT = 0
                 ADD 1 TO WS-BAD
             END-IF
         END-IF
     END-PERFORM.

 ASSERT-EMITS.
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-TOTAL >= WS-LOW AND WS-TOTAL <= WS-HIGH
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 ASSERT-NONE.
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-TOTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0099-FIREFLIES.
