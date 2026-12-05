*> Implementation test of the boat rules of the core that no core test ran (core/src/boat-dismount.cob; CC-0160): the lower cell as the dismount
*> candidate (docs/protocol/44-residual-mob-questions-8 section 16.10.2 step 4), a boat as the ground under a player's feet (59 section 8.5.4) and
*> the "collides with something new" test of a spectator (53 section 10.3 rule 7: not for a player without physics).
*> The boat stands on a grass floor at FY (its origin at FY + 1): the upper cell is at FY + 1, the lower cell is the floor's.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-CC0160-BOAT-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY CONTENT.
 01 WS-P1                  BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-ROW                 BINARY-LONG.
 01 WS-FX                  BINARY-LONG.
 01 WS-FZ                  BINARY-LONG.
 01 WS-FY                  BINARY-LONG.
 01 WS-SIZE                BINARY-LONG VALUE 48.
 01 WS-FKIND               BINARY-LONG VALUE 2.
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
 01 WS-STONE               BINARY-LONG.
 01 WS-GRASS               BINARY-LONG.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-RESULT              BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-NEW.
    05 WS-N                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OLD.
    05 WS-O                FLOAT-LONG OCCURS 6 TIMES.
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
     MOVE "minecraft:stone" TO WS-KEY
     CALL "MS-TEST-STATE" USING WS-KEY WS-STONE
     MOVE "minecraft:grass_block" TO WS-KEY
     CALL "MS-TEST-STATE" USING WS-KEY WS-GRASS
     MOVE 0 TO PL-MODE(WS-P1) PL-SNEAKING(WS-P1)
     MOVE "T" TO TL-MODE
     COMPUTE WS-BX = WS-FX + 20.5
     COMPUTE WS-BY = WS-FY + 1
     COMPUTE WS-BZ = WS-FZ + 20.5
     MOVE "minecraft:oak_boat" TO WS-KEY
     CALL "BOAT-SPAWN" USING WS-DIM WS-BX WS-BY WS-BZ WS-YAW WS-KEY WS-ROW

*>   16.10.2 step 4: the floor block under the point is gone and a stone lies below the hole. The upper cell (air over air) gives no candidate; the
*>   lower cell (air over a full block, floor height 0) gives the point at its floor: one block below the upper cell's floor.
*>   The player's box at the point is 0.6 wide (x 18.9277 to 19.5277 of the floor): the hole is the two floor cells it stands over.
     COMPUTE WS-CZ = WS-FZ + 20
     COMPUTE WS-CY = WS-FY - 1
     COMPUTE WS-CX = WS-FX + 18
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-FY WS-CZ WS-NONE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STONE
     COMPUTE WS-CX = WS-FX + 19
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-FY WS-CZ WS-NONE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STONE
     MOVE 90 TO PL-YAW(WS-P1)
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "CC-0160 boat 44-8 16.10.2 step 4: a hole one deep under the point: the lower cell's floor, 1.2723 west and 1 below the upper cell's floor" TO WS-CASE
     MOVE "-1.2723 -1.0000 0.0000" TO TL-EXPECTED
     PERFORM SHOW-POINT
*>   16.10.2 steps 6 and 7: with the floor back in the cell beside the point's cell every pose's box meets that block: the base vehicle location.
     COMPUTE WS-CX = WS-FX + 18
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-FY WS-CZ WS-GRASS
     CALL "BOAT-DISMOUNT-POINT" USING WS-ROW WS-P1 WS-X WS-Y WS-Z
     MOVE "CC-0160 boat 44-8 16.10.2 steps 6, 7: the hole one cell wide: every pose's box meets the floor beside it: the top of the boat's box" TO WS-CASE
     MOVE "0.0000 0.5625 0.0000" TO TL-EXPECTED
     PERFORM SHOW-POINT
     COMPUTE WS-CX = WS-FX + 19
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-FY WS-CZ WS-GRASS

*>   59 section 8.5.4: a boat under the feet is ground as a block is. A player at the top of the boat's box, over no block within 0.01, is
*>   supported; at the same height 3 blocks beside the boat it is not.
     MOVE "N" TO TL-MODE
     MOVE EN-X(WS-ROW) TO WS-X
     COMPUTE WS-Y = EN-Y(WS-ROW) + 0.5625
     MOVE EN-Z(WS-ROW) TO WS-Z
     CALL "MOVE-SUPPORTED" USING WS-DIM WS-X WS-Y WS-Z WS-RESULT
     MOVE "CC-0160 boat 59 8.5.4: a player whose feet are at the top of a boat's box is supported" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-RESULT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-X = EN-X(WS-ROW) + 3
     CALL "MOVE-SUPPORTED" USING WS-DIM WS-X WS-Y WS-Z WS-RESULT
     MOVE "CC-0160 boat 59 8.5.4: at the same height 3 blocks beside the boat (0.5625 over the floor) the player is not supported" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-RESULT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   53 section 10.3 rule 7 and 59 section 8.5.3: a claimed box that enters a boat which the old box did not meet is "something new" for a
*>   player with physics; a spectator (no physics) is not tested.
     COMPUTE WS-N(1) = EN-X(WS-ROW) + 0.6
     MOVE EN-Y(WS-ROW) TO WS-N(2)
     COMPUTE WS-N(3) = EN-Z(WS-ROW) - 0.3
     COMPUTE WS-N(4) = EN-X(WS-ROW) + 1.2
     COMPUTE WS-N(5) = EN-Y(WS-ROW) + 1.8
     COMPUTE WS-N(6) = EN-Z(WS-ROW) + 0.3
     MOVE WS-NEW TO WS-OLD
     COMPUTE WS-O(1) = EN-X(WS-ROW) + 0.7375
     COMPUTE WS-O(4) = EN-X(WS-ROW) + 1.3375
     MOVE 0 TO PL-MODE(WS-P1)
     MOVE 0 TO WS-HIT
     CALL "BOAT-COLLIDES-NEW" USING WS-P1 WS-NEW WS-OLD WS-HIT
     MOVE "CC-0160 boat 59 8.5.3: a survival player's claimed box 0.0875 inside a boat's box, the old box 0.05 beside it, meets something new" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-HIT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 3 TO PL-MODE(WS-P1)
     MOVE 0 TO WS-HIT
     CALL "BOAT-COLLIDES-NEW" USING WS-P1 WS-NEW WS-OLD WS-HIT
     MOVE "CC-0160 boat 53 10.3 rule 7: the same boxes of a spectator meet nothing new" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-HIT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-POINT.
*>   The point from the boat's origin (x, z) and from the floor of the upper cell (y), to four places.
     COMPUTE WS-EX ROUNDED = WS-X - WS-BX
     COMPUTE WS-EY ROUNDED = WS-Y - WS-BY
     COMPUTE WS-EZ ROUNDED = WS-Z - WS-BZ
     MOVE WS-CASE TO TL-CASE
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-EX) " " FUNCTION TRIM(WS-EY) " " FUNCTION TRIM(WS-EZ) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-CC0160-BOAT-COVER.
 COPY CORETEST.
 COPY MOBSPTEST.
