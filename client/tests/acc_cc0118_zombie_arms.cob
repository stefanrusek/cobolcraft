*> Acceptance test of CC-0118, client side, through the real core (a hosted superflat world of the standard content set, no test double): a summoned
*> zombie without a target holds its arms forwards (34-2 section 4.3: xRot -pi/2.25, the hands below the shoulders), a zombie that targets the
*> player is aggressive (bit 4 of the mob flags, docs/protocol/54 section 2.3) and holds them higher (xRot -pi/1.5, the hands above the shoulders),
*> and its attack arrives as a swing (Swing Animation).
*> The arms are read from the entity mesh: of the vertices between 0.56 and 1 block from the zombie's axis (the head and the body stay within 0.36,
*> the outer shoulder corners within 0.52: only the hand ends of arms held forwards are farther out) the highest one above the feet. The shoulder
*> is 22 pixels up, the arm reaches 10 pixels past it and is 4 thick: about 1.4 for -pi/2.25, about 1.8 for -pi/1.5.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0118-ZOMBIE-ARMS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY COREAPI.
 01 WS-BEST                FLOAT-LONG.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0118".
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
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-AGG                 BINARY-LONG.
 01 WS-SWUNG               BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-POSE                PIC X(40).
 01 WS-PP                  BINARY-LONG.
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
     MOVE "acceptance CC-0118 Given a superflat world of the standard content set is open" TO TL-CASE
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
     STRING "summon minecraft:zombie " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3))
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
*>       the one nearest to the place it was summoned at (the night may spawn others far away)
         COMPUTE WS-D = (EN-X(WS-R) - PL-X) ** 2 + (EN-Z(WS-R) - PL-Z - 5) ** 2
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "zombie" AND (WS-ROW = 0 OR WS-D < WS-BEST)
             MOVE WS-R TO WS-ROW
             MOVE WS-D TO WS-BEST
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0118 Given a zombie is summoned 5 blocks from the player Then the client has it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-ROW = 0
         STOP RUN
     END-IF
     PERFORM DRAW-FRAME
     PERFORM NOTE-ARMS
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0118-1 Given the zombie has no target When it is drawn Then it is not aggressive and its arms point forwards below the shoulders" TO TL-CASE
     MOVE "0 forward" TO TL-EXPECTED
     MOVE WS-POSE TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM RUN-UNTIL-AGGRESSIVE
     MOVE 2 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM DRAW-FRAME
     PERFORM NOTE-ARMS
     MOVE "acceptance CC-0118-1 Given the player is in survival When the zombie targets it Then it is aggressive and its arms are raised above the shoulders" TO TL-CASE
     MOVE "1 raised" TO TL-EXPECTED
     MOVE WS-POSE TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-SWUNG
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 400 OR WS-SWUNG = 1
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         IF EN-SW-ACTIVE(WS-ROW) = 1
             MOVE 1 TO WS-SWUNG
         END-IF
     END-PERFORM
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0118-2 Given the zombie reaches the player When it attacks Then the client has its swing (Swing Animation)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-SWUNG TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 DRAW-FRAME.
     MOVE PL-X TO WS-EYE(1)
     COMPUTE WS-EYE(2) = PL-Y + 1.62
     MOVE PL-Z TO WS-EYE(3)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE.
 RUN-UNTIL-AGGRESSIVE.
     MOVE Z"gamemode survival Alice" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 0 TO WS-AGG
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
     MOVE -1 TO WS-TOP
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > RL-EN-COUNT
         COMPUTE WS-FX = RL-EN-X(WS-J) + WS-EYE(1) - EN-X(WS-ROW)
         COMPUTE WS-FZ = RL-EN-Z(WS-J) + WS-EYE(3) - EN-Z(WS-ROW)
         COMPUTE WS-LEN = FUNCTION SQRT(WS-FX ** 2 + WS-FZ ** 2)
         COMPUTE WS-VY = RL-EN-Y(WS-J) + WS-EYE(2) - EN-Y(WS-ROW)
         IF WS-LEN > 0.56 AND WS-LEN < 1 AND WS-VY > WS-TOP AND WS-VY < 3
             MOVE WS-VY TO WS-TOP
         END-IF
     END-PERFORM
     EVALUATE TRUE
         WHEN WS-TOP < 0
             STRING " none" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
         WHEN WS-TOP > 1.1 AND WS-TOP < 1.5
             STRING " forward" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
         WHEN WS-TOP > 1.6 AND WS-TOP < 2
             STRING " raised" DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
         WHEN OTHER
             COMPUTE WS-E(2) ROUNDED = WS-TOP * 100
             STRING " other " FUNCTION TRIM(WS-E(2)) DELIMITED BY SIZE INTO WS-POSE POINTER WS-PP
     END-EVALUATE.
 END PROGRAM ACC-CC0118-ZOMBIE-ARMS.
 COPY CLTEST.
