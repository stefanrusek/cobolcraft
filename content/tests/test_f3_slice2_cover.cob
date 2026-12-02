*> Implementation test of the changed lines of slice 2 of feature 003 in content/src/motion-travel.cob that the example tests do
*> not run (003 T115): the square correction of docs/protocol/59-player-movement-simulation.md section 3.2 step 4 stops when the
*> length of the vector is 0 or less.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE2-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 01 WS-X                    FLOAT-LONG.
 01 WS-Z                    FLOAT-LONG.
 01 WS-ITEM                 FLOAT-LONG VALUE 1.
 01 WS-SLOW                 BINARY-LONG VALUE 1.
 01 WS-SNEAK                FLOAT-LONG VALUE 0.
 01 WS-EX                   PIC -9.9(7).
 01 WS-EZ                   PIC -9.9(7).
 PROCEDURE DIVISION.
*>   Forward and left, moving slowly with the sneaking speed attribute 0: step 3 multiplies the vector by 0, the length of step 4 is
*>   0, so the correction stops and the vector stays (0, 0).
     MOVE 0.7071068 TO WS-X WS-Z
     CALL "MOTION-MODIFY-INPUT" USING WS-X WS-Z WS-ITEM WS-SLOW WS-SNEAK
     MOVE "f3 slice2 cover: 59 3.2 step 4: moving slowly with sneaking speed 0 the length is 0 and the vector stays (0, 0)" TO TL-CASE
     COMPUTE WS-EX ROUNDED = WS-X
     COMPUTE WS-EZ ROUNDED = WS-Z
     MOVE SPACES TO TL-OBSERVED
     STRING WS-EX " " WS-EZ DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE " 0.0000000  0.0000000" TO TL-EXPECTED
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-F3-SLICE2-COVER.
