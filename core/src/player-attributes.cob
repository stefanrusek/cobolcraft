*> The movement attributes of a player (specs/003-vanilla-movement/data-model.md section 4; docs/protocol/59 sections 11.2 to
*> 11.5). The server owns the modifiers of effects, enchantments and sprinting; the state is PA-ENTRY of core/copy/PLMOTION.cpy.
*>   PLAYER-ATTR-NEW USING player row         a new player: the defaults, nothing to send
*>   PLAYER-ATTR-EVAL USING player row        once per server tick: the inputs PA-IN from the effects (Speed 0, Slowness 1, Jump
*>                                            Boost 7), the feet and legs slots (Depth Strider, Swift Sneak, Soul Speed) and the
*>                                            sprint flag; the effective values into the motion record and PA-SAFE-FALL (11.3)
*>   PLAYER-SOUL-STEP USING player row, force the Soul Speed activation of 11.4, re-evaluated on a new block position, a changed
*>                                            feet slot, a changed game mode, or force 1 (a landing with a fall distance above 0)
*>   PLAYER-ATTR-FILL USING player row, attribute row (1 movement_efficiency 25, 2 movement_speed 26, 3 safe_fall_distance 29,
*>                    4 sneaking_speed 31, 5 water_movement_efficiency 37), PB-ATTRIBUTES, snapshot index: base and all modifiers
*>   PLAYER-ATTR-VALUE USING PB-ATTRIBUTES, snapshot index, value out: the value of 11.3 (no clamp)
*>   PLAYER-ATTR-BUILD USING player row, PB-ATTRIBUTES: the Update Attributes record of the attributes whose inputs differ from
*>                    the ones last sent (PB-AT-COUNT 0: nothing changed)
*>   PLAYER-ATTR-SEND USING player row        the tracker pass (11.5): one packet with every changed attribute, to the player and
*>                                            to the players that have it in view
 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-ATTR-NEW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PLMOTION.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     INITIALIZE PA-ENTRY(L-ROW)
     MOVE 3 TO PA-SAFE-FALL(L-ROW)
     MOVE 0.10000000149011612 TO PM-ATTR-SPEED(L-ROW)
     MOVE 0.30000001192092896 TO PM-ATTR-SNEAK(L-ROW)
     GOBACK.
 END PROGRAM PLAYER-ATTR-NEW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-ATTR-ENCHANT.
*> USING player row, equipment slot (1 feet, 2 legs), enchantment key, level out: the level on the item worn there, 0 without.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CMENU.
 01 WS-ID                  BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-SLOT                 BINARY-LONG.
 01 L-KEY                  PIC X(112).
 01 L-LEVEL                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-SLOT L-KEY L-LEVEL.
     MOVE 0 TO L-LEVEL
     IF MN-EQUIP-COUNT(L-ROW, L-SLOT) > 0 AND MN-EQUIP-VAR(L-ROW, L-SLOT) NOT = 0
         CALL "TOOL-ENCHANT-ID" USING L-KEY WS-ID
         IF WS-ID >= 0
             CALL "SP-ENCHANT-LEVEL" USING MN-EQUIP-VAR(L-ROW, L-SLOT) WS-ID L-LEVEL
         END-IF
     END-IF
     GOBACK.
 END PROGRAM PLAYER-ATTR-ENCHANT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-SOUL-STEP.
*> USING player row, force (BINARY-LONG): 59 section 11.4. The block is the supporting block the server's moves keep (PM-SUPPORT of the motion record), in
*> the tag soul_speed_blocks; flying is ability flight; riding is a vehicle of the player's entity. Inactive: the modifiers are
*> added when not riding, not flying and on the block. Active: they stay while not riding, not flying and (on the block or not on
*> the ground). PA-IN(row, 4) is the active level.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CMENU.
 COPY CBLOCKS.
 COPY PLMOTION.
 01 WS-KEY                 PIC X(112) VALUE "minecraft:soul_speed".
 01 WS-REGISTRY            PIC X(48) VALUE "block".
 01 WS-TAG                 PIC X(112) VALUE "minecraft:soul_speed_blocks".
 01 WS-FEET                BINARY-LONG VALUE 1.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-ON-BLOCK            BINARY-LONG.
 01 WS-BLOCKED             BINARY-LONG.
 01 WS-MODE                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-FORCE                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-FORCE.
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X(L-ROW))
     COMPUTE WS-BY = FUNCTION INTEGER(PL-Y(L-ROW))
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z(L-ROW))
     MOVE PL-MODE(L-ROW) TO WS-MODE
     IF L-FORCE = 0 AND PA-SEEN(L-ROW) = 1 AND PA-SEEN-X(L-ROW) = WS-BX AND PA-SEEN-Y(L-ROW) = WS-BY AND PA-SEEN-Z(L-ROW) = WS-BZ
             AND PA-SEEN-ITEM(L-ROW) = MN-EQUIP-ITEM(L-ROW, 1) AND PA-SEEN-VAR(L-ROW) = MN-EQUIP-VAR(L-ROW, 1)
             AND PA-SEEN-MODE(L-ROW) = WS-MODE
         GOBACK
     END-IF
     MOVE 1 TO PA-SEEN(L-ROW)
     MOVE WS-BX TO PA-SEEN-X(L-ROW)
     MOVE WS-BY TO PA-SEEN-Y(L-ROW)
     MOVE WS-BZ TO PA-SEEN-Z(L-ROW)
     MOVE MN-EQUIP-ITEM(L-ROW, 1) TO PA-SEEN-ITEM(L-ROW)
     MOVE MN-EQUIP-VAR(L-ROW, 1) TO PA-SEEN-VAR(L-ROW)
     MOVE WS-MODE TO PA-SEEN-MODE(L-ROW)
     CALL "PLAYER-ATTR-ENCHANT" USING L-ROW WS-FEET WS-KEY WS-LEVEL
     MOVE 0 TO WS-BLOCKED
     IF PL-FLYING(L-ROW) = 1
         MOVE 1 TO WS-BLOCKED
     END-IF
     IF PL-ENTITY-ROW(L-ROW) > 0
         IF EN-VEHICLE(PL-ENTITY-ROW(L-ROW)) NOT = 0
             MOVE 1 TO WS-BLOCKED
         END-IF
     END-IF
     MOVE 0 TO WS-ON-BLOCK
     MOVE 0 TO WS-STATE
     IF PM-SUPPORT(L-ROW) = 1
         CALL "WORLD-GET-BLOCK" USING PL-DIM(L-ROW) PM-SUPPORT-X(L-ROW) PM-SUPPORT-Y(L-ROW) PM-SUPPORT-Z(L-ROW) WS-STATE
     END-IF
     IF WS-STATE > 0 AND WS-STATE < CB-STATE-COUNT
         MOVE CB-S-BLOCK(WS-STATE + 1) TO WS-BLOCK
         CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-BLOCK WS-ON-BLOCK
     END-IF
     EVALUATE TRUE
         WHEN WS-LEVEL = 0 OR WS-BLOCKED = 1
             MOVE 0 TO PA-IN(L-ROW, 4)
         WHEN WS-ON-BLOCK = 1
             MOVE WS-LEVEL TO PA-IN(L-ROW, 4)
         WHEN PA-IN(L-ROW, 4) > 0 AND PL-ON-GROUND(L-ROW) = 0
             MOVE WS-LEVEL TO PA-IN(L-ROW, 4)
         WHEN OTHER
             MOVE 0 TO PA-IN(L-ROW, 4)
     END-EVALUATE
     GOBACK.
 END PROGRAM PLAYER-SOUL-STEP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-ATTR-FILL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PLMOTION.
 01 WS-ID                  PIC X(64).
 01 WS-AMOUNT              FLOAT-LONG.
 01 WS-SINGLE              FLOAT-SHORT.
 01 WS-OP                  BINARY-LONG.
 01 WS-SPEED               FLOAT-LONG VALUE 0.20000000298023224.
 01 WS-SLOW                FLOAT-LONG VALUE -0.15000000596046448.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-WHICH                BINARY-LONG.
 COPY PBATTR.
 01 L-INDEX                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-WHICH PB-ATTRIBUTES L-INDEX.
     MOVE 0 TO PB-AT-MOD-COUNT(L-INDEX)
     EVALUATE L-WHICH
         WHEN 1
             MOVE 25 TO PB-AT-ATTRIBUTE(L-INDEX)
             MOVE 0 TO PB-AT-BASE(L-INDEX)
             IF PA-IN(L-ROW, 4) > 0
                 MOVE "minecraft:enchantment.soul_speed/feet" TO WS-ID
                 MOVE 1 TO WS-AMOUNT
                 MOVE 0 TO WS-OP
                 CALL "PLAYER-ATTR-ADD-MOD" USING PB-ATTRIBUTES L-INDEX WS-ID WS-AMOUNT WS-OP
             END-IF
         WHEN 2
             MOVE 26 TO PB-AT-ATTRIBUTE(L-INDEX)
             MOVE 0.10000000149011612 TO PB-AT-BASE(L-INDEX)
             IF PA-IN(L-ROW, 3) > 0
                 MOVE "minecraft:sprinting" TO WS-ID
                 MOVE 0.30000001192092896 TO WS-AMOUNT
                 MOVE 2 TO WS-OP
                 CALL "PLAYER-ATTR-ADD-MOD" USING PB-ATTRIBUTES L-INDEX WS-ID WS-AMOUNT WS-OP
             END-IF
             IF PA-IN(L-ROW, 1) > 0
                 MOVE "minecraft:effect.speed" TO WS-ID
                 COMPUTE WS-AMOUNT = WS-SPEED * PA-IN(L-ROW, 1)
                 MOVE 2 TO WS-OP
                 CALL "PLAYER-ATTR-ADD-MOD" USING PB-ATTRIBUTES L-INDEX WS-ID WS-AMOUNT WS-OP
             END-IF
             IF PA-IN(L-ROW, 2) > 0
                 MOVE "minecraft:effect.slowness" TO WS-ID
                 COMPUTE WS-AMOUNT = WS-SLOW * PA-IN(L-ROW, 2)
                 MOVE 2 TO WS-OP
                 CALL "PLAYER-ATTR-ADD-MOD" USING PB-ATTRIBUTES L-INDEX WS-ID WS-AMOUNT WS-OP
             END-IF
             IF PA-IN(L-ROW, 4) > 0
                 MOVE "minecraft:enchantment.soul_speed/feet" TO WS-ID
                 COMPUTE WS-SINGLE = 0.0405 + 0.0105 * (PA-IN(L-ROW, 4) - 1)
                 MOVE WS-SINGLE TO WS-AMOUNT
                 MOVE 0 TO WS-OP
                 CALL "PLAYER-ATTR-ADD-MOD" USING PB-ATTRIBUTES L-INDEX WS-ID WS-AMOUNT WS-OP
             END-IF
         WHEN 3
             MOVE 29 TO PB-AT-ATTRIBUTE(L-INDEX)
             MOVE 3 TO PB-AT-BASE(L-INDEX)
             IF PA-IN(L-ROW, 7) > 0
                 MOVE "minecraft:effect.jump_boost" TO WS-ID
                 MOVE PA-IN(L-ROW, 7) TO WS-AMOUNT
                 MOVE 0 TO WS-OP
                 CALL "PLAYER-ATTR-ADD-MOD" USING PB-ATTRIBUTES L-INDEX WS-ID WS-AMOUNT WS-OP
             END-IF
         WHEN 4
             MOVE 31 TO PB-AT-ATTRIBUTE(L-INDEX)
             MOVE 0.30000001192092896 TO PB-AT-BASE(L-INDEX)
             IF PA-IN(L-ROW, 6) > 0
                 MOVE "minecraft:enchantment.swift_sneak/legs" TO WS-ID
                 COMPUTE WS-SINGLE = 0.15 + 0.15 * (PA-IN(L-ROW, 6) - 1)
                 MOVE WS-SINGLE TO WS-AMOUNT
                 MOVE 0 TO WS-OP
                 CALL "PLAYER-ATTR-ADD-MOD" USING PB-ATTRIBUTES L-INDEX WS-ID WS-AMOUNT WS-OP
             END-IF
         WHEN OTHER
             MOVE 37 TO PB-AT-ATTRIBUTE(L-INDEX)
             MOVE 0 TO PB-AT-BASE(L-INDEX)
             IF PA-IN(L-ROW, 5) > 0
                 MOVE "minecraft:enchantment.depth_strider/feet" TO WS-ID
                 COMPUTE WS-SINGLE = 0.33333334 + 0.33333334 * (PA-IN(L-ROW, 5) - 1)
                 MOVE WS-SINGLE TO WS-AMOUNT
                 MOVE 0 TO WS-OP
                 CALL "PLAYER-ATTR-ADD-MOD" USING PB-ATTRIBUTES L-INDEX WS-ID WS-AMOUNT WS-OP
             END-IF
     END-EVALUATE
     GOBACK.

 END PROGRAM PLAYER-ATTR-FILL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-ATTR-ADD-MOD.
*> USING PB-ATTRIBUTES, snapshot index, modifier id (PIC X(64)), amount (FLOAT-LONG), operation (BINARY-LONG): one more
*> modifier of the snapshot (a program of its own, not a paragraph of PLAYER-ATTR-FILL).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-M                   BINARY-LONG.
 LINKAGE SECTION.
 COPY PBATTR.
 01 L-INDEX                BINARY-LONG.
 01 L-ID                   PIC X(64).
 01 L-AMOUNT               FLOAT-LONG.
 01 L-OP                   BINARY-LONG.
 PROCEDURE DIVISION USING PB-ATTRIBUTES L-INDEX L-ID L-AMOUNT L-OP.
     ADD 1 TO PB-AT-MOD-COUNT(L-INDEX)
     MOVE PB-AT-MOD-COUNT(L-INDEX) TO WS-M
     MOVE L-ID TO PB-AT-MOD-ID(L-INDEX, WS-M)
     MOVE FUNCTION LENGTH(FUNCTION TRIM(L-ID)) TO PB-AT-MOD-ID-LENGTH(L-INDEX, WS-M)
     MOVE L-AMOUNT TO PB-AT-MOD-AMOUNT(L-INDEX, WS-M)
     MOVE L-OP TO PB-AT-MOD-OPERATION(L-INDEX, WS-M)
     GOBACK.
 END PROGRAM PLAYER-ATTR-ADD-MOD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-ATTR-VALUE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-J                   BINARY-LONG.
 01 WS-BASE                FLOAT-LONG.
 LINKAGE SECTION.
 COPY PBATTR.
 01 L-INDEX                BINARY-LONG.
 01 L-VALUE                FLOAT-LONG.
 PROCEDURE DIVISION USING PB-ATTRIBUTES L-INDEX L-VALUE.
     MOVE PB-AT-BASE(L-INDEX) TO WS-BASE
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > PB-AT-MOD-COUNT(L-INDEX)
         IF PB-AT-MOD-OPERATION(L-INDEX, WS-J) = 0
             ADD PB-AT-MOD-AMOUNT(L-INDEX, WS-J) TO WS-BASE
         END-IF
     END-PERFORM
     MOVE WS-BASE TO L-VALUE
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > PB-AT-MOD-COUNT(L-INDEX)
         IF PB-AT-MOD-OPERATION(L-INDEX, WS-J) = 1
             COMPUTE L-VALUE = L-VALUE + WS-BASE * PB-AT-MOD-AMOUNT(L-INDEX, WS-J)
         END-IF
     END-PERFORM
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > PB-AT-MOD-COUNT(L-INDEX)
         IF PB-AT-MOD-OPERATION(L-INDEX, WS-J) = 2
             COMPUTE L-VALUE = L-VALUE * (1 + PB-AT-MOD-AMOUNT(L-INDEX, WS-J))
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PLAYER-ATTR-VALUE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-ATTR-EVAL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY PBATTR.
 01 WS-EFFECT              BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-WHICH               BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-VALUE               FLOAT-LONG.
 01 WS-SINGLE              FLOAT-SHORT.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE 0 TO WS-EFFECT
     CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT PA-IN(L-ROW, 1) WS-TICKS
     MOVE 1 TO WS-EFFECT
     CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT PA-IN(L-ROW, 2) WS-TICKS
     MOVE 7 TO WS-EFFECT
     CALL "EFFECT-LEVEL" USING L-ROW WS-EFFECT PA-IN(L-ROW, 7) WS-TICKS
     MOVE PL-SPRINTING(L-ROW) TO PA-IN(L-ROW, 3)
     MOVE 1 TO WS-SLOT
     MOVE "minecraft:depth_strider" TO WS-KEY
     CALL "PLAYER-ATTR-ENCHANT" USING L-ROW WS-SLOT WS-KEY PA-IN(L-ROW, 5)
     MOVE 2 TO WS-SLOT
     MOVE "minecraft:swift_sneak" TO WS-KEY
     CALL "PLAYER-ATTR-ENCHANT" USING L-ROW WS-SLOT WS-KEY PA-IN(L-ROW, 6)
     CALL "PLAYER-SOUL-STEP" USING L-ROW WS-ZERO
     PERFORM VARYING WS-WHICH FROM 1 BY 1 UNTIL WS-WHICH > 5
         CALL "PLAYER-ATTR-FILL" USING L-ROW WS-WHICH PB-ATTRIBUTES WS-ONE
         CALL "PLAYER-ATTR-VALUE" USING PB-ATTRIBUTES WS-ONE WS-VALUE
         EVALUATE WS-WHICH
             WHEN 1
                 MOVE WS-VALUE TO PM-ATTR-EFFICIENCY(L-ROW)
             WHEN 2
*>               Clamped to 0 to 1024; movement uses the float (59 section 11.3).
                 MOVE FUNCTION MAX(0, FUNCTION MIN(1024, WS-VALUE)) TO WS-SINGLE
                 MOVE WS-SINGLE TO PM-ATTR-SPEED(L-ROW)
             WHEN 3
                 MOVE WS-VALUE TO PA-SAFE-FALL(L-ROW)
             WHEN 4
                 MOVE FUNCTION MIN(1, WS-VALUE) TO PM-ATTR-SNEAK(L-ROW)
             WHEN OTHER
                 MOVE FUNCTION MIN(1, WS-VALUE) TO PM-ATTR-WATER(L-ROW)
         END-EVALUATE
     END-PERFORM
     GOBACK.
 END PROGRAM PLAYER-ATTR-EVAL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-ATTR-BUILD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 01 WS-WHICH               BINARY-LONG.
 01 WS-CHANGED             BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 COPY PBATTR.
 PROCEDURE DIVISION USING L-ROW PB-ATTRIBUTES.
     MOVE PL-ENTITY-ID(L-ROW) TO PB-AT-ENTITY
     MOVE 0 TO PB-AT-COUNT
     PERFORM VARYING WS-WHICH FROM 1 BY 1 UNTIL WS-WHICH > 5
         MOVE 0 TO WS-CHANGED
         EVALUATE WS-WHICH
             WHEN 1
                 IF PA-IN(L-ROW, 4) NOT = PA-SENT(L-ROW, 4)
                     MOVE 1 TO WS-CHANGED
                 END-IF
             WHEN 2
                 IF PA-IN(L-ROW, 1) NOT = PA-SENT(L-ROW, 1) OR PA-IN(L-ROW, 2) NOT = PA-SENT(L-ROW, 2)
                         OR PA-IN(L-ROW, 3) NOT = PA-SENT(L-ROW, 3) OR PA-IN(L-ROW, 4) NOT = PA-SENT(L-ROW, 4)
                     MOVE 1 TO WS-CHANGED
                 END-IF
             WHEN 3
                 IF PA-IN(L-ROW, 7) NOT = PA-SENT(L-ROW, 7)
                     MOVE 1 TO WS-CHANGED
                 END-IF
             WHEN 4
                 IF PA-IN(L-ROW, 6) NOT = PA-SENT(L-ROW, 6)
                     MOVE 1 TO WS-CHANGED
                 END-IF
             WHEN OTHER
                 IF PA-IN(L-ROW, 5) NOT = PA-SENT(L-ROW, 5)
                     MOVE 1 TO WS-CHANGED
                 END-IF
         END-EVALUATE
         IF WS-CHANGED = 1
             ADD 1 TO PB-AT-COUNT
             CALL "PLAYER-ATTR-FILL" USING L-ROW WS-WHICH PB-ATTRIBUTES PB-AT-COUNT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PLAYER-ATTR-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-ATTR-SEND.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY PROTO.
 COPY PBATTR.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-PACKET-ID           BINARY-LONG VALUE 134.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "PLAYER-ATTR-BUILD" USING L-ROW PB-ATTRIBUTES
     IF PB-AT-COUNT > 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
         CALL "PB-PUT-UPDATE-ATTRIBUTES" USING PB-BUFFER PB-ATTRIBUTES
         CALL "CORE-SEND" USING PL-CONN(L-ROW) PB-BUFFER
         IF PL-ENTITY-ROW(L-ROW) > 0
             CALL "HEALTH-VIEWERS-SEND" USING PL-ENTITY-ROW(L-ROW) PB-BUFFER
         END-IF
         CALL "PB-FREE" USING PB-BUFFER
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 7
             MOVE PA-IN(L-ROW, WS-I) TO PA-SENT(L-ROW, WS-I)
         END-PERFORM
     END-IF
     GOBACK.
 END PROGRAM PLAYER-ATTR-SEND.
