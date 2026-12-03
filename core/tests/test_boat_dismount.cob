*> Implementation test of the boat's dismount location (docs/protocol/44-residual-mob-questions-8 sections 16.4 and 16.10; CC-0131): the escape vector of
*> 16.10.1 for the yaws of its table, the candidates of 16.10.2 (the floor of the cell at the top of the boat's box, then of the cell below), the water test of
*> the lower cell, the poses of 16.10.5 and the fallback of 16.10.6; and the packets of a ride that ends by the shift key: Set Passengers, then Player Position.
*> The boat stands on a grass floor at FY (its origin at FY + 1): the upper cell is at FY + 1, the lower cell is the floor's.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-BOAT-DISMOUNT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY CONTENT.
 COPY PROTO.
 01 WS-P1                  BINARY-LONG.
 01 WS-CONN                BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 128.
 01 WS-DIM                 BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-ROW                 BINARY-LONG.
 01 WS-USED                BINARY-LONG.
 01 WS-FX                  BINARY-LONG.
 01 WS-FZ                  BINARY-LONG.
 01 WS-FY                  BINARY-LONG.
 01 WS-SIZE                BINARY-LONG VALUE 48.
 01 WS-FKIND               BINARY-LONG VALUE 2.
 01 WS-I                   BINARY-LONG.
 01 WS-BX                  FLOAT-LONG.
 01 WS-BY                  FLOAT-LONG.
 01 WS-BZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-LONG VALUE 0.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-WATER               BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-GRASS               BINARY-LONG.
 01 WS-SLAB                BINARY-LONG.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-H                   FLOAT-LONG.
 01 WS-VALID               BINARY-LONG.
 01 WS-INPUT-ID            BINARY-LONG VALUE 43.
 01 WS-SHIFT               BINARY-LONG VALUE 32.
 01 WS-MOVE-ID             BINARY-LONG VALUE 30.
 01 WS-GROUND              BINARY-LONG VALUE 1.
 01 WS-NO-YAW              FLOAT-SHORT VALUE 0.
 01 WS-NO-PITCH            FLOAT-SHORT VALUE 0.
 01 WS-TEXT                PIC X(1024).
 01 WS-CASE                PIC X(240).
 01 WS-EX                  PIC -(5)9.9(4).
 01 WS-EY                  PIC -(5)9.9(4).
 01 WS-EZ                  PIC -(5)9.9(4).
 PROCEDURE DIVISION.
     CALL "MS-TEST-OPEN" USING WS-P1
     MOVE PL-DIM(WS-P1) TO WS-DIM
     COMPUTE WS-FX = FUNCTION INTEGER(PL-X(WS-P1)) - 20
     COMPUTE WS-FZ = FUNCTION INTEGER(PL-Z(WS-P1)) - 20
     COMPUTE WS-FY = FUNCTION INTEGER(PL-Y(WS-P1)) - 1
     CALL "MS-TEST-FLOOR" USING WS-DIM WS-FX WS-FZ WS-SIZE WS-FY WS-FKIND
     MOVE 0 TO WS-CONN
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CORE-MAX-CONNS
         IF CN-PLAYER(WS-I) = WS-P1
             MOVE WS-I TO WS-CONN
         END-IF
     END-PERFORM
     MOVE "minecraft:water" TO WS-KEY
     CALL "MS-TEST-STATE" USING WS-KEY WS-WATER
     MOVE "minecraft:stone" TO WS-KEY
     CALL "MS-TEST-STATE" USING WS-KEY WS-STONE
     MOVE "minecraft:grass_block" TO WS-KEY
     CALL "MS-TEST-STATE" USING WS-KEY WS-GRASS
     MOVE "minecraft:oak_slab" TO WS-KEY
     CALL "MS-TEST-STATE" USING WS-KEY WS-SLAB
     MOVE 0 TO PL-MODE(WS-P1) PL-SNEAKING(WS-P1)
     MOVE "T" TO TL-MODE
*>   The boat in the middle of the floor; the relative places below are from its origin.
     COMPUTE WS-BX = WS-FX + 20.5
     COMPUTE WS-BY = WS-FY + 1
     COMPUTE WS-BZ = WS-FZ + 20.5
     MOVE "minecraft:oak_boat" TO WS-KEY
     CALL "BOAT-SPAWN" USING WS-DIM WS-BX WS-BY WS-BZ WS-YAW WS-KEY WS-ROW

*>   The floor height (16.10.3).
     COMPUTE WS-CX = WS-FX + 19
     COMPUTE WS-CY = WS-FY + 1
     COMPUTE WS-CZ = WS-FZ + 20
     CALL "BOAT-FLOOR-HEIGHT" USING WS-DIM WS-CX WS-CY WS-CZ WS-H WS-VALID
     MOVE "test boat dismount 16.10.3 an empty cell over a full block has the floor height 0, valid" TO WS-CASE
     MOVE "0.0000 1" TO TL-EXPECTED
     PERFORM SHOW-FLOOR
     CALL "BOAT-FLOOR-HEIGHT" USING WS-DIM WS-CX WS-FY WS-CZ WS-H WS-VALID
     MOVE "test boat dismount 16.10.3 a full block has the floor height 1, not valid" TO WS-CASE
     MOVE "1.0000 0" TO TL-EXPECTED
     PERFORM SHOW-FLOOR
     COMPUTE WS-CY = WS-FY + 2
     CALL "BOAT-FLOOR-HEIGHT" USING WS-DIM WS-CX WS-CY WS-CZ WS-H WS-VALID
     MOVE "test boat dismount 16.10.3 an empty cell over an empty cell has no floor" TO WS-CASE
     MOVE "0.0000 0" TO TL-EXPECTED
     PERFORM SHOW-FLOOR
     COMPUTE WS-CY = WS-FY + 1
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-SLAB
     CALL "BOAT-FLOOR-HEIGHT" USING WS-DIM WS-CX WS-CY WS-CZ WS-H WS-VALID
     MOVE "test boat dismount 16.10.3 a bottom slab has the floor height 0.5, valid" TO WS-CASE
     MOVE "0.5000 1" TO TL-EXPECTED
     PERFORM SHOW-FLOOR
     COMPUTE WS-CY = WS-FY + 2
     CALL "BOAT-FLOOR-HEIGHT" USING WS-DIM WS-CX WS-CY WS-CZ WS-H WS-VALID
     MOVE "test boat dismount 16.10.3 an empty cell over a bottom slab has no floor" TO WS-CASE
     MOVE "0.0000 0" TO TL-EXPECTED
     PERFORM SHOW-FLOOR

*>   The slab in the upper cell, the player looks west (yaw 90): the point is on the slab.
     MOVE 90 TO PL-YAW(WS-P1)
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.2 a bottom slab in the upper cell: the point 1.2723 west, 0.5 above the cell's floor" TO WS-CASE
     MOVE "-1.2723 0.5000 0.0000" TO TL-EXPECTED
     PERFORM SHOW-POINT
     COMPUTE WS-CY = WS-FY + 1
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-NONE

*>   Free ground: the escape vector of the table of 16.10.1.
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.1 yaw 90: 1.2723 toward -x, on the floor" TO WS-CASE
     MOVE "-1.2723 0.0000 0.0000" TO TL-EXPECTED
     PERFORM SHOW-POINT
     MOVE 0 TO PL-YAW(WS-P1)
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.1 yaw 0: 1.2723 toward +z" TO WS-CASE
     MOVE "0.0000 0.0000 1.2723" TO TL-EXPECTED
     PERFORM SHOW-POINT
     MOVE 180 TO PL-YAW(WS-P1)
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.1 yaw 180: 1.2723 toward -z" TO WS-CASE
     MOVE "0.0000 0.0000 -1.2723" TO TL-EXPECTED
     PERFORM SHOW-POINT
     MOVE 270 TO PL-YAW(WS-P1)
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.1 yaw 270: 1.2723 toward +x" TO WS-CASE
     MOVE "1.2723 0.0000 0.0000" TO TL-EXPECTED
     PERFORM SHOW-POINT
     MOVE 45 TO PL-YAW(WS-P1)
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.1 yaw 45: both components reach 1.2723" TO WS-CASE
     MOVE "-1.2723 0.0000 1.2723" TO TL-EXPECTED
     PERFORM SHOW-POINT
     MOVE 30 TO PL-YAW(WS-P1)
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.1 yaw 30: (-0.7345, +1.2723)" TO WS-CASE
     MOVE "-0.7345 0.0000 1.2723" TO TL-EXPECTED
     PERFORM SHOW-POINT

*>   Headroom of one block over the point (a block two above the floor): only the swimming box fits, the point is the same (V36).
     MOVE 90 TO PL-YAW(WS-P1)
     COMPUTE WS-CY = WS-FY + 2
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STONE
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.2 headroom 1.0: the swimming box fits at the point" TO WS-CASE
     MOVE "-1.2723 0.0000 0.0000" TO TL-EXPECTED
     PERFORM SHOW-POINT
*>   A block in the upper cell too: no candidate fits, the top of the boat's box.
     COMPUTE WS-CY = WS-FY + 1
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STONE
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.2 a full block in the upper cell: the base vehicle location" TO WS-CASE
     MOVE "0.0000 0.5625 0.0000" TO TL-EXPECTED
     PERFORM SHOW-POINT
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-NONE
     COMPUTE WS-CY = WS-FY + 2
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-NONE
*>   Water in the lower cell: the base vehicle location (V34).
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-FY WS-CZ WS-WATER
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "test boat dismount 16.10.2 water in the lower cell: the base vehicle location" TO WS-CASE
     MOVE "0.0000 0.5625 0.0000" TO TL-EXPECTED
     PERFORM SHOW-POINT
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-FY WS-CZ WS-GRASS

*>   The ride that ends by the shift key: Set Passengers (109), then Player Position (73) to the point; the teleport is awaited.
     MOVE WS-BX TO PL-X(WS-P1)
     COMPUTE PL-Y(WS-P1) = WS-FY + 1
     COMPUTE PL-Z(WS-P1) = WS-BZ - 2
     MOVE 0 TO PL-YAW(WS-P1)
     CALL "BOAT-USE" USING WS-P1 WS-ROW WS-USED
     CALL "TEST-DRAIN-IDS" USING WS-CONN WS-TEXT
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-INPUT-ID
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-SHIFT
     CALL "TEST-FEED-BUFFER" USING WS-CONN PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     CALL "TEST-DRAIN-IDS" USING WS-CONN WS-TEXT
     MOVE "test boat dismount 16.4 the shift key ends the ride: Set Passengers, then Player Position" TO TL-CASE
     MOVE "109 73" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE PL-X(WS-P1) TO WS-X
     MOVE PL-Y(WS-P1) TO WS-Y
     MOVE PL-Z(WS-P1) TO WS-Z
     MOVE "test boat dismount 16.4 the player is at the dismount location: 1.2723 the way it looks (yaw 0), on the floor" TO WS-CASE
     MOVE "0.0000 0.0000 1.2723" TO TL-EXPECTED
     PERFORM SHOW-POINT
*>   A player who stands on a boat is a collider of the boat's move (59 section 8.5.2, the vehicle rule: a pushable entity that is not its
*>   passenger): the boat does not rise into the player; beside the boat the player does not hold it.
     MOVE EN-X(WS-ROW) TO PL-X(WS-P1)
     COMPUTE PL-Y(WS-P1) = EN-Y(WS-ROW) + 0.5625
     MOVE EN-Z(WS-ROW) TO PL-Z(WS-P1)
     MOVE EN-Y(WS-ROW) TO WS-Y
     MOVE 0 TO EN-VX(WS-ROW) EN-VZ(WS-ROW)
     MOVE 0.05 TO EN-VY(WS-ROW)
     CALL "BOAT-MOVE" USING WS-ROW
     MOVE "test boat dismount 59 8.5.2 a boat with a player standing on it does not rise (the rise in 1.0E-7 plus the speed left in 1.0E-4)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (EN-Y(WS-ROW) - WS-Y) * 10000000 + EN-VY(WS-ROW) * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE PL-X(WS-P1) = EN-X(WS-ROW) + 3
     MOVE EN-Y(WS-ROW) TO WS-Y
     MOVE 0.05 TO EN-VY(WS-ROW)
     CALL "BOAT-MOVE" USING WS-ROW
     MOVE "test boat dismount 59 8.5.2 the same boat with the player 3 blocks beside it rises by its speed (the rise in 1.0E-7 plus the speed left in 1.0E-4)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 500500 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (EN-Y(WS-ROW) - WS-Y) * 10000000 + EN-VY(WS-ROW) * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE "test boat dismount 16.4 the ride is over and the teleport is awaited" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EN-RIDER(WS-ROW) * 100 + EN-VEHICLE(PL-ENTITY-ROW(WS-P1)) * 10 + CN-TELEPORT-ACKED(WS-CONN)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A position whose box enters a boat that the last accepted box did not meet is "something new" (59 section 8.5.3,
*>   isEntityCollidingWithAnythingNew): the core answers with a teleport and keeps the old position. A player already in the boat's box moves within it.
     CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
     COMPUTE PL-X(WS-P1) = EN-X(WS-ROW) + 1.0375
     COMPUTE PL-Y(WS-P1) = WS-FY + 1
     MOVE EN-Z(WS-ROW) TO PL-Z(WS-P1)
     MOVE 1 TO PL-ON-GROUND(WS-P1)
     COMPUTE WS-X = EN-X(WS-ROW) + 0.9
     COMPUTE WS-Y = WS-FY + 1
     MOVE EN-Z(WS-ROW) TO WS-Z
     CALL "TEST-MOVE" USING WS-CONN WS-MOVE-ID WS-X WS-Y WS-Z WS-NO-YAW WS-NO-PITCH WS-GROUND
     MOVE "test boat dismount 59 8.5.3 a position inside a boat's box from outside it is refused (x from the boat in 1.0E-4, times 10, plus the teleport confirmed flag)" TO TL-CASE
     MOVE 103750 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (PL-X(WS-P1) - EN-X(WS-ROW)) * 100000 + CN-TELEPORT-ACKED(WS-CONN)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF CN-TELEPORT-ACKED(WS-CONN) = 0
         CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
     END-IF
     COMPUTE PL-X(WS-P1) = EN-X(WS-ROW) + 0.9
     COMPUTE WS-X = EN-X(WS-ROW) + 0.85
     CALL "TEST-MOVE" USING WS-CONN WS-MOVE-ID WS-X WS-Y WS-Z WS-NO-YAW WS-NO-PITCH WS-GROUND
     MOVE "test boat dismount 59 8.5.3 a player whose box is in the boat's box already moves within it (the same number)" TO TL-CASE
     MOVE 85001 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (PL-X(WS-P1) - EN-X(WS-ROW)) * 100000 + CN-TELEPORT-ACKED(WS-CONN)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-FLOOR.
     COMPUTE WS-EX ROUNDED = WS-H
     MOVE WS-CASE TO TL-CASE
     MOVE SPACES TO TL-OBSERVED
     IF WS-VALID = 1
         STRING FUNCTION TRIM(WS-EX) " 1" DELIMITED BY SIZE INTO TL-OBSERVED
     ELSE
         STRING FUNCTION TRIM(WS-EX) " 0" DELIMITED BY SIZE INTO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 SHOW-POINT.
*>   The point from the boat's origin (x, z) and from the floor of the upper cell (y), to four places.
     COMPUTE WS-EX ROUNDED = WS-X - WS-BX
     COMPUTE WS-EY ROUNDED = WS-Y - WS-BY
     COMPUTE WS-EZ ROUNDED = WS-Z - WS-BZ
     MOVE WS-CASE TO TL-CASE
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-EX) " " FUNCTION TRIM(WS-EY) " " FUNCTION TRIM(WS-EZ) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-BOAT-DISMOUNT.
 COPY CORETEST.
 COPY MOBSPTEST.
