*> Implementation test (CC-0068; docs/protocol/32-light-engine.md 5.1 increase, 5.3 decrease; 06-chunk-format.md 7.1): block light crosses the top of the dimension. The
*> light section above the highest block section has no blocks (every cell there reads as air) but stores light. A light-emitting block set in the highest block layer
*> (WORLD-SET-BLOCK, cobolcraft world, chunk 0 0) holds its emission E, the air cell east of it E - 1 and the cell above it, in the light section over the world, E - 1 too;
*> when the block is taken away again the decrease clears all three, the cell over the world included, so no light flows back from it into the top layer.
*> The cells inside the height are read with LIGHT-RAW, the cell over the world from the chunk's block light array (CELLS.cpy: light section i = section count + 1).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-ABOVE-TOP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 COPY DIMENSIONS.
 COPY CELLS.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG VALUE 0.
 01 WS-CZ                  BINARY-LONG VALUE 0.
 01 WS-X                   BINARY-LONG VALUE 3.
 01 WS-XE                  BINARY-LONG VALUE 4.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG VALUE 3.
 01 WS-ROW                 BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-EMITTER             BINARY-LONG VALUE 0.
 01 WS-E                   BINARY-LONG VALUE 0.
 01 WS-OLD                 BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-RAW                 BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-D                   PIC 99.
 01 WS-TEXT                PIC X(8).
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "WORLD-CHUNK" USING WS-DIM WS-CX WS-CZ WS-ROW
     COMPUTE WS-Y = DM-MIN-Y(WS-DIM) + DM-HEIGHT(WS-DIM) - 1
*>   The emitter: the state of the open content set with the highest light.
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > CB-STATE-COUNT
         IF CB-S-LIGHT(WS-K) > WS-E
             MOVE CB-S-LIGHT(WS-K) TO WS-E
             COMPUTE WS-EMITTER = WS-K - 1
         END-IF
     END-PERFORM
     MOVE "N" TO TL-MODE
     MOVE "test light 32 above top: the content set has a block state that emits more than 2" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-E > 2
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "X" TO TL-MODE
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-OLD

     PERFORM READ-THREE
     MOVE "test light 32 above top 32§5.1 before: no block light at the top-layer cell, east of it and over the world" TO TL-CASE
     MOVE "00 00 00" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-EMITTER
     PERFORM READ-THREE
     MOVE "test light 32 above top 32§5.1 an emitter in the top layer: its cell E, east E - 1, the cell over the world E - 1" TO TL-CASE
     MOVE SPACES TO TL-EXPECTED
     MOVE WS-E TO WS-D
     MOVE WS-D TO TL-EXPECTED(1:2)
     COMPUTE WS-D = WS-E - 1
     MOVE WS-D TO TL-EXPECTED(4:2)
     MOVE WS-D TO TL-EXPECTED(7:2)
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-OLD
     PERFORM READ-THREE
     MOVE "test light 32 above top 32§5.3 the emitter taken away: the three cells are dark again, the one over the world too" TO TL-CASE
     MOVE "00 00 00" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> WS-TEXT: the block light of the cell, of the cell east of it and of the cell above it (the lowest layer of the light section over the world).
 READ-THREE.
     MOVE SPACES TO WS-TEXT
     CALL "LIGHT-RAW" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
     MOVE WS-BLOCK TO WS-D
     MOVE WS-D TO WS-TEXT(1:2)
     CALL "LIGHT-RAW" USING WS-DIM WS-XE WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
     MOVE WS-BLOCK TO WS-D
     MOVE WS-D TO WS-TEXT(4:2)
     CALL "WORLD-CHUNK" USING WS-DIM WS-CX WS-CZ WS-ROW
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW)
     COMPUTE WS-K = WS-Z * 16 + WS-X
     COMPUTE WS-BYTE = (DM-HEIGHT(WS-DIM) / 16 + 1) * 2048 + (WS-K - FUNCTION MOD(WS-K, 2)) / 2 + 1
     MOVE CE-BLOCK-LIGHT(WS-BYTE) TO WS-V
     IF FUNCTION MOD(WS-K, 2) = 0
         COMPUTE WS-V = FUNCTION MOD(WS-V, 16)
     ELSE
         COMPUTE WS-V = (WS-V - FUNCTION MOD(WS-V, 16)) / 16
     END-IF
     MOVE WS-V TO WS-D
     MOVE WS-D TO WS-TEXT(7:2).
 END PROGRAM TEST-LIGHT-32-ABOVE-TOP.

 COPY CORETEST.
