*> Player movement (US3-2, US3-3; data-model §6; docs/protocol/05c 0x1E to 0x21, 0x28 and "Accept
*> Teleportation"; standin-content §3, §10.3 fall distance).
*>
*> Move Player packets are ignored while the connection's last Player Position is not yet accepted
*> (05c: the server ignores movement until a matching Accept Teleportation). A move with a position
*> whose player box would intersect a solid block is refused: the player is sent Player Position at
*> the last valid position (a new teleport id, awaited again). An accepted move stores the position,
*> rotation and on-ground flag, runs the fall step (player-fall.cob), moves the chunk view (CHUNKS-FOLLOW) and the
*> player's entity for the other players (ENTITY-MOVE).
*>
*> Player box (standin §3, cobolcraft:operator): width x height, centred on the feet position
*> horizontally, from the feet y upward. A cell [bx, bx + 1) x [by, by + 1) x [bz, bz + 1) is hit when
*> it overlaps the box with positive volume (touching faces do not overlap; edges within 1e-7 block
*> of a cell face count as touching) and its block state is solid (BLOCKS.cpy SB-SOLID).
*>
*> Fall distance (59 section 12; PLMOTION.cpy PM-FALL-DISTANCE): every Move Player packet runs PLAYER-FALL-STEP with the vertical
*> displacement of the accepted position and the ground flag as accepted: the resets at the position, the accumulation, and on
*> a landing the rule of the block landed on and its damage (HEALTH-DAMAGE, cause fall; a creative player takes none).
*>
*> Exhaustion (17 section 4.9; HUNGER-EXHAUST, core/src/hunger.cob, counts it only for an alive
*> survival player): an accepted move with a position adds 0.1 per block of horizontal distance
*> from the last accepted position (sqrt(dx^2 + dz^2)) while the sprinting flag is set (walking adds
*> nothing) and nothing while flying; a move with on-ground false after one with on-ground true and a
*> higher feet y is a jump and adds 0.05, or 0.2 while sprinting.
*>
*> Sprinting (MOVE-SPRINT, Player Command 0x2A): action 1 START_SPRINTING sets the player's
*> sprinting flag, action 2 STOP_SPRINTING clears it, other actions leave it (data-model §6). A
*> survival player with food of 6 or less cannot start sprinting (17 section 4.9). Death and respawn
*> clear it (core/src/health.cob).
*>
*> Entry points:
*>   MOVE-PLAYER USING connection id, packet id (30 to 33), PLAY-SERVERBOUND
*>   MOVE-SPRINT USING connection id, PLAY-SERVERBOUND
*>   MOVE-ABILITIES USING connection id, flags (BINARY-LONG)
*>   MOVE-COLLIDES USING dim, x, y, z (FLOAT-LONG feet position), hit out (BINARY-LONG 1 or 0)
*>   MOVE-CONTEXT-OF USING player row, BSX-CONTEXT out; MOVE-COLLIDES-PLAYER USING player row, x, y, z, hit out;
*>   MOVE-COLLIDES-CTX USING dim, x, y, z, half width, height, BSX-CONTEXT, hit out

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-COLLIDES-CTX.
*> USING dimension row, feet x, y, z, half width, height (FLOAT-LONG), BSX-CONTEXT, hit out (BINARY-LONG): 1 when a box of that
*> size at that position overlaps a collision shape of the entity's context (BSH-COLL-AT, 59 section 10.6), else 0. The feet height
*> of the context is set to the position checked (data-model section 5).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CITEMS.
 COPY CTBSHAPE.
 COPY CBLOCKS.
 COPY CONTENT.
 01 WS-BLK                 BINARY-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-EPSILON             FLOAT-LONG VALUE 0.0000001.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SBOX.
    05 WS-SB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OX                  FLOAT-LONG.
 01 WS-OY                  FLOAT-LONG.
 01 WS-OZ                  FLOAT-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 COPY CTBSCTX.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-HALF L-HEIGHT BSX-CONTEXT L-HIT.
     MOVE 0 TO L-HIT
     MOVE L-HALF TO WS-HALF
     MOVE L-HEIGHT TO WS-HEIGHT
*>   First cell: floor(low edge + e); last cell: ceil(high edge - e) - 1. The tolerance e (1e-7
*>   block) keeps a face that touches a cell face from counting as an overlap when the edge is not
*>   exactly representable (x + 0.35).
     COMPUTE WS-X0 = FUNCTION INTEGER(L-X - WS-HALF + WS-EPSILON)
     COMPUTE WS-X1 = - FUNCTION INTEGER(WS-EPSILON - (L-X + WS-HALF)) - 1
     COMPUTE WS-Y0 = FUNCTION INTEGER(L-Y + WS-EPSILON)
     COMPUTE WS-Y1 = - FUNCTION INTEGER(WS-EPSILON - (L-Y + WS-HEIGHT)) - 1
     COMPUTE WS-Z0 = FUNCTION INTEGER(L-Z - WS-HALF + WS-EPSILON)
     COMPUTE WS-Z1 = - FUNCTION INTEGER(WS-EPSILON - (L-Z + WS-HALF)) - 1
     COMPUTE WS-B(1) = L-X - WS-HALF
     MOVE L-Y TO WS-B(2)
     COMPUTE WS-B(3) = L-Z - WS-HALF
     COMPUTE WS-B(4) = L-X + WS-HALF
     COMPUTE WS-B(5) = L-Y + WS-HEIGHT
     COMPUTE WS-B(6) = L-Z + WS-HALF
     PERFORM VARYING WS-BY FROM WS-Y0 BY 1 UNTIL WS-BY > WS-Y1 OR L-HIT = 1
         PERFORM VARYING WS-BZ FROM WS-Z0 BY 1 UNTIL WS-BZ > WS-Z1 OR L-HIT = 1
             PERFORM VARYING WS-BX FROM WS-X0 BY 1 UNTIL WS-BX > WS-X1 OR L-HIT = 1
                 CALL "WORLD-GET-BLOCK" USING L-DIM WS-BX WS-BY WS-BZ WS-STATE
*>               The cobolcraft stand-in set has no shapes: its states are full cubes (shape 1) or empty by CB-SOLID, as before the shapes.
                 IF CT-SET-TYPE = CT-TYPE-COBOLCRAFT
                     MOVE CB-S-BLOCK(WS-STATE + 1) TO WS-BLK
                     MOVE CB-SOLID(WS-BLK + 1) TO WS-SHAPE
                     IF WS-SHAPE = 1
                         CALL "BSH-ENSURE-CUBE"
                     END-IF
                 ELSE
*>               The shape by the entity's context (BSH-COLL-AT): its feet are the box bottom (51 section 3.8.5, 59 section 10.6).
                     MOVE L-Y TO BSX-FEET-Y
                     CALL "BSH-COLL-AT" USING WS-STATE WS-BY BSX-CONTEXT WS-SHAPE
                 END-IF
                 IF WS-SHAPE NOT = 0
*>                   The shape of an offset block is moved by its model offset (51 section 1.4): the box moves the other way.
                     CALL "BSH-OFFSET" USING WS-STATE WS-BX WS-BY WS-BZ WS-OX WS-OY WS-OZ
                     COMPUTE WS-SB(1) = WS-B(1) - WS-OX
                     COMPUTE WS-SB(2) = WS-B(2) - WS-OY
                     COMPUTE WS-SB(3) = WS-B(3) - WS-OZ
                     COMPUTE WS-SB(4) = WS-B(4) - WS-OX
                     COMPUTE WS-SB(5) = WS-B(5) - WS-OY
                     COMPUTE WS-SB(6) = WS-B(6) - WS-OZ
                     CALL "BSH-OVERLAPS" USING WS-SHAPE WS-BX WS-BY WS-BZ WS-SBOX L-HIT
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM MOVE-COLLIDES-CTX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-COLLIDES-BOX.
*> USING dimension row, feet x, y, z, half width, height (FLOAT-LONG), hit out (BINARY-LONG): 1 when a box of that
*> size at that position overlaps a solid block, else 0. The context of an entity that does not sneak, has no fall and
*> no leather boots, and that no piston moves.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSCTX.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-HALF L-HEIGHT L-HIT.
     MOVE 0 TO BSX-FALL-DISTANCE BSX-DESCENDING BSX-SNOW-WALKER
     MOVE -1 TO BSX-NOCLIP
     CALL "MOVE-COLLIDES-CTX" USING L-DIM L-X L-Y L-Z L-HALF L-HEIGHT BSX-CONTEXT L-HIT
     GOBACK.
 END PROGRAM MOVE-COLLIDES-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-COLLIDES.
*> USING dimension row, feet x, y, z (FLOAT-LONG), hit out (BINARY-LONG): 1 when the standing player box at
*> that position overlaps a solid block, else 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CITEMS.
 COPY CONTENT.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-HIT.
     COMPUTE WS-HALF = ET-WIDTH-MILLI(CR-OPERATOR + 1) / 2000
     COMPUTE WS-HEIGHT = ET-HEIGHT-MILLI(CR-OPERATOR + 1) / 1000
     CALL "MOVE-COLLIDES-BOX" USING L-DIM L-X L-Y L-Z WS-HALF WS-HEIGHT L-HIT
     GOBACK.
 END PROGRAM MOVE-COLLIDES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-POSE-BOX.
*> USING pose (Pose enum id), half width out, height out (FLOAT-LONG): the player's box in that pose: the row of PLAYER-POSE-BOX
*> (content/src/block-movement.cob; docs/protocol/53 section 2.1, standin-content section 3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-EYE                 FLOAT-LONG.
 LINKAGE SECTION.
 01 L-POSE                 BINARY-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 PROCEDURE DIVISION USING L-POSE L-HALF L-HEIGHT.
     CALL "PLAYER-POSE-BOX" USING L-POSE L-HALF L-HEIGHT WS-EYE
     GOBACK.
 END PROGRAM MOVE-POSE-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-CONTEXT-OF.
*> USING player row, BSX-CONTEXT out: the collision context of the player (data-model section 5; 59 section 10.6): the feet height
*> the player's, descending the sneak state (Player Input shift), the fall distance the server fall distance of the player (PLMOTION.cpy),
*> the snow walker 1 when the feet slot (container slot 36) holds leather boots, no piston move.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY CITEMS.
 01 WS-SLOT                BINARY-LONG VALUE 36.
 01 WS-ITEM                BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-VAR                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 COPY CTBSCTX.
 PROCEDURE DIVISION USING L-ROW BSX-CONTEXT.
     MOVE PL-Y(L-ROW) TO BSX-FEET-Y
     COMPUTE BSX-FALL-DISTANCE = PM-FALL-DISTANCE(L-ROW)
     MOVE PL-SNEAKING(L-ROW) TO BSX-DESCENDING
     MOVE 0 TO BSX-SNOW-WALKER
     MOVE -1 TO BSX-NOCLIP
     CALL "MENU-PLAYER-GET-X" USING L-ROW WS-SLOT WS-ITEM WS-COUNT WS-VAR
     IF WS-COUNT > 0
         IF IT-KEY(WS-ITEM + 1) = "leather_boots" OR IT-KEY(WS-ITEM + 1) = "minecraft:leather_boots"
             MOVE 1 TO BSX-SNOW-WALKER
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MOVE-CONTEXT-OF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-COLLIDES-PLAYER.
*> USING player row, feet x, y, z (FLOAT-LONG), hit out (BINARY-LONG): 1 when the box of the player's pose at that position
*> overlaps a collision shape of the player's context (MOVE-CONTEXT-OF), the fall distance counted to the height checked.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY CTBSCTX.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-HIT.
     CALL "MOVE-CONTEXT-OF" USING L-ROW BSX-CONTEXT
     COMPUTE BSX-FALL-DISTANCE = PM-FALL-DISTANCE(L-ROW) + FUNCTION MAX(0, PL-Y(L-ROW) - L-Y)
     CALL "MOVE-POSE-BOX" USING PL-POSE(L-ROW) WS-HALF WS-HEIGHT
     CALL "MOVE-COLLIDES-CTX" USING PL-DIM(L-ROW) L-X L-Y L-Z WS-HALF WS-HEIGHT BSX-CONTEXT L-HIT
     GOBACK.
 END PROGRAM MOVE-COLLIDES-PLAYER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-COLLIDES-NEW.
*> USING player row, feet x, y, z of a new position (FLOAT-LONG), hit out (BINARY-LONG): 1 when the box of the player's pose at the new
*> position meets a collision shape that its box at the last accepted position (the row's) does not meet (53 section 10.3 rule 7;
*> specs/003-vanilla-movement data-model section 7): a player already inside a block may move within it and out of it, and one
*> that a moving block has reached is not pulled back for it. A boat the player does not ride counts the same way (BOAT-COLLIDES-NEW). The shapes are those of the player's context (MOVE-CONTEXT-OF, the
*> fall distance counted to the height checked); a cell with a moving block record (a moving piston, a shulker box's lid) has the
*> shape of its record (MOVING-SHAPE), which can reach out of its cell, so one cell more is asked all round (51 section 6).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY CBLOCKS.
 COPY CONTENT.
 COPY CTBSHAPE.
 COPY CTBSCTX.
 COPY CTMOVING.
 01 WS-EPSILON             FLOAT-LONG VALUE 0.0000001.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-NOCLIP              BINARY-LONG VALUE -1.
 01 WS-NEW.
    05 WS-N                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OLD.
    05 WS-O                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SBOX.
    05 WS-SB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-OFF-X               FLOAT-LONG.
 01 WS-OFF-Y               FLOAT-LONG.
 01 WS-OFF-Z               FLOAT-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-HIT-NEW             BINARY-LONG.
 01 WS-HIT-OLD             BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-HIT.
     MOVE 0 TO L-HIT
     CALL "MOVE-CONTEXT-OF" USING L-ROW BSX-CONTEXT
     COMPUTE BSX-FALL-DISTANCE = PM-FALL-DISTANCE(L-ROW) + FUNCTION MAX(0, PL-Y(L-ROW) - L-Y)
     MOVE L-Y TO BSX-FEET-Y
     CALL "MOVE-POSE-BOX" USING PL-POSE(L-ROW) WS-HALF WS-HEIGHT
     COMPUTE WS-N(1) = L-X - WS-HALF
     MOVE L-Y TO WS-N(2)
     COMPUTE WS-N(3) = L-Z - WS-HALF
     COMPUTE WS-N(4) = L-X + WS-HALF
     COMPUTE WS-N(5) = L-Y + WS-HEIGHT
     COMPUTE WS-N(6) = L-Z + WS-HALF
     COMPUTE WS-O(1) = PL-X(L-ROW) - WS-HALF
     MOVE PL-Y(L-ROW) TO WS-O(2)
     COMPUTE WS-O(3) = PL-Z(L-ROW) - WS-HALF
     COMPUTE WS-O(4) = PL-X(L-ROW) + WS-HALF
     COMPUTE WS-O(5) = PL-Y(L-ROW) + WS-HEIGHT
     COMPUTE WS-O(6) = PL-Z(L-ROW) + WS-HALF
     COMPUTE WS-X0 = FUNCTION INTEGER(WS-N(1) + WS-EPSILON) - 1
     COMPUTE WS-X1 = FUNCTION INTEGER(WS-N(4) - WS-EPSILON) + 1
     COMPUTE WS-Y0 = FUNCTION INTEGER(WS-N(2) + WS-EPSILON) - 1
     COMPUTE WS-Y1 = FUNCTION INTEGER(WS-N(5) - WS-EPSILON) + 1
     COMPUTE WS-Z0 = FUNCTION INTEGER(WS-N(3) + WS-EPSILON) - 1
     COMPUTE WS-Z1 = FUNCTION INTEGER(WS-N(6) - WS-EPSILON) + 1
     PERFORM VARYING WS-BY FROM WS-Y0 BY 1 UNTIL WS-BY > WS-Y1 OR L-HIT = 1
         PERFORM VARYING WS-BZ FROM WS-Z0 BY 1 UNTIL WS-BZ > WS-Z1 OR L-HIT = 1
             PERFORM VARYING WS-BX FROM WS-X0 BY 1 UNTIL WS-BX > WS-X1 OR L-HIT = 1
                 CALL "WORLD-GET-BLOCK" USING PL-DIM(L-ROW) WS-BX WS-BY WS-BZ WS-STATE
                 MOVE 0 TO WS-SHAPE
                 IF CT-SET-TYPE = CT-TYPE-COBOLCRAFT
*>                   The cobolcraft stand-in set has no shapes: its states are full cubes or empty by CB-SOLID.
                     MOVE CB-S-BLOCK(WS-STATE + 1) TO WS-BLK
                     MOVE CB-SOLID(WS-BLK + 1) TO WS-SHAPE
                     IF WS-SHAPE = 1
                         CALL "BSH-ENSURE-CUBE"
                     END-IF
                 ELSE
                     IF WS-STATE NOT = 0
                         CALL "BSH-COLL-AT" USING WS-STATE WS-BY BSX-CONTEXT WS-SHAPE
                         IF BSH-READY = 1 AND WS-STATE < BSH-MAX-STATES
                             COMPUTE WS-Q = BSH-FLAGS(WS-STATE + 1) / BSH-FLAG-ENTITY
                             IF FUNCTION MOD(WS-Q, 2) = 1 OR BSH-CTX(WS-STATE + 1) = 6 OR BSH-CTX(WS-STATE + 1) = 7
                                 CALL "PLAYER-MOTION-MOVING" USING PL-DIM(L-ROW) WS-BX WS-BY WS-BZ MV-RECORD WS-FOUND
                                 IF WS-FOUND = 1
                                     CALL "MOVING-SHAPE" USING MV-RECORD WS-NOCLIP WS-SHAPE
                                 END-IF
                             END-IF
                         END-IF
                     END-IF
                 END-IF
                 IF WS-SHAPE NOT = 0
                     CALL "BSH-OFFSET" USING WS-STATE WS-BX WS-BY WS-BZ WS-OFF-X WS-OFF-Y WS-OFF-Z
                     MOVE WS-OFF-X TO WS-OFF(1)
                     MOVE WS-OFF-Y TO WS-OFF(2)
                     MOVE WS-OFF-Z TO WS-OFF(3)
                     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                         COMPUTE WS-SB(WS-A) = WS-N(WS-A) - WS-OFF(WS-A)
                         COMPUTE WS-SB(WS-A + 3) = WS-N(WS-A + 3) - WS-OFF(WS-A)
                     END-PERFORM
                     MOVE 0 TO WS-HIT-NEW
                     CALL "BSH-OVERLAPS" USING WS-SHAPE WS-BX WS-BY WS-BZ WS-SBOX WS-HIT-NEW
                     IF WS-HIT-NEW = 1
                         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                             COMPUTE WS-SB(WS-A) = WS-O(WS-A) - WS-OFF(WS-A)
                             COMPUTE WS-SB(WS-A + 3) = WS-O(WS-A + 3) - WS-OFF(WS-A)
                         END-PERFORM
                         MOVE 0 TO WS-HIT-OLD
                         CALL "BSH-OVERLAPS" USING WS-SHAPE WS-BX WS-BY WS-BZ WS-SBOX WS-HIT-OLD
                         IF WS-HIT-OLD = 0
                             MOVE 1 TO L-HIT
                         END-IF
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   A boat that the claimed box enters and the last accepted box did not meet (59 section 8.5.3; boat-dismount.cob).
     IF L-HIT = 0 AND PL-ENTITY-ROW(L-ROW) > 0
         CALL "BOAT-COLLIDES-NEW" USING L-ROW WS-NEW WS-OLD L-HIT
     END-IF
     GOBACK.
 END PROGRAM MOVE-COLLIDES-NEW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-COLLIDES-POSE.
*> USING dimension row, pose, feet x, y, z (FLOAT-LONG), hit out (BINARY-LONG): 1 when the box of the pose overlaps a solid block.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-POSE                 BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-POSE L-X L-Y L-Z L-HIT.
     CALL "MOVE-POSE-BOX" USING L-POSE WS-HALF WS-HEIGHT
     CALL "MOVE-COLLIDES-BOX" USING L-DIM L-X L-Y L-Z WS-HALF WS-HEIGHT L-HIT
     GOBACK.
 END PROGRAM MOVE-COLLIDES-POSE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-PLAYER.
*> USING connection id, packet id (30 Pos, 31 Pos Rot, 32 Rot, 33 Status Only), PLAY-SERVERBOUND
*> (PSB-X to PSB-PITCH as the packet has them, PSB-FLAGS): one Move Player packet, as above.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY RULES.
 COPY PROTO.
 01 WS-READY               PIC 9 VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 128.
 01 WS-ROW                 BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-MOVED               PIC 9.
 01 WS-ON-GROUND           BINARY-LONG.
 01 WS-FALL                FLOAT-LONG.
 01 WS-EGG-TRIGGER          BINARY-LONG.
 01 WS-EGG-CAREFUL          BINARY-LONG.
 01 WS-EGG-PLAYER           BINARY-LONG VALUE 3.
 01 WS-EGG-NOZOMBIE         BINARY-LONG VALUE 0.
 01 WS-EGG-HIT              BINARY-LONG.
 01 WS-OLD-X               FLOAT-LONG.
 01 WS-OLD-Y               FLOAT-LONG.
 01 WS-OLD-Z               FLOAT-LONG.
 01 WS-OLD-ON-GROUND       PIC 9.
 01 WS-EXHAUST             FLOAT-LONG.
 01 WS-RATE                BINARY-LONG.
 01 WS-SUPPORTED           BINARY-LONG.
 01 WS-CLIMBING            BINARY-LONG.
 01 WS-GROUND-FLAG         BINARY-LONG.
 01 WS-KNOWN-X             FLOAT-LONG.
 01 WS-KNOWN-Y             FLOAT-LONG.
 01 WS-KNOWN-Z             FLOAT-LONG.
 LINKAGE SECTION.
 COPY PLAYPKT.
 01 L-ID                   BINARY-LONG.
 01 L-PACKET-ID            BINARY-LONG.
 PROCEDURE DIVISION USING L-ID L-PACKET-ID PLAY-SERVERBOUND.
     MOVE CN-PLAYER(L-ID) TO WS-ROW
*>   While a teleport is unconfirmed (59 section 13.2; 05c): a movement packet more than 20 ticks after the last send causes the
*>   re-send, then only the packet's rotation is taken; its position and flags are discarded.
     IF CN-TELEPORT-ACKED(L-ID) = 0
         CALL "PLAYER-TELEPORT-RESEND" USING WS-ROW
         IF L-PACKET-ID = 31 OR L-PACKET-ID = 32
             MOVE PSB-YAW TO PL-YAW(WS-ROW)
             MOVE PSB-PITCH TO PL-PITCH(WS-ROW)
             IF PL-ENTITY-ROW(WS-ROW) > 0
                 MOVE PL-ON-GROUND(WS-ROW) TO WS-ON-GROUND
                 CALL "ENTITY-MOVE" USING PL-ENTITY-ROW(WS-ROW) PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW)
                     PL-YAW(WS-ROW) PL-PITCH(WS-ROW) WS-ON-GROUND
             END-IF
         END-IF
         GOBACK
     END-IF
*>   A rider's position is its vehicle's (MOB-RIDE-MOVE): its own reports are ignored.
     IF PL-ENTITY-ROW(WS-ROW) > 0 AND EN-VEHICLE(PL-ENTITY-ROW(WS-ROW)) > 0
         GOBACK
     END-IF
     MOVE 0 TO WS-MOVED
     IF L-PACKET-ID = 30 OR L-PACKET-ID = 31
*>       The box of the pose against the shapes of the player's collision context (data-model section 5): refused only when it
*>       meets a block the last accepted box did not meet, moving shapes included (53 section 10.3 rule 7; data-model section 7).
         CALL "MOVE-COLLIDES-NEW" USING WS-ROW PSB-X PSB-Y PSB-Z WS-HIT
*>       A rise that claims the ground (on-ground 1) without support or a climbable block is refused
*>       like a collision (move-check.cob): the endless climb of a client that claims the ground in
*>       the air.
         IF WS-HIT = 0 AND FUNCTION MOD(PSB-FLAGS, 2) = 1 AND PL-MODE(WS-ROW) = 0
                 AND PL-FLYING(WS-ROW) = 0 AND PSB-Y > PL-Y(WS-ROW) + 0.00001
             CALL "MOVE-SUPPORTED" USING PL-DIM(WS-ROW) PSB-X PSB-Y PSB-Z WS-SUPPORTED
             IF WS-SUPPORTED = 0
                 CALL "MOVE-CLIMBING" USING PL-DIM(WS-ROW) PSB-X PSB-Y PSB-Z WS-CLIMBING
                 IF WS-CLIMBING = 0
                     MOVE 1 TO WS-HIT
                 END-IF
             END-IF
         END-IF
         IF WS-HIT = 1
             CALL "PLAYER-TELEPORT-HERE" USING WS-ROW
             GOBACK
         END-IF
         MOVE PL-X(WS-ROW) TO WS-OLD-X
         MOVE PL-Y(WS-ROW) TO WS-OLD-Y
         MOVE PL-Z(WS-ROW) TO WS-OLD-Z
*>       The accepted packet is replayed on the server velocity (59 section 13.5; PLAYER-REPLAY below).
         COMPUTE WS-GROUND-FLAG = FUNCTION MOD(PSB-FLAGS, 2)
         CALL "PLAYER-REPLAY" USING WS-ROW PSB-X PSB-Y PSB-Z WS-GROUND-FLAG
         MOVE PSB-X TO PL-X(WS-ROW)
         MOVE PSB-Y TO PL-Y(WS-ROW)
         MOVE PSB-Z TO PL-Z(WS-ROW)
         MOVE 1 TO WS-MOVED
     END-IF
*>   The known movement (59 section 13.2): the displacement of this accepted packet, zero for one without a position change. It
*>   is stored after the landing's trampling below, whose lift takes the known movement of the previous packet (59 section 13.6).
     MOVE 0 TO WS-KNOWN-X WS-KNOWN-Y WS-KNOWN-Z
     IF WS-MOVED = 1
         COMPUTE WS-KNOWN-X = PL-X(WS-ROW) - WS-OLD-X
         COMPUTE WS-KNOWN-Y = PL-Y(WS-ROW) - WS-OLD-Y
         COMPUTE WS-KNOWN-Z = PL-Z(WS-ROW) - WS-OLD-Z
     END-IF
     IF L-PACKET-ID = 31 OR L-PACKET-ID = 32
         MOVE PSB-YAW TO PL-YAW(WS-ROW)
         MOVE PSB-PITCH TO PL-PITCH(WS-ROW)
     END-IF
     MOVE PL-ON-GROUND(WS-ROW) TO WS-OLD-ON-GROUND
     MOVE FUNCTION MOD(PSB-FLAGS, 2) TO PL-ON-GROUND(WS-ROW)
*>   The claim counts as ground only with support below the feet (move-check.cob). The client's move goes along y first and then x and z
*>   (docs/protocol/18 section 3, Entity.move), so a landing on a step narrower than the stride ends the tick over nothing: the support of the landing is
*>   the column the player left, at the new height. Without it a descent of stairs or an incline never counted as ground and its fall distance added up.
     IF PL-ON-GROUND(WS-ROW) = 1 AND PL-MODE(WS-ROW) = 0
         CALL "MOVE-SUPPORTED" USING PL-DIM(WS-ROW) PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW)
             WS-SUPPORTED
         IF WS-SUPPORTED = 0 AND WS-MOVED = 1
             CALL "MOVE-SUPPORTED" USING PL-DIM(WS-ROW) WS-OLD-X PL-Y(WS-ROW) WS-OLD-Z
                 WS-SUPPORTED
         END-IF
         IF WS-SUPPORTED = 0
             MOVE 0 TO PL-ON-GROUND(WS-ROW)
         END-IF
     END-IF
*>   The vertical displacement of the packet, before a trampled block moves the player (farm-trample.cob).
     MOVE 0 TO WS-FALL
     IF WS-MOVED = 1
         COMPUTE WS-FALL = PL-Y(WS-ROW) - WS-OLD-Y
     END-IF
     IF WS-MOVED = 1
         CALL "CHUNKS-FOLLOW" USING L-ID
     END-IF
     IF PL-ENTITY-ROW(WS-ROW) > 0
         MOVE PL-ON-GROUND(WS-ROW) TO WS-ON-GROUND
         CALL "ENTITY-MOVE" USING PL-ENTITY-ROW(WS-ROW) PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW)
             PL-YAW(WS-ROW) PL-PITCH(WS-ROW) WS-ON-GROUND
*>       A landing on farmland tramples it (29b part 2 section 9.3).
         CALL "FARM-LANDED" USING PL-ENTITY-ROW(WS-ROW)
     END-IF
     MOVE WS-KNOWN-X TO PA-KNOWN-X(WS-ROW)
     MOVE WS-KNOWN-Y TO PA-KNOWN-Y(WS-ROW)
     MOVE WS-KNOWN-Z TO PA-KNOWN-Z(WS-ROW)
     MOVE 1 TO PA-MOVED(WS-ROW)
*>   Exhaustion of sprinting (0.1 per metre; walking costs nothing) and of a jump (17 section 4.9).
     CALL "POSE-UPDATE" USING WS-ROW
     IF WS-MOVED = 1 AND PL-FLYING(WS-ROW) = 0
         IF PL-SPRINTING(WS-ROW) = 1
             COMPUTE WS-EXHAUST = FUNCTION SQRT((PL-X(WS-ROW) - WS-OLD-X) ** 2
                 + (PL-Z(WS-ROW) - WS-OLD-Z) ** 2) * RULE-EXHAUST-SPRINT-MILLI / 1000
             CALL "HUNGER-EXHAUST" USING WS-ROW WS-EXHAUST
         END-IF
         IF WS-OLD-ON-GROUND = 1 AND PL-ON-GROUND(WS-ROW) = 0 AND PL-Y(WS-ROW) > WS-OLD-Y
             MOVE RULE-EXHAUST-JUMP-MILLI TO WS-RATE
             IF PL-SPRINTING(WS-ROW) = 1
                 MOVE RULE-EXHAUST-SPRINT-JUMP-MILLI TO WS-RATE
             END-IF
             COMPUTE WS-EXHAUST = WS-RATE / 1000
             CALL "HUNGER-EXHAUST" USING WS-ROW WS-EXHAUST
         END-IF
     END-IF
*>   A walking or landing player tramples a turtle egg under the feet (29b part 7 section 3; M44-EGG-TRAMPLE).
     IF PL-ON-GROUND(WS-ROW) = 1 AND PL-FLYING(WS-ROW) = 0 AND (PL-MODE(WS-ROW) = 0 OR PL-MODE(WS-ROW) = 2)
         MOVE 1 TO WS-EGG-TRIGGER
         IF WS-OLD-ON-GROUND = 0
             MOVE 2 TO WS-EGG-TRIGGER
         END-IF
         MOVE PL-SNEAKING(WS-ROW) TO WS-EGG-CAREFUL
         CALL "M44-EGG-TRAMPLE" USING PL-DIM(WS-ROW) PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW) WS-EGG-PLAYER WS-EGG-TRIGGER
             WS-EGG-CAREFUL WS-EGG-NOZOMBIE WS-EGG-HIT
     END-IF
*>   A player on the ground on a sculk shrieker sets it off (SculkShriekerBlock.stepOn; the call conditions are not documented: on the ground and not flying, not a spectator).
     IF PL-ON-GROUND(WS-ROW) = 1 AND PL-FLYING(WS-ROW) = 0 AND PL-MODE(WS-ROW) NOT = 3
         CALL "SHRIEKER-STEP-ON" USING WS-ROW
     END-IF
*>   The fall step of the accepted packet (59 section 12; player-fall.cob): the fall distance, the landing rule and its damage.
     MOVE PL-ON-GROUND(WS-ROW) TO WS-ON-GROUND
     CALL "PLAYER-FALL-STEP" USING WS-ROW WS-FALL WS-ON-GROUND
     GOBACK.
 END PROGRAM MOVE-PLAYER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-REPLAY.
*> USING player row, the accepted position x, y, z (FLOAT-LONG), the packet's ground flag (BINARY-LONG): the replay of an accepted
*> Move Player position on the server velocity (59 section 13.5; contracts/motion-engine.md section 4), before the row takes
*> the position. A packet that leaves the ground upward (the server's player on the ground, the flag 0, a rise) jumps the
*> server's player (MOTION-JUMP with the jump held: the ground jump of 59 section 6.2 with the sprint boost). Then MOTION-MOVE
*> from the last position by the packet's displacement as the mover kind "replayed": the collision response and the block speed
*> factor change the velocity; the edge rule clamps the request (53 section 5.1). The motion record ends at the accepted position.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY CTMWORLD.
 01 WS-D.
    05 WS-DX               FLOAT-LONG.
    05 WS-DY               FLOAT-LONG.
    05 WS-DZ               FLOAT-LONG.
 01 WS-KIND                BINARY-LONG VALUE PM-KIND-REPLAYED.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-GROUND               BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-GROUND.
     MOVE PL-X(L-ROW) TO PM-X(L-ROW)
     MOVE PL-Y(L-ROW) TO PM-Y(L-ROW)
     MOVE PL-Z(L-ROW) TO PM-Z(L-ROW)
     COMPUTE WS-DX = L-X - PL-X(L-ROW)
     COMPUTE WS-DY = L-Y - PL-Y(L-ROW)
     COMPUTE WS-DZ = L-Z - PL-Z(L-ROW)
     CALL "PLAYER-MOTION-SYNC" USING L-ROW
     CALL "PLAYER-MOTION-WORLD" USING PL-DIM(L-ROW) MW-WORLD
     IF PM-ON-GROUND(L-ROW) = 1 AND L-GROUND = 0 AND WS-DY > 0
         MOVE 1 TO PM-JUMPING(L-ROW)
         MOVE 0 TO PM-JUMP-DELAY(L-ROW)
         CALL "MOTION-JUMP" USING PM-ENTRY(L-ROW) MW-WORLD
         MOVE 0 TO PM-JUMPING(L-ROW) PM-JUMP-DELAY(L-ROW)
     END-IF
*>   The boats are colliders of the replayed move (59 section 8.5.5; boat-dismount.cob).
     CALL "BOAT-COLLIDERS" USING L-ROW
     CALL "MOTION-MOVE" USING PM-ENTRY(L-ROW) MW-WORLD WS-D WS-KIND
     CALL "MOTION-ENTITIES-CLEAR" USING PL-DIM(L-ROW)
     MOVE L-X TO PM-X(L-ROW)
     MOVE L-Y TO PM-Y(L-ROW)
     MOVE L-Z TO PM-Z(L-ROW)
     GOBACK.
 END PROGRAM PLAYER-REPLAY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-ABILITIES.
*> USING connection id, flags (BINARY-LONG, the signed Byte of 05c 0x28): flying (0x02) is accepted
*> only from a creative player (US3-3). A survival player's request is refused: flying stays off and
*> the player is sent its Player Abilities again (09 §3.2: flags 0x00).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-ID                   BINARY-LONG.
 01 L-FLAGS                BINARY-LONG.
 PROCEDURE DIVISION USING L-ID L-FLAGS.
     MOVE CN-PLAYER(L-ID) TO WS-ROW
     IF PL-MODE(WS-ROW) = 1
         MOVE 0 TO PL-FLYING(WS-ROW)
         IF FUNCTION MOD(L-FLAGS, 4) >= 2
             MOVE 1 TO PL-FLYING(WS-ROW)
         END-IF
         GOBACK
     END-IF
     MOVE 0 TO PL-FLYING(WS-ROW)
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PLAY-ABILITIES-BUILD" USING PL-MODE(WS-ROW) PL-FLYING(WS-ROW) PB-BUFFER
     CALL "CORE-SEND" USING L-ID PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM MOVE-ABILITIES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVE-SPRINT.
*> USING connection id, PLAY-SERVERBOUND (a decoded Player Command 0x2A): action 0 (STOP_SLEEPING) wakes a sleeping player, action 1 sets the
*> sprinting flag (not for a survival player whose food is 6 or less), action 2 clears it, action 3 (START_RIDING_JUMP, the strength in
*> PSB-DATA) jumps the mount the player rides (M44-RIDING-JUMP), action 6 (START_FALL_FLYING) starts an elytra glide (RANGED-GLIDE-START), any other action is ignored.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 01 WS-JUMPED              BINARY-LONG.
 LINKAGE SECTION.
 COPY PLAYPKT.
 01 L-ID                   BINARY-LONG.
 PROCEDURE DIVISION USING L-ID PLAY-SERVERBOUND.
*>   STOP_SLEEPING (action 0): the player gets out of the bed (stopSleepInBed, 33 section 5.3; core/src/sleep-bed.cob).
     IF PSB-ACTION = 0
         CALL "SLEEP-WAKE" USING CN-PLAYER(L-ID)
     END-IF
     IF PSB-ACTION = 1 AND (PL-MODE(CN-PLAYER(L-ID)) = 1
             OR PL-FOOD(CN-PLAYER(L-ID)) > RULE-SPRINT-FOOD)
         MOVE 1 TO PL-SPRINTING(CN-PLAYER(L-ID))
     END-IF
     IF PSB-ACTION = 2
         MOVE 0 TO PL-SPRINTING(CN-PLAYER(L-ID))
     END-IF
*>   START_RIDING_JUMP (action 3): the strength 0 to 100 in the data jumps the mount (M44-RIDING-JUMP).
     IF PSB-ACTION = 3
         CALL "M44-RIDING-JUMP" USING CN-PLAYER(L-ID) PSB-DATA WS-JUMPED
     END-IF
*>   OPEN_INVENTORY (action 5): the rider of a mount opens its mount screen (40-6 section 3.1, core/src/mob-mount-screen.cob).
     IF PSB-ACTION = 5
         CALL "MNT-RIDER-OPEN" USING CN-PLAYER(L-ID) WS-JUMPED
     END-IF
*>   START_FALL_FLYING (action 6): the glide of an elytra (ranged-glide.cob).
     IF PSB-ACTION = 6
         CALL "RANGED-GLIDE-START" USING CN-PLAYER(L-ID)
     END-IF
     CALL "POSE-UPDATE" USING CN-PLAYER(L-ID)
     GOBACK.
 END PROGRAM MOVE-SPRINT.
