*> Contract test of the player motion wire seam, client side (specs/003-vanilla-movement/contracts/player-motion-wire.md section 2).
*> Row Move Player 0x1E to 0x21 (docs/protocol/05c 0x1E to 0x21, MoveFlags): the flags 0x01 on ground and 0x02 horizontal
*> collision of each variant equal the fixtures; in play a Player at rest sends a position on the twentieth tick without one.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOTION-WIRE-CLIENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-INDEX               BINARY-LONG VALUE 1.
 01 WS-FOUND               BINARY-LONG.
 01 WS-PATH                PIC X(256).
 01 WS-SERVER              BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-TEXT                PIC X(1024).
 01 WS-ALL                 PIC X(1024).
 01 WS-PTR                 BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-FOUR                BINARY-LONG VALUE 4.
 01 WS-KEY                 BINARY-LONG.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-VALUE               FLOAT-LONG.
 01 WS-EFFECT              BINARY-LONG VALUE 2.
 01 WS-PACKET              BINARY-LONG VALUE 79.
 COPY CONTENT.
 COPY CTMOVING.
 01 WS-BE-X                BINARY-LONG.
 01 WS-BE-Y                BINARY-LONG.
 01 WS-BE-Z                BINARY-LONG.
 01 WS-BE-STATE            BINARY-LONG.
 01 WS-BE-KEY              PIC X(40).
 01 WS-BE-PAIRS            PIC X(80).
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "NET-BUFFERS-INIT" USING CLIENT-STATE WS-CONN
     MOVE PH-PLAY TO CN-PHASE(WS-CONN)
     MOVE 5.25 TO PL-X PL-SENT-X
     MOVE 54.5 TO PL-Y
     MOVE 54 TO PL-SENT-Y
     MOVE 8.5 TO PL-Z PL-SENT-Z
     MOVE 0 TO PL-ON-GROUND PL-SENT-FLAGS PL-SENT-TICKS
     MOVE 1 TO PL-HCOLL
     PERFORM SEND-ONE
     MOVE "contract motion wire client: Move Player Pos in the air against a wall has flags 0x02 (play-c2s-1e-move-player-pos-collision.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-1e-move-player-pos-collision.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 54 TO PL-SENT-Y
     MOVE 45 TO PL-YAW
     MOVE 30 TO PL-PITCH
     PERFORM SEND-ONE
     MOVE "contract motion wire client: Move Player Pos Rot in the air against a wall (play-c2s-1f-move-player-pos-rot-collision.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-1f-move-player-pos-rot-collision.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 0 TO PL-SENT-YAW
     MOVE 1 TO PL-ON-GROUND
     PERFORM SEND-ONE
     MOVE "contract motion wire client: Move Player Rot on the ground against a wall has flags 0x03 (play-c2s-20-move-player-rot-collision.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-20-move-player-rot-collision.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 1 TO PL-SENT-FLAGS
     PERFORM SEND-ONE
     MOVE "contract motion wire client: Status Only on a changed flag (play-c2s-21-move-player-status-only.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-21-move-player-status-only.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
*>   In play: once a tick, the position again on the twentieth call without one, before Client Tick End.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FOUR
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE 0 TO PL-SENT-TICKS
     MOVE SPACES TO WS-ALL
     MOVE 1 TO WS-PTR
     PERFORM 19 TIMES
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
         STRING FUNCTION TRIM(WS-TEXT) " " DELIMITED BY SIZE INTO WS-ALL WITH POINTER WS-PTR
     END-PERFORM
     MOVE "contract motion wire client: a Player at rest sends only Client Tick End for nineteen ticks" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d" TO TL-EXPECTED
     MOVE WS-ALL TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: the twentieth tick sends Move Player Pos before Client Tick End" TO TL-CASE
     MOVE "1e 0d" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Row Player Input 0x2B (53 section 10.1; 05c 0x2B): the shift bit on change, before the position of the same tick.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FOUR
     MOVE CC-KEY-W TO WS-KEY
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FOUR
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: shift pressed while walking: Player Input before Move Player Pos and Client Tick End" TO TL-CASE
     MOVE "2b 1e 0d" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: shift still held: no Player Input" TO TL-CASE
     MOVE "1e 0d" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-UP
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: shift released: Player Input with no flag (play-c2s-2b-player-input-none.hex: 2b 00)" TO TL-CASE
     MOVE "2b00" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: shift pressed: Player Input with the shift flag (play-c2s-2b-player-input-shift.hex: 2b 20)" TO TL-CASE
     MOVE "2b20" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Rows Update Attributes 0x86 and Update Mob Effect 0x87, Remove Mob Effect 0x4F (contract section 1; 59 section 11.5): the
*>   listed attribute's base and modifiers replace the map's; an effect is kept until it is removed.
     MOVE 1 TO PL-ENTITY-ID
     MOVE "minecraft:effect.slowness" TO AM-MOD-ID(2, 1)
     MOVE 1 TO AM-MOD-COUNT(2)
     MOVE "contract/fixtures/wire/play-s2c-86-update-attributes-player.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "contract motion wire client: Update Attributes of the player: movement_speed has the two listed modifiers only" TO TL-CASE
     MOVE "2 minecraft:sprinting minecraft:effect.speed" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE AM-MOD-COUNT(2) TO WS-FOUND
     STRING FUNCTION CHAR(WS-FOUND + 49) DELIMITED BY SIZE " " DELIMITED BY SIZE AM-MOD-ID(2, 1) DELIMITED BY SPACE
         " " DELIMITED BY SIZE AM-MOD-ID(2, 2) DELIMITED BY SPACE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "ATTR-MAP-VALUE" USING CLIENT-STATE WS-TWO WS-VALUE
     MOVE "contract motion wire client: Then its value is 0.1 x 1.3 x 1.4 = 0.182 (59 11.5 worked)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1820000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-VALUE * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Then the other attributes keep their defaults (sneaking_speed 0.3)" TO TL-CASE
     MOVE 3000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = AM-BASE(4) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 300 TO PL-ENTITY-ID
     MOVE "contract/fixtures/wire/play-s2c-87-update-mob-effect.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "contract motion wire client: Update Mob Effect of the player: effect 2, amplifier 1, 600 ticks" TO TL-CASE
     MOVE 1002001600 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EF-COUNT * 1000000000 + EF-ID(1) * 1000000 + EF-AMP(1) * 1000 + EF-DUR(1)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER PL-ENTITY-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-EFFECT
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET
     MOVE "contract motion wire client: Remove Mob Effect 0x4F of that effect (05b 0x4F: entity, effect): the list is empty" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE EF-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Rows Set Entity Motion 0x67 and Explode 0x24 knockback (contract section 1; 59 section 13.1 and 13.5): the fixture's velocity
*>   replaces all three components; the fixture's knockback is added to all three.
     MOVE 1 TO PL-ENTITY-ID
     MOVE 0 TO PL-VX
     MOVE -0.0784 TO PL-VY
     MOVE 0.2158591 TO PL-VZ
     MOVE "contract/fixtures/wire/play-s2c-67-set-entity-motion-player.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "contract motion wire client: Set Entity Motion of the player: vx is the packet's -0.2183971" TO TL-CASE
     MOVE -2183971 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Set Entity Motion of the player: vy is the packet's 0.2751633" TO TL-CASE
     MOVE 2751633 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Set Entity Motion of the player: vz is the packet's 0 (replaced)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-VX
     MOVE -0.0784 TO PL-VY
     MOVE 0.2158591 TO PL-VZ
     MOVE "contract/fixtures/wire/play-s2c-24-explode-knockback.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "contract motion wire client: Explode with a knockback: vx is 0 + 0.463435" TO TL-CASE
     MOVE 4634350 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Explode with a knockback: vy is -0.0784 + 0.1876912 = 0.1092912" TO TL-CASE
     MOVE 1092912 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Explode with a knockback: vz is kept (0.2158591)" TO TL-CASE
     MOVE 2158591 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Rows Player Position 0x49 (a teleport re-sent, the lift by a growing block) and Respawn 0x54 (contract section 1; 59
*>   sections 13.2 and 13.6).
     MOVE 5.25 TO PL-X
     MOVE 54.5 TO PL-Y
     MOVE 8.5 TO PL-Z
     MOVE 0.1 TO PL-VX
     MOVE 0.2 TO PL-VY
     MOVE 0.3 TO PL-VZ
     MOVE 45 TO PL-YAW
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-lift.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "contract motion wire client: Player Position of the lift: y is the own y plus 0.0625 (54.5625)" TO TL-CASE
     MOVE 545625 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Player Position of the lift: x is unchanged (5.25)" TO TL-CASE
     MOVE 52500 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Player Position of the lift: the velocity is unchanged (vy 0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Player Position of the lift: the yaw is unchanged (45)" TO TL-CASE
     MOVE 45 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The lift's answer (59 section 13.6, the standing worked example): from (10.5, 63.9375, 20.5), yaw 0, the Accept
*>   Teleportation carries the id and the raised position.
     MOVE 10.5 TO PL-X
     MOVE 63.9375 TO PL-Y
     MOVE 20.5 TO PL-Z
     MOVE 0 TO PL-YAW PL-PITCH
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-lift.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND
     MOVE "contract motion wire client: the answer to the lift equals play-c2s-00-accept-teleportation-lift.hex" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-00-accept-teleportation-lift.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-teleport.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "contract motion wire client: Player Position re-sent: the position is the packet's (x 10.5)" TO TL-CASE
     MOVE 105000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Player Position re-sent: the yaw is the packet's (90)" TO TL-CASE
     MOVE 90 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract motion wire client: Player Position re-sent: the velocity is zero (it stops the client)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (FUNCTION ABS(PL-VX) + FUNCTION ABS(PL-VY) + FUNCTION ABS(PL-VZ)) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0.1 TO PL-VX
     MOVE 0.2 TO PL-VY
     MOVE 0.3 TO PL-VZ
     MOVE "contract/fixtures/wire/play-s2c-54-respawn-main.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "contract motion wire client: Respawn with data to keep 0x03: the velocity is kept (vy 0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "contract/fixtures/wire/play-s2c-54-respawn-main-standard.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "contract motion wire client: Respawn with data to keep 0x00: the velocity is zero" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (FUNCTION ABS(PL-VX) + FUNCTION ABS(PL-VY) + FUNCTION ABS(PL-VZ)) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Row Block Event 0x07 of a piston or shulker box (contract section 1; 30 part 3 section 10.1; 31 part 1 section 13.3): the
*>   client runs the move on its own world and drives the lid. The standard set's states; the chunk (0, 1) of the replica.
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 256 TO PL-HEIGHT
*>   The state tables and the shulker box table are of the set that was open before: they are built again for this one.
     MOVE 0 TO SB-READY ST-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE 0 TO WS-BE-X
     MOVE 1 TO WS-BE-Z
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-BE-X WS-BE-Z WS-FOUND
     MOVE "piston" TO WS-BE-KEY
     MOVE "extended=false,facing=east" TO WS-BE-PAIRS
     CALL "MB-STATE-OF" USING WS-BE-KEY WS-BE-PAIRS WS-BE-STATE
     MOVE 10 TO WS-BE-X
     MOVE 64 TO WS-BE-Y
     MOVE 20 TO WS-BE-Z
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BE-X WS-BE-Y WS-BE-Z WS-BE-STATE
     MOVE "stone" TO WS-BE-KEY
     MOVE SPACES TO WS-BE-PAIRS
     CALL "MB-STATE-OF" USING WS-BE-KEY WS-BE-PAIRS WS-BE-STATE
     MOVE 11 TO WS-BE-X
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BE-X WS-BE-Y WS-BE-Z WS-BE-STATE
     MOVE "contract/fixtures/wire/play-s2c-07-block-event-piston.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE 12 TO WS-BE-X
     CALL "MB-RECORD-AT" USING CLIENT-STATE WS-BE-X WS-BE-Y WS-BE-Z MV-RECORD WS-FOUND
     MOVE "contract motion wire client: Block Event of a piston: the client's own move leaves the pushed stone's moving block (kind 1, extending, facing east)" TO TL-CASE
     MOVE 1115 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FOUND * 1000 + MV-KIND * 100 + MV-EXTENDING * 10 + MV-FACING
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "shulker_box" TO WS-BE-KEY
     MOVE "facing=up" TO WS-BE-PAIRS
     CALL "MB-STATE-OF" USING WS-BE-KEY WS-BE-PAIRS WS-BE-STATE
     MOVE 10 TO WS-BE-X
     MOVE 22 TO WS-BE-Z
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-BE-X WS-BE-Y WS-BE-Z WS-BE-STATE
     MOVE "contract/fixtures/wire/play-s2c-07-block-event-shulker.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     CALL "MB-RECORD-AT" USING CLIENT-STATE WS-BE-X WS-BE-Y WS-BE-Z MV-RECORD WS-FOUND
     MOVE "contract motion wire client: Block Event of a shulker box: the lid's record is opening with open count 1 (kind 2)" TO TL-CASE
     MOVE 1211 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FOUND * 1000 + MV-KIND * 100 + MV-STATUS * 10 + MV-OPEN-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SEND-ONE.
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     CALL "CLP-MOVE-SEND" USING CLIENT-STATE WS-CONN
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND.
 END PROGRAM CONTRACT-MOTION-WIRE-CLIENT.
 COPY CLTEST.
