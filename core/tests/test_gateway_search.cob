*> Implementation test of the end gateway's exit search (CC-0200; docs/protocol/31-block-entities-5 section 4.4 and 4.4a, 35-7 sections 10.1 and 10.4, 10 section 2.6,
*> 00 section 4.1) in the End of the placeholder terrain (an end_stone island of radius 64 round (0, 0), void elsewhere), where every value follows from the documents:
*>   - the worked vector of 4.4a: a gateway without an exit at (96, 75, 0), every chunk out there air: 16 steps forward, the island at (1280, 75, 0) of first radius 6
*>     (451 blocks), the return gateway at (1274, 85, -3), the arrival at (1274.5, 76, -1.5);
*>   - a block in the chunk 1024 out (the gateway at (-96, 75, 0), a stone at (-1024, 60, 0)): one step back, one step forward, no end_stone there: the island at
*>     (-1024, 75, 0) (169 blocks), the return gateway at (-1028, 85, -3), the arrival at (-1027.5, 76, -1.5);
*>   - 17 chunks with a block along the way (the gateway at (0, 75, 96), stones at (0, 60, 1024 - 16 k), k 0 to 16): the 16 steps back end at z 768, the island at
*>     (0, 75, 768), the return gateway at (-4, 85, 765), the arrival at (-3.5, 76, 766.5);
*>   - the entity of a gateway block takes its exit from the chunk's block entity, drops an exit outside the spawnable bounds and keeps ExactTeleport; the gateway positions
*>     of the fight; a gateway outside the End without an exit has no destination; another world opened leaves no entity.
*> The expected island sizes, cells and positions were computed from the documents' rules outside this program. Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-GATEWAY-SEARCH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY ENDGATEWAY.
 COPY BESTATE.
 01 WS-SKIP                BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-GATEWAY             BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-END-STONE           BINARY-LONG.
 01 WS-BEDROCK             BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-GX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-GZ                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-IX                  BINARY-LONG.
 01 WS-IZ                  BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-BACK                BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-FLAG                BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO2               BINARY-LONG VALUE 0.
 01 WS-ZERO3               BINARY-LONG VALUE 0.
 01 WS-FOUND               BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-A                   FLOAT-LONG.
 01 WS-ED                  PIC -(8)9.9.
 01 WS-EI                  PIC -(8)9.
 01 WS-TEXT                PIC X(120).
 01 WS-WANT                PIC X(120).
 01 WS-NAME                PIC X(60).
 01 WS-FOLDER-Z            PIC X(64) VALUE Z"build/core-test-world".
 01 WS-CREATED             BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "PT-OPEN" USING WS-SKIP
     IF WS-SKIP = 1
         MOVE "N" TO TL-MODE
         MOVE "gateway search: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE DIM-STANDARD-END TO WS-DIM
     MOVE "end_gateway" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-GATEWAY
     MOVE "stone" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-STONE
     MOVE "end_stone" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-END-STONE
     MOVE "bedrock" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-BEDROCK

*>   The worked vector of 4.4a: nothing but air out there.
     MOVE "4.4a vector, gateway (96, 75, 0), all air" TO WS-NAME
     MOVE 96 TO WS-GX MOVE 75 TO WS-GY MOVE 0 TO WS-GZ
     PERFORM USE-GATEWAY
     MOVE "1 1274.5 76.0 -1.5 exit 1274 85 -3 exact 0" TO WS-WANT
     PERFORM CHECK-USE
     MOVE 1280 TO WS-IX MOVE 0 TO WS-IZ
     MOVE 451 TO TL-EXPECTED-N
     PERFORM CHECK-ISLAND
     PERFORM CHECK-RETURN

*>   One step back and one forward: only the chunk 1024 out holds a block, and it is not end_stone.
     MOVE -1024 TO WS-X MOVE 60 TO WS-Y MOVE 0 TO WS-Z
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STONE
     MOVE "gateway (-96, 75, 0), a stone 1024 out" TO WS-NAME
     MOVE -96 TO WS-GX MOVE 75 TO WS-GY MOVE 0 TO WS-GZ
     PERFORM USE-GATEWAY
     MOVE "1 -1027.5 76.0 -1.5 exit -1028 85 -3 exact 0" TO WS-WANT
     PERFORM CHECK-USE
     MOVE -1024 TO WS-IX MOVE 0 TO WS-IZ
     MOVE 169 TO TL-EXPECTED-N
     PERFORM CHECK-ISLAND
     PERFORM CHECK-RETURN

*>   Sixteen steps back: every chunk from 1024 back to 768 holds a block.
     PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 16
         MOVE 0 TO WS-X MOVE 60 TO WS-Y
         COMPUTE WS-Z = 1024 - 16 * WS-K
         CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STONE
     END-PERFORM
     MOVE "gateway (0, 75, 96), stones in 17 chunks" TO WS-NAME
     MOVE 0 TO WS-GX MOVE 75 TO WS-GY MOVE 96 TO WS-GZ
     PERFORM USE-GATEWAY
     MOVE "1 -3.5 76.0 766.5 exit -4 85 765 exact 0" TO WS-WANT
     PERFORM CHECK-USE
     MOVE 0 TO WS-IX MOVE 768 TO WS-IZ
     MOVE 169 TO TL-EXPECTED-N
     PERFORM CHECK-ISLAND
     PERFORM CHECK-RETURN

*>   A second use of that gateway: the stored exit, the same arrival, nothing built.
     MOVE EG-COUNT TO WS-COUNT
     CALL "END-GATEWAY-EXIT" USING WS-ROW WS-FX WS-FY WS-FZ WS-FOUND
     MOVE "gateway search: a second use goes to the stored exit and makes no further entity" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "1 -3.5 76.0 766.5 exit -4 85 765 exact 0" TO TL-EXPECTED
     PERFORM USE-TEXT
     MOVE WS-TEXT TO TL-OBSERVED
     IF EG-COUNT NOT = WS-COUNT
         MOVE "a further entity was made" TO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The entity of a gateway block the core meets takes the exit its block entity holds.
     MOVE 10 TO WS-GX MOVE 100 TO WS-GY MOVE 10 TO WS-GZ
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-GX WS-GY WS-GZ WS-GATEWAY
     CALL "BE-FIND" USING WS-DIM WS-GX WS-GY WS-GZ WS-INDEX
     MOVE 1 TO BE-XI(WS-INDEX, 2)
     MOVE 7 TO BE-XI(WS-INDEX, 3)
     MOVE 8 TO BE-XI(WS-INDEX, 4)
     MOVE 9 TO BE-XI(WS-INDEX, 5)
     MOVE 0 TO BE-XI(WS-INDEX, 6)
     CALL "END-GATEWAY-FIND" USING WS-DIM WS-GX WS-GY WS-GZ WS-ROW
     MOVE "gateway search: the entity of a block whose block entity holds exit_portal (7, 8, 9) has that exit, not exact" TO TL-CASE
     MOVE "exit 7 8 9 exact 0 set 1" TO TL-EXPECTED
     PERFORM ROW-TEXT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   An exit outside the spawnable bounds (x 30000000) is dropped, ExactTeleport is kept (4.4a item 1).
     MOVE 12 TO WS-GX
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-GX WS-GY WS-GZ WS-GATEWAY
     CALL "BE-FIND" USING WS-DIM WS-GX WS-GY WS-GZ WS-INDEX
     MOVE 1 TO BE-XI(WS-INDEX, 2)
     MOVE 30000000 TO BE-XI(WS-INDEX, 3)
     MOVE 8 TO BE-XI(WS-INDEX, 4)
     MOVE 9 TO BE-XI(WS-INDEX, 5)
     MOVE 1 TO BE-XI(WS-INDEX, 6)
     CALL "END-GATEWAY-FIND" USING WS-DIM WS-GX WS-GY WS-GZ WS-ROW
     MOVE "gateway search: a loaded exit at x 30000000 is outside the spawnable bounds and dropped, ExactTeleport is kept" TO TL-CASE
     MOVE "exit 0 0 0 exact 1 set 0" TO TL-EXPECTED
     PERFORM ROW-TEXT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A block away from the fight's positions without a kept exit is a return gateway of an earlier save: (100, 50, 0), exact.
     MOVE 14 TO WS-GX
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-GX WS-GY WS-GZ WS-GATEWAY
     CALL "END-GATEWAY-FIND" USING WS-DIM WS-GX WS-GY WS-GZ WS-ROW
     MOVE "gateway search: a block with no kept exit away from the fight's positions is a return gateway, exit (100, 50, 0) exact" TO TL-CASE
     MOVE "exit 100 50 0 exact 1 set 1" TO TL-EXPECTED
     PERFORM ROW-TEXT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A block at a position of the fight (index 5: 21 section 6.4.5) without a kept exit has none.
     COMPUTE WS-A = 2 * (0 - FUNCTION PI + 0.15707963 * 5)
     COMPUTE WS-GX = FUNCTION INTEGER(96 * FUNCTION COS(WS-A))
     MOVE 75 TO WS-GY
     COMPUTE WS-GZ = FUNCTION INTEGER(96 * FUNCTION SIN(WS-A))
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-GX WS-GY WS-GZ WS-GATEWAY
     CALL "END-GATEWAY-FIND" USING WS-DIM WS-GX WS-GY WS-GZ WS-ROW
     MOVE "gateway search: a block at the fight's position of index 5 with no kept exit is a gateway without an exit, not exact" TO TL-CASE
     MOVE "exit 0 0 0 exact 0 set 0" TO TL-EXPECTED
     PERFORM ROW-TEXT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE 74 TO WS-Y
     CALL "END-GATEWAY-DELAYED" USING WS-DIM WS-GX WS-Y WS-GZ WS-FLAG
     MOVE "gateway search: the same column one lower is not a position of the fight" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FLAG TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE DIM-STANDARD-OVERWORLD TO WS-X
     CALL "END-GATEWAY-DELAYED" USING WS-X WS-GX WS-GY WS-GZ WS-FLAG
     MOVE "gateway search: the same position in the overworld is not a position of the fight" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FLAG TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Outside the End a gateway without an exit has no destination and searches nothing (4.4 step 3).
     MOVE DIM-STANDARD-OVERWORLD TO WS-X
     MOVE 10 TO WS-GX MOVE 200 TO WS-GY MOVE 10 TO WS-GZ
     CALL "WORLD-SET-BLOCK" USING WS-X WS-GX WS-GY WS-GZ WS-GATEWAY
     MOVE 0 TO WS-FLAGS
     CALL "END-GATEWAY-SET" USING WS-X WS-GX WS-GY WS-GZ WS-FLAGS WS-ZERO WS-ZERO2 WS-ZERO3
     CALL "END-GATEWAY-FIND" USING WS-X WS-GX WS-GY WS-GZ WS-ROW
     MOVE EG-COUNT TO WS-COUNT
     CALL "END-GATEWAY-EXIT" USING WS-ROW WS-FX WS-FY WS-FZ WS-FOUND
     MOVE "gateway search: a gateway of the overworld without an exit has no destination and no gateway is made" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FOUND * 100 + EG-HAS-EXIT(WS-ROW) * 10 + EG-COUNT - WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Another world opened: no entity of the world left stays.
     CALL "GS-SETTINGS" USING CORE-SETTINGS
     CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
     MOVE "gateway search: after a world is opened over the open one no gateway entity is left" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE EG-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> A gateway block without an exit at (WS-GX, WS-GY, WS-GZ) of the End is used: getPortalPosition.
 USE-GATEWAY.
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-GX WS-GY WS-GZ WS-GATEWAY
     MOVE 0 TO WS-FLAGS
     CALL "END-GATEWAY-SET" USING WS-DIM WS-GX WS-GY WS-GZ WS-FLAGS WS-ZERO WS-ZERO2 WS-ZERO3
     CALL "END-GATEWAY-FIND" USING WS-DIM WS-GX WS-GY WS-GZ WS-ROW
     CALL "END-GATEWAY-EXIT" USING WS-ROW WS-FX WS-FY WS-FZ WS-FOUND.

*> "found x y z exit x y z exact e" of the last use in WS-TEXT.
 USE-TEXT.
     MOVE SPACES TO WS-TEXT
     MOVE WS-FOUND TO WS-EI
     MOVE FUNCTION TRIM(WS-EI) TO WS-TEXT
     COMPUTE WS-ED ROUNDED = WS-FX
     STRING FUNCTION TRIM(WS-TEXT) " " FUNCTION TRIM(WS-ED) DELIMITED BY SIZE INTO WS-TEXT
     COMPUTE WS-ED ROUNDED = WS-FY
     STRING FUNCTION TRIM(WS-TEXT) " " FUNCTION TRIM(WS-ED) DELIMITED BY SIZE INTO WS-TEXT
     COMPUTE WS-ED ROUNDED = WS-FZ
     STRING FUNCTION TRIM(WS-TEXT) " " FUNCTION TRIM(WS-ED) DELIMITED BY SIZE INTO WS-TEXT
     MOVE EG-EXIT-X(WS-ROW) TO WS-EI
     STRING FUNCTION TRIM(WS-TEXT) " exit " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT
     MOVE EG-EXIT-Y(WS-ROW) TO WS-EI
     STRING FUNCTION TRIM(WS-TEXT) " " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT
     MOVE EG-EXIT-Z(WS-ROW) TO WS-EI
     STRING FUNCTION TRIM(WS-TEXT) " " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT
     MOVE EG-EXACT(WS-ROW) TO WS-EI
     STRING FUNCTION TRIM(WS-TEXT) " exact " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT.

*> "exit x y z exact e set s" of the row WS-ROW in TL-OBSERVED.
 ROW-TEXT.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO WS-TEXT
     MOVE EG-EXIT-X(WS-ROW) TO WS-EI
     STRING "exit " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT
     MOVE EG-EXIT-Y(WS-ROW) TO WS-EI
     STRING FUNCTION TRIM(WS-TEXT) " " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT
     MOVE EG-EXIT-Z(WS-ROW) TO WS-EI
     STRING FUNCTION TRIM(WS-TEXT) " " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT
     MOVE EG-EXACT(WS-ROW) TO WS-EI
     STRING FUNCTION TRIM(WS-TEXT) " exact " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT
     MOVE EG-HAS-EXIT(WS-ROW) TO WS-EI
     STRING FUNCTION TRIM(WS-TEXT) " set " FUNCTION TRIM(WS-EI) DELIMITED BY SIZE INTO WS-TEXT
     MOVE WS-TEXT TO TL-OBSERVED.

 CHECK-USE.
     MOVE SPACES TO TL-CASE
     STRING "gateway search: " FUNCTION TRIM(WS-NAME) ": found, the arrival (x, y, z), the stored exit, the exact flag" DELIMITED BY SIZE INTO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE WS-WANT TO TL-EXPECTED
     PERFORM USE-TEXT
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "BE-FIND" USING WS-DIM WS-GX WS-GY WS-GZ WS-INDEX
     MOVE SPACES TO TL-CASE
     STRING "gateway search: " FUNCTION TRIM(WS-NAME) ": the block entity of the gateway holds the exit (set, x + y + z as stored, not exact)" DELIMITED BY SIZE INTO TL-CASE
     MOVE "N" TO TL-MODE
     COMPUTE TL-EXPECTED-N = 100000 + EG-EXIT-X(WS-ROW) + EG-EXIT-Y(WS-ROW) + EG-EXIT-Z(WS-ROW)
     COMPUTE TL-OBSERVED-N = BE-XI(WS-INDEX, 2) * 100000 + BE-XI(WS-INDEX, 3) + BE-XI(WS-INDEX, 4) + BE-XI(WS-INDEX, 5) + BE-XI(WS-INDEX, 6) * 7777777
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The end_stone cells within 8 columns of (WS-IX, WS-IZ) from y 61 to 76: the island's blocks (TL-EXPECTED-N set by the caller).
 CHECK-ISLAND.
     MOVE SPACES TO TL-CASE
     STRING "gateway search: " FUNCTION TRIM(WS-NAME) ": the end_stone blocks of the island made at y 75 (35-7 10.1, the Java LCG seeded with its packed position)" DELIMITED BY SIZE INTO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-OBSERVED-N
     PERFORM VARYING WS-X FROM -8 BY 1 UNTIL WS-X > 8
         PERFORM VARYING WS-Z FROM -8 BY 1 UNTIL WS-Z > 8
             PERFORM VARYING WS-Y FROM 61 BY 1 UNTIL WS-Y > 76
                 COMPUTE WS-K = WS-IX + WS-X
                 COMPUTE WS-COUNT = WS-IZ + WS-Z
                 CALL "WORLD-GET-BLOCK" USING WS-DIM WS-K WS-Y WS-COUNT WS-STATE
                 IF WS-STATE = WS-END-STONE
                     ADD 1 TO TL-OBSERVED-N
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The gateway at the stored exit: the block, bedrock one and two above and below, and its entity leading back to the used gateway, not exact.
 CHECK-RETURN.
     MOVE SPACES TO TL-CASE
     STRING "gateway search: " FUNCTION TRIM(WS-NAME) ": a gateway in its bedrock frame stands at the exit and leads back to the used one, not exact" DELIMITED BY SIZE INTO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 11410 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     MOVE EG-EXIT-X(WS-ROW) TO WS-X
     MOVE EG-EXIT-Z(WS-ROW) TO WS-Z
     MOVE EG-EXIT-Y(WS-ROW) TO WS-Y
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
     IF WS-STATE = WS-GATEWAY
         ADD 10000 TO TL-OBSERVED-N
     END-IF
     PERFORM VARYING WS-K FROM -2 BY 1 UNTIL WS-K > 2
         IF WS-K NOT = 0
             COMPUTE WS-Y = EG-EXIT-Y(WS-ROW) + WS-K
             CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
             IF WS-STATE = WS-BEDROCK
                 ADD 100 TO TL-OBSERVED-N
             END-IF
         END-IF
     END-PERFORM
     MOVE EG-EXIT-Y(WS-ROW) TO WS-Y
     CALL "END-GATEWAY-FIND" USING WS-DIM WS-X WS-Y WS-Z WS-BACK
     IF WS-BACK > 0
         IF EG-EXIT-X(WS-BACK) = WS-GX AND EG-EXIT-Y(WS-BACK) = WS-GY AND EG-EXIT-Z(WS-BACK) = WS-GZ
             ADD 1000 TO TL-OBSERVED-N
         END-IF
         COMPUTE TL-OBSERVED-N = TL-OBSERVED-N + EG-HAS-EXIT(WS-BACK) * 10 + EG-EXACT(WS-BACK)
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM TEST-GATEWAY-SEARCH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. GS-SETTINGS.
*> USING CORE-SETTINGS out: the settings PT-OPEN opens its world with (PORTALTEST.cpy), for opening a world over the open one.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ENV                 PIC X(1024).
 LINKAGE SECTION.
 COPY COREAPI.
 PROCEDURE DIVISION USING CORE-SETTINGS.
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-ENV
     END-IF
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE "standard" TO CS-WORLD-TYPE
     MOVE WS-ENV TO CS-GENERATED-DIR
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE 0 TO CS-HOSTILE-MOBS CS-WEATHER-CHANGES
     MOVE 1 TO CS-EXTRA-DIMENSIONS
     MOVE "1" TO CS-SEED-TEXT
     GOBACK.
 END PROGRAM GS-SETTINGS.

 COPY CORETEST.
 COPY PORTALTEST.
