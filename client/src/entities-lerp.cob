*> The interpolation handlers of the replica (CC-0098; docs/protocol/44-residual-mob-questions-8 section 15): a movement packet of an entity that has a handler
*> does not move the row; it sets a target, and every client tick moves the row one step on towards it, so that a mob whose position arrives every third tick
*> (18 section 9.2) moves in every tick and, with the partial tick of smooth.cob, in every frame.
*>
*>   ENTITY-LERP-KIND USING CLIENT-STATE, row, type key, category     15.1: which handler the type has and its step count (15.1.1)
*>   ENTITY-LERP-TO USING CLIENT-STATE, row, LERP-PATH, yaw, pitch, rotation flag   15.3 interpolateTo: the start of 15.4 (linear) or 15.5 (stepped)
*>   ENTITY-LERP-QUEUE USING CLIENT-STATE, row, x, y, z, yaw, pitch, tick offset     15.5: one more step of the stepped handler's queue
*>   ENTITY-LERP-CANCEL USING CLIENT-STATE, row                                       no interpolation is left (the row was put somewhere at once)
*>   ENTITIES-LERP-TICK USING CLIENT-STATE                                            one client tick: the head turn (15.6.1), the linear step (15.4), the stepped step (15.5)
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
     END-PERFORM
     GOBACK.
 END PROGRAM ENTITIES-LERP-TICK.
