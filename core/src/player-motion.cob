*> The core's side of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 2; content/src/motion-move.cob,
*> motion-travel.cob): the world access over a dimension row.
*>   PLAYER-MOTION-WORLD USING dimension row (BINARY-LONG), world access (CTMWORLD.cpy): the cell program PLAYER-MOTION-CELL of this
*>     file, the dimension row as the handle, the dimension's minimum y and height, its fast lava flag (FLUID-FAST; 29a section 8.3),
*>     no moving-block program, and a collision context of an entity that does not descend (feet height 0; the caller sets it).
*>   PLAYER-MOTION-CELL USING handle (the dimension row), block x, y, z (BINARY-LONG), state out, loaded out: the state of a world cell
*>     and loaded 1; a cell of a chunk that is not in the cache answers state 0 and loaded 0, and nothing is generated.
*>   PLAYER-MOTION-RECORD USING block entity index (BINARY-LONG), MV-RECORD out (CTMOVING.cpy), found out (BINARY-LONG): the moving block
*>     record of a block entity (contracts/moving-blocks.md section 1). A moving piston (block entity type 11, 30 part 3 section 1) gives
*>     the record of BE-MOVING-RECORD; a shulker box (type 24, 31 part 1 section 3.1) gives the lid's record with the box's state and its
*>     facing. Any other index, type or unused entry answers found 0 and an empty record.

*>   PLAYER-MOTION-NEW USING player row (BINARY-LONG): the motion record of a new player (PLMOTION.cpy): everything zero, no Jump
*>     Boost and no Levitation (-1), the fall mode "reset only" (1), the fall distance 0.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-MOTION-NEW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PLMOTION.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     INITIALIZE PM-ENTRY(L-ROW)
     MOVE -1 TO PM-JUMP-BOOST(L-ROW) PM-LEVITATION(L-ROW)
     MOVE 1 TO PM-FALL-MODE(L-ROW)
     CALL "PLAYER-ATTR-NEW" USING L-ROW
     GOBACK.
 END PROGRAM PLAYER-MOTION-NEW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-MOTION-WORLD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 01 WS-CELL                USAGE PROGRAM-POINTER VALUE NULL.
 01 WS-FAST                BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING L-DIM MW-WORLD.
     IF WS-CELL = NULL
         SET WS-CELL TO ENTRY "PLAYER-MOTION-CELL"
     END-IF
     SET MW-CELL-PROGRAM TO WS-CELL
     SET MW-MOVING-PROGRAM TO NULL
     MOVE L-DIM TO MW-HANDLE
     MOVE DM-MIN-Y(L-DIM) TO MW-MIN-Y
     MOVE DM-HEIGHT(L-DIM) TO MW-HEIGHT
     CALL "FLUID-FAST" USING L-DIM WS-FAST
     MOVE WS-FAST TO MW-FAST-LAVA
     MOVE 0 TO MWC-FEET-Y MWC-FALL-DISTANCE MWC-DESCENDING MWC-SNOW-WALKER
     MOVE -1 TO MWC-NOCLIP
     GOBACK.
 END PROGRAM PLAYER-MOTION-WORLD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-MOTION-CELL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-HANDLE               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 01 L-LOADED               BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE L-X L-Y L-Z L-STATE L-LOADED.
     MOVE 0 TO L-STATE L-LOADED
     COMPUTE WS-CX = FUNCTION INTEGER(L-X / 16)
     COMPUTE WS-CZ = FUNCTION INTEGER(L-Z / 16)
     CALL "WORLD-FIND" USING L-HANDLE WS-CX WS-CZ WS-ROW
     IF WS-ROW NOT = 0
         MOVE 1 TO L-LOADED
         CALL "WORLD-GET-BLOCK" USING L-HANDLE L-X L-Y L-Z L-STATE
     END-IF
     GOBACK.
 END PROGRAM PLAYER-MOTION-CELL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-MOTION-RECORD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY BESTATE.
 01 WS-KIND                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FACING              BINARY-LONG.
 LINKAGE SECTION.
 01 L-INDEX                BINARY-LONG.
 COPY CTMOVING.
 01 L-FOUND                BINARY-LONG.
 PROCEDURE DIVISION USING L-INDEX MV-RECORD L-FOUND.
     MOVE 0 TO L-FOUND
     INITIALIZE MV-RECORD
     IF L-INDEX < 1 OR L-INDEX > 512
         GOBACK
     END-IF
     IF BE-USED(L-INDEX) NOT = 1
         GOBACK
     END-IF
     EVALUATE BE-TYPE(L-INDEX)
         WHEN 11
             MOVE MV-KIND-PISTON TO WS-KIND
             CALL "BE-MOVING-RECORD" USING L-INDEX WS-KIND MV-RECORD
             MOVE 1 TO L-FOUND
         WHEN 24
             MOVE MV-KIND-SHULKER TO WS-KIND
             CALL "BE-MOVING-RECORD" USING L-INDEX WS-KIND MV-RECORD
             CALL "WORLD-GET-BLOCK" USING MV-HANDLE MV-X MV-Y MV-Z WS-STATE
             CALL "PST-FACING-OF" USING WS-STATE WS-FACING
             MOVE WS-STATE TO MV-STATE
             MOVE WS-FACING TO MV-FACING
             MOVE 1 TO L-FOUND
     END-EVALUATE
     GOBACK.
 END PROGRAM PLAYER-MOTION-RECORD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-MOTION-SYNC.
*> USING player row: what the motion engine reads of the player beside its position and velocity, copied from the core's player
*> row into the motion record: pose, ability flight, shift, sprint, facing, spectator, may-fly, no input, the server's fall mode
*> and the effects Jump Boost (7), Levitation (24), Slow Falling (27) and Dolphin's Grace (29).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 01 WS-EFFECT              BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-LEFT                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE PL-POSE(L-ROW) TO PM-POSE(L-ROW)
     MOVE PL-FLYING(L-ROW) TO PM-FLYING(L-ROW)
     MOVE PL-SNEAKING(L-ROW) TO PM-SHIFT(L-ROW)
     MOVE PL-SPRINTING(L-ROW) TO PM-SPRINTING(L-ROW)
     MOVE PL-YAW(L-ROW) TO PM-YAW(L-ROW)
     MOVE PL-PITCH(L-ROW) TO PM-PITCH(L-ROW)
     MOVE 0 TO PM-SPECTATOR(L-ROW) PM-MAY-FLY(L-ROW)
     IF PL-MODE(L-ROW) = 3
         MOVE 1 TO PM-SPECTATOR(L-ROW)
     END-IF
     IF PL-MODE(L-ROW) = 1 OR PL-MODE(L-ROW) = 3
         MOVE 1 TO PM-MAY-FLY(L-ROW)
     END-IF
     MOVE 0 TO PM-STRAFE(L-ROW) PM-FORWARD(L-ROW) PM-JUMPING(L-ROW)
     MOVE 1 TO PM-FALL-MODE(L-ROW)
     MOVE 7 TO WS-EFFECT
     CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT WS-LEVEL WS-LEFT
     COMPUTE PM-JUMP-BOOST(L-ROW) = WS-LEVEL - 1
     MOVE 24 TO WS-EFFECT
     CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT WS-LEVEL WS-LEFT
     COMPUTE PM-LEVITATION(L-ROW) = WS-LEVEL - 1
     MOVE 27 TO WS-EFFECT
     CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT WS-LEVEL WS-LEFT
     COMPUTE PM-SLOW-FALLING(L-ROW) = FUNCTION MIN(WS-LEVEL, 1)
     MOVE 29 TO WS-EFFECT
     CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT WS-LEVEL WS-LEFT
     COMPUTE PM-DOLPHIN(L-ROW) = FUNCTION MIN(WS-LEVEL, 1)
     GOBACK.
 END PROGRAM PLAYER-MOTION-SYNC.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-OWN-TICK.
*> USING player row: the player's own movement tick of the server (59 section 13.5; 30 part 8 section 14.1.1;
*> contracts/motion-engine.md section 4): from the client's position, with zero input, MOTION-FLUIDS, MOTION-CLEANUP,
*> MOTION-TRAVEL and MOTION-BLOCKS on the server velocity (PM-VX, PM-VY, PM-VZ), then the position is the client's again. The
*> resets of 59 section 12.2 at the player's position run here, once a tick (the engine's, the core's own water test of the box
*> and ability flight); the tick accumulates no fall distance (fall mode 1) and deals no landing. A rider has no tick of its own.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY CTMWORLD.
 01 WS-WET                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     IF EN-VEHICLE(PL-ENTITY-ROW(L-ROW)) > 0
         GOBACK
     END-IF
     MOVE PL-X(L-ROW) TO PM-X(L-ROW) PM-TICK-X(L-ROW)
     MOVE PL-Y(L-ROW) TO PM-Y(L-ROW) PM-TICK-Y(L-ROW)
     MOVE PL-Z(L-ROW) TO PM-Z(L-ROW) PM-TICK-Z(L-ROW)
     CALL "PLAYER-MOTION-SYNC" USING L-ROW
     CALL "PLAYER-MOTION-WORLD" USING PL-DIM(L-ROW) MW-WORLD
     IF PL-FLYING(L-ROW) = 1
         MOVE 0 TO PM-FALL-DISTANCE(L-ROW)
     END-IF
     CALL "MOTION-FLUIDS" USING PM-ENTRY(L-ROW) MW-WORLD
*>   The core's own water test of the box (29a section 8.3 step 2; fluids of blocks the shape tables do not hold).
     CALL "FLUID-TOUCHES-WATER" USING PL-DIM(L-ROW) PL-X(L-ROW) PL-Y(L-ROW) PL-Z(L-ROW) WS-WET
     IF WS-WET = 1 AND PM-IN-WATER(L-ROW) = 0
         MOVE 1 TO PM-IN-WATER(L-ROW)
         MOVE 0 TO PM-FALL-DISTANCE(L-ROW)
     END-IF
     CALL "MOTION-CLEANUP" USING PM-ENTRY(L-ROW) MW-WORLD
     CALL "MOTION-TRAVEL" USING PM-ENTRY(L-ROW) MW-WORLD
     CALL "MOTION-BLOCKS" USING PM-ENTRY(L-ROW) MW-WORLD
     MOVE PL-X(L-ROW) TO PM-X(L-ROW)
     MOVE PL-Y(L-ROW) TO PM-Y(L-ROW)
     MOVE PL-Z(L-ROW) TO PM-Z(L-ROW)
     MOVE 0 TO PM-LANDED(L-ROW)
     GOBACK.
 END PROGRAM PLAYER-OWN-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYERS-OWN-TICK.
*> Once per server tick, after the entity and block entity phases (59 section 13.5, the tick order): every player's own tick.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1 AND PL-ENTITY-ROW(WS-ROW) > 0
             CALL "PLAYER-OWN-TICK" USING WS-ROW
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PLAYERS-OWN-TICK.
