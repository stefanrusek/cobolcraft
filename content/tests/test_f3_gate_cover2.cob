*> Implementation test of MOTION-CELL-SHAPE (content/src/motion-move.cob) without built shape tables (no content set is open, so
*> BSH-READY is 0), over the test world of content/tests/MOWORLD.cpy. contract/copy/CTBSHAPE.cpy: while the tables are not built
*> every state is a full cube (shape id 1) and state 0 has no shape; a caller without an open set tables its own fluid states
*> (BSH-FLUID, BSH-COLL). docs/protocol/29a-fluids.md section 1.2: a liquid block has the empty collision shape, so a state its
*> caller tabled as a fluid without a collision shape has none. The states here are numbers of this test: 7 an ordinary state, 89
*> tabled as water without a shape, 90 tabled as holding water with the full cube (a waterlogged state).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-GATE-COVER2.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CTMWORLD.
 COPY CTBSHAPE.
 01 WS-X                   BINARY-LONG VALUE 0.
 01 WS-Y                   BINARY-LONG VALUE 64.
 01 WS-Z                   BINARY-LONG VALUE 0.
 01 WS-STATE               BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-FX                  FLOAT-LONG VALUE 0.5.
 01 WS-FY                  FLOAT-LONG VALUE 64.
 01 WS-FZ                  FLOAT-LONG VALUE 0.5.
 01 WS-HALF                FLOAT-LONG VALUE 0.3.
 01 WS-HEIGHT              FLOAT-LONG VALUE 1.8.
 01 WS-HIT                 BINARY-LONG.
 PROCEDURE DIVISION.
     SET MW-CELL-PROGRAM TO ENTRY "TEST-MOWORLD-CELL"
     SET MW-MOVING-PROGRAM TO NULL
     MOVE 0 TO MW-HANDLE MW-FAST-LAVA
     MOVE -64 TO MW-MIN-Y
     MOVE 384 TO MW-HEIGHT
     MOVE 0 TO MWC-FEET-Y MWC-FALL-DISTANCE MWC-DESCENDING MWC-SNOW-WALKER
     MOVE -1 TO MWC-NOCLIP
     MOVE "f3 gate cover2: no set is open: the shape tables are not built (BSH-READY 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-READY TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   The caller's own tables: state 89 water without a collision shape, state 90 water with the full cube.
     MOVE 1 TO BSH-FLUID(90)
     MOVE 0 TO BSH-COLL(90)
     MOVE 1 TO BSH-FLUID(91)
     MOVE 1 TO BSH-COLL(91)

     CALL "TEST-MOWORLD-RESET"
     MOVE 7 TO WS-STATE
     MOVE "f3 gate cover2: cell shape, tables not built: an ordinary state is the full cube (shape 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM SHAPE-N
     MOVE "f3 gate cover2: collides, tables not built: the standing box in an ordinary state's cell: hit" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM HIT-N
     MOVE 89 TO WS-STATE
     MOVE "f3 gate cover2: cell shape 29a 1.2, tables not built: a state tabled as water without a shape has none (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM SHAPE-N
     MOVE "f3 gate cover2: collides 29a 1.2, tables not built: the standing box in tabled water: no hit" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM HIT-N
     MOVE 90 TO WS-STATE
     MOVE "f3 gate cover2: cell shape, tables not built: a state tabled as water with the full cube keeps it (1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM SHAPE-N
     MOVE 0 TO WS-STATE
     MOVE "f3 gate cover2: cell shape, tables not built: state 0 has no shape (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM SHAPE-N
     STOP RUN.

*> The state WS-STATE in the cell (0, 64, 0): its shape id through MOTION-CELL-SHAPE against TL-EXPECTED-N.
 SHAPE-N.
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STATE
     MOVE -1 TO WS-SHAPE
     CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-X WS-Y WS-Z WS-SHAPE WS-OFFS
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N.

*> A box 0.6 wide and 1.8 high with the feet at (0.5, 64, 0.5), in the cell: MOTION-COLLIDES-BOX against TL-EXPECTED-N.
 HIT-N.
     MOVE -1 TO WS-HIT
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-FX WS-FY WS-FZ WS-HALF WS-HEIGHT WS-HIT
     MOVE WS-HIT TO TL-OBSERVED-N
     PERFORM ASSERT-N.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM TEST-F3-GATE-COVER2.
 COPY MOWORLD.
