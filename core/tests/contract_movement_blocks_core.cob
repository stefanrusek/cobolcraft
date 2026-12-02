*> Contract test, consumer side (core), of specs/003-vanilla-movement/contracts/movement-blocks.md: the server's movement check
*> (core/src/movement.cob MOVE-COLLIDES-BOX) gives for a scaffolding state the shape BSH-COLL-AT gives with the server's context
*> (feet height of the checked position, descending 0, no piston move). The check answers a hit, so each case compares the hit
*> with the overlap of the checked box and the shape BSH-COLL-AT answers, and with the answer of 51 section 3.8.5: a body above
*> the cell meets the stable shape, a body not under an unstable bottom cell meets the plate (0,0,0,16,2,16), any other body
*> nothing. The scaffolding cell is (6, 54, 8); the box is 0.7 wide and 1.75 high at the cell's centre.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOVEMENT-BLOCKS-CORE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CTBSCTX.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-BX                  BINARY-LONG VALUE 6.
 01 WS-BY                  BINARY-LONG VALUE 54.
 01 WS-BZ                  BINARY-LONG VALUE 8.
 01 WS-STATE               BINARY-LONG.
 01 WS-KEY                 PIC X(112) VALUE "scaffolding".
 01 WS-PAIRS               PIC X(160).
 01 WS-X                   FLOAT-LONG VALUE 6.5.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG VALUE 8.5.
 01 WS-HALF                FLOAT-LONG VALUE 0.35.
 01 WS-HEIGHT              FLOAT-LONG VALUE 1.75.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-HAS                 BINARY-LONG.
 01 WS-OVERLAP             BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-NAME                PIC X(60).
 01 WS-WANT                PIC X(40).
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-STANDARD-TABLES"
     MOVE "distance=3,bottom=true,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE
     MOVE 54.0 TO WS-Y
     MOVE "unstable bottom cell, feet at its foot" TO WS-NAME
     MOVE "shape 1 overlap 1 check 1" TO WS-WANT
     PERFORM COMPARE
     MOVE 54.5 TO WS-Y
     MOVE "unstable bottom cell, feet above its plate" TO WS-NAME
     MOVE "shape 1 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     MOVE 53.5 TO WS-Y
     MOVE "unstable bottom cell, feet under the cell" TO WS-NAME
     MOVE "shape 0 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     MOVE 55.0 TO WS-Y
     MOVE "unstable bottom cell, feet on its top" TO WS-NAME
     MOVE "shape 1 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     MOVE "distance=0,bottom=false,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE
     MOVE 54.0 TO WS-Y
     MOVE "stable cell, feet at its foot" TO WS-NAME
     MOVE "shape 0 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     MOVE 55.0 TO WS-Y
     MOVE "stable cell, feet on its top" TO WS-NAME
     MOVE "shape 1 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     STOP RUN.

 PLACE.
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-BX WS-BY WS-BZ WS-STATE.

 COMPARE.
     MOVE WS-Y TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE BSX-DESCENDING BSX-SNOW-WALKER
     MOVE -1 TO BSX-NOCLIP
     CALL "BSH-COLL-AT" USING WS-STATE WS-BY BSX-CONTEXT WS-SHAPE
     MOVE 0 TO WS-HAS WS-OVERLAP
     IF WS-SHAPE NOT = 0
         MOVE 1 TO WS-HAS
         COMPUTE WS-B(1) = WS-X - WS-HALF
         MOVE WS-Y TO WS-B(2)
         COMPUTE WS-B(3) = WS-Z - WS-HALF
         COMPUTE WS-B(4) = WS-X + WS-HALF
         COMPUTE WS-B(5) = WS-Y + WS-HEIGHT
         COMPUTE WS-B(6) = WS-Z + WS-HALF
         CALL "BSH-OVERLAPS" USING WS-SHAPE WS-BX WS-BY WS-BZ WS-BOX WS-OVERLAP
     END-IF
     CALL "MOVE-COLLIDES-BOX" USING WS-DIM WS-X WS-Y WS-Z WS-HALF WS-HEIGHT WS-HIT
     MOVE SPACES TO TL-CASE TL-OBSERVED
     STRING "contract movement blocks core: " FUNCTION TRIM(WS-NAME)
         ": the check answers the shape of BSH-COLL-AT (51 section 3.8.5)" DELIMITED BY SIZE INTO TL-CASE
     STRING "shape " FUNCTION CHAR(WS-HAS + 49) " overlap " FUNCTION CHAR(WS-OVERLAP + 49)
         " check " FUNCTION CHAR(WS-HIT + 49) DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE WS-WANT TO TL-EXPECTED
     MOVE SPACE TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM CONTRACT-MOVEMENT-BLOCKS-CORE.

 COPY CORETEST.
