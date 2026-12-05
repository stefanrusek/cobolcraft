*> Acceptance test, US1-16, what the core sends (specs/003-vanilla-movement/spec.md US1 scenario 16; tasks T204): the effective
*> movement attributes of a player from its effects, its equipment enchantments and its sprint flag (docs/protocol/59 sections 11.2
*> and 11.3), the Soul Speed activation of 11.4, Update Attributes at the tracker pass and the effect packets of the table of 11.5.
*> Alice (survival) stands in the column x 20 to 22, z 20: soul sand in the cell (20, 100, 20) (its top is y 100.875), stone in
*> (21, 100, 20) and (22, 100, 20). The enchantment registry is the fixture core/tests/fixtures/movement-registry (the keys only).
*> Values are compared as value x 10000000 rounded.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-ATTRIBUTES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY PLMOTION.
 COPY CTBSHAPE.
 COPY CMENU.
 COPY CONTENT.
 COPY PROTO.
 COPY PBATTR.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG VALUE 20.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-TAG                 PIC X(112).
 01 WS-STATE               BINARY-LONG.
 01 WS-MOVE                BINARY-LONG VALUE 30.
 01 WS-FX                  FLOAT-LONG VALUE 20.5.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG VALUE 20.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-DIR                 PIC X(1100).
 01 WS-STATUS              BINARY-LONG.
 01 WS-ENCH-KEY            PIC X(112).
 01 WS-ENCH                BINARY-LONG.
 01 WS-HANDLE              BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-EFFECT              BINARY-LONG.
 01 WS-AMP                 BINARY-LONG.
 01 WS-DUR                 BINARY-LONG.
 01 WS-EFLAGS              BINARY-LONG VALUE 6.
 01 WS-GOT-ID              BINARY-LONG.
 01 WS-GOT-ENTITY          BINARY-LONG.
 01 WS-GOT-EFFECT          BINARY-LONG.
 01 WS-GOT-AMP             BINARY-LONG.
 01 WS-GOT-DUR             BINARY-LONG.
 01 WS-GOT-FLAGS           BINARY-LONG.
 01 WS-PACKET              BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-PATH                PIC X(256).
 01 WS-IDS                 PIC X(1024).
 01 WS-TALLY               BINARY-LONG.
 01 WS-VALUE               FLOAT-LONG.
 01 WS-ENTITY-ROW          BINARY-LONG.
 01 WS-134                 BINARY-LONG VALUE 134.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     MOVE SPACES TO WS-DIR
     MOVE "core/tests/fixtures/movement-registry" TO WS-DIR
     MOVE CT-TYPE-COBOLCRAFT TO CT-SET-TYPE
     CALL "REGISTRY-LOAD-ALL" USING WS-DIR WS-STATUS
     CALL "TEST-STANDARD-TABLES"
     MOVE "minecraft:soul_speed_blocks" TO WS-TAG
     MOVE "soul_sand" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE 20 TO WS-CX
     MOVE 100 TO WS-CY
     MOVE "soul_sand" TO WS-KEY
     PERFORM PLACE-AT
     MOVE "stone" TO WS-KEY
     MOVE 21 TO WS-CX
     PERFORM PLACE-AT
     MOVE 22 TO WS-CX
     PERFORM PLACE-AT
     MOVE "air" TO WS-KEY
     PERFORM VARYING WS-CX FROM 20 BY 1 UNTIL WS-CX > 22
         PERFORM VARYING WS-CY FROM 101 BY 1 UNTIL WS-CY > 103
             PERFORM PLACE-AT
         END-PERFORM
     END-PERFORM
     PERFORM ON-STONE

*>   Values (59 sections 11.2 and 11.3).
     PERFORM TICK1
     MOVE "acceptance US1-16 given no effect when a tick runs then the movement speed is 0.1" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     MOVE "acceptance US1-16 given no enchantment then sneaking speed 0.3, water efficiency 0, movement efficiency 0, safe fall 3" TO TL-CASE
     MOVE 3000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-ATTR-SNEAK(WS-ROW) * 10000000 + PM-ATTR-WATER(WS-ROW) * 1000 + PM-ATTR-EFFICIENCY(WS-ROW) * 1000
         + (PA-SAFE-FALL(WS-ROW) - 3) * 1000
     PERFORM ASSERT-N
     MOVE 0 TO WS-EFFECT
     MOVE 1 TO WS-AMP
     MOVE 600 TO WS-DUR
     PERFORM ADD-EFFECT
     PERFORM TICK1
     MOVE "acceptance US1-16 given Speed II then the movement speed is 0.14 (59 11.3)" TO TL-CASE
     MOVE 1400000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     MOVE 1 TO PL-SPRINTING(WS-ROW)
     PERFORM TICK1
     MOVE "acceptance US1-16 given Speed II and sprinting then the movement speed is 0.182" TO TL-CASE
     MOVE 1820000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     MOVE 0 TO PL-SPRINTING(WS-ROW)
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE 1 TO WS-EFFECT
     MOVE 0 TO WS-AMP
     PERFORM ADD-EFFECT
     PERFORM TICK1
     MOVE "acceptance US1-16 given Slowness I then the movement speed is 0.085" TO TL-CASE
     MOVE 850000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     MOVE 6 TO WS-AMP
     PERFORM ADD-EFFECT
     PERFORM TICK1
     MOVE "acceptance US1-16 given Slowness VII then the movement speed is clamped to 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE 7 TO WS-EFFECT
     MOVE 1 TO WS-AMP
     PERFORM ADD-EFFECT
     PERFORM TICK1
     MOVE "acceptance US1-16 given Jump Boost II then the safe fall distance is 3 + 2 = 5 (59 11.2)" TO TL-CASE
     MOVE 50000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-SAFE-FALL(WS-ROW) * 10000000
     PERFORM ASSERT-N
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE "minecraft:depth_strider" TO WS-ENCH-KEY
     MOVE 1 TO WS-LEVEL
     MOVE 1 TO WS-SLOT
     PERFORM WEAR
     PERFORM TICK1
     MOVE "acceptance US1-16 given Depth Strider I boots then the water movement efficiency is 0.3333333" TO TL-CASE
     MOVE 3333333 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-ATTR-WATER(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 3 TO WS-LEVEL
     PERFORM WEAR
     PERFORM TICK1
     MOVE "acceptance US1-16 given Depth Strider III boots then the water movement efficiency is 1" TO TL-CASE
     MOVE 10000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-ATTR-WATER(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "minecraft:swift_sneak" TO WS-ENCH-KEY
     MOVE 2 TO WS-LEVEL
     MOVE 2 TO WS-SLOT
     PERFORM WEAR
     PERFORM TICK1
     MOVE "acceptance US1-16 given Swift Sneak II leggings then the sneaking speed is 0.3 + 0.3 = 0.6" TO TL-CASE
     MOVE 6000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-ATTR-SNEAK(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 0 TO MN-EQUIP-COUNT(WS-ROW, 2) MN-EQUIP-ITEM(WS-ROW, 2) MN-EQUIP-VAR(WS-ROW, 2)

*>   Soul Speed activation (59 section 11.4).
     MOVE "minecraft:soul_speed" TO WS-ENCH-KEY
     MOVE 3 TO WS-LEVEL
     MOVE 1 TO WS-SLOT
     PERFORM WEAR
     PERFORM TICK1
     MOVE "acceptance US1-16 given Soul Speed III boots on stone then the movement speed is 0.1" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     PERFORM ON-SOUL
     PERFORM TICK1
     MOVE "acceptance US1-16 when the player steps on soul sand then the movement speed is 0.1615 (59 11.3)" TO TL-CASE
     MOVE 1615000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     MOVE "acceptance US1-16 then the movement efficiency is 1" TO TL-CASE
     MOVE 10000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-ATTR-EFFICIENCY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     PERFORM ON-STONE
     PERFORM TICK1
     MOVE "acceptance US1-16 when it walks onto stone then both modifiers are removed (59 11.4 worked)" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-ATTR-SPEED(WS-ROW) * 10000000 + PM-ATTR-EFFICIENCY(WS-ROW) * 1000
     PERFORM ASSERT-N
     PERFORM ON-SOUL
     PERFORM TICK1
     MOVE 21.5 TO WS-FX
     MOVE 102 TO WS-FY
     MOVE 0 TO WS-FLAGS
     PERFORM SEND-MOVE
     PERFORM TICK1
     MOVE "acceptance US1-16 given the bonus active when the player is in the air over stone then it stays" TO TL-CASE
     MOVE 1615000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     PERFORM ON-STONE
     PERFORM TICK1
     MOVE "acceptance US1-16 when it lands on stone then the bonus is removed" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     PERFORM ON-SOUL
     PERFORM TICK1
     MOVE 20.5 TO WS-FX
     MOVE 102 TO WS-FY
     MOVE 0 TO WS-FLAGS
     PERFORM SEND-MOVE
     PERFORM ON-SOUL
     PERFORM TICK1
     MOVE "acceptance US1-16 given the bonus active when the player jumps and lands back on soul sand then it stays" TO TL-CASE
     MOVE 1615000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     PERFORM ON-STONE
     PERFORM TICK1
     MOVE 1 TO PL-FLYING(WS-ROW)
     PERFORM ON-SOUL
     PERFORM TICK1
     MOVE "acceptance US1-16 given a flying player when it comes onto soul sand then the bonus is not added" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     MOVE 0 TO PL-FLYING(WS-ROW)
     PERFORM TICK1
     MOVE "acceptance US1-16 when the flight ends in the same block then nothing is evaluated again (59 11.4: only on a trigger)" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     PERFORM ON-STONE
     PERFORM TICK1
     MOVE PL-ENTITY-ROW(WS-ROW) TO WS-ENTITY-ROW
     MOVE 1 TO EN-VEHICLE(WS-ENTITY-ROW)
     MOVE 20.5 TO PL-X(WS-ROW)
     MOVE 100.875 TO PL-Y(WS-ROW)
     CALL "PLAYER-ATTR-EVAL" USING WS-ROW
     MOVE 0 TO EN-VEHICLE(WS-ENTITY-ROW)
     MOVE "acceptance US1-16 given a riding player when it comes over soul sand then the bonus is not added" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     PERFORM SPEED-IS
     MOVE 0 TO MN-EQUIP-COUNT(WS-ROW, 1) MN-EQUIP-ITEM(WS-ROW, 1) MN-EQUIP-VAR(WS-ROW, 1)
     PERFORM ON-STONE

*>   Update Attributes at the tracker pass (59 section 11.5; the player's update interval is 2 ticks, 18 section 9.2).
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE 4 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-134 PB-BUFFER WS-FOUND
     MOVE "acceptance US1-16 given no attribute change when ticks run then no Update Attributes is sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO PL-SPRINTING(WS-ROW)
     MOVE 0 TO WS-EFFECT
     MOVE 1 TO WS-AMP
     PERFORM ADD-EFFECT
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-134 PB-BUFFER WS-FOUND
     MOVE "acceptance US1-16 given a sprinting player when Speed II is added then Update Attributes follows at the tracker pass" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO PB-POS
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT-ID
     CALL "PB-GET-UPDATE-ATTRIBUTES" USING PB-BUFFER PB-ATTRIBUTES
     MOVE "acceptance US1-16 then it names the player itself" TO TL-CASE
     MOVE PL-ENTITY-ID(WS-ROW) TO TL-EXPECTED-N
     MOVE PB-AT-ENTITY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO PB-AT-ENTITY
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-134
     CALL "PB-PUT-UPDATE-ATTRIBUTES" USING PB-BUFFER PB-ATTRIBUTES
     MOVE "acceptance US1-16 then base and all modifiers equal play-s2c-86-update-attributes-player.hex (59 11.5 worked; entity 1)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-s2c-86-update-attributes-player.hex" TO WS-PATH
     MOVE "T" TO TL-MODE
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 4 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-134 PB-BUFFER WS-FOUND
     MOVE "acceptance US1-16 when more ticks run without a change then no further Update Attributes is sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO PL-SPRINTING(WS-ROW)
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE 7 TO WS-EFFECT
     PERFORM ADD-EFFECT
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE 0 TO WS-TALLY
     INSPECT WS-IDS TALLYING WS-TALLY FOR ALL "134"
     INSPECT WS-IDS TALLYING WS-TALLY FOR ALL "134x"
     MOVE "acceptance US1-16 when two attributes change before one pass then one Update Attributes carries them" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-TALLY TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS

*>   Update Mob Effect and Remove Mob Effect (the table of 59 section 11.5).
     MOVE 135 TO WS-PACKET
     MOVE 7 TO WS-EFFECT
     MOVE 0 TO WS-AMP
     MOVE 100 TO WS-DUR
     PERFORM ADD-EFFECT
     PERFORM READ-EFFECT
     MOVE "acceptance US1-16 when an effect is added then Update Mob Effect goes out at once with the blend flag (0x06 + 0x08)" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 1000000 + 7 * 10000 + 14
     PERFORM EFFECT-IS
     MOVE 1 TO WS-AMP
     PERFORM ADD-EFFECT
     PERFORM READ-EFFECT
     MOVE "acceptance US1-16 when the instance changes then Update Mob Effect goes out at once without the blend flag" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 1000000 + 7 * 10000 + 1 * 100 + 6
     PERFORM EFFECT-IS
     CALL "PLAY-ARRIVE" USING WS-ALICE
     PERFORM READ-EFFECT
     MOVE "acceptance US1-16 when the arrival part of a join, respawn or change of dimension is sent then each active effect follows, blend clear" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 1000000 + 7 * 10000 + 1 * 100 + 6
     PERFORM EFFECT-IS
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE 27 TO WS-EFFECT
     MOVE 0 TO WS-AMP
     MOVE 601 TO WS-DUR
     PERFORM ADD-EFFECT
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     PERFORM TICK1
     PERFORM READ-EFFECT
     MOVE "acceptance US1-16 when the remaining duration is 600 after a tick then Update Mob Effect goes out, blend clear" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 1000000 + 27 * 10000 + 6
     PERFORM EFFECT-IS
     MOVE "acceptance US1-16 then its duration is 600" TO TL-CASE
     MOVE 600 TO TL-EXPECTED-N
     MOVE WS-GOT-DUR TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE 2 TO WS-DUR
     PERFORM ADD-EFFECT
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE 79 TO WS-PACKET
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-PACKET PB-BUFFER WS-FOUND
     MOVE 0 TO PB-POS
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT-ID
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT-ENTITY
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT-EFFECT
     MOVE "acceptance US1-16 when an effect expires then Remove Mob Effect of it goes out in that tick" TO TL-CASE
     MOVE 1027 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FOUND * 1000 + WS-GOT-EFFECT
     PERFORM ASSERT-N

*>   The registry ids of the attributes are the same under both content sets (gap S10; 59 section 11.5): this world was opened
*>   with the CobolCraft set and the builder is given the inputs directly.
     MOVE 1 TO PL-SPRINTING(WS-ROW)
     MOVE 0 TO PL-FLYING(WS-ROW)
     MOVE 7 TO WS-EFFECT
     MOVE 0 TO WS-AMP
     MOVE 100 TO WS-DUR
     PERFORM ADD-EFFECT
     MOVE "minecraft:depth_strider" TO WS-ENCH-KEY
     MOVE 1 TO WS-LEVEL
     MOVE 1 TO WS-SLOT
     PERFORM WEAR
     MOVE "minecraft:soul_speed" TO WS-ENCH-KEY
     CALL "TOOL-ENCHANT-ID" USING WS-ENCH-KEY WS-ENCH
     CALL "SP-ADD-ENCHANT" USING WS-HANDLE WS-ENCH WS-LEVEL
     MOVE WS-HANDLE TO MN-EQUIP-VAR(WS-ROW, 1)
     MOVE "minecraft:swift_sneak" TO WS-ENCH-KEY
     MOVE 2 TO WS-SLOT
     PERFORM WEAR
     PERFORM ON-SOUL
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE 134 TO WS-PACKET
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-PACKET PB-BUFFER WS-FOUND
     MOVE 0 TO PB-POS PB-AT-COUNT
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT-ID
     CALL "PB-GET-UPDATE-ATTRIBUTES" USING PB-BUFFER PB-ATTRIBUTES
     MOVE "acceptance US1-16 when all five attributes changed then one packet lists the ids 25, 26, 29, 31 and 37" TO TL-CASE
     MOVE 2526293137 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PB-AT-COUNT = 5
         COMPUTE TL-OBSERVED-N = PB-AT-ATTRIBUTE(1) * 100000000 + PB-AT-ATTRIBUTE(2) * 1000000 + PB-AT-ATTRIBUTE(3) * 10000
             + PB-AT-ATTRIBUTE(4) * 100 + PB-AT-ATTRIBUTE(5)
     END-IF
     PERFORM ASSERT-N
     STOP RUN.

 TICK1.
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS.

 SPEED-IS.
     COMPUTE TL-OBSERVED-N ROUNDED = PM-ATTR-SPEED(WS-ROW) * 10000000
     PERFORM ASSERT-N.

 ADD-EFFECT.
     CALL "EFFECT-ADD" USING WS-ROW WS-EFFECT WS-AMP WS-DUR WS-EFLAGS.

*> The first Update Mob Effect waiting on the connection.
 READ-EFFECT.
     MOVE 135 TO WS-PACKET
     MOVE 0 TO WS-GOT-EFFECT WS-GOT-AMP WS-GOT-DUR WS-GOT-FLAGS
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-PACKET PB-BUFFER WS-FOUND
     IF WS-FOUND = 1
         MOVE 0 TO PB-POS
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT-ID
         CALL "PB-GET-UPDATE-MOB-EFFECT" USING PB-BUFFER WS-GOT-ENTITY WS-GOT-EFFECT WS-GOT-AMP WS-GOT-DUR WS-GOT-FLAGS
     END-IF.

*> found x 1000000 + effect x 10000 + amplifier x 100 + flags.
 EFFECT-IS.
     COMPUTE TL-OBSERVED-N = WS-FOUND * 1000000 + WS-GOT-EFFECT * 10000 + WS-GOT-AMP * 100 + WS-GOT-FLAGS
     PERFORM ASSERT-N.

*> An item in the equipment slot WS-SLOT (1 feet, 2 legs) with the enchantment WS-ENCH-KEY at WS-LEVEL.
 WEAR.
     CALL "TOOL-ENCHANT-ID" USING WS-ENCH-KEY WS-ENCH
     MOVE 0 TO WS-HANDLE
     CALL "SP-ADD-ENCHANT" USING WS-HANDLE WS-ENCH WS-LEVEL
     MOVE 5 TO MN-EQUIP-ITEM(WS-ROW, WS-SLOT)
     MOVE 1 TO MN-EQUIP-COUNT(WS-ROW, WS-SLOT)
     MOVE WS-HANDLE TO MN-EQUIP-VAR(WS-ROW, WS-SLOT).

 ON-SOUL.
     MOVE 20.5 TO WS-FX
     MOVE 100.875 TO WS-FY
     MOVE 1 TO WS-FLAGS
     PERFORM SEND-MOVE.

 ON-STONE.
     MOVE 21.5 TO WS-FX
     MOVE 101 TO WS-FY
     MOVE 1 TO WS-FLAGS
     PERFORM SEND-MOVE.

 SEND-MOVE.
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS.

 PLACE-AT.
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STATE.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-F3US1-ATTRIBUTES.

 COPY CORETEST.
 COPY TESTSTATE.
