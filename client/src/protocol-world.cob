*> The client side of the protocol, entering a world (docs/protocol/05a, 06): Login and Respawn read
*> (PLAY-LOGIN-READ, PLAY-RESPAWN-READ: the dimension the server names) and DIMENSION-ENTER (the dimension's height
*> range and sky light from the dimension_type registry, the replica emptied, the world screen shown). Chunks
*> themselves are decoded by REPLICA-CHUNK-LOAD (world-replica.cob, both the 001 and the 24-section forms).
*> Split from protocol-client.cob (T2944).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SPAWN-INFO-FLAT.
*> USING CLIENT-STATE, packet (positioned after the spawn info's game mode, 05b CommonPlayerSpawnInfo): reads the
*> previous game mode (OptionalVarInt), Is debug and Is flat; PL-FLAT is the flat flag (56 5.3: horizon height and
*> void darkness onset of a superflat world, sky.cob).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-VALUE               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-VALUE
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-VALUE
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-VALUE
     MOVE WS-VALUE TO PL-FLAT
     GOBACK.
 END PROGRAM SPAWN-INFO-FLAT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAY-LOGIN-READ.
*> USING CLIENT-STATE, packet (play Login, 05a 0x32): the player's entity id, the dimension names
*> (every dimension the server has, the first CL-MAX-LEVELS kept), view distance, the
*> dimension and its type's height range and sky light (from the dimension_type registry), the game
*> mode (health 20 until Set Health); the dimension is entered (DIMENSION-ENTER) and the entity
*> replica and player list emptied.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-VALUE               BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-NAME                PIC X(64).
 01 WS-CAP                 BINARY-LONG VALUE 64.
 01 WS-LENGTH              BINARY-LONG.
 01 WS-LONG                BINARY-DOUBLE.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     CALL "PB-GET-INT" USING PB-BUFFER PL-ENTITY-ID
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-VALUE
     MOVE WS-VALUE TO PL-HARDCORE
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-COUNT
     MOVE 0 TO PL-LEVEL-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT
         MOVE SPACES TO WS-NAME
         CALL "PB-GET-IDENTIFIER" USING PB-BUFFER WS-NAME WS-CAP WS-LENGTH
         IF PL-LEVEL-COUNT < CL-MAX-LEVELS
             ADD 1 TO PL-LEVEL-COUNT
             MOVE WS-NAME TO PL-LEVEL(PL-LEVEL-COUNT)
         END-IF
     END-PERFORM
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-VALUE
     CALL "PB-GET-VARINT" USING PB-BUFFER PL-VIEW-DISTANCE
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-VALUE
     PERFORM 3 TIMES
         CALL "PB-GET-BOOL" USING PB-BUFFER WS-VALUE
     END-PERFORM
     CALL "PB-GET-VARINT" USING PB-BUFFER PL-DIM-TYPE
     MOVE SPACES TO PL-DIM-NAME
     CALL "PB-GET-IDENTIFIER" USING PB-BUFFER PL-DIM-NAME WS-CAP WS-LENGTH
     CALL "PB-GET-LONG" USING PB-BUFFER WS-LONG
     CALL "PB-GET-VARINT" USING PB-BUFFER PL-MODE
     CALL "SPAWN-INFO-FLAT" USING CLIENT-STATE PB-BUFFER
*>   The rest of the Login packet (57-3 section 7): the last death location, the portal cooldown, the sea level, onlineMode and enforcesSecureChat (57-5 section 2.2);
*>   the chat's next global index starts at 0.
     MOVE 0 TO HX-CHAT-INDEX HX-ENFORCES
     IF PB-POS < PB-LENGTH
         CALL "PB-GET-BOOL" USING PB-BUFFER WS-VALUE
         IF WS-VALUE = 1
             MOVE SPACES TO WS-NAME
             CALL "PB-GET-IDENTIFIER" USING PB-BUFFER WS-NAME WS-CAP WS-LENGTH
             CALL "PB-GET-LONG" USING PB-BUFFER WS-LONG
         END-IF
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-VALUE
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-VALUE
         CALL "PB-GET-BOOL" USING PB-BUFFER WS-VALUE
         CALL "PB-GET-BOOL" USING PB-BUFFER WS-VALUE
         IF PB-ERROR = 0
             MOVE WS-VALUE TO HX-ENFORCES
         END-IF
     END-IF
     MOVE 20 TO PL-HEALTH
     CALL "HUD-NEW-PLAYER" USING CLIENT-STATE
     CALL "DIMENSION-ENTER" USING CLIENT-STATE
     CALL "ENTITIES-CLEAR" USING CLIENT-STATE
     GOBACK.
 END PROGRAM PLAY-LOGIN-READ.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAY-RESPAWN-READ.
*> USING CLIENT-STATE, packet (Respawn, 05b 0x54: CommonPlayerSpawnInfo, data to keep): the
*> dimension, its type and the game mode; the dimension is entered (a respawn after death and
*> travel alike: the old dimension's replica and meshes are dropped, the new type's height range
*> and sky light taken) and the entities seen are forgotten (the server adds them again; the
*> player list stays). Inventory, health and food are kept until the server says otherwise
*> (standin-content §15.5: travel keeps them).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-CAP                 BINARY-LONG VALUE 64.
 01 WS-LENGTH              BINARY-LONG.
 01 WS-LONG                BINARY-DOUBLE.
 01 WS-OLD                 PIC X(64).
 01 WS-PRESENT             BINARY-LONG.
 01 WS-DEATH-DIM           PIC X(64).
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-VALUE               BINARY-LONG.
 01 WS-KEEP                BINARY-LONG.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER.
     MOVE PL-DIM-NAME TO WS-OLD
     CALL "PB-GET-VARINT" USING PB-BUFFER PL-DIM-TYPE
     MOVE SPACES TO PL-DIM-NAME
     CALL "PB-GET-IDENTIFIER" USING PB-BUFFER PL-DIM-NAME WS-CAP WS-LENGTH
     CALL "PB-GET-LONG" USING PB-BUFFER WS-LONG
     CALL "PB-GET-VARINT" USING PB-BUFFER PL-MODE
     CALL "SPAWN-INFO-FLAT" USING CLIENT-STATE PB-BUFFER
*>   The rest of the spawn info (the last death location, the portal cooldown, the sea level) and the data to keep.
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-PRESENT
     IF WS-PRESENT = 1
         CALL "PB-GET-IDENTIFIER" USING PB-BUFFER WS-DEATH-DIM WS-CAP WS-LENGTH
         CALL "PB-GET-POSITION" USING PB-BUFFER WS-BX WS-BY WS-BZ
     END-IF
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-VALUE
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-VALUE
     MOVE 0 TO WS-KEEP
     CALL "PB-GET-BYTE" USING PB-BUFFER WS-KEEP
     MOVE PL-VX TO WS-VX
     MOVE PL-VY TO WS-VY
     MOVE PL-VZ TO WS-VZ
     CALL "HUD-NEW-PLAYER" USING CLIENT-STATE
     CALL "LOADING-REASON" USING CLIENT-STATE WS-OLD PL-DIM-NAME
     CALL "DIMENSION-ENTER" USING CLIENT-STATE
     CALL "ENTITIES-FORGET" USING CLIENT-STATE
*>   The new player (59 section 13.2): bit 0x02 of the data to keep copies the old velocity, else it is zero; bit 0x01 copies
*>   the attribute map with all modifiers, else only the base values.
     MOVE 0 TO PL-VX PL-VY PL-VZ
     IF FUNCTION MOD(WS-KEEP, 4) >= 2
         MOVE WS-VX TO PL-VX
         MOVE WS-VY TO PL-VY
         MOVE WS-VZ TO PL-VZ
     END-IF
     IF FUNCTION MOD(WS-KEEP, 2) = 0
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
             MOVE 0 TO AM-MOD-COUNT(WS-I)
         END-PERFORM
         MOVE 0 TO PL-SPRINT-SEEN
     END-IF
     GOBACK.
 END PROGRAM PLAY-RESPAWN-READ.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DIMENSION-ENTER.
*> USING CLIENT-STATE (PL-DIM-TYPE set): the type's height range and sky light from the
*> dimension_type registry (else 0, 256 and sky light), not loaded or positioned yet, no fall
*> under way, no hurt indication, not sprinting or eating; the replica is emptied and the world
*> screen shown.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-D                   BINARY-LONG.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-WORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO PL-MIN-Y PL-LOADED PL-POSITIONED PL-BATCHES PL-VY PL-HURT-UNTIL PL-WAIT
     MOVE CL-NOW-MS TO PL-WAIT-START
     MOVE 0 TO PL-SPRINT-TRIG PL-OLD-FWD PL-OLD-SHIFT PL-OLD-JUMP PL-FLY-TRIG PL-SENT-SPRINT
     MOVE 0 TO PL-SPRINTING PL-EATING PL-USING PL-USE-KIND PL-POSE PL-EYE PL-SNEAK-FLAG PL-GLIDING PL-OSET PL-SLEEP
*>   A new player entity starts with no walk distance, bob amount, hurt direction or death time (53 section 15.2).
     MOVE 0 TO PL-WALK PL-WALK-O PL-BOB PL-BOB-O PL-HURT-DIR PL-DEATH-TIME
*>   Its water vision counter starts at 0 (12 section 3.3b: Respawn builds a new local player).
     MOVE 0 TO PL-WATER-VISION-TIME
     MOVE 256 TO PL-HEIGHT
     MOVE 1 TO PL-HAS-SKY
     MOVE 0 TO PL-CARDINAL PL-AMBIENT
     COMPUTE WS-D = PL-DIM-TYPE + 1
     IF WS-D >= 1 AND WS-D <= RG-DIM-COUNT
         MOVE RG-DIM-CARDINAL(WS-D) TO PL-CARDINAL
         MOVE RG-DIM-AMBIENT(WS-D) TO PL-AMBIENT
         MOVE RG-DIM-MIN-Y(WS-D) TO PL-MIN-Y
         MOVE RG-DIM-HEIGHT(WS-D) TO PL-HEIGHT
         MOVE RG-DIM-HAS-SKY(WS-D) TO PL-HAS-SKY
     END-IF
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     GOBACK.
 END PROGRAM DIMENSION-ENTER.
