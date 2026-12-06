*> Convergence acceptance test of feature 003, edge case "damage takes momentum", both sides (tasks T250; docs/protocol/59 section
*> 13.5, "Consequence" and the worked examples "fall damage while walking" and "mob hit"): a new superflat world made through the
*> client's single-player host from the generated vanilla packs (CC_GENERATED_DIR; a failing case without them). A survival
*> Player holding forward falls 10 blocks: the landing hurts, the core sends its velocity (no horizontal part: the server has no
*> walking input) and one round trip later the client's tick starts from it, moving 0.098 as from rest. A standing Player hit by
*> a mob from the east moves by exactly the packet's (-0.3999878, 0.3608008, 0) in the tick after it. A frame of the harness is
*> one client tick.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-DAMAGE-MOMENTUM.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONVH.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-DIR                 PIC X(64) VALUE "build/conv-f3us1-damage-momentum".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 32.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-FOLDER              PIC X(80) VALUE "DamageMomentum".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 14.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-ALICE               BINARY-LONG.
 01 WS-JOINED              BINARY-LONG.
 01 WS-DIR-ENV             PIC X(1024).
 01 WS-FILE                PIC X(1100).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-LINE                PIC X(64).
 01 WS-LINE-LENGTH         BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-KEY                 BINARY-LONG VALUE CC-KEY-W.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-X0                  FLOAT-LONG.
 01 WS-Y0                  FLOAT-LONG.
 01 WS-Z0                  FLOAT-LONG.
 01 WS-STEP                FLOAT-LONG.
 01 WS-MIN                 FLOAT-LONG.
 01 WS-BEST-X              FLOAT-LONG.
 01 WS-BEST-Y              FLOAT-LONG.
 01 WS-HEALTH              BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     MOVE SPACES TO WS-DIR-ENV
     ACCEPT WS-DIR-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-DIR-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-DIR-ENV
     END-IF
     MOVE SPACES TO WS-FILE
     STRING FUNCTION TRIM(WS-DIR-ENV TRAILING) "/vanilla-data/pack.mcmeta" X"00" DELIMITED BY SIZE INTO WS-FILE
     CALL "CBL_CHECK_FILE_EXIST" USING WS-FILE WS-FILE-INFO
     IF RETURN-CODE NOT = 0
         MOVE "edge damage live: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     CALL "CV-INIT" USING CONVH WS-DIR WS-DIR-LENGTH
     CALL "CV-CLIENT-ADD" USING CONVH WS-NAME WS-NAME-LENGTH WS-ALICE
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-DIR-ENV TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-DIR-ENV TRAILING)) TO CL-GENERATED-DIR-LENGTH
     CALL "PACKS-RELOAD" USING CLIENT-STATE
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "CV-HOST-OPEN" USING CONVH WS-ALICE WS-FOLDER WS-FOLDER-LENGTH WS-MODE
     CALL "CV-UNTIL-PLAY" USING CONVH WS-ALICE WS-JOINED
     MOVE "edge damage live: given the generated packs when the world is made then the Player is in play" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Survival, 10 blocks above the grass floor (top y -60), forward held through the fall.
     MOVE "/gamemode survival" TO WS-LINE
     MOVE 18 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE "/tp Alice 0.5 -50 0.5" TO WS-LINE
     MOVE 21 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     CALL "CV-KEY-SET" USING CONVH WS-ALICE WS-KEY WS-DOWN
     MOVE 20000 TO WS-HEALTH
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 80 OR WS-HEALTH < 20000
         CALL "CV-STEPS" USING CONVH WS-ONE
         CALL "DMO-HEALTH" USING WS-HEALTH
     END-PERFORM
     MOVE "edge damage live: given a 10 block fall with forward held when the Player lands then the landing hurts (7 points, 59 12.4)" TO TL-CASE
     MOVE 13000 TO TL-EXPECTED-N
     MOVE WS-HEALTH TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The horizontal step of each of the next four ticks: the one that starts from the server's velocity moves 0.098 as from rest.
     MOVE 9 TO WS-MIN
     PERFORM 4 TIMES
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         MOVE PL-X TO WS-X0
         MOVE PL-Z TO WS-Z0
         CALL "CV-STEPS" USING CONVH WS-ONE
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         COMPUTE WS-STEP = FUNCTION SQRT((PL-X - WS-X0) ** 2 + (PL-Z - WS-Z0) ** 2)
         IF WS-STEP < WS-MIN
             MOVE WS-STEP TO WS-MIN
         END-IF
     END-PERFORM
     MOVE "edge damage live: given that hurting landing then one round trip later the client starts from the server's velocity: it moves 0.098 as from rest (59 13.5 worked)" TO TL-CASE
     MOVE 980000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-MIN * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CV-KEY-SET" USING CONVH WS-ALICE WS-KEY WS-UP

*>   A mob hit from the east on the standing Player (the hit is dealt between two frames: a hit of the packet phase).
     MOVE "/tp Alice 0.5 -60 0.5" TO WS-LINE
     MOVE 21 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 30 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "DMO-HEALTH" USING WS-HEALTH
     MOVE WS-HEALTH TO WS-I
     CALL "DMO-MOB-HIT"
     CALL "DMO-HEALTH" USING WS-HEALTH
     MOVE "edge damage live: given a mob east of the standing Player when it hits then the Player is hurt" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-HEALTH < WS-I
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-BEST-X WS-BEST-Y
     PERFORM 4 TIMES
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         MOVE PL-X TO WS-X0
         MOVE PL-Y TO WS-Y0
         CALL "CV-STEPS" USING CONVH WS-ONE
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         IF PL-X - WS-X0 < WS-BEST-X
             COMPUTE WS-BEST-X = PL-X - WS-X0
             COMPUTE WS-BEST-Y = PL-Y - WS-Y0
         END-IF
     END-PERFORM
     MOVE "edge damage live: given that hit then the client's next tick moves x by exactly the packet's -0.3999878 (59 13.5 worked mob hit, packet phase)" TO TL-CASE
     MOVE -3999878 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-BEST-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge damage live: given that hit then that tick moves y by exactly the packet's 0.3608008" TO TL-CASE
     MOVE 3608008 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-BEST-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-F3US1-DAMAGE-MOMENTUM.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DMO-HEALTH.
*> USING health out (BINARY-LONG, thousandths): the health of the core's first player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-HEALTH               BINARY-LONG.
 PROCEDURE DIVISION USING L-HEALTH.
     MOVE 0 TO L-HEALTH
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1
             COMPUTE L-HEALTH ROUNDED = PL-HEALTH(WS-ROW) * 1000
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM DMO-HEALTH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DMO-MOB-HIT.
*> A cow is spawned 1 block east of the core's first player and its melee hit of 3 points is dealt (HEALTH-MOB-HIT); the
*> player's hurt window is closed first.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 01 WS-KEY                 PIC X(112) VALUE "minecraft:cow".
 01 WS-TYPE                BINARY-LONG.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-COW                 BINARY-LONG.
 01 WS-AMOUNT              BINARY-LONG VALUE 3.
 PROCEDURE DIVISION.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1
             CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
             COMPUTE WS-X = PL-X(WS-ROW) + 1
             CALL "MOB-SPAWN" USING PL-DIM(WS-ROW) WS-TYPE WS-X PL-Y(WS-ROW) PL-Z(WS-ROW) WS-YAW WS-COW
             MOVE 0 TO PL-HURT-COOLDOWN(WS-ROW)
             CALL "HEALTH-MOB-HIT" USING WS-ROW WS-AMOUNT WS-COW
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM DMO-MOB-HIT.
