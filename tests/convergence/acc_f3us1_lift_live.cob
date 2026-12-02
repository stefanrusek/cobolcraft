*> Convergence acceptance test of feature 003, scenario US1-20, both sides (tasks T294; docs/protocol/59 section 13.6; 29b part
*> 2 sections 9.3 and 9.5): a new superflat world made through the client's single-player host from the generated vanilla packs
*> (CC_GENERATED_DIR; a failing case without them). A joined survival Player falls 2 blocks onto farmland (the trample is
*> certain: the draw is below 2 - 0.5), once without a key and once with forward held: the farmland under it turns to dirt and
*> the Player is lifted onto the dirt's top, the walking Player keeps its momentum, and the core answers no Player Position
*> other than the lift. The trampling happens while the core handles the Player's movement packet, so the lift and the block
*> change reach the client together (59 section 13.6, "Order against the block change"). The floor's top is y -60; the
*> farmland replaces floor blocks (top y -60.0625).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-LIFT-LIVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONVH.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-DIR                 PIC X(64) VALUE "build/conv-f3us1-lift-live   ".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 26.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-FOLDER              PIC X(80) VALUE "LiftLive".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 8.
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
 01 WS-W                   BINARY-LONG VALUE CC-KEY-W.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-FARM-NOW            BINARY-LONG.
 01 WS-FARM-WAS            BINARY-LONG.
 01 WS-Y0                  FLOAT-LONG.
 01 WS-Z0                  FLOAT-LONG.
 01 WS-STEP                FLOAT-LONG.
 01 WS-LIFTED              BINARY-LONG.
 01 WS-AFTER               BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160).
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-TP0                 BINARY-LONG.
 01 WS-TP1                 BINARY-LONG.
 01 WS-SX                  FLOAT-LONG.
 01 WS-PEAK                FLOAT-LONG.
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
         MOVE "acceptance US1-20 live: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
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
     MOVE "acceptance US1-20 live: given the generated packs when the world is made then the Player is in play" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "/gamemode survival" TO WS-LINE
     MOVE 18 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE "farmland" TO WS-KEY
     MOVE "moisture=7" TO WS-PAIRS
     MOVE -61 TO WS-Y
     PERFORM VARYING WS-Z FROM 2 BY 1 UNTIL WS-Z > 12
         MOVE 2 TO WS-X PERFORM PUT-BLOCK
         MOVE 3 TO WS-X PERFORM PUT-BLOCK
         MOVE 6 TO WS-X PERFORM PUT-BLOCK
         MOVE 7 TO WS-X PERFORM PUT-BLOCK
     END-PERFORM

*>   Standing: the Player falls from y -58.0625 onto the farmland cell (2, -61, 6).
     MOVE 2 TO WS-X
     MOVE 6 TO WS-Z
     CALL "LFT-STATE" USING WS-X WS-Y WS-Z WS-FARM-NOW
     MOVE WS-FARM-NOW TO WS-FARM-WAS
     MOVE "/tp Alice 2.5 -58.0625 6.5" TO WS-LINE
     MOVE 26 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 4 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "LFT-TELEPORTS" USING WS-TP0
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 60 OR WS-FARM-NOW NOT = WS-FARM-WAS
         CALL "CV-STEPS" USING CONVH WS-ONE
         CALL "LFT-STATE" USING WS-X WS-Y WS-Z WS-FARM-NOW
     END-PERFORM
     MOVE "acceptance US1-20 live: given the Player falls 2 blocks onto farmland then the farmland is trampled" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-FARM-NOW NOT = WS-FARM-WAS
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 6 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE "acceptance US1-20 live: given the farmland is trampled under the standing Player then the client's Player is lifted to y -60.0" TO TL-CASE
     MOVE -600000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "LFT-SERVER-Y" USING WS-SX
     MOVE "acceptance US1-20 live: given that lift then the server's accepted y is the client's" TO TL-CASE
     MOVE -600000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-SX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "LFT-TELEPORTS" USING WS-TP1
     MOVE "acceptance US1-20 live: given that lift then the core answered one Player Position, the lift" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-TP1 - WS-TP0
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Walking: the Player falls from y -58.0625 at (6.5, 3.5) with forward held (yaw 0: towards +z) and lands on the farmland.
     MOVE "/tp Alice 6.5 -58.0625 3.5" TO WS-LINE
     MOVE 26 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 4 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE 0 TO PL-YAW PL-PITCH
     CALL "LFT-TELEPORTS" USING WS-TP0
     CALL "CV-KEY-SET" USING CONVH WS-ALICE WS-W WS-DOWN
     MOVE 0 TO WS-LIFTED WS-AFTER
     MOVE 0 TO WS-STEP
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 60 OR WS-AFTER = 2
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         MOVE PL-Y TO WS-Y0
         MOVE PL-Z TO WS-Z0
         CALL "CV-STEPS" USING CONVH WS-ONE
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         IF WS-LIFTED = 1 AND WS-AFTER < 2
             ADD 1 TO WS-AFTER
             COMPUTE WS-STEP = PL-Z - WS-Z0
         END-IF
         IF WS-LIFTED = 0 AND PL-Y > WS-Y0 + 0.01
             MOVE 1 TO WS-LIFTED
         END-IF
     END-PERFORM
     MOVE "acceptance US1-20 live: given the farmland is trampled under the walking Player then the client's Player is lifted" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-LIFTED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A Player whose velocity the lift had zeroed would step 0.098 (the ground acceleration alone); with the momentum kept the
*>   step is that plus 0.546 times the velocity it had.
     MOVE "acceptance US1-20 live: given that lift then the walking Player keeps its momentum: the second tick after it steps more than 0.13" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-STEP > 0.13
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 6 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "CV-KEY-SET" USING CONVH WS-ALICE WS-W WS-UP
     MOVE 4 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     CALL "LFT-SERVER-Y" USING WS-SX
     MOVE "acceptance US1-20 live: given that walk then the server's accepted y is the client's" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = PL-Y * 10000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-SX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "LFT-TELEPORTS" USING WS-TP1
     MOVE "acceptance US1-20 live: given that walk then the core answered no Player Position other than the lift" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-TP1 - WS-TP0
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 PUT-BLOCK.
     CALL "LFT-PUT" USING WS-KEY WS-PAIRS WS-X WS-Y WS-Z.
 END PROGRAM ACC-F3US1-LIFT-LIVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LFT-PUT.
*> USING key (PIC X(112)), pairs (PIC X(160)), x, y, z: the state of that block and properties is set in the dimension of the
*> core's first player (LEVEL-SET-BLOCK, flags 3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 3.
 01 WS-BUDGET              BINARY-LONG VALUE 512.
 01 WS-RESULT              BINARY-LONG.
 LINKAGE SECTION.
 01 L-KEY                  PIC X(112).
 01 L-PAIRS                PIC X(160).
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING L-KEY L-PAIRS L-X L-Y L-Z.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1
             CALL "BLOCKS-STATE-OF" USING L-KEY L-PAIRS WS-STATE
             CALL "LEVEL-SET-BLOCK" USING PL-DIM(WS-ROW) L-X L-Y L-Z WS-STATE WS-FLAGS WS-BUDGET WS-RESULT
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM LFT-PUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LFT-TELEPORTS.
*> USING count out (BINARY-LONG): the sum of the teleport ids the core has sent over its used connections.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-COUNT.
     MOVE 0 TO L-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CORE-MAX-CONNS
         IF CN-USED(WS-I) = 1
             ADD CN-TELEPORT-ID(WS-I) TO L-COUNT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM LFT-TELEPORTS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LFT-SERVER-Y.
*> USING x out (FLOAT-LONG): the accepted y of the core's first player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-X                    FLOAT-LONG.
 PROCEDURE DIVISION USING L-X.
     MOVE 0 TO L-X
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1
             MOVE PL-Y(WS-ROW) TO L-X
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM LFT-SERVER-Y.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LFT-PLAYERS.
*> USING count out (BINARY-LONG): the players of the core that are alive.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-COUNT.
     MOVE 0 TO L-COUNT
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1 AND PL-STATE(WS-ROW) = PS-ALIVE
             ADD 1 TO L-COUNT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM LFT-PLAYERS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LFT-STATE.
*> USING x, y, z (BINARY-LONG), state out: the block state of that cell in the dimension of the core's first player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z L-STATE.
     MOVE 0 TO L-STATE
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1
             CALL "WORLD-GET-BLOCK" USING PL-DIM(WS-ROW) L-X L-Y L-Z L-STATE
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM LFT-STATE.
