*> The interpolation handlers of the replica (CC-0098; docs/protocol/44-residual-mob-questions-8 section 15): a movement packet of an entity that has a handler
*> does not move the row; it sets a target, and every client tick moves the row one step on towards it, so that a mob whose position arrives every third tick
*> (18 section 9.2) moves in every tick and, with the partial tick of smooth.cob, in every frame.
*>
*>   ENTITY-LERP-KIND USING CLIENT-STATE, row, type key, category     15.1: which handler the type has and its step count (15.1.1)
*>   ENTITY-LERP-TO USING CLIENT-STATE, row, LERP-PATH, yaw, pitch, rotation flag   15.3 interpolateTo: the start of 15.4 (linear) or 15.5 (stepped)
*>   ENTITY-LERP-QUEUE USING CLIENT-STATE, row, x, y, z, yaw, pitch, tick offset     15.5: one more step of the stepped handler's queue
*>   ENTITY-LERP-CANCEL USING CLIENT-STATE, row                                       no interpolation is left (the row was put somewhere at once)
*>   ENTITIES-LERP-TICK USING CLIENT-STATE                                            one client tick: the head turn (15.6.1), the linear step (15.4), the stepped step (15.5), the body yaw
*>   ENTITY-BODY-TICK USING CLIENT-STATE, row                                         the body yaw of the tick of a living entity (CC-0105; 15.7, 15.11.2)
*>   ENTITY-YAW-WITHIN USING angle, centre, max                                       15.11 "keep within"
*>
*> The queue of the stepped handler holds 8 steps: a step that arrives while 8 are queued takes the place of the last one, whose tick offset grows by the new
*> one's (the end position and the ticks to play stay those of the requests). Not carried: the shift of the target by a movement of the entity between two
*> handler ticks (15.3 (a): nothing else moves a replica row that has a handler), the displays' teleport_duration (a display has no handler here) and the
*> shulker's head turn (a shulker has no handler, 15.1; its Rotate Head applies at once).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-LERP-KIND.
*> USING CLIENT-STATE, row, type key (PIC X(22), without namespace), category (PIC X(26), the type's mob category of 21 section 2): sets EN-IP-KIND and EN-IP-S.
*> Living entities (every category but MISC, and of MISC the armor stand, the golems, the villager, the mannequin and the player) are stepped, with 2 steps for the
*> allay, the mannequin and the player and 3 for the others; the shulker has none; boats, rafts, minecarts, the experience orb and the fishing bobber are
*> linear with 3 steps; every other type has none.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-N                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-KEY                  PIC X(22).
 01 L-CATEGORY             PIC X(26).
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-KEY L-CATEGORY.
     MOVE 0 TO WS-N
     INSPECT L-KEY TALLYING WS-N FOR ALL "boat" ALL "raft" ALL "minecart"
     MOVE 0 TO EN-IP-KIND(L-ROW)
     MOVE 3 TO EN-IP-S(L-ROW)
     EVALUATE TRUE
         WHEN L-KEY = "shulker"
             MOVE 0 TO EN-IP-KIND(L-ROW)
         WHEN L-KEY = "allay" OR L-KEY = "mannequin" OR L-KEY = "player"
             MOVE 2 TO EN-IP-KIND(L-ROW)
             MOVE 2 TO EN-IP-S(L-ROW)
         WHEN L-CATEGORY NOT = "MISC" OR L-KEY = "armor_stand" OR L-KEY = "copper_golem" OR L-KEY = "iron_golem" OR L-KEY = "snow_golem" OR L-KEY = "villager"
             MOVE 2 TO EN-IP-KIND(L-ROW)
         WHEN WS-N > 0 OR L-KEY = "experience_orb" OR L-KEY = "fishing_bobber"
             MOVE 1 TO EN-IP-KIND(L-ROW)
     END-EVALUATE
*>   The body rule of a living entity (15.11.1) and the mob's head limit (15.11.3).
     MOVE 0 TO EN-BODY-RULE(L-ROW)
     MOVE 75 TO EN-BODY-M(L-ROW)
     IF EN-IP-KIND(L-ROW) = 2
         EVALUATE L-KEY
             WHEN "armor_stand"
             WHEN "squid"
             WHEN "glow_squid"
             WHEN "ender_dragon"
             WHEN "endermite"
             WHEN "silverfish"
                 MOVE 0 TO EN-BODY-RULE(L-ROW)
             WHEN "player"
             WHEN "mannequin"
                 MOVE 2 TO EN-BODY-RULE(L-ROW)
             WHEN "phantom"
                 MOVE 3 TO EN-BODY-RULE(L-ROW)
             WHEN OTHER
                 MOVE 1 TO EN-BODY-RULE(L-ROW)
         END-EVALUATE
         EVALUATE L-KEY
             WHEN "armadillo"
                 MOVE 32 TO EN-BODY-M(L-ROW)
             WHEN "axolotl"
             WHEN "dolphin"
                 MOVE 1 TO EN-BODY-M(L-ROW)
             WHEN "breeze"
             WHEN "camel"
                 MOVE 30 TO EN-BODY-M(L-ROW)
             WHEN "frog"
                 MOVE 5 TO EN-BODY-M(L-ROW)
             WHEN "goat"
                 MOVE 15 TO EN-BODY-M(L-ROW)
             WHEN "ravager"
                 MOVE 45 TO EN-BODY-M(L-ROW)
             WHEN "sniffer"
                 MOVE 50 TO EN-BODY-M(L-ROW)
         END-EVALUATE
     END-IF
     GOBACK.
 END PROGRAM ENTITY-LERP-KIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-LERP-TO.
*> USING CLIENT-STATE, row (EN-IP-KIND 1 or 2), LERP-PATH (CLLERP.cpy: LP-N 0 = no path, the position does not change), yaw, pitch (FLOAT-SHORT), rotation
*> flag (BINARY-LONG: 1 = the yaw and pitch are the request's, 0 = the rotation does not change). 15.3: the base is the target while an interpolation is active,
*> else where the entity is; a request that equals the active target exactly starts nothing. Linear (15.4): the target is overwritten and the steps start again.
*> Stepped (15.5): with none active the segment starts where the entity is, one tick in; a path in linear form, no path, or an end equal to the last target's
*> position queues one step of EN-IP-S ticks; a stepped path queues its entries, the turn from the last target's rotation spread by the share of the offsets.
*> The comparisons are of the stored bytes (exact, as 15.5 says).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ACTIVE              BINARY-LONG.
 01 WS-END.
    05 WS-EX               FLOAT-LONG.
    05 WS-EY               FLOAT-LONG.
    05 WS-EZ               FLOAT-LONG.
 01 WS-ROT.
    05 WS-RYAW             FLOAT-SHORT.
    05 WS-RPITCH           FLOAT-SHORT.
 01 WS-PREV-ROT.
    05 WS-PYAW             FLOAT-SHORT.
    05 WS-PPITCH           FLOAT-SHORT.
 01 WS-I                   BINARY-LONG.
 01 WS-OFF                 BINARY-LONG.
 01 WS-TOTAL               BINARY-LONG.
 01 WS-CUM                 BINARY-LONG.
 01 WS-SHARE               FLOAT-SHORT.
 01 WS-A                   FLOAT-LONG.
 01 WS-B                   FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-SYAW                FLOAT-SHORT.
 01 WS-SPITCH              FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 COPY CLLERP.
 01 L-YAW                  FLOAT-SHORT.
 01 L-PITCH                FLOAT-SHORT.
 01 L-ROTFLAG              BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW LERP-PATH L-YAW L-PITCH L-ROTFLAG.
     MOVE 0 TO WS-ACTIVE
     MOVE EN-X(L-ROW) TO WS-EX
     MOVE EN-Y(L-ROW) TO WS-EY
     MOVE EN-Z(L-ROW) TO WS-EZ
     MOVE EN-YAW(L-ROW) TO WS-RYAW
     MOVE EN-PITCH(L-ROW) TO WS-RPITCH
     IF (EN-IP-KIND(L-ROW) = 1 AND EN-IP-REMAIN(L-ROW) > 0) OR (EN-IP-KIND(L-ROW) = 2 AND EN-IP-QN(L-ROW) > 0)
         MOVE 1 TO WS-ACTIVE
         MOVE EN-IP-TPOS(L-ROW) TO WS-END
         MOVE EN-IP-TROT(L-ROW) TO WS-ROT
     END-IF
     IF LP-N > 0
         MOVE LP-X(LP-N) TO WS-EX
         MOVE LP-Y(LP-N) TO WS-EY
         MOVE LP-Z(LP-N) TO WS-EZ
     END-IF
     IF L-ROTFLAG = 1
         MOVE L-YAW TO WS-RYAW
         MOVE L-PITCH TO WS-RPITCH
     END-IF
     IF WS-ACTIVE = 1 AND WS-END = EN-IP-TPOS(L-ROW) AND WS-ROT = EN-IP-TROT(L-ROW)
         GOBACK
     END-IF
     IF EN-IP-KIND(L-ROW) = 1
         MOVE WS-END TO EN-IP-TPOS(L-ROW)
         MOVE WS-ROT TO EN-IP-TROT(L-ROW)
         MOVE EN-IP-S(L-ROW) TO EN-IP-REMAIN(L-ROW)
         GOBACK
     END-IF
     IF WS-ACTIVE = 0
         MOVE EN-X(L-ROW) TO EN-IP-LX(L-ROW)
         MOVE EN-Y(L-ROW) TO EN-IP-LY(L-ROW)
         MOVE EN-Z(L-ROW) TO EN-IP-LZ(L-ROW)
         MOVE EN-YAW(L-ROW) TO EN-IP-LYAW(L-ROW)
         MOVE EN-PITCH(L-ROW) TO EN-IP-LPITCH(L-ROW)
         MOVE 1 TO EN-IP-CUR(L-ROW)
     END-IF
     IF LP-N = 0 OR LP-STEPPED = 0 OR WS-END = EN-IP-TPOS(L-ROW)
         MOVE EN-IP-S(L-ROW) TO WS-OFF
         CALL "ENTITY-LERP-QUEUE" USING CLIENT-STATE L-ROW WS-EX WS-EY WS-EZ WS-RYAW WS-RPITCH WS-OFF
     ELSE
         MOVE EN-IP-TROT(L-ROW) TO WS-PREV-ROT
         MOVE 0 TO WS-TOTAL WS-CUM
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > LP-N
             ADD LP-T(WS-I) TO WS-TOTAL
         END-PERFORM
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > LP-N
             ADD LP-T(WS-I) TO WS-CUM
             MOVE WS-RYAW TO WS-SYAW
             MOVE WS-RPITCH TO WS-SPITCH
             IF WS-ROT NOT = WS-PREV-ROT
                 COMPUTE WS-SHARE = WS-CUM / WS-TOTAL
                 MOVE WS-PYAW TO WS-A
                 MOVE WS-RYAW TO WS-B
                 COMPUTE WS-D = FUNCTION MOD(WS-B - WS-A + 180, 360) - 180
                 COMPUTE WS-SYAW = WS-A + WS-D * WS-SHARE
                 COMPUTE WS-SPITCH = WS-PPITCH + (WS-RPITCH - WS-PPITCH) * WS-SHARE
             END-IF
             MOVE LP-T(WS-I) TO WS-OFF
             CALL "ENTITY-LERP-QUEUE" USING CLIENT-STATE L-ROW LP-X(WS-I) LP-Y(WS-I) LP-Z(WS-I) WS-SYAW WS-SPITCH WS-OFF
         END-PERFORM
     END-IF
     MOVE WS-END TO EN-IP-TPOS(L-ROW)
     MOVE WS-ROT TO EN-IP-TROT(L-ROW)
     GOBACK.
 END PROGRAM ENTITY-LERP-TO.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-LERP-QUEUE.
*> USING CLIENT-STATE, row, x, y, z (FLOAT-LONG), yaw, pitch (FLOAT-SHORT), tick offset (BINARY-LONG): the step joins the queue and its offset the ticks to
*> play. With 8 steps queued it takes the place of the last one, whose offset grows by this one's.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-N                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-YAW                  FLOAT-SHORT.
 01 L-PITCH                FLOAT-SHORT.
 01 L-OFF                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-X L-Y L-Z L-YAW L-PITCH L-OFF.
     IF EN-IP-QN(L-ROW) < 8
         ADD 1 TO EN-IP-QN(L-ROW)
         MOVE EN-IP-QN(L-ROW) TO WS-N
         MOVE 0 TO EN-IP-QOFF(L-ROW, WS-N)
     END-IF
     MOVE EN-IP-QN(L-ROW) TO WS-N
     MOVE L-X TO EN-IP-QX(L-ROW, WS-N)
     MOVE L-Y TO EN-IP-QY(L-ROW, WS-N)
     MOVE L-Z TO EN-IP-QZ(L-ROW, WS-N)
     MOVE L-YAW TO EN-IP-QYAW(L-ROW, WS-N)
     MOVE L-PITCH TO EN-IP-QPITCH(L-ROW, WS-N)
     ADD L-OFF TO EN-IP-QOFF(L-ROW, WS-N)
     ADD L-OFF TO EN-IP-LEFT(L-ROW)
     GOBACK.
 END PROGRAM ENTITY-LERP-QUEUE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-LERP-CANCEL.
*> USING CLIENT-STATE, row: the queue is empty, no step and no tick is left, the playback speed is 1 (15.5 cancel; the target stays).
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW.
     MOVE 0 TO EN-IP-QN(L-ROW) EN-IP-REMAIN(L-ROW) EN-IP-LEFT(L-ROW)
     MOVE 1 TO EN-IP-SPEED(L-ROW)
     GOBACK.
 END PROGRAM ENTITY-LERP-CANCEL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITIES-LERP-TICK.
*> USING CLIENT-STATE: one client tick of every used row, after the state of the tick that ends became the state one tick ago (SMOOTH-ENTITIES 2). The head
*> (15.6.1): while steps are left the head yaw turns 1 / steps of the short way to its target. Linear (15.4): position and rotation move 1 / remaining steps of
*> the way to the target. Stepped (15.5): the position of this tick is taken from the queue (a step whose offset the playback reached is complete and the
*> next one starts there; an empty queue gives the target itself), then the playback moves on by the speed, which goes a 1 / S part of the way to
*> max(ticks left / S, 1) each tick and is 1 again once the ticks left are used up.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-R                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-DONE                BINARY-LONG.
 01 WS-A                   FLOAT-LONG.
 01 WS-B                   FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-FS                  FLOAT-SHORT.
 01 WS-RATIO               FLOAT-SHORT.
 01 WS-USED                FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-IP-HEAD-N(WS-R) > 0
             MOVE EN-HEAD-YAW(WS-R) TO WS-A
             MOVE EN-IP-HEAD(WS-R) TO WS-B
             COMPUTE WS-D = FUNCTION MOD(WS-B - WS-A + 180, 360) - 180
             COMPUTE EN-HEAD-YAW(WS-R) = WS-A + WS-D / EN-IP-HEAD-N(WS-R)
             SUBTRACT 1 FROM EN-IP-HEAD-N(WS-R)
         END-IF
         IF EN-USED(WS-R) = 1 AND EN-IP-KIND(WS-R) = 1 AND EN-IP-REMAIN(WS-R) > 0
             COMPUTE WS-F = 1 / EN-IP-REMAIN(WS-R)
             COMPUTE EN-X(WS-R) = EN-X(WS-R) + (EN-IP-TX(WS-R) - EN-X(WS-R)) * WS-F
             COMPUTE EN-Y(WS-R) = EN-Y(WS-R) + (EN-IP-TY(WS-R) - EN-Y(WS-R)) * WS-F
             COMPUTE EN-Z(WS-R) = EN-Z(WS-R) + (EN-IP-TZ(WS-R) - EN-Z(WS-R)) * WS-F
             MOVE EN-YAW(WS-R) TO WS-A
             MOVE EN-IP-TYAW(WS-R) TO WS-B
             COMPUTE WS-D = FUNCTION MOD(WS-B - WS-A + 180, 360) - 180
             COMPUTE EN-YAW(WS-R) = WS-A + WS-D * WS-F
             COMPUTE EN-PITCH(WS-R) = EN-PITCH(WS-R) + (EN-IP-TPITCH(WS-R) - EN-PITCH(WS-R)) * WS-F
             SUBTRACT 1 FROM EN-IP-REMAIN(WS-R)
         END-IF
         IF EN-USED(WS-R) = 1 AND EN-IP-KIND(WS-R) = 2 AND EN-IP-QN(WS-R) > 0
             MOVE 0 TO WS-DONE
             PERFORM UNTIL WS-DONE = 1 OR EN-IP-QN(WS-R) = 0
                 IF EN-IP-CUR(WS-R) < EN-IP-QOFF(WS-R, 1)
                     COMPUTE WS-FS = EN-IP-CUR(WS-R) / EN-IP-QOFF(WS-R, 1)
                     COMPUTE EN-X(WS-R) = EN-IP-LX(WS-R) + (EN-IP-QX(WS-R, 1) - EN-IP-LX(WS-R)) * WS-FS
                     COMPUTE EN-Y(WS-R) = EN-IP-LY(WS-R) + (EN-IP-QY(WS-R, 1) - EN-IP-LY(WS-R)) * WS-FS
                     COMPUTE EN-Z(WS-R) = EN-IP-LZ(WS-R) + (EN-IP-QZ(WS-R, 1) - EN-IP-LZ(WS-R)) * WS-FS
                     MOVE EN-IP-LYAW(WS-R) TO WS-A
                     MOVE EN-IP-QYAW(WS-R, 1) TO WS-B
                     COMPUTE WS-D = FUNCTION MOD(WS-B - WS-A + 180, 360) - 180
                     COMPUTE EN-YAW(WS-R) = WS-A + WS-D * WS-FS
                     COMPUTE EN-PITCH(WS-R) = EN-IP-LPITCH(WS-R) + (EN-IP-QPITCH(WS-R, 1) - EN-IP-LPITCH(WS-R)) * WS-FS
                     MOVE 1 TO WS-DONE
                 ELSE
                     SUBTRACT EN-IP-QOFF(WS-R, 1) FROM EN-IP-CUR(WS-R)
                     MOVE EN-IP-QX(WS-R, 1) TO EN-IP-LX(WS-R)
                     MOVE EN-IP-QY(WS-R, 1) TO EN-IP-LY(WS-R)
                     MOVE EN-IP-QZ(WS-R, 1) TO EN-IP-LZ(WS-R)
                     MOVE EN-IP-QYAW(WS-R, 1) TO EN-IP-LYAW(WS-R)
                     MOVE EN-IP-QPITCH(WS-R, 1) TO EN-IP-LPITCH(WS-R)
                     PERFORM VARYING WS-I FROM 2 BY 1 UNTIL WS-I > EN-IP-QN(WS-R)
                         MOVE EN-IP-Q(WS-R, WS-I) TO EN-IP-Q(WS-R, WS-I - 1)
                     END-PERFORM
                     SUBTRACT 1 FROM EN-IP-QN(WS-R)
                 END-IF
             END-PERFORM
             IF WS-DONE = 0
                 MOVE EN-IP-TX(WS-R) TO EN-X(WS-R)
                 MOVE EN-IP-TY(WS-R) TO EN-Y(WS-R)
                 MOVE EN-IP-TZ(WS-R) TO EN-Z(WS-R)
                 MOVE EN-IP-TYAW(WS-R) TO EN-YAW(WS-R)
                 MOVE EN-IP-TPITCH(WS-R) TO EN-PITCH(WS-R)
             END-IF
             COMPUTE WS-RATIO = EN-IP-LEFT(WS-R) / EN-IP-S(WS-R)
             IF WS-RATIO < 1
                 MOVE 1 TO WS-RATIO
             END-IF
             COMPUTE EN-IP-SPEED(WS-R) = EN-IP-SPEED(WS-R) + (WS-RATIO - EN-IP-SPEED(WS-R)) / EN-IP-S(WS-R)
             MOVE EN-IP-LEFT(WS-R) TO WS-USED
             IF EN-IP-SPEED(WS-R) < EN-IP-LEFT(WS-R)
                 MOVE EN-IP-SPEED(WS-R) TO WS-USED
             ELSE
                 MOVE 1 TO EN-IP-SPEED(WS-R)
             END-IF
             ADD WS-USED TO EN-IP-CUR(WS-R)
             SUBTRACT WS-USED FROM EN-IP-LEFT(WS-R)
         END-IF
*>       The body yaw of the tick, after the head and the position of the tick (15.11.2 "Inputs").
         IF EN-USED(WS-R) = 1 AND EN-BODY-RULE(WS-R) > 0
             CALL "ENTITY-BODY-TICK" USING CLIENT-STATE WS-R
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM ENTITIES-LERP-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-BODY-TICK.
*> USING CLIENT-STATE, row (EN-BODY-RULE above 0): the body yaw of this client tick. The displacement of the tick is the row's position minus the one of the
*> previous tick (EN-O*, set by SMOOTH-ENTITIES 2 before the handler step).
*> Rule 1, a mob (15.11.2): moving (dx^2 + dz^2 above 2.500000277905201E-7) = the body is the entity yaw, the head is kept within the head limit M of it, the
*> remembered head yaw is that head and the counter 0; standing with the head more than 15 degrees from the remembered yaw = counter 0, the head is
*> remembered, the body is kept within M of the head; standing otherwise = the counter grows, and above 10 the body is kept within
*> M x (1 - clamp((counter - 10) / 10, 0, 1)) of the head.
*> Rule 2, a living entity that is no mob (15.7 steps 1 to 4): the target is the body yaw, or with a displacement above 0.0025000002 (squared) the walking
*> direction atan2(dz, dx) x 57.295776 - 90 (less 180 when the entity yaw is more than 95 and less than 265 degrees from it), or the entity yaw while the
*> swing value is above 0; the body turns 0.3 of the short way to it and is then kept within 50 degrees of the entity yaw.
*> Rule 3, the phantom (15.11.1): the head yaw is the body yaw of before, then the body yaw is the entity yaw.
*> Not carried: case 3 of 15.11.2 and the rider of a living vehicle (the replica has no passengers), the 15 degree limit of a player who blocks, the skips
*> of the camel, the armadillo and the creaking and the happy ghast's passenger step (15.11.1: pose and passenger state the replica does not have), the
*> goat's head setter.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-M                   FLOAT-LONG.
 01 WS-MS                  FLOAT-SHORT.
 01 WS-LIMIT               FLOAT-LONG.
 01 WS-A                   FLOAT-LONG.
 01 WS-B                   FLOAT-LONG.
 01 WS-H                   FLOAT-LONG.
 01 WS-G                   FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-BODY                FLOAT-LONG.
 01 WS-HEAD                FLOAT-LONG.
 01 WS-YAW                 FLOAT-LONG.
 01 WS-TURNED              FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW.
     COMPUTE WS-DX = EN-X(L-ROW) - EN-OX(L-ROW)
     COMPUTE WS-DZ = EN-Z(L-ROW) - EN-OZ(L-ROW)
     COMPUTE WS-M = WS-DX * WS-DX + WS-DZ * WS-DZ
     MOVE EN-BODY-YAW(L-ROW) TO WS-BODY
     MOVE EN-HEAD-YAW(L-ROW) TO WS-HEAD
     MOVE EN-YAW(L-ROW) TO WS-YAW
     MOVE EN-BODY-M(L-ROW) TO WS-LIMIT
     MOVE EN-BODY-LAST(L-ROW) TO WS-A
     COMPUTE WS-TURNED = FUNCTION ABS(WS-HEAD - WS-A)
     EVALUATE TRUE
         WHEN EN-BODY-RULE(L-ROW) = 3
             MOVE WS-BODY TO EN-HEAD-YAW(L-ROW)
             MOVE WS-YAW TO EN-BODY-YAW(L-ROW)
         WHEN EN-BODY-RULE(L-ROW) = 2
             MOVE WS-BODY TO WS-B
             MOVE WS-M TO WS-MS
             IF WS-MS > 0.0025000002
                 CALL "EM8-ATAN2" USING WS-DZ WS-DX WS-A
                 COMPUTE WS-H = WS-A * 57.295776 - 90
                 COMPUTE WS-G = FUNCTION ABS(FUNCTION MOD(WS-YAW + 180, 360) - 180 - WS-H)
                 MOVE WS-H TO WS-B
                 IF WS-G > 95 AND WS-G < 265
                     COMPUTE WS-B = WS-H - 180
                 END-IF
             END-IF
             IF EN-SW-ANIM(L-ROW) > 0
                 MOVE WS-YAW TO WS-B
             END-IF
             COMPUTE WS-D = FUNCTION MOD(WS-B - WS-BODY + 180, 360) - 180
             COMPUTE WS-BODY = WS-BODY + 0.3 * WS-D
             MOVE 50 TO WS-LIMIT
             CALL "ENTITY-YAW-WITHIN" USING WS-BODY WS-YAW WS-LIMIT
             MOVE WS-BODY TO EN-BODY-YAW(L-ROW)
         WHEN WS-M > 2.500000277905201E-7
             MOVE WS-YAW TO EN-BODY-YAW(L-ROW)
             CALL "ENTITY-YAW-WITHIN" USING WS-HEAD WS-YAW WS-LIMIT
             MOVE WS-HEAD TO EN-HEAD-YAW(L-ROW) EN-BODY-LAST(L-ROW)
             MOVE 0 TO EN-BODY-STABLE(L-ROW)
         WHEN WS-TURNED > 15
             MOVE 0 TO EN-BODY-STABLE(L-ROW)
             MOVE WS-HEAD TO EN-BODY-LAST(L-ROW)
             CALL "ENTITY-YAW-WITHIN" USING WS-BODY WS-HEAD WS-LIMIT
             MOVE WS-BODY TO EN-BODY-YAW(L-ROW)
         WHEN OTHER
             ADD 1 TO EN-BODY-STABLE(L-ROW)
             IF EN-BODY-STABLE(L-ROW) > 10
                 COMPUTE WS-G = (EN-BODY-STABLE(L-ROW) - 10) / 10
                 COMPUTE WS-LIMIT = WS-LIMIT * (1 - FUNCTION MIN(WS-G, 1))
                 CALL "ENTITY-YAW-WITHIN" USING WS-BODY WS-HEAD WS-LIMIT
                 MOVE WS-BODY TO EN-BODY-YAW(L-ROW)
             END-IF
     END-EVALUATE
     GOBACK.
 END PROGRAM ENTITY-BODY-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-YAW-WITHIN.
*> USING angle (in out), centre, max (FLOAT-LONG, degrees): 15.11 "keep within": centre - clamp(wrapDegrees(centre - angle), -max, max); the angle itself
*> (plus a whole multiple of 360 degrees) when it lies within max degrees of the centre, else the point max degrees from the centre on the angle's side.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-D                   FLOAT-LONG.
 LINKAGE SECTION.
 01 L-A                    FLOAT-LONG.
 01 L-CENTRE               FLOAT-LONG.
 01 L-MAX                  FLOAT-LONG.
 PROCEDURE DIVISION USING L-A L-CENTRE L-MAX.
     COMPUTE WS-D = FUNCTION MOD(L-CENTRE - L-A + 180, 360) - 180
     COMPUTE WS-D = FUNCTION MAX(0 - L-MAX, FUNCTION MIN(WS-D, L-MAX))
     COMPUTE L-A = L-CENTRE - WS-D
     GOBACK.
 END PROGRAM ENTITY-YAW-WITHIN.
