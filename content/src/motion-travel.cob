*> The fluid contact of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 3; docs/protocol/29a-fluids.md
*> section 8; 59 section 2.2 steps 5 and 7). Moved from client/src/physics-fluid.cob with unchanged behaviour (plan "Execution mode",
*> Foundational); the fluid of a state is BSH-FLUID and its level BSH-LEVEL (CTBSHAPE.cpy), a face is solid for the flow when the state
*> has BSH-FLAG-FLOW-SOLID. MOTION-FLUIDS looks at the cells of the standing box (deflated by 0.001 on every side) that hold water or
*> lava: a cell whose fluid top (y + 1 under the same fluid, else amount / 9) is not below the feet counts, the height is the highest top
*> above the feet, and the eye is inside a fluid when it is in the cell of the entity's column between the cell's floor and its top. In
*> water the fall distance is reset (8.3 step 2). The current (8.3) is the flow vector of each such cell (MOTION-CELL-FLOW, 1.4), scaled
*> by the running height while that is below 0.4, averaged over the cells and multiplied by 0.014 (water), 0.0023333 (lava) or 0.007
*> (lava with MW-FAST-LAVA), lifted to 0.0045 when weaker and the entity is nearly at rest (MOTION-CURRENT); it is added to the velocity.
*> The tables are read whether or not they were built from a set (BSH-READY): a caller without an open set tables its own states.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-FLUID-UPDATE.
*> USING the motion state, the world access: the fluid update (59 section 2.2 step 5; a flying Player takes no current): sets MO-IN-WATER, MO-IN-LAVA, MO-EYES-WATER, MO-EYES-LAVA, MO-WATER-HEIGHT and MO-LAVA-HEIGHT of the position, resets MO-FALL-DISTANCE in water and adds the currents to MO-VX and MO-VZ.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-YA                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-ABOVE-KIND          BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-ABOVE-LEVEL         BINARY-LONG.
 01 WS-AMOUNT              BINARY-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-EYE                 FLOAT-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-E                   FLOAT-LONG VALUE 0.001.
 01 WS-HALF                FLOAT-LONG.
 01 WS-BOX-HEIGHT          FLOAT-LONG.
 01 WS-EYE-HEIGHT          FLOAT-LONG.
 01 WS-FALLING             BINARY-LONG.
 01 WS-ACC                 FLOAT-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-SUMS.
    05 WS-SUM OCCURS 2 TIMES.
       10 WS-SX            FLOAT-LONG.
       10 WS-SZ            FLOAT-LONG.
       10 WS-SC            BINARY-LONG.
 01 WS-STRENGTH-WATER      FLOAT-LONG VALUE 0.014.
 01 WS-STRENGTH-LAVA       FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     MOVE 0.0023333333333333335 TO WS-STRENGTH-LAVA
     MOVE 0 TO MO-IN-WATER MO-IN-LAVA MO-EYES-WATER MO-EYES-LAVA MO-WATER-HEIGHT MO-LAVA-HEIGHT
     INITIALIZE WS-SUMS
*>   The standing box and the eye of the Player's pose (MOTION-STAND-BOX, MOTION-EYE: 0.6 x 1.8 and 1.62 with a standard content set, 53 section 2.1). The cells scanned are those of
*>   the standing box in every pose: the depth MO-WATER-HEIGHT that the swimming steering reads (53 section 9.1) must not be cut to the 0.6 of the swimming box.
     CALL "MOTION-STAND-BOX" USING WS-HALF WS-BOX-HEIGHT
     CALL "MOTION-EYE" USING MO-POSE WS-EYE-HEIGHT
     COMPUTE WS-X0 = FUNCTION INTEGER(MO-X - WS-HALF + WS-E)
     COMPUTE WS-X1 = FUNCTION INTEGER(MO-X + WS-HALF - WS-E)
     COMPUTE WS-Y0 = FUNCTION INTEGER(MO-Y + WS-E)
     COMPUTE WS-Y1 = FUNCTION INTEGER(MO-Y + WS-BOX-HEIGHT - WS-E)
     COMPUTE WS-Z0 = FUNCTION INTEGER(MO-Z - WS-HALF + WS-E)
     COMPUTE WS-Z1 = FUNCTION INTEGER(MO-Z + WS-HALF - WS-E)
     COMPUTE WS-EYE = MO-Y + WS-EYE-HEIGHT
     COMPUTE WS-CX = FUNCTION INTEGER(MO-X)
     COMPUTE WS-CZ = FUNCTION INTEGER(MO-Z)
     PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1
         PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1
             PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1
                 CALL "MOTION-CELL-FLUID" USING MW-WORLD WS-X WS-Y WS-Z WS-KIND WS-LEVEL WS-LOADED
                 IF WS-KIND > 0
                     MOVE 8 TO WS-AMOUNT
                     IF WS-LEVEL > 0 AND WS-LEVEL < 8
                         COMPUTE WS-AMOUNT = 8 - WS-LEVEL
                     END-IF
                     COMPUTE WS-HEIGHT = WS-AMOUNT / 9
                     COMPUTE WS-YA = WS-Y + 1
                     CALL "MOTION-CELL-FLUID" USING MW-WORLD WS-X WS-YA WS-Z WS-ABOVE-KIND WS-ABOVE-LEVEL WS-LOADED
                     IF WS-ABOVE-KIND = WS-KIND
                         MOVE 1 TO WS-HEIGHT
                     END-IF
                     COMPUTE WS-TOP = WS-Y + WS-HEIGHT
                     IF WS-TOP >= MO-Y + WS-E
                         IF WS-KIND = 1
                             MOVE 1 TO MO-IN-WATER
                             COMPUTE MO-WATER-HEIGHT = FUNCTION MAX(MO-WATER-HEIGHT, WS-TOP - MO-Y)
                         ELSE
                             MOVE 1 TO MO-IN-LAVA
                             COMPUTE MO-LAVA-HEIGHT = FUNCTION MAX(MO-LAVA-HEIGHT, WS-TOP - MO-Y)
                         END-IF
                         MOVE 0 TO WS-FALLING
                         IF WS-LEVEL >= 8
                             MOVE 1 TO WS-FALLING
                         END-IF
                         CALL "MOTION-CELL-FLOW" USING MW-WORLD WS-X WS-Y WS-Z WS-KIND WS-AMOUNT WS-FALLING WS-FX WS-FZ
                         MOVE MO-WATER-HEIGHT TO WS-ACC
                         IF WS-KIND = 2
                             MOVE MO-LAVA-HEIGHT TO WS-ACC
                         END-IF
                         IF WS-ACC < 0.4
                             COMPUTE WS-FX = WS-FX * WS-ACC
                             COMPUTE WS-FZ = WS-FZ * WS-ACC
                         END-IF
                         COMPUTE WS-SX(WS-KIND) = WS-SX(WS-KIND) + WS-FX
                         COMPUTE WS-SZ(WS-KIND) = WS-SZ(WS-KIND) + WS-FZ
                         ADD 1 TO WS-SC(WS-KIND)
                         IF WS-X = WS-CX AND WS-Z = WS-CZ AND WS-EYE >= WS-Y AND WS-EYE <= WS-TOP
                             IF WS-KIND = 1
                                 MOVE 1 TO MO-EYES-WATER
                             ELSE
                                 MOVE 1 TO MO-EYES-LAVA
                             END-IF
                         END-IF
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     IF MO-IN-WATER = 1
         MOVE 0 TO MO-FALL-DISTANCE
     END-IF
     IF MO-FLYING = 1
         GOBACK
     END-IF
     CALL "MOTION-CURRENT" USING MO-STATE WS-SX(1) WS-SZ(1) WS-SC(1) WS-STRENGTH-WATER
*>   Lava pushes with 0.007 in a dimension with gameplay/fast_lava, else 0.007 / 3 (29a 8.3).
     IF MW-FAST-LAVA = 1
         MOVE 0.007 TO WS-STRENGTH-LAVA
     END-IF
     CALL "MOTION-CURRENT" USING MO-STATE WS-SX(2) WS-SZ(2) WS-SC(2) WS-STRENGTH-LAVA
     GOBACK.
 END PROGRAM MOTION-FLUID-UPDATE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-FLUIDS.
*> USING the motion state, the world access: steps 4, 5 and 7 of 59 section 2.2: in-powder-snow-last-tick takes the value of
*> in-powder-snow-now, which is cleared; the fluid update (MOTION-FLUID-UPDATE); then in lava the fall distance is halved.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     MOVE MO-SNOW-NOW TO MO-SNOW-LAST
     MOVE 0 TO MO-SNOW-NOW
     CALL "MOTION-FLUID-UPDATE" USING MO-STATE MW-WORLD
     IF MO-IN-LAVA = 1
         COMPUTE MO-FALL-DISTANCE = MO-FALL-DISTANCE * 0.5
     END-IF
     GOBACK.
 END PROGRAM MOTION-FLUIDS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SINK.
*> USING the motion state: step 19 of 59 section 2.2 (section 6.3): in water with shift held and affected by fluids (not flying)
*> MO-VY less 0.03999999910593033. Not in lava.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SINK                FLOAT-LONG VALUE 0.03999999910593033.
 LINKAGE SECTION.
 COPY CTMOTION.
 PROCEDURE DIVISION USING MO-STATE.
     IF MO-IN-WATER = 1 AND MO-SHIFT = 1 AND MO-FLYING = 0
         COMPUTE MO-VY = MO-VY - WS-SINK
     END-IF
     GOBACK.
 END PROGRAM MOTION-SINK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CURRENT.
*> USING the motion state, summed flow x and z (FLOAT-LONG), cell count, strength (FLOAT-LONG): applyCurrentTo (29a 8.3) for a Player:
*> nothing for no cells or a summed flow of squared length under 0.00001; else the flow averaged times the strength, lifted to
*> length 0.0045 when shorter and the speed (MO-VX, MO-VZ) is under 0.003 on both axes; added to MO-VX and MO-VZ.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-CX                  FLOAT-LONG.
 01 WS-CZ                  FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 01 L-SX                   FLOAT-LONG.
 01 L-SZ                   FLOAT-LONG.
 01 L-COUNT                BINARY-LONG.
 01 L-STRENGTH             FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE L-SX L-SZ L-COUNT L-STRENGTH.
     IF L-COUNT > 0 AND L-SX * L-SX + L-SZ * L-SZ >= 0.00001
         COMPUTE WS-CX = L-SX / L-COUNT * L-STRENGTH
         COMPUTE WS-CZ = L-SZ / L-COUNT * L-STRENGTH
         COMPUTE WS-LEN = FUNCTION SQRT(WS-CX * WS-CX + WS-CZ * WS-CZ)
         IF FUNCTION ABS(MO-VX) < 0.003 AND FUNCTION ABS(MO-VZ) < 0.003 AND WS-LEN < 0.0045
             COMPUTE WS-CX = WS-CX / WS-LEN * 0.0045
             COMPUTE WS-CZ = WS-CZ / WS-LEN * 0.0045
         END-IF
         COMPUTE MO-VX = MO-VX + WS-CX
         COMPUTE MO-VZ = MO-VZ + WS-CZ
     END-IF
     GOBACK.
 END PROGRAM MOTION-CURRENT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CELL-FLOW.
*> USING the world access, x, y, z of a cell holding the fluid, kind (1 water, 2 lava), amount, falling (1 or 0), flow x and z out
*> (FLOAT-LONG): the flow vector of 1.4, horizontal part: each side that is empty or the same fluid adds (step) x (own height less the
*> side's own height), or, for an empty side that does not block, own height less (the height of the same fluid below it less 0.8888889);
*> normalised; a falling cell beside a solid face (a side, or the cell above it, opaque) keeps 1 / sqrt(37) of that (normalised, 6 down,
*> normalised again). A neighbour is solid when its state has BSH-FLAG-FLOW-SOLID.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-SIDE-SOLID          BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-AMT                 BINARY-LONG.
 01 WS-OWN                 FLOAT-LONG.
 01 WS-NH                  FLOAT-LONG.
 01 WS-DELTA               FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-SOLID               BINARY-LONG.
 01 WS-STEPX.
    05 WS-SXV              BINARY-LONG OCCURS 4 TIMES.
 01 WS-STEPZ.
    05 WS-SZV              BINARY-LONG OCCURS 4 TIMES.
 01 WS-SUMX                FLOAT-LONG.
 01 WS-SUMZ                FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-KIND                 BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 01 L-FALLING              BINARY-LONG.
 01 L-FX                   FLOAT-LONG.
 01 L-FZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-KIND L-AMOUNT L-FALLING L-FX L-FZ.
*>   The four sides: north (0, -1), south (0, 1), east (1, 0), west (-1, 0).
     MOVE 0 TO WS-SXV(1) WS-SXV(2)
     MOVE 1 TO WS-SXV(3)
     MOVE -1 TO WS-SXV(4)
     MOVE -1 TO WS-SZV(1)
     MOVE 1 TO WS-SZV(2)
     MOVE 0 TO WS-SZV(3) WS-SZV(4)
     COMPUTE WS-OWN = L-AMOUNT / 9
     MOVE 0 TO WS-SUMX WS-SUMZ WS-SOLID L-FX L-FZ
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         COMPUTE WS-NX = L-X + WS-SXV(WS-I)
         COMPUTE WS-NZ = L-Z + WS-SZV(WS-I)
         CALL "MOTION-CELL-FLUID" USING MW-WORLD WS-NX L-Y WS-NZ WS-KIND WS-LEVEL WS-SIDE-SOLID
         IF WS-KIND = 0 AND WS-SIDE-SOLID = 1
             MOVE 1 TO WS-SOLID
         END-IF
         IF WS-KIND = 0 OR WS-KIND = L-KIND
             MOVE 0 TO WS-NH WS-DELTA
             IF WS-KIND = L-KIND
                 MOVE 8 TO WS-AMT
                 IF WS-LEVEL > 0 AND WS-LEVEL < 8
                     COMPUTE WS-AMT = 8 - WS-LEVEL
                 END-IF
                 COMPUTE WS-NH = WS-AMT / 9
                 COMPUTE WS-DELTA = WS-OWN - WS-NH
             END-IF
             IF WS-KIND = 0 AND WS-SIDE-SOLID = 0
                 COMPUTE WS-NY = L-Y - 1
                 CALL "MOTION-CELL-FLUID" USING MW-WORLD WS-NX WS-NY WS-NZ WS-KIND WS-LEVEL WS-LOADED
                 IF WS-KIND = L-KIND
                     MOVE 8 TO WS-AMT
                     IF WS-LEVEL > 0 AND WS-LEVEL < 8
                         COMPUTE WS-AMT = 8 - WS-LEVEL
                     END-IF
                     COMPUTE WS-DELTA = WS-OWN - (WS-AMT / 9 - 0.8888889)
                 END-IF
             END-IF
             COMPUTE WS-SUMX = WS-SUMX + WS-SXV(WS-I) * WS-DELTA
             COMPUTE WS-SUMZ = WS-SUMZ + WS-SZV(WS-I) * WS-DELTA
         END-IF
         IF L-FALLING = 1
             COMPUTE WS-NY = L-Y + 1
             CALL "MOTION-CELL-FLUID" USING MW-WORLD WS-NX WS-NY WS-NZ WS-KIND WS-LEVEL WS-SIDE-SOLID
             IF WS-KIND = 0 AND WS-SIDE-SOLID = 1
                 MOVE 1 TO WS-SOLID
             END-IF
         END-IF
     END-PERFORM
     COMPUTE WS-LEN = FUNCTION SQRT(WS-SUMX * WS-SUMX + WS-SUMZ * WS-SUMZ)
     IF WS-LEN > 0.00001
         COMPUTE L-FX = WS-SUMX / WS-LEN
         COMPUTE L-FZ = WS-SUMZ / WS-LEN
         IF L-FALLING = 1 AND WS-SOLID = 1
             COMPUTE L-FX = L-FX / FUNCTION SQRT(37)
             COMPUTE L-FZ = L-FZ / FUNCTION SQRT(37)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MOTION-CELL-FLOW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CELL-FLUID.
*> USING the world access, block x, y, z, fluid out (0 none, 1 water, 2 lava: BSH-FLUID), level out (BSH-LEVEL), solid out (1 when the
*> state has BSH-FLAG-FLOW-SOLID), all BINARY-LONG: the fluid of a cell through the cell program; a cell that is not loaded holds none.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-FLUID                BINARY-LONG.
 01 L-LEVEL                BINARY-LONG.
 01 L-SOLID                BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-FLUID L-LEVEL L-SOLID.
     MOVE 0 TO L-FLUID L-LEVEL L-SOLID WS-STATE
     MOVE 1 TO WS-LOADED
     CALL MW-CELL-PROGRAM USING MW-HANDLE L-X L-Y L-Z WS-STATE WS-LOADED
     IF WS-LOADED = 1 AND WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
         MOVE BSH-FLUID(WS-STATE + 1) TO L-FLUID
         MOVE BSH-LEVEL(WS-STATE + 1) TO L-LEVEL
         COMPUTE WS-Q = BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-FLOW-SOLID
         COMPUTE L-SOLID = FUNCTION MOD(WS-Q, 2)
     END-IF
     GOBACK.
 END PROGRAM MOTION-CELL-FLUID.

*> The input of the motion engine (docs/protocol/59-player-movement-simulation.md section 3). Where 59 marks single precision the
*> value goes through a FLOAT-SHORT field and back (research R1 of specs/003-vanilla-movement).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-KEY-VECTOR.
*> USING mx (+1 left only, -1 right only, else 0), mz (+1 forward only, -1 backward only, else 0), both BINARY-LONG, x and z out
*> (FLOAT-LONG): the move vector of 59 section 3.1, normalised in single precision; (0, 0) when its length is under 1.0E-4.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-D                   FLOAT-LONG.
 01 WS-L                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 LINKAGE SECTION.
 01 L-MX                   BINARY-LONG.
 01 L-MZ                   BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 PROCEDURE DIVISION USING L-MX L-MZ L-X L-Z.
     MOVE 0 TO L-X L-Z
     COMPUTE WS-D = FUNCTION SQRT(L-MX * L-MX + L-MZ * L-MZ)
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-L
     IF WS-L < 0.0001
         GOBACK
     END-IF
     COMPUTE WS-D = L-MX / WS-L
     MOVE WS-D TO WS-F
     MOVE WS-F TO L-X
     COMPUTE WS-D = L-MZ / WS-L
     MOVE WS-D TO WS-F
     MOVE WS-F TO L-Z
     GOBACK.
 END PROGRAM MOTION-KEY-VECTOR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-MODIFY-INPUT.
*> USING x and z of the move vector (FLOAT-LONG, changed in place), the multiplier of the item being used (FLOAT-LONG; 1 when no
*> item is used), moving slowly (BINARY-LONG 1 or 0), the sneaking speed attribute (FLOAT-LONG): the modifiers of 59 section 3.2 in
*> their order, every product in single precision: 0.98, the item's multiplier, the sneaking speed, the square correction. A zero
*> vector passes unchanged. The result's x is the strafe impulse and its z the forward impulse.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-K                   FLOAT-LONG.
 01 WS-L                   FLOAT-LONG.
 01 WS-INV                 FLOAT-LONG.
 01 WS-UX                  FLOAT-LONG.
 01 WS-UZ                  FLOAT-LONG.
 01 WS-AX                  FLOAT-LONG.
 01 WS-AZ                  FLOAT-LONG.
 01 WS-R                   FLOAT-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-M                   FLOAT-LONG.
 LINKAGE SECTION.
 01 L-X                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-ITEM                 FLOAT-LONG.
 01 L-SLOW                 BINARY-LONG.
 01 L-SNEAK                FLOAT-LONG.
 PROCEDURE DIVISION USING L-X L-Z L-ITEM L-SLOW L-SNEAK.
     IF L-X = 0 AND L-Z = 0
         GOBACK
     END-IF
*>   1 to 3: the factors, each a single-precision product.
     MOVE 0.98 TO WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-K
     CALL "MOTION-SCALE32" USING L-X L-Z WS-K
     IF L-ITEM NOT = 1
         MOVE L-ITEM TO WS-F
         MOVE WS-F TO WS-K
         CALL "MOTION-SCALE32" USING L-X L-Z WS-K
     END-IF
     IF L-SLOW = 1
         MOVE L-SNEAK TO WS-F
         MOVE WS-F TO WS-K
         CALL "MOTION-SCALE32" USING L-X L-Z WS-K
     END-IF
*>   4: the square correction.
     COMPUTE WS-D = L-X * L-X + L-Z * L-Z
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-D
     COMPUTE WS-D = FUNCTION SQRT(WS-D)
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-L
     IF WS-L <= 0
         GOBACK
     END-IF
     COMPUTE WS-D = 1 / WS-L
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-INV
     MOVE L-X TO WS-UX
     MOVE L-Z TO WS-UZ
     CALL "MOTION-SCALE32" USING WS-UX WS-UZ WS-INV
     COMPUTE WS-AX = FUNCTION ABS(WS-UX)
     COMPUTE WS-AZ = FUNCTION ABS(WS-UZ)
     IF WS-AZ > WS-AX
         COMPUTE WS-D = WS-AX / WS-AZ
     ELSE
         COMPUTE WS-D = WS-AZ / WS-AX
     END-IF
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-R
     COMPUTE WS-D = WS-R * WS-R
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-D
     COMPUTE WS-D = 1 + WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-D
     COMPUTE WS-D = FUNCTION SQRT(WS-D)
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-DIST
     COMPUTE WS-D = WS-L * WS-DIST
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-M
     IF WS-M > 1
         MOVE 1 TO WS-M
     END-IF
     CALL "MOTION-SCALE32" USING WS-UX WS-UZ WS-M
     MOVE WS-UX TO L-X
     MOVE WS-UZ TO L-Z
     GOBACK.
 END PROGRAM MOTION-MODIFY-INPUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SCALE32.
*> USING x, z (FLOAT-LONG, changed in place), a factor (FLOAT-LONG holding a single-precision value): both multiplied by the factor in
*> single precision.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 LINKAGE SECTION.
 01 L-X                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-K                    FLOAT-LONG.
 PROCEDURE DIVISION USING L-X L-Z L-K.
     COMPUTE WS-D = L-X * L-K
     MOVE WS-D TO WS-F
     MOVE WS-F TO L-X
     COMPUTE WS-D = L-Z * L-K
     MOVE WS-D TO WS-F
     MOVE WS-F TO L-Z
     GOBACK.
 END PROGRAM MOTION-SCALE32.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SINCOS.
*> USING an angle in degrees (FLOAT-LONG), sine and cosine out (FLOAT-LONG): the table functions of docs/protocol/39-portals.md
*> section 6.3 for the float angle f32(degrees x 0.017453292f) (59 conventions): a table of 65536 floats, entry i the float of
*> sin(i / 10430.378350470453), built at the first call; sine is entry (long)(x * 10430.378350470453) & 65535 and cosine the entry
*> of that product plus 16384.0, the conversion truncating toward zero and a negative index wrapping.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-TABLE.
    05 WS-SINE             FLOAT-SHORT OCCURS 65536 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-DEG                 FLOAT-LONG.
 01 WS-K                   FLOAT-LONG.
 01 WS-RAD                 FLOAT-LONG.
 01 WS-LONG                BINARY-DOUBLE.
 01 WS-INDEX               BINARY-LONG.
 LINKAGE SECTION.
 01 L-DEGREES              FLOAT-LONG.
 01 L-SIN                  FLOAT-LONG.
 01 L-COS                  FLOAT-LONG.
 PROCEDURE DIVISION USING L-DEGREES L-SIN L-COS.
     IF WS-READY = 0
         PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 65535
             COMPUTE WS-D = WS-I / 10430.378350470453
             COMPUTE WS-D = FUNCTION SIN(WS-D)
             MOVE WS-D TO WS-SINE(WS-I + 1)
         END-PERFORM
         MOVE 1 TO WS-READY
     END-IF
     MOVE L-DEGREES TO WS-F
     MOVE WS-F TO WS-DEG
     MOVE 0.017453292 TO WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-K
     COMPUTE WS-D = WS-DEG * WS-K
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-RAD
     COMPUTE WS-LONG = FUNCTION INTEGER-PART(WS-RAD * 10430.378350470453)
     COMPUTE WS-INDEX = FUNCTION MOD(WS-LONG, 65536)
     MOVE WS-SINE(WS-INDEX + 1) TO L-SIN
     COMPUTE WS-LONG = FUNCTION INTEGER-PART(WS-RAD * 10430.378350470453 + 16384.0)
     COMPUTE WS-INDEX = FUNCTION MOD(WS-LONG, 65536)
     MOVE WS-SINE(WS-INDEX + 1) TO L-COS
     GOBACK.
 END PROGRAM MOTION-SINCOS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-RELATIVE.
*> USING the motion state, an acceleration (FLOAT-LONG holding a single-precision value): the input-to-velocity step of 59 section
*> 3.3. The impulse (MO-STRAFE, 0, MO-FORWARD) adds nothing when its squared length is under 1.0E-7, is normalised when that is above
*> 1, is multiplied by the acceleration and turned by the table sine and cosine of MO-YAW: (x c - z s, z c + x s) is added to MO-VX
*> and MO-VZ. The pitch never enters.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SQ                  FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-IX                  FLOAT-LONG.
 01 WS-IZ                  FLOAT-LONG.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 01 L-ACCEL                FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE L-ACCEL.
     COMPUTE WS-SQ = MO-STRAFE * MO-STRAFE + MO-FORWARD * MO-FORWARD
     IF WS-SQ < 0.0000001
         GOBACK
     END-IF
     MOVE MO-STRAFE TO WS-IX
     MOVE MO-FORWARD TO WS-IZ
*>   Float items compare with a relative tolerance (cobolcraft-cobol): "above 1" is judged on the difference.
     IF WS-SQ - 1 > 0
         COMPUTE WS-LEN = FUNCTION SQRT(WS-SQ)
         COMPUTE WS-IX = WS-IX / WS-LEN
         COMPUTE WS-IZ = WS-IZ / WS-LEN
     END-IF
     COMPUTE WS-IX = WS-IX * L-ACCEL
     COMPUTE WS-IZ = WS-IZ * L-ACCEL
     CALL "MOTION-SINCOS" USING MO-YAW WS-SIN WS-COS
     COMPUTE MO-VX = MO-VX + WS-IX * WS-COS - WS-IZ * WS-SIN
     COMPUTE MO-VZ = MO-VZ + WS-IZ * WS-COS + WS-IX * WS-SIN
     GOBACK.
 END PROGRAM MOTION-RELATIVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-PUSH-OUT.
*> USING the motion state, the world access: the push out of suffocating blocks of 59 section 4.4 (step 14 of 59 section 2.2). Four
*> probes at (x - w, z + w), (x - w, z - w), (x + w, z - w), (x + w, z + w) with w = the box width x 0.35. A probe whose cell
*> suffocates (MOTION-SUFFOCATES) takes, among WEST, EAST, NORTH and SOUTH in that order, the side with a neighbour cell that does
*> not suffocate and the strictly smallest distance (the probe's offset in the cell, 1 - offset for EAST and SOUTH), and sets the
*> velocity on that side's axis to -0.1 (WEST, NORTH) or 0.1 (EAST, SOUTH); the other components are kept.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SIGNS.
    05 FILLER              PIC S9 VALUE -1.
    05 FILLER              PIC S9 VALUE 1.
    05 FILLER              PIC S9 VALUE -1.
    05 FILLER              PIC S9 VALUE -1.
    05 FILLER              PIC S9 VALUE 1.
    05 FILLER              PIC S9 VALUE -1.
    05 FILLER              PIC S9 VALUE 1.
    05 FILLER              PIC S9 VALUE 1.
 01 FILLER REDEFINES WS-SIGNS.
    05 WS-PROBE            OCCURS 4 TIMES.
       10 WS-SX            PIC S9.
       10 WS-SZ            PIC S9.
 01 WS-SIDES.
    05 FILLER              PIC S9 VALUE -1.
    05 FILLER              PIC S9 VALUE 0.
    05 FILLER              PIC S9 VALUE 1.
    05 FILLER              PIC S9 VALUE 0.
    05 FILLER              PIC S9 VALUE 0.
    05 FILLER              PIC S9 VALUE -1.
    05 FILLER              PIC S9 VALUE 0.
    05 FILLER              PIC S9 VALUE 1.
 01 FILLER REDEFINES WS-SIDES.
    05 WS-SIDE             OCCURS 4 TIMES.
       10 WS-NX            PIC S9.
       10 WS-NZ            PIC S9.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-W                   FLOAT-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-OX                  FLOAT-LONG.
 01 WS-OZ                  FLOAT-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-BEST                FLOAT-LONG.
 01 WS-PUSH                FLOAT-LONG VALUE 0.1.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-QX                  BINARY-LONG.
 01 WS-QZ                  BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-PICK                BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     COMPUTE WS-W = WS-HALF * 2 * 0.35
     COMPUTE WS-TOP = MO-Y + WS-HEIGHT
     PERFORM VARYING WS-P FROM 1 BY 1 UNTIL WS-P > 4
         COMPUTE WS-PX = MO-X + WS-SX(WS-P) * WS-W
         COMPUTE WS-PZ = MO-Z + WS-SZ(WS-P) * WS-W
         COMPUTE WS-CX = FUNCTION INTEGER(WS-PX)
         COMPUTE WS-CZ = FUNCTION INTEGER(WS-PZ)
         CALL "MOTION-SUFFOCATES" USING MW-WORLD WS-CX WS-CZ MO-Y WS-TOP WS-HIT
         IF WS-HIT = 1
             COMPUTE WS-OX = WS-PX - WS-CX
             COMPUTE WS-OZ = WS-PZ - WS-CZ
             MOVE 0 TO WS-PICK
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 4
                 COMPUTE WS-QX = WS-CX + WS-NX(WS-S)
                 COMPUTE WS-QZ = WS-CZ + WS-NZ(WS-S)
                 CALL "MOTION-SUFFOCATES" USING MW-WORLD WS-QX WS-QZ MO-Y WS-TOP WS-HIT
                 IF WS-HIT = 0
                     EVALUATE WS-S
                         WHEN 1
                             MOVE WS-OX TO WS-DIST
                         WHEN 2
                             COMPUTE WS-DIST = 1 - WS-OX
                         WHEN 3
                             MOVE WS-OZ TO WS-DIST
                         WHEN OTHER
                             COMPUTE WS-DIST = 1 - WS-OZ
                     END-EVALUATE
                     IF WS-PICK = 0 OR WS-DIST - WS-BEST < 0
                         MOVE WS-S TO WS-PICK
                         MOVE WS-DIST TO WS-BEST
                     END-IF
                 END-IF
             END-PERFORM
             EVALUATE WS-PICK
                 WHEN 1
                     COMPUTE MO-VX = 0 - WS-PUSH
                 WHEN 2
                     MOVE WS-PUSH TO MO-VX
                 WHEN 3
                     COMPUTE MO-VZ = 0 - WS-PUSH
                 WHEN 4
                     MOVE WS-PUSH TO MO-VZ
             END-EVALUATE
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-PUSH-OUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SUFFOCATES.
*> USING the world access, block x, z (BINARY-LONG), bottom y, top y (FLOAT-LONG), hit out: 1 when the column of the cell (x, z)
*> from the bottom to the top, shrunk by 1.0E-7, holds a suffocating block (the bit BSH-FLAG-SUFFOCATE of BSH-FLAGS, set for the
*> full cubes of the blocks of the predicate of 24; 59 section 4.4 step 1). A cell that is not loaded does not suffocate.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-EPSILON             FLOAT-LONG VALUE 0.0000001.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-BOTTOM               FLOAT-LONG.
 01 L-TOP                  FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Z L-BOTTOM L-TOP L-HIT.
     MOVE 0 TO L-HIT
     COMPUTE WS-Y0 = FUNCTION INTEGER(L-BOTTOM + WS-EPSILON)
     COMPUTE WS-Y1 = FUNCTION INTEGER(L-TOP - WS-EPSILON)
     PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1 OR L-HIT = 1
         CALL "MOTION-CELL-STATE" USING MW-WORLD L-X WS-Y L-Z WS-STATE WS-LOADED
         IF WS-LOADED = 1
             COMPUTE WS-Q = BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-SUFFOCATE
             IF FUNCTION MOD(WS-Q, 2) = 1
                 MOVE 1 TO L-HIT
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-SUFFOCATES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-FLY-INPUT.
*> USING the motion state: the flight steps before the clean-up (59 section 2.2 steps 20 and 21) of a flying player: with
*> n = (1 if MO-JUMPING) - (1 if MO-SHIFT) not 0, MO-VY gains f32(f32(n x flying speed) x 3.0f) (59 section 6.4: 0.15000000596
*> with 0.05), and the fall distance is 0. Nothing for a player who is not flying.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-F                   FLOAT-SHORT.
 01 WS-D                   FLOAT-LONG.
 01 WS-N                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 PROCEDURE DIVISION USING MO-STATE.
     IF MO-FLYING = 1
         COMPUTE WS-N = MO-JUMPING - MO-SHIFT
         IF WS-N NOT = 0
             MOVE MO-FLY-SPEED TO WS-F
             COMPUTE WS-D = WS-N * WS-F
             MOVE WS-D TO WS-F
             COMPUTE WS-D = WS-F * 3
             MOVE WS-D TO WS-F
             COMPUTE MO-VY = MO-VY + WS-F
         END-IF
         MOVE 0 TO MO-FALL-DISTANCE
     END-IF
     GOBACK.
 END PROGRAM MOTION-FLY-INPUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CLEANUP.
*> USING the motion state, the world access (not read): the velocity clean-up of 59 section 4.3 for a player: MO-VX and MO-VZ both
*> become 0 when vx^2 + vz^2 is under 9.0E-6, MO-VY becomes 0 when its size is under 0.003. Both comparisons are strict and are
*> made on a difference (two float items compare with a relative tolerance).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-D                   FLOAT-LONG.
*> The thresholds as doubles: a decimal literal in the subtraction is not the double the documents compare with.
 01 WS-FLAT                FLOAT-LONG VALUE 0.000009.
 01 WS-UP                  FLOAT-LONG VALUE 0.003.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     COMPUTE WS-D = MO-VX * MO-VX + MO-VZ * MO-VZ - WS-FLAT
     IF WS-D < 0
         MOVE 0 TO MO-VX MO-VZ
     END-IF
     COMPUTE WS-D = FUNCTION ABS(MO-VY) - WS-UP
     IF WS-D < 0
         MOVE 0 TO MO-VY
     END-IF
     GOBACK.
 END PROGRAM MOTION-CLEANUP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-JUMP-FACTOR.
*> USING the motion state, the world access, factor out (FLOAT-LONG holding a single-precision value): the block jump factor of 59
*> section 8.4: the factor of the block that holds the feet position (BSH-JUMP, thousandths, 0 for 1); when exactly 1, that of the
*> below-affecting cell (MOTION-ON-POS).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-WHICH               BINARY-LONG VALUE 0.
 01 WS-THOUSANDTHS         BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-FACTOR               FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-FACTOR.
     COMPUTE WS-X = FUNCTION INTEGER(MO-X)
     COMPUTE WS-Y = FUNCTION INTEGER(MO-Y)
     COMPUTE WS-Z = FUNCTION INTEGER(MO-Z)
     CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE 0 TO WS-THOUSANDTHS
     IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
         MOVE BSH-JUMP(WS-STATE + 1) TO WS-THOUSANDTHS
     END-IF
     IF WS-THOUSANDTHS = 0
         CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-X WS-Y WS-Z
         CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-STATE WS-LOADED
         IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
             MOVE BSH-JUMP(WS-STATE + 1) TO WS-THOUSANDTHS
         END-IF
     END-IF
     MOVE 1 TO L-FACTOR
     IF WS-THOUSANDTHS NOT = 0
         COMPUTE WS-D = WS-THOUSANDTHS / 1000
         MOVE WS-D TO WS-F
         MOVE WS-F TO L-FACTOR
     END-IF
     GOBACK.
 END PROGRAM MOTION-JUMP-FACTOR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-GROUND-JUMP.
*> USING the motion state, the world access: the ground jump of 59 section 6.2. The power is, in single precision, the jump
*> strength (the attribute's default 0.42f) times the block jump factor, plus 0.1f x (amplifier + 1) with Jump Boost; MO-VY
*> becomes the greater of the power and itself, and a sprinting player gains (-sin(yaw) x 0.2, 0, cos(yaw) x 0.2) with the table
*> sine and cosine. The stop of 6.2 at a power of 1.0E-5 or less has no branch: the strength is the constant 0.42f, the block
*> jump factor is at least 0.001 (BSH-JUMP, thousandths) and the amplifier is 0 or more, so the power is at least 0.00042.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-FACTOR              FLOAT-LONG.
 01 WS-STRENGTH            FLOAT-LONG.
 01 WS-TENTH               FLOAT-LONG.
 01 WS-POWER               FLOAT-LONG.
 01 WS-BOOST               FLOAT-LONG.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 01 WS-PUSH                FLOAT-LONG VALUE 0.2.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     CALL "MOTION-JUMP-FACTOR" USING MO-STATE MW-WORLD WS-FACTOR
     MOVE 0.42 TO WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-STRENGTH
     COMPUTE WS-D = WS-STRENGTH * WS-FACTOR
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-POWER
     MOVE 0 TO WS-BOOST
     IF MO-JUMP-BOOST >= 0
         MOVE 0.1 TO WS-D
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-TENTH
         COMPUTE WS-D = WS-TENTH * (MO-JUMP-BOOST + 1)
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-BOOST
     END-IF
     COMPUTE WS-D = WS-POWER + WS-BOOST
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-POWER
     COMPUTE WS-D = WS-POWER - MO-VY
     IF WS-D > 0
         MOVE WS-POWER TO MO-VY
     END-IF
     IF MO-SPRINTING = 1
         CALL "MOTION-SINCOS" USING MO-YAW WS-SIN WS-COS
         COMPUTE MO-VX = MO-VX - WS-SIN * WS-PUSH
         COMPUTE MO-VZ = MO-VZ + WS-COS * WS-PUSH
     END-IF
     GOBACK.
 END PROGRAM MOTION-GROUND-JUMP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-JUMP.
*> USING the motion state, the world access: step 22 of 59 section 2.2 (the ground jump delay MO-JUMP-DELAY counts down while above
*> 0) and the jump decision of section 6.1. Jump not held (MO-JUMPING 0) or flying: the delay becomes 0, nothing else. Otherwise,
*> with h the lava height in lava, else the water height, W = in water and h above 0, and the threshold 0.4, the first of:
*> W and (off the ground or h above the threshold): swim up (MO-VY + 0.03999999910593033, section 6.3); in lava and (off the
*> ground or h above the threshold): the same; (on the ground, or W with h not above the threshold) and the delay 0: the ground
*> jump (MOTION-GROUND-JUMP), delay 10.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-H                   FLOAT-LONG.
 01 WS-W                   BINARY-LONG.
 01 WS-HIGH                BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-THRESHOLD           FLOAT-LONG VALUE 0.4.
 01 WS-SWIM                FLOAT-LONG VALUE 0.03999999910593033.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     IF MO-JUMP-DELAY > 0
         SUBTRACT 1 FROM MO-JUMP-DELAY
     END-IF
     IF MO-JUMPING = 0 OR MO-FLYING = 1
         MOVE 0 TO MO-JUMP-DELAY
         GOBACK
     END-IF
     MOVE MO-WATER-HEIGHT TO WS-H
     IF MO-IN-LAVA = 1
         MOVE MO-LAVA-HEIGHT TO WS-H
     END-IF
     MOVE 0 TO WS-W WS-HIGH
     IF MO-IN-WATER = 1 AND WS-H > 0
         MOVE 1 TO WS-W
     END-IF
     COMPUTE WS-D = WS-H - WS-THRESHOLD
     IF WS-D > 0
         MOVE 1 TO WS-HIGH
     END-IF
     EVALUATE TRUE
         WHEN (WS-W = 1 OR MO-IN-LAVA = 1) AND (MO-ON-GROUND = 0 OR WS-HIGH = 1)
             COMPUTE MO-VY = MO-VY + WS-SWIM
         WHEN (MO-ON-GROUND = 1 OR (WS-W = 1 AND WS-HIGH = 0)) AND MO-JUMP-DELAY = 0
             CALL "MOTION-GROUND-JUMP" USING MO-STATE MW-WORLD
             MOVE 10 TO MO-JUMP-DELAY
     END-EVALUATE
     GOBACK.
 END PROGRAM MOTION-JUMP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-CLIMBABLE.
*> USING the motion state, the world access, climbable out (BINARY-LONG): on a climbable (59 section 7.3): 0 for a spectator and
*> for a flying Player; else by the state of the one cell that holds the feet position (BSH-CLIMB): 1 a state of the tag
*> climbable, 2 scaffolding, 1 a ladder, 1 an open trapdoor when the cell directly below holds a ladder of the same facing.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-BELOW               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-CLIMB                BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-CLIMB.
     MOVE 0 TO L-CLIMB
     IF MO-SPECTATOR = 1 OR MO-FLYING = 1
         GOBACK
     END-IF
     COMPUTE WS-X = FUNCTION INTEGER(MO-X)
     COMPUTE WS-Y = FUNCTION INTEGER(MO-Y)
     COMPUTE WS-Z = FUNCTION INTEGER(MO-Z)
     CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-STATE WS-LOADED
     IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
         EVALUATE BSH-CLIMB(WS-STATE + 1)
             WHEN 1
             WHEN 3
                 MOVE 1 TO L-CLIMB
             WHEN 2
                 MOVE 2 TO L-CLIMB
             WHEN 4
                 SUBTRACT 1 FROM WS-Y
                 CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-BELOW WS-LOADED
                 IF WS-BELOW > 0 AND WS-BELOW < BSH-MAX-STATES
                     IF BSH-CLIMB(WS-BELOW + 1) = 3 AND BSH-FACING(WS-BELOW + 1) = BSH-FACING(WS-STATE + 1)
                         MOVE 1 TO L-CLIMB
                     END-IF
                 END-IF
         END-EVALUATE
     END-IF
     GOBACK.
 END PROGRAM MOTION-CLIMBABLE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-FLUID-FALL.
*> USING the motion state, the effective gravity (FLOAT-LONG), falling (BINARY-LONG, 1 when MO-VY was not above 0 at the entry of the
*> travel): the fluid falling adjustment of 59 section 7.4 step 8 on MO-VY: nothing with gravity 0 or while sprinting; falling and
*> |vy - 0.005| at least 0.003 and |vy - g/16| under 0.003: -0.003; else vy less g/16.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-A                   FLOAT-LONG.
 01 WS-B                   FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 01 L-G                    FLOAT-LONG.
 01 L-FALLING              BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE L-G L-FALLING.
     IF L-G = 0 OR MO-SPRINTING = 1
         GOBACK
     END-IF
     COMPUTE WS-A = FUNCTION ABS(MO-VY - 0.005) - 0.003
     COMPUTE WS-B = FUNCTION ABS(MO-VY - L-G / 16) - 0.003
     IF L-FALLING = 1 AND WS-A >= 0 AND WS-B < 0
         MOVE -0.003 TO MO-VY
     ELSE
         COMPUTE MO-VY = MO-VY - L-G / 16
     END-IF
     GOBACK.
 END PROGRAM MOTION-FLUID-FALL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-TRAVEL-WATER.
*> USING the motion state, the world access: the water branch of travel (59 section 7.4; 53 section 9.2). The drag d is 0.9f
*> sprinting, else 0.8f, the acceleration a 0.02f; the water movement efficiency e (MO-ATTR-WATER as a float, halved off the ground),
*> when above 0, moves d toward 0.54600006f and a toward the speed MO-ATTR-SPEED by e, in single precision; Dolphin's Grace makes
*> d 0.96f. Then MOTION-RELATIVE with a, MOTION-MOVE, the velocity (vx d, vy 0.8f, vz d) and the fluid falling adjustment with the
*> gravity and the falling flag taken at the entry.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-DRAG                FLOAT-LONG.
 01 WS-ACCEL               FLOAT-LONG.
 01 WS-E                   FLOAT-LONG.
 01 WS-K                   FLOAT-LONG.
 01 WS-SPEED               FLOAT-LONG.
 01 WS-VDRAG               FLOAT-LONG.
 01 WS-G                   FLOAT-LONG.
 01 WS-FALLING             BINARY-LONG.
 01 WS-START-Y             FLOAT-LONG.
 01 WS-CLIMB               BINARY-LONG.
 01 WS-VECTOR.
    05 WS-V                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-KIND                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     MOVE 0 TO WS-FALLING
     IF MO-VY <= 0
         MOVE 1 TO WS-FALLING
     END-IF
     MOVE MO-Y TO WS-START-Y
     CALL "MOTION-GRAVITY" USING MO-STATE WS-G
*>   Steps 1 to 3.
     MOVE 0.8 TO WS-D
     IF MO-SPRINTING = 1
         MOVE 0.9 TO WS-D
     END-IF
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-DRAG
     MOVE 0.02 TO WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-ACCEL
     MOVE MO-ATTR-WATER TO WS-F
     MOVE WS-F TO WS-E
     IF MO-ON-GROUND = 0
         COMPUTE WS-D = WS-E * 0.5
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-E
     END-IF
     IF WS-E > 0
         MOVE 0.54600006 TO WS-D
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-K
         COMPUTE WS-D = WS-K - WS-DRAG
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-D
         COMPUTE WS-D = WS-D * WS-E
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-D
         COMPUTE WS-D = WS-DRAG + WS-D
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-DRAG
         MOVE MO-ATTR-SPEED TO WS-F
         MOVE WS-F TO WS-SPEED
         COMPUTE WS-D = WS-SPEED - WS-ACCEL
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-D
         COMPUTE WS-D = WS-D * WS-E
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-D
         COMPUTE WS-D = WS-ACCEL + WS-D
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-ACCEL
     END-IF
     IF MO-DOLPHIN = 1
         MOVE 0.96 TO WS-D
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-DRAG
     END-IF
*>   Steps 4 and 5.
     CALL "MOTION-RELATIVE" USING MO-STATE WS-ACCEL
     MOVE MO-VX TO WS-V(1)
     MOVE MO-VY TO WS-V(2)
     MOVE MO-VZ TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
*>   Step 6.
     IF MO-HCOLL = 1
         CALL "MOTION-CLIMBABLE" USING MO-STATE MW-WORLD WS-CLIMB
         IF WS-CLIMB > 0
             MOVE 0.2 TO MO-VY
         END-IF
     END-IF
*>   Steps 7 and 8.
     MOVE 0.8 TO WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-VDRAG
     COMPUTE MO-VX = MO-VX * WS-DRAG
     COMPUTE MO-VY = MO-VY * WS-VDRAG
     COMPUTE MO-VZ = MO-VZ * WS-DRAG
     CALL "MOTION-FLUID-FALL" USING MO-STATE WS-G WS-FALLING
*>   Step 9.
     CALL "MOTION-LEDGE" USING MO-STATE MW-WORLD WS-START-Y
     GOBACK.
 END PROGRAM MOTION-TRAVEL-WATER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-TRAVEL-LAVA.
*> USING the motion state, the world access: the lava branch of travel (59 section 7.5). MOTION-RELATIVE with 0.02f and MOTION-MOVE
*> (whose fall handling runs the fluid update again and so refreshes MO-LAVA-HEIGHT); shallow lava (the height at most the jump
*> threshold 0.4): the velocity times (0.5, 0.8f, 0.5), then the fluid falling adjustment; else times 0.5 on every axis; then,
*> with a gravity other than 0, MO-VY less a quarter of it. The gravity and the falling flag are taken at the entry.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-ACCEL               FLOAT-LONG.
 01 WS-VDRAG               FLOAT-LONG.
 01 WS-G                   FLOAT-LONG.
 01 WS-FALLING             BINARY-LONG.
 01 WS-START-Y             FLOAT-LONG.
 01 WS-THRESHOLD           FLOAT-LONG VALUE 0.4.
 01 WS-VECTOR.
    05 WS-V                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-KIND                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     MOVE 0 TO WS-FALLING
     IF MO-VY <= 0
         MOVE 1 TO WS-FALLING
     END-IF
     MOVE MO-Y TO WS-START-Y
     CALL "MOTION-GRAVITY" USING MO-STATE WS-G
     MOVE 0.02 TO WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-ACCEL
     CALL "MOTION-RELATIVE" USING MO-STATE WS-ACCEL
     MOVE MO-VX TO WS-V(1)
     MOVE MO-VY TO WS-V(2)
     MOVE MO-VZ TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     COMPUTE MO-VX = MO-VX * 0.5
     COMPUTE MO-VZ = MO-VZ * 0.5
     COMPUTE WS-D = MO-LAVA-HEIGHT - WS-THRESHOLD
     IF WS-D <= 0
         MOVE 0.8 TO WS-D
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-VDRAG
         COMPUTE MO-VY = MO-VY * WS-VDRAG
         CALL "MOTION-FLUID-FALL" USING MO-STATE WS-G WS-FALLING
     ELSE
         COMPUTE MO-VY = MO-VY * 0.5
     END-IF
     IF WS-G NOT = 0
         COMPUTE MO-VY = MO-VY - WS-G / 4
     END-IF
     CALL "MOTION-LEDGE" USING MO-STATE MW-WORLD WS-START-Y
     GOBACK.
 END PROGRAM MOTION-TRAVEL-LAVA.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-LEDGE.
*> USING the motion state, the world access, the y at the entry of the travel (FLOAT-LONG): the ledge assist of 59 section 7.6.
*> With a horizontal collision the Player's box is taken at (x + vx, start y + 0.6000000238418579 + vy, z + vz); when it overlaps
*> no collision box and no cell from floor(min) to floor(max) on each axis holds a fluid, MO-VY becomes 0.30000001192092896.
*> Entities and the world border are not part of the test world of the engine.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-BX                  FLOAT-LONG.
 01 WS-BY                  FLOAT-LONG.
 01 WS-BZ                  FLOAT-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-FLUID               BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-SOLID               BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-START-Y              FLOAT-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-START-Y.
     IF MO-HCOLL = 0
         GOBACK
     END-IF
     COMPUTE WS-BX = MO-X + MO-VX
     COMPUTE WS-BY = L-START-Y + 0.6000000238418579 + MO-VY
     COMPUTE WS-BZ = MO-Z + MO-VZ
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     IF WS-HIT = 1
         GOBACK
     END-IF
     COMPUTE WS-X0 = FUNCTION INTEGER(WS-BX - WS-HALF)
     COMPUTE WS-X1 = FUNCTION INTEGER(WS-BX + WS-HALF)
     COMPUTE WS-Y0 = FUNCTION INTEGER(WS-BY)
     COMPUTE WS-Y1 = FUNCTION INTEGER(WS-BY + WS-HEIGHT)
     COMPUTE WS-Z0 = FUNCTION INTEGER(WS-BZ - WS-HALF)
     COMPUTE WS-Z1 = FUNCTION INTEGER(WS-BZ + WS-HALF)
     PERFORM VARYING WS-Y FROM WS-Y0 BY 1 UNTIL WS-Y > WS-Y1
         PERFORM VARYING WS-Z FROM WS-Z0 BY 1 UNTIL WS-Z > WS-Z1
             PERFORM VARYING WS-X FROM WS-X0 BY 1 UNTIL WS-X > WS-X1
                 CALL "MOTION-CELL-FLUID" USING MW-WORLD WS-X WS-Y WS-Z WS-FLUID WS-LEVEL WS-SOLID
                 IF WS-FLUID > 0
                     GOBACK
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE 0.30000001192092896 TO MO-VY
     GOBACK.
 END PROGRAM MOTION-LEDGE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SWIM-STEER.
*> USING the motion state, the world access: the pitch steering of a swimming Player before travel (53 section 9.1; 59 section 7.7).
*> Ly is the y of the look vector (minus the table sine of MO-PITCH), k 0.085 when Ly is under -0.2, else 0.06. Skipped when Ly is
*> above 0, jump is not held and the cell of (x, y + 1 - 0.1, z) holds no fluid; else MO-VY + (Ly - MO-VY) x k.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SIN                 FLOAT-LONG.
 01 WS-COS                 FLOAT-LONG.
 01 WS-LY                  FLOAT-LONG.
 01 WS-K                   FLOAT-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-FLUID               BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-SOLID               BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
     CALL "MOTION-SINCOS" USING MO-PITCH WS-SIN WS-COS
     COMPUTE WS-LY = 0 - WS-SIN
     MOVE 0.06 TO WS-K
     IF WS-LY + 0.2 < 0
         MOVE 0.085 TO WS-K
     END-IF
     IF WS-LY > 0 AND MO-JUMPING = 0
         COMPUTE WS-X = FUNCTION INTEGER(MO-X)
         COMPUTE WS-Y = FUNCTION INTEGER(MO-Y + 1 - 0.1)
         COMPUTE WS-Z = FUNCTION INTEGER(MO-Z)
         CALL "MOTION-CELL-FLUID" USING MW-WORLD WS-X WS-Y WS-Z WS-FLUID WS-LEVEL WS-SOLID
         IF WS-FLUID = 0
             GOBACK
         END-IF
     END-IF
     COMPUTE MO-VY = MO-VY + (WS-LY - MO-VY) * WS-K
     GOBACK.
 END PROGRAM MOTION-SWIM-STEER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-TRAVEL.
*> USING the motion state, the world access: travel (59 section 7), the air and ground branch of section 7.2 with the move inside.
*> Step 1: the ground friction F: on the ground the friction of the below-affecting cell as the previous move left it (BSH-SLIP,
*> thousandths, 0 for 0.6f), else 1. Step 2: the acceleration of section 4.1 (on the ground the speed MO-ATTR-SPEED, times
*> 0.21600002f / F^3 when (double)F is above 0.6; in the air 0.02f, sprinting 0.025999999f) through MOTION-RELATIVE. Step 4:
*> MOTION-MOVE with the velocity. Step 6: the working vertical value: with Levitation w + (0.05 x (amplifier + 1) - w) x 0.2,
*> else w less the effective gravity (MOTION-GRAVITY), or, when the below-affecting cell taken before the move is not loaded,
*> -0.1 above the world's minimum y and 0 at or under it. Step 7: the velocity becomes (vx x F x 0.91f, w x 0.98f, vz x F x 0.91f),
*> the horizontal factor a single-precision product. The friction and drag modifier attributes have their defaults.
*> Flight (59 section 7.8): a flying player's air acceleration is the flying speed MO-FLY-SPEED (twice it sprinting; section 4.1),
*> a flying tick that starts on the ground uses the ground values, and after the travel MO-VY is 0.6 of its value before it.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-FRICTION            FLOAT-LONG.
 01 WS-ACCEL               FLOAT-LONG.
 01 WS-SPEED               FLOAT-LONG.
 01 WS-CUBE                FLOAT-LONG.
 01 WS-K                   FLOAT-LONG.
 01 WS-HDRAG               FLOAT-LONG.
 01 WS-VDRAG               FLOAT-LONG.
 01 WS-W                   FLOAT-LONG.
 01 WS-G                   FLOAT-LONG.
 01 WS-SIX-TENTHS          FLOAT-LONG VALUE 0.6.
 01 WS-REMEMBERED          FLOAT-LONG.
 01 WS-CLIMB               BINARY-LONG.
 01 WS-CLIMB-SIDE          FLOAT-LONG VALUE 0.15000000596046448.
 01 WS-WHICH               BINARY-LONG VALUE 0.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-BELOW-LOADED        BINARY-LONG.
 01 WS-VECTOR.
    05 WS-V                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-KIND                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD.
*>   Slow Falling or Levitation: the fall distance is 0 before every travel (59 section 12.2).
     IF MO-SLOW-FALLING = 1 OR MO-LEVITATION >= 0
         MOVE 0 TO MO-FALL-DISTANCE
     END-IF
*>   Section 7.1: the steering of a swimmer, then the fluid branch when in water or lava and not flying, else the air branch.
     IF MO-SWIMMING = 1
         CALL "MOTION-SWIM-STEER" USING MO-STATE MW-WORLD
     END-IF
     IF MO-IN-WATER = 1 AND MO-FLYING = 0
         CALL "MOTION-TRAVEL-WATER" USING MO-STATE MW-WORLD
         GOBACK
     END-IF
     IF MO-IN-LAVA = 1 AND MO-FLYING = 0
         CALL "MOTION-TRAVEL-LAVA" USING MO-STATE MW-WORLD
         GOBACK
     END-IF
     MOVE MO-VY TO WS-REMEMBERED
*>   Step 1.
     CALL "MOTION-ON-POS" USING MO-STATE MW-WORLD WS-WHICH WS-X WS-Y WS-Z
     CALL "MOTION-CELL-STATE" USING MW-WORLD WS-X WS-Y WS-Z WS-STATE WS-BELOW-LOADED
     MOVE 1 TO WS-FRICTION
     IF MO-ON-GROUND = 1
         MOVE 0.6 TO WS-D
         IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
             IF BSH-SLIP(WS-STATE + 1) > 0
                 COMPUTE WS-D = BSH-SLIP(WS-STATE + 1) / 1000
             END-IF
         END-IF
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-FRICTION
     END-IF
*>   Step 2.
     IF MO-ON-GROUND = 1
         MOVE MO-ATTR-SPEED TO WS-F
         MOVE WS-F TO WS-SPEED
         MOVE WS-SPEED TO WS-ACCEL
         COMPUTE WS-D = WS-FRICTION - WS-SIX-TENTHS
         IF WS-D > 0
             COMPUTE WS-D = WS-FRICTION * WS-FRICTION
             MOVE WS-D TO WS-F
             MOVE WS-F TO WS-D
             COMPUTE WS-D = WS-D * WS-FRICTION
             MOVE WS-D TO WS-F
             MOVE WS-F TO WS-CUBE
             MOVE 0.21600002 TO WS-D
             MOVE WS-D TO WS-F
             MOVE WS-F TO WS-K
             COMPUTE WS-D = WS-K / WS-CUBE
             MOVE WS-D TO WS-F
             MOVE WS-F TO WS-D
             COMPUTE WS-D = WS-SPEED * WS-D
             MOVE WS-D TO WS-F
             MOVE WS-F TO WS-ACCEL
         END-IF
     ELSE
         MOVE 0.02 TO WS-D
         IF MO-SPRINTING = 1
             MOVE 0.025999999 TO WS-D
         END-IF
         MOVE WS-D TO WS-F
         MOVE WS-F TO WS-ACCEL
         IF MO-FLYING = 1
             MOVE MO-FLY-SPEED TO WS-F
             MOVE WS-F TO WS-ACCEL
             IF MO-SPRINTING = 1
                 COMPUTE WS-D = WS-F * 2
                 MOVE WS-D TO WS-F
                 MOVE WS-F TO WS-ACCEL
             END-IF
         END-IF
     END-IF
     CALL "MOTION-RELATIVE" USING MO-STATE WS-ACCEL
*>   Step 3: the climbing clamp (section 7.3).
     CALL "MOTION-CLIMBABLE" USING MO-STATE MW-WORLD WS-CLIMB
     IF WS-CLIMB > 0
         MOVE 0 TO MO-FALL-DISTANCE
         COMPUTE MO-VX = FUNCTION MIN(WS-CLIMB-SIDE, FUNCTION MAX(0 - WS-CLIMB-SIDE, MO-VX))
         COMPUTE MO-VZ = FUNCTION MIN(WS-CLIMB-SIDE, FUNCTION MAX(0 - WS-CLIMB-SIDE, MO-VZ))
         COMPUTE MO-VY = FUNCTION MAX(0 - WS-CLIMB-SIDE, MO-VY)
         IF MO-VY < 0 AND MO-SHIFT = 1 AND WS-CLIMB NOT = 2
             MOVE 0 TO MO-VY
         END-IF
     END-IF
*>   Step 4.
     MOVE MO-VX TO WS-V(1)
     MOVE MO-VY TO WS-V(2)
     MOVE MO-VZ TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
*>   Steps 5 and 6: the working value takes the climb-up 0.2, the stored MO-VY (read by MOTION-GRAVITY) does not.
     MOVE MO-VY TO WS-W
     IF MO-HCOLL = 1 OR MO-JUMPING = 1
         CALL "MOTION-CLIMBABLE" USING MO-STATE MW-WORLD WS-CLIMB
         IF WS-CLIMB > 0
             MOVE 0.2 TO WS-W
         END-IF
*>       In powder snow last tick with leather boots (59 section 7.3).
         IF MO-SNOW-LAST = 1 AND MO-SNOW-BOOTS = 1
             MOVE 0.2 TO WS-W
         END-IF
     END-IF
     IF MO-LEVITATION >= 0
         COMPUTE WS-W = WS-W + (0.05 * (MO-LEVITATION + 1) - WS-W) * 0.2
     ELSE
         IF WS-BELOW-LOADED = 0
             MOVE 0 TO WS-W
             IF MO-Y > MW-MIN-Y
                 MOVE -0.1 TO WS-W
             END-IF
         ELSE
             CALL "MOTION-GRAVITY" USING MO-STATE WS-G
             COMPUTE WS-W = WS-W - WS-G
         END-IF
     END-IF
*>   Step 7.
     MOVE 0.91 TO WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-K
     COMPUTE WS-D = WS-FRICTION * WS-K
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-HDRAG
     MOVE 0.98 TO WS-D
     MOVE WS-D TO WS-F
     MOVE WS-F TO WS-VDRAG
     COMPUTE MO-VX = MO-VX * WS-HDRAG
     COMPUTE MO-VY = WS-W * WS-VDRAG
     COMPUTE MO-VZ = MO-VZ * WS-HDRAG
     IF MO-FLYING = 1
         COMPUTE MO-VY = WS-REMEMBERED * WS-SIX-TENTHS
     END-IF
     GOBACK.
 END PROGRAM MOTION-TRAVEL.
