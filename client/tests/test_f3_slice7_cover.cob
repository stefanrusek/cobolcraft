*> Implementation test of feature 003, slice 7 (attributes, sprint, the Player's own attack), client: the branches of the
*> attribute map and of the attack that the acceptance tests leave out. Update Attributes about the player itself replaces base
*> and modifiers of a movement attribute (docs/protocol/59-player-movement-simulation.md section 11.5, 05b 0x86); the value is
*> the stacking of 59 section 11.3 (add, multiply base, multiply total, clamp) with the clamps of 11.2; the sprint's own
*> modifier is removed at once when the sprint stops (5.3), also when the server's snapshot put another modifier after it
*> (11.5); a sprint hit on another player with a held item uses that item's full-charge delay (59 section 13.3; 17 section 4.1).
*> The player of TEST-PLAY stands on a flat floor at (0.5, 10, 0.5) facing +z.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE7-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 COPY CONTENT.
 COPY PROTO.
 COPY PBATTR.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-PACKET              BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-M                   BINARY-LONG.
 01 WS-A-ID                BINARY-LONG.
 01 WS-A-BASE              FLOAT-LONG.
 01 WS-M-ID                PIC X(64).
 01 WS-M-AMT               FLOAT-LONG.
 01 WS-M-OP                BINARY-LONG.
 01 WS-IKEY                PIC X(112).
 01 WS-ITEM                BINARY-LONG.
 01 WS-ITEM-ROW            PIC X(270).
 01 WS-STATUS              BINARY-LONG.
 01 WS-OP-ED               PIC 9.
 01 WS-AMT-ED              PIC 9(7).
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     PERFORM START-PLAY

*>   1. Multiply base (59 section 11.3: B = base + every add; plus B x amount per multiply-base; times (1 + amount) per
*>   multiply-total). The modifier ids are the server's; the amounts of Soul Speed I and Speed I are those of 11.2.
     MOVE 0 TO PB-AT-COUNT
     MOVE 26 TO WS-A-ID
     MOVE 0.10000000149011612 TO WS-A-BASE
     PERFORM ATTR-NEW
     MOVE "example:half_more" TO WS-M-ID
     MOVE 0.5 TO WS-M-AMT
     MOVE 1 TO WS-M-OP
     PERFORM ATTR-MOD
     PERFORM ATTR-FEED
     PERFORM ONE-TICK
     MOVE "f3 slice7: 59 11.3: movement speed base 0.1 with one multiply-base modifier of 0.5 is 0.1 + 0.1 x 0.5 = 0.15" TO TL-CASE
     MOVE 0.15 TO WS-WANT
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO PB-AT-COUNT
     PERFORM ATTR-NEW
     MOVE "minecraft:effect.speed" TO WS-M-ID
     MOVE 0.20000000298023224 TO WS-M-AMT
     MOVE 2 TO WS-M-OP
     PERFORM ATTR-MOD
     MOVE "example:half_more" TO WS-M-ID
     MOVE 0.5 TO WS-M-AMT
     MOVE 1 TO WS-M-OP
     PERFORM ATTR-MOD
     MOVE "minecraft:enchantment.soul_speed/feet" TO WS-M-ID
     MOVE 0.0405 TO WS-M-AMT
     MOVE 0 TO WS-M-OP
     PERFORM ATTR-MOD
     PERFORM ATTR-FEED
     PERFORM ONE-TICK
     MOVE "f3 slice7: 59 11.3: add 0.0405, multiply base 0.5, multiply total 0.2 in any wire order: (0.1405 + 0.1405 x 0.5) x 1.2 = 0.2529" TO TL-CASE
     MOVE 0.2529 TO WS-WANT
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice7: 59 11.5: the snapshot's three modifiers are the row's modifiers" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE AM-MOD-COUNT(2) TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   2. The clamps (59 section 11.2: water_movement_efficiency 0 to 1; 11.3: movement_speed 0 to 1024). Depth Strider of level
*>   4 adds f32(0.33333334 + 0.33333334 x 3) = 1.3333334.
     MOVE 0 TO PB-AT-COUNT
     MOVE 37 TO WS-A-ID
     MOVE 0 TO WS-A-BASE
     PERFORM ATTR-NEW
     MOVE "minecraft:enchantment.depth_strider/feet" TO WS-M-ID
     MOVE 1.3333334 TO WS-M-AMT
     MOVE 0 TO WS-M-OP
     PERFORM ATTR-MOD
     PERFORM ATTR-FEED
     PERFORM ONE-TICK
     MOVE "f3 slice7: 59 11.2: Depth Strider's add of 1.3333334 (level 4) gives water movement efficiency 1 (clamped 0 to 1)" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE PL-ATTR-WATER TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO PB-AT-COUNT
     PERFORM ATTR-NEW
     PERFORM ATTR-FEED
     MOVE 0 TO PB-AT-COUNT
     MOVE 26 TO WS-A-ID
     MOVE 2000 TO WS-A-BASE
     PERFORM ATTR-NEW
     PERFORM ATTR-FEED
     PERFORM ONE-TICK
     MOVE "f3 slice7: 59 11.3: a movement speed base of 2000 is clamped to 1024" TO TL-CASE
     MOVE 1024 TO WS-WANT
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR5
     MOVE "f3 slice7: 59 11.2: with Depth Strider gone the water movement efficiency is its base 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE PL-ATTR-WATER TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO PB-AT-COUNT
     MOVE 0.10000000149011612 TO WS-A-BASE
     PERFORM ATTR-NEW
     PERFORM ATTR-FEED
     PERFORM ONE-TICK
     MOVE 0.5 TO PL-X PL-Z
     MOVE 0 TO PL-VX PL-VZ

*>   3. The sprint's modifier ahead of another one (59 section 11.5: the server's snapshot lists every modifier, sprinting
*>   included; 5.3: stopping removes minecraft:sprinting at once). Forward and sprint are held; the snapshot lists sprinting,
*>   then Speed I; forward is released.
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM ONE-TICK
     MOVE "f3 slice7: setup: forward and sprint held, the Player sprints" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO PB-AT-COUNT
     PERFORM ATTR-NEW
     MOVE "minecraft:sprinting" TO WS-M-ID
     MOVE 0.30000001192092896 TO WS-M-AMT
     MOVE 2 TO WS-M-OP
     PERFORM ATTR-MOD
     MOVE "minecraft:effect.speed" TO WS-M-ID
     MOVE 0.20000000298023224 TO WS-M-AMT
     MOVE 2 TO WS-M-OP
     PERFORM ATTR-MOD
     PERFORM ATTR-FEED
     PERFORM ONE-TICK
     MOVE "f3 slice7: 59 11.3: sprinting and Speed I multiply each other: 0.1 x 1.3 x 1.2 = 0.156" TO TL-CASE
     MOVE 0.156 TO WS-WANT
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM ONE-TICK
     MOVE "f3 slice7: 59 5.3: without forward impulse the sprint stops" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "f3 slice7: 59 5.3: stopping removes minecraft:sprinting, the first of the two modifiers: one is left" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE AM-MOD-COUNT(2) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "f3 slice7: 59 5.3: the modifier left is Speed's (id, amount 0.2, multiply total)" TO TL-CASE
     MOVE "minecraft:effect.speed op 2 amount 2000000" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE AM-MOD-OP(2, 1) TO WS-BX
     COMPUTE WS-BY ROUNDED = AM-MOD-AMOUNT(2, 1) * 10000000
     MOVE AM-MOD-ID(2, 1) TO WS-M-ID
     MOVE WS-BX TO WS-OP-ED
     MOVE WS-BY TO WS-AMT-ED
     STRING FUNCTION TRIM(WS-M-ID) " op " WS-OP-ED " amount " WS-AMT-ED DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "f3 slice7: 59 11.3: the movement speed is Speed I's 0.12" TO TL-CASE
     MOVE 0.12 TO WS-WANT
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP

*>   4. The Player's own attack with a held item (59 section 13.3: K gains 0.5 when sprinting with the attack strength scale
*>   at 0.5 ticks ahead above 0.9; 17 section 4.1: the scale is (ticker + 0.5) / D and an iron sword's D is 12.5 ticks). The
*>   target is a replica player (entity 77); the velocity is that of the worked example of 13.3.
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE "iron_sword" TO WS-IKEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-IKEY WS-ITEM WS-ITEM-ROW WS-STATUS
     MOVE "f3 slice7: setup: the standard set has the iron sword" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE WS-ITEM TO PL-SLOT-ITEM(PL-HELD + 1)
     MOVE 1 TO PL-SLOT-COUNT(PL-HELD + 1)
     MOVE 1 TO EN-COUNT
     MOVE 1 TO EN-USED(1)
     MOVE 0 TO EN-VANILLA(1)
     MOVE ET-OPERATOR TO EN-TYPE(1)
     MOVE 77 TO EN-ID(1) TG-ENTITY
     MOVE 1 TO TG-ENTITY-HIT
     PERFORM ATTACK-VELOCITY
     MOVE 10 TO CL-ATK-TICKER
     CALL "CONTROLS-SEND-ATTACK" USING CLIENT-STATE
     MOVE "f3 slice7: 17 4.1: iron sword, ticker 10: scale 10.5 / 12.5 = 0.84, not above 0.9: vz stays 0.1532168 (59 13.3)" TO TL-CASE
     MOVE 0.1532168 TO WS-WANT
     MOVE PL-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice7: 59 13.3: that hit predicts no knockback and the sprint goes on" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM ATTACK-VELOCITY
     MOVE 11 TO CL-ATK-TICKER
     CALL "CONTROLS-SEND-ATTACK" USING CLIENT-STATE
     MOVE "f3 slice7: 17 4.1: iron sword, ticker 11: scale 11.5 / 12.5 = 0.92, above 0.9: vz 0.1532168 x 0.6 = 0.0919301 (59 13.3)" TO TL-CASE
     MOVE 0.0919301 TO WS-WANT
     MOVE PL-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice7: 59 13.3: that hit ends the sprint" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "f3 slice7: 59 13.3: the vertical velocity is unchanged (-0.0784)" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO CT-OPEN
     STOP RUN.

*> The velocity of the worked example of 59 section 13.3, sprinting.
 ATTACK-VELOCITY.
     MOVE 0 TO PL-VX
     MOVE -0.0784 TO PL-VY
     MOVE 0.1532168 TO PL-VZ
     MOVE 1 TO PL-SPRINTING.

 KEY-DOWN.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 KEY-UP.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK.

*> A new attribute WS-A-ID with base WS-A-BASE in the snapshot about the player itself.
 ATTR-NEW.
     MOVE PL-ENTITY-ID TO PB-AT-ENTITY
     ADD 1 TO PB-AT-COUNT
     MOVE PB-AT-COUNT TO WS-A
     MOVE WS-A-ID TO PB-AT-ATTRIBUTE(WS-A)
     MOVE WS-A-BASE TO PB-AT-BASE(WS-A)
     MOVE 0 TO PB-AT-MOD-COUNT(WS-A).

 ATTR-MOD.
     ADD 1 TO PB-AT-MOD-COUNT(WS-A)
     MOVE PB-AT-MOD-COUNT(WS-A) TO WS-M
     MOVE WS-M-ID TO PB-AT-MOD-ID(WS-A, WS-M)
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-M-ID)) TO PB-AT-MOD-ID-LENGTH(WS-A, WS-M)
     MOVE WS-M-AMT TO PB-AT-MOD-AMOUNT(WS-A, WS-M)
     MOVE WS-M-OP TO PB-AT-MOD-OPERATION(WS-A, WS-M).

*> Update Attributes (05b 0x86, id 134) through the packet entry.
 ATTR-FEED.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-UPDATE-ATTRIBUTES" USING PB-BUFFER PB-ATTRIBUTES
     MOVE 0 TO PB-POS
     MOVE 134 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

 COPY F3TICK.
 END PROGRAM TEST-F3-SLICE7-COVER.
 COPY CLTEST.
 COPY TESTSTATE.
