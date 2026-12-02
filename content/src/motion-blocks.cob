*> The block effect pass of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 3;
*> docs/protocol/59-player-movement-simulation.md section 9).
*>   MOTION-BLOCKS-ONCE   the pass at once over one given movement, the latest record dropped (9.2).
*>   MOTION-BLOCKS        the pass of a tick (9.1): not for a spectator; the records of the tick (MOTION-PASS-RECORDS), each cut
*>                        into legs (MOTION-LEGS) whose cells are listed in order (MOTION-LEG-CELLS) under a budget of 16 steps a
*>                        record, each listed cell given to MOTION-CELL-HOOK once a pass; a record whose budget is used up has
*>                        the cells of its end box tested once more (39 section 2.2a); all records are consumed.
*>   MOTION-CELL-HOOK     the inside hook of one cell (9.4, 10.2): cobweb (Weaving: 44 part x1 section 2.4), berry bush, powder
*>                        snow, bubble column, the honey slide (10.4).
*>   MOTION-GEYSER        the launch of an erupting or continuous potent_sulfur block (31 part 8 section 9.6; 59 section 10.5),
*>                        called by the block entity phase for each such block.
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
 PROGRAM-ID. MOTION-CELL-HOOK.
*> USING the motion state, the world access, block x, y, z, the state of the cell, precise (1 or 0), all BINARY-LONG: the inside
*> hook of the cell's block (59 section 10.2), by BSH-INSIDE. The entity-inside shape of each of these blocks is the whole cell
*> (the default of 39 section 2.2a), so a listed cell is a touched cell.
*>   cobweb         not flying: the stuck multiplier (0.25, 0.05000000074505806, 0.25), with Weaving (0.5, 0.25, 0.5); fall distance 0.
*>   berry bush     not flying: (0.8, 0.75, 0.8); fall distance 0.
*>   powder snow    in-powder-snow-now (MO-SNOW-NOW) is set, also when flying (nothing in the pass reads it, so setting it here
*>                  is setting it after the pass); not flying and the block of the feet is powder snow:
*>                  (0.8999999761581421, 1.5, 0.8999999761581421); fall distance 0.
*>   bubble column  precise and not flying: the cell is a surface cell when the cell above has an empty collision shape and no
*>                  fluid; vy by the table of 10.2; an inside cell resets the fall distance.
*>   honey          the slide of 59 section 10.4, with old(vy) = vy / 0.9800000190734863 + 0.08 and new(w) = (w - 0.08) x
*>                  0.9800000190734863: not on ground, the feet at or under the cell's y + 0.9375 - 1.0E-7, old(vy) under -0.08
*>                  and the centre past 0.4375 + the half width from the cell's centre line on x or on z. Then with old(vy)
*>                  under -0.13 the horizontal velocity is multiplied by -0.05 / old(vy); vy = new(-0.05); fall distance 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-KIND                BINARY-LONG.
 01 WS-FX                  BINARY-LONG.
 01 WS-FY                  BINARY-LONG.
 01 WS-FZ                  BINARY-LONG.
 01 WS-FEET                BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-UP-Y                BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-FLUID               BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-SOLID               BINARY-LONG.
 01 WS-SURFACE             BINARY-LONG.
 01 WS-DRAG                FLOAT-LONG VALUE 0.9800000190734863.
 01 WS-OLD                 FLOAT-LONG.
 01 WS-K                   FLOAT-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-SIDE                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 01 L-PRECISE              BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-X L-Y L-Z L-STATE L-PRECISE.
     MOVE BSH-INSIDE(L-STATE + 1) TO WS-KIND
     IF WS-KIND = 4
         COMPUTE WS-OLD = MO-VY / WS-DRAG + 0.08
         CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
         MOVE 0 TO WS-SIDE
         IF FUNCTION ABS(L-X + 0.5 - MO-X) + 0.0000001 - 0.4375 - WS-HALF > 0
             MOVE 1 TO WS-SIDE
         END-IF
         IF FUNCTION ABS(L-Z + 0.5 - MO-Z) + 0.0000001 - 0.4375 - WS-HALF > 0
             MOVE 1 TO WS-SIDE
         END-IF
         IF MO-ON-GROUND = 0 AND MO-Y - L-Y - 0.9375 + 0.0000001 <= 0 AND WS-OLD + 0.08 < 0 AND WS-SIDE = 1
             IF WS-OLD + 0.13 < 0
                 COMPUTE WS-K = -0.05 / WS-OLD
                 COMPUTE MO-VX = MO-VX * WS-K
                 COMPUTE MO-VZ = MO-VZ * WS-K
             END-IF
             COMPUTE MO-VY = (-0.05 - 0.08) * WS-DRAG
             MOVE 0 TO MO-FALL-DISTANCE
         END-IF
         GOBACK
     END-IF
     IF WS-KIND = 3
         MOVE 1 TO MO-SNOW-NOW
     END-IF
     IF MO-FLYING = 1
         GOBACK
     END-IF
     EVALUATE WS-KIND
         WHEN 1
             MOVE 0.25 TO MO-STUCK-X MO-STUCK-Z
             MOVE 0.05000000074505806 TO MO-STUCK-Y
             IF MO-WEAVING = 1
                 MOVE 0.5 TO MO-STUCK-X MO-STUCK-Z
                 MOVE 0.25 TO MO-STUCK-Y
             END-IF
             MOVE 0 TO MO-FALL-DISTANCE
         WHEN 2
             MOVE 0.8 TO MO-STUCK-X MO-STUCK-Z
             MOVE 0.75 TO MO-STUCK-Y
             MOVE 0 TO MO-FALL-DISTANCE
         WHEN 3
             COMPUTE WS-FX = FUNCTION INTEGER(MO-X)
             COMPUTE WS-FY = FUNCTION INTEGER(MO-Y)
             COMPUTE WS-FZ = FUNCTION INTEGER(MO-Z)
             CALL "MOTION-CELL-STATE" USING MW-WORLD WS-FX WS-FY WS-FZ WS-FEET WS-LOADED
             IF BSH-INSIDE(WS-FEET + 1) = 3
                 MOVE 0.8999999761581421 TO MO-STUCK-X MO-STUCK-Z
                 MOVE 1.5 TO MO-STUCK-Y
                 MOVE 0 TO MO-FALL-DISTANCE
             END-IF
         WHEN 5
         WHEN 6
             IF L-PRECISE = 1
                 COMPUTE WS-UP-Y = L-Y + 1
                 MOVE 0 TO WS-SURFACE
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD L-X WS-UP-Y L-Z WS-SHAPE WS-OFFS
                 CALL "MOTION-CELL-FLUID" USING MW-WORLD L-X WS-UP-Y L-Z WS-FLUID WS-LEVEL WS-SOLID
                 IF WS-SHAPE = 0 AND WS-FLUID = 0
                     MOVE 1 TO WS-SURFACE
                 END-IF
                 EVALUATE TRUE
                     WHEN WS-KIND = 5 AND WS-SURFACE = 1
                         COMPUTE MO-VY = FUNCTION MIN(1.8, MO-VY + 0.1)
                     WHEN WS-KIND = 5
                         COMPUTE MO-VY = FUNCTION MIN(0.7, MO-VY + 0.06)
                         MOVE 0 TO MO-FALL-DISTANCE
                     WHEN WS-SURFACE = 1
                         COMPUTE MO-VY = FUNCTION MAX(-0.9, MO-VY - 0.03)
                     WHEN OTHER
                         COMPUTE MO-VY = FUNCTION MAX(-0.3, MO-VY - 0.03)
                         MOVE 0 TO MO-FALL-DISTANCE
                 END-EVALUATE
             END-IF
     END-EVALUATE
     GOBACK.
 END PROGRAM MOTION-CELL-HOOK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-BLOCKS.
*> USING the motion state, the world access: the block effect pass of the player's tick (59 section 9.1), not for a spectator: the
*> records of the tick (MOTION-PASS-RECORDS) are given to MOTION-BLOCKS-PASS. The pass of the tick also starts a new game tick for
*> the piston accumulators (30 part 3 section 8.3: they are zero again; MO-PISTON-TIME counts the passes): it runs once a tick on
*> both sides, before the block entity phase of the client and after the one of the server.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     MOVE 0 TO MO-PISTON-X MO-PISTON-Y MO-PISTON-Z
     ADD 1 TO MO-PISTON-TIME
     IF MO-SPECTATOR = 1
         MOVE 0 TO MO-REC-COUNT
         GOBACK
     END-IF
     CALL "MOTION-PASS-RECORDS" USING MO-STATE
     CALL "MOTION-BLOCKS-PASS" USING MO-STATE MW-WORLD
     GOBACK.
 END PROGRAM MOTION-BLOCKS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-BLOCKS-ONCE.
*> USING the motion state, the world access, a start and an end position (3 FLOAT-LONG each): the block effect pass at once over
*> one movement (59 section 9.2; a piston's move, 30 part 3 section 8.3): the whole pass (step-on when on the ground, then the
*> inside pass) over one record from the start to the end without a requested movement, and then the latest stored movement
*> record is dropped (the one the move added, or with none the latest earlier one); the other records stay for the tick's pass.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KEEP-COUNT          BINARY-LONG.
 01 WS-KEEP.
    05 WS-KEEP-REC         PIC X(128) OCCURS 8 TIMES.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-FROM.
    05 L-F                 FLOAT-LONG OCCURS 3 TIMES.
 01 L-TO.
    05 L-T                 FLOAT-LONG OCCURS 3 TIMES.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-FROM L-TO.
     COMPUTE WS-KEEP-COUNT = FUNCTION MAX(0, MO-REC-COUNT - 1)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-KEEP-COUNT
         MOVE MO-REC(WS-I) TO WS-KEEP-REC(WS-I)
     END-PERFORM
     IF MO-SPECTATOR = 0
         MOVE 1 TO MO-REC-COUNT
         INITIALIZE MO-REC(1)
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
             MOVE L-F(WS-I) TO MO-REC-FROM(1, WS-I)
             MOVE L-T(WS-I) TO MO-REC-TO(1, WS-I)
         END-PERFORM
         CALL "MOTION-BLOCKS-PASS" USING MO-STATE MW-WORLD
     END-IF
     MOVE WS-KEEP-COUNT TO MO-REC-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-KEEP-COUNT
         MOVE WS-KEEP-REC(WS-I) TO MO-REC(WS-I)
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-BLOCKS-ONCE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-BLOCKS-PASS.
*> USING the motion state, the world access: the pass of 59 section 9.1 over the stored records. First, on ground, the
*> step-on rule of the block at the legacy cell (BSH-STEP 1, the slime block of section 10.3: with |vy| under 0.1 and shift not
*> held vx and vz are multiplied by 0.4 + |vy| x 0.2). Then the records of the tick,
*> each with a budget of 16 steps shared by its legs, the cells of every leg listed in the order of section 9.3 and given to
*> MOTION-CELL-HOOK: air is skipped, a cell with a block is processed once a pass (39 section 2.2a). Precise (9.4): the leg is
*> longer than 0.99999 (squared length above the square of 0.9999900000002526) or the cell is one of the box at the leg's end.
*> A record whose budget is used up has the cells of the box at its end tested once more. All records are consumed.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMCELLS.
 01 WS-EPS                 FLOAT-LONG VALUE 9.999999747378752E-6.
 01 WS-LONG                FLOAT-LONG VALUE 0.9999900000002526.
 01 WS-R                   BINARY-LONG.
 01 WS-L                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-BUDGET              BINARY-LONG.
 01 WS-EXTRA               BINARY-LONG.
 01 WS-LEN2                FLOAT-LONG.
 01 WS-FAR                 BINARY-LONG.
 01 WS-PRECISE             BINARY-LONG.
 01 WS-SEEN                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-LEGACY              BINARY-LONG VALUE 1.
 01 WS-FACTOR              FLOAT-LONG.
 01 WS-TENTH               FLOAT-LONG VALUE 0.1.
 01 WS-OVER                FLOAT-LONG.
 COPY CTBSHAPE.
 01 WS-E-RANGE.
    05 WS-E-LO             BINARY-LONG OCCURS 3 TIMES.
    05 WS-E-HI             BINARY-LONG OCCURS 3 TIMES.
 01 WS-VISITED.
    05 WS-VN               BINARY-LONG.
    05 WS-VC OCCURS 512 TIMES.
       10 WS-VX            BINARY-LONG.
       10 WS-VY            BINARY-LONG.
       10 WS-VZ            BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     IF MO-ON-GROUND = 1
         CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-LEGACY WS-CX WS-CY WS-CZ
         CALL "MOTION-CELL-STATE" USING MW-WORLD WS-CX WS-CY WS-CZ WS-STATE WS-LOADED
         COMPUTE WS-OVER = FUNCTION ABS(MO-VY) - WS-TENTH
         IF BSH-STEP(WS-STATE + 1) = 1 AND WS-OVER < 0 AND MO-SHIFT = 0
             COMPUTE WS-FACTOR = 0.4 + FUNCTION ABS(MO-VY) * 0.2
             COMPUTE MO-VX = MO-VX * WS-FACTOR
             COMPUTE MO-VZ = MO-VZ * WS-FACTOR
         END-IF
     END-IF
     CALL "MOTION-POSE-BOX" USING MO-POSE MC-HALF MC-HEIGHT
     MOVE 0 TO WS-VN
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > MO-REC-COUNT
         MOVE MO-REC(WS-R) TO MC-RECORD
         CALL "MOTION-LEGS" USING MC-RECORD MC-LEGS
         MOVE 16 TO WS-BUDGET
         MOVE 0 TO WS-EXTRA
         PERFORM VARYING WS-L FROM 1 BY 1 UNTIL WS-L > MC-LEG-COUNT + WS-EXTRA
             IF WS-L > MC-LEG-COUNT
*>               The budget is used up: a leg of no length at the record's end.
                 PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                     MOVE MC-REC-TO(WS-A) TO MC-END(WS-A)
                     MOVE 0 TO MC-D(WS-A)
                 END-PERFORM
                 MOVE 16 TO WS-BUDGET
             ELSE
                 PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                     MOVE MC-LEG-END(WS-L, WS-A) TO MC-END(WS-A)
                     MOVE MC-LEG-D(WS-L, WS-A) TO MC-D(WS-A)
                 END-PERFORM
             END-IF
             IF WS-BUDGET > 0
                 COMPUTE WS-LEN2 = MC-D(1) * MC-D(1) + MC-D(2) * MC-D(2) + MC-D(3) * MC-D(3)
                 MOVE 0 TO WS-FAR
                 IF WS-LEN2 - WS-LONG * WS-LONG > 0
                     MOVE 1 TO WS-FAR
                 END-IF
                 COMPUTE WS-E-LO(1) = FUNCTION INTEGER(MC-END(1) - MC-HALF + WS-EPS)
                 COMPUTE WS-E-HI(1) = FUNCTION INTEGER(MC-END(1) + MC-HALF - WS-EPS)
                 COMPUTE WS-E-LO(2) = FUNCTION INTEGER(MC-END(2) + WS-EPS)
                 COMPUTE WS-E-HI(2) = FUNCTION INTEGER(MC-END(2) + MC-HEIGHT - WS-EPS)
                 COMPUTE WS-E-LO(3) = FUNCTION INTEGER(MC-END(3) - MC-HALF + WS-EPS)
                 COMPUTE WS-E-HI(3) = FUNCTION INTEGER(MC-END(3) + MC-HALF - WS-EPS)
                 CALL "MOTION-LEG-CELLS" USING MC-LEG WS-BUDGET MC-CELLS
                 PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MC-COUNT
                     MOVE MC-X(WS-I) TO WS-CX
                     MOVE MC-Y(WS-I) TO WS-CY
                     MOVE MC-Z(WS-I) TO WS-CZ
                     CALL "MOTION-CELL-STATE" USING MW-WORLD WS-CX WS-CY WS-CZ WS-STATE WS-LOADED
                     IF WS-STATE NOT = 0
                         MOVE 0 TO WS-SEEN
                         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-VN OR WS-SEEN = 1
                             IF WS-VX(WS-J) = WS-CX AND WS-VY(WS-J) = WS-CY AND WS-VZ(WS-J) = WS-CZ
                                 MOVE 1 TO WS-SEEN
                             END-IF
                         END-PERFORM
                         IF WS-SEEN = 0
                             IF WS-VN < 512
                                 ADD 1 TO WS-VN
                                 MOVE WS-CX TO WS-VX(WS-VN)
                                 MOVE WS-CY TO WS-VY(WS-VN)
                                 MOVE WS-CZ TO WS-VZ(WS-VN)
                             END-IF
                             MOVE WS-FAR TO WS-PRECISE
                             IF WS-CX >= WS-E-LO(1) AND WS-CX <= WS-E-HI(1) AND WS-CY >= WS-E-LO(2) AND WS-CY <= WS-E-HI(2)
                                     AND WS-CZ >= WS-E-LO(3) AND WS-CZ <= WS-E-HI(3)
                                 MOVE 1 TO WS-PRECISE
                             END-IF
                             CALL "MOTION-CELL-HOOK" USING MO-STATE MW-WORLD WS-CX WS-CY WS-CZ WS-STATE WS-PRECISE
                         END-IF
                     END-IF
                 END-PERFORM
             END-IF
             IF WS-L = MC-LEG-COUNT AND WS-BUDGET <= 0
                 MOVE 1 TO WS-EXTRA
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE 0 TO MO-REC-COUNT
     GOBACK.
 END PROGRAM MOTION-BLOCKS-PASS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-GEYSER.
*> USING the motion state, the world access, the block x, y, z of a potent_sulfur block P (BINARY-LONG): the launch entity ticker
*> of 31 part 8 section 9.6 for the Player, when the state at P has BSH-FLAG-GEYSER (erupting or continuous).
*>   The source (9.4): the cells P + 1 to P + 5 upward: a water source (BSH-FLUID 1, BSH-LEVEL 0) in a geyser-passable state
*>   (BSH-FLAG-GEYSER-PASS: an empty collision shape, so air and the water block too) is passed; the first other cell is the
*>   source cell when it is geyser-passable, else there is none; past P + 5 there is none.
*>   h = source y - P y - 1. n: the first i of 0 to 6 x h - 1 whose cell P + 1 + i is not geyser-passable, else 6 x h.
*>   The box: the cell above P stretched up by n - 1 (with n 0 down by 1). A Player who is not a spectator and whose box
*>   overlaps it: with vy above -0.5 a fall distance above 1 becomes 1 (59 section 12.2); then, not flying, with vy under
*>   0.30000001192092896 + h x 0.1, vy grows by 0.20000000298023224.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-SOURCE-Y            BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-PASS                BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-STOP                BINARY-LONG.
 01 WS-Y-LO                FLOAT-LONG.
 01 WS-Y-HI                FLOAT-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-BASE                FLOAT-LONG VALUE 0.30000001192092896.
 01 WS-FORCE               FLOAT-LONG VALUE 0.20000000298023224.
 01 WS-OVER                FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-X L-Y L-Z.
     IF MO-SPECTATOR = 1
         GOBACK
     END-IF
     CALL "MOTION-CELL-STATE" USING MW-WORLD L-X L-Y L-Z WS-STATE WS-LOADED
     IF FUNCTION MOD(FUNCTION INTEGER(BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-GEYSER), 2) = 0
         GOBACK
     END-IF
*>   The source cell.
     MOVE 0 TO WS-FOUND WS-STOP
     COMPUTE WS-I = L-Y + 1
     PERFORM VARYING WS-Y FROM WS-I BY 1 UNTIL WS-Y > L-Y + 5 OR WS-STOP = 1
         CALL "MOTION-CELL-STATE" USING MW-WORLD L-X WS-Y L-Z WS-STATE WS-LOADED
         COMPUTE WS-PASS = FUNCTION MOD(FUNCTION INTEGER(BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-GEYSER-PASS), 2)
         IF NOT (BSH-FLUID(WS-STATE + 1) = 1 AND BSH-LEVEL(WS-STATE + 1) = 0 AND WS-PASS = 1)
             MOVE 1 TO WS-STOP
             IF WS-PASS = 1
                 MOVE 1 TO WS-FOUND
                 MOVE WS-Y TO WS-SOURCE-Y
             END-IF
         END-IF
     END-PERFORM
     IF WS-FOUND = 0
         GOBACK
     END-IF
     COMPUTE WS-H = WS-SOURCE-Y - L-Y - 1
     COMPUTE WS-N = 6 * WS-H
     MOVE 0 TO WS-STOP
     PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I >= 6 * WS-H OR WS-STOP = 1
         COMPUTE WS-Y = L-Y + 1 + WS-I
         CALL "MOTION-CELL-STATE" USING MW-WORLD L-X WS-Y L-Z WS-STATE WS-LOADED
         IF FUNCTION MOD(FUNCTION INTEGER(BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-GEYSER-PASS), 2) = 0
             MOVE WS-I TO WS-N
             MOVE 1 TO WS-STOP
         END-IF
     END-PERFORM
     COMPUTE WS-Y-LO = L-Y + 1
     COMPUTE WS-Y-HI = L-Y + 1 + WS-N
     IF WS-N = 0
         MOVE L-Y TO WS-Y-LO
         COMPUTE WS-Y-HI = L-Y + 2
     END-IF
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     IF MO-X + WS-HALF - L-X <= 0 OR MO-X - WS-HALF - L-X - 1 >= 0
         GOBACK
     END-IF
     IF MO-Z + WS-HALF - L-Z <= 0 OR MO-Z - WS-HALF - L-Z - 1 >= 0
         GOBACK
     END-IF
     IF MO-Y + WS-HEIGHT - WS-Y-LO <= 0 OR MO-Y - WS-Y-HI >= 0
         GOBACK
     END-IF
     IF MO-VY + 0.5 > 0 AND MO-FALL-DISTANCE - 1 > 0
         MOVE 1 TO MO-FALL-DISTANCE
     END-IF
     IF MO-FLYING = 1
         GOBACK
     END-IF
     COMPUTE WS-OVER = MO-VY - WS-BASE - WS-H * 0.1
     IF WS-OVER < 0
         COMPUTE MO-VY = MO-VY + WS-FORCE
     END-IF
     GOBACK.
 END PROGRAM MOTION-GEYSER.
