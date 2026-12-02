*> Acceptance test of CC-0117, client side, through the real core (a hosted superflat world of the standard content set, no test double): a summoned
*> skeleton arrives with its bow (Set Equipment, slot 0), the bow is drawn in its hand, its arms hang while it has no target, and once it targets the
*> player (the aggressive bit of the mob flags, docs/protocol/54 section 2.3) both arms are raised to the bow-and-arrow pose of 34-2 section 4.2
*> (both xRot = -pi/2 + head xRot: the arms point level at a target at its own height) while the living flags say it uses the bow (58 section 2.1).
*> The arm directions are the ones the model hands to the held-item pass (EN-HAND-V 4 to 6: from the shoulder to the hand, y up).
*> The bow-and-arrow pose differs from the arms of an aggressive skeleton without a bow (34-2 section 4.7: yRot -0.1 and +0.1, 0.2 apart) by the
*> yaw of the two arms: -0.1 for the main arm and 0.1 + 0.4 for the other (0.6 apart), so the test reads the angle between the two arms' headings.
*> A skeleton the night spawned by itself (the natural spawn path of the hosted world) holds the bow too.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0117-SKELETON-BOW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY COREAPI.
 01 WS-BEST                FLOAT-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0117".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Arms".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Arms".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-T                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 3 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-KEY                 PIC X(112).
 01 WS-ITEM                BINARY-LONG.
 01 WS-ITEM-ROW            PIC X(270).
 01 WS-STATUS              BINARY-LONG.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-WITH                BINARY-LONG.
 01 WS-SAVED               BINARY-LONG.
 01 WS-AGG                 BINARY-LONG.
 01 WS-USE                 BINARY-LONG.
 01 WS-SWUNG               BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-POSE                PIC X(40).
 01 WS-PP                  BINARY-LONG.
 01 WS-HEAD-TABLE.
    05 WS-HEADING          FLOAT-LONG OCCURS 2 TIMES.
 01 WS-SPREAD              FLOAT-LONG.
 01 WS-OTHER               BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
*>   Hostile mobs are on (summon refuses them otherwise).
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
     MOVE "acceptance CC-0117 Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Night (no mob burns), the player creative (no target), the mob 5 blocks in front of the player.
     MOVE Z"time set 18000" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE Z"gamemode creative Alice" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-E(1) = FUNCTION INTEGER(PL-X)
     COMPUTE WS-E(2) = FUNCTION INTEGER(PL-Y)
     COMPUTE WS-E(3) = FUNCTION INTEGER(PL-Z) + 5
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:skeleton " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3))
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
*>       the one nearest to the place it was summoned at (the night may spawn others far away)
         COMPUTE WS-D = (EN-X(WS-R) - PL-X) ** 2 + (EN-Z(WS-R) - PL-Z - 5) ** 2
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "skeleton" AND (WS-ROW = 0 OR WS-D < WS-BEST)
             MOVE WS-R TO WS-ROW
             MOVE WS-D TO WS-BEST
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0117 Given a skeleton is summoned 5 blocks from the player Then the client has it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-ROW = 0
         STOP RUN
     END-IF
     MOVE "minecraft:bow" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-ITEM WS-ITEM-ROW WS-STATUS
     MOVE "acceptance CC-0117-1 Given the skeleton spawned in the core When its packets arrive Then its main hand (Set Equipment slot 0) holds the bow" TO TL-CASE
     MOVE WS-ITEM TO TL-EXPECTED-N
     MOVE EN-EQ(WS-ROW, 1) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM DRAW-FRAME
     MOVE RL-GI-COUNT TO WS-WITH
     MOVE EN-EQ(WS-ROW, 1) TO WS-SAVED
     MOVE 0 TO EN-EQ(WS-ROW, 1)
     PERFORM DRAW-FRAME
     MOVE "acceptance CC-0117-1 When the frame is drawn Then the bow adds held-item vertices that an empty hand does not (1: with > 0 and without = 0)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-WITH > 0 AND RL-GI-COUNT = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-SAVED TO EN-EQ(WS-ROW, 1)
     PERFORM DRAW-FRAME
     PERFORM NOTE-ARMS
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0117-2 Given the skeleton has no target When it is drawn Then it is not aggressive and both arms hang (right, left)" TO TL-CASE
     MOVE "0 down down" TO TL-EXPECTED
     MOVE WS-POSE TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM RUN-UNTIL-AGGRESSIVE
     MOVE 2 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM DRAW-FRAME
     PERFORM NOTE-ARMS
     MOVE "acceptance CC-0117-2 Given the player is in survival When the skeleton targets it Then it is aggressive and both arms point level, the bow-and-arrow pose (right, left)" TO TL-CASE
     MOVE "1 level level apart 0.6" TO TL-EXPECTED
     MOVE WS-POSE TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0117-2 When the skeleton draws Then the client knows it uses the item of its main hand (living flags 1) and still draws the bow" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF EN-LIVING(WS-ROW) = 1 AND RL-GI-COUNT > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The night goes on with the player in creative until a skeleton that was not summoned is in the replica.
     MOVE Z"gamemode creative Alice" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 0 TO WS-OTHER
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 1200 OR WS-OTHER > 0
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
             IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "skeleton" AND WS-R NOT = WS-ROW AND WS-OTHER = 0
                 MOVE WS-R TO WS-OTHER
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0117-1 Given the night spawns a skeleton by itself When its packets arrive Then its main hand holds the bow too" TO TL-CASE
     MOVE WS-ITEM TO TL-EXPECTED-N
     MOVE -1 TO TL-OBSERVED-N
     IF WS-OTHER > 0
         MOVE EN-EQ(WS-OTHER, 1) TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 DRAW-FRAME.
     MOVE PL-X TO WS-EYE(1)
     COMPUTE WS-EYE(2) = PL-Y + 1.62
     MOVE PL-Z TO WS-EYE(3)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     CALL "GROUND-ITEMS-MESH" USING CLIENT-STATE WS-EYE-TABLE.
 RUN-UNTIL-AGGRESSIVE.
     MOVE Z"gamemode survival Alice" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 0 TO WS-AGG WS-USE WS-SWUNG
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 300 OR WS-AGG = 1
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         IF FUNCTION MOD(FUNCTION INTEGER(EN-MOB-FLAGS(WS-ROW) / 4), 2) = 1
             MOVE 1 TO WS-AGG
         END-IF
     END-PERFORM.
 NOTE-ARMS.
     MOVE SPACES TO WS-POSE
     MOVE 1 TO WS-PP
     COMPUTE WS-E(1) = FUNCTION MOD(FUNCTION INTEGER(EN-MOB-FLAGS(WS-ROW) / 4), 2)
     STRING FUNCTION TRIM(WS-E(1)) DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
     PERFORM VARYING WS-H FROM 1 BY 1 UNTIL WS-H > 2
         EVALUATE TRUE
             WHEN EN-HAND-OK(WS-ROW, WS-H) NOT = 1
                 STRING " none" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
             WHEN EN-HAND-V(WS-ROW, WS-H, 5) < -0.9
                 STRING " down" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
             WHEN FUNCTION ABS(EN-HAND-V(WS-ROW, WS-H, 5)) < 0.2
                 STRING " level" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
             WHEN OTHER
                 STRING " other" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
         END-EVALUATE
     END-PERFORM
*>   The angle between the headings of two level arms (the arm bob adds less than 0.1): 0.6 of the bow-and-arrow pose, 0.2 of the bare arms.
     IF WS-POSE(2:12) = " level level"
         PERFORM VARYING WS-H FROM 1 BY 1 UNTIL WS-H > 2
             COMPUTE WS-FX = EN-HAND-V(WS-ROW, WS-H, 4)
             COMPUTE WS-FZ = EN-HAND-V(WS-ROW, WS-H, 6)
             COMPUTE WS-LEN = FUNCTION SQRT(WS-FX ** 2 + WS-FZ ** 2)
             COMPUTE WS-HEADING(WS-H) = FUNCTION ACOS(WS-FZ / WS-LEN)
             IF WS-FX < 0
                 COMPUTE WS-HEADING(WS-H) = 0 - WS-HEADING(WS-H)
             END-IF
         END-PERFORM
         COMPUTE WS-SPREAD = FUNCTION ABS(WS-HEADING(1) - WS-HEADING(2))
         IF WS-SPREAD > 3.141592653589793
             COMPUTE WS-SPREAD = 6.283185307179586 - WS-SPREAD
         END-IF
         EVALUATE TRUE
             WHEN WS-SPREAD > 0.5 AND WS-SPREAD < 0.7
                 STRING " apart 0.6" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
             WHEN WS-SPREAD > 0.1 AND WS-SPREAD < 0.3
                 STRING " apart 0.2" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
             WHEN OTHER
                 STRING " apart other" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
         END-EVALUATE
     END-IF.
 END PROGRAM ACC-CC0117-SKELETON-BOW.
 COPY CLTEST.
