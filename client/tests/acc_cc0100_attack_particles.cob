*> Acceptance test of CC-0100 (attack particles) and CC-0101 (critical hit particles): docs/protocol/17 section 4.2a, 42-particles-1 section 5.7,
*> 42-particles-7 sections 1.3 and 1.4, 05a 0x02 and 0x30. A real hosted superflat world of the standard content set (the generated vanilla data,
*> CC_GENERATED_DIR), joined over the memory connection. The player holds an iron_sword (6 damage); a cow (10 health, 0.9 wide, 1.4 high) is summoned
*> two blocks in front and hit by the client's own attack click: on the ground (a sweep attack: 6 lost, damage_indicator count 3) and while falling
*> after a jump (a critical hit: 9 lost, count 4, no sweep). The magic critical hit is not here: the enchant command refuses every level in a
*> hosted world (CC-0115); test_attack_fx (core) and test_particles_track (client) hold its two halves.
*> A tracking emitter makes 16 attempts when it is made and at each of its next two ticks, each kept with chance pi / 6: 1 to 16 particles at
*> once, 8 to 43 in all (25.1 plus and minus five standard deviations of 3.46). The player looks 20 degrees down on the ground (the eye, 1.62
*> up, is above the cow) and 40 degrees down in the air.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0100-ATTACK-PARTICLES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY CCSHIM.
 COPY CLPCL.
 COPY CLPSTORE.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0100".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Hits".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Hits".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-REASON              PIC X(40) VALUE Z"cobolcraft.disconnect.host_closed".
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 3 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-TILT                PIC X(4).
 01 WS-CX                  FLOAT-LONG.
 01 WS-CZ                  FLOAT-LONG.
 01 WS-LIMIT               BINARY-LONG.
 01 WS-WANT                BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-WAITED              BINARY-LONG.
 01 WS-N13                 BINARY-LONG.
 01 WS-N14                 BINARY-LONG.
 01 WS-N25                 BINARY-LONG.
 01 WS-N77                 BINARY-LONG.
 01 WS-OUT                 BINARY-LONG.
 01 WS-SWEEP-OFF           FLOAT-LONG.
 01 WS-TARGET              BINARY-LONG.
 01 WS-FALLING             BINARY-LONG.
 01 WS-BRIGHT              BINARY-LONG OCCURS 3 TIMES.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-YAW                 FLOAT-LONG VALUE 0.
 01 WS-PITCH               FLOAT-LONG VALUE 0.
 01 WS-KEEP-MODE           BINARY-LONG.
 01 WS-NO-EVENTS           PIC X(24).
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-FRAME-MS            BINARY-LONG VALUE 10.
 01 WS-SPACE               BINARY-LONG VALUE CC-KEY-SPACE.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-GROUND-Y            FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0100 attack particles: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE LOW-VALUES TO WS-LINE
     STRING "time set noon" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "give Alice minecraft:iron_sword" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE

*>   CC-0100: a charged hit on the ground with the sword, a sweep attack.
     MOVE "20" TO WS-TILT
     PERFORM PLACE-PLAYER
     PERFORM SUMMON-COW
     MOVE "acceptance CC-0100 attack particles: Given I hold an iron sword and a cow stands two blocks in front of me, it is my attack target" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE TG-ENTITY-HIT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO IN-CAPTURED
     CALL "TEST-LEFT" USING CLIENT-STATE
     MOVE 77 TO WS-WANT
     PERFORM WAIT-PARTICLE
     MOVE "acceptance CC-0100 attack particles: When I hit the cow standing on the ground Then one sweep_attack particle appears one block in front of me at half my height" TO TL-CASE
     MOVE 1100 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SWEEP-OFF < 0.01
         COMPUTE TL-OBSERVED-N = 1000 + WS-N77 * 100
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0100 attack particles: Then three damage_indicator particles appear at the cow (6 health lost)" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N14 * 10 + WS-OUT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0100 attack particles: Then no crit and no enchanted_hit particle appears and no emitter is made" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N13 + WS-N25 + PT-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM MESH-MODES
     MOVE "acceptance CC-0100 attack particles: Then the four particles are drawn in the beta, vanilla and vibrant lighting modes, six vertices each" TO TL-CASE
     MOVE 242424 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-BRIGHT(1) * 10000 + WS-BRIGHT(2) * 100 + WS-BRIGHT(3)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   CC-0101: a hit while falling after a jump, a critical hit. The player looks 40 degrees down so that the cow stays the target in the air.
*>   The player is in survival for it: the core counts no fall for a creative player (CC-0114).
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamemode survival Alice" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     ADD 48 TO WS-BX
     MOVE "40" TO WS-TILT
     PERFORM PLACE-PLAYER
     PERFORM SUMMON-COW
     MOVE PL-Y TO WS-GROUND-Y
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-DOWN
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-UP
     MOVE 6 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-FALLING
     IF PL-Y > WS-GROUND-Y + 0.3 AND PL-VY < 0
         MOVE 1 TO WS-FALLING
     END-IF
     MOVE "acceptance CC-0101 critical hit: Given I jumped and am falling, above the ground, with the cow as my attack target" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FALLING * 10 + TG-ENTITY-HIT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE TG-ENTITY TO WS-TARGET
     CALL "TEST-LEFT" USING CLIENT-STATE
     MOVE 13 TO WS-WANT
     PERFORM WAIT-PARTICLE
     MOVE "acceptance CC-0101 critical hit: When I hit the cow while falling Then crit particles appear inside the cow, 1 to 16 at once, from one emitter on the cow" TO TL-CASE
     MOVE 110 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N13 >= 1 AND WS-N13 <= 16 AND PT-ENTITY(1) = WS-TARGET
         COMPUTE TL-OBSERVED-N = 100 + PT-COUNT * 10 + WS-OUT
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0101 critical hit: Then four damage_indicator particles appear (9 health lost), no sweep_attack and no enchanted_hit" TO TL-CASE
     MOVE 400 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N14 * 100 + WS-N77 * 10 + WS-N25
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 2 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM COUNT-ALL
     MOVE "acceptance CC-0101 critical hit: Then over the next two ticks the crit particles grow to 8 to 43 in all and the emitter ends" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N13 >= 8 AND WS-N13 <= 43
         COMPUTE TL-OBSERVED-N = 100 + PT-COUNT * 10 + WS-OUT
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM MESH-MODES
     MOVE "acceptance CC-0101 critical hit: Then the particles are drawn with the same vertices in the beta, vanilla and vibrant lighting modes" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-BRIGHT(1) >= 48 AND WS-BRIGHT(2) = WS-BRIGHT(1) AND WS-BRIGHT(3) = WS-BRIGHT(1)
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 30 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM COUNT-ALL
     MOVE "acceptance CC-0101 critical hit: Then 30 ticks later the crit particles are gone" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-N13 TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 PLACE-PLAYER.
*>   The player on the ground at (WS-BX + 0.5, WS-BZ + 0.5) facing +Z with the pitch WS-TILT, the chunks around loaded, the attack charged, no particle left.
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 " FUNCTION TRIM(WS-TILT)
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 60 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE.

 SUMMON-COW.
*>   A cow two blocks in front of the player; ten ticks for it to reach the client.
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 2
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:cow " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-CX = WS-BX + 0.5
     COMPUTE WS-CZ = WS-BZ + 2.5
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N.

 WAIT-PARTICLE.
*>   Frames of 10 ms (a client tick every fifth) until a particle of the type WS-WANT is in the store, 20 ticks at most.
     MOVE 0 TO WS-FOUND WS-WAITED
     PERFORM UNTIL WS-FOUND = 1 OR WS-WAITED >= 100
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-FRAME-MS
         ADD 1 TO WS-WAITED
         PERFORM COUNT-ALL
         IF (WS-WANT = 77 AND WS-N77 > 0) OR (WS-WANT = 13 AND WS-N13 > 0) OR (WS-WANT = 25 AND WS-N25 > 0)
             MOVE 1 TO WS-FOUND
         END-IF
     END-PERFORM.

 MESH-MODES.
*>   The particle vertices of the frame in the three lighting modes.
     MOVE CL-LIGHT-MODE TO WS-KEEP-MODE
     MOVE PL-X TO WS-EYE(1)
     COMPUTE WS-EYE(2) = PL-Y + 1.62
     MOVE PL-Z TO WS-EYE(3)
     PERFORM VARYING CL-LIGHT-MODE FROM 0 BY 1 UNTIL CL-LIGHT-MODE > 2
         CALL "PARTICLES-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-YAW WS-PITCH
         MOVE RL-PT-COUNT TO WS-BRIGHT(CL-LIGHT-MODE + 1)
     END-PERFORM
     MOVE WS-KEEP-MODE TO CL-LIGHT-MODE.

 COUNT-ALL.
*>   The particles of the store by type. WS-SWEEP-OFF: the largest distance on one axis of a sweep_attack (77) from the point one block in front
*>   of the player at half the player's height. WS-OUT: 1 when a damage_indicator (14) is more than 2 blocks on one axis from the middle of the
*>   summoned cow, or a crit or enchanted_hit of age 0 or 1 (whose previous position is where it started) started more than 1.5 blocks from the
*>   cow's column or outside its height (the hit pushes the cow back before the emitter is made).
     MOVE 0 TO WS-N13 WS-N14 WS-N25 WS-N77 WS-OUT
     MOVE 99 TO WS-SWEEP-OFF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PQ-MAX
         IF PQ-USED(WS-I) = 1
             MOVE PQ-DATA(WS-I)(1:240) TO PCL
             EVALUATE PQ-TYPE(WS-I)
                 WHEN 77
                     ADD 1 TO WS-N77
                     COMPUTE WS-SWEEP-OFF = FUNCTION MAX(FUNCTION ABS(PC-X - PL-X), FUNCTION ABS(PC-Y - PL-Y - 0.9), FUNCTION ABS(PC-Z - PL-Z - 1))
                 WHEN 14
                     ADD 1 TO WS-N14
                     IF FUNCTION ABS(PC-X - WS-CX) > 2 OR FUNCTION ABS(PC-Z - WS-CZ) > 2 OR FUNCTION ABS(PC-Y - WS-GY - 0.7) > 2
                         MOVE 1 TO WS-OUT
                     END-IF
                 WHEN 13
                     ADD 1 TO WS-N13
                     PERFORM CHECK-START
                 WHEN 25
                     ADD 1 TO WS-N25
                     PERFORM CHECK-START
             END-EVALUATE
         END-IF
     END-PERFORM.

 CHECK-START.
     IF PC-AGE <= 1 AND (FUNCTION ABS(PC-XO - WS-CX) > 1.5 OR FUNCTION ABS(PC-ZO - WS-CZ) > 1.5 OR PC-YO < WS-GY OR PC-YO > WS-GY + 1.8)
         MOVE 1 TO WS-OUT
     END-IF.
 END PROGRAM ACC-CC0100-ATTACK-PARTICLES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LEFT.
*> USING CLIENT-STATE: a press and a release of the left mouse button, one frame of 1 ms each.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CCSHIM.
 01 WS-EVENT.
    05 WS-KIND             BINARY-LONG.
    05 WS-A                BINARY-LONG.
    05 WS-B                BINARY-LONG.
    05 WS-C                BINARY-LONG.
    05 WS-X                FLOAT-SHORT.
    05 WS-Y                FLOAT-SHORT.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-MS                  BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     INITIALIZE WS-EVENT
     MOVE CC-EV-BUTTON-DOWN TO WS-KIND
     MOVE CC-BUTTON-LEFT TO WS-A
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     MOVE CC-EV-BUTTON-UP TO WS-KIND
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     GOBACK.
 END PROGRAM TEST-LEFT.
 COPY CLTEST.
