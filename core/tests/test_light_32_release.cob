*> Test of the light engine's columns when the chunk cache lets a row go (core/src/light-32g.cob L32-ROW-RELEASED, L32-CACHE-RESET; core/src/world.cob WORLD-CHUNK-RELEASE,
*> WORLD-RESET; CC-0068): the engine forgets the column of a released row (32 section 8.3 updateChunkStatus) and holds no pointer into freed memory, a chunk loaded again
*> is lit like a new one, and an emptied cache leaves the engine without columns.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-RELEASE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CELLS.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 COPY L32WIN.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW0                BINARY-LONG.
 01 WS-ROW1                BINARY-LONG.
 01 WS-SID                 BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-SAVED-SKY           PIC X(53248).
 01 WS-SAVED-BLK           PIC X(53248).
 01 WS-SAVED-SKY1          PIC X(53248).
 01 WS-SAVED-BLK1          PIC X(53248).
 01 WS-SHOW                PIC -(9)9.
 01 WS-SHOW2               PIC -(9)9.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW0
     MOVE 1 TO WS-CX
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW1
     CALL "L32-LIGHT-ROW" USING WS-ROW0
     CALL "L32-LIGHT-ROW" USING WS-ROW1

*>   Case 1: the row of chunk (1, 0) is released: the engine no longer owns the column, keeps no address of the chunk's bytes and no working layer in them.
     COMPUTE WS-SID = (WS-ROW1 - 1) * 26 + 5
     CALL "WORLD-CHUNK-RELEASE" USING WS-ROW1
     MOVE "T" TO TL-MODE
     MOVE "acceptance US12 32§8.3 a released cache row: the engine has no column, no chunk address and no layer pointer for it" TO TL-CASE
     MOVE EL-OWN-U(WS-ROW1) TO WS-SHOW
     MOVE LY-WP(2, WS-SID) TO WS-SHOW2
     MOVE SPACES TO TL-OBSERVED
     IF EL-CADDR(WS-ROW1) = NULL AND LY-WA(2, WS-SID) = NULL
         STRING FUNCTION TRIM(WS-SHOW) " " FUNCTION TRIM(WS-SHOW2) " null" DELIMITED BY SIZE INTO TL-OBSERVED
     ELSE
         STRING FUNCTION TRIM(WS-SHOW) " " FUNCTION TRIM(WS-SHOW2) " address kept" DELIMITED BY SIZE INTO TL-OBSERVED
     END-IF
     MOVE "0 0 null" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Case 2: the chunk is loaded and lit again: the light of both chunks is the light a relight of both after an engine reset gives.
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW1
     CALL "L32-LIGHT-ROW" USING WS-ROW1
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW0)
     MOVE CE-SKYS TO WS-SAVED-SKY
     MOVE CE-BLOCK-LIGHTS TO WS-SAVED-BLK
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW1)
     MOVE CE-SKYS TO WS-SAVED-SKY1
     MOVE CE-BLOCK-LIGHTS TO WS-SAVED-BLK1
     MOVE 0 TO WN-VALID
     CALL "L32-LIGHT-ROW" USING WS-ROW0
     CALL "L32-LIGHT-ROW" USING WS-ROW1
     MOVE 0 TO WS-BAD
     IF CE-SKYS NOT = WS-SAVED-SKY1
         ADD 4 TO WS-BAD
     END-IF
     IF CE-BLOCK-LIGHTS NOT = WS-SAVED-BLK1
         ADD 8 TO WS-BAD
     END-IF
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW0)
     IF CE-SKYS NOT = WS-SAVED-SKY
         ADD 1 TO WS-BAD
     END-IF
     IF CE-BLOCK-LIGHTS NOT = WS-SAVED-BLK
         ADD 2 TO WS-BAD
     END-IF
     MOVE "N" TO TL-MODE
     MOVE "acceptance US12 32§8.3 a chunk released, loaded and lit again: the light of it and its neighbour equals a relight after a reset" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Case 3: the cache is emptied (WORLD-RESET): the engine owns no column and starts again on the next chunk.
     CALL "WORLD-RESET"
     MOVE "T" TO TL-MODE
     MOVE "acceptance US12 32§8.3 an emptied chunk cache: the engine owns no column and is not started" TO TL-CASE
     MOVE EL-OWN-U(WS-ROW0) TO WS-SHOW
     MOVE WN-VALID TO WS-SHOW2
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-SHOW) " " FUNCTION TRIM(WS-SHOW2) DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "0 0" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-LIGHT-32-RELEASE.

 COPY CORETEST.
