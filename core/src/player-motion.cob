*> The core's side of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 2; content/src/motion-move.cob,
*> motion-travel.cob): the world access over a dimension row.
*>   PLAYER-MOTION-WORLD USING dimension row (BINARY-LONG), world access (CTMWORLD.cpy): the cell program PLAYER-MOTION-CELL of this
*>     file, the dimension row as the handle, the dimension's minimum y and height, its fast lava flag (FLUID-FAST; 29a section 8.3),
*>     no moving-block program, and a collision context of an entity that does not descend (feet height 0; the caller sets it).
*>   PLAYER-MOTION-CELL USING handle (the dimension row), block x, y, z (BINARY-LONG), state out, loaded out: the state of a world cell
*>     and loaded 1; a cell of a chunk that is not in the cache answers state 0 and loaded 0, and nothing is generated.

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
