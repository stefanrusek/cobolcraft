*> Acceptance test, edge case "push", client (specs/003-vanilla-movement/spec.md; tasks T237, T248): what the client does with a
*> push (docs/protocol/59 section 13.1 and its worked examples, 13.5 "Worked: mob hit" and "Worked: explosion"): Set Entity
*> Motion naming the player replaces all three components of its velocity, an Explode knockback adds all three, and nothing
*> else changes (onGround, sprint, fall distance); the velocity then fades like the rest. The player of TEST-PLAY stands on a
*> flat floor at (0.5, 10, 0.5).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-PUSH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-ID                  BINARY-LONG VALUE 1.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-PRESENT             BINARY-LONG VALUE 1.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-X0                  FLOAT-LONG.
 01 WS-Y0                  FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO PL-ENTITY-ID
     CALL "TEST-STEP" USING CLIENT-STATE
     MOVE "N" TO TL-MODE

*>   Worked 13.1: velocity (0, -0.0784, 0.2158591); Set Entity Motion (0.4, 0.4, 0) replaces all three.
     PERFORM WALKING-VELOCITY
     MOVE 0.4 TO WS-VX WS-VY
     MOVE 0 TO WS-VZ
     CALL "TEST-MOTION" USING CLIENT-STATE WS-CONN WS-ID WS-VX WS-VY WS-VZ
     MOVE "edge push: given velocity (0, -0.0784, 0.2158591) when Set Entity Motion (0.4, 0.4, 0) names the player then vx is 0.4" TO TL-CASE
     MOVE 4000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given that Set Entity Motion then vy is 0.4 (replaced)" TO TL-CASE
     MOVE 4000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given that Set Entity Motion then vz is 0 (replaced, 59 13.1)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given that Set Entity Motion then onGround is unchanged (1)" TO TL-CASE
     PERFORM CHECK-REST

*>   Worked 13.1: an Explode knockback (0.4, 0.4, 0) instead adds all three: (0.4, 0.3216, 0.2158591).
     PERFORM WALKING-VELOCITY
     CALL "TEST-EXPLODE" USING CLIENT-STATE WS-CONN WS-PRESENT WS-VX WS-VY WS-VZ
     MOVE "edge push: given velocity (0, -0.0784, 0.2158591) when Explode carries the knockback (0.4, 0.4, 0) then vx is 0.4" TO TL-CASE
     MOVE 4000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given that knockback then vy is 0.3216 (added)" TO TL-CASE
     MOVE 3216000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given that knockback then vz is 0.2158591 (kept)" TO TL-CASE
     MOVE 2158591 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given that knockback then onGround is unchanged (1)" TO TL-CASE
     PERFORM CHECK-REST

*>   Worked 13.5 explosion: a walking client with (0, -0.0784, 0.2158591) becomes (0.4634350, 0.1092912, 0.2158591).
     PERFORM WALKING-VELOCITY
     MOVE 0.4634350 TO WS-VX
     MOVE 0.1876912 TO WS-VY
     CALL "TEST-EXPLODE" USING CLIENT-STATE WS-CONN WS-PRESENT WS-VX WS-VY WS-VZ
     MOVE "edge push: worked explosion: the knockback (0.4634350, 0.1876912, 0) makes vx 0.4634350" TO TL-CASE
     MOVE 4634350 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: worked explosion: vy is 0.1092912" TO TL-CASE
     MOVE 1092912 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: worked explosion: vz is 0.2158591" TO TL-CASE
     MOVE 2158591 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   While gliding Set Entity Motion replaces the glider's velocity as before.
     MOVE 1 TO PL-GLIDING
     MOVE 0.1 TO PL-VX PL-VY PL-VZ
     MOVE 0.4 TO WS-VX WS-VY
     MOVE 0 TO WS-VZ
     CALL "TEST-MOTION" USING CLIENT-STATE WS-CONN WS-ID WS-VX WS-VY WS-VZ
     MOVE "edge push: given a gliding player when Set Entity Motion (0.4, 0.4, 0) names it then vx is 0.4" TO TL-CASE
     MOVE 4000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given a gliding player then vz is 0 (replaced)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-GLIDING

*>   Worked 13.5 mob hit: the packet (-0.2183971, 0.2751633, 0) replaces the velocity of a standing player; with no keys the
*>   next client tick moves by exactly that and stores (-0.1192448, 0.1912600, 0): the velocity fades like the rest.
     MOVE 0 TO PL-VX PL-VZ PL-SPRINTING PL-FALL-DISTANCE
     MOVE -0.0784 TO PL-VY
     MOVE 1 TO PL-ON-GROUND
     MOVE PL-X TO WS-X0
     MOVE PL-Y TO WS-Y0
     MOVE -0.2184 TO WS-VX
     MOVE 0.275184 TO WS-VY
     MOVE 0 TO WS-VZ
     CALL "TEST-MOTION" USING CLIENT-STATE WS-CONN WS-ID WS-VX WS-VY WS-VZ
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     MOVE "edge push: worked mob hit: with no keys the next tick moves x by exactly the packet's -0.2183971" TO TL-CASE
     MOVE -2183971 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (PL-X - WS-X0) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: worked mob hit: the tick moves y by exactly the packet's 0.2751633" TO TL-CASE
     MOVE 2751633 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (PL-Y - WS-Y0) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: worked mob hit: the tick stores vx -0.1192448 (ground friction)" TO TL-CASE
     MOVE -1192448 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VX * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: worked mob hit: the tick stores vy 0.1912600" TO TL-CASE
     MOVE 1912600 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The Player's own attack (59 section 13.3): a hit on another player that predicts a knockback (K = attack_knockback / 2,
*>   plus 0.5 when sprinting with the attack strength scale above 0.9) multiplies vx and vz by 0.6 and ends the sprint. The
*>   target is a replica player (entity 77); the hand is empty (full-charge delay 5 ticks, 17 section 4.1).
     MOVE 1 TO EN-COUNT
     MOVE 1 TO EN-USED(1)
     MOVE 0 TO EN-VANILLA(1)
     MOVE ET-OPERATOR TO EN-TYPE(1)
     MOVE 77 TO EN-ID(1) TG-ENTITY
     MOVE 1 TO TG-ENTITY-HIT
     MOVE 0 TO PL-SLOT-COUNT(PL-HELD + 1)
     PERFORM ATTACK-VELOCITY
     MOVE 10 TO CL-ATK-TICKER
     CALL "CONTROLS-SEND-ATTACK" USING CLIENT-STATE
     MOVE "edge push: worked 13.3: a full-strength sprint hit on another player makes vz 0.1532168 x 0.6 = 0.0919301" TO TL-CASE
     MOVE 919301 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: worked 13.3: the vertical velocity is unchanged (-0.0784)" TO TL-CASE
     MOVE -784000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: worked 13.3: the sprint is off" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM ATTACK-VELOCITY
     MOVE 0 TO PL-SPRINTING
     MOVE 10 TO CL-ATK-TICKER
     CALL "CONTROLS-SEND-ATTACK" USING CLIENT-STATE
     MOVE "edge push: given a hit without sprint (K 0) then vz is unchanged (0.1532168)" TO TL-CASE
     MOVE 1532168 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM ATTACK-VELOCITY
     MOVE 0 TO CL-ATK-TICKER
     CALL "CONTROLS-SEND-ATTACK" USING CLIENT-STATE
     MOVE "edge push: given a sprint hit at attack strength 0.1 (not above 0.9) then vz is unchanged" TO TL-CASE
     MOVE 1532168 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given that weak sprint hit then the sprint goes on" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM ATTACK-VELOCITY
     MOVE 10 TO CL-ATK-TICKER
     MOVE ET-SODGRAZER TO EN-TYPE(1)
     CALL "CONTROLS-SEND-ATTACK" USING CLIENT-STATE
     MOVE "edge push: given a full-strength sprint hit on a mob (no client-side hit) then vz is unchanged" TO TL-CASE
     MOVE 1532168 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given that hit on a mob then the sprint goes on" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The velocity of the worked example of 13.3, sprinting.
 ATTACK-VELOCITY.
     MOVE 0 TO PL-VX
     MOVE -0.0784 TO PL-VY
     MOVE 0.1532168 TO PL-VZ
     MOVE 1 TO PL-SPRINTING.

*> The velocity of the worked examples of 13.1, on the ground, sprinting, with a fall distance of 2.5.
 WALKING-VELOCITY.
     MOVE 0 TO PL-VX
     MOVE -0.0784 TO PL-VY
     MOVE 0.2158591 TO PL-VZ
     MOVE 1 TO PL-ON-GROUND PL-SPRINTING
     MOVE 2.5 TO PL-FALL-DISTANCE
     MOVE 0.4 TO WS-VX WS-VY
     MOVE 0 TO WS-VZ.

*> onGround (the case named by the caller), sprint and fall distance are as WALKING-VELOCITY left them.
 CHECK-REST.
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given a push then the sprint flag is unchanged (1) (59 13.1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge push: given a push then the fall distance is unchanged (2.5) (59 13.1)" TO TL-CASE
     MOVE 25000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-FALL-DISTANCE * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-F3US1-PUSH.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-EXPLODE.
*> USING CLIENT-STATE, connection, knockback present (0/1), kx, ky, kz (FLOAT-LONG): hands PROTO-PACKET an Explode (0x24) at the origin, radius 3, 0 blocks.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 256.
 01 WS-PACKET              BINARY-LONG VALUE 36.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-RADIUS              FLOAT-SHORT VALUE 3.
 01 WS-BLOCKS              BINARY-LONG VALUE 0.
 01 WS-FALSE               BINARY-LONG VALUE 0.
 01 WS-TRUE                BINARY-LONG VALUE 1.
 01 WS-PARTICLE            BINARY-LONG VALUE 30.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-DATA                PIC X(64).
 01 WS-SOUND               PIC X(32) VALUE "minecraft:entity.generic.explode".
 01 WS-SOUND-LENGTH        BINARY-LONG VALUE 32.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-CONN                 BINARY-LONG.
 01 L-PRESENT              BINARY-LONG.
 01 L-KX                   FLOAT-LONG.
 01 L-KY                   FLOAT-LONG.
 01 L-KZ                   FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-CONN L-PRESENT L-KX L-KY L-KZ.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-RADIUS
     CALL "PB-PUT-INT" USING PB-BUFFER WS-BLOCKS
     IF L-PRESENT = 1
         CALL "PB-PUT-BOOL" USING PB-BUFFER WS-TRUE
         CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-KX
         CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-KY
         CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-KZ
     ELSE
         CALL "PB-PUT-BOOL" USING PB-BUFFER WS-FALSE
     END-IF
     CALL "PB-PUT-PARTICLE" USING PB-BUFFER WS-PARTICLE WS-NONE WS-DATA
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-NONE
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-SOUND WS-SOUND-LENGTH
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-FALSE
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-NONE
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-TRUE
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE L-CONN PB-BUFFER WS-PACKET
     GOBACK.
 END PROGRAM TEST-EXPLODE.
 COPY CLTEST.
