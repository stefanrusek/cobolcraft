*> The client's side of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md sections 2 and 4; content/src/motion-move.cob,
*> motion-travel.cob): the world access over the replica and the programs through which the local player's physics (physics.cob,
*> physics-glide.cob) reaches the engine.
*>   PHYS-WORLD-FILL USING CLIENT-STATE, world access (CTMWORLD.cpy): the cell program PHYS-WORLD-CELL and the moving-block program
*>     PHYS-WORLD-MOVING of this file, the dimension's minimum y and height, the fast lava flag (29a section 8.3: the_nether) and the
*>     collision context of the tick (PL-CTX-Y, PL-CTX-DESC; 51 section 1.8.2). The cell program finds the client through PW-CLIENT, which
*>     this program sets; the state tables are built when they are not (STATE-TABLES-ENSURE).
*>   PHYS-WORLD-CELL USING handle, block x, y, z (BINARY-LONG), state out, loaded out: a replica cell; a cell of a chunk the client lacks
*>     answers loaded 0 (the engine takes it as a full cube: standin section 12.2, R20). The fluid facts the client's state tables hold for the
*>     answered state (ST-FLUID, ST-LEVEL, ST-OPAQUE: what PHYS-FLUID and PHYS-CELL-SHAPE read before their move to content) are written to its
*>     rows of BSH-FLUID, BSH-LEVEL, BSH-FLAG-FLOW-SOLID of BSH-FLAGS and, for a fluid cell without a shape (kinds 1 to 3), BSH-COLL, so that the
*>     engine reads the same facts with and without an open content set; with a set open the rows already hold these values, except the
*>     flow-solid bit, which content fills from specs/003-vanilla-movement/tasks/phase-3.md T062 on.
*>   PHYS-WORLD-MOVING USING handle, block x, y, z, a CTMOVING record out, found out: the record of the cell in the moving-block overlay
*>     (MB-BLOCK; moving-blocks-client.cob): a moving piston or the lid of a shulker box that is not closed. The renderer does not read it.
*>   PHYS-WORLD-STATE USING CLIENT-STATE, motion state (CTMOTION.cpy), world access: the motion state of the local player as the tick
*>     holds it (position, velocity, pose, flying, on ground, in water, in lava, shift of the tick's context) and PHYS-WORLD-FILL.
*>   PHYS-MOVE, PHYS-HORIZONTAL, PHYS-STEP-UP, PHYS-COLLIDES, PHYS-COLLIDES-BOX, PHYS-BACKOFF, PHYS-CELL-SHAPE, PHYS-FLUID:
*>     the entries of the same name the client's programs and tests call, each handing its parameters to the engine's program
*>     (MOTION-AXIS, MOTION-HORIZONTAL, MOTION-STEP-UP, MOTION-COLLIDES, MOTION-COLLIDES-BOX, MOTION-BACKOFF,
*>     MOTION-CELL-SHAPE, MOTION-FLUIDS).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-WORLD-FILL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 PW-CLIENT              USAGE POINTER EXTERNAL.
 01 WS-CELL                USAGE PROGRAM-POINTER VALUE NULL.
 01 WS-MOVING              USAGE PROGRAM-POINTER VALUE NULL.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING CLIENT-STATE MW-WORLD.
     IF WS-CELL = NULL
         SET WS-CELL TO ENTRY "PHYS-WORLD-CELL"
         SET WS-MOVING TO ENTRY "PHYS-WORLD-MOVING"
     END-IF
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     SET PW-CLIENT TO ADDRESS OF CLIENT-STATE
     SET MW-CELL-PROGRAM TO WS-CELL
     SET MW-MOVING-PROGRAM TO WS-MOVING
     MOVE 0 TO MW-FAST-LAVA
*>   The handle -1 is the client's: the entity colliders listed for it (PHYS-ENTITY-COLLIDERS) are no other world access's (a core in this process has its
*>   dimension rows and 0).
     MOVE -1 TO MW-HANDLE
     MOVE PL-MIN-Y TO MW-MIN-Y
     MOVE PL-HEIGHT TO MW-HEIGHT
     IF PL-DIM-NAME = "minecraft:the_nether"
         MOVE 1 TO MW-FAST-LAVA
     END-IF
     MOVE PL-CTX-Y TO MWC-FEET-Y
     MOVE PL-CTX-DESC TO MWC-DESCENDING
     MOVE 0 TO MWC-FALL-DISTANCE MWC-SNOW-WALKER
     MOVE -1 TO MWC-NOCLIP
     GOBACK.
 END PROGRAM PHYS-WORLD-FILL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-WORLD-CELL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 PW-CLIENT              USAGE POINTER EXTERNAL.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-BIT                 BINARY-LONG.
 COPY CTBSHAPE.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-HANDLE               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 01 L-LOADED               BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE L-X L-Y L-Z L-STATE L-LOADED.
     SET ADDRESS OF CLIENT-STATE TO PW-CLIENT
     MOVE 0 TO L-STATE L-LOADED
     COMPUTE WS-CX = FUNCTION INTEGER(L-X / 16)
     COMPUTE WS-CZ = FUNCTION INTEGER(L-Z / 16)
     CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW
     IF WS-ROW NOT = 0
         MOVE 1 TO L-LOADED
         CALL "WORLD-CELL" USING CLIENT-STATE L-X L-Y L-Z L-STATE WS-SKY WS-BLOCK
     END-IF
     IF L-STATE > 0 AND L-STATE < BSH-MAX-STATES
         COMPUTE WS-S = L-STATE + 1
         MOVE ST-FLUID(WS-S) TO WS-KIND
         EVALUATE WS-KIND
             WHEN 0
                 MOVE 0 TO BSH-FLUID(WS-S)
             WHEN 2
                 MOVE 2 TO BSH-FLUID(WS-S)
             WHEN OTHER
                 MOVE 1 TO BSH-FLUID(WS-S)
         END-EVALUATE
         MOVE ST-LEVEL(WS-S) TO BSH-LEVEL(WS-S)
         IF WS-KIND >= 1 AND WS-KIND <= 3
             MOVE 0 TO BSH-COLL(WS-S)
         END-IF
         IF WS-KIND = 4 AND BSH-READY = 0
             MOVE 1 TO BSH-COLL(WS-S)
         END-IF
         COMPUTE WS-Q = BSH-FLAGS(WS-S) / BSH-FLAG-FLOW-SOLID
         COMPUTE WS-BIT = FUNCTION MOD(WS-Q, 2)
         IF ST-OPAQUE(WS-S) = 1 AND WS-BIT = 0
             ADD BSH-FLAG-FLOW-SOLID TO BSH-FLAGS(WS-S)
         END-IF
         IF ST-OPAQUE(WS-S) = 0 AND WS-BIT = 1
             SUBTRACT BSH-FLAG-FLOW-SOLID FROM BSH-FLAGS(WS-S)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM PHYS-WORLD-CELL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-WORLD-MOVING.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 PW-CLIENT              USAGE POINTER EXTERNAL.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-HANDLE               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 COPY CTMOVING.
 01 L-FOUND                BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE L-X L-Y L-Z MV-RECORD L-FOUND.
     SET ADDRESS OF CLIENT-STATE TO PW-CLIENT
     CALL "MB-RECORD-AT" USING CLIENT-STATE L-X L-Y L-Z MV-RECORD L-FOUND
     GOBACK.
 END PROGRAM PHYS-WORLD-MOVING.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-WORLD-STATE.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CTMOTION.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING CLIENT-STATE MO-STATE MW-WORLD.
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     INITIALIZE MO-STATE
     MOVE PL-X TO MO-X
     MOVE PL-Y TO MO-Y
     MOVE PL-Z TO MO-Z
     MOVE PL-VX TO MO-VX
     MOVE PL-VY TO MO-VY
     MOVE PL-VZ TO MO-VZ
     MOVE PL-POSE TO MO-POSE
     MOVE PL-FLYING TO MO-FLYING
     MOVE PL-ON-GROUND TO MO-ON-GROUND
     MOVE PL-IN-WATER TO MO-IN-WATER
     MOVE PL-IN-LAVA TO MO-IN-LAVA
     MOVE PL-CTX-DESC TO MO-SHIFT
     MOVE -1 TO MO-JUMP-BOOST MO-LEVITATION
     GOBACK.
 END PROGRAM PHYS-WORLD-STATE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-MOVE.
*> USING CLIENT-STATE, axis (1 x, 2 y, 3 z), distance (FLOAT-LONG), blocked out: MOTION-AXIS for the local player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-AXIS                 BINARY-LONG.
 01 L-DISTANCE             FLOAT-LONG.
 01 L-BLOCKED              BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-AXIS L-DISTANCE L-BLOCKED.
     CALL "PHYS-WORLD-STATE" USING CLIENT-STATE MO-STATE MW-WORLD
     CALL "MOTION-AXIS" USING MO-STATE MW-WORLD L-AXIS L-DISTANCE L-BLOCKED
     MOVE MO-X TO PL-X
     MOVE MO-Y TO PL-Y
     MOVE MO-Z TO PL-Z
     GOBACK.
 END PROGRAM PHYS-MOVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-HORIZONTAL.
*> USING CLIENT-STATE, wanted dx, dz (FLOAT-LONG), blocked x, blocked z out: MOTION-HORIZONTAL for the local player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-BX                   BINARY-LONG.
 01 L-BZ                   BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-DX L-DZ L-BX L-BZ.
     CALL "PHYS-WORLD-STATE" USING CLIENT-STATE MO-STATE MW-WORLD
     CALL "MOTION-HORIZONTAL" USING MO-STATE MW-WORLD L-DX L-DZ L-BX L-BZ
     MOVE MO-X TO PL-X
     MOVE MO-Y TO PL-Y
     MOVE MO-Z TO PL-Z
     GOBACK.
 END PROGRAM PHYS-HORIZONTAL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-STEP-UP.
*> USING CLIENT-STATE, start x, y, z, wanted dx, dz (FLOAT-LONG), stepped out: MOTION-STEP-UP for the local player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SX                   FLOAT-LONG.
 01 L-SY                   FLOAT-LONG.
 01 L-SZ                   FLOAT-LONG.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-STEPPED              BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SX L-SY L-SZ L-DX L-DZ L-STEPPED.
     CALL "PHYS-WORLD-STATE" USING CLIENT-STATE MO-STATE MW-WORLD
     CALL "MOTION-STEP-UP" USING MO-STATE MW-WORLD L-SX L-SY L-SZ L-DX L-DZ L-STEPPED
     MOVE MO-X TO PL-X
     MOVE MO-Y TO PL-Y
     MOVE MO-Z TO PL-Z
     GOBACK.
 END PROGRAM PHYS-STEP-UP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-COLLIDES.
*> USING CLIENT-STATE, feet x, y, z (FLOAT-LONG), hit out: MOTION-COLLIDES with the box of the Player's pose.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-HIT.
     CALL "PHYS-WORLD-STATE" USING CLIENT-STATE MO-STATE MW-WORLD
     CALL "MOTION-COLLIDES" USING MO-STATE MW-WORLD L-X L-Y L-Z L-HIT
     MOVE MO-X TO PL-X
     MOVE MO-Y TO PL-Y
     MOVE MO-Z TO PL-Z
     GOBACK.
 END PROGRAM PHYS-COLLIDES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-COLLIDES-BOX.
*> USING CLIENT-STATE, feet x, y, z, half width, height (FLOAT-LONG), hit out: MOTION-COLLIDES-BOX against the replica.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-HALF L-HEIGHT L-HIT.
     CALL "PHYS-WORLD-STATE" USING CLIENT-STATE MO-STATE MW-WORLD
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD L-X L-Y L-Z L-HALF L-HEIGHT L-HIT
     GOBACK.
 END PROGRAM PHYS-COLLIDES-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-BACKOFF.
*> USING CLIENT-STATE, dx, dz (FLOAT-LONG, in and out): MOTION-BACKOFF for the local player (docs/protocol/53 section 5.3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-DX L-DZ.
     CALL "PHYS-WORLD-STATE" USING CLIENT-STATE MO-STATE MW-WORLD
     CALL "MOTION-BACKOFF" USING MO-STATE MW-WORLD L-DX L-DZ
     MOVE MO-X TO PL-X
     MOVE MO-Y TO PL-Y
     MOVE MO-Z TO PL-Z
     GOBACK.
 END PROGRAM PHYS-BACKOFF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-CELL-SHAPE.
*> USING CLIENT-STATE, block x, y, z, collision shape id out (CTBSHAPE.cpy: 0 none, 1 the full cube): MOTION-CELL-SHAPE against the replica: a cell of a chunk the client
*> does not have is a full cube, a cell outside the height range has none.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMWORLD.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-SHAPE                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-SHAPE.
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     CALL "MOTION-CELL-SHAPE" USING MW-WORLD L-X L-Y L-Z L-SHAPE WS-OFFS
     GOBACK.
 END PROGRAM PHYS-CELL-SHAPE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-FLUID.
*> USING CLIENT-STATE: the fluid update of the local player outside its tick (MOTION-FLUIDS on PL-MOTION: PL-IN-WATER, PL-IN-LAVA,
*> PL-EYES-WATER (the HUD's air row, hearts.cob), PL-EYES-LAVA, PL-WATER-HEIGHT, PL-LAVA-HEIGHT, the currents into the velocity).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMWORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     CALL "MOTION-FLUIDS" USING PL-MOTION MW-WORLD
     GOBACK.
 END PROGRAM PHYS-FLUID.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PHYS-ENTITY-COLLIDERS.
*> USING CLIENT-STATE: the entity colliders of the local player's moves and fit tests of this tick (docs/protocol/59 section 8.5; CC-0134;
*> content motion-entities.cob): the box of every boat and raft of the standard set within 8 blocks of the player (1.375 wide, 0.5625 high, 44-8 section 3.1)
*> that the player does not ride (8.5.2: a rider and its vehicle do not collide). Not built: the shulker and the happy ghast as colliders.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HANDLE              BINARY-LONG VALUE -1.
 01 WS-R                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-TAIL5               PIC X(5).
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     CALL "MOTION-ENTITIES-CLEAR" USING WS-HANDLE
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         MOVE SPACES TO WS-TAIL5
         IF EN-USED(WS-R) = 1 AND EN-VANILLA(WS-R) = 1 AND EN-ID(WS-R) NOT = PL-VEHICLE
                 AND FUNCTION ABS(EN-X(WS-R) - PL-X) < 8 AND FUNCTION ABS(EN-Y(WS-R) - PL-Y) < 8 AND FUNCTION ABS(EN-Z(WS-R) - PL-Z) < 8
             COMPUTE WS-N = FUNCTION LENGTH(FUNCTION TRIM(EN-KEY(WS-R)))
             IF WS-N >= 5
                 MOVE EN-KEY(WS-R)(WS-N - 4:5) TO WS-TAIL5
             END-IF
         END-IF
         IF WS-TAIL5 = "_boat" OR WS-TAIL5 = "_raft"
             COMPUTE WS-B(1) = EN-X(WS-R) - 0.6875
             MOVE EN-Y(WS-R) TO WS-B(2)
             COMPUTE WS-B(3) = EN-Z(WS-R) - 0.6875
             COMPUTE WS-B(4) = EN-X(WS-R) + 0.6875
             COMPUTE WS-B(5) = EN-Y(WS-R) + 0.5625
             COMPUTE WS-B(6) = EN-Z(WS-R) + 0.6875
             CALL "MOTION-ENTITIES-ADD" USING WS-HANDLE WS-BOX
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PHYS-ENTITY-COLLIDERS.
