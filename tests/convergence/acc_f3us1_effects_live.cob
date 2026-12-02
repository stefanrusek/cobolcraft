*> Convergence acceptance test of feature 003, user story 1, scenario 16, both sides (tasks T212; docs/protocol/59 sections 11.3
*> to 11.5): a new superflat world made through the client's single-player host from the generated vanilla packs (CC_GENERATED_DIR;
*> a failing case without them). A survival Player is given Speed II by /effect and walks: the client moves by the movement speed
*> the core sent in Update Attributes (steady 0.3022027 a tick) and the core answers no Player Position. Then the floor is filled
*> with soul sand, the Player's feet slot gets an item with Soul Speed III (EFX-WEAR writes the core's equipment slot) and it
*> walks at 0.3486124 a tick, again with no Player Position. A frame of the harness is one client tick.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-EFFECTS-LIVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONVH.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-DIR                 PIC X(64) VALUE "build/conv-f3us1-effects-live".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 29.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-FOLDER              PIC X(80) VALUE "EffectsLive".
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
 01 WS-KEY                 BINARY-LONG VALUE CC-KEY-W.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-X0                  FLOAT-LONG.
 01 WS-Z0                  FLOAT-LONG.
 01 WS-STEP                FLOAT-LONG.
 01 WS-TP0                 BINARY-LONG.
 01 WS-TP1                 BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG VALUE 3.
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
         MOVE "acceptance US1-16 live: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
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
     MOVE "acceptance US1-16 live: given the generated packs when the world is made then the Player is in play" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Survival at the origin on the grass floor (top y -60), Speed II.
     MOVE "/gamemode survival" TO WS-LINE
     MOVE 18 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE "/tp Alice 0.5 -60 0.5" TO WS-LINE
     MOVE 21 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE "/effect give Alice minecraft:speed 600 1" TO WS-LINE
     MOVE 40 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     PERFORM WALK
     MOVE "acceptance US1-16 live: given Speed II from the core when the Player walks then the client settles at 0.3022027 a tick (59 11.3)" TO TL-CASE
     MOVE 302203 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-STEP * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-16 live: then the core answered no Player Position while it walked" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-TP1 - WS-TP0
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Soul sand under the Player (the cells of the floor's top layer), Soul Speed III on the feet.
     MOVE "/effect clear Alice" TO WS-LINE
     MOVE 19 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE "/tp Alice 0.5 -60 0.5" TO WS-LINE
     MOVE 21 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     MOVE "/fill -26 -61 -26 26 -61 26 minecraft:soul_sand" TO WS-LINE
     MOVE 47 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     CALL "EFX-WEAR" USING WS-LEVEL
     PERFORM WALK
     MOVE "acceptance US1-16 live: given Soul Speed III on soul sand when the Player walks then the client settles at 0.3486124 a tick" TO TL-CASE
     MOVE 348612 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-STEP * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-16 live: then the core answered no Player Position while it walked on soul sand" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-TP1 - WS-TP0
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> Ten frames at rest, forward held for 60 frames, WS-STEP the horizontal displacement of one more frame; WS-TP0 and WS-TP1 the
*> core's teleport count before and after the walk.
 WALK.
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "EFX-TELEPORTS" USING WS-TP0
     CALL "CV-KEY-SET" USING CONVH WS-ALICE WS-KEY WS-DOWN
     MOVE 60 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE PL-X TO WS-X0
     MOVE PL-Z TO WS-Z0
     MOVE 1 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     COMPUTE WS-STEP = FUNCTION SQRT((PL-X - WS-X0) ** 2 + (PL-Z - WS-Z0) ** 2)
     CALL "CV-KEY-SET" USING CONVH WS-ALICE WS-KEY WS-UP
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "EFX-TELEPORTS" USING WS-TP1.
 END PROGRAM ACC-F3US1-EFFECTS-LIVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EFX-TELEPORTS.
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
 END PROGRAM EFX-TELEPORTS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EFX-WEAR.
*> USING level (BINARY-LONG): the feet slot of the core's first player holds one item with Soul Speed at that level.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CMENU.
 01 WS-ROW                 BINARY-LONG.
 01 WS-KEY                 PIC X(112) VALUE "minecraft:soul_speed".
 01 WS-ENCH                BINARY-LONG.
 01 WS-HANDLE              BINARY-LONG.
 LINKAGE SECTION.
 01 L-LEVEL                BINARY-LONG.
 PROCEDURE DIVISION USING L-LEVEL.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1
             CALL "TOOL-ENCHANT-ID" USING WS-KEY WS-ENCH
             MOVE 0 TO WS-HANDLE
             CALL "SP-ADD-ENCHANT" USING WS-HANDLE WS-ENCH L-LEVEL
             MOVE 5 TO MN-EQUIP-ITEM(WS-ROW, 1)
             MOVE 1 TO MN-EQUIP-COUNT(WS-ROW, 1)
             MOVE WS-HANDLE TO MN-EQUIP-VAR(WS-ROW, 1)
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM EFX-WEAR.
