*> The block effect pass of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 3;
*> docs/protocol/59-player-movement-simulation.md section 9).
*>   MOTION-BLOCKS        the pass of a tick (9.1): not for a spectator; the records of the tick (MOTION-PASS-RECORDS), each cut
*>                        into legs (MOTION-LEGS) whose cells are listed in order (MOTION-LEG-CELLS) under a budget of 16 steps a
*>                        record; all records are consumed.
*>   MOTION-PASS-RECORDS  the records the pass works on (9.2).
*>   MOTION-LEGS          the straight legs of a record (9.3).
*>   MOTION-LEG-CELLS     the cells of one leg with their step numbers (9.3): the short leg, else the start box, the corner walk
*>                        and the end box. MOTION-CELLS-ADD appends a block of cells in directional order.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CELLS-ADD.
*> USING a block of cells (x0, x1, y0, y1, z0, z1 as BINARY-LONG), the leg's vector (three FLOAT-LONG), a step number, the budget
*> left (BINARY-LONG), the cell list: appends the cells of the block that are not listed yet in directional order (outermost y,
*> middle x when |d.x| is not under |d.z|, else z, innermost the other; an axis runs upward when its component is not negative),
*> each with the step number. A new cell whose step number is at or above the budget ends the traversal (MC-ENDED 1).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-NY                  BINARY-LONG.
 01 WS-NA                  BINARY-LONG.
 01 WS-NB                  BINARY-LONG.
 01 WS-IY                  BINARY-LONG.
 01 WS-IA                  BINARY-LONG.
 01 WS-IB                  BINARY-LONG.
 01 WS-IX                  BINARY-LONG.
 01 WS-IZ                  BINARY-LONG.
 01 WS-XMID                BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 LINKAGE SECTION.
 01 L-RANGE.
    05 L-X0                BINARY-LONG.
    05 L-X1                BINARY-LONG.
    05 L-Y0                BINARY-LONG.
    05 L-Y1                BINARY-LONG.
    05 L-Z0                BINARY-LONG.
    05 L-Z1                BINARY-LONG.
 01 L-VECTOR.
    05 L-D                 FLOAT-LONG OCCURS 3 TIMES.
 01 L-STEP                 BINARY-LONG.
 01 L-BUDGET               BINARY-LONG.
 COPY CTMCELLS.
 PROCEDURE DIVISION USING L-RANGE L-VECTOR L-STEP L-BUDGET MC-CELLS.
     MOVE 0 TO WS-XMID
     IF FUNCTION ABS(L-D(1)) >= FUNCTION ABS(L-D(3))
         MOVE 1 TO WS-XMID
     END-IF
     COMPUTE WS-NY = L-Y1 - L-Y0 + 1
     COMPUTE WS-NA = L-Z1 - L-Z0 + 1
     COMPUTE WS-NB = L-X1 - L-X0 + 1
     IF WS-XMID = 1
         COMPUTE WS-NA = L-X1 - L-X0 + 1
         COMPUTE WS-NB = L-Z1 - L-Z0 + 1
     END-IF
     PERFORM VARYING WS-IY FROM 0 BY 1 UNTIL WS-IY >= WS-NY OR MC-ENDED = 1
         COMPUTE WS-Y = L-Y0 + WS-IY
         IF L-D(2) < 0
             COMPUTE WS-Y = L-Y1 - WS-IY
         END-IF
         PERFORM VARYING WS-IA FROM 0 BY 1 UNTIL WS-IA >= WS-NA OR MC-ENDED = 1
             PERFORM VARYING WS-IB FROM 0 BY 1 UNTIL WS-IB >= WS-NB OR MC-ENDED = 1
                 MOVE WS-IB TO WS-IX
                 MOVE WS-IA TO WS-IZ
                 IF WS-XMID = 1
                     MOVE WS-IA TO WS-IX
                     MOVE WS-IB TO WS-IZ
                 END-IF
                 COMPUTE WS-X = L-X0 + WS-IX
                 IF L-D(1) < 0
                     COMPUTE WS-X = L-X1 - WS-IX
                 END-IF
                 COMPUTE WS-Z = L-Z0 + WS-IZ
                 IF L-D(3) < 0
                     COMPUTE WS-Z = L-Z1 - WS-IZ
                 END-IF
                 MOVE 0 TO WS-FOUND
                 PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MC-COUNT OR WS-FOUND = 1
                     IF MC-X(WS-I) = WS-X AND MC-Y(WS-I) = WS-Y AND MC-Z(WS-I) = WS-Z
                         MOVE 1 TO WS-FOUND
                     END-IF
                 END-PERFORM
                 IF WS-FOUND = 0
                     IF L-STEP >= L-BUDGET OR MC-COUNT >= MC-MAX-CELLS
                         MOVE 1 TO MC-ENDED
                     ELSE
                         ADD 1 TO MC-COUNT
                         MOVE WS-X TO MC-X(MC-COUNT)
                         MOVE WS-Y TO MC-Y(MC-COUNT)
                         MOVE WS-Z TO MC-Z(MC-COUNT)
                         MOVE L-STEP TO MC-STEP(MC-COUNT)
                         COMPUTE MC-MAX-STEP = FUNCTION MAX(MC-MAX-STEP, L-STEP)
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-CELLS-ADD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-LEG-CELLS.
*> USING a leg (MC-LEG), the budget left of its record (BINARY-LONG, in and out), the cell list out: 59 section 9.3 for one leg.
*> E is the box at the leg's end shrunk by 9.999999747378752E-6 on every side, S is E moved back by the vector. A short leg
*> (squared length under the square of that constant): the cells of E, x fastest, then y, then z, step 0. Otherwise the cells of
*> S (step 0), the corner walk (steps from 1), the cells of E (the last walk step + 1). The leg takes the highest step number it
*> listed plus 1 off the budget.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-EPS                 FLOAT-LONG VALUE 9.999999747378752E-6.
 01 WS-BIG                 FLOAT-LONG VALUE 1.0E300.
 01 WS-MIN.
    05 WS-LO               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-MAX.
    05 WS-HI               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-LEN2                FLOAT-LONG.
 01 WS-RANGE.
    05 WS-R                BINARY-LONG OCCURS 6 TIMES.
 01 WS-ZERO-D.
    05 WS-ZD               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-VECTOR.
    05 WS-DV               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 01 WS-STEP                BINARY-LONG.
 01 WS-SIGNS.
    05 WS-S                BINARY-LONG OCCURS 3 TIMES.
 01 WS-CORNER.
    05 WS-C                BINARY-LONG OCCURS 3 TIMES.
 01 WS-ABS.
    05 WS-AD               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-P0S.
    05 WS-P0               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-WALK.
    05 WS-W OCCURS 3 TIMES.
       10 WS-CELL          BINARY-LONG.
       10 WS-DIR           BINARY-LONG.
       10 WS-INC           FLOAT-LONG.
       10 WS-PARAM         FLOAT-LONG.
 01 WS-FRAC                FLOAT-LONG.
 01 WS-T                   FLOAT-LONG.
 01 WS-POINT               FLOAT-LONG.
 01 WS-OPP                 BINARY-LONG.
 01 WS-DONE                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMCELLS.
 01 L-BUDGET               BINARY-LONG.
 PROCEDURE DIVISION USING MC-LEG L-BUDGET MC-CELLS.
     MOVE 0 TO MC-COUNT MC-ENDED
     MOVE -1 TO MC-MAX-STEP
     COMPUTE WS-LO(1) = MC-END(1) - MC-HALF + WS-EPS
     COMPUTE WS-HI(1) = MC-END(1) + MC-HALF - WS-EPS
     COMPUTE WS-LO(2) = MC-END(2) + WS-EPS
     COMPUTE WS-HI(2) = MC-END(2) + MC-HEIGHT - WS-EPS
     COMPUTE WS-LO(3) = MC-END(3) - MC-HALF + WS-EPS
     COMPUTE WS-HI(3) = MC-END(3) + MC-HALF - WS-EPS
     COMPUTE WS-LEN2 = MC-D(1) * MC-D(1) + MC-D(2) * MC-D(2) + MC-D(3) * MC-D(3)
     IF WS-LEN2 < WS-EPS * WS-EPS
*>       The short leg: z outermost, then y, x fastest: one block of cells per z.
         PERFORM VARYING WS-B FROM FUNCTION INTEGER(WS-LO(3)) BY 1 UNTIL WS-B > FUNCTION INTEGER(WS-HI(3)) OR MC-ENDED = 1
             COMPUTE WS-R(1) = FUNCTION INTEGER(WS-LO(1))
             COMPUTE WS-R(2) = FUNCTION INTEGER(WS-HI(1))
             COMPUTE WS-R(3) = FUNCTION INTEGER(WS-LO(2))
             COMPUTE WS-R(4) = FUNCTION INTEGER(WS-HI(2))
             MOVE WS-B TO WS-R(5) WS-R(6)
             MOVE 0 TO WS-ZD(1) WS-ZD(2) WS-ZD(3) WS-STEP
             CALL "MOTION-CELLS-ADD" USING WS-RANGE WS-ZERO-D WS-STEP L-BUDGET MC-CELLS
         END-PERFORM
         COMPUTE L-BUDGET = L-BUDGET - MC-MAX-STEP - 1
         GOBACK
     END-IF
*>   (a) The cells of S.
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         MOVE MC-D(WS-A) TO WS-DV(WS-A)
         COMPUTE WS-R(WS-A * 2 - 1) = FUNCTION INTEGER(WS-LO(WS-A) - MC-D(WS-A))
         COMPUTE WS-R(WS-A * 2) = FUNCTION INTEGER(WS-HI(WS-A) - MC-D(WS-A))
         MOVE 1 TO WS-S(WS-A)
         IF MC-D(WS-A) < 0
             MOVE -1 TO WS-S(WS-A)
         END-IF
         COMPUTE WS-AD(WS-A) = FUNCTION ABS(MC-D(WS-A))
     END-PERFORM
     MOVE 0 TO WS-STEP
     CALL "MOTION-CELLS-ADD" USING WS-RANGE WS-VECTOR WS-STEP L-BUDGET MC-CELLS
*>   (b) The corner walk: the corner by the smallest component (x before y before z on equal sizes).
     EVALUATE TRUE
         WHEN WS-AD(1) <= WS-AD(2) AND WS-AD(1) <= WS-AD(3)
             COMPUTE WS-C(1) = 0 - WS-S(1)
             COMPUTE WS-C(2) = 0 - WS-S(3)
             MOVE WS-S(2) TO WS-C(3)
         WHEN WS-AD(2) <= WS-AD(3)
             MOVE WS-S(3) TO WS-C(1)
             COMPUTE WS-C(2) = 0 - WS-S(2)
             COMPUTE WS-C(3) = 0 - WS-S(1)
         WHEN OTHER
             COMPUTE WS-C(1) = 0 - WS-S(2)
             MOVE WS-S(1) TO WS-C(2)
             COMPUTE WS-C(3) = 0 - WS-S(3)
     END-EVALUATE
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         MOVE WS-HI(WS-A) TO WS-P0(WS-A)
         IF WS-C(WS-A) < 0
             MOVE WS-LO(WS-A) TO WS-P0(WS-A)
         END-IF
         COMPUTE WS-P0(WS-A) = WS-P0(WS-A) - MC-D(WS-A)
         COMPUTE WS-CELL(WS-A) = FUNCTION INTEGER(WS-P0(WS-A))
         COMPUTE WS-FRAC = WS-P0(WS-A) - WS-CELL(WS-A)
         EVALUATE TRUE
             WHEN MC-D(WS-A) > 0
                 MOVE 1 TO WS-DIR(WS-A)
                 COMPUTE WS-INC(WS-A) = 1 / MC-D(WS-A)
                 COMPUTE WS-PARAM(WS-A) = WS-INC(WS-A) * (1 - WS-FRAC)
             WHEN MC-D(WS-A) < 0
                 MOVE -1 TO WS-DIR(WS-A)
                 COMPUTE WS-INC(WS-A) = -1 / MC-D(WS-A)
                 COMPUTE WS-PARAM(WS-A) = WS-INC(WS-A) * WS-FRAC
             WHEN OTHER
                 MOVE 0 TO WS-DIR(WS-A)
                 MOVE WS-BIG TO WS-INC(WS-A)
                 COMPUTE WS-PARAM(WS-A) = WS-INC(WS-A) * WS-FRAC
         END-EVALUATE
     END-PERFORM
     MOVE 0 TO WS-DONE
     PERFORM UNTIL WS-DONE = 1 OR MC-ENDED = 1
         IF WS-PARAM(1) - 1 > 0 AND WS-PARAM(2) - 1 > 0 AND WS-PARAM(3) - 1 > 0
             MOVE 1 TO WS-DONE
         ELSE
*>           The axis with the smallest parameter; on a tie z wins over y and y over x.
             EVALUATE TRUE
                 WHEN WS-PARAM(3) <= WS-PARAM(2) AND WS-PARAM(3) <= WS-PARAM(1)
                     MOVE 3 TO WS-B
                 WHEN WS-PARAM(2) <= WS-PARAM(1)
                     MOVE 2 TO WS-B
                 WHEN OTHER
                     MOVE 1 TO WS-B
             END-EVALUATE
             MOVE WS-PARAM(WS-B) TO WS-T
             ADD WS-DIR(WS-B) TO WS-CELL(WS-B)
             COMPUTE WS-PARAM(WS-B) = WS-PARAM(WS-B) + WS-INC(WS-B)
*>           The cell entered counts when the segment reaches it.
             IF WS-T - 1 <= 0
                 ADD 1 TO WS-STEP
                 PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                     COMPUTE WS-POINT = WS-P0(WS-A) + MC-D(WS-A) * WS-T
                     COMPUTE WS-POINT = FUNCTION MAX(WS-CELL(WS-A) + WS-EPS, FUNCTION MIN(WS-CELL(WS-A) + 1 - WS-EPS, WS-POINT))
                     COMPUTE WS-OPP = FUNCTION INTEGER(WS-POINT - (WS-HI(WS-A) - WS-LO(WS-A)) * WS-C(WS-A))
                     COMPUTE WS-R(WS-A * 2 - 1) = FUNCTION MIN(WS-CELL(WS-A), WS-OPP)
                     COMPUTE WS-R(WS-A * 2) = FUNCTION MAX(WS-CELL(WS-A), WS-OPP)
                 END-PERFORM
                 CALL "MOTION-CELLS-ADD" USING WS-RANGE WS-VECTOR WS-STEP L-BUDGET MC-CELLS
             END-IF
         END-IF
     END-PERFORM
*>   (c) The cells of E.
     IF MC-ENDED = 0
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             COMPUTE WS-R(WS-A * 2 - 1) = FUNCTION INTEGER(WS-LO(WS-A))
             COMPUTE WS-R(WS-A * 2) = FUNCTION INTEGER(WS-HI(WS-A))
         END-PERFORM
         ADD 1 TO WS-STEP
         CALL "MOTION-CELLS-ADD" USING WS-RANGE WS-VECTOR WS-STEP L-BUDGET MC-CELLS
     END-IF
     COMPUTE L-BUDGET = L-BUDGET - MC-MAX-STEP - 1
     GOBACK.
 END PROGRAM MOTION-LEG-CELLS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-LEGS.
*> USING a movement record, the legs out: 59 section 9.3: a record with a requested movement and a displacement other than zero
*> is cut into one straight leg per non-zero component of the displacement, y first, then z before x when the requested |x| is
*> under the requested |z|, else x before z; any other record is one leg.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-DISP.
    05 WS-D                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-ORDER.
    05 WS-O                BINARY-LONG OCCURS 3 TIMES.
 01 WS-POS.
    05 WS-P                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMCELLS.
 PROCEDURE DIVISION USING MC-RECORD MC-LEGS.
     INITIALIZE MC-LEGS
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         COMPUTE WS-D(WS-A) = MC-REC-TO(WS-A) - MC-REC-FROM(WS-A)
         MOVE MC-REC-FROM(WS-A) TO WS-P(WS-A)
     END-PERFORM
     IF MC-REC-HAS-ASKED = 0 OR (WS-D(1) = 0 AND WS-D(2) = 0 AND WS-D(3) = 0)
         MOVE 1 TO MC-LEG-COUNT
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             MOVE MC-REC-TO(WS-A) TO MC-LEG-END(1, WS-A)
             MOVE WS-D(WS-A) TO MC-LEG-D(1, WS-A)
         END-PERFORM
         GOBACK
     END-IF
     MOVE 2 TO WS-O(1)
     MOVE 1 TO WS-O(2)
     MOVE 3 TO WS-O(3)
     IF FUNCTION ABS(MC-REC-ASKED(1)) < FUNCTION ABS(MC-REC-ASKED(3))
         MOVE 3 TO WS-O(2)
         MOVE 1 TO WS-O(3)
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         MOVE WS-O(WS-I) TO WS-A
         IF WS-D(WS-A) NOT = 0
             ADD 1 TO MC-LEG-COUNT
             COMPUTE WS-P(WS-A) = WS-P(WS-A) + WS-D(WS-A)
             MOVE WS-P(1) TO MC-LEG-END(MC-LEG-COUNT, 1)
             MOVE WS-P(2) TO MC-LEG-END(MC-LEG-COUNT, 2)
             MOVE WS-P(3) TO MC-LEG-END(MC-LEG-COUNT, 3)
             MOVE WS-D(WS-A) TO MC-LEG-D(MC-LEG-COUNT, WS-A)
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-LEGS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-PASS-RECORDS.
*> USING the motion state: the records the pass works on (59 section 9.2). With no record of the tick: one record from the
*> position at the start of the tick (MO-TICK-X, -Y, -Z) to the position, without a requested movement. Else, when the position
*> is more than 1.0E-5 from the last record's end (squared distance above 9.999999439624929E-11), one more such record from that end.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-LIMIT               FLOAT-LONG VALUE 9.999999439624929E-11.
 01 WS-D2                  FLOAT-LONG.
 01 WS-N                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 PROCEDURE DIVISION USING MO-STATE.
     IF MO-REC-COUNT = 0
         MOVE 1 TO MO-REC-COUNT
         INITIALIZE MO-REC(1)
         MOVE MO-TICK-X TO MO-REC-FROM(1, 1)
         MOVE MO-TICK-Y TO MO-REC-FROM(1, 2)
         MOVE MO-TICK-Z TO MO-REC-FROM(1, 3)
         MOVE MO-X TO MO-REC-TO(1, 1)
         MOVE MO-Y TO MO-REC-TO(1, 2)
         MOVE MO-Z TO MO-REC-TO(1, 3)
         GOBACK
     END-IF
     MOVE MO-REC-COUNT TO WS-N
     COMPUTE WS-D2 = (MO-X - MO-REC-TO(WS-N, 1)) ** 2 + (MO-Y - MO-REC-TO(WS-N, 2)) ** 2 + (MO-Z - MO-REC-TO(WS-N, 3)) ** 2
     IF WS-D2 - WS-LIMIT > 0 AND MO-REC-COUNT < MO-MAX-RECORDS
         ADD 1 TO MO-REC-COUNT
         INITIALIZE MO-REC(MO-REC-COUNT)
         MOVE MO-REC-TO(WS-N, 1) TO MO-REC-FROM(MO-REC-COUNT, 1)
         MOVE MO-REC-TO(WS-N, 2) TO MO-REC-FROM(MO-REC-COUNT, 2)
         MOVE MO-REC-TO(WS-N, 3) TO MO-REC-FROM(MO-REC-COUNT, 3)
         MOVE MO-X TO MO-REC-TO(MO-REC-COUNT, 1)
         MOVE MO-Y TO MO-REC-TO(MO-REC-COUNT, 2)
         MOVE MO-Z TO MO-REC-TO(MO-REC-COUNT, 3)
     END-IF
     GOBACK.
 END PROGRAM MOTION-PASS-RECORDS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-BLOCKS.
*> USING the motion state, the world access: the block effect pass (59 section 9.1), not for a spectator: the records of the tick,
*> each with a budget of 16 steps shared by its legs, the cells of every leg listed in the order of section 9.3; all records are
*> consumed.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMCELLS.
 01 WS-R                   BINARY-LONG.
 01 WS-L                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-BUDGET              BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     IF MO-SPECTATOR = 1
         MOVE 0 TO MO-REC-COUNT
         GOBACK
     END-IF
     CALL "MOTION-PASS-RECORDS" USING MO-STATE
     CALL "MOTION-POSE-BOX" USING MO-POSE MC-HALF MC-HEIGHT
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > MO-REC-COUNT
         MOVE MO-REC(WS-R) TO MC-RECORD
         CALL "MOTION-LEGS" USING MC-RECORD MC-LEGS
         MOVE 16 TO WS-BUDGET
         PERFORM VARYING WS-L FROM 1 BY 1 UNTIL WS-L > MC-LEG-COUNT OR WS-BUDGET <= 0
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                 MOVE MC-LEG-END(WS-L, WS-A) TO MC-END(WS-A)
                 MOVE MC-LEG-D(WS-L, WS-A) TO MC-D(WS-A)
             END-PERFORM
             CALL "MOTION-LEG-CELLS" USING MC-LEG WS-BUDGET MC-CELLS
         END-PERFORM
     END-PERFORM
     MOVE 0 TO MO-REC-COUNT
     GOBACK.
 END PROGRAM MOTION-BLOCKS.
