*> The collision step of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 3; docs/protocol/51
*> sections 6 and 6.1, 53 section 5, 59 section 8). Moved from client/src/physics.cob and physics-bounce.cob with unchanged behaviour
*> (plan "Execution mode", Foundational): every cell is read through the cell program of the world access (CTMWORLD.cpy) and
*> BSH-COLL-AT (block-movement.cob) with the collision context MW-CONTEXT as the caller set it.
*>   MOTION-MOVE USING motion state (CTMOTION.cpy), world access, requested vector (3 FLOAT-LONG: x, y, z), mover kind (BINARY-LONG,
*>     MO-KIND-*): the vertical component first: the box moves as far as the collision shapes allow (MO-MOVE-Y the distance,
*>     MO-VCOLL 1 when stopped short); a downward move stopped while not flying is a landing (MO-LANDED 1, MO-LAND-DISTANCE the fall
*>     distance, MO-LAND-STATE the state of the cell 0.2 below the feet) and MO-VY becomes the bounce of that cell (MOTION-BOUNCE), any
*>     other stopped vertical move sets MO-VY 0. Then the horizontal components in the axis order of 51 section 6.1 (MO-MOVE-X and
*>     MO-MOVE-Z the distances, MO-HCOLL 1 when one was stopped short) and, when stopped on the ground, not flying and in no fluid,
*>     the step-up (MOTION-STEP-UP), after which MO-HCOLL is 0 and the displacement is the stepped one. A component of exactly 0
*>     is not moved. The edge rule is MOTION-BACKOFF, called by the caller before the move.
*>   MOTION-AXIS, MOTION-HORIZONTAL, MOTION-STEP-UP, MOTION-COLLIDES, MOTION-COLLIDES-BOX, MOTION-CAN-FALL, MOTION-BACKOFF: the
*>     programs PHYS-MOVE, PHYS-HORIZONTAL, PHYS-STEP-UP, PHYS-COLLIDES, PHYS-COLLIDES-BOX, PHYS-CAN-FALL and PHYS-BACKOFF of the client.
*>   MOTION-CELL-SHAPE: the collision shape and the model offset of a cell (PHYS-CELL-SHAPE and PHYS-CELL-OFFSET of the client).
*>   MOTION-POSE-BOX, MOTION-STAND-BOX, MOTION-EYE: the box and the eye height of a pose (docs/protocol/53 sections 1 and 2.1).
*>   MOTION-BOUNCE, LV-RESTITUTE: the landing bounce (59 section 8.2; LV-RESTITUTE moved unchanged from core/src/fall-rules.cob).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-MOVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-AXIS                BINARY-LONG.
 01 WS-BLOCKED             BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-MOVED               FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-NEW-VY              FLOAT-LONG.
 01 WS-SX                  FLOAT-LONG.
 01 WS-SY                  FLOAT-LONG.
 01 WS-SZ                  FLOAT-LONG.
 01 WS-STEPPED             BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-VECTOR.
    05 L-V                 FLOAT-LONG OCCURS 3 TIMES.
 01 L-KIND                 BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-VECTOR L-KIND.
     MOVE 0 TO MO-MOVE-X MO-MOVE-Y MO-MOVE-Z MO-HCOLL MO-VCOLL MO-LANDED MO-LAND-DISTANCE MO-LAND-STATE
     MOVE L-V(1) TO WS-DX
     MOVE L-V(2) TO WS-DY
     MOVE L-V(3) TO WS-DZ
     IF WS-DY NOT = 0
         MOVE MO-Y TO WS-SY
         MOVE 2 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS WS-DY WS-BLOCKED
         COMPUTE MO-MOVE-Y = MO-Y - WS-SY
         MOVE WS-BLOCKED TO MO-VCOLL
         IF WS-BLOCKED = 1
             MOVE 0 TO WS-NEW-VY
             IF WS-DY < 0 AND MO-FLYING = 0
                 MOVE 1 TO MO-LANDED
                 MOVE MO-FALL-DISTANCE TO MO-LAND-DISTANCE
                 MOVE MO-MOVE-Y TO WS-MOVED
                 CALL "MOTION-BOUNCE" USING MO-STATE MW-WORLD WS-DY WS-MOVED WS-NEW-VY
             END-IF
             MOVE WS-NEW-VY TO MO-VY
         END-IF
     END-IF
     IF WS-DX NOT = 0 OR WS-DZ NOT = 0
         MOVE MO-X TO WS-SX
         MOVE MO-Y TO WS-SY
         MOVE MO-Z TO WS-SZ
         MOVE 0 TO WS-STEPPED
         CALL "MOTION-HORIZONTAL" USING MO-STATE MW-WORLD WS-DX WS-DZ WS-BX WS-BZ
         COMPUTE MO-HCOLL = FUNCTION MAX(WS-BX, WS-BZ)
         IF MO-HCOLL = 1 AND MO-ON-GROUND = 1 AND MO-FLYING = 0 AND MO-IN-WATER = 0 AND MO-IN-LAVA = 0
             CALL "MOTION-STEP-UP" USING MO-STATE MW-WORLD WS-SX WS-SY WS-SZ WS-DX WS-DZ WS-STEPPED
             IF WS-STEPPED = 1
                 MOVE 0 TO MO-HCOLL WS-BX WS-BZ
                 COMPUTE MO-MOVE-Y = MO-MOVE-Y + MO-Y - WS-SY
             END-IF
         END-IF
*>       A stopped axis and a stepped move report the distance covered; an axis that was not stopped the requested distance itself.
         MOVE WS-DX TO MO-MOVE-X
         IF WS-BX = 1 OR WS-STEPPED = 1
             COMPUTE MO-MOVE-X = MO-X - WS-SX
         END-IF
         MOVE WS-DZ TO MO-MOVE-Z
         IF WS-BZ = 1 OR WS-STEPPED = 1
             COMPUTE MO-MOVE-Z = MO-Z - WS-SZ
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MOTION-MOVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-AXIS.
*> USING MO-STATE MW-WORLD, axis (1 x, 2 y, 3 z), distance (FLOAT-LONG), blocked out (1 = stopped short of the distance by a collision
*> box). The player moves along the axis as far as the collision shapes of the cells its box sweeps allow (BSH-CLIP of each).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-DIST                FLOAT-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SBOX.
    05 WS-SB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-LOW                 FLOAT-LONG.
 01 WS-HIGH                FLOAT-LONG.
 01 WS-LO-CELL             BINARY-LONG OCCURS 3 TIMES.
 01 WS-HI-CELL             BINARY-LONG OCCURS 3 TIMES.
 01 WS-A                   BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-AXIS                 BINARY-LONG.
 01 L-DISTANCE             FLOAT-LONG.
 01 L-BLOCKED              BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-AXIS L-DISTANCE L-BLOCKED.
     MOVE 0 TO L-BLOCKED
     MOVE L-DISTANCE TO WS-DIST
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     COMPUTE WS-B(1) = MO-X - WS-HALF
     MOVE MO-Y TO WS-B(2)
     COMPUTE WS-B(3) = MO-Z - WS-HALF
     COMPUTE WS-B(4) = MO-X + WS-HALF
     COMPUTE WS-B(5) = MO-Y + WS-HEIGHT
     COMPUTE WS-B(6) = MO-Z + WS-HALF
*>   The cells the box covers, widened along the axis by the move (a superset: a cell it only touches clips nothing).
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         MOVE WS-B(WS-A) TO WS-LOW
         MOVE WS-B(WS-A + 3) TO WS-HIGH
         IF WS-A = L-AXIS
             COMPUTE WS-LOW = FUNCTION MIN(WS-LOW, WS-LOW + L-DISTANCE)
             COMPUTE WS-HIGH = FUNCTION MAX(WS-HIGH, WS-HIGH + L-DISTANCE)
         END-IF
*>       One cell more all round: a shape may reach out of its cell (a fence 1.5 high, a shulker lid, 51 section 6), and its cell is a collider too.
         COMPUTE WS-LO-CELL(WS-A) = FUNCTION INTEGER(WS-LOW) - 1
         COMPUTE WS-HI-CELL(WS-A) = FUNCTION INTEGER(WS-HIGH) + 1
     END-PERFORM
     PERFORM VARYING WS-Y FROM WS-LO-CELL(2) BY 1 UNTIL WS-Y > WS-HI-CELL(2)
         PERFORM VARYING WS-Z FROM WS-LO-CELL(3) BY 1 UNTIL WS-Z > WS-HI-CELL(3)
             PERFORM VARYING WS-X FROM WS-LO-CELL(1) BY 1 UNTIL WS-X > WS-HI-CELL(1)
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-X WS-Y WS-Z WS-SHAPE WS-OFFS
                 IF WS-SHAPE NOT = 0
                     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                         COMPUTE WS-SB(WS-A) = WS-B(WS-A) - WS-OFF(WS-A)
                         COMPUTE WS-SB(WS-A + 3) = WS-B(WS-A + 3) - WS-OFF(WS-A)
                     END-PERFORM
                     CALL "BSH-CLIP" USING WS-SHAPE WS-X WS-Y WS-Z WS-SBOX L-AXIS WS-DIST
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     IF FUNCTION ABS(WS-DIST - L-DISTANCE) > 0.000000001
         MOVE 1 TO L-BLOCKED
     END-IF
     EVALUATE L-AXIS
         WHEN 1
             COMPUTE MO-X = MO-X + WS-DIST
         WHEN 2
             COMPUTE MO-Y = MO-Y + WS-DIST
         WHEN OTHER
             COMPUTE MO-Z = MO-Z + WS-DIST
     END-EVALUATE
     GOBACK.
 END PROGRAM MOTION-AXIS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-HORIZONTAL.
*> USING MO-STATE MW-WORLD, wanted dx, dz (FLOAT-LONG), blocked x, blocked z out (1 = that move was stopped short by a collision box): the horizontal axes of a move in the order of
*> Direction.axisStepOrder (51 section 6.1): Z then X when |dx| < |dz|, else X then Z, each against the position the other left.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-AXIS                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-BX                   BINARY-LONG.
 01 L-BZ                   BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-DX L-DZ L-BX L-BZ.
     IF FUNCTION ABS(L-DX) < FUNCTION ABS(L-DZ)
         MOVE 3 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS L-DZ L-BZ
         MOVE 1 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS L-DX L-BX
     ELSE
         MOVE 1 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS L-DX L-BX
         MOVE 3 TO WS-AXIS
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS L-DZ L-BZ
     END-IF
     GOBACK.
 END PROGRAM MOTION-HORIZONTAL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-STEP-UP.
*> USING MO-STATE MW-WORLD, start x, y, z (FLOAT-LONG: where the horizontal move began), wanted dx, dz (FLOAT-LONG), stepped out (1 when the step-up was taken): the player was stopped by a
*> horizontal collision on the ground (51 section 6.1). The heights h (0 < h <= 0.6, the step height) at which a box of a collider near the move starts or ends, measured from the feet, are
*> tried in ascending order: the player rises by h (as far as nothing above stops it), makes the wanted move in the axis order of PHYS-HORIZONTAL and keeps that position when it
*> carried further along the ground than the plain move did (the first such height ends the search); no height does: the plain move is restored. The cells of the move itself are
*> searched for the colliders (those only reaching into them from a neighbour are not).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-CAND-TABLE.
    05 WS-CAND             FLOAT-LONG OCCURS 64 TIMES.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-HOLD                FLOAT-LONG.
 01 WS-H                   FLOAT-LONG.
 01 WS-LIMIT               FLOAT-LONG VALUE 0.6000000238.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-BOX                 BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-AXIS                BINARY-LONG.
 01 WS-RISE                FLOAT-LONG.
 01 WS-BLOCKED             BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-P1                  FLOAT-LONG OCCURS 3 TIMES.
 01 WS-PLAIN               FLOAT-LONG.
 01 WS-STEP                FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-SX                   FLOAT-LONG.
 01 L-SY                   FLOAT-LONG.
 01 L-SZ                   FLOAT-LONG.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-STEPPED              BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-SX L-SY L-SZ L-DX L-DZ L-STEPPED.
     MOVE 0 TO L-STEPPED
     MOVE MO-X TO WS-P1(1)
     MOVE MO-Y TO WS-P1(2)
     MOVE MO-Z TO WS-P1(3)
     COMPUTE WS-PLAIN = (MO-X - L-SX) ** 2 + (MO-Z - L-SZ) ** 2
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
*>   The heights of the colliders' boxes in the cells of the move.
     COMPUTE WS-X0 = FUNCTION INTEGER(L-SX - WS-HALF + FUNCTION MIN(0, L-DX))
     COMPUTE WS-X1 = FUNCTION INTEGER(L-SX + WS-HALF + FUNCTION MAX(0, L-DX))
     COMPUTE WS-Z0 = FUNCTION INTEGER(L-SZ - WS-HALF + FUNCTION MIN(0, L-DZ))
     COMPUTE WS-Z1 = FUNCTION INTEGER(L-SZ + WS-HALF + FUNCTION MAX(0, L-DZ))
     COMPUTE WS-Y0 = FUNCTION INTEGER(L-SY) - 1
     COMPUTE WS-Y1 = FUNCTION INTEGER(L-SY + WS-LIMIT) + 1
     MOVE 0 TO WS-N
     PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1
         PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1
             PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-X WS-Y WS-Z WS-SHAPE WS-OFFS
                 IF WS-SHAPE NOT = 0
                     PERFORM VARYING WS-BOX FROM 1 BY 1 UNTIL WS-BOX > BSH-N(WS-SHAPE + 1)
                         PERFORM VARYING WS-K FROM 2 BY 3 UNTIL WS-K > 5
                             COMPUTE WS-H = WS-Y + BSH-V(WS-SHAPE + 1, WS-BOX, WS-K) / 16000 + WS-OFF(2) - L-SY
                             IF WS-H > 0.000001 AND WS-H <= WS-LIMIT AND WS-N < 64
                                 ADD 1 TO WS-N
                                 MOVE WS-H TO WS-CAND(WS-N)
                             END-IF
                         END-PERFORM
                     END-PERFORM
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   Ascending order.
     PERFORM VARYING WS-I FROM 2 BY 1 UNTIL WS-I > WS-N
         MOVE WS-CAND(WS-I) TO WS-HOLD
         MOVE WS-I TO WS-J
         PERFORM UNTIL WS-J < 2
             IF WS-CAND(WS-J - 1) <= WS-HOLD
                 EXIT PERFORM
             END-IF
             MOVE WS-CAND(WS-J - 1) TO WS-CAND(WS-J)
             SUBTRACT 1 FROM WS-J
         END-PERFORM
         MOVE WS-HOLD TO WS-CAND(WS-J)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N OR L-STEPPED = 1
         MOVE L-SX TO MO-X
         MOVE L-SY TO MO-Y
         MOVE L-SZ TO MO-Z
         MOVE 2 TO WS-AXIS
         MOVE WS-CAND(WS-I) TO WS-RISE
         CALL "MOTION-AXIS" USING MO-STATE MW-WORLD WS-AXIS WS-RISE WS-BLOCKED
         CALL "MOTION-HORIZONTAL" USING MO-STATE MW-WORLD L-DX L-DZ WS-BX WS-BZ
         COMPUTE WS-STEP = (MO-X - L-SX) ** 2 + (MO-Z - L-SZ) ** 2
         IF WS-STEP > WS-PLAIN + 0.000000001
             MOVE 1 TO L-STEPPED
         END-IF
     END-PERFORM
     IF L-STEPPED = 0
         MOVE WS-P1(1) TO MO-X
         MOVE WS-P1(2) TO MO-Y
         MOVE WS-P1(3) TO MO-Z
     END-IF
     GOBACK.
 END PROGRAM MOTION-STEP-UP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-COLLIDES.
*> USING MO-STATE MW-WORLD, feet x, y, z (FLOAT-LONG), hit out (1 = the box of the Player's pose overlaps a collision box of a cell).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-X L-Y L-Z L-HIT.
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD L-X L-Y L-Z WS-HALF WS-HEIGHT L-HIT
     GOBACK.
 END PROGRAM MOTION-COLLIDES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-COLLIDES-BOX.
*> USING MW-WORLD, feet x, y, z, half width, height (FLOAT-LONG), hit out (1 = a box of that size at that position overlaps a
*> collision box of a cell). The cells of the box and one more all round are tested: a shape may reach out of its cell (a fence 1.5 high, a shulker lid, 51 section 6).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-EPSILON             FLOAT-LONG VALUE 0.0000001.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SBOX.
    05 WS-SB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-A                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-HALF L-HEIGHT L-HIT.
     COMPUTE WS-X0 = FUNCTION INTEGER(L-X - L-HALF + WS-EPSILON) - 1
     COMPUTE WS-X1 = FUNCTION INTEGER(L-X + L-HALF - WS-EPSILON) + 1
     COMPUTE WS-Y0 = FUNCTION INTEGER(L-Y + WS-EPSILON) - 1
     COMPUTE WS-Y1 = FUNCTION INTEGER(L-Y + L-HEIGHT - WS-EPSILON) + 1
     COMPUTE WS-Z0 = FUNCTION INTEGER(L-Z - L-HALF + WS-EPSILON) - 1
     COMPUTE WS-Z1 = FUNCTION INTEGER(L-Z + L-HALF - WS-EPSILON) + 1
     COMPUTE WS-B(1) = L-X - L-HALF
     MOVE L-Y TO WS-B(2)
     COMPUTE WS-B(3) = L-Z - L-HALF
     COMPUTE WS-B(4) = L-X + L-HALF
     COMPUTE WS-B(5) = L-Y + L-HEIGHT
     COMPUTE WS-B(6) = L-Z + L-HALF
     MOVE 0 TO L-HIT
     PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1 OR L-HIT = 1
         PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1 OR L-HIT = 1
             PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1 OR L-HIT = 1
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-X WS-Y WS-Z WS-SHAPE WS-OFFS
                 IF WS-SHAPE NOT = 0
                     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                         COMPUTE WS-SB(WS-A) = WS-B(WS-A) - WS-OFF(WS-A)
                         COMPUTE WS-SB(WS-A + 3) = WS-B(WS-A + 3) - WS-OFF(WS-A)
                     END-PERFORM
                     CALL "BSH-OVERLAPS" USING WS-SHAPE WS-X WS-Y WS-Z WS-SBOX L-HIT
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-COLLIDES-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CAN-FALL.
*> USING MO-STATE MW-WORLD, dx, dz (FLOAT-LONG: the offset of the Player's footprint), h (the depth), fall out (1 when the offset footprint could
*> fall at least h: docs/protocol/53 section 5.2): the slab under the feet, h + 1e-7 thick, is free of collision boxes. The probe is the
*> footprint of the pose shrunk by 1e-7 horizontally, from feet y - h - 1e-7 up to the feet.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-PROBE-HALF          FLOAT-LONG.
 01 WS-PROBE-HEIGHT        FLOAT-LONG.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PY                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-HIT                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-H                    FLOAT-LONG.
 01 L-FALL                 BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-DX L-DZ L-H L-FALL.
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     COMPUTE WS-PROBE-HALF = WS-HALF - 0.0000001
     COMPUTE WS-PROBE-HEIGHT = L-H + 0.0000001
     COMPUTE WS-PX = MO-X + L-DX
     COMPUTE WS-PY = MO-Y - WS-PROBE-HEIGHT
     COMPUTE WS-PZ = MO-Z + L-DZ
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-PX WS-PY WS-PZ WS-PROBE-HALF WS-PROBE-HEIGHT WS-HIT
     MOVE 1 TO L-FALL
     IF WS-HIT = 1
         MOVE 0 TO L-FALL
     END-IF
     GOBACK.
 END PROGRAM MOTION-CAN-FALL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-BACKOFF.
*> USING MO-STATE MW-WORLD, dx, dz (FLOAT-LONG, in and out): the sneak edge clamp (docs/protocol/53 section 5.3), H = 0.6, steps of 0.05:
*> x alone while the footprint shifted by x could fall at least H, then z alone, then both together.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-H                   FLOAT-LONG VALUE 0.6.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-FALL                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-DX L-DZ.
     MOVE 1 TO WS-FALL
     PERFORM UNTIL L-DX = 0 OR WS-FALL = 0
         CALL "MOTION-CAN-FALL" USING MO-STATE MW-WORLD L-DX WS-ZERO WS-H WS-FALL
         IF WS-FALL = 1
             IF FUNCTION ABS(L-DX) <= 0.05
                 MOVE 0 TO L-DX
             ELSE
                 COMPUTE L-DX = L-DX - FUNCTION SIGN(L-DX) * 0.05
             END-IF
         END-IF
     END-PERFORM
     MOVE 1 TO WS-FALL
     PERFORM UNTIL L-DZ = 0 OR WS-FALL = 0
         CALL "MOTION-CAN-FALL" USING MO-STATE MW-WORLD WS-ZERO L-DZ WS-H WS-FALL
         IF WS-FALL = 1
             IF FUNCTION ABS(L-DZ) <= 0.05
                 MOVE 0 TO L-DZ
             ELSE
                 COMPUTE L-DZ = L-DZ - FUNCTION SIGN(L-DZ) * 0.05
             END-IF
         END-IF
     END-PERFORM
     MOVE 1 TO WS-FALL
     PERFORM UNTIL L-DX = 0 OR L-DZ = 0 OR WS-FALL = 0
         CALL "MOTION-CAN-FALL" USING MO-STATE MW-WORLD L-DX L-DZ WS-H WS-FALL
         IF WS-FALL = 1
             IF FUNCTION ABS(L-DX) <= 0.05
                 MOVE 0 TO L-DX
             ELSE
                 COMPUTE L-DX = L-DX - FUNCTION SIGN(L-DX) * 0.05
             END-IF
             IF FUNCTION ABS(L-DZ) <= 0.05
                 MOVE 0 TO L-DZ
             ELSE
                 COMPUTE L-DZ = L-DZ - FUNCTION SIGN(L-DZ) * 0.05
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-BACKOFF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CELL-SHAPE.
*> USING the world access, block x, y, z, collision shape id out (CTBSHAPE.cpy: 0 none, 1 the full cube), offset out (3 FLOAT-LONG, blocks):
*> a cell outside the height range has no shape, a cell that is not loaded is a full cube, any other the shape BSH-COLL-AT gives its
*> state with the context of the world access, or the lid of a shulker box the caller's moving-block program answers (51 section 3.8.8). The offset is the model offset of the block (BSH-OFFSET, 51 section 1.4) that moves its
*> collision shape, set when the shape is not 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 COPY CTMOVING.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-TENTHS              BINARY-LONG.
 01 WS-OX                  FLOAT-LONG.
 01 WS-OY                  FLOAT-LONG.
 01 WS-OZ                  FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-SHAPE                BINARY-LONG.
 01 L-OFFS.
    05 L-OFF               FLOAT-LONG OCCURS 3 TIMES.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-SHAPE L-OFFS.
     MOVE 0 TO L-SHAPE
     IF L-Y >= MW-MIN-Y AND L-Y < MW-MIN-Y + MW-HEIGHT
         MOVE 0 TO WS-STATE
         MOVE 1 TO WS-LOADED
         CALL MW-CELL-PROGRAM USING MW-HANDLE L-X L-Y L-Z WS-STATE WS-LOADED
         IF WS-LOADED = 0
             MOVE 1 TO L-SHAPE
             MOVE 0 TO WS-STATE
         END-IF
         IF WS-STATE NOT = 0
             CALL "BSH-COLL-AT" USING WS-STATE L-Y MW-CONTEXT L-SHAPE
*>           A shulker box the caller keeps is the box of its lid (51 section 3.8.8): asked of the moving-block program for a state with a block entity.
             IF MW-MOVING-PROGRAM NOT = NULL AND BSH-READY = 1 AND WS-STATE < BSH-MAX-STATES
                 COMPUTE WS-Q = BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-ENTITY
                 IF FUNCTION MOD(WS-Q, 2) = 1
                     MOVE 0 TO WS-FOUND
                     CALL MW-MOVING-PROGRAM USING MW-HANDLE L-X L-Y L-Z MV-RECORD WS-FOUND
                     IF WS-FOUND = 1 AND MV-KIND = MV-KIND-SHULKER
                         COMPUTE WS-TENTHS ROUNDED = MV-PROGRESS * 10
                         CALL "BSH-SHULKER" USING MV-FACING WS-TENTHS L-SHAPE
                     END-IF
                 END-IF
             END-IF
         END-IF
*>       Without built tables (BSH-READY 0) every state is a full cube, but one its caller tabled as a fluid without a shape (29a section 1.2) has none.
         IF L-SHAPE NOT = 0 AND BSH-READY = 0 AND WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
             IF BSH-FLUID(WS-STATE + 1) NOT = 0 AND BSH-COLL(WS-STATE + 1) = 0
                 MOVE 0 TO L-SHAPE
             END-IF
         END-IF
         IF L-SHAPE NOT = 0
             CALL "BSH-OFFSET" USING WS-STATE L-X L-Y L-Z WS-OX WS-OY WS-OZ
             MOVE WS-OX TO L-OFF(1)
             MOVE WS-OY TO L-OFF(2)
             MOVE WS-OZ TO L-OFF(3)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MOTION-CELL-SHAPE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-POSE-BOX.
*> USING pose (BINARY-LONG), half width out, height out (FLOAT-LONG): the box of the Player's pose (docs/protocol/53 sections 1 and 2.1):
*> standing (0) the box of MOTION-STAND-BOX, crouching (5) 1.5 high, swimming or crawling (3) and fall flying (1) 0.6 x 0.6.
 DATA DIVISION.
 LINKAGE SECTION.
 01 L-POSE                 BINARY-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 PROCEDURE DIVISION USING L-POSE L-HALF L-HEIGHT.
     CALL "MOTION-STAND-BOX" USING L-HALF L-HEIGHT
     EVALUATE L-POSE
         WHEN 5
             MOVE 1.5 TO L-HEIGHT
         WHEN 3
             MOVE 0.3 TO L-HALF
             MOVE 0.6 TO L-HEIGHT
         WHEN 1
             MOVE 0.3 TO L-HALF
             MOVE 0.6 TO L-HEIGHT
     END-EVALUATE
     GOBACK.
 END PROGRAM MOTION-POSE-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-STAND-BOX.
*> USING half width out, height out (FLOAT-LONG): the standing box of the Player: the one the core's movement check uses (core/src/movement.cob reads
*> the width and height of the set's player entity): 0.6 x 1.8 for a standard (or debug) content set (docs/protocol/53 section 2.1), 0.7 x 1.75 for
*> the cobolcraft stand-in set (standin-content section 3) and while no set is open. A narrower or taller box than the core's is how a step onto a carpet
*> or a slab was taken by the client and refused by the core (Player Position, every frame: the shake).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 LINKAGE SECTION.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 PROCEDURE DIVISION USING L-HALF L-HEIGHT.
     MOVE 0.35 TO L-HALF
     MOVE 1.75 TO L-HEIGHT
     IF CT-OPEN = 1 AND CT-SET-TYPE NOT = CT-TYPE-COBOLCRAFT
         MOVE 0.3 TO L-HALF
         MOVE 1.8 TO L-HEIGHT
     END-IF
     GOBACK.
 END PROGRAM MOTION-STAND-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-EYE.
*> USING pose (BINARY-LONG: 5 crouching, 3 swimming or crawling, 1 fall flying, any other standing), eye height out (FLOAT-LONG, above the feet): the Player's eye height of the pose
*> (docs/protocol/53 section 2.1): with a standard (or debug) content set 1.62 standing and 1.27 crouching; 1.6 and 1.25 for the cobolcraft stand-in set and while no set is open
*> (the operator's box of MOTION-STAND-BOX); 0.4 swimming, crawling or fall flying whatever the set.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-STANDARD            BINARY-LONG.
 LINKAGE SECTION.
 01 L-POSE                 BINARY-LONG.
 01 L-EYE                  FLOAT-LONG.
 PROCEDURE DIVISION USING L-POSE L-EYE.
     MOVE 0 TO WS-STANDARD
     IF CT-OPEN = 1 AND CT-SET-TYPE NOT = CT-TYPE-COBOLCRAFT
         MOVE 1 TO WS-STANDARD
     END-IF
     EVALUATE TRUE
         WHEN L-POSE = 5 AND WS-STANDARD = 1
             MOVE 1.27 TO L-EYE
         WHEN L-POSE = 5
             MOVE 1.25 TO L-EYE
         WHEN L-POSE = 3 OR L-POSE = 1
             MOVE 0.4 TO L-EYE
         WHEN WS-STANDARD = 1
             MOVE 1.62 TO L-EYE
         WHEN OTHER
             MOVE 1.6 TO L-EYE
     END-EVALUATE
     GOBACK.
 END PROGRAM MOTION-EYE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-BOUNCE.
*> USING the motion state, the world access, v (FLOAT-LONG: the vertical speed of the move, before the collision), moved (FLOAT-LONG: the
*> distance the move completed), vy out (FLOAT-LONG: the vertical speed after the landing, 0 without a bounce). The block is the one
*> 0.2 below the feet; its state goes to MO-LAND-STATE and its restitution is BSH-BOUNCE (thousandths; 59 section 8.2). No bounce
*> while shift is held or for a landing not faster than the gravity 0.08 (LV-RESTITUTE).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-RESTITUTION         FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-V                    FLOAT-LONG.
 01 L-MOVED                FLOAT-LONG.
 01 L-VY                   FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-V L-MOVED L-VY.
     MOVE 0 TO L-VY WS-RESTITUTION WS-STATE
     COMPUTE WS-X = FUNCTION INTEGER(MO-X)
     COMPUTE WS-Y = FUNCTION INTEGER(MO-Y - 0.2)
     COMPUTE WS-Z = FUNCTION INTEGER(MO-Z)
     CALL MW-CELL-PROGRAM USING MW-HANDLE WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE WS-STATE TO MO-LAND-STATE
     IF BSH-READY = 1 AND WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
         COMPUTE WS-RESTITUTION = BSH-BOUNCE(WS-STATE + 1) / 1000
     END-IF
     CALL "LV-RESTITUTE" USING L-V L-MOVED WS-RESTITUTION MO-SHIFT L-VY
     GOBACK.
 END PROGRAM MOTION-BOUNCE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LV-RESTITUTE.
*> USING vy (the velocity of the move, before the collision), moved y (the collided distance), restitution (block value), suppress
*> (BINARY-LONG, 1 for a sneaking player), vy out (FLOAT-LONG): the vertical velocity of a living entity after a downward collision
*> (docs/protocol/44-residual-mob-questions-5 section 4.3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-RATIO               FLOAT-LONG.
 LINKAGE SECTION.
 01 L-VY                   FLOAT-LONG.
 01 L-MOVED                FLOAT-LONG.
 01 L-BLOCK                FLOAT-LONG.
 01 L-SUPPRESS             BINARY-LONG.
 01 L-RESULT               FLOAT-LONG.
 PROCEDURE DIVISION USING L-VY L-MOVED L-BLOCK L-SUPPRESS L-RESULT.
     MOVE 0 TO L-RESULT
*>   No bounce for a slow landing (the downward speed not above the gravity 0.08), a sneaking player or a block without restitution.
     IF L-SUPPRESS = 0 AND L-BLOCK > 0 AND 0 - L-VY > 0.08
         COMPUTE WS-RATIO = L-MOVED / L-VY
         COMPUTE L-RESULT = (WS-RATIO * 0.08 - L-VY) * (1 + WS-RATIO * (0.98 - 1)) * L-BLOCK
     END-IF
     GOBACK.
 END PROGRAM LV-RESTITUTE.
