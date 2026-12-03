*> Where a player who leaves a boat is put (docs/protocol/44-residual-mob-questions-8 sections 16.4 and 16.10; CC-0131). Boats, rafts and the chest variants share
*> the rule. Open (not built): the pose the rule sets (the core's pose update chooses the pose from the next packet on), the world border of canDismountTo, the
*> model offset of a shape, the location of a rider whose boat is removed (16.4 step 5: BOAT-HURT ends the ride in place).
*>   BOAT-FLOOR-HEIGHT USING dim, cell x, y, z, height out (FLOAT-LONG), valid out    16.10.3 with isBlockFloorValid: the top of the cell's collision shape,
*>     or for a cell without one the top of the shape below less 1 when that top is at least 1; valid when there is a floor and it is below 1
*>   BOAT-DISMOUNT-POINT USING boat row, player row, x, y, z out    16.10.1 and 16.10.2: the point 1.2722768 the way the player looks (the larger component of the
*>     escape vector), on the floor of the cell at the top of the boat's box or of the cell below it, where the standing, crouching or swimming box of a player
*>     meets no block; over water, or when nothing fits, the top of the boat's box at the boat's place
*>   BOAT-LEAVE USING boat row, player row    the Player Position of 16.4 step 6: the position absolute, every other relative flag set
*>   BOAT-COLLIDERS USING player row          the boats as entity colliders of the player's moves in the motion engine (59 section 8.5; CC-0134)
*>   BOAT-UNDER-FEET USING dim, x, y, z, result out    a boat under a player's feet counts as support
*>   BOAT-COLLIDES-NEW USING player row, new box, old box, hit out    a claimed box enters a boat that the last accepted box did not meet (59 section 8.5.3)

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BOAT-FLOOR-HEIGHT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMWORLD.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-BELOW               BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 01 L-VALID                BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-HEIGHT L-VALID.
     MOVE 0 TO L-HEIGHT L-VALID
     CALL "PLAYER-MOTION-WORLD" USING L-DIM MW-WORLD
     MOVE 0 TO MWC-FALL-DISTANCE MWC-DESCENDING MWC-SNOW-WALKER
     MOVE -1 TO MWC-NOCLIP
*>   A box that holds the cell and the cell below with room to spare: every box of a shape of either cell overlaps it.
     COMPUTE WS-B(1) = L-X - 1
     COMPUTE WS-B(2) = L-Y - 2
     COMPUTE WS-B(3) = L-Z - 1
     COMPUTE WS-B(4) = L-X + 2
     COMPUTE WS-B(5) = L-Y + 3
     COMPUTE WS-B(6) = L-Z + 2
     MOVE L-Y TO MWC-FEET-Y
     CALL "MOTION-CELL-SHAPE" USING MW-WORLD L-X L-Y L-Z WS-SHAPE WS-OFFS
     MOVE -1000000 TO WS-TOP
     IF WS-SHAPE NOT = 0
         CALL "BSH-TOP-OVER" USING WS-SHAPE L-X L-Y L-Z WS-BOX WS-TOP
     END-IF
     IF WS-TOP > -999999
         COMPUTE L-HEIGHT = WS-TOP - L-Y
     ELSE
         COMPUTE WS-BELOW = L-Y - 1
         CALL "MOTION-CELL-SHAPE" USING MW-WORLD L-X WS-BELOW L-Z WS-SHAPE WS-OFFS
         IF WS-SHAPE NOT = 0
             CALL "BSH-TOP-OVER" USING WS-SHAPE L-X WS-BELOW L-Z WS-BOX WS-TOP
         END-IF
*>       No floor: the shape below is lower than a whole cell, or there is none.
         IF WS-TOP - WS-BELOW < 0.9999999
             GOBACK
         END-IF
         COMPUTE L-HEIGHT = WS-TOP - WS-BELOW - 1
     END-IF
     IF L-HEIGHT < 0.9999999
         MOVE 1 TO L-VALID
     END-IF
     GOBACK.
 END PROGRAM BOAT-FLOOR-HEIGHT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BOAT-DISMOUNT-POINT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
*> The reach (16.10.1): (1.375 x the float square root of 2 + the player's width 0.6 + 0.00001) / 2.
 01 WS-REACH               FLOAT-LONG VALUE 1.2722768.
 01 WS-DEGREES             FLOAT-LONG.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 01 WS-M                   FLOAT-LONG.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-LY                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FLUID               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-AMOUNT              BINARY-LONG.
 01 WS-FALLING             BINARY-LONG.
 01 WS-SOLID               BINARY-LONG.
 01 WS-HOLDS               BINARY-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-VALID               BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-CANDIDATES.
    05 WS-CAND-Y           FLOAT-LONG OCCURS 2 TIMES.
*> The boxes of the player's dismount poses, in their order: standing, crouching, swimming (16.10.5).
 01 WS-HEIGHTS.
    05 FILLER              FLOAT-LONG VALUE 1.8.
    05 FILLER              FLOAT-LONG VALUE 1.5.
    05 FILLER              FLOAT-LONG VALUE 0.6.
 01 WS-HEIGHT-TABLE REDEFINES WS-HEIGHTS.
    05 WS-POSE-HEIGHT      FLOAT-LONG OCCURS 3 TIMES.
 01 WS-HALF                FLOAT-LONG VALUE 0.3.
 01 WS-P                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-BOAT                 BINARY-LONG.
 01 L-PLAYER               BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 PROCEDURE DIVISION USING L-BOAT L-PLAYER L-X L-Y L-Z.
*>   The fallback: the base vehicle location (16.10.6).
     COMPUTE WS-TOP = EN-Y(L-BOAT) + 0.5625
     MOVE EN-X(L-BOAT) TO L-X
     MOVE WS-TOP TO L-Y
     MOVE EN-Z(L-BOAT) TO L-Z
*>   The escape vector: the way the player looks, its larger component the reach.
     MOVE PL-YAW(L-PLAYER) TO WS-DEGREES
     CALL "MOTION-SINCOS" USING WS-DEGREES WS-SIN WS-COS
     COMPUTE WS-SIN = 0 - WS-SIN
     COMPUTE WS-M = FUNCTION MAX(FUNCTION ABS(WS-SIN), FUNCTION ABS(WS-COS))
     COMPUTE WS-PX = EN-X(L-BOAT) + WS-SIN * WS-REACH / WS-M
     COMPUTE WS-PZ = EN-Z(L-BOAT) + WS-COS * WS-REACH / WS-M
     COMPUTE WS-CX = FUNCTION INTEGER(WS-PX)
     COMPUTE WS-CY = FUNCTION INTEGER(WS-TOP)
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-PZ)
     COMPUTE WS-LY = WS-CY - 1
*>   Water in the lower cell: the fallback.
     CALL "FLUID-CELL" USING EN-DIM(L-BOAT) WS-CX WS-LY WS-CZ WS-STATE WS-FLUID WS-KIND WS-AMOUNT WS-FALLING WS-SOLID WS-HOLDS
     IF WS-FLUID = 1
         GOBACK
     END-IF
*>   The candidates: the floor of the upper cell, then of the lower cell.
     MOVE 0 TO WS-COUNT
     CALL "BOAT-FLOOR-HEIGHT" USING EN-DIM(L-BOAT) WS-CX WS-CY WS-CZ WS-F WS-VALID
     IF WS-VALID = 1
         ADD 1 TO WS-COUNT
         COMPUTE WS-CAND-Y(WS-COUNT) = WS-CY + WS-F
     END-IF
     CALL "BOAT-FLOOR-HEIGHT" USING EN-DIM(L-BOAT) WS-CX WS-LY WS-CZ WS-F WS-VALID
     IF WS-VALID = 1
         ADD 1 TO WS-COUNT
         COMPUTE WS-CAND-Y(WS-COUNT) = WS-LY + WS-F
     END-IF
*>   The poses in their order, each at every candidate: the first box that meets no block.
     PERFORM VARYING WS-P FROM 1 BY 1 UNTIL WS-P > 3
         PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > WS-COUNT
             CALL "MOVE-COLLIDES-BOX" USING EN-DIM(L-BOAT) WS-PX WS-CAND-Y(WS-C) WS-PZ WS-HALF WS-POSE-HEIGHT(WS-P) WS-HIT
             IF WS-HIT = 0
                 MOVE WS-PX TO L-X
                 MOVE WS-CAND-Y(WS-C) TO L-Y
                 MOVE WS-PZ TO L-Z
                 GOBACK
             END-IF
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM BOAT-DISMOUNT-POINT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BOAT-LEAVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG VALUE 0.
 01 WS-VY                  FLOAT-LONG VALUE 0.
 01 WS-VZ                  FLOAT-LONG VALUE 0.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
*> Every relative flag but X, Y and Z: Y_ROT 8, X_ROT 16, DELTA_X 32, DELTA_Y 64, DELTA_Z 128, ROTATE_DELTA 256.
 01 WS-FLAGS               BINARY-LONG VALUE 504.
 LINKAGE SECTION.
 01 L-BOAT                 BINARY-LONG.
 01 L-PLAYER               BINARY-LONG.
 PROCEDURE DIVISION USING L-BOAT L-PLAYER.
     CALL "BOAT-DISMOUNT-POINT" USING L-BOAT L-PLAYER WS-X WS-Y WS-Z
     CALL "PLAYER-TELEPORT" USING L-PLAYER WS-X WS-Y WS-Z WS-VX WS-VY WS-VZ WS-YAW WS-PITCH WS-FLAGS
     GOBACK.
 END PROGRAM BOAT-LEAVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BOAT-COLLIDERS.
*> USING player row: the entity colliders of the motion engine for that player's dimension (docs/protocol/59 section 8.5; CC-0134; content
*> motion-entities.cob): the box of every boat of the dimension that the player does not ride. The caller empties the list when its moves are done
*> (MOTION-ENTITIES-CLEAR): the handle is the dimension's, which other callers of the engine use too.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-I                   BINARY-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER.
     CALL "MOTION-ENTITIES-CLEAR" USING PL-DIM(L-PLAYER)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-BT-KIND(WS-I) > 0 AND EN-DIM(WS-I) = PL-DIM(L-PLAYER)
                 AND EN-VEHICLE(PL-ENTITY-ROW(L-PLAYER)) NOT = WS-I
             COMPUTE WS-B(1) = EN-X(WS-I) - 0.6875
             MOVE EN-Y(WS-I) TO WS-B(2)
             COMPUTE WS-B(3) = EN-Z(WS-I) - 0.6875
             COMPUTE WS-B(4) = EN-X(WS-I) + 0.6875
             COMPUTE WS-B(5) = EN-Y(WS-I) + 0.5625
             COMPUTE WS-B(6) = EN-Z(WS-I) + 0.6875
             CALL "MOTION-ENTITIES-ADD" USING PL-DIM(L-PLAYER) WS-BOX
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM BOAT-COLLIDERS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BOAT-UNDER-FEET.
*> USING dimension row, feet x, y, z (FLOAT-LONG), result out: 1 when the box of a boat of the dimension is under the standing box of a player at
*> that place lowered by 0.01 (the support test of a claimed ground flag, move-check.cob: a boat is ground as a block is, 59 section 8.5.4).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-RESULT.
     MOVE 0 TO L-RESULT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-BT-KIND(WS-I) > 0 AND EN-DIM(WS-I) = L-DIM
                 AND FUNCTION ABS(L-X - EN-X(WS-I)) < 0.9875 AND FUNCTION ABS(L-Z - EN-Z(WS-I)) < 0.9875
                 AND L-Y - 0.01 < EN-Y(WS-I) + 0.5625 AND L-Y + 1.79 > EN-Y(WS-I)
             MOVE 1 TO L-RESULT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM BOAT-UNDER-FEET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BOAT-COLLIDES-NEW.
*> USING player row, the box of a claimed position, the box of the last accepted position (6 FLOAT-LONG each: min x, y, z, max x, y, z), hit in and out:
*> hit becomes 1 when a boat of the player's dimension that the player does not ride is "something new" (docs/protocol/59 section 8.5.3,
*> isEntityCollidingWithAnythingNew): its box overlaps the claimed box shrunk by 9.999999747378752E-6 (the query of 8.5.1 grows that by 1.0E-7 and needs a
*> positive overlap on every axis) and has no common volume with the old box shrunk by the same amount. A spectator meets nothing.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-SHRINK              FLOAT-LONG VALUE 0.000009999999747378752.
 01 WS-GROW                FLOAT-LONG VALUE 0.0000001.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-IN-NEW              BINARY-LONG.
 01 WS-IN-OLD              BINARY-LONG.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 01 L-NEW.
    05 L-N                 FLOAT-LONG OCCURS 6 TIMES.
 01 L-OLD.
    05 L-O                 FLOAT-LONG OCCURS 6 TIMES.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER L-NEW L-OLD L-HIT.
     IF PL-MODE(L-PLAYER) = 3
         GOBACK
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT OR L-HIT = 1
         IF EN-USED(WS-I) = 1 AND EN-BT-KIND(WS-I) > 0 AND EN-DIM(WS-I) = PL-DIM(L-PLAYER)
                 AND EN-VEHICLE(PL-ENTITY-ROW(L-PLAYER)) NOT = WS-I
             COMPUTE WS-B(1) = EN-X(WS-I) - 0.6875
             MOVE EN-Y(WS-I) TO WS-B(2)
             COMPUTE WS-B(3) = EN-Z(WS-I) - 0.6875
             COMPUTE WS-B(4) = EN-X(WS-I) + 0.6875
             COMPUTE WS-B(5) = EN-Y(WS-I) + 0.5625
             COMPUTE WS-B(6) = EN-Z(WS-I) + 0.6875
             MOVE 1 TO WS-IN-NEW WS-IN-OLD
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                 IF L-N(WS-A) + WS-SHRINK - WS-GROW - WS-B(WS-A + 3) >= 0 OR WS-B(WS-A) - L-N(WS-A + 3) + WS-SHRINK - WS-GROW >= 0
                     MOVE 0 TO WS-IN-NEW
                 END-IF
                 IF L-O(WS-A) + WS-SHRINK - WS-B(WS-A + 3) >= 0 OR WS-B(WS-A) - L-O(WS-A + 3) + WS-SHRINK >= 0
                     MOVE 0 TO WS-IN-OLD
                 END-IF
             END-PERFORM
             IF WS-IN-NEW = 1 AND WS-IN-OLD = 0
                 MOVE 1 TO L-HIT
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM BOAT-COLLIDES-NEW.
