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

*>   TEST-SHULKER-OPEN USING connection id, dim, x, y, z, facing (0 down, 1 up, 2 north, 3 south, 4 west, 5 east), action (1 open, 0 close), open count out (all BINARY-LONG):
*>     action 1 sets the shulker_box of that facing at the cell through LEVEL-SET-BLOCK with flags 3 (its block entity comes with the block; a box already there stays) and feeds the
*>     connection's Use Item On of the box (the Player must stand within reach with a free cell before the lid); action 0 feeds Container Close of the Player's open menu.
*>     open count: the entity's open count afterwards. When the open set holds no shulker_box, the cell holds no shulker box entity or the count is not 1 after an open or 0 after a
*>     close, the helper prints "TEST shulker open <what> FAIL ..." and gives -1.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-SHULKER-OPEN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CMENU.
 COPY BESTATE.
 COPY PROTO.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160).
 01 WS-FACE                PIC X(5).
 01 WS-STATE               BINARY-LONG.
 01 WS-GOT                 BINARY-LONG.
 01 WS-BE                  BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 3.
 01 WS-BUDGET              BINARY-LONG VALUE 512.
 01 WS-RESULT              BINARY-LONG.
 01 WS-TOP                 BINARY-LONG VALUE 1.
 01 WS-SEQ                 BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-CLOSE-ID            BINARY-LONG VALUE 19.
 01 WS-WANT                BINARY-LONG.
 01 WS-N1                  PIC -(9)9.
 01 WS-N2                  PIC -(9)9.
 LINKAGE SECTION.
 01 L-ID                   BINARY-LONG.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-FACING               BINARY-LONG.
 01 L-ACTION               BINARY-LONG.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-ID L-DIM L-X L-Y L-Z L-FACING L-ACTION L-COUNT.
     MOVE -1 TO L-COUNT
     IF L-ACTION = 1
         EVALUATE L-FACING
             WHEN 0
                 MOVE "down" TO WS-FACE
             WHEN 1
                 MOVE "up" TO WS-FACE
             WHEN 2
                 MOVE "north" TO WS-FACE
             WHEN 3
                 MOVE "south" TO WS-FACE
             WHEN 4
                 MOVE "west" TO WS-FACE
             WHEN 5
                 MOVE "east" TO WS-FACE
             WHEN OTHER
                 MOVE L-FACING TO WS-N1
                 DISPLAY "TEST shulker open facing FAIL expected=0 to 5 observed=" FUNCTION TRIM(WS-N1)
                 GOBACK
         END-EVALUATE
         MOVE SPACES TO WS-KEY WS-PAIRS
         MOVE "shulker_box" TO WS-KEY
         STRING "facing=" FUNCTION TRIM(WS-FACE) DELIMITED BY SIZE INTO WS-PAIRS
         CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
         IF WS-STATE = 0
             DISPLAY "TEST shulker open shulker_box FAIL expected=a block of the open set observed=none"
             GOBACK
         END-IF
         CALL "LEVEL-SET-BLOCK" USING L-DIM L-X L-Y L-Z WS-STATE WS-FLAGS WS-BUDGET WS-RESULT
         CALL "WORLD-GET-BLOCK" USING L-DIM L-X L-Y L-Z WS-GOT
         IF WS-GOT NOT = WS-STATE
             MOVE WS-STATE TO WS-N1
             MOVE WS-GOT TO WS-N2
             DISPLAY "TEST shulker open box FAIL expected=" FUNCTION TRIM(WS-N1) " observed=" FUNCTION TRIM(WS-N2)
             GOBACK
         END-IF
     END-IF
     CALL "BE-FIND" USING L-DIM L-X L-Y L-Z WS-BE
     IF WS-BE = 0
         DISPLAY "TEST shulker open entity FAIL expected=a block entity at the cell observed=none"
         GOBACK
     END-IF
     IF L-ACTION = 1
         ADD 1 TO WS-SEQ
         CALL "TEST-USE-ON" USING L-ID L-X L-Y L-Z WS-TOP WS-SEQ
         MOVE 1 TO WS-WANT
     ELSE
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         CALL "PB-PUT-VARINT" USING PB-BUFFER WS-CLOSE-ID
         CALL "PB-PUT-VARINT" USING PB-BUFFER MN-WINDOW(CN-PLAYER(L-ID))
         CALL "TEST-FEED-BUFFER" USING L-ID PB-BUFFER
         CALL "PB-FREE" USING PB-BUFFER
         MOVE 0 TO WS-WANT
     END-IF
     IF BE-OPEN-COUNT(WS-BE) NOT = WS-WANT
         MOVE WS-WANT TO WS-N1
         MOVE BE-OPEN-COUNT(WS-BE) TO WS-N2
         DISPLAY "TEST shulker open count FAIL expected=" FUNCTION TRIM(WS-N1) " observed=" FUNCTION TRIM(WS-N2)
         GOBACK
     END-IF
     MOVE BE-OPEN-COUNT(WS-BE) TO L-COUNT
     GOBACK.
 END PROGRAM TEST-SHULKER-OPEN.
