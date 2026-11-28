*> Test of the bridge between the chunk cache and the light engine (core/src/light-32g.cob L32-LIGHT-ROW, L32-BLOCK-CHANGED, L32-STORE-LIGHT, L32-STORE-AROUND; CC-0068) on the cobolcraft world:
*> an engine column is the chunk's cache row and its working layers are the row's light arrays, so the light the engine keeps incrementally (a new chunk beside a lit one, block changes
*> told with the state the cell held before) is the light it computes from scratch for the same chunks: every case compares the light in the cache with a relight of the lit rows after
*> an engine reset (WN-VALID 0).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-BRIDGE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CELLS.
 COPY CBLOCKS.
 COPY L32WIN.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ROW0                BINARY-LONG.
 01 WS-ROW1                BINARY-LONG.
 01 WS-ROW2                BINARY-LONG.
 01 WS-DIM2                BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-SAVED-SKY           PIC X(53248).
 01 WS-SAVED-BLK           PIC X(53248).
 01 WS-SAVED-SKY1          PIC X(53248).
 01 WS-SAVED-BLK1          PIC X(53248).
 01 WS-LEVEL               BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-SHOW                PIC -(9)9.
 01 WS-OLD                 BINARY-LONG.
 01 WS-COL                 BINARY-LONG.
 01 WS-LIT-N               BINARY-LONG VALUE 0.
 01 WS-LITS.
    05 WS-LIT              BINARY-LONG OCCURS 8 TIMES.
 01 WS-K                   BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 1 TO CS-EXTRA-DIMENSIONS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     PERFORM VARYING WS-CZ FROM -2 BY 1 UNTIL WS-CZ > 2
         PERFORM VARYING WS-CX FROM -2 BY 1 UNTIL WS-CX > 4
             CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW
         END-PERFORM
     END-PERFORM
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW0
     MOVE 1 TO WS-CX
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW1

*>   Case 1: chunk (0, 0) is lit, then (1, 0) beside it.
     MOVE 2 TO WS-LIT-N
     MOVE WS-ROW0 TO WS-LIT(1)
     MOVE WS-ROW1 TO WS-LIT(2)
     CALL "L32-LIGHT-ROW" USING WS-ROW0
     CALL "L32-LIGHT-ROW" USING WS-ROW1
     MOVE "acceptance US12 32§8.3 a chunk lit after its neighbour: the light of both equals a relight after a reset" TO TL-CASE
     PERFORM CHECK-BOTH

*>   Case 2: a lit glowtube placed and a stone roof laid over a column of the chunk, told to L32-BLOCK-CHANGED.
     MOVE 8 TO WS-X
     MOVE 70 TO WS-Y
     MOVE 8 TO WS-Z
     MOVE CR-GLOWTUBE-LIT TO WS-STATE
     PERFORM PUT-BLOCK
     MOVE 14 TO WS-X
     MOVE 90 TO WS-Y
     MOVE 5 TO WS-Z
     MOVE CR-GREYSTONE TO WS-STATE
     PERFORM PUT-BLOCK
     MOVE "acceptance US12 32§8.1 block changes told to L32-BLOCK-CHANGED: the light equals a relight after a reset" TO TL-CASE
     PERFORM CHECK-BOTH

*>   Case 3: the glowtube removed and the stone taken away again, a change next to the chunk border (x 15 of chunk (0, 0)).
     MOVE 8 TO WS-X
     MOVE 70 TO WS-Y
     MOVE 8 TO WS-Z
     MOVE 0 TO WS-STATE
     PERFORM PUT-BLOCK
     MOVE 14 TO WS-X
     MOVE 90 TO WS-Y
     MOVE 5 TO WS-Z
     MOVE 0 TO WS-STATE
     PERFORM PUT-BLOCK
     MOVE 15 TO WS-X
     MOVE 75 TO WS-Y
     MOVE 3 TO WS-Z
     MOVE CR-GLOWTUBE-LIT TO WS-STATE
     PERFORM PUT-BLOCK
     MOVE "acceptance US12 32§8.1 removals and a source on the chunk border: the light equals a relight after a reset" TO TL-CASE
     PERFORM CHECK-BOTH

*>   Case 4: three cells written one after the other (a source below, two stones above), each told with its old state.
     MOVE 2 TO WS-X
     MOVE 60 TO WS-Y
     MOVE 2 TO WS-Z
     MOVE CR-GLOWTUBE-LIT TO WS-STATE
     PERFORM PUT-BLOCK
     MOVE 3 TO WS-X
     MOVE 95 TO WS-Y
     MOVE 3 TO WS-Z
     MOVE CR-GREYSTONE TO WS-STATE
     PERFORM PUT-BLOCK
     MOVE 4 TO WS-X
     PERFORM PUT-BLOCK
     MOVE "acceptance US12 32§8.1 three cells changed in a row: the light equals a relight after a reset" TO TL-CASE
     PERFORM CHECK-BOTH

*>   Case 5: a whole layer of the chunk (256 cells at Y 100) becomes stone, cell by cell: the sky light below it is the one a relight gives.
     MOVE 100 TO WS-Y
     MOVE CR-GREYSTONE TO WS-STATE
     PERFORM VARYING WS-J FROM 0 BY 1 UNTIL WS-J > 15
         PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 15
             MOVE WS-I TO WS-X
             MOVE WS-J TO WS-Z
             PERFORM PUT-BLOCK
         END-PERFORM
     END-PERFORM
     MOVE "acceptance US12 32§8.1 a roof of 256 cells laid cell by cell: the light equals a relight after a reset" TO TL-CASE
     PERFORM CHECK-BOTH

*>   Case 6: L32-BLOCK-CHANGED for a chunk the engine has no column for does nothing: the chunk stays unlit and its light arrays stay as they are.
     MOVE 3 TO WS-CX
     MOVE 2 TO WS-CZ
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW
     MOVE 50 TO WS-X
     MOVE 62 TO WS-Y
     MOVE 40 TO WS-Z
     MOVE 0 TO WS-OLD
     CALL "L32-BLOCK-CHANGED" USING WS-ROW WS-X WS-Y WS-Z WS-OLD
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW)
     MOVE "acceptance US12 32§8.1 a block change in a chunk without an engine column: the chunk is not lit and its light arrays are untouched" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE CK-LIT(WS-ROW) TO WS-SHOW
     MOVE SPACES TO TL-OBSERVED
     IF CE-SKYS = LOW-VALUES AND CE-BLOCK-LIGHTS = LOW-VALUES
         STRING FUNCTION TRIM(WS-SHOW) " untouched" DELIMITED BY SIZE INTO TL-OBSERVED
     ELSE
         STRING FUNCTION TRIM(WS-SHOW) " written" DELIMITED BY SIZE INTO TL-OBSERVED
     END-IF
     MOVE "0 untouched" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Case 7: the dimension without sky light (cobolcraft:subroutine, extra dimensions on): its chunk has no sky light at all, block light of its marker.
*>   The dimensions coexist: the chunks of cobolcraft:main keep their columns while the other dimension is lit, so a block change there is still followed (the light equals
*>   a relight), and a block change in the subroutine chunk made afterwards is followed too. A new content set (CB-EPOCH) starts the engine once more.
     MOVE 2 TO WS-DIM2
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM2 WS-CX WS-CZ WS-ROW2
     CALL "L32-LIGHT-ROW" USING WS-ROW2
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW2)
     MOVE "acceptance US12 32§8.1 a dimension without sky light: the sky light of the chunk is all dark, the block light of its marker is stored" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     IF CE-SKYS = LOW-VALUES
         MOVE "dark" TO TL-OBSERVED
     ELSE
         MOVE "lit" TO TL-OBSERVED
     END-IF
     IF CE-BLOCK-LIGHTS = LOW-VALUES
         STRING FUNCTION TRIM(TL-OBSERVED) " no block light" DELIMITED BY SIZE INTO TL-OBSERVED
     ELSE
         STRING FUNCTION TRIM(TL-OBSERVED) " block light" DELIMITED BY SIZE INTO TL-OBSERVED
     END-IF
     MOVE "dark block light" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 6 TO WS-X
     MOVE 72 TO WS-Y
     MOVE 9 TO WS-Z
     MOVE CR-GLOWTUBE-LIT TO WS-STATE
     PERFORM PUT-BLOCK
     MOVE "acceptance US12 32§8.1 a block change in the first dimension after the second was lit: the light equals a relight after a reset" TO TL-CASE
     PERFORM CHECK-BOTH
     CALL "L32-LIGHT-ROW" USING WS-ROW2
     CALL "L32-LIGHT-ROW" USING WS-ROW0
     MOVE 8 TO WS-X WS-Z
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW2)
     MOVE 120 TO WS-Y
     COMPUTE WS-CELL = WS-Y * 256 + 8 * 16 + 8 + 1
     MOVE CE-STATE(WS-CELL) TO WS-OLD
     MOVE CR-GLOWTUBE-LIT TO CE-STATE(WS-CELL)
     CALL "L32-BLOCK-CHANGED" USING WS-ROW2 WS-X WS-Y WS-Z WS-OLD
     MOVE CE-SKYS TO WS-SAVED-SKY
     MOVE CE-BLOCK-LIGHTS TO WS-SAVED-BLK
     MOVE 0 TO WN-VALID
     CALL "L32-LIGHT-ROW" USING WS-ROW2
     MOVE 0 TO WS-BAD
     IF CE-SKYS NOT = WS-SAVED-SKY
         ADD 1 TO WS-BAD
     END-IF
     IF CE-BLOCK-LIGHTS NOT = WS-SAVED-BLK
         ADD 2 TO WS-BAD
     END-IF
     MOVE "acceptance US12 32§8.1 a block change in the second dimension after the first was served again: its light equals a relight after a reset" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "L32-LIGHT-ROW" USING WS-ROW0
     CALL "L32-LIGHT-ROW" USING WS-ROW1
     ADD 1 TO CB-EPOCH
     CALL "L32-LIGHT-ROW" USING WS-ROW0
     CALL "L32-LIGHT-ROW" USING WS-ROW1
     MOVE "acceptance US12 32§8.1 a new content epoch starts the engine again: the light equals a relight after a reset" TO TL-CASE
     PERFORM CHECK-BOTH

*>   Case 8: chunks to the west and to the north of the lit ones are lit after them; the light of (0, 0) and (1, 0) is then the light a relight in the opposite order gives
*>   (the last chunk first): the light does not depend on which chunk came first.
     MOVE -1 TO WS-CX
     MOVE 0 TO WS-CZ
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-LIT(3)
     CALL "L32-LIGHT-ROW" USING WS-LIT(3)
     MOVE 0 TO WS-CX
     MOVE -1 TO WS-CZ
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-LIT(4)
     CALL "L32-LIGHT-ROW" USING WS-LIT(4)
     MOVE WS-LIT(1) TO WS-ROW
     MOVE WS-LIT(4) TO WS-LIT(1)
     MOVE WS-ROW TO WS-LIT(4)
     MOVE WS-LIT(2) TO WS-ROW
     MOVE WS-LIT(3) TO WS-LIT(2)
     MOVE WS-ROW TO WS-LIT(3)
     MOVE 4 TO WS-LIT-N
     MOVE "acceptance US12 32§8.3 chunks lit west and north of lit ones: the light equals a relight in the opposite order" TO TL-CASE
     PERFORM CHECK-BOTH
     STOP RUN.

*> Puts block state WS-STATE at (WS-X, WS-Y, WS-Z) of the cached chunk (the dimension's lowest Y is 0) and tells the engine the state the cell held before (L32-BLOCK-CHANGED).
 PUT-BLOCK.
     COMPUTE WS-CX = (WS-X - FUNCTION MOD(WS-X, 16)) / 16
     COMPUTE WS-CZ = (WS-Z - FUNCTION MOD(WS-Z, 16)) / 16
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW)
     COMPUTE WS-CELL = WS-Y * 256 + FUNCTION MOD(WS-Z, 16) * 16 + FUNCTION MOD(WS-X, 16) + 1
     MOVE CE-STATE(WS-CELL) TO WS-OLD
     MOVE WS-STATE TO CE-STATE(WS-CELL)
     CALL "L32-BLOCK-CHANGED" USING WS-ROW WS-X WS-Y WS-Z WS-OLD
     .

*> Compares the light of the rows WS-ROW0 and WS-ROW1 with the light the engine gives after a reset (WN-VALID 0) when the lit rows WS-LIT are lit again in their order.
 CHECK-BOTH.
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW0)
     MOVE CE-SKYS TO WS-SAVED-SKY
     MOVE CE-BLOCK-LIGHTS TO WS-SAVED-BLK
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW1)
     MOVE CE-SKYS TO WS-SAVED-SKY1
     MOVE CE-BLOCK-LIGHTS TO WS-SAVED-BLK1
     MOVE 0 TO WN-VALID
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > WS-LIT-N
         CALL "L32-LIGHT-ROW" USING WS-LIT(WS-K)
     END-PERFORM
     MOVE 0 TO WS-BAD
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW0)
     IF CE-SKYS NOT = WS-SAVED-SKY
         ADD 1 TO WS-BAD
     END-IF
     IF CE-BLOCK-LIGHTS NOT = WS-SAVED-BLK
         ADD 2 TO WS-BAD
     END-IF
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW1)
     IF CE-SKYS NOT = WS-SAVED-SKY1
         ADD 4 TO WS-BAD
     END-IF
     IF CE-BLOCK-LIGHTS NOT = WS-SAVED-BLK1
         ADD 8 TO WS-BAD
     END-IF
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     .
 END PROGRAM TEST-LIGHT-32-BRIDGE.

 COPY CORETEST.
