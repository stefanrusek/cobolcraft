*> Test of the paths that tell the light engine of docs/protocol/32-light-engine.md about the world (CC-0068; core/src/light-wire.cob, gen-overflow.cob, stdmobs.cob), on the
*> cobolcraft world, with the levels read by LIGHT-RAW. A greystone cell written high in the open air has the sky above the four cells beside the cell under it, so that cell
*> is beside source cells at the same Y and holds 15 minus 1 (32 section 5.2); before the write and after the cell is air again it is a source cell itself (15).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-WIRE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 COPY LIGHTBATCH.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-CELL-Y              BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ROW2                BINARY-LONG.
 01 WS-RESULT              BINARY-LONG.
 01 WS-READY               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-RAW                 BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-D                   PIC 99.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 0 TO WS-CX WS-CZ
     CALL "WORLD-CHUNK" USING WS-DIM WS-CX WS-CZ WS-ROW
     MOVE "T" TO TL-MODE

*>   An overflow write into a lit chunk (OV-APPLY-ROW) tells the engine: the light is right at once, and OV-FLUSH does not light the chunk again.
     MOVE CR-GREYSTONE TO WS-STATE
     MOVE 3 TO WS-X WS-Z
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-AT
     MOVE 199 TO WS-Y
     PERFORM SHOW-SKY
     MOVE 200 TO WS-Y
     CALL "OV-APPLY-ROW" USING WS-ROW WS-X WS-Y WS-Z WS-STATE WS-RESULT
     MOVE 199 TO WS-Y
     PERFORM SHOW-SKY
     CALL "OV-FLUSH"
     PERFORM SHOW-SKY
     MOVE "acceptance US12 32§8.1 an overflow write into a lit chunk: sky light under it 15 before, 14 after the write and after the flush" TO TL-CASE
     MOVE "15 14 14" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A chunk that is loaded and not lit gets its light from the engine when the mob rules ask whether it is ready (STDMOB-READY): it has an engine column afterwards.
     MOVE 5 TO WS-CX WS-CZ
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW2
     MOVE SPACES TO TL-OBSERVED
     MOVE CK-LIT(WS-ROW2) TO WS-D
     MOVE WS-D TO TL-OBSERVED(1:2)
     CALL "STDMOB-READY" USING WS-DIM WS-CX WS-CZ WS-READY
     MOVE CK-LIT(WS-ROW2) TO WS-D
     MOVE WS-D TO TL-OBSERVED(4:2)
     MOVE EL-OWN-U(WS-ROW2) TO WS-D
     MOVE WS-D TO TL-OBSERVED(7:2)
     MOVE "acceptance US12 32§8.3 a loaded chunk the mob rules ask about is lit by the engine: lit 0 before, lit 1 and an engine column after" TO TL-CASE
     MOVE "00 01 01" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A batch queues its changes and the engine runs at the end: the light under a roof cell placed in a batch is unchanged inside the batch and right after it.
     MOVE 11 TO WS-X WS-Z
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-AT
     CALL "LIGHT-BATCH-BEGIN"
     MOVE 200 TO WS-Y
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
     MOVE 199 TO WS-Y
     PERFORM SHOW-SKY
     MOVE LB-CHANGES TO WS-D
     MOVE WS-D TO TL-OBSERVED(WS-AT:2)
     ADD 3 TO WS-AT
     CALL "LIGHT-BATCH-END"
     PERFORM SHOW-SKY
     COMPUTE WS-D = LB-CHANGES + LB-COUNT + LB-DEPTH
     MOVE WS-D TO TL-OBSERVED(WS-AT:2)
     MOVE "acceptance US12 32§8.1 a batched block change: sky light under it 15 with 1 change kept inside the batch, 14 with nothing kept after it" TO TL-CASE
     MOVE "15 01 14 00" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A batch keeps at most 1024 changes: the 1025th runs the queued work first. 1030 changes of one cell (air and greystone in turn, ending as air) leave 6 kept, and the light
*>   under the cell is 15 again after the batch.
     MOVE 200 TO WS-Y
     CALL "LIGHT-BATCH-BEGIN"
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 1030
         IF FUNCTION MOD(WS-K, 2) = 1
             CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-AIR
         ELSE
             CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
         END-IF
     END-PERFORM
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-AIR
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-AT
     MOVE LB-CHANGES TO WS-D
     MOVE WS-D TO TL-OBSERVED(WS-AT:2)
     ADD 3 TO WS-AT
     CALL "LIGHT-BATCH-END"
     MOVE 199 TO WS-Y
     PERFORM SHOW-SKY
     MOVE "acceptance US12 32§8.1 a batch of 1031 changes keeps 7 after the run at 1024, and the cell under the removed roof is 15 again" TO TL-CASE
     MOVE "07 15" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A change noted for a chunk the engine holds no column for (loaded, not lit) is left alone: nothing is kept.
     MOVE 9 TO WS-CX WS-CZ
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW2
     MOVE 150 TO WS-X WS-Z
     MOVE 200 TO WS-CELL-Y
     CALL "LIGHT-BATCH-BEGIN"
     CALL "LIGHT-BATCH-NOTE" USING WS-ROW2 WS-X WS-CELL-Y WS-Z WS-AIR
     MOVE SPACES TO TL-OBSERVED
     COMPUTE WS-D = LB-CHANGES + LB-COUNT
     MOVE WS-D TO TL-OBSERVED(1:2)
     CALL "LIGHT-BATCH-END"
     MOVE CK-LIT(WS-ROW2) TO WS-D
     MOVE WS-D TO TL-OBSERVED(4:2)
     MOVE "acceptance US12 32§8.1 a batched change in a chunk without an engine column keeps nothing and leaves the chunk unlit" TO TL-CASE
     MOVE "00 00" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The content set changes while chunks are lit (CB-EPOCH): the engine starts again with the next block change, the changed chunk is lit from its blocks, and the other
*>   lit chunks are unlit until their next use, when they get their light again (chunk (5, 5): its open cell at Y 199 is a source cell, 15).
     ADD 1 TO CB-EPOCH
     MOVE 4 TO WS-X
     MOVE 13 TO WS-Z
     MOVE 200 TO WS-Y
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-AT
     MOVE 199 TO WS-Y
     PERFORM SHOW-SKY
     MOVE 5 TO WS-CX WS-CZ
     CALL "WORLD-FIND" USING WS-DIM WS-CX WS-CZ WS-ROW2
     MOVE CK-LIT(WS-ROW2) TO WS-D
     MOVE WS-D TO TL-OBSERVED(WS-AT:2)
     ADD 3 TO WS-AT
     MOVE 85 TO WS-X WS-Z
     PERFORM SHOW-SKY
     MOVE CK-LIT(WS-ROW2) TO WS-D
     MOVE WS-D TO TL-OBSERVED(WS-AT:2)
     MOVE "acceptance US12 32§8.1 after the content set changed: sky light under a new roof cell 14, another lit chunk unlit (0), then read 15 and lit (1)" TO TL-CASE
     MOVE "14 00 15 01" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-SKY.
     CALL "LIGHT-RAW" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
     MOVE WS-SKY TO WS-D
     MOVE WS-D TO TL-OBSERVED(WS-AT:2)
     ADD 3 TO WS-AT.
 END PROGRAM TEST-LIGHT-32-WIRE.

 COPY CORETEST.
