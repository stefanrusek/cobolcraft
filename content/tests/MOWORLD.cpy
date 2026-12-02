*> The content-level test world of the motion engine and the piston resolver (test infrastructure; a fixture of an internal
*> seam, specs/003-vanilla-movement plan "Test strategy"). COPY it after the test program. The cell program TEST-MOWORLD-CELL has
*> the parameters of contracts/motion-engine.md section 2; a test hands the engine its pointer (SET ... TO ENTRY "TEST-MOWORLD-CELL").
*> The world holds up to 4096 cells; a cell never set is air (state 0) and loaded.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOWORLD-STORE.
*> USING operation (PIC X: R reset, S set, U mark unloaded, C read), block x, y, z, state (in for S, out for C), loaded (out for C).
*> A set past the 4096th cell prints a FAIL line of the test harness.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-COUNT               BINARY-LONG VALUE 0.
 01 WS-CELLS.
    05 WS-CELL OCCURS 4096 TIMES.
       10 WS-C-X           BINARY-LONG.
       10 WS-C-Y           BINARY-LONG.
       10 WS-C-Z           BINARY-LONG.
       10 WS-C-STATE       BINARY-LONG.
       10 WS-C-LOADED      BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-OP                   PIC X.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 01 L-LOADED               BINARY-LONG.
 PROCEDURE DIVISION USING L-OP L-X L-Y L-Z L-STATE L-LOADED.
     IF L-OP = "R"
         MOVE 0 TO WS-COUNT
         GOBACK
     END-IF
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT OR WS-ROW > 0
         IF WS-C-X(WS-I) = L-X AND WS-C-Y(WS-I) = L-Y AND WS-C-Z(WS-I) = L-Z
             MOVE WS-I TO WS-ROW
         END-IF
     END-PERFORM
     IF L-OP = "C"
         MOVE 0 TO L-STATE
         MOVE 1 TO L-LOADED
         IF WS-ROW > 0
             MOVE WS-C-STATE(WS-ROW) TO L-STATE
             MOVE WS-C-LOADED(WS-ROW) TO L-LOADED
         END-IF
         GOBACK
     END-IF
     IF WS-ROW = 0
         IF WS-COUNT >= 4096
             DISPLAY "TEST moworld set FAIL expected=at most 4096 cells observed=one more"
             GOBACK
         END-IF
         ADD 1 TO WS-COUNT
         MOVE WS-COUNT TO WS-ROW
         MOVE L-X TO WS-C-X(WS-ROW)
         MOVE L-Y TO WS-C-Y(WS-ROW)
         MOVE L-Z TO WS-C-Z(WS-ROW)
     END-IF
     IF L-OP = "S"
         MOVE L-STATE TO WS-C-STATE(WS-ROW)
         MOVE 1 TO WS-C-LOADED(WS-ROW)
     ELSE
         MOVE 0 TO WS-C-STATE(WS-ROW)
         MOVE 0 TO WS-C-LOADED(WS-ROW)
     END-IF
     GOBACK.
 END PROGRAM TEST-MOWORLD-STORE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOWORLD-RESET.
*> Empties the test world.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OP                  PIC X VALUE "R".
 01 WS-X                   BINARY-LONG VALUE 0.
 01 WS-Y                   BINARY-LONG VALUE 0.
 01 WS-Z                   BINARY-LONG VALUE 0.
 01 WS-STATE               BINARY-LONG VALUE 0.
 01 WS-LOADED              BINARY-LONG VALUE 0.
 PROCEDURE DIVISION.
     CALL "TEST-MOWORLD-STORE" USING WS-OP WS-X WS-Y WS-Z WS-STATE WS-LOADED
     GOBACK.
 END PROGRAM TEST-MOWORLD-RESET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOWORLD-SET.
*> USING block x, y, z, state (BINARY-LONG): the cell holds the state and is loaded.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OP                  PIC X VALUE "S".
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z L-STATE.
     MOVE L-STATE TO WS-STATE
     CALL "TEST-MOWORLD-STORE" USING WS-OP L-X L-Y L-Z WS-STATE WS-LOADED
     GOBACK.
 END PROGRAM TEST-MOWORLD-SET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOWORLD-UNLOAD.
*> USING block x, y, z (BINARY-LONG): the cell answers loaded 0 until it is set or the world is reset.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OP                  PIC X VALUE "U".
 01 WS-STATE               BINARY-LONG VALUE 0.
 01 WS-LOADED              BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z.
     CALL "TEST-MOWORLD-STORE" USING WS-OP L-X L-Y L-Z WS-STATE WS-LOADED
     GOBACK.
 END PROGRAM TEST-MOWORLD-UNLOAD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOWORLD-CELL.
*> The cell program (contracts/motion-engine.md section 2). USING handle (BINARY-LONG, not looked at: the test world is one),
*> block x, y, z (BINARY-LONG), state out, loaded out (BINARY-LONG).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OP                  PIC X VALUE "C".
 LINKAGE SECTION.
 01 L-HANDLE               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 01 L-LOADED               BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE L-X L-Y L-Z L-STATE L-LOADED.
     CALL "TEST-MOWORLD-STORE" USING WS-OP L-X L-Y L-Z L-STATE L-LOADED
     GOBACK.
 END PROGRAM TEST-MOWORLD-CELL.
