*> The entity replica and the player list (data-model §3 "replica: client"; docs/protocol/05a 0x01,
*> 0x36, 0x37, 0x39, 0x46, 0x47, 0x55, 05b 0x4E, 0x80; 09 §3.2): ENTITY-PACKET applies one of
*> those packets. Add Entity takes a free row (or the row of the same id, replaced); Move Entity
*> applies its VecDelta to the last known position (each Short is 1/4096 block: new =
*> (round(base x 4096) + delta) / 4096; the stepped form applies each step in turn); Teleport
*> Entity sets the position and rotation (CobolCraft sends relative flags 0, absolute); Rotate
*> Head sets the head yaw; Remove Entities frees the rows. Packets about an entity the client does
*> not have are read and ignored. Player Info Update with the action set ADD_PLAYER only (the one
*> CobolCraft sends) keeps each profile's UUID and name (properties skipped); other action sets
*> are ignored. Player Info Remove forgets the profiles. ENTITY-FIND looks an id up, ENTITY-NAME
*> gives the player-list name of an entity's UUID, ENTITIES-CLEAR empties both, ENTITIES-FORGET
*> only the entities (Respawn: the player list stays).
*> Ground items (US5; standin-content §3, §9; 09 §3.3; 05b 0x65, 0x67, 0x7F): Add Entity keeps the
*> initial motion and starts with an empty stack; Set Entity Data keeps the stack of entry index 0
*> with serializer 7 (ITEM_STACK, the loose_item's only metadata) and skips the other entries it can
*> read (a serializer proto does not know ends the list); Set Entity Motion keeps the motion
*> (the server moves the item with Teleport Entity each tick it moves, so the client only stores
*> it); Take Item Entity takes the amount from the collected item's stack and frees the row once
*> nothing is left (a partial pickup leaves the item, standin §9.3).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITIES-CLEAR.
*> USING CLIENT-STATE.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     INITIALIZE EN-STATE
     GOBACK.
 END PROGRAM ENTITIES-CLEAR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITIES-FORGET.
*> USING CLIENT-STATE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-R                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         INITIALIZE EN-ENTITY(WS-R)
     END-PERFORM
     MOVE 0 TO EN-COUNT
     GOBACK.
 END PROGRAM ENTITIES-FORGET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-FIND.
*> USING CLIENT-STATE, entity id, row out (0 = not in the replica).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-R                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-ROW.
     MOVE 0 TO L-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT OR L-ROW > 0
         IF EN-USED(WS-R) = 1 AND EN-ID(WS-R) = L-ID
             MOVE WS-R TO L-ROW
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM ENTITY-FIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-NAME.
*> USING CLIENT-STATE, row, name out (PIC X(16)), length out (0 = the UUID is not in the player
*> list).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-P                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-NAME                 PIC X(16).
 01 L-LENGTH               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-NAME L-LENGTH.
     MOVE 0 TO L-LENGTH
     MOVE SPACES TO L-NAME
     PERFORM VARYING WS-P FROM 1 BY 1 UNTIL WS-P > PI-COUNT OR L-LENGTH > 0
         IF PI-USED(WS-P) = 1 AND PI-UUID(WS-P) = EN-UUID(L-ROW)
             MOVE PI-NAME(WS-P) TO L-NAME
             MOVE PI-NAME-LENGTH(WS-P) TO L-LENGTH
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM ENTITY-NAME.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-ATTACK-BOX.
*> USING CLIENT-STATE, entity row, registry key (PIC X(22)), size text ("0.6 x 1.95", PIC X(15)), category (PIC X(26)): the pick box of a
*> standard entity row (21 section 2: width x height; the box is centred on the entity's x and z, from its y up; RAYCAST takes the box of an item frame, a glow item frame and a
*> painting from its facing instead) and whether the crosshair picks the type (61 section 4.3). Not pickable are the types of the base default (area_effect_cloud, the three
*> displays, evoker_fangs, experience_orb, eye_of_ender, item, lightning_bolt, marker, ominous_item_spawner), the projectiles outside the tag redirectable_projectile as shipped
*> and the three arrow types; every other type is pickable. The ender dragon's parts are not rows of the replica: the dragon's own row is the one that is picked.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-WIDTH               PIC X(15).
 01 WS-HEIGHT              PIC X(15).
 01 WS-N                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-KEY                  PIC X(22).
 01 L-SIZE                 PIC X(15).
 01 L-CATEGORY             PIC X(26).
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-KEY L-SIZE L-CATEGORY.
     MOVE SPACES TO WS-WIDTH WS-HEIGHT
     UNSTRING L-SIZE DELIMITED BY " x " INTO WS-WIDTH WS-HEIGHT
     COMPUTE EN-BOX-HALF(L-ROW) = FUNCTION NUMVAL(WS-WIDTH) / 2
     COMPUTE EN-BOX-HEIGHT(L-ROW) = FUNCTION NUMVAL(WS-HEIGHT)
     MOVE 1 TO EN-BOX-ATTACK(L-ROW)
     EVALUATE L-KEY
         WHEN "area_effect_cloud"
         WHEN "block_display"
         WHEN "item_display"
         WHEN "text_display"
         WHEN "evoker_fangs"
         WHEN "experience_orb"
         WHEN "eye_of_ender"
         WHEN "item"
         WHEN "lightning_bolt"
         WHEN "marker"
         WHEN "ominous_item_spawner"
         WHEN "dragon_fireball"
         WHEN "egg"
         WHEN "ender_pearl"
         WHEN "experience_bottle"
         WHEN "firework_rocket"
         WHEN "fishing_bobber"
         WHEN "lingering_potion"
         WHEN "llama_spit"
         WHEN "small_fireball"
         WHEN "snowball"
         WHEN "splash_potion"
         WHEN "wither_skull"
         WHEN "arrow"
         WHEN "spectral_arrow"
         WHEN "trident"
             MOVE 0 TO EN-BOX-ATTACK(L-ROW)
     END-EVALUATE
     GOBACK.
 END PROGRAM ENTITY-ATTACK-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-PACKET.
*> USING CLIENT-STATE, packet PB-BUFFER (PB-POS after the id), packet id (1, 54, 55, 57, 70, 71,
*> 78, 85, 101, 103, 104, 123, 127 or 128). 104 is Set Equipment (EN-EQ). 123 is Swing Animation (54 section 2.1); the walk animation is ticked by ENTITIES-ANIM-TICK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OWN-UUID            PIC X(16).
 COPY CLCONST.
 COPY CONTENT.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-ENTITY-VIEW REDEFINES WS-ENTITY-ROW.
    05 FILLER              PIC X(3).
    05 WS-ER-KEY           PIC X(22).
    05 WS-ER-SIZE          PIC X(15).
    05 WS-ER-CATEGORY      PIC X(26).
 01 WS-STATUS              BINARY-LONG.
 01 WS-ROWS                BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-BABY-INDEX          BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-PROPS               BINARY-LONG.
 01 WS-STEPS               BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-SWELL               FLOAT-LONG.
 01 WS-ACTIONS             BINARY-LONG.
 01 WS-PRESENT             BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-DATA                BINARY-LONG.
 01 WS-UUID                PIC X(16).
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-V                   FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT.
 01 WS-PITCH               FLOAT-SHORT.
 01 WS-HEAD                FLOAT-SHORT.
 01 WS-D.
    05 WS-DELTA            BINARY-LONG OCCURS 3 TIMES.
 01 WS-POS.
    05 WS-P                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-NAME                PIC X(16).
 01 WS-NAME-CAP            BINARY-LONG VALUE 16.
 01 WS-NAME-LENGTH         BINARY-LONG.
 01 WS-TEXT                PIC X(32767).
 01 WS-TEXT-CAP            BINARY-LONG VALUE 32767.
 01 WS-TEXT-LENGTH         BINARY-LONG.
 01 WS-MAX-NAME            BINARY-LONG VALUE 16.
 01 WS-MAX-TEXT            BINARY-LONG VALUE 32767.
 01 WS-COLLECTOR           BINARY-LONG.
 01 WS-AMOUNT              BINARY-LONG.
 01 WS-HAND                BINARY-LONG.
 01 WS-SWTYPE              BINARY-LONG.
 01 WS-DUR                 BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-ROTFLAG             BINARY-LONG.
 01 WS-SNAP                BINARY-LONG.
 COPY CLLERP.
 COPY PROTO REPLACING LEADING ==PB-== BY ==MD-==.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY PROTO.
 01 L-PACKET               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE PB-BUFFER L-PACKET.
     EVALUATE L-PACKET
         WHEN 1
*>           Add Entity.
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-GET-UUID" USING PB-BUFFER WS-UUID
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-TYPE
             CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-X
             CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Y
             CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Z
             CALL "PB-GET-LPVEC3" USING PB-BUFFER WS-VX WS-VY WS-VZ
             CALL "PB-GET-ANGLE" USING PB-BUFFER WS-PITCH
             CALL "PB-GET-ANGLE" USING PB-BUFFER WS-YAW
             CALL "PB-GET-ANGLE" USING PB-BUFFER WS-HEAD
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-DATA
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT OR WS-ROW > 0
                 IF EN-USED(WS-R) = 0
                     MOVE WS-R TO WS-ROW
                 END-IF
             END-PERFORM
             IF WS-ROW = 0 AND EN-COUNT < CL-MAX-ENTITIES
                 ADD 1 TO EN-COUNT
                 MOVE EN-COUNT TO WS-ROW
             END-IF
             IF WS-ROW > 0
                 MOVE 1 TO EN-USED(WS-ROW)
                 MOVE 0 TO EN-ON-GROUND(WS-ROW)
                 MOVE WS-ID TO EN-ID(WS-ROW)
                 MOVE WS-TYPE TO EN-TYPE(WS-ROW)
                 MOVE WS-UUID TO EN-UUID(WS-ROW)
                 MOVE WS-X TO EN-X(WS-ROW)
                 MOVE WS-Y TO EN-Y(WS-ROW)
                 MOVE WS-Z TO EN-Z(WS-ROW)
                 MOVE WS-YAW TO EN-YAW(WS-ROW)
                 MOVE WS-PITCH TO EN-PITCH(WS-ROW)
                 MOVE WS-HEAD TO EN-HEAD-YAW(WS-ROW)
*>               The rotation of the previous tick is this one (smooth.cob: no turn to lerp over).
                 MOVE WS-YAW TO EN-OYAW(WS-ROW)
                 MOVE WS-PITCH TO EN-OPITCH(WS-ROW)
                 MOVE WS-HEAD TO EN-OHEAD(WS-ROW)
*>               A new living entity's body yaw is the packet's head yaw (44-8 section 15.11.5); no body rule until the type is known.
                 MOVE WS-HEAD TO EN-BODY-YAW(WS-ROW) EN-OBODY(WS-ROW)
                 MOVE 0 TO EN-BODY-RULE(WS-ROW) EN-BODY-STABLE(WS-ROW) EN-BODY-LAST(WS-ROW)
                 MOVE 75 TO EN-BODY-M(WS-ROW)
                 MOVE WS-VX TO EN-VX(WS-ROW)
                 MOVE WS-VY TO EN-VY(WS-ROW)
                 MOVE WS-VZ TO EN-VZ(WS-ROW)
                 MOVE 0 TO EN-STACK-COUNT(WS-ROW) EN-STACK-ITEM(WS-ROW) EN-STACK-FOIL(WS-ROW)
*>               A world of the standard set: EN-TYPE is the entity_type registry id, so keep its key and the model row
*>               of CL-MODELS that draws it (0 = none); a cobolcraft world's EN-TYPE is a stand-in type.
                 MOVE 0 TO EN-BOX-ATTACK(WS-ROW)
                 MOVE 0 TO EN-VANILLA(WS-ROW) EN-MODEL(WS-ROW) EN-VALUE(WS-ROW) EN-SWELL-BASE(WS-ROW) EN-SWELL-MS(WS-ROW)
                 MOVE 0 TO EN-FLAGS(WS-ROW) EN-POSE(WS-ROW) EN-LIVING(WS-ROW) EN-PARTS(WS-ROW) EN-BED-SET(WS-ROW)
                 MOVE 0 TO EN-USE-ACTIVE(WS-ROW) EN-USE-ITEM(WS-ROW) EN-USE-LEFT(WS-ROW)
*>               The walk animation and the swing start at rest (54 section 1.1); the position of the previous tick is this one.
                 MOVE 0 TO EN-WALK-SPEED-OLD(WS-ROW) EN-WALK-SPEED(WS-ROW) EN-WALK-POS(WS-ROW)
                 MOVE 1 TO EN-WALK-SCALE(WS-ROW)
                 MOVE 1 TO EN-ATTR-SCALE(WS-ROW)
                 MOVE WS-X TO EN-OX(WS-ROW)
                 MOVE WS-Y TO EN-OY(WS-ROW)
                 MOVE WS-Z TO EN-OZ(WS-ROW)
*>               No interpolation handler until the type is known (44-8 section 15.1); a new entity's interpolation target is the origin with no rotation (15.5).
                 MOVE 0 TO EN-IP-KIND(WS-ROW) EN-IP-S(WS-ROW) EN-IP-HEAD-N(WS-ROW) EN-IP-CUR(WS-ROW) EN-IP-HEAD(WS-ROW)
                 MOVE 0 TO EN-IP-TX(WS-ROW) EN-IP-TY(WS-ROW) EN-IP-TZ(WS-ROW) EN-IP-TYAW(WS-ROW) EN-IP-TPITCH(WS-ROW)
                 CALL "ENTITY-LERP-CANCEL" USING CLIENT-STATE WS-ROW
                 MOVE WS-X TO EN-CB-X(WS-ROW)
                 MOVE WS-Y TO EN-CB-Y(WS-ROW)
                 MOVE WS-Z TO EN-CB-Z(WS-ROW)
                 MOVE 0 TO EN-MOB-FLAGS(WS-ROW) EN-BABY(WS-ROW) EN-DARK(WS-ROW) EN-DARK-MS(WS-ROW)
                 MOVE 0 TO EN-SW-ACTIVE(WS-ROW) EN-SW-TICKS(WS-ROW) EN-SW-DUR(WS-ROW) EN-SW-HAND(WS-ROW) EN-SW-TYPE(WS-ROW)
                 MOVE 0 TO EN-SW-ANIM(WS-ROW) EN-AGE(WS-ROW)
                 MOVE 0 TO EN-SQ(WS-ROW) EN-SQ-OLD(WS-ROW) EN-SQ-TGT(WS-ROW) EN-WOG(WS-ROW)
                 MOVE 0 TO EN-DRY(WS-ROW) EN-TM(WS-ROW) EN-TA(WS-ROW) EN-RS(WS-ROW) EN-XR(WS-ROW) EN-ZR(WS-ROW)
*>               The squid's tentacle speed, 0.1 to 0.2 (21 section 4.5 draws it at random; the client keeps a value from the entity id).
                 COMPUTE EN-TS(WS-ROW) = 0.1 + FUNCTION MOD(WS-ID * 37, 100) / 1000
                 MOVE 0 TO EN-FA(WS-ROW)
                 MOVE 0 TO EN-TGT(WS-ROW)
                 MOVE 0 TO EN-AX-PD(WS-ROW)
                 PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
                     MOVE 0 TO EN-AX-T(WS-ROW, WS-I) EN-AX-O(WS-ROW, WS-I)
                 END-PERFORM
                 MOVE 0 TO EN-AX-BS(WS-ROW) EN-AX-BT(WS-ROW)
                 MOVE 1 TO EN-HP(WS-ROW)
                 MOVE 1 TO EN-SB(WS-ROW)
                 MOVE 2 TO EN-FDIR(WS-ROW)
                 MOVE WS-DATA TO EN-BSTATE(WS-ROW)
                 MOVE 0 TO EN-FROT(WS-ROW)
                 MOVE 0 TO EN-DD(WS-ROW) EN-NCI(WS-ROW) EN-BP(WS-ROW) EN-BX(WS-ROW) EN-BY(WS-ROW) EN-BZ(WS-ROW)
                 MOVE 0 TO EN-DPH(WS-ROW) EN-DPT(WS-ROW)
                 MOVE WS-PITCH TO EN-AX-XR(WS-ROW)
                 MOVE WS-YAW TO EN-AX-YR(WS-ROW)
                 MOVE 0 TO EN-BHT(WS-ROW) EN-BHD(WS-ROW) EN-BDM(WS-ROW) EN-BBT(WS-ROW) EN-BBM(WS-ROW) EN-BBA(WS-ROW) EN-BUW(WS-ROW)
                 MOVE 22 TO EN-FL(WS-ROW)
                 MOVE 0 TO EN-ARMA(WS-ROW) EN-ARMA-TICKS(WS-ROW) EN-ARMA-RCV(WS-ROW)
                 MOVE -2147483648 TO EN-ARMA-OUT(WS-ROW) EN-ARMA-UP(WS-ROW) EN-ARMA-PEEK(WS-ROW)
                 MOVE -1 TO EN-VAR(WS-ROW) EN-VAR2(WS-ROW) EN-VAR3(WS-ROW)
                 MOVE 0 TO EN-X1(WS-ROW) EN-OVL(WS-ROW) EN-OVN(WS-ROW)
                 MOVE 0 TO EN-PG-CHARGING(WS-ROW) EN-PG-DANCING(WS-ROW) EN-PG-USE(WS-ROW)
                 PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
                     MOVE 0 TO EN-EQ(WS-ROW, WS-I)
                     MOVE -1 TO EN-EQ-DYE(WS-ROW, WS-I)
                     MOVE 0 TO EN-EQ-TRIM-MAT(WS-ROW, WS-I) EN-EQ-TRIM-PAT(WS-ROW, WS-I) EN-EQ-FOIL(WS-ROW, WS-I) EN-EQ-NOINST(WS-ROW, WS-I)
                     MOVE 0 TO EN-EQ-CHARGED(WS-ROW, WS-I)
                 END-PERFORM
                 MOVE -1 TO EN-HB-BASE(WS-ROW, 1) EN-HB-BASE(WS-ROW, 2)
                 MOVE 0 TO EN-HB-COUNT(WS-ROW, 1) EN-HB-COUNT(WS-ROW, 2)
                 MOVE 0 TO EN-HAND-OK(WS-ROW, 1) EN-HAND-OK(WS-ROW, 2) EN-HAND-FOK(WS-ROW, 1) EN-HAND-FOK(WS-ROW, 2)
                 MOVE 14 TO EN-X2(WS-ROW)
                 MOVE -1 TO EN-X3(WS-ROW)
                 MOVE -1 TO EN-SWELL-DIR(WS-ROW)
                 MOVE SPACES TO EN-KEY(WS-ROW)
                 IF CT-OPEN = 1 AND CT-SET-TYPE NOT = CT-TYPE-COBOLCRAFT
                     MOVE 1 TO EN-VANILLA(WS-ROW)
                     CALL "ENTITY-ROW-AT" USING WS-TYPE WS-ENTITY-ROW WS-STATUS WS-ROWS
                     IF WS-STATUS = CT-OK
                         MOVE WS-ER-KEY TO EN-KEY(WS-ROW)
                         CALL "ENTITY-LERP-KIND" USING CLIENT-STATE WS-ROW WS-ER-KEY WS-ER-CATEGORY
                         CALL "ENTITY-MODEL-FIND" USING EN-KEY(WS-ROW) EN-MODEL(WS-ROW)
*>                       A villager's data that never arrives is the default one (plains, no profession, level 1), which the layers draw (34-3 1.5).
                         IF EN-KEY(WS-ROW) = "villager" OR "zombie_villager"
                             MOVE 2 TO EN-VAR(WS-ROW)
                             MOVE 0 TO EN-VAR2(WS-ROW)
                             MOVE 1 TO EN-VAR3(WS-ROW)
                         END-IF
                         CALL "ENTITY-ATTACK-BOX" USING CLIENT-STATE WS-ROW WS-ER-KEY WS-ER-SIZE WS-ER-CATEGORY
                     END-IF
                 END-IF
             END-IF
         WHEN 101
*>           Set Entity Data: entries until the 0xFF terminator.
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             MOVE 0 TO MD-MD-INDEX
             PERFORM UNTIL MD-MD-INDEX = PB-MD-END OR PB-ERROR = 1
                 CALL "PB-GET-METADATA-ENTRY-X" USING PB-BUFFER MD-METADATA-ENTRY-X
                 MOVE MD-MX-INDEX TO MD-MD-INDEX
                 MOVE MD-MX-SERIALIZER TO MD-MD-SERIALIZER
                 MOVE MD-MX-INT TO MD-MD-INT
                 MOVE MD-MX-FLOAT(1) TO MD-MD-FLOAT
                 MOVE MD-MX-IS-COUNT TO MD-MD-IS-COUNT
                 MOVE MD-MX-IS-ITEM TO MD-MD-IS-ITEM
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END AND WS-ROW > 0
                     CALL "ENTITY-VARIANT-SET" USING CLIENT-STATE WS-ROW MD-MD-INDEX MD-MD-SERIALIZER MD-MD-INT
                         MD-MX-INT-2 MD-MX-INT-3 MD-MX-LONG
                 END-IF
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END AND WS-ROW > 0
                     CALL "ENTITY-NAME-SET" USING CLIENT-STATE WS-ROW MD-MD-INDEX MD-MD-SERIALIZER MD-MX-PRESENT
                         MD-MX-DATA-LENGTH MD-MX-DATA
                 END-IF
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END AND WS-ROW > 0
                     CALL "ENTITY-PAINTING-SET" USING CLIENT-STATE WS-ROW MD-MD-INDEX MD-MD-SERIALIZER
                         MD-MX-DATA-LENGTH MD-MX-DATA
                 END-IF
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END AND WS-ROW > 0
                     CALL "ENTITY-BOAT-SET" USING CLIENT-STATE WS-ROW MD-MD-INDEX MD-MD-SERIALIZER MD-MD-INT MD-MD-FLOAT
                 END-IF
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END AND WS-ROW > 0
                     CALL "ENTITY-ARMADILLO-SET" USING CLIENT-STATE WS-ROW MD-MD-INDEX MD-MD-SERIALIZER MD-MD-INT
                 END-IF
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END AND WS-ROW > 0
                     CALL "ENTITY-CRYSTAL-SET" USING CLIENT-STATE WS-ROW MD-MD-INDEX MD-MD-SERIALIZER MD-MD-INT
                 END-IF
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END
                     CALL "ENTITY-DRAGON-SET" USING CLIENT-STATE WS-ID MD-MD-INDEX MD-MD-SERIALIZER MD-MD-FLOAT
                         MD-MX-POS-X MD-MX-POS-Y MD-MX-POS-Z MD-MX-PRESENT
                 END-IF
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END
                     CALL "ENTITY-DRAGON-PHASE-SET" USING CLIENT-STATE WS-ID MD-MD-INDEX MD-MD-SERIALIZER MD-MD-INT
                 END-IF
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END
                     CALL "HUD-ENTITY-DATA" USING CLIENT-STATE WS-ID MD-MD-INDEX MD-MD-SERIALIZER MD-MD-INT
                         MD-MD-FLOAT
                 END-IF
*>               The item stack of a stand-in loose item is entry 0; the item entity of a standard world has it as entry 8 (21 App A DATA_ITEM).
                 IF WS-ROW > 0 AND MD-MD-SERIALIZER = PB-MDS-ITEM-STACK
                         AND (MD-MD-INDEX = 0 OR (MD-MD-INDEX = 8 AND EN-VANILLA(WS-ROW) = 1 AND (EN-KEY(WS-ROW) = "item" OR "snowball" OR "egg"
                                 OR "ender_pearl" OR "splash_potion" OR "lingering_potion" OR "experience_bottle" OR "eye_of_ender" OR "fireball"
                                 OR "small_fireball" OR "firework_rocket" OR "ominous_item_spawner"))
                             OR (MD-MD-INDEX = 9 AND EN-VANILLA(WS-ROW) = 1 AND (EN-KEY(WS-ROW) = "item_frame" OR "glow_item_frame")))
                     MOVE MD-MD-IS-COUNT TO EN-STACK-COUNT(WS-ROW)
                     MOVE MD-MD-IS-ITEM TO EN-STACK-ITEM(WS-ROW)
                     MOVE MD-MX-IS-FOIL TO EN-STACK-FOIL(WS-ROW)
                 END-IF
*>               The orb's value (entry 8) and the creeper's swell direction (entry 16), both INT: the swell counter is kept as it was when
*>               the direction changes (CREEPER-SWELL), then runs from there.
*>               The pose (entry 6) of the own entity and the sleeping position (entry 14) of any entity (sleeping.cob).
                 IF PB-ERROR = 0 AND MD-MD-INDEX NOT = PB-MD-END
                     CALL "SLEEP-DATA-SET" USING CLIENT-STATE WS-ID WS-ROW MD-MX-INDEX MD-MX-SERIALIZER MD-MX-INT MD-MX-PRESENT
                         MD-MX-POS-X MD-MX-POS-Y MD-MX-POS-Z
                 END-IF
*>               The shared flags byte (entry 0) and the pose (entry 6) of a player (53 section 10).
                 IF WS-ROW > 0 AND MD-MD-INDEX = 0 AND MD-MD-SERIALIZER = PB-MDS-BYTE
                     MOVE MD-MD-INT TO EN-FLAGS(WS-ROW)
                 END-IF
                 IF WS-ROW > 0 AND MD-MD-INDEX = 6 AND MD-MD-SERIALIZER = PB-MDS-POSE
                     MOVE MD-MD-INT TO EN-POSE(WS-ROW)
                 END-IF
                 IF WS-ROW > 0 AND MD-MD-INDEX = 8 AND MD-MD-SERIALIZER = PB-MDS-BYTE
                     MOVE MD-MD-INT TO EN-LIVING(WS-ROW)
*>                   The viewer's use start and clear tests run for every received entry 8 (58 section 2.3).
                     CALL "ENTITY-USE-ENTRY8" USING CLIENT-STATE WS-ROW
                 END-IF
*>               The skin parts byte of a player (entry 16, BYTE, 47 section 5.3): the overlay layers the model shows.
                 IF WS-ROW > 0 AND MD-MD-INDEX = 16 AND MD-MD-SERIALIZER = PB-MDS-BYTE AND EN-KEY(WS-ROW) = "player"
                     MOVE MD-MD-INT TO EN-PARTS(WS-ROW)
                 END-IF
*>               The piglin's charging-crossbow flag (entry 18) and dancing flag (entry 19), BOOLEAN (57-1 section 3.4, 21 App A).
                 IF WS-ROW > 0 AND MD-MD-SERIALIZER = PB-MDS-BOOLEAN AND EN-KEY(WS-ROW) = "piglin"
                     IF MD-MD-INDEX = 18
                         MOVE MD-MD-INT TO EN-PG-CHARGING(WS-ROW)
                     END-IF
                     IF MD-MD-INDEX = 19
                         MOVE MD-MD-INT TO EN-PG-DANCING(WS-ROW)
                     END-IF
                 END-IF
*>               A mob's flags byte (entry 15: bit 4 aggressive, 54 section 2.3) and an ageable mob's baby flag (entry 16, BOOLEAN).
                 IF WS-ROW > 0 AND MD-MD-INDEX = 15 AND MD-MD-SERIALIZER = PB-MDS-BYTE
                     MOVE MD-MD-INT TO EN-MOB-FLAGS(WS-ROW)
                 END-IF
*>               A firework rocket's shot-at-angle flag (entry 10, BOOLEAN, 21 Appendix A) is kept in EN-X1 (34-9 section 7.2).
                 IF WS-ROW > 0 AND MD-MD-SERIALIZER = PB-MDS-BOOLEAN AND MD-MD-INDEX = 10 AND EN-KEY(WS-ROW) = "firework_rocket"
                     MOVE MD-MD-INT TO EN-X1(WS-ROW)
                 END-IF
                 IF WS-ROW > 0 AND MD-MD-SERIALIZER = PB-MDS-BOOLEAN
                     CALL "ENTITY-BABY-INDEX" USING EN-KEY(WS-ROW) WS-BABY-INDEX
                     IF MD-MD-INDEX = WS-BABY-INDEX
                         MOVE MD-MD-INT TO EN-BABY(WS-ROW)
                     END-IF
                 END-IF
                 IF WS-ROW > 0 AND MD-MD-SERIALIZER = PB-MDS-INT
                     IF MD-MD-INDEX = 8 AND (EN-KEY(WS-ROW) = "experience_orb" OR "tnt")
                         MOVE MD-MD-INT TO EN-VALUE(WS-ROW)
                     END-IF
                     IF MD-MD-INDEX = 18 AND EN-KEY(WS-ROW) = "glow_squid"
                         MOVE MD-MD-INT TO EN-DARK(WS-ROW)
                         MOVE CL-NOW-MS TO EN-DARK-MS(WS-ROW)
                     END-IF
                     IF MD-MD-INDEX = 16 AND EN-KEY(WS-ROW) = "creeper"
                         CALL "CREEPER-SWELL" USING CLIENT-STATE WS-ROW WS-SWELL
                         COMPUTE EN-SWELL-BASE(WS-ROW) = WS-SWELL
                         MOVE CL-NOW-MS TO EN-SWELL-MS(WS-ROW)
                         MOVE MD-MD-INT TO EN-SWELL-DIR(WS-ROW)
                     END-IF
                 END-IF
             END-PERFORM
         WHEN 103
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-GET-LPVEC3" USING PB-BUFFER WS-VX WS-VY WS-VZ
             IF WS-ID = PL-ENTITY-ID
                 CALL "PLAYER-MOTION-SET" USING CLIENT-STATE WS-VX WS-VY WS-VZ
             END-IF
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             IF WS-ROW > 0
                 MOVE WS-VX TO EN-VX(WS-ROW)
                 MOVE WS-VY TO EN-VY(WS-ROW)
                 MOVE WS-VZ TO EN-VZ(WS-ROW)
             END-IF
         WHEN 127
*>           Take Item Entity: collected, collector, amount.
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-COLLECTOR
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-AMOUNT
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             IF WS-ROW > 0
                 SUBTRACT WS-AMOUNT FROM EN-STACK-COUNT(WS-ROW)
             END-IF
             IF WS-ROW > 0 AND EN-STACK-COUNT(WS-ROW) <= 0
                 MOVE 0 TO EN-USED(WS-ROW)
             END-IF
         WHEN 54
         WHEN 55
*>           Move Entity Pos (Rot): properties (bit 0 on ground, the rest the step count), the
*>           delta in its linear (no steps) or stepped form, then for Pos Rot the angles.
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-PROPS
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             DIVIDE WS-PROPS BY 2 GIVING WS-STEPS REMAINDER WS-FLAGS
*>           The base of the delta is the end of the last movement packet (05a VecDelta): the row's own position while the type has no interpolation handler,
*>           the codec base (EN-CB-*) while it has one and the row is still on its way there (44-8 section 15.2).
             MOVE 0 TO WS-P(1) WS-P(2) WS-P(3)
             MOVE 1 TO WS-SNAP
             IF WS-ROW > 0
                 MOVE EN-X(WS-ROW) TO WS-P(1)
                 MOVE EN-Y(WS-ROW) TO WS-P(2)
                 MOVE EN-Z(WS-ROW) TO WS-P(3)
             END-IF
             IF WS-ROW > 0 AND EN-IP-KIND(WS-ROW) > 0
                 MOVE EN-CB-X(WS-ROW) TO WS-P(1)
                 MOVE EN-CB-Y(WS-ROW) TO WS-P(2)
                 MOVE EN-CB-Z(WS-ROW) TO WS-P(3)
                 MOVE 0 TO WS-SNAP
             END-IF
*>           The vehicle the local player rides is not interpolated: its packets apply at once, as before. A boat is the exception (44-8 sections 15.2 and 16.6;
*>           CC-0131): the boat the player steers is moved by this client, so a packet only sets the base of the position codec (WS-SNAP 2), and the boat the
*>           player sits in without steering is interpolated like any other.
             IF WS-ROW > 0 AND EN-IP-KIND(WS-ROW) > 0 AND EN-ID(WS-ROW) = PL-VEHICLE AND PL-RIDE-MODE NOT = 2
                 MOVE 1 TO WS-SNAP
                 CALL "ENTITY-LERP-CANCEL" USING CLIENT-STATE WS-ROW
             END-IF
             IF WS-ROW > 0 AND EN-ID(WS-ROW) = PL-VEHICLE AND PL-RIDE-MODE = 1
                 MOVE 2 TO WS-SNAP
             END-IF
*>           The path: one entry in the linear form, an entry per step in the stepped form (a ninth and later step takes the place of the eighth, its ticks added).
             MOVE 0 TO LP-N LP-STEPPED WS-TICKS
             IF WS-STEPS > 0
                 MOVE 1 TO LP-STEPPED
             END-IF
             COMPUTE WS-N = FUNCTION MAX(WS-STEPS, 1)
             PERFORM WS-N TIMES
                 IF WS-STEPS > 0
                     CALL "PB-GET-VARINT" USING PB-BUFFER WS-TICKS
                 END-IF
                 PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
                     CALL "PB-GET-SHORT" USING PB-BUFFER WS-DELTA(WS-K)
                     COMPUTE WS-P(WS-K) = (FUNCTION INTEGER(WS-P(WS-K) * 4096 + 0.5)
                         + WS-DELTA(WS-K)) / 4096
                 END-PERFORM
                 IF LP-N < 8
                     ADD 1 TO LP-N
                     MOVE 0 TO LP-T(LP-N)
                 END-IF
                 MOVE WS-P(1) TO LP-X(LP-N)
                 MOVE WS-P(2) TO LP-Y(LP-N)
                 MOVE WS-P(3) TO LP-Z(LP-N)
                 ADD WS-TICKS TO LP-T(LP-N)
             END-PERFORM
             MOVE 0 TO WS-ROTFLAG
             IF L-PACKET = 55
                 CALL "PB-GET-ANGLE" USING PB-BUFFER WS-YAW
                 CALL "PB-GET-ANGLE" USING PB-BUFFER WS-PITCH
                 MOVE 1 TO WS-ROTFLAG
             END-IF
             IF WS-ROW > 0
                 MOVE WS-P(1) TO EN-CB-X(WS-ROW)
                 MOVE WS-P(2) TO EN-CB-Y(WS-ROW)
                 MOVE WS-P(3) TO EN-CB-Z(WS-ROW)
                 MOVE WS-FLAGS TO EN-ON-GROUND(WS-ROW)
             END-IF
             IF WS-ROW > 0 AND WS-SNAP = 1
                 MOVE WS-P(1) TO EN-X(WS-ROW)
                 MOVE WS-P(2) TO EN-Y(WS-ROW)
                 MOVE WS-P(3) TO EN-Z(WS-ROW)
             END-IF
             IF WS-ROW > 0 AND WS-SNAP = 1 AND L-PACKET = 55
                 MOVE WS-YAW TO EN-YAW(WS-ROW)
                 MOVE WS-PITCH TO EN-PITCH(WS-ROW)
             END-IF
             IF WS-ROW > 0 AND WS-SNAP = 0
                 CALL "ENTITY-LERP-TO" USING CLIENT-STATE WS-ROW LERP-PATH WS-YAW WS-PITCH WS-ROTFLAG
             END-IF
         WHEN 57
*>           Move Entity Rot: the on-ground flag comes before the angles.
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-GET-BOOL" USING PB-BUFFER WS-FLAGS
             CALL "PB-GET-ANGLE" USING PB-BUFFER WS-YAW
             CALL "PB-GET-ANGLE" USING PB-BUFFER WS-PITCH
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             MOVE 1 TO WS-SNAP
             IF WS-ROW > 0 AND EN-IP-KIND(WS-ROW) > 0 AND (EN-ID(WS-ROW) NOT = PL-VEHICLE OR PL-RIDE-MODE = 2)
                 MOVE 0 TO WS-SNAP
             END-IF
*>           The boat the local player steers does not turn by a packet (44-8 section 15.2).
             IF WS-ROW > 0 AND EN-ID(WS-ROW) = PL-VEHICLE AND PL-RIDE-MODE = 1
                 MOVE 2 TO WS-SNAP
             END-IF
             IF WS-ROW > 0
                 MOVE WS-FLAGS TO EN-ON-GROUND(WS-ROW)
             END-IF
             IF WS-ROW > 0 AND WS-SNAP = 1
                 MOVE WS-YAW TO EN-YAW(WS-ROW)
                 MOVE WS-PITCH TO EN-PITCH(WS-ROW)
             END-IF
*>           A type with an interpolation handler turns towards the rotation over its steps; the position target stays (44-8 section 15.2).
             IF WS-ROW > 0 AND WS-SNAP = 0
                 MOVE 0 TO LP-N LP-STEPPED
                 MOVE 1 TO WS-ROTFLAG
                 CALL "ENTITY-LERP-TO" USING CLIENT-STATE WS-ROW LERP-PATH WS-YAW WS-PITCH WS-ROTFLAG
             END-IF
         WHEN 85
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-GET-ANGLE" USING PB-BUFFER WS-HEAD
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             IF WS-ROW > 0 AND EN-IP-KIND(WS-ROW) NOT = 2
                 MOVE WS-HEAD TO EN-HEAD-YAW(WS-ROW)
             END-IF
*>           A living entity's head turns to the yaw in 3 client ticks (44-8 section 15.6.1).
             IF WS-ROW > 0 AND EN-IP-KIND(WS-ROW) = 2
                 MOVE WS-HEAD TO EN-IP-HEAD(WS-ROW)
                 MOVE 3 TO EN-IP-HEAD-N(WS-ROW)
             END-IF
         WHEN 128
*>           Teleport Entity: position, current motion, yaw, pitch, relative flags, on ground.
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-X
             CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Y
             CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-Z
             PERFORM 3 TIMES
                 CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-V
             END-PERFORM
             CALL "PB-GET-FLOAT" USING PB-BUFFER WS-YAW
             CALL "PB-GET-FLOAT" USING PB-BUFFER WS-PITCH
             CALL "PB-GET-INT" USING PB-BUFFER WS-DATA
             CALL "PB-GET-BOOL" USING PB-BUFFER WS-FLAGS
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
*>           A type with an interpolation handler moves there over its steps when the new position is at most 64 blocks away (44-8 section 15.2); farther
*>           away, or with no handler, or the local player's vehicle, the row is there at once and no interpolation is left.
             MOVE 1 TO WS-SNAP
             IF WS-ROW > 0 AND EN-IP-KIND(WS-ROW) > 0 AND (EN-ID(WS-ROW) NOT = PL-VEHICLE OR PL-RIDE-MODE = 2)
                 IF (WS-X - EN-X(WS-ROW)) ** 2 + (WS-Y - EN-Y(WS-ROW)) ** 2 + (WS-Z - EN-Z(WS-ROW)) ** 2 <= 4096
                     MOVE 0 TO WS-SNAP
                 END-IF
             END-IF
             IF WS-ROW > 0
                 MOVE WS-X TO EN-CB-X(WS-ROW)
                 MOVE WS-Y TO EN-CB-Y(WS-ROW)
                 MOVE WS-Z TO EN-CB-Z(WS-ROW)
             END-IF
             IF WS-ROW > 0 AND WS-SNAP = 0
                 MOVE 1 TO LP-N WS-ROTFLAG
                 MOVE 0 TO LP-STEPPED
                 MOVE WS-X TO LP-X(1)
                 MOVE WS-Y TO LP-Y(1)
                 MOVE WS-Z TO LP-Z(1)
                 CALL "ENTITY-LERP-TO" USING CLIENT-STATE WS-ROW LERP-PATH WS-YAW WS-PITCH WS-ROTFLAG
                 MOVE WS-FLAGS TO EN-ON-GROUND(WS-ROW)
             END-IF
             IF WS-ROW > 0 AND WS-SNAP = 1
                 CALL "ENTITY-LERP-CANCEL" USING CLIENT-STATE WS-ROW
                 MOVE WS-X TO EN-X(WS-ROW)
                 MOVE WS-Y TO EN-Y(WS-ROW)
                 MOVE WS-Z TO EN-Z(WS-ROW)
                 MOVE WS-YAW TO EN-YAW(WS-ROW)
                 MOVE WS-PITCH TO EN-PITCH(WS-ROW)
                 MOVE WS-FLAGS TO EN-ON-GROUND(WS-ROW)
*>               A teleport is no walking: the position of the previous tick is the new one.
                 MOVE WS-X TO EN-OX(WS-ROW)
                 MOVE WS-Y TO EN-OY(WS-ROW)
                 MOVE WS-Z TO EN-OZ(WS-ROW)
                 MOVE WS-YAW TO EN-OYAW(WS-ROW)
                 MOVE WS-PITCH TO EN-OPITCH(WS-ROW)
             END-IF
         WHEN 104
*>           Set Equipment: entity id, then (slot byte, stack) pairs, every pair but the last with bit 0x80 on the byte (05b 0x68).
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             MOVE 128 TO WS-SLOT
             PERFORM UNTIL WS-SLOT < 128 OR PB-ERROR = 1
                 CALL "PB-GET-UBYTE" USING PB-BUFFER WS-SLOT
                 CALL "PB-GET-ITEM-STACK" USING PB-BUFFER MD-ITEMSTACK-X
                 IF PB-ERROR = 0 AND WS-ROW > 0 AND FUNCTION MOD(WS-SLOT, 128) < 8
                     MOVE MD-ISX-ITEM TO EN-EQ(WS-ROW, FUNCTION MOD(WS-SLOT, 128) + 1)
                     IF MD-ISX-COUNT <= 0
                         MOVE 0 TO EN-EQ(WS-ROW, FUNCTION MOD(WS-SLOT, 128) + 1)
                     END-IF
                     COMPUTE WS-I = FUNCTION MOD(WS-SLOT, 128)
                     CALL "ENTITY-EQ-COMPONENTS" USING CLIENT-STATE WS-ROW WS-I MD-ITEMSTACK-X
                 END-IF
             END-PERFORM
         WHEN 123
*>           Swing Animation: entity id, hand, animation type, duration (54 section 2.1; ignored for an unknown entity).
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-HAND
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-SWTYPE
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-DUR
             CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
             IF WS-ROW > 0
                 CALL "ENTITY-SWING-START" USING CLIENT-STATE WS-ROW WS-HAND WS-SWTYPE WS-DUR
             END-IF
         WHEN 78
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-COUNT
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT OR PB-ERROR = 1
                 CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
                 CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW
                 IF WS-ROW > 0
                     MOVE 0 TO EN-USED(WS-ROW)
                 END-IF
             END-PERFORM
         WHEN 71
*>           Player Info Update: FixedBitSet(8) actions, then the entries.
             CALL "PB-GET-UBYTE" USING PB-BUFFER WS-ACTIONS
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-COUNT
*>           The action UPDATE_GAME_MODE alone (09 section 3.6): each entry is a UUID and a game mode. A change of the receiver's
*>           own game mode to spectator zeroes its vertical velocity (59 section 2.4).
             IF WS-ACTIONS = 4
                 CALL "CLP-OFFLINE-UUID" USING CL-NAME CL-NAME-LENGTH WS-OWN-UUID
                 PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT OR PB-ERROR = 1
                     CALL "PB-GET-UUID" USING PB-BUFFER WS-UUID
                     CALL "PB-GET-VARINT" USING PB-BUFFER WS-N
                     IF WS-UUID = WS-OWN-UUID
                         IF WS-N = 3 AND PL-INFO-MODE NOT = 3
                             MOVE 0 TO PL-VY
                         END-IF
                         MOVE WS-N TO PL-INFO-MODE
                     END-IF
                 END-PERFORM
             END-IF
             IF WS-ACTIONS NOT = 1
                 MOVE 0 TO WS-COUNT
             END-IF
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT OR PB-ERROR = 1
                 CALL "PB-GET-UUID" USING PB-BUFFER WS-UUID
                 MOVE SPACES TO WS-NAME
                 CALL "PB-GET-STRING" USING PB-BUFFER WS-MAX-NAME WS-NAME WS-NAME-CAP
                     WS-NAME-LENGTH
                 CALL "PB-GET-VARINT" USING PB-BUFFER WS-N
                 PERFORM WS-N TIMES
                     CALL "PB-GET-STRING" USING PB-BUFFER WS-MAX-TEXT WS-TEXT WS-TEXT-CAP
                         WS-TEXT-LENGTH
                     CALL "PB-GET-STRING" USING PB-BUFFER WS-MAX-TEXT WS-TEXT WS-TEXT-CAP
                         WS-TEXT-LENGTH
                     CALL "PB-GET-BOOL" USING PB-BUFFER WS-PRESENT
                     IF WS-PRESENT = 1
                         CALL "PB-GET-STRING" USING PB-BUFFER WS-MAX-TEXT WS-TEXT WS-TEXT-CAP
                             WS-TEXT-LENGTH
                     END-IF
                 END-PERFORM
*>               The profile's row: the same UUID, else a free row.
                 MOVE 0 TO WS-ROW
                 PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > PI-COUNT OR WS-ROW > 0
                     IF PI-USED(WS-R) = 1 AND PI-UUID(WS-R) = WS-UUID
                         MOVE WS-R TO WS-ROW
                     END-IF
                 END-PERFORM
                 PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > PI-COUNT OR WS-ROW > 0
                     IF PI-USED(WS-R) = 0
                         MOVE WS-R TO WS-ROW
                     END-IF
                 END-PERFORM
                 IF WS-ROW = 0 AND PI-COUNT < CL-MAX-PLAYER-INFO
                     ADD 1 TO PI-COUNT
                     MOVE PI-COUNT TO WS-ROW
                 END-IF
                 IF WS-ROW > 0
                     MOVE 1 TO PI-USED(WS-ROW)
                     MOVE WS-UUID TO PI-UUID(WS-ROW)
                     MOVE WS-NAME TO PI-NAME(WS-ROW)
                     MOVE WS-NAME-LENGTH TO PI-NAME-LENGTH(WS-ROW)
                 END-IF
             END-PERFORM
         WHEN 70
             CALL "PB-GET-VARINT" USING PB-BUFFER WS-COUNT
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-COUNT OR PB-ERROR = 1
                 CALL "PB-GET-UUID" USING PB-BUFFER WS-UUID
                 PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > PI-COUNT
                     IF PI-UUID(WS-R) = WS-UUID
                         MOVE 0 TO PI-USED(WS-R)
                     END-IF
                 END-PERFORM
             END-PERFORM
     END-EVALUATE
     GOBACK.
 END PROGRAM ENTITY-PACKET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-EQ-COMPONENTS.
*> USING CLIENT-STATE, replica row, equipment slot ordinal 0 to 7, the stack of Set Equipment (PB-ITEMSTACK-X): keeps the components the models draw in EN-EQX of the
*> slot and, for the hands (0 and 1), EN-HB: dyed_color 47 (the low 24 bits of the Int, 54 section 17), trim 58 (both holders as registry position + 1; an inline holder of
*> unknown length reads as no trim), the glint (enchantment_glint_override 21 when present, else enchantments 13 non-empty: 54 section 19.2), base_color 75 and the
*> first 16 layers of banner_patterns 74 (holder, 0 for an inline pattern, and dye id; 54 section 22). Everything is reset first: an empty stack or one without them clears.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-K                   BINARY-LONG.
 01 WS-LEN                 BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-L                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-OVERRIDE            BINARY-LONG.
 01 WS-ENCHANTED           BINARY-LONG.
 01 WS-B1                  BINARY-LONG.
 01 WS-B2                  BINARY-LONG.
 01 WS-B3                  BINARY-LONG.
 01 WS-MAT                 BINARY-LONG.
 01 WS-PAT                 BINARY-LONG.
 01 WS-TRIM-OK             BINARY-LONG.
 01 WS-ID                  PIC X(40).
 01 WS-KIND                BINARY-LONG.
 01 WS-NUM                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-SLOT                 BINARY-LONG.
 COPY PROTO.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-SLOT PB-ITEMSTACK-X.
     MOVE -1 TO EN-EQ-DYE(L-ROW, L-SLOT + 1)
     MOVE 0 TO EN-EQ-TRIM-MAT(L-ROW, L-SLOT + 1) EN-EQ-TRIM-PAT(L-ROW, L-SLOT + 1) EN-EQ-FOIL(L-ROW, L-SLOT + 1) EN-EQ-NOINST(L-ROW, L-SLOT + 1)
     MOVE 0 TO EN-EQ-CHARGED(L-ROW, L-SLOT + 1)
     IF L-SLOT < 2
         MOVE -1 TO EN-HB-BASE(L-ROW, L-SLOT + 1)
         MOVE 0 TO EN-HB-COUNT(L-ROW, L-SLOT + 1)
     END-IF
     IF PB-ISX-COUNT <= 0
         GOBACK
     END-IF
*>   The patch that removes the instrument component (type 63) leaves a goat horn with a use duration of 0 (58 section 5.2).
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > PB-ISX-REMOVED-COUNT
         IF PB-ISX-REMOVED(WS-K) = 63
             MOVE 1 TO EN-EQ-NOINST(L-ROW, L-SLOT + 1)
         END-IF
     END-PERFORM
     MOVE -1 TO WS-OVERRIDE
     MOVE 0 TO WS-ENCHANTED
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > PB-ISX-ADDED-COUNT
         MOVE PB-ISX-VALUE-LENGTH(WS-K) TO WS-LEN
         IF WS-LEN > 0
             COMPUTE WS-B1 = FUNCTION ORD(PB-ISX-VALUE(WS-K)(1:1)) - 1
         ELSE
             MOVE 0 TO WS-B1
         END-IF
         EVALUATE PB-ISX-TYPE(WS-K)
             WHEN 47
                 IF WS-LEN >= 4
                     COMPUTE WS-B1 = FUNCTION ORD(PB-ISX-VALUE(WS-K)(2:1)) - 1
                     COMPUTE WS-B2 = FUNCTION ORD(PB-ISX-VALUE(WS-K)(3:1)) - 1
                     COMPUTE WS-B3 = FUNCTION ORD(PB-ISX-VALUE(WS-K)(4:1)) - 1
                     COMPUTE EN-EQ-DYE(L-ROW, L-SLOT + 1) = WS-B1 * 65536 + WS-B2 * 256 + WS-B3
                 END-IF
             WHEN 58
*>               The trim component (54 section 18.1): the material holder, then the pattern holder (pass 1 and 2 of WS-KIND); a holder is the registry position + 1, or 0
*>               and the inline value (the identifier String, the text component, and for a pattern the decal Boolean). An inline holder is read by its identifier
*>               (TRIM-NAME-OF); an unknown one, or a value that is cut or malformed, leaves the slot with no trim.
                 MOVE 0 TO WS-MAT WS-PAT
                 MOVE 1 TO WS-P WS-TRIM-OK
                 PERFORM VARYING WS-KIND FROM 1 BY 1
                         UNTIL WS-KIND > 2 OR WS-TRIM-OK = 0 OR (WS-KIND = 2 AND WS-MAT = 0)
                     MOVE 0 TO WS-NUM
                     IF WS-P > WS-LEN
                         MOVE 0 TO WS-TRIM-OK
                     ELSE
                         COMPUTE WS-B2 = FUNCTION ORD(PB-ISX-VALUE(WS-K)(WS-P:1)) - 1
                         ADD 1 TO WS-P
                         IF WS-B2 > 0
                             MOVE WS-B2 TO WS-NUM
                         ELSE
*>                           An inline holder: the identifier (a one-byte length, at most 40), then the text component of network NBT; a pattern's decal byte is not read.
                             MOVE SPACES TO WS-ID
                             IF WS-P > WS-LEN
                                 MOVE 0 TO WS-TRIM-OK
                             ELSE
                                 COMPUTE WS-L = FUNCTION ORD(PB-ISX-VALUE(WS-K)(WS-P:1)) - 1
                                 ADD 1 TO WS-P
                                 IF WS-L > 40 OR WS-P + WS-L - 1 > WS-LEN
                                     MOVE 0 TO WS-TRIM-OK
                                 ELSE
                                     IF WS-L > 0
                                         MOVE PB-ISX-VALUE(WS-K)(WS-P:WS-L) TO WS-ID
                                     END-IF
                                     ADD WS-L TO WS-P
                                     CALL "ITEM-NBT-SKIP" USING PB-ISX-VALUE(WS-K) WS-LEN WS-P WS-B3
                                     IF WS-B3 = 1
                                         CALL "TRIM-NAME-OF" USING WS-ID WS-KIND WS-NUM
                                     ELSE
                                         MOVE 0 TO WS-TRIM-OK
                                     END-IF
                                 END-IF
                             END-IF
                         END-IF
                     END-IF
                     IF WS-KIND = 1
                         MOVE WS-NUM TO WS-MAT
                     ELSE
                         MOVE WS-NUM TO WS-PAT
                     END-IF
                 END-PERFORM
                 IF WS-MAT >= 1 AND WS-MAT <= 11 AND WS-PAT >= 1 AND WS-PAT <= 18 AND WS-TRIM-OK = 1
                     MOVE WS-MAT TO EN-EQ-TRIM-MAT(L-ROW, L-SLOT + 1)
                     MOVE WS-PAT TO EN-EQ-TRIM-PAT(L-ROW, L-SLOT + 1)
                 END-IF
             WHEN 21
                 MOVE WS-B1 TO WS-OVERRIDE
             WHEN 13
                 IF WS-B1 > 0
                     MOVE 1 TO WS-ENCHANTED
                 END-IF
             WHEN 75
                 IF L-SLOT < 2
                     MOVE WS-B1 TO EN-HB-BASE(L-ROW, L-SLOT + 1)
                 END-IF
             WHEN 74
                 IF L-SLOT < 2
                     *>   A count of 128 or more is a two-byte VarInt: keep the first 16 of whatever follows is not read (the count reads as 16 and the layers are not walked).
                     IF WS-B1 >= 128
                         MOVE 16 TO EN-HB-COUNT(L-ROW, L-SLOT + 1)
                     ELSE
                         MOVE 0 TO EN-HB-COUNT(L-ROW, L-SLOT + 1)
                         MOVE 2 TO WS-P
                         PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > WS-B1 OR WS-N > 16 OR WS-P > WS-LEN
                             COMPUTE WS-B2 = FUNCTION ORD(PB-ISX-VALUE(WS-K)(WS-P:1)) - 1
                             ADD 1 TO WS-P
                             MOVE WS-B2 TO EN-HB-PAT(L-ROW, L-SLOT + 1, WS-N)
                             IF WS-B2 = 0
                            *>           An inline pattern: two Strings (a one-byte length each), skipped.
                                 PERFORM 2 TIMES
                                     IF WS-P <= WS-LEN
                                         COMPUTE WS-L = FUNCTION ORD(PB-ISX-VALUE(WS-K)(WS-P:1)) - 1
                                         COMPUTE WS-P = WS-P + 1 + WS-L
                                     END-IF
                                 END-PERFORM
                             END-IF
                             IF WS-P <= WS-LEN
                                 COMPUTE EN-HB-DYE(L-ROW, L-SLOT + 1, WS-N) = FUNCTION ORD(PB-ISX-VALUE(WS-K)(WS-P:1)) - 1
                                 ADD 1 TO WS-P
                                 ADD 1 TO EN-HB-COUNT(L-ROW, L-SLOT + 1)
                             END-IF
                         END-PERFORM
                     END-IF
                 END-IF
*>           charged_projectiles (type 51, 25 section 9.7): a list of item templates, so a first byte (its length) above 0 is a loaded crossbow (57-1 section 3.4).
             WHEN 51
                 IF WS-LEN > 0 AND WS-B1 > 0
                     MOVE 1 TO EN-EQ-CHARGED(L-ROW, L-SLOT + 1)
                 END-IF
             WHEN OTHER
                 CONTINUE
         END-EVALUATE
     END-PERFORM
     IF WS-OVERRIDE >= 0
         MOVE WS-OVERRIDE TO EN-EQ-FOIL(L-ROW, L-SLOT + 1)
     ELSE
         MOVE WS-ENCHANTED TO EN-EQ-FOIL(L-ROW, L-SLOT + 1)
     END-IF
     GOBACK.
 END PROGRAM ENTITY-EQ-COMPONENTS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-ATTRIBUTE.
*> USING CLIENT-STATE, entity id, attribute id, value (FLOAT-LONG, the final value of the snapshot: Update Attributes, 05b 0x86): the replica keeps the scale attribute
*> (id 30; range 0.0625 to 16 of 18 section 3) of an entity it knows, which the renderer applies as state.scale (34-1 6.3). Another attribute or an unknown entity changes nothing.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ENTITY               BINARY-LONG.
 01 L-ATTRIBUTE            BINARY-LONG.
 01 L-VALUE                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ENTITY L-ATTRIBUTE L-VALUE.
     IF L-ATTRIBUTE = 30
         CALL "ENTITY-FIND" USING CLIENT-STATE L-ENTITY WS-ROW
         IF WS-ROW > 0
             COMPUTE EN-ATTR-SCALE(WS-ROW) = FUNCTION MIN(FUNCTION MAX(L-VALUE, 0.0625), 16)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM ENTITY-ATTRIBUTE.
