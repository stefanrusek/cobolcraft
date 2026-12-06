*> The local player in a boat or raft (docs/protocol/44-residual-mob-questions-8 section 16, with the boat of sections 3.1 to 3.6; CC-0131).
*> Set Passengers (PLAY-PASSENGERS-READ, hud-packets.cob) keeps the vehicle's id in PL-VEHICLE and calls RIDE-START and RIDE-STOP. While the vehicle is a boat
*> or raft of the standard set, a client tick runs RIDE-TICK in place of the player's own movement (the travel and move of a rider leave nothing behind, 16.2)
*> and RIDE-SEND in place of the Move Player selection (16.3). The first passenger steers (PL-RIDE-MODE 1): the boat is simulated here in the order of 3.2 step 6
*> (status, floatBoat, controlBoat, move) from the inputs the rider's tick before handed over, and reported with Move Vehicle; any other passenger (mode 2) sits
*> on the boat the server moves (the Linear handler, 15.4).
*> Not built: the yaw of the previous tick on boarding (16.1 step 5), the overlay text of a cushion (mount.sit), the hands-busy flag,
*> (onPassengerTurned: the clamp runs once a tick), bubble columns (3.7), the lily pad of the ground friction scan and its margin cells (3.3), the pushing of
*> other entities (3.2 step 10), a vehicle that is no boat (it keeps the behaviour of before: its packets move it, the player is not seated).
*>   RIDE-BOAT-ROW USING CLIENT-STATE, row out, raft out      the replica row of PL-VEHICLE when it is a boat or raft (0 when it is none), 1 for a raft
*>   RIDE-START USING CLIENT-STATE                            the player is a passenger of PL-VEHICLE: the mode
*>   RIDE-BOARD USING CLIENT-STATE                            the player is new on the vehicle: the boat's state at rest, the player's yaw, the overlay message
*>   RIDE-OVERLAY USING CLIENT-STATE                          the overlay message mount.onboard
*>   RIDE-STOP USING CLIENT-STATE                             the ride ended
*>   RIDE-FLUID USING world, cell x, y, z, height out, kind out    the water of a cell: 0 none, 1 flowing, 2 source; the height 1 under water, else amount / 9
*>   RIDE-STATUS USING CLIENT-STATE, world, row, status out   3.3: 0 in water, 1 under water, 2 under flowing water, 3 on land, 4 in air
*>   RIDE-LEVEL-ABOVE USING CLIENT-STATE, world, row, level out    3.3 getWaterLevelAbove
*>   RIDE-FLOAT USING CLIENT-STATE, world, row, old status    3.4 floatBoat
*>   RIDE-CONTROL USING CLIENT-STATE, row                     3.5 controlBoat
*>   RIDE-MOVE USING CLIENT-STATE, world, row                 the move of the boat's box against the blocks, axis by axis
*>   RIDE-SEAT USING CLIENT-STATE, row, raft                  16.2: the rider's position and yaw
*>   RIDE-TICK USING CLIENT-STATE                             one client tick of the ride
*>   RIDE-TURNED USING CLIENT-STATE                           a frame's turn of the head: the clamp of 3.6 at once (onPassengerTurned)
*>   RIDE-SEND USING CLIENT-STATE, connection                 16.3: Paddle Boat, Move Player Rot, Move Vehicle, the sprint command
*>   RIDE-VEHICLE-READ USING CLIENT-STATE, packet             16.5: clientbound Move Vehicle

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-BOAT-ROW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-N                   BINARY-LONG.
 01 WS-TAIL5               PIC X(5).
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-RAFT                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-RAFT.
     MOVE 0 TO L-ROW L-RAFT
     IF PL-VEHICLE < 0
         GOBACK
     END-IF
     CALL "ENTITY-FIND" USING CLIENT-STATE PL-VEHICLE L-ROW
     IF L-ROW = 0
         GOBACK
     END-IF
     MOVE SPACES TO WS-TAIL5
     COMPUTE WS-N = FUNCTION LENGTH(FUNCTION TRIM(EN-KEY(L-ROW)))
     IF EN-VANILLA(L-ROW) = 1 AND WS-N >= 5
         MOVE EN-KEY(L-ROW)(WS-N - 4:5) TO WS-TAIL5
     END-IF
     EVALUATE WS-TAIL5
         WHEN "_boat"
             CONTINUE
         WHEN "_raft"
             MOVE 1 TO L-RAFT
         WHEN OTHER
             MOVE 0 TO L-ROW
     END-EVALUATE
     GOBACK.
 END PROGRAM RIDE-BOAT-ROW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-START.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROW                 BINARY-LONG.
 01 WS-RAFT                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO PL-RIDE-MODE
     CALL "RIDE-BOAT-ROW" USING CLIENT-STATE WS-ROW WS-RAFT
     IF WS-ROW = 0
         GOBACK
     END-IF
     MOVE 2 TO PL-RIDE-MODE
     IF PL-RIDE-SEAT = 1
         MOVE 1 TO PL-RIDE-MODE
     END-IF
     GOBACK.
 END PROGRAM RIDE-START.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-BOARD.
*> USING CLIENT-STATE: the player was not on this vehicle before (16.1 step 5): in a boat the player's yaw is the boat's; the steered boat starts at rest.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROW                 BINARY-LONG.
 01 WS-RAFT                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO PL-RIDE-VX PL-RIDE-VY PL-RIDE-VZ PL-RIDE-DROT PL-RIDE-LASTYD PL-RIDE-FRICTION PL-RIDE-GROUND
     MOVE 0 TO PL-RIDE-LEFT PL-RIDE-RIGHT PL-RIDE-UP PL-RIDE-DOWN PL-RIDE-PADDLE-L PL-RIDE-PADDLE-R PL-RIDE-DYAW
     MOVE -1 TO PL-RIDE-STATUS
     CALL "RIDE-BOAT-ROW" USING CLIENT-STATE WS-ROW WS-RAFT
     IF WS-ROW > 0
         MOVE EN-YAW(WS-ROW) TO PL-YAW
     END-IF
     CALL "RIDE-OVERLAY" USING CLIENT-STATE
     GOBACK.
 END PROGRAM RIDE-BOARD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-OVERLAY.
*> USING CLIENT-STATE: the overlay message of boarding (16.1 step 5): the translated text mount.onboard with one argument, the name of the key bound to sneak
*> (the translation of its name in the key table, CLOPTS.cpy; the name itself when the language has none), not animated.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLOPTS.
 COPY CLCONST.
 COPY CLARGS.
 01 WS-I                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-KEY                 PIC X(80).
 01 WS-KEY-LENGTH          BINARY-LONG.
 01 WS-TEXT                PIC X(512).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-ANIMATE             BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO WS-AT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > KT-COUNT OR WS-AT > 0
         IF KT-GLFW(WS-I) = KB-CODE(KB-SNEAK)
             MOVE WS-I TO WS-AT
         END-IF
     END-PERFORM
     INITIALIZE LANG-ARGS
     MOVE 1 TO LA-COUNT
     IF WS-AT > 0
         MOVE KT-NAME(WS-AT) TO WS-KEY
         MOVE FUNCTION LENGTH(FUNCTION TRIM(KT-NAME(WS-AT))) TO WS-KEY-LENGTH
         CALL "LANG-GET" USING CLIENT-STATE WS-KEY WS-KEY-LENGTH WS-TEXT WS-LENGTH
         MOVE WS-TEXT(1:256) TO LA-TEXT(1)
         MOVE FUNCTION MIN(WS-LENGTH, 256) TO LA-LENGTH(1)
     END-IF
     MOVE "mount.onboard" TO WS-KEY
     MOVE 13 TO WS-KEY-LENGTH
     CALL "LANG-FORMAT" USING CLIENT-STATE WS-KEY WS-KEY-LENGTH LANG-ARGS WS-TEXT WS-LENGTH
     CALL "ACTIONBAR-SET" USING CLIENT-STATE WS-TEXT WS-LENGTH WS-ANIMATE
     GOBACK.
 END PROGRAM RIDE-OVERLAY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-STOP.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE -1 TO PL-VEHICLE
     MOVE 0 TO PL-RIDE-MODE PL-RIDE-SEAT PL-RIDE-COUNT PL-RIDE-DYAW
     GOBACK.
 END PROGRAM RIDE-STOP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-FLUID.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-FLUID               BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-SOLID               BINARY-LONG.
 01 WS-ABOVE               BINARY-LONG.
 01 WS-FLUID2              BINARY-LONG.
 01 WS-LEVEL2              BINARY-LONG.
 01 WS-AMOUNT              BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 01 L-KIND                 BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-X L-Y L-Z L-HEIGHT L-KIND.
     MOVE 0 TO L-HEIGHT L-KIND
     CALL "MOTION-CELL-FLUID" USING MW-WORLD L-X L-Y L-Z WS-FLUID WS-LEVEL WS-SOLID
     IF WS-FLUID = 1
         MOVE 1 TO L-KIND
         MOVE 8 TO WS-AMOUNT
         IF WS-LEVEL = 0
             MOVE 2 TO L-KIND
         END-IF
         IF WS-LEVEL > 0 AND WS-LEVEL < 8
             COMPUTE WS-AMOUNT = 8 - WS-LEVEL
         END-IF
         COMPUTE L-HEIGHT = WS-AMOUNT / 9
         COMPUTE WS-ABOVE = L-Y + 1
         CALL "MOTION-CELL-FLUID" USING MW-WORLD L-X WS-ABOVE L-Z WS-FLUID2 WS-LEVEL2 WS-SOLID
         IF WS-FLUID2 = 1
             MOVE 1 TO L-HEIGHT
         END-IF
     END-IF
     GOBACK.
 END PROGRAM RIDE-FLUID.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-STATUS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-MINX                FLOAT-LONG.
 01 WS-MAXX                FLOAT-LONG.
 01 WS-MINY                FLOAT-LONG.
 01 WS-MAXY                FLOAT-LONG.
 01 WS-MINZ                FLOAT-LONG.
 01 WS-MAXZ                FLOAT-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-H                   FLOAT-LONG.
 01 WS-WK                  BINARY-LONG.
 01 WS-UNDER               BINARY-LONG.
 01 WS-FLOWING             BINARY-LONG.
 01 WS-IN                  BINARY-LONG.
 01 WS-CELL-TOP            FLOAT-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-SLAB.
    05 WS-SB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-HIT                 BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-SUM                 FLOAT-LONG.
 01 WS-CELLS               BINARY-LONG.
 01 WS-F                   FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CTMWORLD.
 01 L-ROW                  BINARY-LONG.
 01 L-STATUS               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE MW-WORLD L-ROW L-STATUS.
     COMPUTE WS-MINX = EN-X(L-ROW) - 0.6875
     COMPUTE WS-MAXX = EN-X(L-ROW) + 0.6875
     MOVE EN-Y(L-ROW) TO WS-MINY
     COMPUTE WS-MAXY = EN-Y(L-ROW) + 0.5625
     COMPUTE WS-MINZ = EN-Z(L-ROW) - 0.6875
     COMPUTE WS-MAXZ = EN-Z(L-ROW) + 0.6875
     COMPUTE WS-X0 = FUNCTION INTEGER(WS-MINX)
     COMPUTE WS-X1 = 0 - FUNCTION INTEGER(0 - WS-MAXX) - 1
     COMPUTE WS-Z0 = FUNCTION INTEGER(WS-MINZ)
     COMPUTE WS-Z1 = 0 - FUNCTION INTEGER(0 - WS-MAXZ) - 1
*>   Step 1: under water.
     COMPUTE WS-TOP = WS-MAXY + 0.001
     COMPUTE WS-Y0 = FUNCTION INTEGER(WS-MAXY)
     COMPUTE WS-Y1 = 0 - FUNCTION INTEGER(0 - WS-TOP) - 1
     MOVE 0 TO WS-UNDER WS-FLOWING
     PERFORM VARYING WS-CY FROM WS-Y0 BY 1 UNTIL WS-CY > WS-Y1
         PERFORM VARYING WS-CZ FROM WS-Z0 BY 1 UNTIL WS-CZ > WS-Z1
             PERFORM VARYING WS-CX FROM WS-X0 BY 1 UNTIL WS-CX > WS-X1
                 CALL "RIDE-FLUID" USING MW-WORLD WS-CX WS-CY WS-CZ WS-H WS-WK
                 COMPUTE WS-CELL-TOP = WS-CY + WS-H
                 IF WS-WK = 2 AND WS-TOP < WS-CELL-TOP
                     MOVE 1 TO WS-UNDER
                 END-IF
                 IF WS-WK = 1 AND WS-TOP < WS-CELL-TOP
                     MOVE 1 TO WS-FLOWING
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     IF WS-FLOWING = 1
         MOVE 2 TO L-STATUS
         MOVE WS-MAXY TO PL-RIDE-WLEVEL
         GOBACK
     END-IF
     IF WS-UNDER = 1
         MOVE 1 TO L-STATUS
         MOVE WS-MAXY TO PL-RIDE-WLEVEL
         GOBACK
     END-IF
*>   Step 2: in water.
     COMPUTE WS-Y0 = FUNCTION INTEGER(WS-MINY)
     COMPUTE WS-TOP = WS-MINY + 0.001
     COMPUTE WS-Y1 = 0 - FUNCTION INTEGER(0 - WS-TOP) - 1
     MOVE -1000000000 TO PL-RIDE-WLEVEL
     MOVE 0 TO WS-IN
     PERFORM VARYING WS-CY FROM WS-Y0 BY 1 UNTIL WS-CY > WS-Y1
         PERFORM VARYING WS-CZ FROM WS-Z0 BY 1 UNTIL WS-CZ > WS-Z1
             PERFORM VARYING WS-CX FROM WS-X0 BY 1 UNTIL WS-CX > WS-X1
                 CALL "RIDE-FLUID" USING MW-WORLD WS-CX WS-CY WS-CZ WS-H WS-WK
                 COMPUTE WS-CELL-TOP = WS-CY + WS-H
                 IF WS-WK > 0 AND WS-CELL-TOP > PL-RIDE-WLEVEL
                     MOVE WS-CELL-TOP TO PL-RIDE-WLEVEL
                 END-IF
                 IF WS-WK > 0 AND WS-MINY < WS-CELL-TOP
                     MOVE 1 TO WS-IN
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     IF WS-IN = 1
         MOVE 0 TO L-STATUS
         GOBACK
     END-IF
*>   Steps 3 and 4: the ground friction, the average friction of the blocks whose collision shape meets the thin slab under the boat; none: in air.
     MOVE WS-MINX TO WS-SB(1)
     COMPUTE WS-SB(2) = WS-MINY - 0.001
     MOVE WS-MINZ TO WS-SB(3)
     MOVE WS-MAXX TO WS-SB(4)
     MOVE WS-MINY TO WS-SB(5)
     MOVE WS-MAXZ TO WS-SB(6)
     COMPUTE WS-Y1 = FUNCTION INTEGER(WS-SB(2))
     COMPUTE WS-Y0 = WS-Y1 - 1
     MOVE 0 TO WS-SUM WS-CELLS
     PERFORM VARYING WS-CY FROM WS-Y0 BY 1 UNTIL WS-CY > WS-Y1
         PERFORM VARYING WS-CZ FROM WS-Z0 BY 1 UNTIL WS-CZ > WS-Z1
             PERFORM VARYING WS-CX FROM WS-X0 BY 1 UNTIL WS-CX > WS-X1
                 MOVE 0 TO WS-HIT
                 CALL "MOTION-CELL-SHAPE" USING MW-WORLD WS-CX WS-CY WS-CZ WS-SHAPE WS-OFFS
                 IF WS-SHAPE NOT = 0
                     CALL "BSH-OVERLAPS" USING WS-SHAPE WS-CX WS-CY WS-CZ WS-SLAB WS-HIT
                 END-IF
                 IF WS-HIT = 1
                     CALL "MOTION-CELL-STATE" USING MW-WORLD WS-CX WS-CY WS-CZ WS-STATE WS-LOADED
                     MOVE 0.6 TO WS-F
                     IF WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
                         IF BSH-SLIP(WS-STATE + 1) > 0
                             COMPUTE WS-F = BSH-SLIP(WS-STATE + 1) / 1000
                         END-IF
                     END-IF
                     ADD WS-F TO WS-SUM
                     ADD 1 TO WS-CELLS
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE 4 TO L-STATUS
     IF WS-CELLS > 0
         MOVE 3 TO L-STATUS
         COMPUTE PL-RIDE-FRICTION = WS-SUM / WS-CELLS
     END-IF
     GOBACK.
 END PROGRAM RIDE-STATUS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-LEVEL-ABOVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-MAXY                FLOAT-LONG.
 01 WS-LIMIT               FLOAT-LONG.
 01 WS-LOW                 FLOAT-LONG.
 01 WS-HIGH                FLOAT-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-H                   FLOAT-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-WK                  BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CTMWORLD.
 01 L-ROW                  BINARY-LONG.
 01 L-LEVEL                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE MW-WORLD L-ROW L-LEVEL.
     COMPUTE WS-MAXY = EN-Y(L-ROW) + 0.5625
     COMPUTE WS-LOW = EN-X(L-ROW) - 0.6875
     COMPUTE WS-HIGH = EN-X(L-ROW) + 0.6875
     COMPUTE WS-X0 = FUNCTION INTEGER(WS-LOW)
     COMPUTE WS-X1 = 0 - FUNCTION INTEGER(0 - WS-HIGH) - 1
     COMPUTE WS-LOW = EN-Z(L-ROW) - 0.6875
     COMPUTE WS-HIGH = EN-Z(L-ROW) + 0.6875
     COMPUTE WS-Z0 = FUNCTION INTEGER(WS-LOW)
     COMPUTE WS-Z1 = 0 - FUNCTION INTEGER(0 - WS-HIGH) - 1
     COMPUTE WS-LIMIT = WS-MAXY - PL-RIDE-LASTYD
     COMPUTE WS-Y0 = FUNCTION INTEGER(WS-MAXY)
     COMPUTE WS-Y1 = 0 - FUNCTION INTEGER(0 - WS-LIMIT) - 1
     COMPUTE L-LEVEL = WS-Y1 + 2
     MOVE 0 TO WS-FOUND
     PERFORM VARYING WS-CY FROM WS-Y0 BY 1 UNTIL WS-CY > WS-Y1 OR WS-FOUND = 1
         MOVE 0 TO WS-F
         PERFORM VARYING WS-CZ FROM WS-Z0 BY 1 UNTIL WS-CZ > WS-Z1
             PERFORM VARYING WS-CX FROM WS-X0 BY 1 UNTIL WS-CX > WS-X1
                 CALL "RIDE-FLUID" USING MW-WORLD WS-CX WS-CY WS-CZ WS-H WS-WK
                 IF WS-H > WS-F
                     MOVE WS-H TO WS-F
                 END-IF
             END-PERFORM
         END-PERFORM
         IF WS-F < 1
             COMPUTE L-LEVEL = WS-CY + WS-F
             MOVE 1 TO WS-FOUND
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM RIDE-LEVEL-ABOVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-FLOAT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-BUOYANCY            FLOAT-LONG.
 01 WS-DRAG                FLOAT-LONG.
 01 WS-GRAVITY             FLOAT-LONG.
 01 WS-LEVEL               FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-HALF                FLOAT-LONG VALUE 0.6875.
 01 WS-HEIGHT              FLOAT-LONG VALUE 0.5625.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CTMWORLD.
 01 L-ROW                  BINARY-LONG.
 01 L-OLD                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE MW-WORLD L-ROW L-OLD.
*>   3.4 step 1: the re-entry from the air; the status is then in water.
     IF L-OLD = 4 AND PL-RIDE-STATUS NOT = 4 AND PL-RIDE-STATUS NOT = 3
         COMPUTE PL-RIDE-WLEVEL = EN-Y(L-ROW) + 0.5625
         CALL "RIDE-LEVEL-ABOVE" USING CLIENT-STATE MW-WORLD L-ROW WS-LEVEL
         COMPUTE WS-Y = WS-LEVEL - 0.5625 + 0.101
         CALL "MOTION-COLLIDES-BOX" USING MW-WORLD EN-X(L-ROW) WS-Y EN-Z(L-ROW) WS-HALF WS-HEIGHT WS-HIT
         IF WS-HIT = 0
             MOVE WS-Y TO EN-Y(L-ROW)
             MOVE 0 TO PL-RIDE-VY PL-RIDE-LASTYD
         END-IF
         MOVE 0 TO PL-RIDE-STATUS
         GOBACK
     END-IF
     MOVE 0 TO WS-BUOYANCY
     MOVE 0.9 TO WS-DRAG
     MOVE -0.04 TO WS-GRAVITY
     EVALUATE PL-RIDE-STATUS
         WHEN 0
             COMPUTE WS-BUOYANCY = (PL-RIDE-WLEVEL - EN-Y(L-ROW)) / 0.5625
         WHEN 2
             MOVE -0.0007 TO WS-GRAVITY
         WHEN 1
             MOVE 0.01 TO WS-BUOYANCY
             MOVE 0.45 TO WS-DRAG
         WHEN 3
*>           The drag is the land friction; the field is halved afterwards while a player steers (3.4 step 2).
             MOVE PL-RIDE-FRICTION TO WS-DRAG
             COMPUTE PL-RIDE-FRICTION = PL-RIDE-FRICTION / 2
     END-EVALUATE
     COMPUTE PL-RIDE-VX = PL-RIDE-VX * WS-DRAG
     COMPUTE PL-RIDE-VZ = PL-RIDE-VZ * WS-DRAG
     COMPUTE PL-RIDE-VY = PL-RIDE-VY + WS-GRAVITY
     COMPUTE PL-RIDE-DROT = PL-RIDE-DROT * WS-DRAG
     IF WS-BUOYANCY > 0
         COMPUTE PL-RIDE-VY = (PL-RIDE-VY + WS-BUOYANCY * 0.0615385) * 0.75
     END-IF
     GOBACK.
 END PROGRAM RIDE-FLOAT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-CONTROL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-F                   FLOAT-LONG.
 01 WS-ANGLE               FLOAT-LONG.
 01 WS-YAW                 FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW.
     MOVE 0 TO WS-F
     IF PL-RIDE-LEFT = 1
         SUBTRACT 1 FROM PL-RIDE-DROT
     END-IF
     IF PL-RIDE-RIGHT = 1
         ADD 1 TO PL-RIDE-DROT
     END-IF
     IF PL-RIDE-LEFT NOT = PL-RIDE-RIGHT AND PL-RIDE-UP = 0 AND PL-RIDE-DOWN = 0
         ADD 0.005 TO WS-F
     END-IF
     COMPUTE WS-YAW = EN-YAW(L-ROW) + PL-RIDE-DROT
     MOVE WS-YAW TO EN-YAW(L-ROW)
     IF PL-RIDE-UP = 1
         ADD 0.04 TO WS-F
     END-IF
     IF PL-RIDE-DOWN = 1
         SUBTRACT 0.005 FROM WS-F
     END-IF
     COMPUTE WS-ANGLE = WS-YAW * FUNCTION PI / 180
     COMPUTE PL-RIDE-VX = PL-RIDE-VX - FUNCTION SIN(WS-ANGLE) * WS-F
     COMPUTE PL-RIDE-VZ = PL-RIDE-VZ + FUNCTION COS(WS-ANGLE) * WS-F
*>   The paddle states (3.5 step 6).
     MOVE PL-RIDE-UP TO PL-RIDE-PADDLE-L PL-RIDE-PADDLE-R
     IF PL-RIDE-RIGHT = 1 AND PL-RIDE-LEFT = 0
         MOVE 1 TO PL-RIDE-PADDLE-L
     END-IF
     IF PL-RIDE-LEFT = 1 AND PL-RIDE-RIGHT = 0
         MOVE 1 TO PL-RIDE-PADDLE-R
     END-IF
     GOBACK.
 END PROGRAM RIDE-CONTROL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-MOVE.
*> The box 1.375 x 0.5625 against the collision shapes of the replica, x, then z, then y: a blocked axis keeps its place and loses its speed; a fall that is
*> blocked ends on the block (the free place nearest to it, found by halving the step 16 times) with the on-ground flag set.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-FREE                FLOAT-LONG.
 01 WS-BLOCKED             FLOAT-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-HALF                FLOAT-LONG VALUE 0.6875.
 01 WS-HEIGHT              FLOAT-LONG VALUE 0.5625.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CTMWORLD.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE MW-WORLD L-ROW.
     MOVE 0 TO PL-RIDE-GROUND
     MOVE EN-Y(L-ROW) TO WS-Y
     COMPUTE WS-X = EN-X(L-ROW) + PL-RIDE-VX
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-X WS-Y EN-Z(L-ROW) WS-HALF WS-HEIGHT WS-HIT
     IF WS-HIT = 1
         MOVE EN-X(L-ROW) TO WS-X
         MOVE 0 TO PL-RIDE-VX
     END-IF
     COMPUTE WS-Z = EN-Z(L-ROW) + PL-RIDE-VZ
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-X WS-Y WS-Z WS-HALF WS-HEIGHT WS-HIT
     IF WS-HIT = 1
         MOVE EN-Z(L-ROW) TO WS-Z
         MOVE 0 TO PL-RIDE-VZ
     END-IF
     COMPUTE WS-Y = EN-Y(L-ROW) + PL-RIDE-VY
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-X WS-Y WS-Z WS-HALF WS-HEIGHT WS-HIT
     IF WS-HIT = 1
         MOVE EN-Y(L-ROW) TO WS-FREE
         MOVE WS-Y TO WS-BLOCKED
         PERFORM 16 TIMES
             COMPUTE WS-Y = (WS-FREE + WS-BLOCKED) / 2
             CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-X WS-Y WS-Z WS-HALF WS-HEIGHT WS-HIT
             IF WS-HIT = 1
                 MOVE WS-Y TO WS-BLOCKED
             ELSE
                 MOVE WS-Y TO WS-FREE
             END-IF
         END-PERFORM
         MOVE WS-FREE TO WS-Y
         IF PL-RIDE-VY < 0
             MOVE 1 TO PL-RIDE-GROUND
         END-IF
         MOVE 0 TO PL-RIDE-VY
     END-IF
     MOVE WS-X TO EN-X(L-ROW)
     MOVE WS-Y TO EN-Y(L-ROW)
     MOVE WS-Z TO EN-Z(L-ROW)
     MOVE PL-RIDE-VY TO PL-RIDE-LASTYD
     GOBACK.
 END PROGRAM RIDE-MOVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-SEAT.
*> The rider's position is the boat's plus the seat point (0, ride height, seat offset turned by the boat's yaw) less the player's own attachment (0, 0.6, 0):
*> ride height 0.1875 in a boat and 0.5 on a raft; seat offset 0 alone (0.15 in a chest boat or chest raft), 0.2 for the first and -0.6 for the second of two.
*> The yaw of the player who steers goes with the boat's deltaRotation; every rider's yaw is held within 105 degrees of the boat's.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-OFFSET              FLOAT-LONG.
 01 WS-ANGLE               FLOAT-LONG.
 01 WS-CHEST               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-RAFT                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-RAFT.
     MOVE 0.1875 TO WS-HEIGHT
     IF L-RAFT = 1
         MOVE 0.5 TO WS-HEIGHT
     END-IF
     MOVE 0 TO WS-OFFSET WS-CHEST
     INSPECT EN-KEY(L-ROW) TALLYING WS-CHEST FOR ALL "_chest_"
     IF WS-CHEST > 0
         MOVE 0.15 TO WS-OFFSET
     END-IF
     IF PL-RIDE-COUNT > 1
         MOVE 0.2 TO WS-OFFSET
         IF PL-RIDE-SEAT > 1
             MOVE -0.6 TO WS-OFFSET
         END-IF
     END-IF
     COMPUTE WS-ANGLE = EN-YAW(L-ROW) * FUNCTION PI / 180
     COMPUTE PL-X = EN-X(L-ROW) - WS-OFFSET * FUNCTION SIN(WS-ANGLE)
     COMPUTE PL-Y = EN-Y(L-ROW) + WS-HEIGHT - 0.6
     COMPUTE PL-Z = EN-Z(L-ROW) + WS-OFFSET * FUNCTION COS(WS-ANGLE)
     MOVE 0 TO PL-RIDE-DYAW
     IF PL-RIDE-MODE = 1
         COMPUTE PL-YAW = PL-YAW + PL-RIDE-DROT
         MOVE PL-RIDE-DROT TO PL-RIDE-DYAW
     END-IF
     CALL "RIDE-CLAMP-YAW" USING CLIENT-STATE L-ROW
     GOBACK.
 END PROGRAM RIDE-SEAT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-CLAMP-YAW.
*> USING CLIENT-STATE, boat row: clampRotation of a player (3.6 step 3): the player's yaw is held within 105 degrees of the boat's.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-DELTA               FLOAT-LONG.
 01 WS-CLAMPED             FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW.
     COMPUTE WS-DELTA = PL-YAW - EN-YAW(L-ROW)
     COMPUTE WS-DELTA = WS-DELTA - 360 * FUNCTION INTEGER((WS-DELTA + 180) / 360)
     MOVE WS-DELTA TO WS-CLAMPED
     IF WS-CLAMPED > 105
         MOVE 105 TO WS-CLAMPED
     END-IF
     IF WS-CLAMPED < -105
         MOVE -105 TO WS-CLAMPED
     END-IF
     COMPUTE PL-YAW = PL-YAW + WS-CLAMPED - WS-DELTA
     GOBACK.
 END PROGRAM RIDE-CLAMP-YAW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-TURNED.
*> USING CLIENT-STATE: a frame in which the player may have turned (the mouse; 16.2, onPassengerTurned): the rider of a boat is clamped at once.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROW                 BINARY-LONG.
 01 WS-RAFT                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     IF PL-RIDE-MODE = 0
         GOBACK
     END-IF
     CALL "RIDE-BOAT-ROW" USING CLIENT-STATE WS-ROW WS-RAFT
     IF WS-ROW > 0
         CALL "RIDE-CLAMP-YAW" USING CLIENT-STATE WS-ROW
     END-IF
     GOBACK.
 END PROGRAM RIDE-TURNED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-TICK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-ROW                 BINARY-LONG.
 01 WS-RAFT                BINARY-LONG.
 01 WS-OLD                 BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-SHIFT               BINARY-LONG.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     CALL "RIDE-BOAT-ROW" USING CLIENT-STATE WS-ROW WS-RAFT
     IF WS-ROW = 0
         GOBACK
     END-IF
     MOVE PL-X TO PL-TICK-X
     MOVE PL-Y TO PL-TICK-Y
     MOVE PL-Z TO PL-TICK-Z
     MOVE PL-EYES-WATER TO PL-UNDER-WATER
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
*>   The entity colliders of this tick's fit tests: the other boats, not the one ridden (59 section 8.5.2).
     CALL "PHYS-ENTITY-COLLIDERS" USING CLIENT-STATE
*>   The boat's tick comes first (16.2): the steered boat is simulated here; the other is where its interpolation step of this tick put it.
     IF PL-RIDE-MODE = 1
         CALL "RIDE-STATUS" USING CLIENT-STATE MW-WORLD WS-ROW WS-STATUS
         MOVE PL-RIDE-STATUS TO WS-OLD
         IF WS-OLD < 0
             MOVE WS-STATUS TO WS-OLD
         END-IF
         MOVE WS-STATUS TO PL-RIDE-STATUS
         CALL "RIDE-FLOAT" USING CLIENT-STATE MW-WORLD WS-ROW WS-OLD
         CALL "RIDE-CONTROL" USING CLIENT-STATE WS-ROW
         CALL "RIDE-MOVE" USING CLIENT-STATE MW-WORLD WS-ROW
     END-IF
*>   The rider's tick: no velocity, not on the ground, no fall, no sprint and no swimming; on the seat; then the inputs for the boat's next tick.
     MOVE 0 TO PL-VX PL-VY PL-VZ PL-ON-GROUND PL-HCOLL PL-FALL-DISTANCE PL-SPRINTING PL-SWIMMING PL-JUMP
     CALL "RIDE-SEAT" USING CLIENT-STATE WS-ROW WS-RAFT
     CALL "MOTION-FLUIDS" USING PL-MOTION MW-WORLD
*>   The water vision counter follows the eye flag of this tick's fluid update, as in PHYS-TICK (12 section 3.3b).
     CALL "WATER-VISION-TICK" USING CLIENT-STATE
     MOVE 0 TO PL-VX PL-VY PL-VZ
     MOVE 0 TO PL-RIDE-LEFT PL-RIDE-RIGHT PL-RIDE-UP PL-RIDE-DOWN WS-SHIFT
     IF SM-SCREEN = SCR-WORLD
         MOVE KB-CODE(KB-LEFT) TO WS-K
         MOVE IN-KEY-DOWN(WS-K + 1) TO PL-RIDE-LEFT
         MOVE KB-CODE(KB-RIGHT) TO WS-K
         MOVE IN-KEY-DOWN(WS-K + 1) TO PL-RIDE-RIGHT
         MOVE KB-CODE(KB-FORWARD) TO WS-K
         MOVE IN-KEY-DOWN(WS-K + 1) TO PL-RIDE-UP
         MOVE KB-CODE(KB-BACK) TO WS-K
         MOVE IN-KEY-DOWN(WS-K + 1) TO PL-RIDE-DOWN
         MOVE KB-CODE(KB-SNEAK) TO WS-K
         MOVE IN-KEY-DOWN(WS-K + 1) TO WS-SHIFT
     END-IF
     CALL "PHYS-POSE" USING CLIENT-STATE WS-SHIFT
     CALL "PHYS-FOV" USING CLIENT-STATE
     GOBACK.
 END PROGRAM RIDE-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-SEND.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 128.
 01 WS-ROW                 BINARY-LONG.
 01 WS-RAFT                BINARY-LONG.
 01 WS-ROT                 BINARY-LONG VALUE 32.
 01 WS-FLAGS               BINARY-LONG VALUE 0.
 01 WS-YAW-F               FLOAT-SHORT.
 01 WS-PITCH-F             FLOAT-SHORT.
 01 WS-ACTION              BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-CONN                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-CONN.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "RIDE-BOAT-ROW" USING CLIENT-STATE WS-ROW WS-RAFT
*>   Paddle Boat: every tick of the boat the player steers.
     IF WS-ROW > 0 AND PL-RIDE-MODE = 1
         CALL "PB-RESET" USING PB-BUFFER
         CALL "CLP-PADDLE-BOAT" USING PB-BUFFER PL-RIDE-PADDLE-L PL-RIDE-PADDLE-R
         CALL "NET-SEND" USING CLIENT-STATE L-CONN PB-BUFFER
     END-IF
*>   Move Player Rot: every tick; the two flags are not on (the rider is not on the ground; 44-8 Open question 31).
     MOVE PL-YAW TO WS-YAW-F
     MOVE PL-PITCH TO WS-PITCH-F
     CALL "PB-RESET" USING PB-BUFFER
     CALL "CLP-MOVE" USING PB-BUFFER WS-ROT PL-X PL-Y PL-Z WS-YAW-F WS-PITCH-F WS-FLAGS
     CALL "NET-SEND" USING CLIENT-STATE L-CONN PB-BUFFER
*>   Move Vehicle: every tick of the boat the player steers, then the sprint command when the state differs from the one last told.
     IF WS-ROW > 0 AND PL-RIDE-MODE = 1
         CALL "PB-RESET" USING PB-BUFFER
         CALL "CLP-MOVE-VEHICLE" USING PB-BUFFER EN-X(WS-ROW) EN-Y(WS-ROW) EN-Z(WS-ROW) EN-YAW(WS-ROW) EN-PITCH(WS-ROW) PL-RIDE-GROUND
         CALL "NET-SEND" USING CLIENT-STATE L-CONN PB-BUFFER
     END-IF
     IF WS-ROW > 0 AND PL-RIDE-MODE = 1 AND PL-SPRINTING NOT = PL-SENT-SPRINT
         MOVE PL-SPRINTING TO PL-SENT-SPRINT
         COMPUTE WS-ACTION = 2 - PL-SPRINTING
         CALL "PB-RESET" USING PB-BUFFER
         CALL "CLP-PLAYER-COMMAND" USING PB-BUFFER PL-ENTITY-ID WS-ACTION
         CALL "NET-SEND" USING CLIENT-STATE L-CONN PB-BUFFER
     END-IF
     GOBACK.
 END PROGRAM RIDE-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDE-VEHICLE-READ.
*> USING CLIENT-STATE, packet (clientbound Move Vehicle: x, y, z, yaw, pitch): ignored unless the player steers a boat; a position more than 9.999999747378752E-6
*> away snaps the boat there (no interpolation, the yaw modulo 360, the pitch within -90 to 90); in both cases the reply is a Move Vehicle with the boat's state.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO REPLACING LEADING ==PB-== BY ==RX-==.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-ROW                 BINARY-LONG.
 01 WS-RAFT                BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT.
 01 WS-PITCH               FLOAT-SHORT.
 01 WS-D2                  FLOAT-LONG.
 01 WS-LIMIT               FLOAT-LONG VALUE 29999999.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-X
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Y
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Z
     CALL "PB-GET-FLOAT" USING PB-BUFFER WS-YAW
     CALL "PB-GET-FLOAT" USING PB-BUFFER WS-PITCH
     CALL "RIDE-BOAT-ROW" USING CLIENT-STATE WS-ROW WS-RAFT
     IF PB-ERROR = 1 OR WS-ROW = 0 OR PL-RIDE-MODE NOT = 1
         GOBACK
     END-IF
     COMPUTE WS-D2 = (WS-X - EN-X(WS-ROW)) ** 2 + (WS-Y - EN-Y(WS-ROW)) ** 2 + (WS-Z - EN-Z(WS-ROW)) ** 2
     IF WS-D2 > 0.0000000001
         CALL "ENTITY-LERP-CANCEL" USING CLIENT-STATE WS-ROW
         COMPUTE EN-X(WS-ROW) = FUNCTION MAX(0 - WS-LIMIT, FUNCTION MIN(WS-LIMIT, WS-X))
         MOVE WS-Y TO EN-Y(WS-ROW)
         COMPUTE EN-Z(WS-ROW) = FUNCTION MAX(0 - WS-LIMIT, FUNCTION MIN(WS-LIMIT, WS-Z))
         COMPUTE EN-YAW(WS-ROW) = WS-YAW - 360 * FUNCTION INTEGER-PART(WS-YAW / 360)
         COMPUTE EN-PITCH(WS-ROW) = FUNCTION MAX(-90, FUNCTION MIN(90, WS-PITCH))
         MOVE EN-X(WS-ROW) TO EN-OX(WS-ROW)
         MOVE EN-Y(WS-ROW) TO EN-OY(WS-ROW)
         MOVE EN-Z(WS-ROW) TO EN-OZ(WS-ROW)
         MOVE EN-YAW(WS-ROW) TO EN-OYAW(WS-ROW)
         MOVE EN-PITCH(WS-ROW) TO EN-OPITCH(WS-ROW)
     END-IF
     IF WS-READY = 0
         CALL "PB-INIT" USING RX-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING RX-BUFFER
     CALL "CLP-MOVE-VEHICLE" USING RX-BUFFER EN-X(WS-ROW) EN-Y(WS-ROW) EN-Z(WS-ROW) EN-YAW(WS-ROW) EN-PITCH(WS-ROW) PL-RIDE-GROUND
     CALL "NET-SEND" USING CLIENT-STATE WS-CONN RX-BUFFER
     GOBACK.
 END PROGRAM RIDE-VEHICLE-READ.
