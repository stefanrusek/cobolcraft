*> Test of reading light (LIGHT-RAW, core/src/worldsim-33e.cob; CC-0068): the level read is the level of the light engine of docs/protocol/32-light-engine.md, and a chunk that
*> is loaded but not yet lit gets its light when it is read. On the cobolcraft world the pillar's lucite top at (8, 58, 8) is not opaque and lies beside open columns at its
*> Y, so its sky light is 15 minus 1 (5.2).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-READ.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG VALUE 0.
 01 WS-CZ                  BINARY-LONG VALUE 0.
 01 WS-X                   BINARY-LONG VALUE 8.
 01 WS-Y                   BINARY-LONG VALUE 58.
 01 WS-Z                   BINARY-LONG VALUE 8.
 01 WS-ROW                 BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-RAW                 BINARY-LONG.
 01 WS-D                   PIC 99.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "WORLD-CHUNK-LOAD" USING WS-DIM WS-CX WS-CZ WS-ROW
     MOVE SPACES TO TL-OBSERVED
     MOVE CK-LIT(WS-ROW) TO WS-D
     MOVE WS-D TO TL-OBSERVED(1:2)
     CALL "LIGHT-RAW" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
     MOVE CK-LIT(WS-ROW) TO WS-D
     MOVE WS-D TO TL-OBSERVED(4:2)
     MOVE WS-SKY TO WS-D
     MOVE WS-D TO TL-OBSERVED(7:2)
     MOVE WS-BLOCK TO WS-D
     MOVE WS-D TO TL-OBSERVED(10:2)
     MOVE WS-RAW TO WS-D
     MOVE WS-D TO TL-OBSERVED(13:2)
     MOVE "acceptance US12 32§5.2 reading a loaded chunk that is not lit lights it: lit 0 then 1, the lucite top sky 14, block 14 (under the glowtube), raw 14" TO TL-CASE
     MOVE "00 01 14 14 14" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-LIGHT-32-READ.

 COPY CORETEST.
