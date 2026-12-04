*> End gateways (docs/protocol/38-end.md section 8, 39-portals.md section 7.6, 31-block-entities-5 section 4): a block entity per end_gateway block with its age,
*> teleport cooldown, exit position and ExactTeleport (ENDGATEWAY.cpy), the 40-tick cooldown and the teleport of a player whose box touches the block (the whole cell).
*> The exit and ExactTeleport of an entity are kept in the block entity of the chunk as well (BESTATE.cpy type 22: XI 2 exit set, 3 to 5 the position, 6 exact), which the
*> chunk saves as exit_portal and ExactTeleport: END-GATEWAY-STORE writes them there, and the entity of a gateway block the core meets for the first time takes them from
*> there (a loaded exit outside the spawnable bounds is dropped, 4.4a item 1). A block whose block entity holds no exit is a gateway of the dragon fight when it stands at
*> one of the fight's 20 positions (21 section 6.4.5: end_gateway_delayed, no exit, not exact), else a return gateway of the generator of a world saved before the exits were
*> kept in the block entity (end_gateway_return: exit (100, 50, 0), exact, 38 section 8). A gateway of the End without an exit finds one on its first use (4.4 step 1,
*> END-GATEWAY-SEARCH): the outer island along its direction, an island made when there is none, the return gateway ten above the tallest block there. The search reads
*> through WORLD-GET-BLOCK, which generates a missing chunk of the End where it stands (WORLD-GET-DEFER defers only chunks of the standard pipeline), so the chunks of the
*> arrival exist before the player moves (4.4a item 5). The player moves by the same-dimension DIM-SWITCH (a Respawn and the data a dimension switch sends, no sound, the
*> rotation kept: relative DELTA and ROTATION, 7.6).
*>
*> Entry points:
*>   END-GATEWAY-IDS                                    the ids of end_gateway and bedrock, resolved again when CB-EPOCH changes
*>   END-GATEWAY-FIND USING dim, x, y, z, row out       the entity at a position (0 when the block there is not an end_gateway; it is created on first use)
*>   END-GATEWAY-SET USING dim, x, y, z, flags (1 exit present, 2 exact), exit x, y, z: the entity of a gateway the generator placed (feature end_gateway with an exit, 35-7 10.4): the row
*>                                                      is found or made without reading the block and given the exit and the flag (setExitPosition)
*>   END-GATEWAY-EXIT USING row, x, y, z out (FLOAT-LONG), found out   getPortalPosition: the bottom centre of the exit (exact), else of findExitPosition (4.4); a gateway
*>                                                      of the End without an exit searches one first (END-GATEWAY-SEARCH)
*>   END-GATEWAY-RESET                                  no entity is left (WORLD-RESET: another world is opened)
*>   END-GATEWAY-DELAYED USING dim, x, y, z, flag out   1 when the position is one of the 20 gateway positions of the dragon fight in the End
*>   END-GATEWAY-STORE USING row                        the row's exit and ExactTeleport go to the block entity of the chunk (setChanged)
*>   END-GATEWAY-FULL USING state, flag out             1 when the state's collision shape is the full cube
*>   END-GATEWAY-TALLEST USING dim, x, y, z, radius, flag, x, y, z out   findTallestBlock (4.4)
*>   END-GATEWAY-EMPTY USING dim, chunk x, chunk z, flag out   1 when the chunk (generated first) holds no block
*>   END-GATEWAY-SPAWN USING dim, chunk x, chunk z, found out, x, y, z out   findValidSpawnInChunk (4.4, 4.4a item 6)
*>   END-GATEWAY-PRELOAD USING dim, x, z, reach         the chunks a placement near (x, z) touches and their neighbours exist before it
*>   END-GATEWAY-ISLAND USING dim, x, y, z              the end_island of the search, drawn from the Java LCG seeded with the packed position (4.4a item 3)
*>   END-GATEWAY-SEARCH USING row                       4.4 step 1: findOrCreateValidTeleportPos, the return gateway ten above it, setExitPosition
*>   END-GATEWAY-TICK                                   portalTick of every entity: age, cooldown, the attention interval 2400
*>   END-GATEWAY-PLAYER USING player row                a player's box inside a gateway block: the cooldown, the teleport

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-IDS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CBLOCKS.
 COPY ENDGATEWAY.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 PROCEDURE DIVISION.
     IF EG-EPOCH = CB-EPOCH
         GOBACK
     END-IF
     MOVE CB-EPOCH TO EG-EPOCH
     MOVE -1 TO EG-S-GATEWAY EG-S-BEDROCK
     MOVE "end_gateway" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS EG-S-GATEWAY
     MOVE "bedrock" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS EG-S-BEDROCK
     GOBACK.
 END PROGRAM END-GATEWAY-IDS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-FIND.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENDGATEWAY.
 COPY BESTATE.
 01 WS-I                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-BE                  BINARY-LONG.
 01 WS-KNOWN               BINARY-LONG.
 01 WS-DELAYED             BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-ROW.
     MOVE 0 TO L-ROW
     CALL "END-GATEWAY-IDS"
     CALL "WORLD-GET-BLOCK" USING L-DIM L-X L-Y L-Z WS-STATE
     IF EG-S-GATEWAY < 0 OR WS-STATE NOT = EG-S-GATEWAY
         GOBACK
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EG-COUNT
         IF EG-DIM(WS-I) = L-DIM AND EG-X(WS-I) = L-X AND EG-Y(WS-I) = L-Y AND EG-Z(WS-I) = L-Z
             MOVE WS-I TO L-ROW
         END-IF
     END-PERFORM
     IF L-ROW = 0 AND EG-COUNT < EG-MAX
         ADD 1 TO EG-COUNT
         MOVE EG-COUNT TO L-ROW
         INITIALIZE EG-ROW(L-ROW)
         MOVE L-DIM TO EG-DIM(L-ROW)
         MOVE L-X TO EG-X(L-ROW)
         MOVE L-Y TO EG-Y(L-ROW)
         MOVE L-Z TO EG-Z(L-ROW)
         MOVE 0 TO WS-KNOWN
         CALL "BE-FIND" USING L-DIM L-X L-Y L-Z WS-BE
         IF WS-BE > 0
             IF BE-TYPE(WS-BE) = 22 AND BE-XI(WS-BE, 2) = 1
*>               the exit the chunk kept; one outside the spawnable bounds is dropped (4.4a item 1), ExactTeleport is taken as stored
                 MOVE 1 TO WS-KNOWN
                 MOVE BE-XI(WS-BE, 6) TO EG-EXACT(L-ROW)
                 IF BE-XI(WS-BE, 3) >= -30000000 AND BE-XI(WS-BE, 3) < 30000000 AND BE-XI(WS-BE, 5) >= -30000000 AND BE-XI(WS-BE, 5) < 30000000
                         AND BE-XI(WS-BE, 4) >= -20000000 AND BE-XI(WS-BE, 4) < 20000000
                     MOVE 1 TO EG-HAS-EXIT(L-ROW)
                     MOVE BE-XI(WS-BE, 3) TO EG-EXIT-X(L-ROW)
                     MOVE BE-XI(WS-BE, 4) TO EG-EXIT-Y(L-ROW)
                     MOVE BE-XI(WS-BE, 5) TO EG-EXIT-Z(L-ROW)
                 END-IF
             END-IF
         END-IF
         IF WS-KNOWN = 0
             CALL "END-GATEWAY-DELAYED" USING L-DIM L-X L-Y L-Z WS-DELAYED
             IF WS-DELAYED = 0
                 MOVE 1 TO EG-HAS-EXIT(L-ROW) EG-EXACT(L-ROW)
                 MOVE 100 TO EG-EXIT-X(L-ROW)
                 MOVE 50 TO EG-EXIT-Y(L-ROW)
                 MOVE 0 TO EG-EXIT-Z(L-ROW)
             END-IF
         END-IF
     END-IF
     GOBACK.
 END PROGRAM END-GATEWAY-FIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-SET.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENDGATEWAY.
 01 WS-I                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-FLAGS                BINARY-LONG.
 01 L-EX                   BINARY-LONG.
 01 L-EY                   BINARY-LONG.
 01 L-EZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-FLAGS L-EX L-EY L-EZ.
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EG-COUNT
         IF EG-DIM(WS-I) = L-DIM AND EG-X(WS-I) = L-X AND EG-Y(WS-I) = L-Y AND EG-Z(WS-I) = L-Z
             MOVE WS-I TO WS-ROW
         END-IF
     END-PERFORM
     IF WS-ROW = 0 AND EG-COUNT < EG-MAX
         ADD 1 TO EG-COUNT
         MOVE EG-COUNT TO WS-ROW
         INITIALIZE EG-ROW(WS-ROW)
         MOVE L-DIM TO EG-DIM(WS-ROW)
         MOVE L-X TO EG-X(WS-ROW)
         MOVE L-Y TO EG-Y(WS-ROW)
         MOVE L-Z TO EG-Z(WS-ROW)
     END-IF
     IF WS-ROW > 0
         IF FUNCTION MOD(L-FLAGS, 2) = 1
             MOVE 1 TO EG-HAS-EXIT(WS-ROW)
             MOVE L-EX TO EG-EXIT-X(WS-ROW)
             MOVE L-EY TO EG-EXIT-Y(WS-ROW)
             MOVE L-EZ TO EG-EXIT-Z(WS-ROW)
         ELSE
             MOVE 0 TO EG-HAS-EXIT(WS-ROW)
         END-IF
         IF L-FLAGS >= 2
             MOVE 1 TO EG-EXACT(WS-ROW)
         ELSE
             MOVE 0 TO EG-EXACT(WS-ROW)
         END-IF
         CALL "END-GATEWAY-STORE" USING WS-ROW
     END-IF
     GOBACK.
 END PROGRAM END-GATEWAY-SET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-EXIT.
*> getPortalPosition (31-5 section 4.4, 4.4a item 2): a gateway of the End without an exit searches one first (step 1), and the same call goes on: the bottom centre of an
*> exact exit, else of findExitPosition: findTallestBlock at the exit raised by 2 with radius 5 and flag false, the result raised by 1 (nothing found keeps the input
*> cell, so the player arrives three above the exit). Returns 0 in L-FOUND when the entity has no exit (a gateway outside the End, or a full gateway table).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 COPY ENDGATEWAY.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-BEST-X              BINARY-LONG.
 01 WS-BEST-Y              BINARY-LONG.
 01 WS-BEST-Z              BINARY-LONG.
 01 WS-RADIUS              BINARY-LONG VALUE 5.
 01 WS-FLAG                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-FOUND                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-FOUND.
     IF EG-HAS-EXIT(L-ROW) = 0 AND EG-DIM(L-ROW) = DIM-STANDARD-END
         CALL "END-GATEWAY-SEARCH" USING L-ROW
     END-IF
     MOVE EG-HAS-EXIT(L-ROW) TO L-FOUND
     IF L-FOUND = 0
         GOBACK
     END-IF
     IF EG-EXACT(L-ROW) = 1
         COMPUTE L-X = EG-EXIT-X(L-ROW) + 0.5
         MOVE EG-EXIT-Y(L-ROW) TO L-Y
         COMPUTE L-Z = EG-EXIT-Z(L-ROW) + 0.5
         GOBACK
     END-IF
     MOVE EG-EXIT-X(L-ROW) TO WS-X
     COMPUTE WS-Y = EG-EXIT-Y(L-ROW) + 2
     MOVE EG-EXIT-Z(L-ROW) TO WS-Z
     CALL "END-GATEWAY-TALLEST" USING EG-DIM(L-ROW) WS-X WS-Y WS-Z WS-RADIUS WS-FLAG WS-BEST-X WS-BEST-Y WS-BEST-Z
     COMPUTE L-X = WS-BEST-X + 0.5
     COMPUTE L-Y = WS-BEST-Y + 1
     COMPUTE L-Z = WS-BEST-Z + 0.5
     GOBACK.
 END PROGRAM END-GATEWAY-EXIT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-TICK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENDGATEWAY.
 01 WS-I                   BINARY-LONG.
 01 WS-COOLDOWN-TICKS      BINARY-LONG VALUE 40.
 PROCEDURE DIVISION.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EG-COUNT
         ADD 1 TO EG-AGE(WS-I)
         IF EG-COOLDOWN(WS-I) > 0
             SUBTRACT 1 FROM EG-COOLDOWN(WS-I)
         ELSE
             IF FUNCTION MOD(EG-AGE(WS-I), 2400) = 0
                 MOVE WS-COOLDOWN-TICKS TO EG-COOLDOWN(WS-I)
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM END-GATEWAY-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-PLAYER.
*> entityInside (7.6): a player (not a spectator) whose box (0.6 x 1.8) touches an end_gateway block that is not cooling down starts the gateway's own cooldown of 40
*> ticks; she moves to the exit when her own portal cooldown (END-TRAVEL, ET-COOLDOWN) is 0, and her cooldown is 10 ticks either way.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY ENDTRAVEL.
 COPY ENDGATEWAY.
 01 WS-MIN-X               BINARY-LONG.
 01 WS-MAX-X               BINARY-LONG.
 01 WS-MIN-Y               BINARY-LONG.
 01 WS-MAX-Y               BINARY-LONG.
 01 WS-MIN-Z               BINARY-LONG.
 01 WS-MAX-Z               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-GATE                BINARY-LONG.
 01 WS-EPS                 FLOAT-LONG VALUE 0.00001.
 01 WS-F                   FLOAT-LONG.
 01 WS-TX                  FLOAT-LONG.
 01 WS-TY                  FLOAT-LONG.
 01 WS-TZ                  FLOAT-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-DONE                BINARY-LONG.
 01 WS-DEST                BINARY-LONG.
 01 WS-COOLDOWN            BINARY-LONG VALUE 10.
 01 WS-GATE-COOLDOWN       BINARY-LONG VALUE 40.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     IF PL-MODE(L-ROW) = 3
         GOBACK
     END-IF
     COMPUTE WS-F = PL-X(L-ROW) - 0.3 + WS-EPS
     COMPUTE WS-MIN-X = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = PL-X(L-ROW) + 0.3 - WS-EPS
     COMPUTE WS-MAX-X = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = PL-Y(L-ROW) + WS-EPS
     COMPUTE WS-MIN-Y = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = PL-Y(L-ROW) + 1.8 - WS-EPS
     COMPUTE WS-MAX-Y = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = PL-Z(L-ROW) - 0.3 + WS-EPS
     COMPUTE WS-MIN-Z = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = PL-Z(L-ROW) + 0.3 - WS-EPS
     COMPUTE WS-MAX-Z = FUNCTION INTEGER(WS-F)
     MOVE 0 TO WS-DONE
     PERFORM VARYING WS-X FROM WS-MIN-X BY 1 UNTIL WS-X > WS-MAX-X
         PERFORM VARYING WS-BY FROM WS-MIN-Y BY 1 UNTIL WS-BY > WS-MAX-Y
             PERFORM VARYING WS-Z FROM WS-MIN-Z BY 1 UNTIL WS-Z > WS-MAX-Z
                 IF WS-DONE = 0
                     CALL "END-GATEWAY-FIND" USING PL-DIM(L-ROW) WS-X WS-BY WS-Z WS-GATE
                     IF WS-GATE > 0 AND EG-COOLDOWN(WS-GATE) = 0
                         MOVE 1 TO WS-DONE
                         MOVE WS-GATE-COOLDOWN TO EG-COOLDOWN(WS-GATE)
                         IF ET-COOLDOWN(L-ROW) > 0
                             MOVE WS-COOLDOWN TO ET-COOLDOWN(L-ROW)
                         ELSE
                             MOVE WS-COOLDOWN TO ET-COOLDOWN(L-ROW)
*>                           the destination is asked for when she transfers (7.6 getPortalDestination): a gateway without an exit searches one now
                             CALL "END-GATEWAY-EXIT" USING WS-GATE WS-TX WS-TY WS-TZ WS-FOUND
                             IF WS-FOUND = 1
                                 MOVE PL-DIM(L-ROW) TO WS-DEST
                                 CALL "DIM-SWITCH" USING L-ROW WS-DEST WS-TX WS-TY WS-TZ
                             END-IF
                         END-IF
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM END-GATEWAY-PLAYER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-RESET.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENDGATEWAY.
 PROCEDURE DIVISION.
     MOVE 0 TO EG-COUNT
     GOBACK.
 END PROGRAM END-GATEWAY-RESET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-DELAYED.
*> The gateway positions of the dragon fight (21 section 6.4.5): index n of 0 to 19 gives (floor(96 cos a), 75, floor(96 sin a)), a = 2 (-pi + 0.15707963 n).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 01 WS-N                   BINARY-LONG.
 01 WS-A                   FLOAT-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-FLAG.
     MOVE 0 TO L-FLAG
     IF L-DIM NOT = DIM-STANDARD-END OR L-Y NOT = 75
         GOBACK
     END-IF
     PERFORM VARYING WS-N FROM 0 BY 1 UNTIL WS-N > 19
         COMPUTE WS-A = 2 * (0 - FUNCTION PI + 0.15707963 * WS-N)
         COMPUTE WS-X = FUNCTION INTEGER(96 * FUNCTION COS(WS-A))
         COMPUTE WS-Z = FUNCTION INTEGER(96 * FUNCTION SIN(WS-A))
         IF WS-X = L-X AND WS-Z = L-Z
             MOVE 1 TO L-FLAG
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM END-GATEWAY-DELAYED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-STORE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENDGATEWAY.
 COPY BESTATE.
 01 WS-BE                  BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "BE-FIND" USING EG-DIM(L-ROW) EG-X(L-ROW) EG-Y(L-ROW) EG-Z(L-ROW) WS-BE
     IF WS-BE > 0
         IF BE-TYPE(WS-BE) = 22
             MOVE EG-HAS-EXIT(L-ROW) TO BE-XI(WS-BE, 2)
             MOVE EG-EXIT-X(L-ROW) TO BE-XI(WS-BE, 3)
             MOVE EG-EXIT-Y(L-ROW) TO BE-XI(WS-BE, 4)
             MOVE EG-EXIT-Z(L-ROW) TO BE-XI(WS-BE, 5)
             MOVE EG-EXACT(L-ROW) TO BE-XI(WS-BE, 6)
             CALL "BE-MARK-CHUNK" USING WS-BE
         END-IF
     END-IF
     GOBACK.
 END PROGRAM END-GATEWAY-STORE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-FULL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SHAPE               BINARY-LONG.
 LINKAGE SECTION.
 01 L-STATE                BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-STATE L-FLAG.
     MOVE 0 TO L-FLAG
     IF L-STATE NOT = 0
         CALL "BSH-COLL-ID" USING L-STATE WS-SHAPE
         IF WS-SHAPE = 1
             MOVE 1 TO L-FLAG
         END-IF
     END-IF
     GOBACK.
 END PROGRAM END-GATEWAY-FULL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-TALLEST.
*> findTallestBlock (31-5 section 4.4, 4.4a item 4): the columns dx (outer) and dz (inner) of -radius to radius, the column (0, 0) left out when the flag is 0. Each
*> column is read from the top of the dimension down while y is above the best found so far (above the lowest y when there is none, so the lowest y is never read). The
*> first cell whose collision shape is the full cube is taken, unless the flag is 0 and it is bedrock (the scan then goes on down); a taken cell is the new best and ends
*> its column. Nothing taken: the input position.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 COPY ENDGATEWAY.
 01 WS-LOW                 BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-FLOOR               BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FULL                BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-RADIUS               BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 01 L-OX                   BINARY-LONG.
 01 L-OY                   BINARY-LONG.
 01 L-OZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-RADIUS L-FLAG L-OX L-OY L-OZ.
     CALL "END-GATEWAY-IDS"
     MOVE L-X TO L-OX
     MOVE L-Y TO L-OY
     MOVE L-Z TO L-OZ
     MOVE DM-MIN-Y(L-DIM) TO WS-FLOOR
     COMPUTE WS-TOP = DM-MIN-Y(L-DIM) + DM-HEIGHT(L-DIM) - 1
     COMPUTE WS-LOW = 0 - L-RADIUS
     PERFORM VARYING WS-DX FROM WS-LOW BY 1 UNTIL WS-DX > L-RADIUS
         PERFORM VARYING WS-DZ FROM WS-LOW BY 1 UNTIL WS-DZ > L-RADIUS
             IF L-FLAG = 1 OR WS-DX NOT = 0 OR WS-DZ NOT = 0
                 COMPUTE WS-X = L-X + WS-DX
                 COMPUTE WS-Z = L-Z + WS-DZ
                 PERFORM VARYING WS-Y FROM WS-TOP BY -1 UNTIL WS-Y <= WS-FLOOR
                     CALL "WORLD-GET-BLOCK" USING L-DIM WS-X WS-Y WS-Z WS-STATE
                     CALL "END-GATEWAY-FULL" USING WS-STATE WS-FULL
                     IF WS-FULL = 1 AND (L-FLAG = 1 OR WS-STATE NOT = EG-S-BEDROCK)
                         MOVE WS-X TO L-OX
                         MOVE WS-Y TO L-OY
                         MOVE WS-Z TO L-OZ
                         MOVE WS-Y TO WS-FLOOR
                     END-IF
                 END-PERFORM
             END-IF
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM END-GATEWAY-TALLEST.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-EMPTY.
*> isChunkEmpty (4.4, 4.4a item 5): the chunk is loaded or generated first (WORLD-CHUNK-LOAD), then it is empty when no cell of it holds a block.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CELLS.
 01 WS-ROW                 BINARY-LONG.
 01 WS-CELLS               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-FLAG.
     CALL "WORLD-CHUNK-LOAD" USING L-DIM L-CX L-CZ WS-ROW
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW)
     COMPUTE WS-CELLS = DM-HEIGHT(L-DIM) * 256
     MOVE 1 TO L-FLAG
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-CELLS OR L-FLAG = 0
         IF CE-STATE(WS-I) NOT = 0
             MOVE 0 TO L-FLAG
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM END-GATEWAY-EMPTY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-SPAWN.
*> findValidSpawnInChunk (4.4, 4.4a item 6): the cells of the chunk from y 30 up, x fastest, then y, then z (35-7 section 2.1); a candidate is an end_stone cell whose two
*> cells above are not full cubes; the best is the one whose centre is nearest to (0, 0, 0), y included, the earlier one of equals (four times the squared distance is
*> compared, in whole numbers). The cells above the highest block of the chunk are air and hold no candidate, so the scan runs to the top of the dimension.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 01 WS-KEY                 PIC X(112) VALUE "end_stone".
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-STONE               BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FULL1               BINARY-LONG.
 01 WS-FULL2               BINARY-LONG.
 01 WS-D                   BINARY-DOUBLE.
 01 WS-BEST                BINARY-DOUBLE.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-FOUND                BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-FOUND L-X L-Y L-Z.
     MOVE 0 TO L-FOUND
     MOVE -1 TO WS-STONE
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STONE
     COMPUTE WS-TOP = DM-MIN-Y(L-DIM) + DM-HEIGHT(L-DIM) - 1
     PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 15
         PERFORM VARYING WS-Y FROM 30 BY 1 UNTIL WS-Y > WS-TOP
             PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
                 COMPUTE WS-BX = L-CX * 16 + WS-X
                 COMPUTE WS-BZ = L-CZ * 16 + WS-Z
                 CALL "WORLD-GET-BLOCK" USING L-DIM WS-BX WS-Y WS-BZ WS-STATE
                 IF WS-STATE = WS-STONE
                     COMPUTE WS-Y1 = WS-Y + 1
                     CALL "WORLD-GET-BLOCK" USING L-DIM WS-BX WS-Y1 WS-BZ WS-STATE
                     CALL "END-GATEWAY-FULL" USING WS-STATE WS-FULL1
                     ADD 1 TO WS-Y1
                     CALL "WORLD-GET-BLOCK" USING L-DIM WS-BX WS-Y1 WS-BZ WS-STATE
                     CALL "END-GATEWAY-FULL" USING WS-STATE WS-FULL2
                     IF WS-FULL1 = 0 AND WS-FULL2 = 0
                         COMPUTE WS-D = (2 * WS-BX + 1) * (2 * WS-BX + 1) + (2 * WS-Y + 1) * (2 * WS-Y + 1) + (2 * WS-BZ + 1) * (2 * WS-BZ + 1)
                         IF L-FOUND = 0 OR WS-D < WS-BEST
                             MOVE 1 TO L-FOUND
                             MOVE WS-D TO WS-BEST
                             MOVE WS-BX TO L-X
                             MOVE WS-Y TO L-Y
                             MOVE WS-BZ TO L-Z
                         END-IF
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM END-GATEWAY-SPAWN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-PRELOAD.
*> USING dim, x, z, reach: the chunks of the columns within reach of (x, z) and the chunks round them are loaded or generated. A block set in a chunk lights the chunk
*> first, which generates its eight neighbours (WORLD-CHUNK); the End's generator places its features with the programs that place the gateway and the island (END-PUT),
*> which are not recursive, so those chunks are made before anything is placed.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-F                   FLOAT-LONG.
 01 WS-CX0                 BINARY-LONG.
 01 WS-CX1                 BINARY-LONG.
 01 WS-CZ0                 BINARY-LONG.
 01 WS-CZ1                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-REACH                BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Z L-REACH.
     COMPUTE WS-F = (L-X - L-REACH) / 16
     COMPUTE WS-CX0 = FUNCTION INTEGER(WS-F) - 1
     COMPUTE WS-F = (L-X + L-REACH) / 16
     COMPUTE WS-CX1 = FUNCTION INTEGER(WS-F) + 1
     COMPUTE WS-F = (L-Z - L-REACH) / 16
     COMPUTE WS-CZ0 = FUNCTION INTEGER(WS-F) - 1
     COMPUTE WS-F = (L-Z + L-REACH) / 16
     COMPUTE WS-CZ1 = FUNCTION INTEGER(WS-F) + 1
     PERFORM VARYING WS-CX FROM WS-CX0 BY 1 UNTIL WS-CX > WS-CX1
         PERFORM VARYING WS-CZ FROM WS-CZ0 BY 1 UNTIL WS-CZ > WS-CZ1
             CALL "WORLD-CHUNK-LOAD" USING L-DIM WS-CX WS-CZ WS-ROW
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM END-GATEWAY-PRELOAD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-ISLAND.
*> The end_island of the search (4.4 step 3, 4.4a item 3; 35-7 section 10.1): the Java LCG (10 section 2.6) seeded with the packed long of the island position (00 section
*> 4.1: x in the top 26 bits, z in the next 26, y in the low 12; the seeding keeps the low 48 bits, so the low 10 bits of x, z and y take part). The radius is nextInt(3) + 4;
*> a layer of end_stone per step down while the radius is above 0.5, the radius less nextInt(2) + 0.5 after each (radii are kept in halves).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SEED                BINARY-DOUBLE UNSIGNED.
 01 WS-STATE               BINARY-DOUBLE UNSIGNED.
 01 WS-P38                 BINARY-DOUBLE UNSIGNED VALUE 274877906944.
 01 WS-XLOW                BINARY-DOUBLE UNSIGNED.
 01 WS-ZLOW                BINARY-DOUBLE UNSIGNED.
 01 WS-YLOW                BINARY-DOUBLE UNSIGNED.
 01 WS-THREE               BINARY-LONG VALUE 3.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-D                   BINARY-LONG.
 01 WS-HALVES              BINARY-LONG.
 01 WS-R                   FLOAT-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-MODE                BINARY-LONG VALUE 2.
 01 WS-COUNT               BINARY-LONG.
 01 WS-REACH               BINARY-LONG VALUE 7.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z.
     COMPUTE WS-XLOW = FUNCTION MOD(L-X, 1024)
     COMPUTE WS-ZLOW = FUNCTION MOD(L-Z, 67108864)
     COMPUTE WS-YLOW = FUNCTION MOD(L-Y, 4096)
     COMPUTE WS-SEED = WS-XLOW * WS-P38 + WS-ZLOW * 4096 + WS-YLOW
     CALL "END-GATEWAY-PRELOAD" USING L-DIM L-X L-Z WS-REACH
     CALL "JRAND-SET-SEED" USING WS-STATE WS-SEED
     CALL "JRAND-NEXT-INT-BOUND" USING WS-STATE WS-THREE WS-D
     COMPUTE WS-HALVES = 2 * WS-D + 8
     MOVE L-Y TO WS-Y
     PERFORM UNTIL WS-HALVES <= 1
         COMPUTE WS-R = WS-HALVES / 2
         CALL "END-ISLAND-LAYER" USING WS-MODE L-DIM L-X WS-Y L-Z WS-R WS-COUNT
         CALL "JRAND-NEXT-INT-BOUND" USING WS-STATE WS-TWO WS-D
         COMPUTE WS-HALVES = WS-HALVES - 2 * WS-D - 1
         SUBTRACT 1 FROM WS-Y
     END-PERFORM
     GOBACK.
 END PROGRAM END-GATEWAY-ISLAND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. END-GATEWAY-SEARCH.
*> 4.4 step 1 of getPortalPosition for the gateway of a row (4.4a items 2 to 5). The tentative vector: the unit vector of (x, 0, z) of the gateway (the zero vector for a
*> gateway at x 0, z 0) times 1024; back by 16 along it while the chunk there is not empty, at most 16 steps, then forward by 16 while it is empty, at most 16 steps
*> (END-GATEWAY-EMPTY generates a chunk that is missing). The spawn of that chunk (END-GATEWAY-SPAWN), else an island at (floor(v.x + 0.5), 75, floor(v.z + 0.5)); the
*> tallest block within 16 of it, the middle column and bedrock included; ten above that the return gateway (35-7 section 10.4) whose exit is this gateway, not exact;
*> that position is this gateway's exit from now on (its exact flag is kept), in the entity and in the block entity of the chunk.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENDGATEWAY.
 01 WS-DIM                 BINARY-LONG.
 01 WS-GX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-GZ                  BINARY-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-UX                  FLOAT-LONG.
 01 WS-UZ                  FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-EMPTY               BINARY-LONG.
 01 WS-STEPS               BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-SX                  BINARY-LONG.
 01 WS-SY                  BINARY-LONG.
 01 WS-SZ                  BINARY-LONG.
 01 WS-TX                  BINARY-LONG.
 01 WS-TY                  BINARY-LONG.
 01 WS-TZ                  BINARY-LONG.
 01 WS-RADIUS              BINARY-LONG VALUE 16.
 01 WS-ANY                 BINARY-LONG VALUE 1.
 01 WS-MODE                BINARY-LONG VALUE 2.
 01 WS-FLAGS               BINARY-LONG VALUE 1.
 01 WS-REACH               BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE EG-DIM(L-ROW) TO WS-DIM
     MOVE EG-X(L-ROW) TO WS-GX
     MOVE EG-Y(L-ROW) TO WS-GY
     MOVE EG-Z(L-ROW) TO WS-GZ
     MOVE 0 TO WS-UX WS-UZ
     COMPUTE WS-LEN = FUNCTION SQRT(WS-GX * WS-GX + WS-GZ * WS-GZ)
     IF WS-LEN > 0
         COMPUTE WS-UX = WS-GX / WS-LEN
         COMPUTE WS-UZ = WS-GZ / WS-LEN
     END-IF
     COMPUTE WS-VX = WS-UX * 1024
     COMPUTE WS-VZ = WS-UZ * 1024
     COMPUTE WS-F = WS-VX / 16
     COMPUTE WS-CX = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = WS-VZ / 16
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-F)
     CALL "END-GATEWAY-EMPTY" USING WS-DIM WS-CX WS-CZ WS-EMPTY
     MOVE 0 TO WS-STEPS
     PERFORM UNTIL WS-EMPTY = 1 OR WS-STEPS >= 16
         ADD 1 TO WS-STEPS
         COMPUTE WS-VX = WS-VX - WS-UX * 16
         COMPUTE WS-VZ = WS-VZ - WS-UZ * 16
         COMPUTE WS-F = WS-VX / 16
         COMPUTE WS-CX = FUNCTION INTEGER(WS-F)
         COMPUTE WS-F = WS-VZ / 16
         COMPUTE WS-CZ = FUNCTION INTEGER(WS-F)
         CALL "END-GATEWAY-EMPTY" USING WS-DIM WS-CX WS-CZ WS-EMPTY
     END-PERFORM
     MOVE 0 TO WS-STEPS
     PERFORM UNTIL WS-EMPTY = 0 OR WS-STEPS >= 16
         ADD 1 TO WS-STEPS
         COMPUTE WS-VX = WS-VX + WS-UX * 16
         COMPUTE WS-VZ = WS-VZ + WS-UZ * 16
         COMPUTE WS-F = WS-VX / 16
         COMPUTE WS-CX = FUNCTION INTEGER(WS-F)
         COMPUTE WS-F = WS-VZ / 16
         COMPUTE WS-CZ = FUNCTION INTEGER(WS-F)
         CALL "END-GATEWAY-EMPTY" USING WS-DIM WS-CX WS-CZ WS-EMPTY
     END-PERFORM
     CALL "END-GATEWAY-SPAWN" USING WS-DIM WS-CX WS-CZ WS-FOUND WS-SX WS-SY WS-SZ
     IF WS-FOUND = 0
         COMPUTE WS-F = WS-VX + 0.5
         COMPUTE WS-SX = FUNCTION INTEGER(WS-F)
         MOVE 75 TO WS-SY
         COMPUTE WS-F = WS-VZ + 0.5
         COMPUTE WS-SZ = FUNCTION INTEGER(WS-F)
         CALL "END-GATEWAY-ISLAND" USING WS-DIM WS-SX WS-SY WS-SZ
     END-IF
     CALL "END-GATEWAY-TALLEST" USING WS-DIM WS-SX WS-SY WS-SZ WS-RADIUS WS-ANY WS-TX WS-TY WS-TZ
     ADD 10 TO WS-TY
     CALL "END-GATEWAY-PRELOAD" USING WS-DIM WS-TX WS-TZ WS-REACH
     CALL "END-GATEWAY-PLACE" USING WS-MODE WS-DIM WS-TX WS-TY WS-TZ
     CALL "END-GATEWAY-SET" USING WS-DIM WS-TX WS-TY WS-TZ WS-FLAGS WS-GX WS-GY WS-GZ
     MOVE 1 TO EG-HAS-EXIT(L-ROW)
     MOVE WS-TX TO EG-EXIT-X(L-ROW)
     MOVE WS-TY TO EG-EXIT-Y(L-ROW)
     MOVE WS-TZ TO EG-EXIT-Z(L-ROW)
     CALL "END-GATEWAY-STORE" USING L-ROW
     GOBACK.
 END PROGRAM END-GATEWAY-SEARCH.
