*> The fluid contact of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 3; docs/protocol/29a-fluids.md
*> section 8; 59 section 2.2 steps 5 and 7). Moved from client/src/physics-fluid.cob with unchanged behaviour (plan "Execution mode",
*> Foundational); the fluid of a state is BSH-FLUID and its level BSH-LEVEL (CTBSHAPE.cpy), a face is solid for the flow when the state
*> has BSH-FLAG-FLOW-SOLID. MOTION-FLUIDS looks at the cells of the standing box (deflated by 0.001 on every side) that hold water or
*> lava: a cell whose fluid top (y + 1 under the same fluid, else amount / 9) is not below the feet counts, the height is the highest top
*> above the feet, and the eye is inside a fluid when it is in the cell of the entity's column between the cell's floor and its top. In
*> water the fall distance is reset (8.3 step 2). The current (8.3) is the flow vector of each such cell (MOTION-CELL-FLOW, 1.4), scaled
*> by the running height while that is below 0.4, averaged over the cells and multiplied by 0.014 (water), 0.0023333 (lava) or 0.007
*> (lava with MW-FAST-LAVA), lifted to 0.0045 when weaker and the entity is nearly at rest (MOTION-CURRENT); it is added to the velocity.
*> Without built shape tables (BSH-READY 0) no cell holds a fluid.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-FLUIDS.
*> USING the motion state, the world access: sets MO-IN-WATER, MO-IN-LAVA, MO-EYES-WATER, MO-EYES-LAVA, MO-WATER-HEIGHT and MO-LAVA-HEIGHT of the position, resets MO-FALL-DISTANCE in water and adds the currents to MO-VX and MO-VZ.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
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
     IF BSH-READY = 0
         GOBACK
     END-IF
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
     CALL "MOTION-CURRENT" USING MO-STATE WS-SX(1) WS-SZ(1) WS-SC(1) WS-STRENGTH-WATER
*>   Lava pushes with 0.007 in a dimension with gameplay/fast_lava, else 0.007 / 3 (29a 8.3).
     IF MW-FAST-LAVA = 1
         MOVE 0.007 TO WS-STRENGTH-LAVA
     END-IF
     CALL "MOTION-CURRENT" USING MO-STATE WS-SX(2) WS-SZ(2) WS-SC(2) WS-STRENGTH-LAVA
     GOBACK.
 END PROGRAM MOTION-FLUIDS.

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
