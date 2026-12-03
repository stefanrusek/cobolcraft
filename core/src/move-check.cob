*> Server-side checks of a client's ground claim (docs/protocol/13 §1.3 "The jump rule": a server may
*> validate that vertical movement is consistent with it; US7-2, the endless survival climb).
*> A Move Player flag on-ground = 1 is a claim of the client, not a fact: it counts only when the
*> player box has support, a solid block directly below the feet (MOVE-SUPPORTED, the box lowered by
*> 0.01 block collides). A move that rises while claiming the ground in the air is refused by
*> MOVE-PLAYER (core/src/movement.cob) unless the feet are in a climbable block (tag
*> minecraft:climbable: ladders, vines, scaffolding; MOVE-CLIMBING). A step up of a block or a
*> stair, a jump onto a ledge (on-ground 0 while rising) and a climb are therefore never corrected.
*>
*> Entry points:
*>   MOVE-SUPPORTED USING dim, x, y, z (FLOAT-LONG feet position), result out (BINARY-LONG 1 or 0)
*>   MOVE-CLIMBING USING dim, x, y, z (FLOAT-LONG), result out: 1 when the cell of the feet position holds a climbable state by
*>     its kind in CTBSHAPE.cpy BSH-CLIMB (59 section 7.3: the climbable tag, or an open trapdoor above a ladder of its facing)

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-SUPPORTED.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-LOW                 FLOAT-LONG.
 01 WS-HIT                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-RESULT.
     COMPUTE WS-LOW = L-Y - 0.01
     CALL "MOVE-COLLIDES" USING L-DIM L-X WS-LOW L-Z WS-HIT
     MOVE WS-HIT TO L-RESULT
*>   A boat under the feet is ground too (59 section 8.5.4: a move stopped from below by an entity collider sets the ground flag; CC-0134).
     IF L-RESULT = 0
         CALL "BOAT-UNDER-FEET" USING L-DIM L-X L-Y L-Z L-RESULT
     END-IF
     GOBACK.
 END PROGRAM MOVE-SUPPORTED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-CLIMBING.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-BELOW               BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-RESULT.
     MOVE 0 TO L-RESULT
*>   One cell: the block containing the feet position (59 section 7.3).
     COMPUTE WS-BX = FUNCTION INTEGER(L-X)
     COMPUTE WS-BY = FUNCTION INTEGER(L-Y)
     COMPUTE WS-BZ = FUNCTION INTEGER(L-Z)
     CALL "WORLD-GET-BLOCK" USING L-DIM WS-BX WS-BY WS-BZ WS-STATE
     IF BSH-READY = 1 AND WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
*>       BSH-CLIMB (CTBSHAPE.cpy): 1 the climbable tag, 2 scaffolding, 3 ladder, 4 open trapdoor, which climbs when the block
*>       directly below is a ladder whose facing equals the trapdoor's.
         EVALUATE BSH-CLIMB(WS-STATE + 1)
             WHEN 1 THRU 3
                 MOVE 1 TO L-RESULT
             WHEN 4
                 SUBTRACT 1 FROM WS-BY
                 CALL "WORLD-GET-BLOCK" USING L-DIM WS-BX WS-BY WS-BZ WS-BELOW
                 IF WS-BELOW > 0 AND WS-BELOW < BSH-MAX-STATES
                     IF BSH-CLIMB(WS-BELOW + 1) = 3 AND BSH-FACING(WS-BELOW + 1) = BSH-FACING(WS-STATE + 1)
                         MOVE 1 TO L-RESULT
                     END-IF
                 END-IF
         END-EVALUATE
     END-IF
     GOBACK.
 END PROGRAM MOVE-CLIMBING.
