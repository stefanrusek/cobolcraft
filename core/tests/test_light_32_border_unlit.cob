*> The border between a lit chunk and a neighbour that is loaded but not lit yet (CC-0068, operator decision of 2026-11-29: WORLD-CHUNK generates the eight neighbours of a chunk
*> before it lights it and leaves them unlit; docs/protocol/32-light-engine.md 5.1, 5.2 and 8.3). Chunk (0, 0) of the cobolcraft world is lit first; chunk (1, 0) is then loaded and
*> unlit. A roof (y 154, x 12 to 15, z 4 to 10) and a lit glowtube (13, 151, 5) are placed in chunk (0, 0) while the neighbour is unlit, so their light stops at the border. The
*> cells of the unlit neighbour then get the rest of the roof (x 16 to 21) and a second lit glowtube (18, 151, 9), written into its cell table (a block placed through the world
*> would light the chunk), and the neighbour is lit by its first use. After that every pair of face-adjacent air cells of x 0 to 31, z 0 to 15, y 140 to 165, the pairs across the
*> border among them, differs by at most 1 in sky light and in block light (operator statement of 2026-11-28).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-BORDER-UNLIT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 COPY CELLS.
 COPY DIMENSIONS.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG VALUE 0.
 01 WS-ROW                 BINARY-LONG.
 01 WS-NEAR                BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-RAW                 BINARY-LONG.
 01 WS-CELL-AT             BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-STEP                BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-LIT-BEFORE          BINARY-LONG.
 01 WS-BAD-SKY             BINARY-LONG VALUE 0.
 01 WS-BAD-BLOCK           BINARY-LONG VALUE 0.
 01 WS-CROSS-SKY           BINARY-LONG VALUE 0.
 01 WS-CROSS-BLOCK         BINARY-LONG VALUE 0.
 01 WS-CELLS.
    05 WS-CELL             OCCURS 13312 TIMES.
       10 WS-C-AIR         BINARY-CHAR UNSIGNED.
       10 WS-C-SKY         BINARY-CHAR UNSIGNED.
       10 WS-C-BLOCK       BINARY-CHAR UNSIGNED.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 0 TO WS-CX
     CALL "WORLD-CHUNK" USING WS-DIM WS-CX WS-CZ WS-ROW
*>   the roof and the glowtube of chunk (0, 0), placed while the neighbour is unlit
     MOVE 154 TO WS-Y
     MOVE CR-GREYSTONE TO WS-STATE
     PERFORM VARYING WS-Z FROM 4 BY 1 UNTIL WS-Z > 10
         PERFORM VARYING WS-X FROM 12 BY 1 UNTIL WS-X > 15
             CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
         END-PERFORM
     END-PERFORM
     MOVE 13 TO WS-X
     MOVE 151 TO WS-Y
     MOVE 5 TO WS-Z
     MOVE CR-GLOWTUBE-LIT TO WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
     MOVE 1 TO WS-CX
     CALL "WORLD-FIND" USING WS-DIM WS-CX WS-CZ WS-NEAR
     MOVE "N" TO TL-MODE
     MOVE "acceptance US12 the neighbour chunk (1, 0) of the lit chunk (0, 0) is loaded" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-NEAR > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-NEAR = 0
         STOP RUN
     END-IF
     MOVE CK-LIT(WS-NEAR) TO WS-LIT-BEFORE
     MOVE "acceptance US12 the neighbour chunk (1, 0) is still unlit after block changes in chunk (0, 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-LIT-BEFORE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   the rest of the roof and the second glowtube, in the cells of the unlit neighbour
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-NEAR)
     COMPUTE WS-Y = 154 - DM-MIN-Y(WS-DIM)
     PERFORM VARYING WS-Z FROM 4 BY 1 UNTIL WS-Z > 10
         PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 5
             COMPUTE WS-CELL-AT = WS-Y * 256 + WS-Z * 16 + WS-X + 1
             MOVE CR-GREYSTONE TO CE-STATE(WS-CELL-AT)
         END-PERFORM
     END-PERFORM
     COMPUTE WS-Y = 151 - DM-MIN-Y(WS-DIM)
     COMPUTE WS-CELL-AT = WS-Y * 256 + 9 * 16 + 2 + 1
     MOVE CR-GLOWTUBE-LIT TO CE-STATE(WS-CELL-AT)
*>   the first use of the neighbour lights it
     CALL "WORLD-CHUNK" USING WS-DIM WS-CX WS-CZ WS-ROW
     MOVE "acceptance US12 the neighbour chunk (1, 0) is lit by its first use" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CK-LIT(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE 0 TO WS-I
     PERFORM VARYING WS-Y FROM 140 BY 1 UNTIL WS-Y > 165
         PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 15
             PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 31
                 ADD 1 TO WS-I
                 CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
                 CALL "LIGHT-RAW" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
                 MOVE 0 TO WS-C-AIR(WS-I)
                 IF WS-STATE = 0
                     MOVE 1 TO WS-C-AIR(WS-I)
                 END-IF
                 MOVE WS-SKY TO WS-C-SKY(WS-I)
                 MOVE WS-BLOCK TO WS-C-BLOCK(WS-I)
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   cell index: (y - 140) * 512 + z * 32 + x + 1; the neighbours along +x, +z and +y are 1, 32 and 512 further
     MOVE 0 TO WS-I
     PERFORM VARYING WS-Y FROM 140 BY 1 UNTIL WS-Y > 165
         PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 15
             PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 31
                 ADD 1 TO WS-I
                 IF WS-C-AIR(WS-I) = 1
                     IF WS-X < 31
                         MOVE 1 TO WS-STEP
                         PERFORM COMPARE-PAIR
                     END-IF
                     IF WS-Z < 15
                         MOVE 32 TO WS-STEP
                         PERFORM COMPARE-PAIR
                     END-IF
                     IF WS-Y < 165
                         MOVE 512 TO WS-STEP
                         PERFORM COMPARE-PAIR
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     DISPLAY "BORDER pairs across the border with sky light below 15: " WS-CROSS-SKY " with block light: " WS-CROSS-BLOCK
     MOVE "acceptance US12 32§5.2 no two face-adjacent air cells differ by more than 1 in sky light after both chunks are lit" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD-SKY TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US12 32§5.1 no two face-adjacent air cells differ by more than 1 in block light after both chunks are lit" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US12 32§5 pairs across the chunk border hold sky light below 15 and block light (the property is not empty)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-CROSS-SKY > 20 AND WS-CROSS-BLOCK > 20
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   the light of each glowtube reaches the other chunk (a level falls by 1 a cell, 5.1): (16, 151, 4) is 4 cells from the glowtube of chunk (0, 0) and 7 from the other,
*>   (15, 151, 10) is 4 cells from the glowtube of chunk (1, 0) and 7 from the other
     MOVE 151 TO WS-Y
     MOVE 4 TO WS-Z
     MOVE 16 TO WS-X
     CALL "LIGHT-RAW" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
     MOVE "acceptance US12 32§5.1 the cell (16, 151, 4) of the chunk lit later holds block light 11 from the glowtube of the chunk lit first" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 10 TO WS-Z
     MOVE 15 TO WS-X
     CALL "LIGHT-RAW" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
     MOVE "acceptance US12 32§5.1 the cell (15, 151, 10) of the chunk lit first holds block light 11 from the glowtube of the chunk lit later" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 COMPARE-PAIR.
     COMPUTE WS-J = WS-I + WS-STEP
     IF WS-C-AIR(WS-J) = 1
         COMPUTE WS-D = WS-C-SKY(WS-I) - WS-C-SKY(WS-J)
         IF WS-D > 1 OR WS-D < -1
             ADD 1 TO WS-BAD-SKY
             IF WS-BAD-SKY < 6
                 DISPLAY "BORDER sky " WS-X " " WS-Y " " WS-Z " step " WS-STEP " levels " WS-C-SKY(WS-I) " " WS-C-SKY(WS-J)
             END-IF
         END-IF
         COMPUTE WS-D = WS-C-BLOCK(WS-I) - WS-C-BLOCK(WS-J)
         IF WS-D > 1 OR WS-D < -1
             ADD 1 TO WS-BAD-BLOCK
             IF WS-BAD-BLOCK < 6
                 DISPLAY "BORDER block " WS-X " " WS-Y " " WS-Z " step " WS-STEP " levels " WS-C-BLOCK(WS-I) " " WS-C-BLOCK(WS-J)
             END-IF
         END-IF
         IF WS-X = 15 AND WS-STEP = 1
             IF WS-C-SKY(WS-I) < 15 OR WS-C-SKY(WS-J) < 15
                 ADD 1 TO WS-CROSS-SKY
             END-IF
             IF WS-C-BLOCK(WS-I) > 0 OR WS-C-BLOCK(WS-J) > 0
                 ADD 1 TO WS-CROSS-BLOCK
             END-IF
         END-IF
     END-IF.
 END PROGRAM TEST-LIGHT-32-BORDER-UNLIT.

 COPY CORETEST.
