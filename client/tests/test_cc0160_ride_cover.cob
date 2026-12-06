*> Implementation test of the boat the local player rides (client/src/riding.cob; CC-0160): the branches of the boat's status, of floatBoat,
*> controlBoat, the move, the rider's clamp and the packets that the acceptance tests of CC-0131 and CC-0132 do not reach. A real hosted superflat
*> world of the standard content set, joined over the memory connection; the player boards an oak boat on a pool. The programs of one boat tick are
*> then called in the order of docs/protocol/44-8 section 3.2 step 6 on the boat's replica row, put by the test where each rule applies.
*> The world: a 9 x 9 pool of sources in the top layer of the ground (x - 4 to x + 4, z + 2 to z + 10); beyond it a trench (z + 11) that the pool
*> flows into (one source beside each cell: flowing water of amount 7, 29a section 2); one cell of the pool two deep; a 3 x 3 patch of ice in the
*> ground beside the pool; a pig.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-CC0160-RIDE-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY COREAPI.
 COPY CTMWORLD.
 COPY PROTO REPLACING LEADING ==PB-== BY ==VB-==.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0160".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Ride".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Ride".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-PIG                 BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-REASON              PIC X(64) VALUE Z"multiplayer.disconnect.server_shutdown".
 01 WS-BOAT-ID             BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-H                   FLOAT-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-MAXY                FLOAT-LONG.
 01 WS-WANT                FLOAT-LONG.
 01 WS-X0                  FLOAT-LONG.
 01 WS-Y0                  FLOAT-LONG.
 01 WS-Z0                  FLOAT-LONG.
 01 WS-YAW0                FLOAT-LONG.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PY                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-IDS                 PIC X(1024).
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-VYAW                FLOAT-SHORT VALUE 0.
 01 WS-VPITCH              FLOAT-SHORT VALUE 0.
 01 WS-A90                 FLOAT-SHORT VALUE 90.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-PACKET              BINARY-LONG.
 01 WS-T                   BINARY-LONG.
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
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE Z"time set noon" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The pool.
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
*>   The trench beyond the pool.
     COMPUTE WS-E(3) = WS-BZ + 11
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " minecraft:air"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The cell of the pool that is two deep: (x, ground - 2, z + 6).
     MOVE WS-BX TO WS-E(1)
     COMPUTE WS-E(2) = WS-GY - 2
     COMPUTE WS-E(3) = WS-BZ + 6
     MOVE LOW-VALUES TO WS-LINE
     STRING "setblock " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " minecraft:water"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The ice: x - 10 to x - 8, z to z + 2, in the top layer of the ground.
     COMPUTE WS-E(1) = WS-BX - 10
     COMPUTE WS-E(2) = WS-GY - 1
     MOVE WS-BZ TO WS-E(3)
     COMPUTE WS-E(4) = WS-BX - 8
     COMPUTE WS-E(5) = WS-BZ + 2
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(5)) " minecraft:ice"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The pig, on the grass behind the player.
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ - 3
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:pig " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The player at the pool's edge facing +Z, looking 31 degrees down; the boat 3 blocks ahead.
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
     MOVE 0 TO WS-ROW WS-PIG
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "oak_boat"
             MOVE WS-R TO WS-ROW
         END-IF
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "pig"
             MOVE WS-R TO WS-PIG
         END-IF
     END-PERFORM
     MOVE "CC-0160 ride: Given the world is open, the client has the oak boat and the pig" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-JOINED = 1 AND WS-ROW > 0 AND WS-PIG > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-ROW = 0 OR WS-PIG = 0
         CALL "CORE-STOP" USING WS-REASON
         STOP RUN
     END-IF
     MOVE EN-ID(WS-ROW) TO WS-BOAT-ID
     MOVE 1 TO IN-CAPTURED
     CALL "TEST-RIGHT" USING CLIENT-STATE
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "CC-0160 ride: Given I boarded the boat as its first passenger, I steer it (44-8 16.6)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-VEHICLE = WS-BOAT-ID AND PL-RIDE-MODE = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE EN-X(WS-ROW) TO WS-X0
     MOVE EN-Y(WS-ROW) TO WS-Y0
     MOVE EN-Z(WS-ROW) TO WS-Z0
     MOVE EN-YAW(WS-ROW) TO WS-YAW0
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     CALL "PHYS-ENTITY-COLLIDERS" USING CLIENT-STATE

*>   The water of a cell (29a section 2: own height amount / 9, a source 8 / 9, 1 with the same fluid above).
     MOVE WS-BX TO WS-CX
     COMPUTE WS-CY = WS-GY - 1
     COMPUTE WS-CZ = WS-BZ + 4
     CALL "RIDE-FLUID" USING MW-WORLD WS-CX WS-CY WS-CZ WS-H WS-KIND
     MOVE "CC-0160 ride 29a 2: a source with air above is 8 / 9 high (kind 2, height x 1E6 + kind)" TO TL-CASE
     MOVE 888891 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-H * 1000000
     ADD WS-KIND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-CZ = WS-BZ + 11
     CALL "RIDE-FLUID" USING MW-WORLD WS-CX WS-CY WS-CZ WS-H WS-KIND
     MOVE "CC-0160 ride 29a 2: the trench cell beside one source is flowing water of amount 7, 7 / 9 high (kind 1)" TO TL-CASE
     MOVE 777779 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-H * 1000000
     ADD WS-KIND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-CY = WS-GY - 2
     COMPUTE WS-CZ = WS-BZ + 6
     CALL "RIDE-FLUID" USING MW-WORLD WS-CX WS-CY WS-CZ WS-H WS-KIND
     MOVE "CC-0160 ride 29a 2: a source with water above it is 1 high (kind 2)" TO TL-CASE
     MOVE 1000002 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-H * 1000000
     ADD WS-KIND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   getWaterLevelAbove (3.3): y from floor(maxY) to ceil(maxY - lastYd) - 1, the largest water height f of the layer; the first y with f < 1
*>   gives y + f; none gives ceil(maxY - lastYd) + 1.
     COMPUTE EN-X(WS-ROW) = WS-BX + 0.5
     COMPUTE EN-Y(WS-ROW) = WS-GY - 1.3
     COMPUTE EN-Z(WS-ROW) = WS-BZ + 6.5
     MOVE -0.5 TO PL-RIDE-LASTYD
     CALL "RIDE-LEVEL-ABOVE" USING CLIENT-STATE MW-WORLD WS-ROW WS-H
     MOVE "CC-0160 ride 44-8 3.3: the water level above a boat whose top is in the layer of sources 8 / 9 high is that layer + 8 / 9 (level - ground x 1E6)" TO TL-CASE
     MOVE -111111 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (WS-H - WS-GY) * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE EN-Y(WS-ROW) = WS-GY - 2.0625
     MOVE 0 TO PL-RIDE-LASTYD
     CALL "RIDE-LEVEL-ABOVE" USING CLIENT-STATE MW-WORLD WS-ROW WS-H
     MOVE "CC-0160 ride 44-8 3.3: with only a full layer (a source under water, height 1) in the scan the level is ceil(maxY - lastYd) + 1 (level - ground x 1E6)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (WS-H - WS-GY) * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-RIDE-LASTYD

*>   3.3 step 1, under water: the boat on the pool's floor, its top + 0.001 below the sources' 8 / 9. floatBoat of that status (3.4): drag 0.45,
*>   buoyancy 0.01: vy = (0 - 0.04 + 0.01 x 0.0615385) x 0.75.
     COMPUTE EN-X(WS-ROW) = WS-BX + 2.5
     COMPUTE EN-Y(WS-ROW) = WS-GY - 1
     COMPUTE EN-Z(WS-ROW) = WS-BZ + 4.5
     COMPUTE WS-MAXY = EN-Y(WS-ROW) + 0.5625
     MOVE 0 TO PL-RIDE-WLEVEL
     CALL "RIDE-STATUS" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     MOVE "CC-0160 ride 44-8 3.3 step 1: a boat whose top is below the sources' surface is under water (1), the water level its top" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     IF FUNCTION ABS(PL-RIDE-WLEVEL - WS-MAXY) > 0.000001
         ADD 100 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-STATUS TO PL-RIDE-STATUS
     MOVE 1 TO PL-RIDE-VX
     MOVE 0 TO PL-RIDE-VY
     MOVE -2 TO PL-RIDE-VZ
     MOVE 10 TO PL-RIDE-DROT
     CALL "RIDE-FLOAT" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     MOVE "CC-0160 ride 44-8 3.4: under water the drag is 0.45 (vx 1 to 0.45, vz -2 to -0.9, deltaRotation 10 to 4.5)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(PL-RIDE-VX - 0.45) < 0.000001 AND FUNCTION ABS(PL-RIDE-VZ + 0.9) < 0.000001
             AND FUNCTION ABS(PL-RIDE-DROT - 4.5) < 0.000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "CC-0160 ride 44-8 3.4: under water vy is (0 - 0.04 + 0.01 x 0.0615385) x 0.75 = -0.0295385 (x 1E7)" TO TL-CASE
     MOVE -295385 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-RIDE-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   3.3 step 1, under flowing water: the boat on the trench's floor: the flowing cell's 7 / 9 is above its top + 0.001. floatBoat (3.4): drag
*>   0.9, the gravity term -0.0007, no buoyancy.
     COMPUTE EN-X(WS-ROW) = WS-BX + 2.5
     COMPUTE EN-Y(WS-ROW) = WS-GY - 1
     COMPUTE EN-Z(WS-ROW) = WS-BZ + 11.5
     COMPUTE WS-MAXY = EN-Y(WS-ROW) + 0.5625
     MOVE 0 TO PL-RIDE-WLEVEL
     CALL "RIDE-STATUS" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     MOVE "CC-0160 ride 44-8 3.3 step 1: a boat whose top is below a flowing cell's surface is under flowing water (2), the water level its top" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     IF FUNCTION ABS(PL-RIDE-WLEVEL - WS-MAXY) > 0.000001
         ADD 100 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-STATUS TO PL-RIDE-STATUS
     MOVE 1 TO PL-RIDE-VX
     MOVE 0 TO PL-RIDE-VY
     MOVE -2 TO PL-RIDE-VZ
     MOVE 10 TO PL-RIDE-DROT
     CALL "RIDE-FLOAT" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     MOVE "CC-0160 ride 44-8 3.4: under flowing water the drag is 0.9 and vy only gains -0.0007 (vx 0.9, vz -1.8, deltaRotation 9, vy x 1E7 = -7000)" TO TL-CASE
     MOVE -7000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-RIDE-VY * 10000000
     IF FUNCTION ABS(PL-RIDE-VX - 0.9) > 0.000001 OR FUNCTION ABS(PL-RIDE-VZ + 1.8) > 0.000001
             OR FUNCTION ABS(PL-RIDE-DROT - 9) > 0.000001
         ADD 1000000 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   3.4 step 1, the re-entry from the air: the boat's origin 0.5 above the pool's floor (in water, 3.3 step 2), the status of the tick before in
*>   air, lastYd -0.3. getWaterLevelAbove (3.3): y from floor(maxY) = ground to ceil(maxY + 0.3) - 1 = ground; no water there, so f = 0 and the
*>   level is ground + 0. y' = ground - 0.5625 + 0.101; the box there is free: the boat is put there, vy and lastYd 0, vx and vz untouched (no
*>   drag on a re-entry tick), the status in water.
     COMPUTE EN-X(WS-ROW) = WS-BX + 2.5
     COMPUTE EN-Y(WS-ROW) = WS-GY - 0.5
     COMPUTE EN-Z(WS-ROW) = WS-BZ + 4.5
     CALL "RIDE-STATUS" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     MOVE "CC-0160 ride 44-8 3.3 step 2: a boat whose bottom is below the sources' surface and whose top is above it is in water (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-STATUS TO PL-RIDE-STATUS
     MOVE 4 TO WS-STATUS
     MOVE 1 TO PL-RIDE-VX
     MOVE -0.3 TO PL-RIDE-VY PL-RIDE-LASTYD
     MOVE -2 TO PL-RIDE-VZ
     CALL "RIDE-FLOAT" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     COMPUTE WS-WANT = WS-GY - 0.5625 + 0.101
     MOVE "CC-0160 ride 44-8 3.4 step 1: on the re-entry from the air the boat is put at the water level above - 0.5625 + 0.101 (y - ground x 1E6)" TO TL-CASE
     MOVE -461500 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (EN-Y(WS-ROW) - WS-GY) * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "CC-0160 ride 44-8 3.4 step 1: the re-entry sets vy and lastYd to 0, leaves vx and vz (no drag), and the status is in water" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-RIDE-VY = 0 AND PL-RIDE-LASTYD = 0 AND PL-RIDE-VX = 1 AND PL-RIDE-VZ = -2 AND PL-RIDE-STATUS = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   3.3 steps 3: the ground friction is the average friction of the blocks under the boat: ice 0.98 (59 section 14 table), any other block 0.6.
     COMPUTE EN-X(WS-ROW) = WS-BX - 8.5
     MOVE WS-GY TO EN-Y(WS-ROW)
     COMPUTE EN-Z(WS-ROW) = WS-BZ + 1.5
     MOVE 0 TO PL-RIDE-FRICTION
     CALL "RIDE-STATUS" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     MOVE "CC-0160 ride 44-8 3.3 step 3: a boat on nine blocks of ice is on land (3) with the friction 0.98 (status x 1E6 + friction x 1E5)" TO TL-CASE
     MOVE 3098000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-STATUS * 1000000 + PL-RIDE-FRICTION * 100000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   floatBoat on land (3.4): the drag is the land friction, and the field is halved afterwards while a player steers.
     MOVE WS-STATUS TO PL-RIDE-STATUS
     MOVE 1 TO PL-RIDE-VX
     MOVE 0 TO PL-RIDE-VY PL-RIDE-VZ
     CALL "RIDE-FLOAT" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     MOVE "CC-0160 ride 44-8 3.4: on ice the drag is 0.98 (vx 1 to 0.98), vy gains -0.04, the land friction field is halved to 0.49" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(PL-RIDE-VX - 0.98) < 0.000001 AND FUNCTION ABS(PL-RIDE-VY + 0.04) < 0.000001
             AND FUNCTION ABS(PL-RIDE-FRICTION - 0.49) < 0.000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE EN-X(WS-ROW) = WS-BX - 7.5
     CALL "RIDE-STATUS" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
     MOVE "CC-0160 ride 44-8 3.3 step 3: over six blocks of ice and three of grass the friction is (6 x 0.98 + 3 x 0.6) / 9 = 0.853333 (x 1E6)" TO TL-CASE
     MOVE 853333 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-RIDE-FRICTION * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The move (3.2 step 6d): a boat 0.3 above the ice that falls 0.5 ends on the ice, on the ground, its vertical speed 0.
     COMPUTE EN-X(WS-ROW) = WS-BX - 8.5
     COMPUTE EN-Y(WS-ROW) = WS-GY + 0.3
     MOVE 0 TO PL-RIDE-VX PL-RIDE-VZ
     MOVE -0.5 TO PL-RIDE-VY
     CALL "RIDE-MOVE" USING CLIENT-STATE MW-WORLD WS-ROW
     MOVE "CC-0160 ride 44-8 3.2 step 6d: a boat 0.3 over the ice falling 0.5 ends on the ice (to 0.0001), on the ground, vy 0" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF EN-Y(WS-ROW) >= WS-GY AND EN-Y(WS-ROW) - WS-GY < 0.0001 AND PL-RIDE-GROUND = 1 AND PL-RIDE-VY = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   controlBoat (3.5). Left alone: deltaRotation -1, f = 0.005, the yaw -1: velocity += (sin(1 degree) x 0.005, 0, cos(1 degree) x 0.005); the
*>   right paddle only. Down alone: f = -0.005 along the yaw 0: vz -0.005; no paddle.
     MOVE 0 TO EN-YAW(WS-ROW)
     MOVE 0 TO PL-RIDE-VX PL-RIDE-VY PL-RIDE-VZ PL-RIDE-DROT PL-RIDE-RIGHT PL-RIDE-UP PL-RIDE-DOWN
     MOVE 1 TO PL-RIDE-LEFT
     CALL "RIDE-CONTROL" USING CLIENT-STATE WS-ROW
     MOVE "CC-0160 ride 44-8 3.5: left alone turns the boat by -1 and nudges it forward by 0.005 along the new yaw (vx x 1E9 = 87262)" TO TL-CASE
     MOVE 87262 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-RIDE-VX * 1000000000
     IF PL-RIDE-DROT NOT = -1 OR FUNCTION ABS(EN-YAW(WS-ROW) + 1) > 0.00001 OR FUNCTION ABS(PL-RIDE-VZ - 0.004999238) > 0.000000001
         ADD 1000000000 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "CC-0160 ride 44-8 3.5 step 6: left alone works the right paddle only (left x 10 + right)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-RIDE-PADDLE-L * 10 + PL-RIDE-PADDLE-R
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO EN-YAW(WS-ROW)
     MOVE 0 TO PL-RIDE-VX PL-RIDE-VY PL-RIDE-VZ PL-RIDE-DROT PL-RIDE-LEFT PL-RIDE-RIGHT PL-RIDE-UP
     MOVE 1 TO PL-RIDE-DOWN
     CALL "RIDE-CONTROL" USING CLIENT-STATE WS-ROW
     MOVE "CC-0160 ride 44-8 3.5: down alone gives f = -0.005 along the yaw 0 (vz x 1E6 = -5000), no turn, no paddle" TO TL-CASE
     MOVE -5000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-RIDE-VZ * 1000000
     IF PL-RIDE-VX NOT = 0 OR PL-RIDE-DROT NOT = 0 OR PL-RIDE-PADDLE-L NOT = 0 OR PL-RIDE-PADDLE-R NOT = 0
         ADD 1000000 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-RIDE-DOWN PL-RIDE-VX PL-RIDE-VY PL-RIDE-VZ

*>   The rider's clamp (3.6 step 3; onPassengerTurned, in the frame of the turn): 150 degrees left of the boat becomes 105.
     MOVE 30 TO EN-YAW(WS-ROW)
     MOVE -120 TO PL-YAW
     CALL "RIDE-TURNED" USING CLIENT-STATE
     MOVE "CC-0160 ride 44-8 3.6 step 3: a rider turned 150 degrees left of the boat (yaw 30) is held at 105 left of it (yaw -75)" TO TL-CASE
     MOVE -75000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The packets (16.3): the sprint command goes out after Move Vehicle only when the state differs from the one last reported; here the server
*>   was last told "sprinting" and a rider does not sprint: Paddle Boat 0x23, Move Player Rot 0x20, Move Vehicle 0x22, Player Command 0x2A; the
*>   tick after, the first three only.
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE 0 TO PL-SPRINTING
     MOVE 1 TO PL-SENT-SPRINT
     CALL "RIDE-SEND" USING CLIENT-STATE WS-CONN
     CALL "TEST-SENT-IDS" USING CLIENT-STATE WS-CONN WS-IDS
     MOVE "T" TO TL-MODE
     MOVE "CC-0160 ride 44-8 16.3: with the sprint state last reported differing, the tick sends Paddle Boat, Move Player Rot, Move Vehicle, Player Command" TO TL-CASE
     MOVE "23 20 22 2a" TO TL-EXPECTED
     MOVE FUNCTION TRIM(WS-IDS) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE "CC-0160 ride 44-8 16.3 packet 5: the state becomes the state last reported (not sprinting)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SENT-SPRINT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     CALL "RIDE-SEND" USING CLIENT-STATE WS-CONN
     CALL "TEST-SENT-IDS" USING CLIENT-STATE WS-CONN WS-IDS
     MOVE "T" TO TL-MODE
     MOVE "CC-0160 ride 44-8 16.3: the tick after sends no Player Command" TO TL-CASE
     MOVE "23 20 22" TO TL-EXPECTED
     MOVE FUNCTION TRIM(WS-IDS) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE

*>   Clientbound Move Vehicle (16.5 step 1): a passenger that does not steer ignores it: the boat stays, nothing is sent.
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     CALL "PB-INIT" USING VB-BUFFER WS-CAPACITY
     COMPUTE WS-VX = EN-X(WS-ROW) + 3
     MOVE EN-Y(WS-ROW) TO WS-VY
     MOVE EN-Z(WS-ROW) TO WS-VZ
     CALL "PB-PUT-DOUBLE" USING VB-BUFFER WS-VX
     CALL "PB-PUT-DOUBLE" USING VB-BUFFER WS-VY
     CALL "PB-PUT-DOUBLE" USING VB-BUFFER WS-VZ
     CALL "PB-PUT-FLOAT" USING VB-BUFFER WS-VYAW
     CALL "PB-PUT-FLOAT" USING VB-BUFFER WS-VPITCH
     MOVE 0 TO VB-POS
     MOVE EN-X(WS-ROW) TO WS-PX
     MOVE 2 TO PL-RIDE-MODE
     CALL "RIDE-VEHICLE-READ" USING CLIENT-STATE VB-BUFFER
     CALL "TEST-SENT-IDS" USING CLIENT-STATE WS-CONN WS-IDS
     MOVE "CC-0160 ride 44-8 16.5 step 1: a passenger that does not steer ignores Move Vehicle (the boat stays, no reply)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF EN-X(WS-ROW) = WS-PX AND WS-IDS = SPACES
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The player who steers (16.5 steps 2 and 3): the boat is snapped there and a Move Vehicle answers.
     MOVE 1 TO PL-RIDE-MODE
     MOVE 0 TO VB-POS
     CALL "RIDE-VEHICLE-READ" USING CLIENT-STATE VB-BUFFER
     CALL "TEST-SENT-IDS" USING CLIENT-STATE WS-CONN WS-IDS
     MOVE "CC-0160 ride 44-8 16.5 steps 2, 3: the player who steers has the boat snapped to the packet's place and answers with Move Vehicle" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF EN-X(WS-ROW) = WS-VX AND FUNCTION TRIM(WS-IDS) = "22"
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN

*>   Move Entity Rot for the boat (15.2, 16.6): for the player who steers, Move Entity packets for the boat move and turn nothing; for a passenger
*>   who does not steer the boat turns to the packet's yaw through its interpolation (3 steps, 16.6).
     MOVE 0 TO EN-YAW(WS-ROW)
     CALL "PB-RESET" USING VB-BUFFER
     CALL "PB-PUT-VARINT" USING VB-BUFFER WS-BOAT-ID
     CALL "PB-PUT-BOOL" USING VB-BUFFER WS-ZERO
     CALL "PB-PUT-ANGLE" USING VB-BUFFER WS-A90
     CALL "PB-PUT-ANGLE" USING VB-BUFFER WS-VPITCH
     MOVE 0 TO VB-POS
     MOVE 57 TO WS-PACKET
     CALL "ENTITY-PACKET" USING CLIENT-STATE VB-BUFFER WS-PACKET
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 5
         CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE "CC-0160 ride 44-8 15.2, 16.6: a Move Entity Rot (yaw 90) for the boat I steer does not turn it (yaw x 1000 after 5 ticks)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = EN-YAW(WS-ROW) * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 2 TO PL-RIDE-MODE
     MOVE 0 TO VB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE VB-BUFFER WS-PACKET
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 5
         CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE "CC-0160 ride 44-8 15.2, 16.6: the same packet for a boat I do not steer turns it to yaw 90 (yaw x 1000 after 5 ticks)" TO TL-CASE
     MOVE 90000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = EN-YAW(WS-ROW) * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO PL-RIDE-MODE

*>   A vehicle that is no boat (riding.cob header; CLSTATE PL-RIDE-MODE 0): riding the pig is no boat ride and the ride tick leaves the player.
     MOVE EN-ID(WS-PIG) TO PL-VEHICLE
     MOVE 1 TO PL-RIDE-SEAT
     CALL "RIDE-START" USING CLIENT-STATE
     MOVE 5 TO PL-X
     MOVE 6 TO PL-Y
     MOVE 7 TO PL-Z
     CALL "RIDE-TICK" USING CLIENT-STATE
     MOVE "CC-0160 ride: a passenger of a pig has no boat ride (mode 0) and the ride tick does not seat the player" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-RIDE-MODE = 0 AND PL-X = 5 AND PL-Y = 6 AND PL-Z = 7
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.
 END PROGRAM TEST-CC0160-RIDE-COVER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-RIGHT.
*> USING CLIENT-STATE: a press and a release of the right mouse button, one frame of 1 ms each.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CCSHIM.
 01 WS-EVENT.
    05 WS-KIND             BINARY-LONG.
    05 WS-A                BINARY-LONG.
    05 WS-B                BINARY-LONG.
    05 WS-C                BINARY-LONG.
    05 WS-X                FLOAT-SHORT.
    05 WS-Y                FLOAT-SHORT.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-MS                  BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     INITIALIZE WS-EVENT
     MOVE CC-EV-BUTTON-DOWN TO WS-KIND
     MOVE CC-BUTTON-RIGHT TO WS-A
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     MOVE CC-EV-BUTTON-UP TO WS-KIND
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     GOBACK.
 END PROGRAM TEST-RIGHT.
 COPY CLTEST.
