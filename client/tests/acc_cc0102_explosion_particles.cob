*> Acceptance test of CC-0102 (explosion particles of the end crystal, the TNT and the creeper; docs/protocol/42-particles-7 sections 3.1 to 3.4,
*> 42-particles-2 section 3.12, 05a 0x24). A real hosted superflat world of the standard content set (the generated vanilla data, CC_GENERATED_DIR), joined
*> over the memory connection; the real core makes the explosions: an end crystal summoned by the console and hit by the client's own attack click, a primed
*> TNT summoned by the console (fuse 80 ticks), a creeper summoned beside the player in survival (once with the game rule mob_griefing false, once with it true).
*> The client shows the packet's particle (the seed of explosion_emitter and its explosions, or one explosion) and the block particles of the packet's list.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0102-EXPLOSION-PARTICLES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY CLPCL.
 COPY CLPSTORE.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0102".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Boom".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Boom".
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
 01 WS-LABEL               PIC X(16).
 01 WS-CX                  FLOAT-LONG.
 01 WS-CY                  FLOAT-LONG.
 01 WS-CZ                  FLOAT-LONG.
 01 WS-SX                  FLOAT-LONG.
 01 WS-SY                  FLOAT-LONG.
 01 WS-SZ                  FLOAT-LONG.
 01 WS-LIMIT               BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-WAITED              BINARY-LONG.
 01 WS-N29                 BINARY-LONG.
 01 WS-N30                 BINARY-LONG.
 01 WS-N69                 BINARY-LONG.
 01 WS-N72                 BINARY-LONG.
 01 WS-FAR                 FLOAT-LONG.
 01 WS-SMALL               FLOAT-LONG.
 01 WS-BIG                 FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-BLOCKS              BINARY-LONG.
 01 WS-RECORDS             BINARY-LONG.
 01 WS-LIST                BINARY-LONG.
 01 WS-CAP                 BINARY-LONG.
 01 WS-BRIGHT              BINARY-LONG OCCURS 3 TIMES.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-YAW                 FLOAT-LONG VALUE 0.
 01 WS-PITCH               FLOAT-LONG VALUE 0.
 01 WS-KEEP-MODE           BINARY-LONG.
 01 WS-NO-EVENTS           PIC X(24).
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-FRAME-MS            BINARY-LONG VALUE 10.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     MOVE SP-SETTINGS TO CORE-SETTINGS
     MOVE 1 TO CS-HOSTILE-MOBS
     MOVE CORE-SETTINGS TO SP-SETTINGS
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
     MOVE "acceptance CC-0102 explosion particles: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE LOW-VALUES TO WS-LINE
     STRING "time set noon" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE

*>   The end crystal: summoned two blocks in front of the player, hit by the attack click of the client.
     PERFORM PLACE-PLAYER
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 2
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:end_crystal " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0102 explosion particles: Given an end crystal two blocks in front of me, it is my attack target" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE TG-ENTITY-HIT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO IN-CAPTURED
     CALL "TEST-LEFT" USING CLIENT-STATE
     COMPUTE WS-CX = WS-BX + 0.5
     COMPUTE WS-CY = WS-GY
     COMPUTE WS-CZ = WS-BZ + 2.5
     MOVE "end crystal" TO WS-LABEL
     MOVE 20 TO WS-LIMIT
     PERFORM WAIT-PARTICLE
     PERFORM CHECK-LARGE

*>   The TNT: a primed TNT (what a lit TNT block becomes) six blocks from the player, summoned with the fuse of 80 ticks.
     ADD 48 TO WS-BX
     PERFORM PLACE-PLAYER
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 6
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:tnt " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-CX = WS-BX + 0.5
     COMPUTE WS-CY = WS-GY
     COMPUTE WS-CZ = WS-BZ + 6.5
     MOVE "TNT" TO WS-LABEL
     MOVE 120 TO WS-LIMIT
     PERFORM WAIT-PARTICLE
     PERFORM CHECK-LARGE

*>   The creeper with mob_griefing false: its explosion keeps the blocks, so it is small. The player is in survival (a creeper targets no creative
*>   player) with Resistance V.
     ADD 48 TO WS-BX
     PERFORM PLACE-PLAYER
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule mob_griefing false" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamemode survival Alice" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "effect give Alice minecraft:resistance 600 4" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     PERFORM SUMMON-CREEPER
     MOVE "creeper" TO WS-LABEL
     MOVE 120 TO WS-LIMIT
     PERFORM WAIT-PARTICLE
     MOVE "acceptance CC-0102 explosion particles: Given mob_griefing false When a creeper explodes beside me Then one explosion appears and no seed" TO TL-CASE
     MOVE 1100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-FOUND * 1000 + WS-N30 * 100 + WS-N29 * 10
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0102 explosion particles: Then that explosion has quad size 1.0 and is within 4 blocks of where the creeper was summoned" TO TL-CASE
     MOVE 1000 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-FAR < 4
         COMPUTE TL-OBSERVED-N ROUNDED = WS-SMALL * 1000
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0102 explosion particles: Then its packet carries the default list of two entries and no block" TO TL-CASE
     MOVE 120 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-RECORDS * 100 + WS-LIST * 10 + WS-BLOCKS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM COUNT-ALL
     MOVE "acceptance CC-0102 explosion particles: Then no block particle appears in the next tick" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N69 + WS-N72
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 30 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N

*>   The creeper with mob_griefing true: the large explosion.
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamerule mob_griefing true" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     ADD 48 TO WS-BX
     PERFORM PLACE-PLAYER
     PERFORM SUMMON-CREEPER
     MOVE 120 TO WS-LIMIT
     PERFORM WAIT-PARTICLE
     PERFORM CHECK-LARGE
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 PLACE-PLAYER.
*>   The player on the ground at (WS-BX + 0.5, WS-BZ + 0.5) facing +Z, the chunks around loaded, no particle left.
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 0"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 60 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE.

 SUMMON-CREEPER.
*>   A creeper 2.5 blocks in front of the player.
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 3
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:creeper " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".0"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-CX = WS-BX + 0.5
     COMPUTE WS-CY = WS-GY
     COMPUTE WS-CZ = WS-BZ + 3.

 WAIT-PARTICLE.
*>   Frames of 10 ms (a client tick every fifth) until the particle of an Explode packet is in the store (a seed or an explosion), WS-LIMIT ticks at
*>   most; what the explosion tracker holds in that frame, before the next client tick (records, the entries and the block count of the first).
     MOVE 0 TO WS-FOUND WS-WAITED WS-RECORDS WS-LIST WS-BLOCKS
     PERFORM UNTIL WS-FOUND = 1 OR WS-WAITED >= WS-LIMIT * 5
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-FRAME-MS
         ADD 1 TO WS-WAITED
         PERFORM COUNT-ALL
         IF WS-N29 + WS-N30 > 0
             MOVE 1 TO WS-FOUND
         END-IF
     END-PERFORM
     MOVE PX-COUNT TO WS-RECORDS
     IF PX-COUNT > 0
         MOVE PX-ENTRIES(1) TO WS-LIST
         MOVE PX-BLOCKS(1) TO WS-BLOCKS
     END-IF.

 CHECK-LARGE.
*>   The large explosion at (WS-CX, WS-CY, WS-CZ): the seed, the recorded list, the block particles of the next tick, the explosions of the seed, their
*>   vertices in the three lighting modes, and the end of it all.
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0102 explosion particles: When the " FUNCTION TRIM(WS-LABEL)
         " explodes Then an explosion seed appears within 4 blocks of it and no explosion yet" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1010 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-BIG < 4
         COMPUTE TL-OBSERVED-N = WS-FOUND * 1000 + WS-N30 * 100 + WS-N29 * 10
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0102 explosion particles: Then the packet of the " FUNCTION TRIM(WS-LABEL)
         " carries the default list (poof scaling 0.5, smoke scaling 1.0) and a block count above 0" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-RECORDS = 1 AND WS-LIST = 2 AND WS-BLOCKS > 0 AND PX-E-TYPE(1, 1) = 69 AND PX-E-TYPE(1, 2) = 72
             AND PX-E-SCALING(1, 1) = 0.5 AND PX-E-SCALING(1, 2) = 1 AND PX-E-SPEED(1, 1) = 1 AND PX-E-SPEED(1, 2) = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM COUNT-ALL
     COMPUTE WS-CAP = FUNCTION MIN(WS-BLOCKS, 512)
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0102 explosion particles: Then in the next tick poof and smoke appear around the " FUNCTION TRIM(WS-LABEL)
         ", at most one per destroyed block and at most 512" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N69 > 0 AND WS-N72 > 0 AND WS-N69 + WS-N72 <= WS-CAP AND PX-COUNT = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 2 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM COUNT-ALL
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0102 explosion particles: Then the seed of the " FUNCTION TRIM(WS-LABEL)
         " makes six explosions a tick, of quad size 2.0 at first, within 4 blocks of it on every axis" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N30 >= 6 AND WS-N30 <= 18 AND FUNCTION MOD(WS-N30, 6) = 0 AND WS-FAR <= 4 AND WS-N29 = 1 AND WS-SMALL >= 1.75
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The vertices of the frame in the three lighting modes: the explosions are full bright (brightness 1, sky 0), six vertices each.
     MOVE CL-LIGHT-MODE TO WS-KEEP-MODE
     MOVE PL-X TO WS-EYE(1)
     COMPUTE WS-EYE(2) = PL-Y + 1.62
     MOVE PL-Z TO WS-EYE(3)
     PERFORM VARYING CL-LIGHT-MODE FROM 0 BY 1 UNTIL CL-LIGHT-MODE > 2
         CALL "PARTICLES-MESH" USING CLIENT-STATE WS-EYE-TABLE WS-YAW WS-PITCH
         MOVE 0 TO WS-BRIGHT(CL-LIGHT-MODE + 1)
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-PT-COUNT
             IF RL-PT-B(WS-I) = 1 AND RL-PT-SKY(WS-I) = 0
                 ADD 1 TO WS-BRIGHT(CL-LIGHT-MODE + 1)
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE WS-KEEP-MODE TO CL-LIGHT-MODE
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0102 explosion particles: Then the explosions of the " FUNCTION TRIM(WS-LABEL)
         " are drawn full bright in the beta, vanilla and vibrant lighting modes, six vertices each in every mode" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-BRIGHT(1) >= 36 AND FUNCTION MOD(WS-BRIGHT(1), 6) = 0 AND WS-BRIGHT(2) = WS-BRIGHT(1) AND WS-BRIGHT(3) = WS-BRIGHT(1)
             AND RL-PT-COUNT > WS-BRIGHT(1)
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM COUNT-ALL
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0102 explosion particles: Then 40 ticks later the seed and the explosions of the " FUNCTION TRIM(WS-LABEL)
         " are gone" DELIMITED BY SIZE INTO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N29 + WS-N30
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 COUNT-ALL.
*>   The particles of the store by type; of the explosions (30) the largest distance on one axis from the seed, or from the expected centre when
*>   there is no seed (WS-FAR), and the smallest quad size (WS-SMALL); the distance of the seed from the expected centre (WS-BIG).
     MOVE 0 TO WS-N29 WS-N30 WS-N69 WS-N72 WS-FAR
     MOVE 99 TO WS-SMALL WS-BIG
     MOVE WS-CX TO WS-SX
     MOVE WS-CY TO WS-SY
     MOVE WS-CZ TO WS-SZ
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PQ-MAX
         IF PQ-USED(WS-I) = 1 AND PQ-TYPE(WS-I) = 29
             MOVE PQ-DATA(WS-I)(1:240) TO PCL
             ADD 1 TO WS-N29
             MOVE PC-X TO WS-SX
             MOVE PC-Y TO WS-SY
             MOVE PC-Z TO WS-SZ
             COMPUTE WS-BIG = FUNCTION SQRT((PC-X - WS-CX) ** 2 + (PC-Y - WS-CY) ** 2 + (PC-Z - WS-CZ) ** 2)
         END-IF
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PQ-MAX
         IF PQ-USED(WS-I) = 1
             MOVE PQ-DATA(WS-I)(1:240) TO PCL
             EVALUATE PQ-TYPE(WS-I)
                 WHEN 30
                     ADD 1 TO WS-N30
                     COMPUTE WS-FAR = FUNCTION MAX(WS-FAR, FUNCTION ABS(PC-X - WS-SX), FUNCTION ABS(PC-Y - WS-SY), FUNCTION ABS(PC-Z - WS-SZ))
                     COMPUTE WS-SMALL = FUNCTION MIN(WS-SMALL, PC-QUAD-SIZE)
                 WHEN 69
                     ADD 1 TO WS-N69
                 WHEN 72
                     ADD 1 TO WS-N72
             END-EVALUATE
         END-IF
     END-PERFORM.
 END PROGRAM ACC-CC0102-EXPLOSION-PARTICLES.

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
