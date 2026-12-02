*> The lift of players by a block that grows taller (specs/003-vanilla-movement plan "Growing blocks"; docs/protocol/29b part 2
*> section 9.5, Block.pushEntitiesUp; 59 section 13.6). Mobs and other entities are lifted by their callers as before (CC-0062).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. BLOCK-LIFT.
*> USING dimension row, cell x, y, z, old state, new state (BINARY-LONG): the one lift entry. It does not write the block (the
*> caller does). The added shape is the part of the new state's collision shape that is not inside the old state's, both with
*> the empty collision context, taken on the cell's grid of pixels; without one nothing happens. The candidates are the players
*> of the dimension, spectators excepted, whose box (of the server's pose, at the accepted position) strictly overlaps the
*> bounds of the added shape. For each, with m the feet height: among the parts of the added shape under the box moved up by 1.0
*> in plan view (an overlap above 1.0E-7 on x and z) the highest top T with T <= (m + 1.0) + 1.0E-7 gives d = max(-1.0, T -
*> (m + 1.0)), otherwise d = -1.0; lift = 1.0 + d. Every candidate is teleported relatively by (0, lift, 0), also when the lift
*> is 0: Player Position with zero velocity and rotation and all nine relative flags through the teleport entry
*> (PLAYER-TELEPORT), which replaces the server velocity by the known movement and keeps the fall distance.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTBSHAPE.
 01 WS-GRID                PIC X(4096).
 01 WS-OLD                 BINARY-LONG.
 01 WS-NEW                 BINARY-LONG.
 01 WS-PASS                BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-MARK                PIC X.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-LO                  BINARY-LONG OCCURS 3 TIMES.
 01 WS-HI                  BINARY-LONG OCCURS 3 TIMES.
 01 WS-PX                  BINARY-LONG.
 01 WS-PY                  BINARY-LONG.
 01 WS-PZ                  BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-ANY                 BINARY-LONG.
 01 WS-BLO                 BINARY-LONG OCCURS 3 TIMES.
 01 WS-BHI                 BINARY-LONG OCCURS 3 TIMES.
 01 WS-BOUNDS.
    05 WS-BMIN             FLOAT-LONG OCCURS 3 TIMES.
    05 WS-BMAX             FLOAT-LONG OCCURS 3 TIMES.
 01 WS-ROW                 BINARY-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-EMIN                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-EMAX                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-M1                  FLOAT-LONG.
 01 WS-T                   FLOAT-LONG.
 01 WS-BEST                FLOAT-LONG.
 01 WS-HAVE                BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-OVER-X              FLOAT-LONG.
 01 WS-OVER-Z              FLOAT-LONG.
 01 WS-EPSILON             FLOAT-LONG VALUE 0.0000001.
 01 WS-TOP                 BINARY-LONG.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-ZERO2               FLOAT-LONG VALUE 0.
 01 WS-VX                  FLOAT-LONG VALUE 0.
 01 WS-VY                  FLOAT-LONG VALUE 0.
 01 WS-VZ                  FLOAT-LONG VALUE 0.
 01 WS-LIFT                FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG VALUE 511.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-OLD                  BINARY-LONG.
 01 L-NEW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-OLD L-NEW.
     CALL "BSH-COLL-ID" USING L-OLD WS-OLD
     CALL "BSH-COLL-ID" USING L-NEW WS-NEW
*>   The pixels of the new shape, then without those of the old shape.
     MOVE ALL "0" TO WS-GRID
     PERFORM VARYING WS-PASS FROM 1 BY 1 UNTIL WS-PASS > 2
         MOVE WS-NEW TO WS-SHAPE
         MOVE "1" TO WS-MARK
         IF WS-PASS = 2
             MOVE WS-OLD TO WS-SHAPE
             MOVE "0" TO WS-MARK
         END-IF
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > BSH-N(WS-SHAPE + 1)
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                 COMPUTE WS-LO(WS-A) = FUNCTION MAX(0, BSH-V(WS-SHAPE + 1, WS-I, WS-A) / 1000)
                 COMPUTE WS-HI(WS-A) = FUNCTION MIN(16, (BSH-V(WS-SHAPE + 1, WS-I, WS-A + 3) + 999) / 1000)
             END-PERFORM
             PERFORM VARYING WS-PY FROM WS-LO(2) BY 1 UNTIL WS-PY >= WS-HI(2)
                 PERFORM VARYING WS-PZ FROM WS-LO(3) BY 1 UNTIL WS-PZ >= WS-HI(3)
                     PERFORM VARYING WS-PX FROM WS-LO(1) BY 1 UNTIL WS-PX >= WS-HI(1)
                         COMPUTE WS-AT = WS-PY * 256 + WS-PZ * 16 + WS-PX + 1
                         MOVE WS-MARK TO WS-GRID(WS-AT:1)
                     END-PERFORM
                 END-PERFORM
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   The bounds of the added shape.
     MOVE 0 TO WS-ANY
     MOVE 16 TO WS-BLO(1) WS-BLO(2) WS-BLO(3)
     MOVE 0 TO WS-BHI(1) WS-BHI(2) WS-BHI(3)
     PERFORM VARYING WS-PY FROM 0 BY 1 UNTIL WS-PY > 15
         PERFORM VARYING WS-PZ FROM 0 BY 1 UNTIL WS-PZ > 15
             PERFORM VARYING WS-PX FROM 0 BY 1 UNTIL WS-PX > 15
                 COMPUTE WS-AT = WS-PY * 256 + WS-PZ * 16 + WS-PX + 1
                 IF WS-GRID(WS-AT:1) = "1"
                     MOVE 1 TO WS-ANY
                     COMPUTE WS-BLO(1) = FUNCTION MIN(WS-BLO(1), WS-PX)
                     COMPUTE WS-BLO(2) = FUNCTION MIN(WS-BLO(2), WS-PY)
                     COMPUTE WS-BLO(3) = FUNCTION MIN(WS-BLO(3), WS-PZ)
                     COMPUTE WS-BHI(1) = FUNCTION MAX(WS-BHI(1), WS-PX + 1)
                     COMPUTE WS-BHI(2) = FUNCTION MAX(WS-BHI(2), WS-PY + 1)
                     COMPUTE WS-BHI(3) = FUNCTION MAX(WS-BHI(3), WS-PZ + 1)
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     IF WS-ANY = 0
         GOBACK
     END-IF
     COMPUTE WS-BMIN(1) = L-X + WS-BLO(1) / 16
     COMPUTE WS-BMIN(2) = L-Y + WS-BLO(2) / 16
     COMPUTE WS-BMIN(3) = L-Z + WS-BLO(3) / 16
     COMPUTE WS-BMAX(1) = L-X + WS-BHI(1) / 16
     COMPUTE WS-BMAX(2) = L-Y + WS-BHI(2) / 16
     COMPUTE WS-BMAX(3) = L-Z + WS-BHI(3) / 16
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1 AND PL-ENTITY-ROW(WS-ROW) > 0 AND PL-DIM(WS-ROW) = L-DIM AND PL-MODE(WS-ROW) NOT = 3
             CALL "MOVE-POSE-BOX" USING PL-POSE(WS-ROW) WS-HALF WS-HEIGHT
             COMPUTE WS-EMIN(1) = PL-X(WS-ROW) - WS-HALF
             MOVE PL-Y(WS-ROW) TO WS-EMIN(2)
             COMPUTE WS-EMIN(3) = PL-Z(WS-ROW) - WS-HALF
             COMPUTE WS-EMAX(1) = PL-X(WS-ROW) + WS-HALF
             COMPUTE WS-EMAX(2) = PL-Y(WS-ROW) + WS-HEIGHT
             COMPUTE WS-EMAX(3) = PL-Z(WS-ROW) + WS-HALF
             IF WS-EMIN(1) < WS-BMAX(1) AND WS-EMAX(1) > WS-BMIN(1) AND WS-EMIN(2) < WS-BMAX(2) AND WS-EMAX(2) > WS-BMIN(2)
                     AND WS-EMIN(3) < WS-BMAX(3) AND WS-EMAX(3) > WS-BMIN(3)
                 COMPUTE WS-M1 = WS-EMIN(2) + 1.0
                 MOVE 0 TO WS-HAVE
                 PERFORM VARYING WS-PZ FROM WS-BLO(3) BY 1 UNTIL WS-PZ >= WS-BHI(3)
                     COMPUTE WS-OVER-Z = FUNCTION MIN(WS-EMAX(3), L-Z + (WS-PZ + 1) / 16) - FUNCTION MAX(WS-EMIN(3), L-Z + WS-PZ / 16)
                     PERFORM VARYING WS-PX FROM WS-BLO(1) BY 1 UNTIL WS-PX >= WS-BHI(1)
                         COMPUTE WS-OVER-X = FUNCTION MIN(WS-EMAX(1), L-X + (WS-PX + 1) / 16) - FUNCTION MAX(WS-EMIN(1), L-X + WS-PX / 16)
                         IF WS-OVER-X > WS-EPSILON AND WS-OVER-Z > WS-EPSILON
                             PERFORM VARYING WS-PY FROM WS-BLO(2) BY 1 UNTIL WS-PY >= WS-BHI(2)
                                 COMPUTE WS-AT = WS-PY * 256 + WS-PZ * 16 + WS-PX + 1
                                 MOVE 0 TO WS-TOP
                                 IF WS-GRID(WS-AT:1) = "1"
                                     MOVE 1 TO WS-TOP
                                     IF WS-PY < 15
                                         IF WS-GRID(WS-AT + 256:1) = "1"
                                             MOVE 0 TO WS-TOP
                                         END-IF
                                     END-IF
                                 END-IF
                                 IF WS-TOP = 1
                                     COMPUTE WS-T = L-Y + (WS-PY + 1) / 16
                                     IF WS-T <= WS-M1 + WS-EPSILON
                                         IF WS-HAVE = 0 OR WS-T > WS-BEST
                                             MOVE WS-T TO WS-BEST
                                         END-IF
                                         MOVE 1 TO WS-HAVE
                                     END-IF
                                 END-IF
                             END-PERFORM
                         END-IF
                     END-PERFORM
                 END-PERFORM
                 MOVE -1.0 TO WS-D
                 IF WS-HAVE = 1
                     COMPUTE WS-D = FUNCTION MAX(-1.0, WS-BEST - WS-M1)
                 END-IF
                 COMPUTE WS-LIFT = 1.0 + WS-D
                 CALL "PLAYER-TELEPORT" USING WS-ROW WS-ZERO WS-LIFT WS-ZERO2 WS-VX WS-VY WS-VZ WS-YAW WS-PITCH WS-FLAGS
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM BLOCK-LIFT.
