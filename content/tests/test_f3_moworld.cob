*> Test of the content-level test world of the motion engine and the piston resolver (content/tests/MOWORLD.cpy;
*> specs/003-vanilla-movement/contracts/motion-engine.md section 2: the cell program takes handle, block x, y, z, state out,
*> loaded out). A set cell answers its state and loaded 1, an unset cell state 0 and loaded 1, a cell marked unloaded loaded 0;
*> after a reset the world is empty. The cell program is also called through a PROGRAM-POINTER, as the engine calls it.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-MOWORLD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 01 WS-CELL-PROGRAM         USAGE PROGRAM-POINTER.
 01 WS-HANDLE               BINARY-LONG VALUE 0.
 01 WS-X                    BINARY-LONG.
 01 WS-Y                    BINARY-LONG.
 01 WS-Z                    BINARY-LONG.
 01 WS-STATE                BINARY-LONG.
 01 WS-LOADED               BINARY-LONG.
 01 WS-SHOWN                PIC -(8)9.
 PROCEDURE DIVISION.
     CALL "TEST-MOWORLD-RESET"
     MOVE 1 TO WS-X
     MOVE 2 TO WS-Y
     MOVE 3 TO WS-Z
     MOVE 77 TO WS-STATE
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STATE
     MOVE "moworld: a set cell answers its state, loaded 1" TO TL-CASE
     MOVE "77/1" TO TL-EXPECTED
     PERFORM ASSERT-CELL

     MOVE -17 TO WS-X
     MOVE -64 TO WS-Y
     MOVE -1 TO WS-Z
     MOVE 5 TO WS-STATE
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STATE
     MOVE "moworld: a set cell at negative coordinates answers its state" TO TL-CASE
     MOVE "5/1" TO TL-EXPECTED
     PERFORM ASSERT-CELL
     MOVE 9 TO WS-STATE
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STATE
     MOVE "moworld: setting a cell again replaces its state" TO TL-CASE
     MOVE "9/1" TO TL-EXPECTED
     PERFORM ASSERT-CELL

     MOVE 4 TO WS-X
     MOVE 5 TO WS-Y
     MOVE 6 TO WS-Z
     MOVE "moworld: an unset cell answers state 0, loaded 1" TO TL-CASE
     MOVE "0/1" TO TL-EXPECTED
     PERFORM ASSERT-CELL

     MOVE 7 TO WS-X
     MOVE 8 TO WS-Y
     MOVE 9 TO WS-Z
     CALL "TEST-MOWORLD-UNLOAD" USING WS-X WS-Y WS-Z
     MOVE "moworld: a cell marked unloaded answers loaded 0" TO TL-CASE
     MOVE "0/0" TO TL-EXPECTED
     PERFORM ASSERT-CELL

     MOVE 1 TO WS-X
     MOVE 2 TO WS-Y
     MOVE 3 TO WS-Z
     MOVE -5 TO WS-STATE WS-LOADED
     SET WS-CELL-PROGRAM TO ENTRY "TEST-MOWORLD-CELL"
     CALL WS-CELL-PROGRAM USING WS-HANDLE WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE "moworld: the cell program answers through a program pointer" TO TL-CASE
     MOVE "77/1" TO TL-EXPECTED
     PERFORM ASSERT-ANSWER

     CALL "TEST-MOWORLD-RESET"
     MOVE "moworld: after a reset a cell that was set answers state 0" TO TL-CASE
     MOVE "0/1" TO TL-EXPECTED
     PERFORM ASSERT-CELL
     MOVE 7 TO WS-X
     MOVE 8 TO WS-Y
     MOVE 9 TO WS-Z
     MOVE "moworld: after a reset a cell that was unloaded is loaded" TO TL-CASE
     MOVE "0/1" TO TL-EXPECTED
     PERFORM ASSERT-CELL
     STOP RUN.

 ASSERT-CELL.
     MOVE -5 TO WS-STATE WS-LOADED
     CALL "TEST-MOWORLD-CELL" USING WS-HANDLE WS-X WS-Y WS-Z WS-STATE WS-LOADED
     PERFORM ASSERT-ANSWER.

 ASSERT-ANSWER.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-STATE TO WS-SHOWN
     STRING FUNCTION TRIM(WS-SHOWN) "/" DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE WS-LOADED TO WS-SHOWN
     STRING FUNCTION TRIM(TL-OBSERVED) FUNCTION TRIM(WS-SHOWN) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-F3-MOWORLD.
 COPY MOWORLD.
