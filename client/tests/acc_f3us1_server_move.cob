*> Acceptance test, edge case "server move", client (specs/003-vanilla-movement/spec.md; tasks T243): what the client does with a
*> Player Position (docs/protocol/59 section 13.2 and its worked example; 05b 0x49 TeleportFlags), with a Respawn's keep bits
*> (13.2; 05b 0x54) and with a Player Info Update that changes its own game mode to spectator (59 section 2.4). The player of
*> TEST-PLAY stands on a flat floor at (0.5, 10, 0.5).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-SERVER-MOVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-73                  BINARY-LONG VALUE 73.
 01 WS-84                  BINARY-LONG VALUE 84.
 01 WS-71                  BINARY-LONG VALUE 71.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-FOUR                BINARY-LONG VALUE 4.
 01 WS-INDEX               BINARY-LONG VALUE 1.
 01 WS-FOUND               BINARY-LONG.
 01 WS-PATH                PIC X(256).
 01 WS-TEXT                PIC X(1024).
 01 WS-TID                 BINARY-LONG.
 01 WS-TX                  FLOAT-LONG.
 01 WS-TY                  FLOAT-LONG.
 01 WS-TZ                  FLOAT-LONG.
 01 WS-TVX                 FLOAT-LONG.
 01 WS-TVY                 FLOAT-LONG.
 01 WS-TVZ                 FLOAT-LONG.
 01 WS-TYAW                FLOAT-SHORT.
 01 WS-TPITCH              FLOAT-SHORT.
 01 WS-TFLAGS              BINARY-LONG.
 01 WS-GOT                 BINARY-LONG.
 01 WS-GID                 BINARY-LONG.
 01 WS-GX                  FLOAT-LONG.
 01 WS-GY                  FLOAT-LONG.
 01 WS-GZ                  FLOAT-LONG.
 01 WS-GYAW                FLOAT-SHORT.
 01 WS-SAVE                FLOAT-LONG.
 01 WS-KEEP                BINARY-LONG.
 01 WS-MODE                BINARY-LONG.
 01 WS-UUID                PIC X(16).
 01 WS-OTHER-NAME          PIC X(16) VALUE "Bobby".
 01 WS-OTHER-LENGTH        BINARY-LONG VALUE 5.
 01 B-AREA                 PIC X(65536) BASED.
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO PL-ENTITY-ID
     CALL "TEST-STEP" USING CLIENT-STATE
     MOVE "N" TO TL-MODE

*>   An absolute Player Position with a delta: position, velocity and rotation are the packet's.
     MOVE 0 TO PL-VX
     MOVE -0.0784 TO PL-VY
     MOVE 0.2 TO PL-VZ
     MOVE 1 TO PL-ON-GROUND PL-SPRINTING PL-OSET
     MOVE 2.5 TO PL-FALL-DISTANCE
     MOVE 0.4 TO PL-OX PL-OZ
     MOVE 10 TO PL-OY
     MOVE PL-SENT-X TO WS-SAVE
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE 7 TO WS-TID
     MOVE 2.5 TO WS-TX
     MOVE 10 TO WS-TY
     MOVE 3.5 TO WS-TZ
     MOVE 0.1 TO WS-TVX
     MOVE 0.2 TO WS-TVY
     MOVE 0.3 TO WS-TVZ
     MOVE 90 TO WS-TYAW
     MOVE 15 TO WS-TPITCH
     MOVE 0 TO WS-TFLAGS
     PERFORM FEED-POSITION
     MOVE "edge server move: given a Player Position with no flag then x is the packet's (2.5)" TO TL-CASE
     MOVE 25000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given no flag then z is the packet's (3.5)" TO TL-CASE
     MOVE 35000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Z * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given no DELTA flag then vx is the packet's delta (0.1) (59 13.2)" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given no DELTA flag then vy is the packet's delta (0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given no DELTA flag then vz is the packet's delta (0.3), not the old 0.2" TO TL-CASE
     MOVE 3000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given no rotation flag then the yaw is the packet's (90)" TO TL-CASE
     MOVE 90 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given no rotation flag then the pitch is the packet's (15)" TO TL-CASE
     MOVE 15 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-PITCH
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given a Player Position then onGround is not written (1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given a Player Position then the sprint flag is not written (1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given a Player Position then the fall distance is not written (2.5)" TO TL-CASE
     MOVE 25000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-FALL-DISTANCE * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given no flag then the previous-tick x is the packet's too (2.5)" TO TL-CASE
     MOVE 25000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-OX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given a Player Position then the previous-tick state stays in use" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-OSET TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given a Player Position then the x last sent is unchanged (gap K19)" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-SAVE * 10000
     COMPUTE TL-OBSERVED-N ROUNDED = PL-SENT-X * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-SENT-IDS" USING CLIENT-STATE WS-CONN WS-TEXT
     MOVE "edge server move: given a Player Position then one Accept Teleportation is sent and no Move Player" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "00" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     PERFORM READ-ACCEPT
     MOVE "edge server move: given that Accept Teleportation then it carries the packet's id (7)" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     MOVE WS-GID TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given that Accept Teleportation then it carries the resolved x (2.5)" TO TL-CASE
     MOVE 25000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   All nine flags (the lift, 59 section 13.6): raised from its own position, velocity and rotation unchanged, the previous-tick
*>   position raised by the same amount.
     MOVE 9.9 TO PL-OY
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE 8 TO WS-TID
     MOVE 0 TO WS-TX WS-TZ WS-TVX WS-TVY WS-TVZ WS-TYAW WS-TPITCH
     MOVE 0.0625 TO WS-TY
     MOVE 511 TO WS-TFLAGS
     PERFORM FEED-POSITION
     MOVE "edge server move: given all nine flags and the change (0, 0.0625, 0) then y is the old y plus 0.0625" TO TL-CASE
     MOVE 100625 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given all nine flags then x is unchanged (2.5)" TO TL-CASE
     MOVE 25000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given all nine flags and a zero delta then vx is unchanged (0.1)" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given all nine flags then vy is unchanged (0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given all nine flags then the yaw is unchanged (90)" TO TL-CASE
     MOVE 90 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given all nine flags then the pitch is unchanged (15)" TO TL-CASE
     MOVE 15 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-PITCH
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given the Y flag then the previous-tick y rises by the same amount (9.9625)" TO TL-CASE
     MOVE 99625 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-OY * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM READ-ACCEPT
     MOVE "edge server move: given the lift then Accept Teleportation carries the resolved y (10.0625)" TO TL-CASE
     MOVE 100625 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GY * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Worked 13.2: old velocity (0, -0.0784, 0.2), yaw 0.
     PERFORM WORKED-VELOCITY
     MOVE 224 TO WS-TFLAGS
     PERFORM FEED-HERE
     MOVE "edge server move: worked 13.2: DELTA_X, DELTA_Y, DELTA_Z and a zero delta leave vz 0.2" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: worked 13.2: the three DELTA flags leave vy -0.0784" TO TL-CASE
     MOVE -784000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM WORKED-VELOCITY
     MOVE 480 TO WS-TFLAGS
     MOVE 90 TO WS-TYAW
     PERFORM FEED-HERE
     MOVE "edge server move: worked 13.2: with ROTATE_DELTA and a new yaw of 90 vx is -0.2" TO TL-CASE
     MOVE -2000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: worked 13.2: with ROTATE_DELTA vy is -0.0784" TO TL-CASE
     MOVE -784 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: worked 13.2: with ROTATE_DELTA vz is 0.0000" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM WORKED-VELOCITY
     MOVE 0 TO WS-TFLAGS
     PERFORM FEED-HERE
     MOVE "edge server move: worked 13.2: a zero delta and no flags give (0, 0, 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (FUNCTION ABS(PL-VX) + FUNCTION ABS(PL-VY) + FUNCTION ABS(PL-VZ)) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The pitch is clamped to 90 after the X_ROT sum.
     MOVE 30 TO PL-PITCH
     MOVE 0 TO WS-TX WS-TY WS-TZ WS-TVX WS-TVY WS-TVZ WS-TYAW
     MOVE 80 TO WS-TPITCH
     MOVE 23 TO WS-TFLAGS
     PERFORM FEED-POSITION
     MOVE "edge server move: given X_ROT with pitch 30 + 80 then the pitch is clamped to 90" TO TL-CASE
     MOVE 90 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-PITCH
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A passenger ignores the change and still answers, with the position it has.
     MOVE 5 TO PL-VEHICLE
     MOVE PL-X TO WS-SAVE
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE 12 TO WS-TID
     MOVE 9 TO WS-TX WS-TY WS-TZ
     MOVE 0 TO WS-TFLAGS WS-TPITCH
     PERFORM FEED-POSITION
     MOVE "edge server move: given a passenger when a Player Position arrives then its position is unchanged" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-SAVE * 10000
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM READ-ACCEPT
     MOVE "edge server move: given a passenger then Accept Teleportation is still sent with the id (12)" TO TL-CASE
     MOVE 12 TO TL-EXPECTED-N
     MOVE WS-GID TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given a passenger then the answer carries the position it has" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-SAVE * 10000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE -1 TO PL-VEHICLE

*>   A block break in progress is stopped: Player Action abort after the answer, the attack strength ticker reset.
     MOVE 1 TO CT-BREAKING
     MOVE 0 TO CT-BREAK-X CT-BREAK-Z
     MOVE 9 TO CT-BREAK-Y
     MOVE 7 TO CL-ATK-TICKER
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE 13 TO WS-TID
     PERFORM FEED-HERE
     MOVE "edge server move: given a block break in progress when a Player Position arrives then the break is stopped" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CT-BREAKING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given that Player Position then the attack strength ticker is reset" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CL-ATK-TICKER TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-SENT-IDS" USING CLIENT-STATE WS-CONN WS-TEXT
     MOVE "edge server move: given that Player Position then Accept Teleportation and Player Action (abort) are sent" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "00 29" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The fixtures: the join's Player Position is answered by the Accept Teleportation fixture.
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE "contract/fixtures/wire/play-s2c-49-player-position.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND
     MOVE "edge server move: given the Player Position fixture then the answer equals play-c2s-00-accept-teleportation.hex" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-00-accept-teleportation.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE "N" TO TL-MODE

*>   Respawn (59 section 13.2): bit 0x02 keeps the velocity, bit 0x01 the attribute modifiers; otherwise zero and base values.
     MOVE 3 TO WS-KEEP
     PERFORM FEED-RESPAWN
     MOVE "edge server move: given a Respawn with keep 0x03 then the velocity is kept (vx 0.1)" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given keep 0x03 then the vertical velocity is kept (0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given keep 0x03 then the attribute modifiers are kept (1 on movement_speed)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE AM-MOD-COUNT(2) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 2 TO WS-KEEP
     PERFORM FEED-RESPAWN
     MOVE "edge server move: given a Respawn with keep 0x02 then the velocity is kept (vz 0.3)" TO TL-CASE
     MOVE 3000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given keep 0x02 then the attribute modifiers are gone" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE AM-MOD-COUNT(2) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given keep 0x02 then the base value stays (movement_speed 0.1)" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = AM-BASE(2) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-KEEP
     PERFORM FEED-RESPAWN
     MOVE "edge server move: given a Respawn with keep 0x01 then the velocity is zero" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (FUNCTION ABS(PL-VX) + FUNCTION ABS(PL-VY) + FUNCTION ABS(PL-VZ)) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given keep 0x01 then the attribute modifiers are kept" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE AM-MOD-COUNT(2) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-KEEP
     PERFORM FEED-RESPAWN
     MOVE "edge server move: given a Respawn with keep 0x00 then the velocity is zero" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (FUNCTION ABS(PL-VX) + FUNCTION ABS(PL-VY) + FUNCTION ABS(PL-VZ)) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given keep 0x00 then the attribute modifiers are gone" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE AM-MOD-COUNT(2) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Player Info Update changing the receiver's game mode to spectator: vy = 0 (59 section 2.4).
     MOVE 0.1 TO PL-VX
     MOVE 0.2 TO PL-VY
     MOVE 0.3 TO PL-VZ
     CALL "CLP-OFFLINE-UUID" USING WS-OTHER-NAME WS-OTHER-LENGTH WS-UUID
     MOVE 3 TO WS-MODE
     PERFORM FEED-GAME-MODE
     MOVE "edge server move: given a Player Info Update of another player's game mode then vy is unchanged (0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CLP-OFFLINE-UUID" USING CL-NAME CL-NAME-LENGTH WS-UUID
     MOVE 1 TO WS-MODE
     PERFORM FEED-GAME-MODE
     MOVE "edge server move: given the receiver's game mode changed to creative then vy is unchanged (0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 3 TO WS-MODE
     PERFORM FEED-GAME-MODE
     MOVE "edge server move: given the receiver's game mode changed to spectator then vy is 0 (59 2.4)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given that change then vx is unchanged (0.1)" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> Velocity (0, -0.0784, 0.2), yaw 0, pitch 0 (the worked example of 13.2); the change of FEED-HERE is zero with yaw 0.
 WORKED-VELOCITY.
     MOVE 0 TO PL-VX PL-YAW PL-PITCH WS-TYAW WS-TPITCH
     MOVE -0.0784 TO PL-VY
     MOVE 0.2 TO PL-VZ.

*> Player Position (0x49) with WS-TID to WS-TFLAGS.
 FEED-POSITION.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-TID
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TX
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TZ
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TVX
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TVY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TVZ
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-TYAW
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-TPITCH
     CALL "PB-PUT-INT" USING PB-BUFFER WS-TFLAGS
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-73.

*> Player Position at the player's own position with a zero delta, the yaw WS-TYAW, the pitch WS-TPITCH and the flags WS-TFLAGS.
 FEED-HERE.
     MOVE PL-X TO WS-TX
     MOVE PL-Y TO WS-TY
     MOVE PL-Z TO WS-TZ
     MOVE 0 TO WS-TVX WS-TVY WS-TVZ
     PERFORM FEED-POSITION.

*> The first packet the client queued, read as an Accept Teleportation: WS-GID, WS-GX, WS-GY, WS-GZ, WS-GYAW.
 READ-ACCEPT.
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND
     MOVE -1 TO WS-GID
     MOVE 0 TO WS-GX WS-GY WS-GZ WS-GYAW
     IF WS-FOUND = 1
         MOVE 0 TO PB-POS
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GID
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GX
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GY
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GZ
         CALL "PB-GET-FLOAT" USING PB-BUFFER WS-GYAW
     END-IF.

*> Respawn to cobolcraft:main (the fixture's layout, 09 section 3.3) with the data to keep WS-KEEP (its last byte), fed to a
*> player with the velocity (0.1, 0.2, 0.3) and one modifier on movement_speed (base 0.1).
 FEED-RESPAWN.
     MOVE 0.1 TO PL-VX
     MOVE 0.2 TO PL-VY
     MOVE 0.3 TO PL-VZ
     MOVE 0.1 TO AM-BASE(2)
     MOVE 1 TO AM-MOD-COUNT(2)
     MOVE "minecraft:effect.speed" TO AM-MOD-ID(2, 1)
     MOVE 0.2 TO AM-MOD-AMOUNT(2, 1)
     MOVE 2 TO AM-MOD-OP(2, 1)
     MOVE "contract/fixtures/wire/play-s2c-54-respawn-main.hex" TO WS-PATH
     CALL "TEST-LOAD-HEX" USING WS-PATH PB-BUFFER
     SET ADDRESS OF B-AREA TO PB-ADDR
     MOVE FUNCTION CHAR(WS-KEEP + 1) TO B-AREA(PB-LENGTH:1)
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-84.

*> Player Info Update (0x47) with the action UPDATE_GAME_MODE alone: one entry, the UUID WS-UUID and the game mode WS-MODE.
 FEED-GAME-MODE.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-FOUR
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ONE
     CALL "PB-PUT-UUID" USING PB-BUFFER WS-UUID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-MODE
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-71.
 END PROGRAM ACC-F3US1-SERVER-MOVE.
 COPY CLTEST.
