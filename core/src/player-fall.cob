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
*>   The supporting block of the server's player follows the ground flag the packet set (30 part 8 section 14.1.3).
     CALL "MOTION-SUPPORT" USING PM-ENTRY(L-ROW) MW-WORLD
*>   The resets of 59 section 12.2 at the player's position belong to the player's own tick (PLAYER-OWN-TICK, player-motion.cob).
     CALL "MOTION-FALL" USING PM-ENTRY(L-ROW) MW-WORLD L-DY L-GROUND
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
