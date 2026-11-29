*> Test of the light engine's entry points for a chunk that has no engine column (core/src/light-32*.cob; CC-0068): a chunk that is not in the chunk cache, or that the
*> engine was never given, reads as unloaded (docs/protocol/32-light-engine.md section 2.2), so a call that names it does nothing and answers 0.
*> Chunk (50, 50) has no cache row; the sixteen chunks -1 to 2 have their columns (TEST-L32-INIT).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-NOCOL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 01 WS-SKY                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG VALUE 50.
 01 WS-CZ                  BINARY-LONG VALUE 50.
 01 WS-X                   BINARY-LONG VALUE 800.
 01 WS-Y                   BINARY-LONG VALUE 5.
 01 WS-Z                   BINARY-LONG VALUE 800.
 01 WS-SY                  BINARY-LONG VALUE 0.
 01 WS-K                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-FILL                BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-Z2                  BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-PTR                 BINARY-LONG.
 01 WS-SHOW                PIC -(9)9.
 PROCEDURE DIVISION.
     MOVE "T" TO TL-MODE
     CALL "TEST-L32-INIT" USING WS-SKY

*>   Case 1: the flags of the chunk: availability, past-init, retain, light enabled and light correct are not stored and read 0.
     CALL "L32-AVAIL-CHUNK" USING WS-CX WS-CZ WS-ONE
     CALL "L32-PAST-INIT" USING WS-CX WS-CZ WS-ONE
     CALL "L32-RETAIN-BOTH" USING WS-CX WS-CZ WS-ONE
     CALL "L32-SET-LIGHT-ENABLED" USING WS-CX WS-CZ WS-ONE
     MOVE 8 TO WS-KIND
     CALL "L32-SERVER-EXEC" USING WS-KIND WS-CX WS-CZ WS-ONE WS-ZERO WS-Z2
     MOVE 9 TO WS-A WS-B WS-C
     CALL "L32-COLUMN-FLAGS" USING WS-TWO WS-CX WS-CZ WS-A WS-B WS-C
     CALL "L32-COLUMN" USING WS-CX WS-CZ WS-D
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM SHOW-ABC
     MOVE WS-D TO WS-SHOW
     STRING FUNCTION TRIM(WS-SHOW) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     MOVE "acceptance US12 32§2.2 a chunk without a column: its flags are not stored and read 0, and it has no column" TO TL-CASE
     MOVE "0/0/0/0 " TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Case 2: the chunk's light stages (8.3) and the client's enable and forget (8.2) leave no task and no light work.
     CALL "L32-SKY-FILL" USING WS-CX WS-CZ
     CALL "L32-CHUNK-START-BLOCK" USING WS-CX WS-CZ
     CALL "L32-CHUNK-START-SKY" USING WS-CX WS-CZ
     CALL "L32-ENABLE-CHUNK-LIGHT" USING WS-CX WS-CZ
     CALL "L32-FORGET-CHUNK" USING WS-CX WS-CZ
     CALL "L32-INIT-LIGHT" USING WS-CX WS-CZ WS-ZERO
     CALL "L32-LIGHT-STAGE" USING WS-CX WS-CZ WS-ZERO
     CALL "L32-SERVER-RUN" USING WS-A WS-E
     CALL "L32-HAS-WORK" USING WS-ONE WS-B
     CALL "L32-HAS-WORK" USING WS-TWO WS-C
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM SHOW-ABC
     MOVE "acceptance US12 32§8.3 a chunk without a column: initializeLight, light, enable and forget queue no task and leave no light work" TO TL-CASE
     MOVE "0/0/0/ " TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Case 3: the sections of the chunk: a status, queued data, the emptiness note and the dirty mark are not stored (0, 0, no light work).
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 2
         CALL "L32-STORAGE-STATUS" USING WS-K WS-CX WS-SY WS-CZ WS-ZERO
         MOVE 7 TO WS-FILL
         CALL "L32-QUEUE-DATA" USING WS-K WS-CX WS-SY WS-CZ WS-FILL
         MOVE -1 TO WS-FILL
         CALL "L32-QUEUE-DATA" USING WS-K WS-CX WS-SY WS-CZ WS-FILL
     END-PERFORM
     MOVE 9 TO WS-A WS-B
     CALL "L32-EMPTY-NOTE" USING WS-CX WS-SY WS-CZ WS-A
     CALL "L32-DIRTY-AT" USING WS-CX WS-SY WS-CZ WS-B
     CALL "L32-HAS-WORK" USING WS-TWO WS-C
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM SHOW-ABC
     MOVE "acceptance US12 32§6 a chunk without a column: section status and queued data are not stored; note 0, dirty 0, no light work" TO TL-CASE
     MOVE "0/0/0/ " TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Case 4: a cell of the chunk: a plain store and a block change (8.1) do nothing, the cell still reads bedrock (1), the sky source table reports no change, no light work.
     MOVE 2 TO WS-STATE
     CALL "L32-SET-CELL" USING WS-X WS-Y WS-Z WS-STATE
     CALL "L32-SET-BLOCK" USING WS-ZERO WS-X WS-Y WS-Z WS-STATE
     CALL "L32-STATE-AT" USING WS-X WS-Y WS-Z WS-A
     MOVE 9 TO WS-B
     CALL "L32-SKY-UPDATE" USING WS-X WS-Y WS-Z WS-B
     CALL "L32-HAS-WORK" USING WS-TWO WS-C
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-PTR
     PERFORM SHOW-ABC
     MOVE "acceptance US12 32§2.2 a chunk without a column: a store and a block change do nothing; the cell reads bedrock 1, sky sources unchanged 0, no light work 0" TO TL-CASE
     MOVE "1/0/0/ " TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-ABC.
     MOVE WS-A TO WS-SHOW
     STRING FUNCTION TRIM(WS-SHOW) "/" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     MOVE WS-B TO WS-SHOW
     STRING FUNCTION TRIM(WS-SHOW) "/" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     MOVE WS-C TO WS-SHOW
     STRING FUNCTION TRIM(WS-SHOW) "/" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-PTR
     .
 END PROGRAM TEST-LIGHT-32-NOCOL.
 COPY L32TEST.
