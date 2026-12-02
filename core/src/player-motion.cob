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
