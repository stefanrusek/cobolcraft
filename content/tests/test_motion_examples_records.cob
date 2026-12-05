*> Implementation test of the movement records and the cell order of the block effect pass (docs/protocol/59 sections 9.2 and
*> 9.3): the records MOTION-MOVE stores, the records the pass works on (MOTION-PASS-RECORDS), the legs of a record
*> (MOTION-LEGS) and the cells of a leg in order with their step numbers (MOTION-LEG-CELLS). The expected cell lists are
*> worked by hand from 9.3: the long fall as the document prints it; a leg (0, 0, 1) ending at (0.5, 64, 1.5); a leg
*> (1, 0, 1) ending at (1.5, 64, 1.6); a short leg at (0.5, 64, 0.9). A stone floor at y 9, x -1 to 1, z -2 to 6.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-RECORDS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 COPY CTMCELLS.
 01 WS-BUDGET               BINARY-LONG.
 01 WS-I                    BINARY-LONG.
 01 WS-P                    BINARY-LONG.
 01 WS-ED                   PIC -(4)9.
 01 WS-TEXT                 PIC X(200).
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE 9 TO WS-CY
     MOVE WS-STONE TO WS-FLOOR
     MOVE -2 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-Z
*>   The records of MOTION-MOVE (9.2).
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 10 TO MO-Y
     MOVE 0 TO WS-V(1)
     MOVE -0.0784 TO WS-V(2)
     MOVE 0.2158591 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "records 59 9.2: one tick of walking on flat ground stores one record" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-REC-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "records 59 9.2: its requested movement is (0, -0.0784, 0.2158591)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MO-REC-ASKED(1, 1) = 0 AND MO-REC-ASKED(1, 2) = -0.0784 AND MO-REC-ASKED(1, 3) = 0.2158591 AND MO-REC-HAS-ASKED(1) = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE "records 59 9.2: its displacement is (0, 0, 0.2158591): z from 0.5" TO TL-CASE
     MOVE 0.2158591 TO WS-WANT
     COMPUTE WS-GOT = MO-REC-TO(1, 3) - MO-REC-FROM(1, 3) + MO-REC-TO(1, 2) - MO-REC-FROM(1, 2) + MO-REC-FROM(1, 3) - 0.5
     PERFORM NEAR
     MOVE 0 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "records 59 9.2: a fully blocked move is not recorded" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-REC-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0.1 TO WS-V(1)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "records 59 9.2: a second move of the tick stores a second record, from the end of the first" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MO-REC-COUNT = 2 AND MO-REC-FROM(2, 3) = MO-REC-TO(1, 3) AND MO-REC-TO(2, 1) = MO-X
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
*>   The records of the pass.
     MOVE 0 TO MO-REC-COUNT
     MOVE 0.5 TO MO-TICK-X MO-TICK-Z
     MOVE 10 TO MO-TICK-Y
     MOVE 0.5 TO MO-X MO-Z
     MOVE 10 TO MO-Y
     CALL "MOTION-PASS-RECORDS" USING MO-STATE
     MOVE "records 59 9.2: standing still, no record: the pass has one zero-length record without a requested movement" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MO-REC-COUNT = 1 AND MO-REC-HAS-ASKED(1) = 0 AND MO-REC-FROM(1, 2) = 10 AND MO-REC-TO(1, 2) = 10 AND MO-REC-TO(1, 3) = 0.5
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE 1 TO MO-REC-COUNT
     MOVE 1 TO MO-REC-HAS-ASKED(1)
     MOVE 0.7 TO MO-REC-TO(1, 3)
     MOVE 0.9 TO MO-Z
     CALL "MOTION-PASS-RECORDS" USING MO-STATE
     MOVE "records 59 9.2: the position more than 1.0E-5 from the last record's end: one more record to it, no requested movement" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MO-REC-COUNT = 2 AND MO-REC-HAS-ASKED(2) = 0 AND MO-REC-FROM(2, 3) = 0.7 AND MO-REC-TO(2, 3) = 0.9
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     CALL "MOTION-PASS-RECORDS" USING MO-STATE
     MOVE "records 59 9.2: the position at the last record's end: no record added" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE MO-REC-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE "records 59 9.2: the pass consumes all records" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-REC-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   The legs of a record (9.3).
     INITIALIZE MC-RECORD
     MOVE 0.5 TO MC-REC-FROM(1) MC-REC-FROM(3) MC-REC-TO(1)
     MOVE 10 TO MC-REC-FROM(2) MC-REC-TO(2)
     MOVE 0.7158591 TO MC-REC-TO(3)
     MOVE -0.0784 TO MC-REC-ASKED(2)
     MOVE 0.2158591 TO MC-REC-ASKED(3)
     MOVE 1 TO MC-REC-HAS-ASKED
     CALL "MOTION-LEGS" USING MC-RECORD MC-LEGS
     MOVE "legs 59 9.3: the walking record is one leg along z" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MC-LEG-COUNT = 1 AND MC-LEG-D(1, 1) = 0 AND MC-LEG-D(1, 2) = 0 AND MC-LEG-D(1, 3) > 0.2 AND MC-LEG-END(1, 3) = 0.7158591
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE 0.75 TO MC-REC-TO(1)
     MOVE 9.5 TO MC-REC-TO(2)
     MOVE 1 TO MC-REC-TO(3)
     MOVE 0.25 TO MC-REC-ASKED(1)
     MOVE -0.5 TO MC-REC-ASKED(2)
     MOVE 0.5 TO MC-REC-ASKED(3)
     CALL "MOTION-LEGS" USING MC-RECORD MC-LEGS
     MOVE "legs 59 9.3: three components, |x| under |z|: y first (to y 9.5), then z (to z 1), then x (to x 0.75)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MC-LEG-COUNT = 3 AND MC-LEG-D(1, 2) = -0.5 AND MC-LEG-END(1, 2) = 9.5 AND MC-LEG-END(1, 3) = 0.5
       AND MC-LEG-D(2, 3) = 0.5 AND MC-LEG-END(2, 3) = 1 AND MC-LEG-END(2, 1) = 0.5
       AND MC-LEG-D(3, 1) = 0.25 AND MC-LEG-END(3, 1) = 0.75
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE 0.75 TO MC-REC-ASKED(1)
     CALL "MOTION-LEGS" USING MC-RECORD MC-LEGS
     MOVE "legs 59 9.3: the requested |x| not under |z|: x before z" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MC-LEG-COUNT = 3 AND MC-LEG-D(2, 1) = 0.25 AND MC-LEG-D(3, 3) = 0.5
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE 0 TO MC-REC-HAS-ASKED
     CALL "MOTION-LEGS" USING MC-RECORD MC-LEGS
     MOVE "legs 59 9.3: a record without a requested movement is one leg" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF MC-LEG-COUNT = 1 AND MC-LEG-D(1, 1) = 0.25 AND MC-LEG-D(1, 2) = -0.5 AND MC-LEG-D(1, 3) = 0.5 AND MC-LEG-END(1, 3) = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
*>   The cells of a leg (9.3).
     MOVE 0.3 TO MC-HALF
     MOVE 1.8 TO MC-HEIGHT
     MOVE 10.5 TO MC-END(1) MC-END(3)
     MOVE 64 TO MC-END(2)
     MOVE 0 TO MC-D(1) MC-D(3)
     MOVE -2 TO MC-D(2)
     MOVE 16 TO WS-BUDGET
     CALL "MOTION-LEG-CELLS" USING MC-LEG WS-BUDGET MC-CELLS
     MOVE "cells 59 9.3 worked long fall: the start box from the top (step 0), the walk into 65 (1) and 64 (2)" TO TL-CASE
     MOVE "10,67,10@0 10,66,10@0 10,65,10@1 10,64,10@2" TO TL-EXPECTED
     PERFORM ASSERT-CELLS
     MOVE "cells 59 9.3 worked long fall: the leg consumes 3 of the budget of 16" TO TL-CASE
     MOVE 13 TO TL-EXPECTED-N
     MOVE WS-BUDGET TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0.5 TO MC-END(1)
     MOVE 1.5 TO MC-END(3)
     MOVE 0 TO MC-D(2)
     MOVE 1 TO MC-D(3)
     MOVE 16 TO WS-BUDGET
     CALL "MOTION-LEG-CELLS" USING MC-LEG WS-BUDGET MC-CELLS
     MOVE "cells 59 9.3 straight leg (0, 0, 1): the start box upward (step 0), the cells the walk enters (step 1)" TO TL-CASE
     MOVE "0,64,0@0 0,65,0@0 0,64,1@1 0,65,1@1" TO TL-EXPECTED
     PERFORM ASSERT-CELLS
     MOVE "cells 59 9.3 straight leg (0, 0, 1): consumes 2" TO TL-CASE
     MOVE 14 TO TL-EXPECTED-N
     MOVE WS-BUDGET TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO WS-BUDGET
     CALL "MOTION-LEG-CELLS" USING MC-LEG WS-BUDGET MC-CELLS
     MOVE "cells 59 9.3 budget: with 1 left a cell of step 1 ends the traversal" TO TL-CASE
     MOVE "0,64,0@0 0,65,0@0" TO TL-EXPECTED
     PERFORM ASSERT-CELLS
     MOVE "cells 59 9.3 budget: that leg consumes 1" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BUDGET TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1.5 TO MC-END(1)
     MOVE 1.6 TO MC-END(3)
     MOVE 1 TO MC-D(1)
     MOVE 16 TO WS-BUDGET
     CALL "MOTION-LEG-CELLS" USING MC-LEG WS-BUDGET MC-CELLS
     MOVE "cells 59 9.3 diagonal leg (1, 0, 1): corner (1, -1, -1); x is crossed first, each block of cells in the order y, x, z" TO TL-CASE
     MOVE "0,64,0@0 0,65,0@0 0,64,1@1 1,64,0@1 1,64,1@1 0,65,1@1 1,65,0@1 1,65,1@1" TO TL-EXPECTED
     PERFORM ASSERT-CELLS
     MOVE "cells 59 9.3 diagonal leg: the second walk step lists no new cell: the leg consumes 2" TO TL-CASE
     MOVE 14 TO TL-EXPECTED-N
     MOVE WS-BUDGET TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0.5 TO MC-END(1)
     MOVE 0.9 TO MC-END(3)
     MOVE 0 TO MC-D(1) MC-D(3)
     MOVE 16 TO WS-BUDGET
     CALL "MOTION-LEG-CELLS" USING MC-LEG WS-BUDGET MC-CELLS
     MOVE "cells 59 9.3 short leg: x fastest, then y, then z, all step 0" TO TL-CASE
     MOVE "0,64,0@0 0,65,0@0 0,64,1@0 0,65,1@0" TO TL-EXPECTED
     PERFORM ASSERT-CELLS
     MOVE "cells 59 9.3 short leg: consumes 1" TO TL-CASE
     MOVE 15 TO TL-EXPECTED-N
     MOVE WS-BUDGET TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 ASSERT-CELLS.
     MOVE SPACES TO WS-TEXT
     MOVE 1 TO WS-P
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MC-COUNT OR WS-I > 12
         MOVE MC-X(WS-I) TO WS-ED
         STRING FUNCTION TRIM(WS-ED) "," DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-P
         MOVE MC-Y(WS-I) TO WS-ED
         STRING FUNCTION TRIM(WS-ED) "," DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-P
         MOVE MC-Z(WS-I) TO WS-ED
         STRING FUNCTION TRIM(WS-ED) "@" DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-P
         MOVE MC-STEP(WS-I) TO WS-ED
         STRING FUNCTION TRIM(WS-ED) " " DELIMITED BY SIZE INTO WS-TEXT WITH POINTER WS-P
     END-PERFORM
     MOVE "T" TO TL-MODE
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-RECORDS.
 COPY TESTSTATE.
 COPY MOWORLD.
