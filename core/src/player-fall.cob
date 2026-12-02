*> The server's fall step of a player (specs/003-vanilla-movement tasks T189, T190; docs/protocol/59 section 12).
*>   PLAYER-FALL-STEP USING player row (BINARY-LONG), vertical displacement of the accepted Move Player packet (FLOAT-LONG, 0
*>     for a packet without a position), the packet's ground flag as the server accepted it (BINARY-LONG):
*>     - the motion record of the row (PLMOTION.cpy) takes the player's position, pose, flight, shift and ground flag;
*>     - the resets of 59 section 12.2 at the player's position: ability flight; the climbable feet cell; the inside hook of the
*>       feet cell's block (cobweb, berry bush, powder snow; MOTION-CELL-HOOK); the honey slide of 10.4 in a honey cell that the
*>       box reaches at the feet's height (the hook tests the slide with the server velocity of the record);
*>     - the fluid state of the position (MOTION-FLUID-UPDATE, and the core's FLUID-TOUCHES-WATER of the box);
*>     - MOTION-FALL (59 section 12.1: accumulate, land, the reset of an upward packet; the water reset of its fluid update);
*>     - on a landing the rule of the legacy cell's block (BSH-FALL-ON) and the damage of 59 section 12.4:
*>       floor((d + 0.000001 - safe fall distance) x (double)(float)multiplier), d the distance x the rule's factor + its added
*>       distance; nothing for a player who may fly (creative, spectator). The damage type of an upward dripstone tip
*>       (stalagmite) is not kept: the amount is dealt as fall damage (CC-0120).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-FALL-STEP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 COPY PLMOTION.
 COPY CTMWORLD.
 COPY CTBSHAPE.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-PRECISE             BINARY-LONG VALUE 1.
 01 WS-CLIMBING            BINARY-LONG.
 01 WS-WET                 BINARY-LONG.
 01 WS-CORNER              BINARY-LONG.
 01 WS-CORNER-X            FLOAT-LONG.
 01 WS-CORNER-Z            FLOAT-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-SHIFT               BINARY-LONG.
 01 WS-FACTOR              FLOAT-LONG.
 01 WS-ADDED               FLOAT-LONG.
 01 WS-MULT                FLOAT-LONG.
 01 WS-MULT-F              FLOAT-SHORT.
 01 WS-DAMAGE-KIND         BINARY-LONG.
 01 WS-DISTANCE            FLOAT-LONG.
 01 WS-AMOUNT              BINARY-LONG.
 01 WS-CAUSE               BINARY-LONG.
 01 WS-NO-ENTITY           BINARY-LONG VALUE 0.
 01 WS-NO-ATTACKER         BINARY-LONG VALUE 0.
 01 WS-SOUL-FORCE          BINARY-LONG VALUE 1.
 01 WS-EFFECT              BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-LEFT                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-DY                   FLOAT-LONG.
 01 L-GROUND               BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-DY L-GROUND.
     MOVE PL-X(L-ROW) TO PM-X(L-ROW)
     MOVE PL-Y(L-ROW) TO PM-Y(L-ROW)
     MOVE PL-Z(L-ROW) TO PM-Z(L-ROW)
     MOVE PL-POSE(L-ROW) TO PM-POSE(L-ROW)
     MOVE PL-FLYING(L-ROW) TO PM-FLYING(L-ROW)
     MOVE PL-SNEAKING(L-ROW) TO PM-SHIFT(L-ROW)
     MOVE L-GROUND TO PM-ON-GROUND(L-ROW)
     MOVE 1 TO PM-FALL-MODE(L-ROW)
     CALL "PLAYER-MOTION-WORLD" USING PL-DIM(L-ROW) MW-WORLD
*>   59 section 12.2: ability flight.
     IF PL-FLYING(L-ROW) = 1
         MOVE 0 TO PM-FALL-DISTANCE(L-ROW)
     END-IF
*>   59 section 12.2: the climbable feet cell (7.3).
     CALL "MOVE-CLIMBING" USING PL-DIM(L-ROW) PL-X(L-ROW) PL-Y(L-ROW) PL-Z(L-ROW) WS-CLIMBING
     IF WS-CLIMBING = 1
         MOVE 0 TO PM-FALL-DISTANCE(L-ROW)
     END-IF
*>   59 section 12.2: the inside hook of the feet cell's block.
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X(L-ROW))
     COMPUTE WS-BY = FUNCTION INTEGER(PL-Y(L-ROW))
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z(L-ROW))
     CALL "WORLD-GET-BLOCK" USING PL-DIM(L-ROW) WS-BX WS-BY WS-BZ WS-STATE
     MOVE 0 TO WS-KIND
     IF BSH-READY = 1 AND WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
         MOVE BSH-INSIDE(WS-STATE + 1) TO WS-KIND
     END-IF
     IF WS-KIND >= 1 AND WS-KIND <= 3
         CALL "MOTION-CELL-HOOK" USING PM-ENTRY(L-ROW) MW-WORLD WS-BX WS-BY WS-BZ WS-STATE WS-PRECISE
     END-IF
*>   59 section 10.4: the honey slide, in each honey cell under a corner of the box at the feet's height.
     CALL "MOVE-POSE-BOX" USING PL-POSE(L-ROW) WS-HALF WS-HEIGHT
     PERFORM VARYING WS-CORNER FROM 0 BY 1 UNTIL WS-CORNER > 3
         COMPUTE WS-CORNER-X = PL-X(L-ROW) - WS-HALF + 2 * WS-HALF * FUNCTION MOD(WS-CORNER, 2)
         COMPUTE WS-CORNER-Z = PL-Z(L-ROW) - WS-HALF + 2 * WS-HALF * FUNCTION INTEGER(WS-CORNER / 2)
         COMPUTE WS-BX = FUNCTION INTEGER(WS-CORNER-X)
         COMPUTE WS-BZ = FUNCTION INTEGER(WS-CORNER-Z)
         CALL "WORLD-GET-BLOCK" USING PL-DIM(L-ROW) WS-BX WS-BY WS-BZ WS-STATE
         IF BSH-READY = 1 AND WS-STATE > 0 AND WS-STATE < BSH-MAX-STATES
             IF BSH-INSIDE(WS-STATE + 1) = 4
                 CALL "MOTION-CELL-HOOK" USING PM-ENTRY(L-ROW) MW-WORLD WS-BX WS-BY WS-BZ WS-STATE WS-PRECISE
             END-IF
         END-IF
     END-PERFORM
*>   The stuck multiplier of a hook belongs to the engine's move, which the server does not run here.
     MOVE 0 TO PM-STUCK-X(L-ROW) PM-STUCK-Y(L-ROW) PM-STUCK-Z(L-ROW)
*>   The fluid state of the position (59 section 12.2: touching water resets; MOTION-FALL repeats the update only out of water).
     CALL "MOTION-FLUID-UPDATE" USING PM-ENTRY(L-ROW) MW-WORLD
*>   The core's own water test of the box (29a section 8.3 step 2; fluids of blocks the shape tables do not hold).
     CALL "FLUID-TOUCHES-WATER" USING PL-DIM(L-ROW) PL-X(L-ROW) PL-Y(L-ROW) PL-Z(L-ROW) WS-WET
     IF WS-WET = 1 AND PM-IN-WATER(L-ROW) = 0
         MOVE 1 TO PM-IN-WATER(L-ROW)
         MOVE 0 TO PM-FALL-DISTANCE(L-ROW)
     END-IF
*>   59 section 12.2: under Slow Falling (27) or Levitation (24) the distance is 0 before every move.
     MOVE 27 TO WS-EFFECT
     CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT WS-LEVEL WS-LEFT
     IF WS-LEVEL = 0
         MOVE 24 TO WS-EFFECT
         CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT WS-LEVEL WS-LEFT
     END-IF
     IF WS-LEVEL > 0
         MOVE 0 TO PM-FALL-DISTANCE(L-ROW)
     END-IF
     CALL "MOTION-FALL" USING PM-ENTRY(L-ROW) MW-WORLD L-DY L-GROUND
*>   Ability flight keeps the distance at 0 (59 section 12.2: each tick).
     IF PL-FLYING(L-ROW) = 1
         MOVE 0 TO PM-FALL-DISTANCE(L-ROW)
     END-IF
*>   59 section 11.4: a landing with a fall distance above 0 evaluates the Soul Speed activation again.
     IF PM-LANDED(L-ROW) = 1
         CALL "PLAYER-SOUL-STEP" USING L-ROW WS-SOUL-FORCE
     END-IF
     IF PM-LANDED(L-ROW) = 1 AND (PL-MODE(L-ROW) = 0 OR PL-MODE(L-ROW) = 2)
*>       The safe fall distance attribute as the effects now make it (59 sections 11.2 and 12.4).
         CALL "PLAYER-ATTR-EVAL" USING L-ROW
         MOVE PL-SNEAKING(L-ROW) TO WS-SHIFT
         CALL "BSH-FALL-ON" USING PM-LAND-STATE(L-ROW) WS-SHIFT WS-FACTOR WS-ADDED WS-MULT WS-DAMAGE-KIND
         IF WS-DAMAGE-KIND > 0
             MOVE WS-MULT TO WS-MULT-F
             COMPUTE WS-DISTANCE = PM-LAND-DISTANCE(L-ROW) * WS-FACTOR + WS-ADDED
             COMPUTE WS-AMOUNT = FUNCTION INTEGER((WS-DISTANCE + 0.000001 - PA-SAFE-FALL(L-ROW)) * WS-MULT-F)
             IF WS-AMOUNT > 0
                 MOVE CAUSE-FALL TO WS-CAUSE
                 COMPUTE PL-FALL-DISTANCE(L-ROW) = WS-DISTANCE * 1000
                 CALL "HEALTH-DAMAGE" USING L-ROW WS-AMOUNT WS-CAUSE WS-NO-ENTITY WS-NO-ATTACKER
                 CALL "PARTICLE-LANDING" USING PL-DIM(L-ROW) PL-X(L-ROW) PL-Y(L-ROW) PL-Z(L-ROW) WS-AMOUNT
             END-IF
         END-IF
     END-IF
     GOBACK.
 END PROGRAM PLAYER-FALL-STEP.
