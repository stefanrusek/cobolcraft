*> Acceptance test of feature 003, user story 1, scenario 16 and the client fall cases of scenario 19: the movement of the Player
*> under the ten effects and enchantments of docs/protocol/59 section 11. The attributes arrive as Update Attributes about the
*> player itself (59 section 11.5: each listed attribute replaces base and modifiers), the effects as Update Mob Effect and Remove
*> Mob Effect; the expected values are the worked examples of 59 sections 11.1 to 11.3, 11.5, 5.3 and 7.4.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-EFFECTS.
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
 01 WS-SPEED-AMT           FLOAT-LONG VALUE 0.
 01 WS-SLOW-AMT            FLOAT-LONG VALUE 0.
 01 WS-SOUL-AMT            FLOAT-LONG VALUE 0.
 01 WS-SPRINT-MOD          BINARY-LONG VALUE 0.
 01 WS-E-ID                BINARY-LONG.
 01 WS-E-AMP               BINARY-LONG.
 01 WS-E-DUR               BINARY-LONG.
 01 WS-E-FLAGS             BINARY-LONG VALUE 14.
 01 WS-BKEY                PIC X(40).
 01 WS-PROPS               PIC X(80).
 01 WS-WATER               BINARY-LONG.
 01 WS-AT-X                FLOAT-LONG VALUE 7.5.
 01 WS-AT-Y                FLOAT-LONG.
 01 WS-AT-Z                FLOAT-LONG VALUE 3.5.
 01 WS-STEADY              FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     PERFORM START-PLAY
*>   Speed (59 section 11.2: +0.2 x L, multiply total; 11.3 worked values).
     MOVE 0.20000000298023224 TO WS-SPEED-AMT
     PERFORM FEED-SPEED
     MOVE "acceptance US1-16: Given Speed I, Then the movement speed is 0.12 (59 11.3)" TO TL-CASE
     MOVE 0.12 TO WS-WANT
     PERFORM WALK-STEADY
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR
     MOVE "acceptance US1-16: Given Speed I, When the Player walks, Then it settles at about 0.259031 a tick (59 11.3)" TO TL-CASE
     MOVE 0.259031 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR5
     MOVE 0.4000000059604645 TO WS-SPEED-AMT
     PERFORM FEED-SPEED
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Speed II, When the Player walks, Then it settles at 0.3022027 a tick" TO TL-CASE
     MOVE 0.3022027 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Speed II, When it sprints, Then it settles at 0.3928635 a tick (the client's own modifier)" TO TL-CASE
     MOVE 0.3928635 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     MOVE "acceptance US1-16: Then the movement speed is 0.182 (59 11.3: Speed II, sprinting)" TO TL-CASE
     MOVE 0.182 TO WS-WANT
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
     PERFORM RESET-PLAYER
*>   Slowness (-0.15 x L, multiply total; VII and higher clamp to 0).
     MOVE 0 TO WS-SPEED-AMT
     MOVE -0.15000000596046448 TO WS-SLOW-AMT
     PERFORM FEED-SPEED
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Slowness I, When the Player walks, Then it settles at 0.1834802 a tick" TO TL-CASE
     MOVE 0.1834802 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     COMPUTE WS-SLOW-AMT = -0.15000000596046448 * 6
     PERFORM FEED-SPEED
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Slowness VI, Then the movement speed is 0.0099999" TO TL-CASE
     MOVE 0.0099999 TO WS-WANT
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     COMPUTE WS-SLOW-AMT = -0.15000000596046448 * 7
     PERFORM FEED-SPEED
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Slowness VII, When forward is held on the ground, Then the Player does not move (clamped to 0)" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
*>   Soul Speed (movement speed + f32(0.0405 + 0.0105 x (L - 1)), movement efficiency + 1; the server's modifiers, 59 11.4).
     MOVE 0 TO WS-SLOW-AMT
     MOVE 0.0615 TO WS-SOUL-AMT
     PERFORM FEED-SPEED
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Soul Speed III active, When the Player walks, Then it settles at 0.3486124 a tick" TO TL-CASE
     MOVE 0.3486124 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     MOVE "acceptance US1-16: Then the movement efficiency is 1" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE PL-ATTR-EFFICIENCY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     MOVE 0.4000000059604645 TO WS-SPEED-AMT
     MOVE 1 TO WS-SPRINT-MOD
     PERFORM FEED-SPEED
     PERFORM ONE-TICK
     MOVE "acceptance US1-16: Given Soul Speed III, Speed II and sprinting, Then the speed is (0.1 + 0.0615) x 1.4 x 1.3 = 0.29393" TO TL-CASE
     MOVE 0.29393 TO WS-WANT
     MOVE PL-ATTR-SPEED TO WS-GOT
     PERFORM NEAR5
     MOVE 0 TO WS-SPEED-AMT WS-SOUL-AMT
     MOVE 0 TO WS-SPRINT-MOD
     PERFORM FEED-SPEED
*>   Swift Sneak (sneaking speed + f32(0.15 + 0.15 x (L - 1))).
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 0.15 TO WS-M-AMT
     PERFORM FEED-SNEAK
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Swift Sneak I, When the Player sneaks forward, Then it settles at 0.0971366 a tick" TO TL-CASE
     MOVE 0.0971366 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     MOVE 0.3 TO WS-M-AMT
     PERFORM FEED-SNEAK
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Swift Sneak II, Then it settles at 0.1295155 a tick" TO TL-CASE
     MOVE 0.1295155 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
     MOVE 0.45 TO WS-M-AMT
     PERFORM FEED-SNEAK
     PERFORM WALK-STEADY
     MOVE "acceptance US1-16: Given Swift Sneak III, Then it settles at 0.1618943 a tick" TO TL-CASE
     MOVE 0.1618943 TO WS-WANT
     MOVE WS-STEADY TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO WS-M-AMT
     PERFORM FEED-SNEAK
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-UP
     PERFORM RESET-PLAYER
*>   The sprint modifier and a snapshot built without it (59 section 11.5 worked).
     PERFORM WALK-STEADY
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-16: Given a steady walk, When the sprint starts on tick T, Then tick T displaces 0.2452591" TO TL-CASE
     MOVE 0.2452591 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     PERFORM FEED-SPEED
     MOVE "acceptance US1-16: When Update Attributes without the sprint modifier arrives, Then the ticks use 0.1 (59 11.5)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2319115 0.2246237" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-16: Then the client still counts itself sprinting and has not added the modifier again" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO WS-SPRINT-MOD
     PERFORM FEED-SPEED
     MOVE "acceptance US1-16: When the update with the modifier arrives, Then the ticks use 0.13" TO WS-NAME
     MOVE "0.2500446 0.2639244" TO WS-LIST
     PERFORM RUN-LIST
*>   Blindness (59 sections 5.1, 5.3 and 11.2: no sprint; the stored velocity is kept).
     PERFORM WALK-STEADY
     MOVE 14 TO WS-E-ID
     MOVE 0 TO WS-E-AMP
     MOVE 1 TO WS-E-DUR
     PERFORM FEED-EFFECT
     PERFORM ONE-TICK
     MOVE "acceptance US1-16: Given a steady sprint, When Blindness arrives before tick T, Then the sprint ends in tick T" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-16: Then tick T uses the walk acceleration on the kept velocity (0.2806168 x 0.546 + 0.098)" TO TL-CASE
     MOVE 0.25122 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR5
     MOVE 5 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-16: Given Blindness of duration 1 five ticks ago, Then it still applies (59 11.1: kept until removed)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM FEED-REMOVE
     PERFORM ONE-TICK
     MOVE "acceptance US1-16: When Remove Mob Effect arrives with the sprint key held, Then the sprint starts again" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
     PERFORM RESET-PLAYER
     MOVE 0 TO WS-SPRINT-MOD
     PERFORM FEED-SPEED
*>   Jump Boost II (59 section 11.3 worked: power 0.62).
     MOVE 7 TO WS-E-ID
     MOVE 1 TO WS-E-AMP
     MOVE 600 TO WS-E-DUR
     PERFORM FEED-EFFECT
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-16: Given Jump Boost II, When the Player jumps, Then it rises as 59 11.3 lists" TO WS-NAME
     MOVE 4 TO WS-KIND
     MOVE "0.62 1.1492 1.5894160 1.9424278 2.2099792 2.3937797 2.4955041 2.5167941" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-UP
     MOVE 6 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-16: Then it is in the air after tick 15" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM ONE-TICK
     MOVE "acceptance US1-16: Then it lands on tick 16" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM FEED-REMOVE
     PERFORM RESET-PLAYER
*>   Levitation I with duration 3, removed before the sixth tick (59 section 11.1 worked).
     MOVE 24 TO WS-E-ID
     MOVE 0 TO WS-E-AMP
     MOVE 3 TO WS-E-DUR
     PERFORM FEED-EFFECT
     MOVE "acceptance US1-16: Given Levitation I of duration 3 on a standing Player, Then it rises for five ticks" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 0.0098 0.0174832 0.0235068 0.0282294" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-19: Given Levitation, Then the client's fall distance is 0 (59 11.2)" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE PL-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     PERFORM FEED-REMOVE
     MOVE "acceptance US1-16: When Remove Mob Effect arrives before tick 6, Then gravity returns" TO WS-NAME
     MOVE "0.0319318 -0.0471068" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-19: Given Levitation ended, When the Player falls, Then the fall distance counts again" TO TL-CASE
     MOVE 0.0471068 TO WS-WANT
     MOVE PL-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     PERFORM RESET-PLAYER
*>   Slow Falling (59 section 11.3 worked: the plain jump to tick 6, then gravity 0.01).
     MOVE 27 TO WS-E-ID
     MOVE 600 TO WS-E-DUR
     PERFORM FEED-EFFECT
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     MOVE "acceptance US1-16: Given Slow Falling, When the Player jumps, Then it falls slowly from tick 7" TO WS-NAME
     MOVE "- - - - -0.0754441 -0.0837352 -0.0918605 -0.0998233" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-19: Given Slow Falling, When the Player falls, Then the fall distance is the last move only (59 12.2)" TO TL-CASE
     MOVE 0.0998233 TO WS-WANT
     MOVE PL-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 6 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-16: Then it is in the air after tick 16" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM ONE-TICK
     MOVE "acceptance US1-16: Then it lands on tick 17" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM FEED-REMOVE
*>   Water: a pool x 2 to 12, z 2 to 12, y 5 to 9 (59 section 7.4 table).
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE 1 TO CT-OPEN
     CALL "CONTENT-SET-COUNTS"
     MOVE 0 TO ST-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE "water" TO WS-BKEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-WATER
     PERFORM VARYING WS-BX FROM 2 BY 1 UNTIL WS-BX > 12
         PERFORM VARYING WS-BZ FROM 2 BY 1 UNTIL WS-BZ > 12
             PERFORM VARYING WS-BY FROM 5 BY 1 UNTIL WS-BY > 9
                 CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-WATER
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   Depth Strider I wading on the pool's floor (water movement efficiency + 0.33333334).
     MOVE 0.3333333432674408 TO WS-M-AMT
     PERFORM FEED-WATER
     MOVE 5 TO WS-AT-Y
     PERFORM PLACE
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM 30 TIMES
         MOVE 3.5 TO PL-Z
         PERFORM 5 TIMES
             PERFORM ONE-TICK
         END-PERFORM
     END-PERFORM
     MOVE 3.5 TO PL-Z
     PERFORM ONE-TICK
     MOVE "acceptance US1-16: Given Depth Strider I, When the Player wades on the floor, Then it settles at 0.1606557 a tick" TO TL-CASE
     MOVE 0.1606557 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE 0 TO WS-M-AMT
     PERFORM FEED-WATER
*>   Dolphin's Grace, swimming with sprint.
     MOVE 7 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM PLACE
     MOVE 29 TO WS-E-ID
     PERFORM FEED-EFFECT
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-16: Given Dolphin's Grace, When the Player swims with sprint, Then it moves as 59 7.4 lists" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0196 0.038416 0.0564794" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

*> Forward held for 81 ticks, the Player set back to z 0.5 every 20; WS-STEADY the displacement of one more tick.
 WALK-STEADY.
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM 4 TIMES
         MOVE 0.5 TO PL-Z
         MOVE 20 TO WS-N
         PERFORM RUN-TICKS
     END-PERFORM
     MOVE 0.5 TO PL-Z
     PERFORM ONE-TICK
     COMPUTE WS-STEADY = PL-Z - WS-PREV-Z.

*> Forward released, the Player back at the start at rest.
 RESET-PLAYER.
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE 0.5 TO PL-X PL-Z
     MOVE 10 TO PL-Y
     MOVE 0 TO PL-VX PL-VY PL-VZ
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS.

 PLACE.
     MOVE WS-AT-X TO PL-X
     MOVE WS-AT-Y TO PL-Y
     MOVE WS-AT-Z TO PL-Z
     MOVE 0 TO PL-VX PL-VY PL-VZ PL-ON-GROUND.

 KEY-DOWN.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 KEY-UP.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK.

*> Update Attributes of the movement speed (26): base 0.1f and the modifiers the amounts name; with Soul Speed the movement
*> efficiency (25) too.
 FEED-SPEED.
     MOVE 0 TO PB-AT-COUNT
     MOVE 26 TO WS-A-ID
     MOVE 0.10000000149011612 TO WS-A-BASE
     PERFORM ATTR-NEW
     IF WS-SPRINT-MOD = 1
         MOVE "minecraft:sprinting" TO WS-M-ID
         MOVE 0.30000001192092896 TO WS-M-AMT
         MOVE 2 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     IF WS-SPEED-AMT NOT = 0
         MOVE "minecraft:effect.speed" TO WS-M-ID
         MOVE WS-SPEED-AMT TO WS-M-AMT
         MOVE 2 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     IF WS-SLOW-AMT NOT = 0
         MOVE "minecraft:effect.slowness" TO WS-M-ID
         MOVE WS-SLOW-AMT TO WS-M-AMT
         MOVE 2 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     IF WS-SOUL-AMT NOT = 0
         MOVE "minecraft:enchantment.soul_speed/feet" TO WS-M-ID
         MOVE WS-SOUL-AMT TO WS-M-AMT
         MOVE 0 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     MOVE 25 TO WS-A-ID
     MOVE 0 TO WS-A-BASE
     PERFORM ATTR-NEW
     IF WS-SOUL-AMT NOT = 0
         MOVE "minecraft:enchantment.soul_speed/feet" TO WS-M-ID
         MOVE 1 TO WS-M-AMT
         MOVE 0 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     PERFORM ATTR-FEED.

*> Update Attributes of the sneaking speed (31): base 0.3f and Swift Sneak's amount WS-M-AMT (0 = none).
 FEED-SNEAK.
     MOVE 0 TO PB-AT-COUNT
     MOVE 31 TO WS-A-ID
     MOVE 0.30000001192092896 TO WS-A-BASE
     PERFORM ATTR-NEW
     IF WS-M-AMT NOT = 0
         MOVE "minecraft:enchantment.swift_sneak/legs" TO WS-M-ID
         MOVE 0 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     PERFORM ATTR-FEED.

*> Update Attributes of the water movement efficiency (37): base 0 and Depth Strider's amount WS-M-AMT (0 = none).
 FEED-WATER.
     MOVE 0 TO PB-AT-COUNT
     MOVE 37 TO WS-A-ID
     MOVE 0 TO WS-A-BASE
     PERFORM ATTR-NEW
     IF WS-M-AMT NOT = 0
         MOVE "minecraft:enchantment.depth_strider/feet" TO WS-M-ID
         MOVE 0 TO WS-M-OP
         PERFORM ATTR-MOD
     END-IF
     PERFORM ATTR-FEED.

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

 ATTR-FEED.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-UPDATE-ATTRIBUTES" USING PB-BUFFER PB-ATTRIBUTES
     MOVE 0 TO PB-POS
     MOVE 134 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

*> Update Mob Effect about the player: effect WS-E-ID, amplifier WS-E-AMP, duration WS-E-DUR.
 FEED-EFFECT.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-UPDATE-MOB-EFFECT" USING PB-BUFFER PL-ENTITY-ID WS-E-ID WS-E-AMP WS-E-DUR WS-E-FLAGS
     MOVE 0 TO PB-POS
     MOVE 135 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

*> Remove Mob Effect of effect WS-E-ID.
 FEED-REMOVE.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER PL-ENTITY-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-E-ID
     MOVE 0 TO PB-POS
     MOVE 79 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-EFFECTS.
 COPY CLTEST.
 COPY TESTSTATE.
