*> Convergence acceptance test of feature 003, scenario US1-18, both sides (tasks T282; docs/protocol/59 section 10.5; 30 part
*> 3 sections 7.2, 8 and 10.1; 31 part 1 section 13; 53 section 10.3 rule 7): a new superflat world made through the client's
*> single-player host from the generated vanilla packs (CC_GENERATED_DIR; a failing case without them). Real pistons (plain,
*> with a slime block, with a honey block) and a shulker box move the joined survival Player on the client; the core answers
*> no Player Position and the Player stays in play, also when the client's replica differs from the server's world for the
*> move. The grass floor's top is y -60. A frame of the harness is one client tick.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-PISTONS-LIVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONVH.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-DIR                 PIC X(64) VALUE "build/conv-f3us1-pistons-live".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 29.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-FOLDER              PIC X(80) VALUE "PistonsLive".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 11.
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
 01 WS-BUTTON              BINARY-LONG VALUE CC-BUTTON-RIGHT.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-BUTTON-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-BUTTON-UP.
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
         MOVE "acceptance US1-18 live: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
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
     MOVE "acceptance US1-18 live: given the generated packs when the world is made then the Player is in play" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "/gamemode survival" TO WS-LINE
     MOVE 18 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH

*>   A. A plain push: the piston at (2, -60, 0) faces east, a stone at (3, -60, 0), the Player's box touching the stone.
     MOVE -60 TO WS-Y
     MOVE 0 TO WS-Z
     MOVE 2 TO WS-X
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 3 TO WS-X
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE "/tp Alice 4.3 -60 0.5" TO WS-LINE
     MOVE 21 TO WS-LINE-LENGTH
     PERFORM GO-THERE
     MOVE 1 TO WS-X
     PERFORM POWER
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE "acceptance US1-18 live: given a piston pushes a stone into the Player then the client's Player is pushed to x 5.31 (0.51, then 0.50)" TO TL-CASE
     MOVE 53100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PLV-SERVER-X" USING WS-SX
     MOVE "acceptance US1-18 live: given that push then the server's accepted position is the client's" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = PL-X * 10000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-SX * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 live: given that push then the core answered no Player Position" TO TL-CASE
     PERFORM CHECK-NO-TELEPORT

*>   B. A slime block launches: the piston at (8, -60, 0) faces up, the slime block on it, the Player on the slime block.
     MOVE 8 TO WS-X
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=up" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE -59 TO WS-Y
     MOVE "slime_block" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE "/tp Alice 8.5 -58 0.5" TO WS-LINE
     MOVE 21 TO WS-LINE-LENGTH
     PERFORM GO-THERE
     MOVE -61 TO WS-Y
     PERFORM POWER
     MOVE -100 TO WS-PEAK
     PERFORM 30 TIMES
         CALL "CV-STEPS" USING CONVH WS-ONE
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         IF PL-Y > WS-PEAK
             MOVE PL-Y TO WS-PEAK
         END-IF
     END-PERFORM
     MOVE "acceptance US1-18 live: given a piston moves a slime block up under the Player then the Player is launched (peak above y -54)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-PEAK > -54
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 live: given that launch then the core answered no Player Position" TO TL-CASE
     PERFORM CHECK-NO-TELEPORT

*>   C. A honey block carries: the piston at (2, -59, 4) faces east, the honey block before it (air below), the Player on it.
     MOVE -59 TO WS-Y
     MOVE 4 TO WS-Z
     MOVE 2 TO WS-X
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 3 TO WS-X
     MOVE "honey_block" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE "/tp Alice 3.5 -58.0625 4.5" TO WS-LINE
     MOVE 26 TO WS-LINE-LENGTH
     PERFORM GO-THERE
     MOVE 1 TO WS-X
     PERFORM POWER
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE "acceptance US1-18 live: given a piston moves a honey block under the Player then the Player is carried one block east (x 4.5)" TO TL-CASE
     MOVE 45000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 live: given that carry then the core answered no Player Position" TO TL-CASE
     PERFORM CHECK-NO-TELEPORT

*>   D. A shulker box: the box at (12, -60, 0) faces up, the Player on it looks down and opens it.
     MOVE -60 TO WS-Y
     MOVE 0 TO WS-Z
     MOVE 12 TO WS-X
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE "/tp Alice 12.5 -59 0.5" TO WS-LINE
     MOVE 22 TO WS-LINE-LENGTH
     PERFORM GO-THERE
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE 90 TO PL-PITCH
     MOVE 2 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "PLV-TELEPORTS" USING WS-TP0
     CALL "CV-BUTTON-SET" USING CONVH WS-ALICE WS-BUTTON WS-DOWN
     CALL "CV-STEPS" USING CONVH WS-ONE
     CALL "CV-BUTTON-SET" USING CONVH WS-ALICE WS-BUTTON WS-UP
     MOVE 18 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE "acceptance US1-18 live: given the Player opens the shulker box it stands on then the lid lifts it half a block (y -58.5)" TO TL-CASE
     MOVE -585000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 live: given that lift then the core answered no Player Position" TO TL-CASE
     PERFORM CHECK-NO-TELEPORT

*>   E. The client's replica differs from the server's world for the move: the stone the server pushes is air in the replica.
     MOVE 8 TO WS-Z
     MOVE 2 TO WS-X
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 3 TO WS-X
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE "/tp Alice 4.3 -60 8.5" TO WS-LINE
     MOVE 21 TO WS-LINE-LENGTH
     PERFORM GO-THERE
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-AIR
     MOVE 1 TO WS-X
     PERFORM POWER
     MOVE 40 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     MOVE "acceptance US1-18 live: given the replica lacks the pushed stone when the piston extends then the core answers no Player Position" TO TL-CASE
     PERFORM CHECK-NO-TELEPORT
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE "acceptance US1-18 live: given all the moves then the Player is still in play (no disconnect)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     CALL "PLV-PLAYERS" USING WS-I
     IF WS-I = 1 AND CN-PHASE(CONN-GAME) = PH-PLAY AND PL-LOADED = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The block WS-KEY with the properties WS-PAIRS at (WS-X, WS-Y, WS-Z) of the server's world.
 PUT-BLOCK.
     CALL "PLV-PUT" USING WS-KEY WS-PAIRS WS-X WS-Y WS-Z.

*> The Player is teleported by the command in WS-LINE and ten frames pass (the teleport is answered, the blocks arrive).
 GO-THERE.
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES.

*> A redstone block at (WS-X, WS-Y, WS-Z); the core's teleport count before it is kept.
 POWER.
     CALL "PLV-TELEPORTS" USING WS-TP0
     MOVE "redstone_block" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PUT-BLOCK.

*> The case named by the caller: no teleport id was used since POWER.
 CHECK-NO-TELEPORT.
     CALL "PLV-TELEPORTS" USING WS-TP1
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-TP1 - WS-TP0
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-F3US1-PISTONS-LIVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLV-PUT.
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
 END PROGRAM PLV-PUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLV-TELEPORTS.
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
 END PROGRAM PLV-TELEPORTS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLV-SERVER-X.
*> USING x out (FLOAT-LONG): the accepted x of the core's first player.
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
             MOVE PL-X(WS-ROW) TO L-X
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PLV-SERVER-X.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLV-PLAYERS.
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
 END PROGRAM PLV-PLAYERS.
