*> Implementation test of PLAYER-OWN-TICK (core/src/player-motion.cob): the player's own tick generates no chunk. With the feet
*> in a built chunk and the box reaching into a neighbour chunk that is not built, the tick leaves that chunk unbuilt (the
*> generation queue builds a joining player's chunks; test_chunk_feed asserts its budget).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-OWN-TICK-CHUNKS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   BINARY-LONG VALUE 4008.
 01 WS-Y                   BINARY-LONG VALUE 64.
 01 WS-Z                   BINARY-LONG VALUE 4008.
 01 WS-STATE               BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG VALUE 250.
 01 WS-CHUNK               BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-HOSTILE-MOBS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE "N" TO TL-MODE
*>   The chunk (250, 250) is built by a block read; the chunk (249, 250) is not.
     CALL "WORLD-GET-BLOCK" USING PL-DIM(WS-ROW) WS-X WS-Y WS-Z WS-STATE
     MOVE 250 TO WS-CX
     CALL "WORLD-FIND" USING PL-DIM(WS-ROW) WS-CX WS-CZ WS-CHUNK
     MOVE "own tick chunks: setup: the chunk of the feet is built" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-CHUNK > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 249 TO WS-CX
     CALL "WORLD-FIND" USING PL-DIM(WS-ROW) WS-CX WS-CZ WS-CHUNK
     MOVE "own tick chunks: setup: the neighbour chunk is not built" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-CHUNK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The feet 0.1 inside the built chunk: the box (0.6 wide) reaches 0.2 into the neighbour.
     MOVE 4000.1 TO PL-X(WS-ROW)
     MOVE 200 TO PL-Y(WS-ROW)
     MOVE 4008.5 TO PL-Z(WS-ROW)
     CALL "PLAYER-OWN-TICK" USING WS-ROW
     CALL "WORLD-FIND" USING PL-DIM(WS-ROW) WS-CX WS-CZ WS-CHUNK
     MOVE "own tick chunks: given the box reaches into a chunk that is not built when the own tick runs then that chunk is still not built" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-CHUNK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-OWN-TICK-CHUNKS.
 COPY CORETEST.
