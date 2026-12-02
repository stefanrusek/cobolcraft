*> Test infrastructure of the movement tests of feature 003 (specs/003-vanilla-movement). COPY it after the test program (after CORETEST and PORTALTEST).
*>   TEST-PISTON-POWER USING dim, x, y, z, kind (0 piston, 1 sticky_piston), facing (0 down, 1 up, 2 north, 3 south, 4 west, 5 east), placed out (all BINARY-LONG):
*>     sets the unextended piston base of that kind and facing at the cell and a redstone_block in the cell behind it (opposite the facing), both through LEVEL-SET-BLOCK with flags 3.
*>     The next CORE-TICK runs the piston's block event. placed 1; when the open set holds no such block or a block is not set the helper prints
*>     "TEST piston power <what> FAIL ..." and gives 0.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-PISTON-POWER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160).
 01 WS-FACE                PIC X(5).
 01 WS-STATE               BINARY-LONG.
 01 WS-SOURCE              BINARY-LONG.
 01 WS-GOT                 BINARY-LONG.
 01 WS-SX                  BINARY-LONG.
 01 WS-SY                  BINARY-LONG.
 01 WS-SZ                  BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 3.
 01 WS-BUDGET              BINARY-LONG VALUE 512.
 01 WS-RESULT              BINARY-LONG.
 01 WS-N1                  PIC -(9)9.
 01 WS-N2                  PIC -(9)9.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-KIND                 BINARY-LONG.
 01 L-FACING               BINARY-LONG.
 01 L-PLACED               BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-KIND L-FACING L-PLACED.
     MOVE 0 TO L-PLACED
     MOVE L-X TO WS-SX
     MOVE L-Y TO WS-SY
     MOVE L-Z TO WS-SZ
     EVALUATE L-FACING
         WHEN 0
             MOVE "down" TO WS-FACE
             ADD 1 TO WS-SY
         WHEN 1
             MOVE "up" TO WS-FACE
             SUBTRACT 1 FROM WS-SY
         WHEN 2
             MOVE "north" TO WS-FACE
             ADD 1 TO WS-SZ
         WHEN 3
             MOVE "south" TO WS-FACE
             SUBTRACT 1 FROM WS-SZ
         WHEN 4
             MOVE "west" TO WS-FACE
             ADD 1 TO WS-SX
         WHEN 5
             MOVE "east" TO WS-FACE
             SUBTRACT 1 FROM WS-SX
         WHEN OTHER
             MOVE L-FACING TO WS-N1
             DISPLAY "TEST piston power facing FAIL expected=0 to 5 observed=" FUNCTION TRIM(WS-N1)
             GOBACK
     END-EVALUATE
     MOVE SPACES TO WS-KEY WS-PAIRS
     EVALUATE L-KIND
         WHEN 0
             MOVE "piston" TO WS-KEY
         WHEN 1
             MOVE "sticky_piston" TO WS-KEY
         WHEN OTHER
             MOVE L-KIND TO WS-N1
             DISPLAY "TEST piston power kind FAIL expected=0 or 1 observed=" FUNCTION TRIM(WS-N1)
             GOBACK
     END-EVALUATE
     STRING "extended=false,facing=" FUNCTION TRIM(WS-FACE) DELIMITED BY SIZE INTO WS-PAIRS
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     IF WS-STATE = 0
         DISPLAY "TEST piston power " FUNCTION TRIM(WS-KEY) " FAIL expected=a block of the open set observed=none"
         GOBACK
     END-IF
     MOVE SPACES TO WS-KEY WS-PAIRS
     MOVE "redstone_block" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-SOURCE
     IF WS-SOURCE = 0
         DISPLAY "TEST piston power redstone_block FAIL expected=a block of the open set observed=none"
         GOBACK
     END-IF
     CALL "LEVEL-SET-BLOCK" USING L-DIM L-X L-Y L-Z WS-STATE WS-FLAGS WS-BUDGET WS-RESULT
     CALL "WORLD-GET-BLOCK" USING L-DIM L-X L-Y L-Z WS-GOT
     IF WS-GOT NOT = WS-STATE
         MOVE WS-STATE TO WS-N1
         MOVE WS-GOT TO WS-N2
         DISPLAY "TEST piston power base FAIL expected=" FUNCTION TRIM(WS-N1) " observed=" FUNCTION TRIM(WS-N2)
         GOBACK
     END-IF
     CALL "LEVEL-SET-BLOCK" USING L-DIM WS-SX WS-SY WS-SZ WS-SOURCE WS-FLAGS WS-BUDGET WS-RESULT
     CALL "WORLD-GET-BLOCK" USING L-DIM WS-SX WS-SY WS-SZ WS-GOT
     IF WS-GOT NOT = WS-SOURCE
         MOVE WS-SOURCE TO WS-N1
         MOVE WS-GOT TO WS-N2
         DISPLAY "TEST piston power source FAIL expected=" FUNCTION TRIM(WS-N1) " observed=" FUNCTION TRIM(WS-N2)
         GOBACK
     END-IF
     MOVE 1 TO L-PLACED
     GOBACK.
 END PROGRAM TEST-PISTON-POWER.
