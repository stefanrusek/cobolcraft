*> Implementation test of the changed lines of slice 8 of feature 003 in core/src/blocks.cob that the slice's tests do not run
*> (003 T253): while a teleport is unconfirmed a Use Item On uses neither the item nor the block
*> (docs/protocol/59-player-movement-simulation.md section 13.2; 05c); its sequence is acknowledged and the clicked block and its
*> neighbour on the clicked face are told again (docs/protocol/29 section 9.1 steps 2 and 11), for each of the six faces
*> (0 down, 1 up, 2 north, 3 south, 4 west, 5 east). A stone at (19, 105, 21) in the air; Alice holds obsidian.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE8-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CTBSHAPE.
 COPY CONTENT.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-STONE               BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-ITEM                BINARY-LONG.
 01 WS-ITEM-ROW            PIC X(270).
 01 WS-STATUS              BINARY-LONG.
 01 WS-BX                  BINARY-LONG VALUE 19.
 01 WS-BY                  BINARY-LONG VALUE 105.
 01 WS-BZ                  BINARY-LONG VALUE 21.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-FACE                BINARY-LONG.
 01 WS-SEQ                 BINARY-LONG VALUE 40.
 01 WS-STATE               BINARY-LONG.
 01 WS-TEXT                PIC X(4096).
 01 WS-IDS                 PIC X(1024).
 01 WS-E1                  PIC -(5)9.
 01 WS-E2                  PIC -(5)9.
 01 WS-E3                  PIC -(5)9.
 01 WS-E4                  PIC -(5)9.
 01 WS-E5                  PIC -(5)9.
 01 WS-FACE-NAMES          PIC X(30) VALUE "down up   northsouthwest east ".
 01 WS-FACE-NAME           PIC X(5).
 01 WS-FP                  BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     CALL "TEST-STANDARD-TABLES"
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
*>   Air around the cell, the stone in it.
     PERFORM VARYING WS-CX FROM 18 BY 1 UNTIL WS-CX > 20
         PERFORM VARYING WS-CZ FROM 20 BY 1 UNTIL WS-CZ > 22
             PERFORM VARYING WS-CY FROM 104 BY 1 UNTIL WS-CY > 106
                 CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-AIR
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE "stone" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STONE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-BX WS-BY WS-BZ WS-STONE
     MOVE "minecraft:obsidian" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-ITEM WS-ITEM-ROW WS-STATUS
     MOVE 0 TO PL-HELD(WS-ROW)
     MOVE WS-ITEM TO PL-SLOT-ITEM(WS-ROW, 1)
     MOVE 8 TO PL-SLOT-COUNT(WS-ROW, 1)
     MOVE 0 TO PL-SLOT-VAR(WS-ROW, 1)
*>   A teleport that stays unanswered.
     CALL "PLAYER-TELEPORT-HERE" USING WS-ROW
     CALL "TEST-DRAIN-BLOCKS" USING WS-ALICE WS-TEXT
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS

     PERFORM VARYING WS-FACE FROM 0 BY 1 UNTIL WS-FACE > 5
         MOVE WS-BX TO WS-CX
         MOVE WS-BY TO WS-CY
         MOVE WS-BZ TO WS-CZ
         EVALUATE WS-FACE
             WHEN 0
                 SUBTRACT 1 FROM WS-CY
             WHEN 1
                 ADD 1 TO WS-CY
             WHEN 2
                 SUBTRACT 1 FROM WS-CZ
             WHEN 3
                 ADD 1 TO WS-CZ
             WHEN 4
                 SUBTRACT 1 FROM WS-CX
             WHEN OTHER
                 ADD 1 TO WS-CX
         END-EVALUATE
         ADD 1 TO WS-SEQ
         CALL "TEST-USE-ON" USING WS-ALICE WS-BX WS-BY WS-BZ WS-FACE WS-SEQ
         CALL "TEST-DRAIN-BLOCKS" USING WS-ALICE WS-TEXT
         COMPUTE WS-FP = WS-FACE * 5 + 1
         MOVE WS-FACE-NAMES(WS-FP:5) TO WS-FACE-NAME
         MOVE SPACES TO TL-CASE
         STRING "f3 slice8 cover: unconfirmed teleport, Use Item On the " FUNCTION TRIM(WS-FACE-NAME)
             " face: the block and its neighbour on that face are told again and the sequence is acknowledged (29 9.1 steps 2, 11)"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE WS-STONE TO WS-E1
         MOVE WS-CX TO WS-E2
         MOVE WS-CY TO WS-E3
         MOVE WS-CZ TO WS-E4
         MOVE WS-SEQ TO WS-E5
         MOVE SPACES TO TL-EXPECTED
         STRING "8(19,105,21=" FUNCTION TRIM(WS-E1) ") 8(" FUNCTION TRIM(WS-E2) "," FUNCTION TRIM(WS-E3) ","
             FUNCTION TRIM(WS-E4) "=0) 4(" FUNCTION TRIM(WS-E5) ")" DELIMITED BY SIZE INTO TL-EXPECTED
         MOVE WS-TEXT TO TL-OBSERVED
         MOVE "T" TO TL-MODE
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         CALL "TEST-BLOCK-AT" USING WS-CX WS-CY WS-CZ WS-STATE
         MOVE SPACES TO TL-CASE
         STRING "f3 slice8 cover: unconfirmed teleport, Use Item On the " FUNCTION TRIM(WS-FACE-NAME)
             " face: no block is placed and the held stack is whole (59 13.2)" DELIMITED BY SIZE INTO TL-CASE
         MOVE 8 TO TL-EXPECTED-N
         COMPUTE TL-OBSERVED-N = WS-STATE * 1000 + PL-SLOT-COUNT(WS-ROW, 1)
         MOVE "N" TO TL-MODE
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
     STOP RUN.
 END PROGRAM TEST-F3-SLICE8-COVER.

 COPY CORETEST.
 COPY TESTSTATE.
