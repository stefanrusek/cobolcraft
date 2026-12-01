*> Test of the storage step after a run of the light engine (core/src/light-32g.cob L32-STORE-TOUCHED, L32-STORE-COLUMN; CC-0068): the levels of the light sections the engine
*> stores no layer for (docs/protocol/32-light-engine.md 6.7) are written only where a run changed a section, and the result equals what writing every such section
*> gives (L32-STORE-LIGHT). Cobolcraft world, the 3 x 3 chunks around (0, 0) lit; block changes at (8, 150, 8) and (8, 152, 8), above the terrain.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-STORE-TOUCHED.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 COPY CELLS.
 COPY DIMENSIONS.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-X                   BINARY-LONG VALUE 8.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG VALUE 8.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-STEP                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LAMP                BINARY-LONG.
 01 WS-AIR                 BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-DIFF                BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-EAST                BINARY-LONG.
 01 WS-ROWS.
    05 WS-R                BINARY-LONG OCCURS 9 TIMES.
 01 WS-SNAPS.
    05 WS-SNAP OCCURS 9 TIMES.
       10 WS-SNAP-SKY      PIC X(53248).
       10 WS-SNAP-BLOCK    PIC X(53248).
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 0 TO WS-N
     PERFORM VARYING WS-CZ FROM -1 BY 1 UNTIL WS-CZ > 1
         PERFORM VARYING WS-CX FROM -1 BY 1 UNTIL WS-CX > 1
             ADD 1 TO WS-N
             CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-R(WS-N)
             IF CK-LIT(WS-R(WS-N)) = 0
                 CALL "L32-LIGHT-ROW" USING WS-R(WS-N)
             END-IF
             IF WS-CX = 1 AND WS-CZ = 0
                 MOVE WS-R(WS-N) TO WS-EAST
             END-IF
         END-PERFORM
     END-PERFORM
*>   the first light-giving state of the block table, and the air the cell (8, 150, 8) holds
     MOVE 0 TO WS-LAMP
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CB-STATE-COUNT OR WS-LAMP > 0
         IF CB-S-LIGHT(WS-I) > 0
             COMPUTE WS-LAMP = WS-I - 1
         END-IF
     END-PERFORM
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-R(5))
     COMPUTE WS-CELL = (150 - DM-MIN-Y(WS-DIM)) * 256 + 8 * 16 + 8 + 1
     MOVE CE-STATE(WS-CELL) TO WS-AIR

*>   Four changes (a solid block, a light above it, both taken away): after each, writing every section without a layer changes nothing in the nine chunks.
     MOVE 0 TO WS-DIFF
     PERFORM VARYING WS-STEP FROM 1 BY 1 UNTIL WS-STEP > 4
         EVALUATE WS-STEP
             WHEN 1
                 MOVE 150 TO WS-Y
                 MOVE CR-GREYSTONE TO WS-STATE
             WHEN 2
                 MOVE 152 TO WS-Y
                 MOVE WS-LAMP TO WS-STATE
             WHEN 3
                 MOVE 152 TO WS-Y
                 MOVE WS-AIR TO WS-STATE
             WHEN OTHER
                 MOVE 150 TO WS-Y
                 MOVE WS-AIR TO WS-STATE
         END-EVALUATE
         CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 9
             SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-R(WS-I))
             MOVE CE-SKYS TO WS-SNAP-SKY(WS-I)
             MOVE CE-BLOCK-LIGHTS TO WS-SNAP-BLOCK(WS-I)
             CALL "L32-STORE-LIGHT" USING WS-R(WS-I)
             IF CE-SKYS NOT = WS-SNAP-SKY(WS-I)
                 ADD 1 TO WS-DIFF
             END-IF
             IF CE-BLOCK-LIGHTS NOT = WS-SNAP-BLOCK(WS-I)
                 ADD 1 TO WS-DIFF
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE "N" TO TL-MODE
     MOVE "light 32§6.7 after each of four block changes the light arrays of the nine chunks equal a full write of the sections without a layer" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-DIFF TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "light 32§5.1 the test has a light-giving state to place" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-LAMP > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A marker byte in the light section above the world of the chunk to the east (no layer, no changed section in that column above the terrain): a block change in
*>   chunk (0, 0) leaves it; a full write of that chunk's sections puts the 15s back.
     COMPUTE WS-TOP = (DM-HEIGHT(WS-DIM) / 16 + 1) * 2048 + 1
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-EAST)
     MOVE "w" TO CE-SKYS(WS-TOP:1)
     MOVE 150 TO WS-Y
     MOVE CR-GREYSTONE TO WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-EAST)
     MOVE "T" TO TL-MODE
     MOVE "light 32§6.7 a block change does not write a section without a layer in a column where nothing changed" TO TL-CASE
     MOVE "w" TO TL-EXPECTED
     MOVE CE-SKYS(WS-TOP:1) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "L32-STORE-LIGHT" USING WS-EAST
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-EAST)
     MOVE "light 32§6.7 a full write gives that section its 15s again" TO TL-CASE
     MOVE "FF" TO TL-EXPECTED
     MOVE FUNCTION HEX-OF(CE-SKYS(WS-TOP:1)) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-LIGHT-32-STORE-TOUCHED.

 COPY CORETEST.
