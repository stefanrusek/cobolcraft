*> Property test on lit chunks of the cobolcraft world (CC-0068, operator statement of 2026-11-28; docs/protocol/32-light-engine.md 5.1, 5.2 and 5.4): a cell takes the level
*> of a lit neighbour less max(1, opacity), so two face-adjacent air cells (opacity 0, no occlusion shape) differ by at most 1 in sky light and in block light. The region is
*> x and z from -8 to 23 (four chunks and the borders between them) and Y 45 to 160, with the roofed shelter of FR-006 built in it and a lit glowtube inside the shelter.
*> The levels are read with LIGHT-RAW and the blocks with WORLD-GET-BLOCK; every pair of air cells along +x, +y and +z inside the region is compared.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-ADJACENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-RAW                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-STEP                BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-PAIRS               BINARY-LONG VALUE 0.
 01 WS-BAD-SKY             BINARY-LONG VALUE 0.
 01 WS-BAD-BLOCK           BINARY-LONG VALUE 0.
 01 WS-LIT-PAIRS           BINARY-LONG VALUE 0.
 01 WS-DIM-PAIRS           BINARY-LONG VALUE 0.
 01 WS-E1                  PIC -(9)9.
 01 WS-E2                  PIC -(9)9.
 01 WS-E3                  PIC -(9)9.
 01 WS-CELLS.
    05 WS-CELL             OCCURS 118784 TIMES.
       10 WS-C-AIR         BINARY-CHAR UNSIGNED.
       10 WS-C-SKY         BINARY-CHAR UNSIGNED.
       10 WS-C-BLOCK       BINARY-CHAR UNSIGNED.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE CR-GREYSTONE TO WS-STATE
     PERFORM VARYING WS-Z FROM 2 BY 1 UNTIL WS-Z > 12
         PERFORM VARYING WS-X FROM 6 BY 1 UNTIL WS-X > 10
             MOVE 150 TO WS-Y
             CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
             IF WS-Z >= 4
                 MOVE 153 TO WS-Y
                 CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
                 IF WS-X = 6 OR WS-X = 10 OR WS-Z = 12
                     MOVE 151 TO WS-Y
                     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
                     MOVE 152 TO WS-Y
                     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
                 END-IF
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE 8 TO WS-X
     MOVE 151 TO WS-Y
     MOVE 10 TO WS-Z
     MOVE CR-GLOWTUBE-LIT TO WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE

     MOVE 0 TO WS-I
     PERFORM VARYING WS-Y FROM 45 BY 1 UNTIL WS-Y > 160
         PERFORM VARYING WS-Z FROM -8 BY 1 UNTIL WS-Z > 23
             PERFORM VARYING WS-X FROM -8 BY 1 UNTIL WS-X > 23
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

*>   cell index: (y - 45) * 1024 + (z + 8) * 32 + (x + 8) + 1; the neighbours along +x, +z and +y are 1, 32 and 1024 further
     MOVE 0 TO WS-I
     PERFORM VARYING WS-Y FROM 45 BY 1 UNTIL WS-Y > 160
         PERFORM VARYING WS-Z FROM -8 BY 1 UNTIL WS-Z > 23
             PERFORM VARYING WS-X FROM -8 BY 1 UNTIL WS-X > 23
                 ADD 1 TO WS-I
                 IF WS-C-AIR(WS-I) = 1
                     IF WS-X < 23
                         MOVE 1 TO WS-STEP
                         PERFORM COMPARE-PAIR
                     END-IF
                     IF WS-Z < 23
                         MOVE 32 TO WS-STEP
                         PERFORM COMPARE-PAIR
                     END-IF
                     IF WS-Y < 160
                         MOVE 1024 TO WS-STEP
                         PERFORM COMPARE-PAIR
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE WS-PAIRS TO WS-E1
     MOVE WS-DIM-PAIRS TO WS-E2
     MOVE WS-LIT-PAIRS TO WS-E3
     DISPLAY "ADJACENT pairs " FUNCTION TRIM(WS-E1) " with sky light below 15 " FUNCTION TRIM(WS-E2) " with block light " FUNCTION TRIM(WS-E3)

     MOVE "N" TO TL-MODE
     MOVE "acceptance US12 32§5.2 no two face-adjacent air cells of the lit region differ by more than 1 in sky light" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD-SKY TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US12 32§5.1 no two face-adjacent air cells of the lit region differ by more than 1 in block light" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US12 32§5 the region holds air pairs below sky light 15 and air pairs with block light (the property is not empty)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-DIM-PAIRS > 100 AND WS-LIT-PAIRS > 100
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 COMPARE-PAIR.
     COMPUTE WS-J = WS-I + WS-STEP
     IF WS-C-AIR(WS-J) = 1
         ADD 1 TO WS-PAIRS
         COMPUTE WS-D = WS-C-SKY(WS-I) - WS-C-SKY(WS-J)
         IF WS-D > 1 OR WS-D < -1
             ADD 1 TO WS-BAD-SKY
             IF WS-BAD-SKY < 6
                 DISPLAY "ADJACENT sky " WS-X " " WS-Y " " WS-Z " step " WS-STEP " levels " WS-C-SKY(WS-I) " " WS-C-SKY(WS-J)
             END-IF
         END-IF
         IF WS-C-SKY(WS-I) < 15 OR WS-C-SKY(WS-J) < 15
             ADD 1 TO WS-DIM-PAIRS
         END-IF
         COMPUTE WS-K = WS-C-BLOCK(WS-I) - WS-C-BLOCK(WS-J)
         IF WS-K > 1 OR WS-K < -1
             ADD 1 TO WS-BAD-BLOCK
             IF WS-BAD-BLOCK < 6
                 DISPLAY "ADJACENT block " WS-X " " WS-Y " " WS-Z " step " WS-STEP " levels " WS-C-BLOCK(WS-I) " " WS-C-BLOCK(WS-J)
             END-IF
         END-IF
         IF WS-C-BLOCK(WS-I) > 0 OR WS-C-BLOCK(WS-J) > 0
             ADD 1 TO WS-LIT-PAIRS
         END-IF
     END-IF.
 END PROGRAM TEST-LIGHT-32-ADJACENT.

 COPY CORETEST.
