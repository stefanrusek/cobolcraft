*> The core's side of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 2; content/src/motion-move.cob,
*> motion-travel.cob): the world access over a dimension row.
*>   PLAYER-MOTION-WORLD USING dimension row (BINARY-LONG), world access (CTMWORLD.cpy): the cell program PLAYER-MOTION-CELL of this
*>     file, the dimension row as the handle, the dimension's minimum y and height, its fast lava flag (FLUID-FAST; 29a section 8.3),
*>     the moving-block program PLAYER-MOTION-MOVING, and a collision context of an entity that does not descend (feet height 0; the caller sets it).
*>   PLAYER-MOTION-MOVING USING handle (the dimension row), block x, y, z (BINARY-LONG), MV-RECORD out, found out: the moving-block program
*>     (contracts/moving-blocks.md section 2): the record of the block entity of that cell (PLAYER-MOTION-RECORD), found 0 without one.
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
 01 WS-MOVING              USAGE PROGRAM-POINTER VALUE NULL.
 01 WS-FAST                BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 COPY CTMWORLD.
 PROCEDURE DIVISION USING L-DIM MW-WORLD.
     IF WS-CELL = NULL
         SET WS-CELL TO ENTRY "PLAYER-MOTION-CELL"
     END-IF
     IF WS-MOVING = NULL
         SET WS-MOVING TO ENTRY "PLAYER-MOTION-MOVING"
     END-IF
     SET MW-CELL-PROGRAM TO WS-CELL
     SET MW-MOVING-PROGRAM TO WS-MOVING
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
*> and ability flight); the tick accumulates no fall distance (fall mode 1) and deals no landing. A rider has no tick of its own,
*> nor has a player whose chunk is not built yet.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY CTMWORLD.
 01 WS-WET                 BINARY-LONG.
 01 WS-CACHED              BINARY-LONG.
 01 WS-SIDE-X              BINARY-LONG.
 01 WS-SIDE-Z              BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-CHUNK               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     IF EN-VEHICLE(PL-ENTITY-ROW(L-ROW)) > 0
         GOBACK
     END-IF
*>   No tick while the chunk of the player's feet is not built: the tick generates nothing (the generation queue builds a joining
*>   player's chunks, gen-queue.cob).
     COMPUTE WS-CX = FUNCTION INTEGER(PL-X(L-ROW) / 16)
     COMPUTE WS-CZ = FUNCTION INTEGER(PL-Z(L-ROW) / 16)
     CALL "WORLD-FIND" USING PL-DIM(L-ROW) WS-CX WS-CZ WS-CHUNK
     IF WS-CHUNK = 0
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
*>   It reads the world's cells directly, and a read of a chunk that is not built generates it: the test runs only when the
*>   chunks under the four corners of the box (0.3 from the feet) are built.
     MOVE 0 TO WS-WET
     MOVE 1 TO WS-CACHED
     PERFORM VARYING WS-SIDE-X FROM -1 BY 2 UNTIL WS-SIDE-X > 1
         PERFORM VARYING WS-SIDE-Z FROM -1 BY 2 UNTIL WS-SIDE-Z > 1
             COMPUTE WS-CX = FUNCTION INTEGER((PL-X(L-ROW) + WS-SIDE-X * 0.3) / 16)
             COMPUTE WS-CZ = FUNCTION INTEGER((PL-Z(L-ROW) + WS-SIDE-Z * 0.3) / 16)
             CALL "WORLD-FIND" USING PL-DIM(L-ROW) WS-CX WS-CZ WS-CHUNK
             IF WS-CHUNK = 0
                 MOVE 0 TO WS-CACHED
             END-IF
         END-PERFORM
     END-PERFORM
     IF WS-CACHED = 1
         CALL "FLUID-TOUCHES-WATER" USING PL-DIM(L-ROW) PL-X(L-ROW) PL-Y(L-ROW) PL-Z(L-ROW) WS-WET
     END-IF
     IF WS-WET = 1 AND PM-IN-WATER(L-ROW) = 0
         MOVE 1 TO PM-IN-WATER(L-ROW)
         MOVE 0 TO PM-FALL-DISTANCE(L-ROW)
     END-IF
     CALL "MOTION-CLEANUP" USING PM-ENTRY(L-ROW) MW-WORLD
*>   The boats are colliders of the player's own move (59 section 8.5.5; boat-dismount.cob).
     CALL "BOAT-COLLIDERS" USING L-ROW
     CALL "MOTION-TRAVEL" USING PM-ENTRY(L-ROW) MW-WORLD
     CALL "MOTION-ENTITIES-CLEAR" USING PL-DIM(L-ROW)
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

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-PUSH.
*> USING player row (BINARY-LONG), strength, dx, dz (FLOAT-LONG), mark (BINARY-LONG): the one push entry (59 section 13.5; the
*> knockback of 17 section 4.6 on the server velocity PM-VX, PM-VY, PM-VZ): the strength less the player's knockback resistance;
*> a direction shorter than 1.0E-5 squared is replaced by a random one; x and z are halved and pushed away along (dx, dz); on the
*> server's ground y becomes min(0.4, y / 2 + strength). Mark 1 sets the "velocity changed" mark (PA-VEL-MARK), sent by the next
*> tracker pass (PLAYERS-VELOCITY-SEND); mark 0 leaves it as it is.
*> The stop of 17 section 4.6 step 1 (strength <= 0 after the resistance) has no statement here: no documented input reaches it.
*> The resistance is the worn armor's knockback resistance (COMBAT-ARMOR-STATS: at most 0.4, four netherite pieces of 0.1 each,
*> 17 section 2.5), and every caller passes a positive strength (the default 0.4 of HEALTH and COMBAT, the attack's knockback
*> only when it is above 0), so the strength after the resistance is always above 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY ENCHCTX.
 01 WS-S                   FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-CAP                 FLOAT-LONG VALUE 0.4.
 01 WS-ARMOR               BINARY-LONG.
 01 WS-TOUGH               BINARY-LONG.
 01 WS-RESIST              BINARY-LONG.
 01 WS-PROT                BINARY-LONG.
 01 WS-SALT                BINARY-LONG VALUE 104.
 01 WS-B21                 BINARY-LONG VALUE 21.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-STRENGTH             FLOAT-LONG.
 01 L-DX                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-MARK                 BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-STRENGTH L-DX L-DZ L-MARK.
     MOVE 0 TO EC-DIRECT
     MOVE SPACES TO EC-DAMAGE-KEY EC-VICTIM-KEY
     MOVE -1 TO EC-VICTIM-ID
     CALL "COMBAT-ARMOR-STATS" USING L-ROW ENCH-CTX WS-ARMOR WS-TOUGH WS-RESIST WS-PROT
     COMPUTE WS-S = L-STRENGTH * (1000 - WS-RESIST) / 1000
     IF L-MARK = 1
         MOVE 1 TO PA-VEL-MARK(L-ROW)
     END-IF
     MOVE L-DX TO WS-DX
     MOVE L-DZ TO WS-DZ
     PERFORM UNTIL WS-DX * WS-DX + WS-DZ * WS-DZ >= 0.00001
         CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-A
         CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-B
         COMPUTE WS-DX = (WS-A - WS-B) / 1000
         CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-A
         CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-B
         COMPUTE WS-DZ = (WS-A - WS-B) / 1000
     END-PERFORM
     COMPUTE WS-LEN = FUNCTION SQRT(WS-DX * WS-DX + WS-DZ * WS-DZ)
     COMPUTE PM-VX(L-ROW) = PM-VX(L-ROW) / 2 - WS-DX / WS-LEN * WS-S
     COMPUTE PM-VZ(L-ROW) = PM-VZ(L-ROW) / 2 - WS-DZ / WS-LEN * WS-S
     IF PM-ON-GROUND(L-ROW) = 1
         COMPUTE PM-VY(L-ROW) = FUNCTION MIN(WS-CAP, PM-VY(L-ROW) / 2 + WS-S)
     END-IF
     GOBACK.
 END PROGRAM PLAYER-PUSH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-VELOCITY-BUILD.
*> USING entity id (BINARY-LONG), vx, vy, vz (FLOAT-LONG), PB-BUFFER: Set Entity Motion 0x67 (05b): the entity id and the
*> velocity in the LpVec3 form (00 section 4.6).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-PACKET-ID           BINARY-LONG VALUE 103.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-ENTITY-ID            BINARY-LONG.
 01 L-VX                   FLOAT-LONG.
 01 L-VY                   FLOAT-LONG.
 01 L-VZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING L-ENTITY-ID L-VX L-VY L-VZ PB-BUFFER.
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ENTITY-ID
     CALL "PB-PUT-LPVEC3" USING PB-BUFFER L-VX L-VY L-VZ
     GOBACK.
 END PROGRAM PLAYER-VELOCITY-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-VELOCITY-SEND.
*> USING player row: Set Entity Motion 0x67 to the player about itself with the server velocity as it is (59 section 13.5; the
*> LpVec3 form quantises it), and the "velocity changed" mark cleared.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE 0 TO PA-VEL-MARK(L-ROW)
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PLAYER-VELOCITY-BUILD" USING PL-ENTITY-ID(L-ROW) PM-VX(L-ROW) PM-VY(L-ROW) PM-VZ(L-ROW) PB-BUFFER
     CALL "CORE-SEND" USING PL-CONN(L-ROW) PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM PLAYER-VELOCITY-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYERS-VELOCITY-SEND.
*> Once per server tick, before the entity phase (59 section 13.5, the tick order; 18 section 9.2 step 7): every player whose
*> velocity is marked changed is sent its server velocity.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 01 WS-ROW                 BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1 AND PL-ENTITY-ROW(WS-ROW) > 0 AND PA-VEL-MARK(WS-ROW) = 1
             CALL "PLAYER-VELOCITY-SEND" USING WS-ROW
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PLAYERS-VELOCITY-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-PUSH-SEND.
*> USING player row, vx, vy, vz (BINARY-LONG, thousandths of a block per tick): the push entry of a sender that gives the whole
*> velocity (the special pushes of mobs, projectiles and items): the server velocity becomes the vector and is sent to the player
*> at once (PLAYER-VELOCITY-SEND, which clears the mark).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PLMOTION.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-VX                   BINARY-LONG.
 01 L-VY                   BINARY-LONG.
 01 L-VZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-VX L-VY L-VZ.
     COMPUTE PM-VX(L-ROW) = L-VX / 1000
     COMPUTE PM-VY(L-ROW) = L-VY / 1000
     COMPUTE PM-VZ(L-ROW) = L-VZ / 1000
     CALL "PLAYER-VELOCITY-SEND" USING L-ROW
     GOBACK.
 END PROGRAM PLAYER-PUSH-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-MOTION-MOVING.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-INDEX               BINARY-LONG.
 LINKAGE SECTION.
 01 L-HANDLE               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 COPY CTMOVING.
 01 L-FOUND                BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE L-X L-Y L-Z MV-RECORD L-FOUND.
     MOVE 0 TO L-FOUND
     CALL "BE-FIND" USING L-HANDLE L-X L-Y L-Z WS-INDEX
     IF WS-INDEX > 0
         CALL "PLAYER-MOTION-RECORD" USING WS-INDEX MV-RECORD L-FOUND
     END-IF
     GOBACK.
 END PROGRAM PLAYER-MOTION-MOVING.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYERS-MOVING-PUSH.
*> USING a moving block record (CTMOVING.cpy): the block entity tick's push of the players (contracts/moving-blocks.md section 4,
*> the order on the server; 59 section 10.5): for every player of the record's dimension, riders left out, the engine entry of
*> the record's kind (MOTION-PISTON before the piston's tick, MOTION-SHULKER after a lid's tick that raised its progress) runs
*> on the player's server motion record from the accepted position, which is then the record's position again: the server
*> velocity, the ground flags and the stuck multiplier change, the accepted position does not.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY CTMWORLD.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOVING.
 PROCEDURE DIVISION USING MV-RECORD.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1 AND PL-ENTITY-ROW(WS-ROW) > 0 AND PL-DIM(WS-ROW) = MV-HANDLE AND PL-STATE(WS-ROW) = PS-ALIVE
             IF EN-VEHICLE(PL-ENTITY-ROW(WS-ROW)) = 0
                 MOVE PL-X(WS-ROW) TO PM-X(WS-ROW)
                 MOVE PL-Y(WS-ROW) TO PM-Y(WS-ROW)
                 MOVE PL-Z(WS-ROW) TO PM-Z(WS-ROW)
                 CALL "PLAYER-MOTION-SYNC" USING WS-ROW
                 CALL "PLAYER-MOTION-WORLD" USING PL-DIM(WS-ROW) MW-WORLD
                 IF MV-KIND = MV-KIND-PISTON
                     CALL "MOTION-PISTON" USING PM-ENTRY(WS-ROW) MW-WORLD MV-RECORD
                 ELSE
                     CALL "MOTION-SHULKER" USING PM-ENTRY(WS-ROW) MW-WORLD MV-RECORD
                 END-IF
                 MOVE PL-X(WS-ROW) TO PM-X(WS-ROW)
                 MOVE PL-Y(WS-ROW) TO PM-Y(WS-ROW)
                 MOVE PL-Z(WS-ROW) TO PM-Z(WS-ROW)
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PLAYERS-MOVING-PUSH.
