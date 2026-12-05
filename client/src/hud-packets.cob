*> The packets behind the status HUD (docs/protocol/49 section 1; 05b 0x87 Update Mob Effect, 0x4F Remove Mob Effect, 0x86 Update Attributes, 0x6D Set
*> Passengers, 0x65 Set Entity Data for the values it carries): they are read with proto's codecs and kept for the local player in CLIENT-STATE
*> (effects.cob, hearts.cob). HUD-NEW-PLAYER starts a new local player object (Login, Respawn; 39 section 8.4): the Set Health flash is armed again,
*> no damage cooldown and no blink, no vehicle. HUD-ENTITY-DATA keeps the air supply (slot 1) and ticks frozen (slot 7) of the local player and the health
*> (slot 9) of the vehicle; HUD-ATTRIBUTE keeps the armor (id 1) and max_health (id 23) attribute values of the local player and the max_health of the
*> vehicle (the mount hearts, min(30, (floor(max + 0.5)) div 2)).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HUD-NEW-PLAYER.
*> USING CLIENT-STATE.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO HB-FLASH-ARMED HB-COOLDOWN HB-BLINK HB-BLINK-TIME PL-MOUNT-HEARTS PL-MOUNT-HEALTH LL-REASON
     MOVE -1 TO PL-VEHICLE
     MOVE 0 TO PL-RIDE-MODE PL-RIDE-SEAT PL-RIDE-COUNT
     GOBACK.
 END PROGRAM HUD-NEW-PLAYER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAY-EFFECT-READ.
*> USING CLIENT-STATE, packet (Update Mob Effect): entity id, effect id, amplifier, duration, flags; for the local player the effect is set.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ENTITY              BINARY-LONG.
 01 WS-EFFECT              BINARY-LONG.
 01 WS-AMP                 BINARY-LONG.
 01 WS-DUR                 BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-UPDATE-MOB-EFFECT" USING PB-BUFFER WS-ENTITY WS-EFFECT WS-AMP WS-DUR WS-FLAGS
     IF PB-ERROR = 0 AND WS-ENTITY = PL-ENTITY-ID
         CALL "EFFECT-SET" USING CLIENT-STATE WS-EFFECT WS-AMP WS-DUR WS-FLAGS
     END-IF
     GOBACK.
 END PROGRAM PLAY-EFFECT-READ.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAY-REMOVE-EFFECT-READ.
*> USING CLIENT-STATE, packet (Remove Mob Effect): entity id and effect id; for the local player the effect is dropped.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ENTITY              BINARY-LONG.
 01 WS-EFFECT              BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-ENTITY
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-EFFECT
     IF PB-ERROR = 0 AND WS-ENTITY = PL-ENTITY-ID
         CALL "CLIENT-EFFECT-REMOVE" USING CLIENT-STATE WS-EFFECT
     END-IF
     GOBACK.
 END PROGRAM PLAY-REMOVE-EFFECT-READ.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HUD-ATTRIBUTE.
*> USING CLIENT-STATE, entity id, attribute id, value (FLOAT-LONG): the value of the local player's armor and max_health, and of the vehicle's max_health.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HEARTS              BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ENTITY               BINARY-LONG.
 01 L-ATTRIBUTE            BINARY-LONG.
 01 L-VALUE                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ENTITY L-ATTRIBUTE L-VALUE.
     EVALUATE TRUE
         WHEN L-ENTITY = PL-ENTITY-ID AND L-ATTRIBUTE = 1
             COMPUTE PL-ARMOR = FUNCTION INTEGER(L-VALUE)
         WHEN L-ENTITY = PL-ENTITY-ID AND L-ATTRIBUTE = 23
             MOVE L-VALUE TO PL-MAX-HEALTH
         WHEN L-ENTITY = PL-VEHICLE AND L-ATTRIBUTE = 23
             COMPUTE WS-HEARTS = FUNCTION INTEGER(L-VALUE + 0.5) / 2
             MOVE FUNCTION MIN(30, WS-HEARTS) TO PL-MOUNT-HEARTS
     END-EVALUATE
     GOBACK.
 END PROGRAM HUD-ATTRIBUTE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ATTR-MAP-RESET.
*> USING CLIENT-STATE: the attribute map of a new player (data-model section 4): the default bases 0, 0.1f, 3, 0.3f and 0, no modifier.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
         MOVE 0 TO AM-BASE(WS-I) AM-MOD-COUNT(WS-I)
     END-PERFORM
     MOVE 0.10000000149011612 TO AM-BASE(2)
     MOVE 3 TO AM-BASE(3)
     MOVE 0.30000001192092896 TO AM-BASE(4)
     MOVE 0 TO PL-SPRINT-SEEN
     GOBACK.
 END PROGRAM ATTR-MAP-RESET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ATTR-MAP-VALUE.
*> USING CLIENT-STATE, row (1 to 5), value out (FLOAT-LONG): 59 section 11.3: the base plus every add-value modifier is B; plus
*> B x amount per multiply-base modifier; times (1 + amount) per multiply-total modifier; movement_speed is clamped to 0 to 1024,
*> sneaking_speed and water_movement_efficiency to 0 to 1 (11.2).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-J                   BINARY-LONG.
 01 WS-BASE                FLOAT-LONG.
 01 WS-MAX                 FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-VALUE                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-VALUE.
     MOVE AM-BASE(L-ROW) TO WS-BASE
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > AM-MOD-COUNT(L-ROW)
         IF AM-MOD-OP(L-ROW, WS-J) = 0
             ADD AM-MOD-AMOUNT(L-ROW, WS-J) TO WS-BASE
         END-IF
     END-PERFORM
     MOVE WS-BASE TO L-VALUE
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > AM-MOD-COUNT(L-ROW)
         IF AM-MOD-OP(L-ROW, WS-J) = 1
             COMPUTE L-VALUE = L-VALUE + WS-BASE * AM-MOD-AMOUNT(L-ROW, WS-J)
         END-IF
     END-PERFORM
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > AM-MOD-COUNT(L-ROW)
         IF AM-MOD-OP(L-ROW, WS-J) = 2
             COMPUTE L-VALUE = L-VALUE * (1 + AM-MOD-AMOUNT(L-ROW, WS-J))
         END-IF
     END-PERFORM
     MOVE 1 TO WS-MAX
     IF L-ROW = 2
         MOVE 1024 TO WS-MAX
     END-IF
     IF L-ROW = 2 OR L-ROW = 4 OR L-ROW = 5
         IF L-VALUE < 0
             MOVE 0 TO L-VALUE
         END-IF
         IF L-VALUE > WS-MAX
             MOVE WS-MAX TO L-VALUE
         END-IF
     END-IF
     GOBACK.
 END PROGRAM ATTR-MAP-VALUE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ATTR-MAP-MODIFIER.
*> USING CLIENT-STATE, row, modifier id (PIC X(64)), amount (FLOAT-LONG), operation, add (1 adds or replaces the modifier of
*> that id, 0 removes it): the client's own change of one modifier (59 section 5.3: minecraft:sprinting).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-J                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-ID                   PIC X(64).
 01 L-AMOUNT               FLOAT-LONG.
 01 L-OP                   BINARY-LONG.
 01 L-ADD                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-ID L-AMOUNT L-OP L-ADD.
     MOVE 0 TO WS-AT
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > AM-MOD-COUNT(L-ROW)
         IF AM-MOD-ID(L-ROW, WS-J) = L-ID
             MOVE WS-J TO WS-AT
         END-IF
     END-PERFORM
     IF L-ADD = 1
         IF WS-AT = 0 AND AM-MOD-COUNT(L-ROW) < 8
             ADD 1 TO AM-MOD-COUNT(L-ROW)
             MOVE AM-MOD-COUNT(L-ROW) TO WS-AT
         END-IF
         IF WS-AT > 0
             MOVE L-ID TO AM-MOD-ID(L-ROW, WS-AT)
             MOVE L-AMOUNT TO AM-MOD-AMOUNT(L-ROW, WS-AT)
             MOVE L-OP TO AM-MOD-OP(L-ROW, WS-AT)
         END-IF
     ELSE
         IF WS-AT > 0
             PERFORM VARYING WS-J FROM WS-AT BY 1 UNTIL WS-J >= AM-MOD-COUNT(L-ROW)
                 MOVE AM-MOD(L-ROW, WS-J + 1) TO AM-MOD(L-ROW, WS-J)
             END-PERFORM
             SUBTRACT 1 FROM AM-MOD-COUNT(L-ROW)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM ATTR-MAP-MODIFIER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAY-ATTRIBUTES-READ.
*> USING CLIENT-STATE, packet (Update Attributes): per snapshot the base value plus its modifiers (operation 0 adds to the base, 1 adds base x amount,
*> 2 multiplies the result by 1 + amount, in that order), handed to HUD-ATTRIBUTE.
*> A movement attribute of the local player (ids 25, 26, 29, 31, 37) replaces the base and all modifiers of its row of the attribute
*> map (59 section 11.5).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PBATTR.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-BASE                FLOAT-LONG.
 01 WS-VALUE               FLOAT-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-LEN                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-UPDATE-ATTRIBUTES" USING PB-BUFFER PB-ATTRIBUTES
     IF PB-ERROR = 1
         GOBACK
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PB-AT-COUNT
         MOVE 0 TO WS-ROW
         IF PB-AT-ENTITY = PL-ENTITY-ID
             EVALUATE PB-AT-ATTRIBUTE(WS-I)
                 WHEN 25 MOVE 1 TO WS-ROW
                 WHEN 26 MOVE 2 TO WS-ROW
                 WHEN 29 MOVE 3 TO WS-ROW
                 WHEN 31 MOVE 4 TO WS-ROW
                 WHEN 37 MOVE 5 TO WS-ROW
             END-EVALUATE
         END-IF
         IF WS-ROW > 0
             MOVE PB-AT-BASE(WS-I) TO AM-BASE(WS-ROW)
             MOVE PB-AT-MOD-COUNT(WS-I) TO AM-MOD-COUNT(WS-ROW)
             PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > PB-AT-MOD-COUNT(WS-I)
                 MOVE PB-AT-MOD-ID-LENGTH(WS-I, WS-J) TO WS-LEN
                 MOVE SPACES TO AM-MOD-ID(WS-ROW, WS-J)
                 MOVE PB-AT-MOD-ID(WS-I, WS-J)(1:WS-LEN) TO AM-MOD-ID(WS-ROW, WS-J)
                 MOVE PB-AT-MOD-AMOUNT(WS-I, WS-J) TO AM-MOD-AMOUNT(WS-ROW, WS-J)
                 MOVE PB-AT-MOD-OPERATION(WS-I, WS-J) TO AM-MOD-OP(WS-ROW, WS-J)
             END-PERFORM
         END-IF
         MOVE PB-AT-BASE(WS-I) TO WS-BASE
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > PB-AT-MOD-COUNT(WS-I)
             IF PB-AT-MOD-OPERATION(WS-I, WS-J) = 0
                 ADD PB-AT-MOD-AMOUNT(WS-I, WS-J) TO WS-BASE
             END-IF
         END-PERFORM
         MOVE WS-BASE TO WS-VALUE
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > PB-AT-MOD-COUNT(WS-I)
             IF PB-AT-MOD-OPERATION(WS-I, WS-J) = 1
                 COMPUTE WS-VALUE = WS-VALUE + WS-BASE * PB-AT-MOD-AMOUNT(WS-I, WS-J)
             END-IF
         END-PERFORM
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > PB-AT-MOD-COUNT(WS-I)
             IF PB-AT-MOD-OPERATION(WS-I, WS-J) = 2
                 COMPUTE WS-VALUE = WS-VALUE * (1 + PB-AT-MOD-AMOUNT(WS-I, WS-J))
             END-IF
         END-PERFORM
         CALL "HUD-ATTRIBUTE" USING CLIENT-STATE PB-AT-ENTITY PB-AT-ATTRIBUTE(WS-I) WS-VALUE
         CALL "ENTITY-ATTRIBUTE" USING CLIENT-STATE PB-AT-ENTITY PB-AT-ATTRIBUTE(WS-I) WS-VALUE
     END-PERFORM
     GOBACK.
 END PROGRAM PLAY-ATTRIBUTES-READ.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAY-PASSENGERS-READ.
*> USING CLIENT-STATE, packet (Set Passengers): the vehicle's entity id and its passengers; the local player riding it makes it PL-VEHICLE, the local
*> player missing from the list of the vehicle he rode ends the ride (the mount row goes). The player's place in the list and the length of the list are
*> kept for the ride in a boat (riding.cob; 44-8 section 16.1): the first passenger steers.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-VEHICLE             BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-ME                  BINARY-LONG.
 01 WS-WAS                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-VEHICLE
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-COUNT
     MOVE 0 TO WS-ME
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT OR PB-ERROR = 1
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
         IF WS-ID = PL-ENTITY-ID
             MOVE WS-I TO WS-ME
         END-IF
     END-PERFORM
     IF PB-ERROR = 0
         MOVE 0 TO WS-WAS
         IF PL-VEHICLE = WS-VEHICLE
             MOVE 1 TO WS-WAS
         END-IF
         IF WS-ME > 0
             MOVE WS-VEHICLE TO PL-VEHICLE
             MOVE WS-ME TO PL-RIDE-SEAT
             MOVE WS-COUNT TO PL-RIDE-COUNT
             CALL "RIDE-START" USING CLIENT-STATE
         END-IF
         IF WS-ME > 0 AND WS-WAS = 0
             CALL "RIDE-BOARD" USING CLIENT-STATE
         END-IF
         IF WS-ME = 0 AND WS-WAS = 1
             CALL "RIDE-STOP" USING CLIENT-STATE
             MOVE 0 TO PL-MOUNT-HEARTS PL-MOUNT-HEALTH
         END-IF
     END-IF
     GOBACK.
 END PROGRAM PLAY-PASSENGERS-READ.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HUD-ENTITY-DATA.
*> USING CLIENT-STATE, entity id, slot, serializer, integer value, float value: one Set Entity Data entry: slot 0 (a Byte, the shared flags: bit 0 on fire) and slot 1 (an Int, the air supply) and slot 7
*> (an Int, ticks frozen) of the local player; slot 9 (a Float, health) of the vehicle ridden, kept as ceil(health) for the mount row.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-H                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ENTITY               BINARY-LONG.
 01 L-SLOT                 BINARY-LONG.
 01 L-SERIALIZER           BINARY-LONG.
 01 L-INT                  BINARY-LONG.
 01 L-FLOAT                FLOAT-SHORT.
 PROCEDURE DIVISION USING CLIENT-STATE L-ENTITY L-SLOT L-SERIALIZER L-INT L-FLOAT.
     EVALUATE TRUE
         WHEN L-ENTITY = PL-ENTITY-ID AND L-SLOT = 1 AND L-SERIALIZER = 1
             MOVE L-INT TO PL-AIR
         WHEN L-ENTITY = PL-ENTITY-ID AND L-SLOT = 0 AND L-SERIALIZER = 0
             COMPUTE PL-ON-FIRE = FUNCTION MOD(L-INT, 2)
         WHEN L-ENTITY = PL-ENTITY-ID AND L-SLOT = 7 AND L-SERIALIZER = 1
             MOVE L-INT TO PL-TICKS-FROZEN
         WHEN L-ENTITY = PL-VEHICLE AND L-SLOT = 9 AND L-SERIALIZER = 3
             COMPUTE WS-H = FUNCTION INTEGER(L-FLOAT)
             IF L-FLOAT > WS-H
                 ADD 1 TO WS-H
             END-IF
             MOVE WS-H TO PL-MOUNT-HEALTH
     END-EVALUATE
     GOBACK.
 END PROGRAM HUD-ENTITY-DATA.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LOADING-REASON.
*> USING CLIENT-STATE, old dimension name, new dimension name (PIC X(64)): LL-REASON of a Respawn (39 section 8.4): none for the same dimension or
*> while the player is dying (health 0 or less); else the Nether portal when either is the Nether, the End portal when either is the End, else other.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-NETHER              PIC X(64) VALUE "minecraft:the_nether".
 01 WS-END                 PIC X(64) VALUE "minecraft:the_end".
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-OLD                  PIC X(64).
 01 L-NEW                  PIC X(64).
 PROCEDURE DIVISION USING CLIENT-STATE L-OLD L-NEW.
     MOVE 0 TO LL-REASON
     IF L-OLD = L-NEW OR PL-HEALTH <= 0
         GOBACK
     END-IF
     EVALUATE TRUE
         WHEN L-OLD = WS-NETHER OR L-NEW = WS-NETHER
             MOVE 1 TO LL-REASON
         WHEN L-OLD = WS-END OR L-NEW = WS-END
             MOVE 2 TO LL-REASON
         WHEN OTHER
             MOVE 3 TO LL-REASON
     END-EVALUATE
     GOBACK.
 END PROGRAM LOADING-REASON.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EXPLODE-READ.
*> USING CLIENT-STATE, packet (PROTO-PACKET reader): Explode 0x24 (05a): centre (3 doubles), radius (float), block count (Int), the optional knockback
*> (Boolean, then 3 doubles); the particle, sound and block particles after it are read by EXPLODE-PARTICLES-READ
*> (particles-explode.cob; CC-0102). A knockback is added to all three components of the
*> player's velocity and nothing else changes (59 section 13.1).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-RADIUS              FLOAT-SHORT.
 01 WS-BLOCKS              BINARY-LONG.
 01 WS-PRESENT             BINARY-LONG.
 01 WS-KX                  FLOAT-LONG.
 01 WS-KY                  FLOAT-LONG.
 01 WS-KZ                  FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-X
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Y
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Z
     CALL "PB-GET-FLOAT" USING PB-BUFFER WS-RADIUS
     CALL "PB-GET-INT" USING PB-BUFFER WS-BLOCKS
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-PRESENT
     IF WS-PRESENT = 1
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-KX
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-KY
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-KZ
         COMPUTE PL-VX = PL-VX + WS-KX
         COMPUTE PL-VY = PL-VY + WS-KY
         COMPUTE PL-VZ = PL-VZ + WS-KZ
     END-IF
     CALL "EXPLODE-PARTICLES-READ" USING CLIENT-STATE PB-BUFFER WS-X WS-Y WS-Z WS-RADIUS WS-BLOCKS
     GOBACK.
 END PROGRAM EXPLODE-READ.
