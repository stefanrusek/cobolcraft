*> Acceptance test of CC-0200 (docs/protocol/31-block-entities-5 section 4.2 to 4.4, 39 section 7.6, 21 section 6.4.5, 35-7 sections 2.1, 10.1 and 10.4): the gateway the dragon
*> fight makes on the main island takes its user to the outer islands. Alice travels to the End of a standard world (the real End generator), the fight scans its state and makes its
*> dragon, the dragon dies (health 0, the 200 ticks of its death) and the fight pops a gateway index: the gateway G stands at the position of 21 section 6.4.5. The program runs itself
*> with "expect" and G: a second process opens another folder of the same seed and works out, with this file's own reading of 31-5 section 4.4 (GX-EXPECT), where the search must end:
*> the return gateway's position E (ten above the tallest block within 16 of the chosen spot) and the arrival cell A (one above the tallest non-bedrock block within 5 of E raised by
*> 2). Then Alice, in creative mode, steps into G: the chunks out there were not loaded before; she is at A, on ground; G stores E (its entity and its block entity); a gateway with
*> its bedrock frame stands at E and leads back to G; a second use of G goes to the stored exit and builds nothing. A second gateway G2 of the fight is made and left unused, and the
*> world is saved. The program runs itself with "reload": a new process opens the saved folder: the return gateway leads back, G leads to A again, the unused G2 takes her to the outer
*> islands (far out along its direction, a return gateway at its exit, ground under her), and the same again after a save and a reopen inside that process. Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0200-GATEWAY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY NETHERDIM.
 COPY ENDTRAVEL.
 COPY ENDGATEWAY.
 COPY ENDFIGHT.
 COPY DRAGSTATE.
 COPY FIGHTRT.
 COPY BESTATE.
 01 WS-ARGS                BINARY-LONG.
 01 WS-ARG                 PIC X(32).
 01 WS-COMMAND             PIC X(1200).
 01 WS-STATUS              BINARY-LONG.
 01 WS-SKIP                BINARY-LONG.
 01 WS-FOLDER              PIC X(64) VALUE "build/core-test-gateway".
 01 WS-FOLDER-Z            PIC X(64) VALUE Z"build/core-test-gateway".
 01 WS-FOLDER-X            PIC X(64) VALUE "build/core-test-gateway-x".
 01 WS-CREATED             BINARY-LONG.
 01 WS-NAME-A              PIC X(16) VALUE "Alice".
 01 WS-LENGTH-A            BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-CROW                BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-STATE               BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-BEDROCK             BINARY-LONG.
 01 WS-PORTAL              BINARY-LONG.
 01 WS-GATEWAY             BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ANGLE               FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-D                   BINARY-DOUBLE.
 01 WS-GATE                BINARY-LONG.
 01 WS-BACK                BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-ROWS                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-FORTY               BINARY-LONG VALUE 40.
 01 WS-FIFTY               BINARY-LONG VALUE 50.
 01 WS-DEATH               BINARY-LONG VALUE 205.
 01 WS-GET                 BINARY-LONG VALUE 3.
 01 WS-FIVE                BINARY-LONG VALUE 5.
 01 WS-FALSE               BINARY-LONG VALUE 0.
 01 WS-WRITE               BINARY-LONG VALUE 1.
 01 WS-READ                BINARY-LONG VALUE 2.
 01 WS-FILE-EXPECT         BINARY-LONG VALUE 1.
 01 WS-FILE-STATE          BINARY-LONG VALUE 2.
 01 WS-ED                  PIC -(8)9.
*> What the processes hand each other (GX-FILE): the gateway G, the expected kind (1 a spawn was found in the chunk, 2 an island was made), exit E and arrival cell A, the
*> arrival cell R of the way back, the second gateway G2 and the podium's y.
 01 WS-REC.
    05 WS-KIND             PIC S9(9) SIGN LEADING SEPARATE.
    05 WS-G                PIC S9(9) SIGN LEADING SEPARATE OCCURS 3 TIMES.
    05 WS-E                PIC S9(9) SIGN LEADING SEPARATE OCCURS 3 TIMES.
    05 WS-A                PIC S9(9) SIGN LEADING SEPARATE OCCURS 3 TIMES.
    05 WS-R                PIC S9(9) SIGN LEADING SEPARATE OCCURS 3 TIMES.
    05 WS-G2               PIC S9(9) SIGN LEADING SEPARATE OCCURS 3 TIMES.
    05 WS-PODIUM           PIC S9(9) SIGN LEADING SEPARATE.
    05 FILLER              PIC X(70) VALUE SPACES.
 01 WS-ARG-NUM             PIC S9(9) SIGN LEADING SEPARATE.
 01 WS-KX                  BINARY-LONG.
 01 WS-KY                  BINARY-LONG.
 01 WS-KZ                  BINARY-LONG.
 01 WS-EX                  BINARY-LONG.
 01 WS-EY                  BINARY-LONG.
 01 WS-EZ                  BINARY-LONG.
 01 WS-AX                  BINARY-LONG.
 01 WS-AY                  BINARY-LONG.
 01 WS-AZ                  BINARY-LONG.
 01 WS-KIND-N              BINARY-LONG.
 01 WS-SX                  BINARY-LONG.
 01 WS-SY                  BINARY-LONG.
 01 WS-SZ                  BINARY-LONG.
 01 WS-QX                  BINARY-LONG.
 01 WS-QY                  BINARY-LONG.
 01 WS-QZ                  BINARY-LONG.
 01 WS-E2X                 BINARY-LONG.
 01 WS-E2Y                 BINARY-LONG.
 01 WS-E2Z                 BINARY-LONG.
 01 WS-A2X                 BINARY-LONG.
 01 WS-A2Y                 BINARY-LONG.
 01 WS-A2Z                 BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     ACCEPT WS-ARGS FROM ARGUMENT-NUMBER
     IF WS-ARGS > 0
         ACCEPT WS-ARG FROM ARGUMENT-VALUE
         IF WS-ARG = "expect"
             PERFORM EXPECT-RUN
         ELSE
             PERFORM RELOADED
         END-IF
         STOP RUN
     END-IF
     CALL "PT-OPEN-IN" USING WS-SKIP WS-FOLDER
     IF WS-SKIP = 1
         MOVE "acceptance CC-0200 gateway: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
*>   the real End generator (the portal tests keep the placeholder island)
     MOVE 0 TO ND-PLACEHOLDER
     PERFORM FIND-STATES
     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW

*>   The column (0, 0) of the End before anyone is there: the podium centre is one below its surface (21 section 6.4.5).
     MOVE 0 TO WS-TOP
     MOVE 0 TO WS-X MOVE 0 TO WS-Z
     PERFORM VARYING WS-Y FROM 255 BY -1 UNTIL WS-Y < 0 OR WS-TOP > 0
         CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
         IF WS-STATE NOT = 0
             COMPUTE WS-TOP = WS-Y + 1
         END-IF
     END-PERFORM
     COMPUTE WS-P = WS-TOP - 1

*>   She travels through an end portal block of the overworld and stands on the central island.
     MOVE 10 TO WS-X MOVE 100 TO WS-Y MOVE 10 TO WS-Z
     CALL "WORLD-SET-BLOCK" USING DIM-STANDARD-OVERWORLD WS-X WS-Y WS-Z WS-PORTAL
     MOVE 10.5 TO PL-X(WS-ROW)
     MOVE 100.0 TO PL-Y(WS-ROW)
     MOVE 10.5 TO PL-Z(WS-ROW)
     CALL "TEST-TICKS" USING WS-TWO
     MOVE "acceptance CC-0200 gateway: Given Alice travelled to the End of a standard world (row 5)" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 24.5 TO PL-X(WS-ROW)
     COMPUTE PL-Y(WS-ROW) = WS-P + 2
     MOVE 0.5 TO PL-Z(WS-ROW)
     CALL "CHUNKS-FOLLOW" USING WS-ALICE
     CALL "TEST-TICKS" USING WS-FORTY
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     MOVE "acceptance CC-0200 gateway: Given the fight scanned its state (not killed, 20 gateway indexes left)" TO TL-CASE
     MOVE 20 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EF-KILLED * 1000 + EF-GATEWAY-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   the index the kill will pop is the last of the list (21 section 6.4.5), and the one after it the one before
     MOVE EF-GATEWAY(20) TO WS-N
     PERFORM GATEWAY-AT
     MOVE WS-QX TO WS-KX
     MOVE WS-QY TO WS-KY
     MOVE WS-QZ TO WS-KZ
     MOVE EF-GATEWAY(19) TO WS-N
     PERFORM GATEWAY-AT
     MOVE WS-QX TO WS-G2(1)
     MOVE WS-QY TO WS-G2(2)
     MOVE WS-QZ TO WS-G2(3)

*>   The dragon dies: health 0, then the 200 ticks of its death (21 section 6.4.4).
     MOVE 0 TO DG-HP
     CALL "TEST-TICKS" USING WS-DEATH
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     MOVE "acceptance CC-0200 gateway: Given the dragon was killed (killed 1, 19 gateway indexes left)" TO TL-CASE
     MOVE 1019 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EF-KILLED * 1000 + EF-GATEWAY-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-KX WS-KY WS-KZ WS-STATE
     MOVE "acceptance CC-0200 gateway: Given the fight's gateway G stands at (floor(96 cos a), 75, floor(96 sin a)), a = 2 (-pi + 0.15707963 n), n the popped index" TO TL-CASE
     MOVE WS-GATEWAY TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   the chunk 1024 blocks out along G's direction, where the search starts (4.4), is not loaded
     COMPUTE WS-LEN = FUNCTION SQRT(WS-KX * WS-KX + WS-KZ * WS-KZ)
     COMPUTE WS-F = WS-KX / WS-LEN * 1024 / 16
     COMPUTE WS-CX = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = WS-KZ / WS-LEN * 1024 / 16
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-F)
     CALL "WORLD-FIND" USING DIM-STANDARD-END WS-CX WS-CZ WS-CROW
     MOVE "acceptance CC-0200 gateway: Given the chunk 1024 blocks out along G's direction is not loaded" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-CROW TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Another process works out where the search of 4.4 must end, in a world of the same seed that nobody has played in.
     MOVE WS-KX TO WS-G(1)
     MOVE WS-KY TO WS-G(2)
     MOVE WS-KZ TO WS-G(3)
     MOVE SPACES TO WS-COMMAND
     STRING FUNCTION TRIM(FUNCTION MODULE-PATH) " expect " WS-G(1) " " WS-G(2) " " WS-G(3) DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     MOVE "acceptance CC-0200 gateway: Given the expected exit and arrival were worked out from 31-5 section 4.4 in a world of the same seed (status 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATUS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-G2(1) TO WS-QX
     MOVE WS-G2(2) TO WS-QY
     MOVE WS-G2(3) TO WS-QZ
     CALL "GX-FILE" USING WS-READ WS-FILE-EXPECT WS-REC
     MOVE WS-QX TO WS-G2(1)
     MOVE WS-QY TO WS-G2(2)
     MOVE WS-QZ TO WS-G2(3)
     MOVE WS-KIND TO WS-KIND-N
     MOVE WS-E(1) TO WS-EX
     MOVE WS-E(2) TO WS-EY
     MOVE WS-E(3) TO WS-EZ
     MOVE WS-A(1) TO WS-AX
     MOVE WS-A(2) TO WS-AY
     MOVE WS-A(3) TO WS-AZ
     MOVE "acceptance CC-0200 gateway: Given the search of this seed finds end stone in the chunk it picks (kind 1) and the exit is at least 768 blocks out" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     COMPUTE WS-D = WS-EX * WS-EX + WS-EZ * WS-EZ
     IF WS-D >= 589824
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     COMPUTE TL-OBSERVED-N = TL-OBSERVED-N + WS-KIND-N * 10
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   She is in creative mode, as the operator was, and steps into G.
     MOVE 1 TO PL-MODE(WS-ROW)
     MOVE WS-KX TO WS-SX
     MOVE WS-KY TO WS-SY
     MOVE WS-KZ TO WS-SZ
     PERFORM STEP-IN
     MOVE "acceptance CC-0200 gateway: When Alice steps into G Then she stands at the bottom centre of the cell the search gives (twice x, y, z)" TO TL-CASE
     PERFORM CHECK-AT-A
     MOVE "acceptance CC-0200 gateway: Then she is not on the entry platform at (100.5, 50, 0.5): she is at least 700 blocks from the middle of the End" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     COMPUTE WS-D = PL-X(WS-ROW) * PL-X(WS-ROW) + PL-Z(WS-ROW) * PL-Z(WS-ROW)
     IF WS-D >= 490000
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0200 gateway: Then there is ground when she arrives: a full block under her feet, her two cells free, the chunk loaded" TO TL-CASE
     PERFORM CHECK-GROUND
     CALL "END-GATEWAY-FIND" USING DIM-STANDARD-END WS-KX WS-KY WS-KZ WS-GATE
     MOVE "acceptance CC-0200 gateway: Then G's entity stores the exit E, not exact (31-5 4.4 step 1: setExitPosition)" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     MOVE WS-EX TO WS-QX
     MOVE WS-EY TO WS-QY
     MOVE WS-EZ TO WS-QZ
     PERFORM TRIPLE-TEXT
     STRING "1 0 " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-EXPECTED
     MOVE 0 TO WS-QX WS-QY WS-QZ
     MOVE 9 TO WS-I
     IF WS-GATE > 0
         MOVE EG-EXIT-X(WS-GATE) TO WS-QX
         MOVE EG-EXIT-Y(WS-GATE) TO WS-QY
         MOVE EG-EXIT-Z(WS-GATE) TO WS-QZ
         COMPUTE WS-I = EG-HAS-EXIT(WS-GATE) * 10 + EG-EXACT(WS-GATE)
     END-IF
     PERFORM TRIPLE-TEXT
     EVALUATE WS-I
         WHEN 10
             STRING "1 0 " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-OBSERVED
         WHEN OTHER
             STRING "? ? " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-OBSERVED
     END-EVALUATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-KX TO WS-SX
     MOVE WS-KY TO WS-SY
     MOVE WS-KZ TO WS-SZ
     MOVE "acceptance CC-0200 gateway: Then G's block entity, which the chunk saves, holds exit_portal E and no ExactTeleport" TO TL-CASE
     PERFORM CHECK-BE-EXIT
     MOVE "acceptance CC-0200 gateway: Then a gateway stands at E in its bedrock frame (35-7 10.4: bedrock one and two above and below)" TO TL-CASE
     MOVE WS-EX TO WS-SX
     MOVE WS-EY TO WS-SY
     MOVE WS-EZ TO WS-SZ
     PERFORM CHECK-FRAME
     CALL "END-GATEWAY-FIND" USING DIM-STANDARD-END WS-EX WS-EY WS-EZ WS-BACK
     MOVE "acceptance CC-0200 gateway: Then the gateway at E leads back: its exit is G, not exact (knownExit(G, false))" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     MOVE WS-KX TO WS-QX
     MOVE WS-KY TO WS-QY
     MOVE WS-KZ TO WS-QZ
     PERFORM TRIPLE-TEXT
     STRING "1 0 " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-EXPECTED
     MOVE 0 TO WS-QX WS-QY WS-QZ
     MOVE 9 TO WS-I
     IF WS-BACK > 0
         MOVE EG-EXIT-X(WS-BACK) TO WS-QX
         MOVE EG-EXIT-Y(WS-BACK) TO WS-QY
         MOVE EG-EXIT-Z(WS-BACK) TO WS-QZ
         COMPUTE WS-I = EG-HAS-EXIT(WS-BACK) * 10 + EG-EXACT(WS-BACK)
     END-IF
     PERFORM TRIPLE-TEXT
     EVALUATE WS-I
         WHEN 10
             STRING "1 0 " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-OBSERVED
         WHEN OTHER
             STRING "? ? " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-OBSERVED
     END-EVALUATE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0200 gateway: Then G cools down (39 of its 40 ticks left after the tick) and her own cooldown is the 10 of a player" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 3910 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-GATE > 0
         COMPUTE TL-OBSERVED-N = EG-COOLDOWN(WS-GATE) * 100 + ET-COOLDOWN(WS-ROW)
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE EG-COUNT TO WS-ROWS

*>   The way back: the return gateway takes her to one above the tallest block (not bedrock) within 5 of G raised by 2, G's own column left out (findExitPosition).
     CALL "TEST-TICKS" USING WS-FIFTY
     MOVE WS-KY TO WS-Y
     ADD 2 TO WS-Y
     CALL "GX-TALLEST" USING WS-KX WS-Y WS-KZ WS-FIVE WS-FALSE WS-QX WS-QY WS-QZ
     MOVE WS-QX TO WS-R(1)
     COMPUTE WS-R(2) = WS-QY + 1
     MOVE WS-QZ TO WS-R(3)
     MOVE WS-EX TO WS-SX
     MOVE WS-EY TO WS-SY
     MOVE WS-EZ TO WS-SZ
     PERFORM STEP-IN
     MOVE "acceptance CC-0200 gateway: When she steps into the gateway at E Then she is back beside G, one above the tallest block within 5 of it (twice x, y, z)" TO TL-CASE
     PERFORM CHECK-AT-R

*>   The second use of G goes to the stored exit and builds nothing.
     CALL "TEST-TICKS" USING WS-FIFTY
     MOVE WS-KX TO WS-SX
     MOVE WS-KY TO WS-SY
     MOVE WS-KZ TO WS-SZ
     PERFORM STEP-IN
     MOVE "acceptance CC-0200 gateway: When she steps into G a second time Then she is at the same place (the stored exit)" TO TL-CASE
     PERFORM CHECK-AT-A
     MOVE "acceptance CC-0200 gateway: Then no further gateway entity was made by the second use" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE WS-ROWS TO TL-EXPECTED-N
     MOVE EG-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A second gateway of the fight (spawnNewGateway pops the next index), left unused; the world is saved with Alice on the outer island.
     CALL "FIGHT-GATEWAY" USING DIM-STANDARD-END
     MOVE WS-G2(1) TO WS-X
     MOVE WS-G2(2) TO WS-Y
     MOVE WS-G2(3) TO WS-Z
     CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
     MOVE "acceptance CC-0200 gateway: Given a second gateway G2 of the fight stands at the position of the next index and nobody used it" TO TL-CASE
     MOVE WS-GATEWAY TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING WS-FIFTY
     CALL "CORE-SAVE"
     MOVE WS-P TO WS-PODIUM
     CALL "GX-FILE" USING WS-WRITE WS-FILE-STATE WS-REC

*>   The game is quit and started again: a new process opens the saved world.
     MOVE SPACES TO WS-COMMAND
     STRING FUNCTION TRIM(FUNCTION MODULE-PATH) " reload" DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     STOP RUN RETURNING WS-STATUS.

*> The "expect" process: a world of the same seed in its own folder; this file's reading of 4.4 for the gateway of the arguments; the result goes to the expect file.
 EXPECT-RUN.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         ACCEPT WS-ARG FROM ARGUMENT-VALUE
         MOVE WS-ARG(1:10) TO WS-ARG-NUM
         MOVE WS-ARG-NUM TO WS-G(WS-I)
     END-PERFORM
     CALL "PT-OPEN-IN" USING WS-SKIP WS-FOLDER-X
     MOVE 0 TO ND-PLACEHOLDER
     MOVE WS-G(1) TO WS-KX
     MOVE WS-G(2) TO WS-KY
     MOVE WS-G(3) TO WS-KZ
     CALL "GX-EXPECT" USING WS-KX WS-KY WS-KZ WS-KIND-N WS-EX WS-EY WS-EZ WS-AX WS-AY WS-AZ
     MOVE WS-KIND-N TO WS-KIND
     MOVE WS-EX TO WS-E(1)
     MOVE WS-EY TO WS-E(2)
     MOVE WS-EZ TO WS-E(3)
     MOVE WS-AX TO WS-A(1)
     MOVE WS-AY TO WS-A(2)
     MOVE WS-AZ TO WS-A(3)
     MOVE 0 TO WS-R(1) WS-R(2) WS-R(3) WS-G2(1) WS-G2(2) WS-G2(3) WS-PODIUM
     CALL "GX-FILE" USING WS-WRITE WS-FILE-EXPECT WS-REC.

*> The "reload" process.
 RELOADED.
     CALL "GX-FILE" USING WS-READ WS-FILE-STATE WS-REC
     MOVE WS-G(1) TO WS-KX
     MOVE WS-G(2) TO WS-KY
     MOVE WS-G(3) TO WS-KZ
     MOVE WS-E(1) TO WS-EX
     MOVE WS-E(2) TO WS-EY
     MOVE WS-E(3) TO WS-EZ
     MOVE WS-A(1) TO WS-AX
     MOVE WS-A(2) TO WS-AY
     MOVE WS-A(3) TO WS-AZ
     MOVE WS-PODIUM TO WS-P
     MOVE 0 TO ND-PLACEHOLDER
     CALL "GX-SETTINGS" USING CORE-SETTINGS
     CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
     PERFORM FIND-STATES
     MOVE "acceptance CC-0200 gateway: When the game is started again and the saved world is opened (an existing world: created 0, no gateway entity in memory)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-CREATED * 1000 + EG-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE 1 TO PL-MODE(WS-ROW)
     MOVE "acceptance CC-0200 gateway: Given Alice joined where she left, on the outer island (twice x, y, z)" TO TL-CASE
     PERFORM CHECK-AT-A
     CALL "TEST-TICKS" USING WS-TWO
     PERFORM RELOAD-USES
     PERFORM G2-FIRST-USE

*>   Leave to the title screen and open the world again inside this process: the gateway entities in memory are the open world's.
     CALL "TEST-TICKS" USING WS-FIFTY
     CALL "CORE-SAVE"
     CALL "CORE-CONN-CLOSED" USING WS-ALICE
     CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
     MOVE "acceptance CC-0200 gateway: When the world is saved, left and opened again in the same process Then no gateway entity of the world left stays in memory" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-CREATED * 1000 + EG-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE 1 TO PL-MODE(WS-ROW)
     CALL "TEST-TICKS" USING WS-TWO
     PERFORM RELOAD-USES
*>   G2 again: its exit was stored by the first use and saved
     CALL "TEST-TICKS" USING WS-FIFTY
     MOVE WS-G2(1) TO WS-SX
     MOVE WS-G2(2) TO WS-SY
     MOVE WS-G2(3) TO WS-SZ
     PERFORM STEP-IN
     MOVE "acceptance CC-0200 gateway: When she steps into G2 after that reopen Then she is where its first use took her (the exit stored and saved; twice x, y, z)" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     COMPUTE WS-QX = WS-A2X * 2 + 1
     MOVE WS-A2Y TO WS-QY
     COMPUTE WS-QZ = WS-A2Z * 2 + 1
     PERFORM TRIPLE-TEXT
     MOVE WS-COMMAND TO TL-EXPECTED
     PERFORM POSITION-TEXT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> In a reopened world: the return gateway leads back to G, and G to the stored exit.
 RELOAD-USES.
     CALL "TEST-TICKS" USING WS-FIFTY
     MOVE WS-EX TO WS-SX
     MOVE WS-EY TO WS-SY
     MOVE WS-EZ TO WS-SZ
     PERFORM STEP-IN
     MOVE "acceptance CC-0200 gateway: When she steps into the return gateway at E in the reopened world Then she is back beside G (twice x, y, z)" TO TL-CASE
     PERFORM CHECK-AT-R
     MOVE WS-KX TO WS-SX
     MOVE WS-KY TO WS-SY
     MOVE WS-KZ TO WS-SZ
     MOVE "acceptance CC-0200 gateway: Then G's block entity read from the save holds exit_portal E and no ExactTeleport" TO TL-CASE
     PERFORM CHECK-BE-EXIT
     CALL "TEST-TICKS" USING WS-FIFTY
     PERFORM STEP-IN
     MOVE "acceptance CC-0200 gateway: When she steps into G in the reopened world Then she is at the stored exit's place again (twice x, y, z)" TO TL-CASE
     PERFORM CHECK-AT-A
     MOVE "acceptance CC-0200 gateway: Then there is ground when she arrives in the reopened world" TO TL-CASE
     PERFORM CHECK-GROUND.

*> The unused G2 of a reopened world (what a world saved before the gateway was used holds: a gateway block whose entity has no exit).
 G2-FIRST-USE.
     CALL "TEST-TICKS" USING WS-FIFTY
     MOVE WS-G2(1) TO WS-SX
     MOVE WS-G2(2) TO WS-SY
     MOVE WS-G2(3) TO WS-SZ
     COMPUTE WS-LEN = FUNCTION SQRT(WS-SX * WS-SX + WS-SZ * WS-SZ)
     COMPUTE WS-F = WS-SX / WS-LEN * 1024 / 16
     COMPUTE WS-CX = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = WS-SZ / WS-LEN * 1024 / 16
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-F)
     CALL "WORLD-FIND" USING DIM-STANDARD-END WS-CX WS-CZ WS-CROW
     MOVE "acceptance CC-0200 gateway: Given the unused G2 of the reopened world, the chunk 1024 blocks out along its direction not loaded" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-CROW TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM STEP-IN
     MOVE "acceptance CC-0200 gateway: When she steps into G2 Then she is between 700 and 1400 blocks from the middle of the End, not on the entry platform" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     COMPUTE WS-D = PL-X(WS-ROW) * PL-X(WS-ROW) + PL-Z(WS-ROW) * PL-Z(WS-ROW)
     IF WS-D >= 490000 AND WS-D <= 1960000
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-A2X = FUNCTION INTEGER(PL-X(WS-ROW))
     COMPUTE WS-A2Y = FUNCTION INTEGER(PL-Y(WS-ROW))
     COMPUTE WS-A2Z = FUNCTION INTEGER(PL-Z(WS-ROW))
     MOVE WS-AX TO WS-QX
     MOVE WS-AY TO WS-QY
     MOVE WS-AZ TO WS-QZ
     MOVE WS-A2X TO WS-AX
     MOVE WS-A2Y TO WS-AY
     MOVE WS-A2Z TO WS-AZ
     MOVE "acceptance CC-0200 gateway: Then there is ground under her where G2 took her" TO TL-CASE
     PERFORM CHECK-GROUND
     MOVE WS-QX TO WS-AX
     MOVE WS-QY TO WS-AY
     MOVE WS-QZ TO WS-AZ
     CALL "END-GATEWAY-FIND" USING DIM-STANDARD-END WS-SX WS-SY WS-SZ WS-GATE
     MOVE 0 TO WS-E2X WS-E2Y WS-E2Z WS-I
     IF WS-GATE > 0
         MOVE EG-EXIT-X(WS-GATE) TO WS-E2X
         MOVE EG-EXIT-Y(WS-GATE) TO WS-E2Y
         MOVE EG-EXIT-Z(WS-GATE) TO WS-E2Z
         COMPUTE WS-I = EG-HAS-EXIT(WS-GATE) * 10 + EG-EXACT(WS-GATE)
     END-IF
     MOVE "acceptance CC-0200 gateway: Then G2 stores an exit, not exact, that lies within 40 blocks of the line from the middle of the End through G2" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 101 TO TL-EXPECTED-N
     COMPUTE WS-F = FUNCTION ABS(WS-E2X * WS-SZ - WS-E2Z * WS-SX) / WS-LEN
     MOVE WS-I TO TL-OBSERVED-N
     MULTIPLY 10 BY TL-OBSERVED-N
     IF WS-F <= 40
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0200 gateway: Then a gateway stands at G2's exit in its bedrock frame" TO TL-CASE
     MOVE WS-E2X TO WS-SX
     MOVE WS-E2Y TO WS-SY
     MOVE WS-E2Z TO WS-SZ
     PERFORM CHECK-FRAME
     CALL "TEST-TICKS" USING WS-FIFTY
     PERFORM STEP-IN
     MOVE WS-G2(2) TO WS-Y
     ADD 2 TO WS-Y
     MOVE WS-G2(1) TO WS-X
     MOVE WS-G2(3) TO WS-Z
     CALL "GX-TALLEST" USING WS-X WS-Y WS-Z WS-FIVE WS-FALSE WS-QX WS-QY WS-QZ
     MOVE "acceptance CC-0200 gateway: When she steps into the gateway at G2's exit Then she is back beside G2, one above the tallest block within 5 of it (twice x, y, z)" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     COMPUTE WS-QX = WS-QX * 2 + 1
     ADD 1 TO WS-QY
     COMPUTE WS-QZ = WS-QZ * 2 + 1
     PERFORM TRIPLE-TEXT
     MOVE WS-COMMAND TO TL-EXPECTED
     PERFORM POSITION-TEXT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 FIND-STATES.
     MOVE "bedrock" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-BEDROCK
     MOVE "end_portal" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-PORTAL
     MOVE "end_gateway" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-GATEWAY.

*> The gateway position of index WS-N (21 section 6.4.5) in WS-QX, WS-QY, WS-QZ.
 GATEWAY-AT.
     COMPUTE WS-ANGLE = 2 * (0 - FUNCTION PI + 0.15707963 * WS-N)
     COMPUTE WS-QX = FUNCTION INTEGER(96 * FUNCTION COS(WS-ANGLE))
     MOVE 75 TO WS-QY
     COMPUTE WS-QZ = FUNCTION INTEGER(96 * FUNCTION SIN(WS-ANGLE)).

*> Alice's feet at the bottom centre of the cell (WS-SX, WS-SY, WS-SZ), then one tick.
 STEP-IN.
     COMPUTE PL-X(WS-ROW) = WS-SX + 0.5
     MOVE WS-SY TO PL-Y(WS-ROW)
     COMPUTE PL-Z(WS-ROW) = WS-SZ + 0.5
     CALL "TEST-TICKS" USING WS-ONE.

*> WS-QX, WS-QY, WS-QZ as text in WS-COMMAND.
 TRIPLE-TEXT.
     MOVE SPACES TO WS-COMMAND
     MOVE WS-QX TO WS-ED
     MOVE FUNCTION TRIM(WS-ED) TO WS-COMMAND
     MOVE WS-QY TO WS-ED
     STRING FUNCTION TRIM(WS-COMMAND) " " FUNCTION TRIM(WS-ED) DELIMITED BY SIZE INTO WS-COMMAND
     MOVE WS-QZ TO WS-ED
     STRING FUNCTION TRIM(WS-COMMAND) " " FUNCTION TRIM(WS-ED) DELIMITED BY SIZE INTO WS-COMMAND.

*> Alice's position as twice x, y, twice z in TL-OBSERVED.
 POSITION-TEXT.
     COMPUTE WS-QX ROUNDED = PL-X(WS-ROW) * 2
     COMPUTE WS-QY ROUNDED = PL-Y(WS-ROW)
     COMPUTE WS-QZ ROUNDED = PL-Z(WS-ROW) * 2
     PERFORM TRIPLE-TEXT
     MOVE WS-COMMAND TO TL-OBSERVED.

 CHECK-AT-A.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     COMPUTE WS-QX = WS-AX * 2 + 1
     MOVE WS-AY TO WS-QY
     COMPUTE WS-QZ = WS-AZ * 2 + 1
     PERFORM TRIPLE-TEXT
     MOVE WS-COMMAND TO TL-EXPECTED
     PERFORM POSITION-TEXT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 CHECK-AT-R.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     COMPUTE WS-QX = WS-R(1) * 2 + 1
     MOVE WS-R(2) TO WS-QY
     COMPUTE WS-QZ = WS-R(3) * 2 + 1
     PERFORM TRIPLE-TEXT
     MOVE WS-COMMAND TO TL-EXPECTED
     PERFORM POSITION-TEXT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The cell (WS-AX, WS-AY, WS-AZ): its chunk is loaded, the block under it is a full cube, it and the cell above are free.
 CHECK-GROUND.
     MOVE "N" TO TL-MODE
     MOVE 1100 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     COMPUTE WS-CX = FUNCTION INTEGER(WS-AX / 16)
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-AZ / 16)
     CALL "WORLD-FIND" USING DIM-STANDARD-END WS-CX WS-CZ WS-CROW
     IF WS-CROW > 0
         ADD 1000 TO TL-OBSERVED-N
         MOVE WS-AX TO WS-X
         MOVE WS-AZ TO WS-Z
         COMPUTE WS-Y = WS-AY - 1
         CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
         MOVE 0 TO WS-SHAPE
         IF WS-STATE NOT = 0
             CALL "BSH-COLL-ID" USING WS-STATE WS-SHAPE
         END-IF
         IF WS-SHAPE = 1
             ADD 100 TO TL-OBSERVED-N
         END-IF
         MOVE WS-AY TO WS-Y
         CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
         IF WS-STATE NOT = 0
             ADD 10 TO TL-OBSERVED-N
         END-IF
         ADD 1 TO WS-Y
         CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
         IF WS-STATE NOT = 0
             ADD 1 TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The block entity at (WS-SX, WS-SY, WS-SZ): type 22 with exit_portal E (WS-EX, WS-EY, WS-EZ) and ExactTeleport false (BESTATE.cpy: XI 2 set, 3 to 5 the position, 6 exact).
 CHECK-BE-EXIT.
     CALL "BE-FIND" USING DIM-STANDARD-END WS-SX WS-SY WS-SZ WS-INDEX
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     MOVE WS-EX TO WS-QX
     MOVE WS-EY TO WS-QY
     MOVE WS-EZ TO WS-QZ
     PERFORM TRIPLE-TEXT
     STRING "22 1 0 " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-EXPECTED
     MOVE "no block entity" TO TL-OBSERVED
     IF WS-INDEX > 0
         MOVE BE-XI(WS-INDEX, 3) TO WS-QX
         MOVE BE-XI(WS-INDEX, 4) TO WS-QY
         MOVE BE-XI(WS-INDEX, 5) TO WS-QZ
         PERFORM TRIPLE-TEXT
         COMPUTE WS-COUNT = BE-TYPE(WS-INDEX) * 100 + BE-XI(WS-INDEX, 2) * 10 + BE-XI(WS-INDEX, 6)
         EVALUATE WS-COUNT
             WHEN 2210
                 STRING "22 1 0 " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-OBSERVED
             WHEN OTHER
                 MOVE WS-COUNT TO WS-ED
                 STRING "type, set, exact " FUNCTION TRIM(WS-ED) " " FUNCTION TRIM(WS-COMMAND) DELIMITED BY SIZE INTO TL-OBSERVED
         END-EVALUATE
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> A gateway at (WS-SX, WS-SY, WS-SZ) with bedrock one and two above and below it.
 CHECK-FRAME.
     MOVE "N" TO TL-MODE
     MOVE 14 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-SX WS-SY WS-SZ WS-STATE
     IF WS-STATE = WS-GATEWAY
         ADD 10 TO TL-OBSERVED-N
     END-IF
     PERFORM VARYING WS-I FROM -2 BY 1 UNTIL WS-I > 2
         IF WS-I NOT = 0
             COMPUTE WS-Y = WS-SY + WS-I
             CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-SX WS-Y WS-SZ WS-STATE
             IF WS-STATE = WS-BEDROCK
                 ADD 1 TO TL-OBSERVED-N
             END-IF
         END-IF
     END-PERFORM
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM ACC-CC0200-GATEWAY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. GX-SETTINGS.
*> USING CORE-SETTINGS out: the settings PT-OPEN-IN opens its world with (PORTALTEST.cpy), for opening the saved folder again.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ENV                 PIC X(1024).
 LINKAGE SECTION.
 COPY COREAPI.
 PROCEDURE DIVISION USING CORE-SETTINGS.
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-ENV
     END-IF
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE "standard" TO CS-WORLD-TYPE
     MOVE WS-ENV TO CS-GENERATED-DIR
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE 0 TO CS-HOSTILE-MOBS CS-WEATHER-CHANGES
     MOVE 1 TO CS-EXTRA-DIMENSIONS
     MOVE "1" TO CS-SEED-TEXT
     GOBACK.
 END PROGRAM GX-SETTINGS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. GX-FILE.
*> USING operation (1 write, 2 read), file (1 the expect file, 2 the state file), record (PIC X(240)): one line of a file under build/.
 ENVIRONMENT DIVISION.
 INPUT-OUTPUT SECTION.
 FILE-CONTROL.
     SELECT EXPECT-FILE ASSIGN TO "build/core-test-gateway.expect" ORGANIZATION LINE SEQUENTIAL FILE STATUS WS-FS.
     SELECT STATE-FILE ASSIGN TO "build/core-test-gateway.state" ORGANIZATION LINE SEQUENTIAL FILE STATUS WS-FS.
 DATA DIVISION.
 FILE SECTION.
 FD EXPECT-FILE.
 01 EXPECT-LINE            PIC X(240).
 FD STATE-FILE.
 01 STATE-LINE             PIC X(240).
 WORKING-STORAGE SECTION.
 01 WS-FS                  PIC XX.
 LINKAGE SECTION.
 01 L-OP                   BINARY-LONG.
 01 L-FILE                 BINARY-LONG.
 01 L-REC                  PIC X(240).
 PROCEDURE DIVISION USING L-OP L-FILE L-REC.
     EVALUATE TRUE
         WHEN L-OP = 1 AND L-FILE = 1
             OPEN OUTPUT EXPECT-FILE
             WRITE EXPECT-LINE FROM L-REC
             CLOSE EXPECT-FILE
         WHEN L-OP = 1
             OPEN OUTPUT STATE-FILE
             WRITE STATE-LINE FROM L-REC
             CLOSE STATE-FILE
         WHEN L-FILE = 1
             MOVE SPACES TO L-REC
             OPEN INPUT EXPECT-FILE
             READ EXPECT-FILE INTO L-REC
             CLOSE EXPECT-FILE
         WHEN OTHER
             MOVE SPACES TO L-REC
             OPEN INPUT STATE-FILE
             READ STATE-FILE INTO L-REC
             CLOSE STATE-FILE
     END-EVALUATE
     GOBACK.
 END PROGRAM GX-FILE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. GX-FULL.
*> USING x, y, z, flag out: 1 when the block there has the full cube as its collision shape.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 01 WS-DIM                 BINARY-LONG VALUE DIM-STANDARD-END.
 01 WS-STATE               BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z L-FLAG.
     MOVE 0 TO L-FLAG
     CALL "WORLD-GET-BLOCK" USING WS-DIM L-X L-Y L-Z WS-STATE
     IF WS-STATE NOT = 0
         CALL "BSH-COLL-ID" USING WS-STATE WS-SHAPE
         IF WS-SHAPE = 1
             MOVE 1 TO L-FLAG
         END-IF
     END-IF
     GOBACK.
 END PROGRAM GX-FULL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. GX-TALLEST.
*> USING x, y, z, radius, flag, x out, y out, z out: findTallestBlock of 31-5 section 4.4 in the End: the columns dx (outer) and dz (inner) of -radius to radius, the column (0, 0)
*> left out when the flag is 0; each column from the top down while y is above the best so far (the lowest y, 0, when there is none); the first full cube is taken, unless
*> the flag is 0 and it is bedrock (then the scan goes on down); nothing taken: the input position.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 01 WS-DIM                 BINARY-LONG VALUE DIM-STANDARD-END.
 01 WS-KEY                 PIC X(48) VALUE "bedrock".
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-BEDROCK             BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-FLOOR               BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FULL                BINARY-LONG.
 01 WS-LOW                 BINARY-LONG.
 01 WS-HIGH                BINARY-LONG.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-RADIUS               BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 01 L-OX                   BINARY-LONG.
 01 L-OY                   BINARY-LONG.
 01 L-OZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z L-RADIUS L-FLAG L-OX L-OY L-OZ.
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-BEDROCK
     MOVE L-X TO L-OX
     MOVE L-Y TO L-OY
     MOVE L-Z TO L-OZ
     MOVE 0 TO WS-FLOOR
     COMPUTE WS-LOW = 0 - L-RADIUS
     MOVE L-RADIUS TO WS-HIGH
     PERFORM VARYING WS-DX FROM WS-LOW BY 1 UNTIL WS-DX > WS-HIGH
         PERFORM VARYING WS-DZ FROM WS-LOW BY 1 UNTIL WS-DZ > WS-HIGH
             IF L-FLAG = 1 OR WS-DX NOT = 0 OR WS-DZ NOT = 0
                 COMPUTE WS-X = L-X + WS-DX
                 COMPUTE WS-Z = L-Z + WS-DZ
                 PERFORM VARYING WS-Y FROM 255 BY -1 UNTIL WS-Y <= WS-FLOOR
                     CALL "GX-FULL" USING WS-X WS-Y WS-Z WS-FULL
                     IF WS-FULL = 1
                         CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
                         IF L-FLAG = 1 OR WS-STATE NOT = WS-BEDROCK
                             MOVE WS-X TO L-OX
                             MOVE WS-Y TO L-OY
                             MOVE WS-Z TO L-OZ
                             MOVE WS-Y TO WS-FLOOR
                         END-IF
                     END-IF
                 END-PERFORM
             END-IF
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM GX-TALLEST.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. GX-EMPTY.
*> USING chunk x, chunk z, flag out: 1 when every cell of that chunk of the End is air (no filled section).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 01 WS-DIM                 BINARY-LONG VALUE DIM-STANDARD-END.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 LINKAGE SECTION.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-CX L-CZ L-FLAG.
     MOVE 1 TO L-FLAG
     PERFORM VARYING WS-Y FROM 0 BY 1 UNTIL WS-Y > 255 OR L-FLAG = 0
         PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 15
             PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
                 COMPUTE WS-BX = L-CX * 16 + WS-X
                 COMPUTE WS-BZ = L-CZ * 16 + WS-Z
                 CALL "WORLD-GET-BLOCK" USING WS-DIM WS-BX WS-Y WS-BZ WS-STATE
                 IF WS-STATE NOT = 0
                     MOVE 0 TO L-FLAG
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM GX-EMPTY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. GX-EXPECT.
*> USING gateway x, y, z, kind out (1 a spawn was found in the chunk, 2 none: the island case), exit x, y, z out, arrival cell x, y, z out: 31-5 section 4.4 read on its own.
*> The tentative vector: the unit vector of (x, 0, z) times 1024; back by 16 while the chunk there is not empty (at most 16 steps), then forward by 16 while it is empty (at
*> most 16 steps). The spawn of that chunk: the end_stone cell from y 30 up with two cells that are not full cubes above it whose centre is nearest to (0, 0, 0), the first
*> of equals in the order x fastest, then y, then z (35-7 section 2.1). The exit: the tallest block within 16 of the spawn (any full cube, the middle column too), raised by
*> 10. The arrival: the tallest full cube that is not bedrock within 5 of the exit raised by 2, the middle column left out, raised by 1 (the gateway that will stand at the exit
*> is bedrock, air and the gateway block, none of which the scan takes). The island case is not worked out here: kind 2 and zeros.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 01 WS-DIM                 BINARY-LONG VALUE DIM-STANDARD-END.
 01 WS-KEY                 PIC X(48) VALUE "end_stone".
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-STONE               BINARY-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-UX                  FLOAT-LONG.
 01 WS-UZ                  FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-EMPTY               BINARY-LONG.
 01 WS-STEPS               BINARY-LONG.
 01 WS-GO                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Y2                  BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FULL1               BINARY-LONG.
 01 WS-FULL2               BINARY-LONG.
 01 WS-D                   BINARY-DOUBLE.
 01 WS-BEST                BINARY-DOUBLE.
 01 WS-SX                  BINARY-LONG.
 01 WS-SY                  BINARY-LONG.
 01 WS-SZ                  BINARY-LONG.
 01 WS-TX                  BINARY-LONG.
 01 WS-TY                  BINARY-LONG.
 01 WS-TZ                  BINARY-LONG.
 01 WS-SIXTEEN             BINARY-LONG VALUE 16.
 01 WS-FIVE                BINARY-LONG VALUE 5.
 01 WS-TRUE                BINARY-LONG VALUE 1.
 01 WS-FALSE               BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-GX                   BINARY-LONG.
 01 L-GY                   BINARY-LONG.
 01 L-GZ                   BINARY-LONG.
 01 L-KIND                 BINARY-LONG.
 01 L-EX                   BINARY-LONG.
 01 L-EY                   BINARY-LONG.
 01 L-EZ                   BINARY-LONG.
 01 L-AX                   BINARY-LONG.
 01 L-AY                   BINARY-LONG.
 01 L-AZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-GX L-GY L-GZ L-KIND L-EX L-EY L-EZ L-AX L-AY L-AZ.
     MOVE 0 TO L-KIND L-EX L-EY L-EZ L-AX L-AY L-AZ
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-STONE
     COMPUTE WS-LEN = FUNCTION SQRT(L-GX * L-GX + L-GZ * L-GZ)
     COMPUTE WS-UX = L-GX / WS-LEN
     COMPUTE WS-UZ = L-GZ / WS-LEN
     COMPUTE WS-VX = WS-UX * 1024
     COMPUTE WS-VZ = WS-UZ * 1024
*>   back while the chunk is not empty
     MOVE 0 TO WS-STEPS
     MOVE 1 TO WS-GO
     PERFORM UNTIL WS-GO = 0
         PERFORM CHUNK-OF-V
         CALL "GX-EMPTY" USING WS-CX WS-CZ WS-EMPTY
         IF WS-EMPTY = 0 AND WS-STEPS < 16
             ADD 1 TO WS-STEPS
             COMPUTE WS-VX = WS-VX - WS-UX * 16
             COMPUTE WS-VZ = WS-VZ - WS-UZ * 16
         ELSE
             MOVE 0 TO WS-GO
         END-IF
     END-PERFORM
*>   forward while it is empty
     MOVE 0 TO WS-STEPS
     MOVE 1 TO WS-GO
     PERFORM UNTIL WS-GO = 0
         PERFORM CHUNK-OF-V
         CALL "GX-EMPTY" USING WS-CX WS-CZ WS-EMPTY
         IF WS-EMPTY = 1 AND WS-STEPS < 16
             ADD 1 TO WS-STEPS
             COMPUTE WS-VX = WS-VX + WS-UX * 16
             COMPUTE WS-VZ = WS-VZ + WS-UZ * 16
         ELSE
             MOVE 0 TO WS-GO
         END-IF
     END-PERFORM
     PERFORM CHUNK-OF-V
*>   the spawn of the chunk
     MOVE -1 TO WS-BEST
     PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 15
         PERFORM VARYING WS-Y FROM 30 BY 1 UNTIL WS-Y > 255
             PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
                 COMPUTE WS-BX = WS-CX * 16 + WS-X
                 COMPUTE WS-BZ = WS-CZ * 16 + WS-Z
                 CALL "WORLD-GET-BLOCK" USING WS-DIM WS-BX WS-Y WS-BZ WS-STATE
                 IF WS-STATE = WS-STONE
                     COMPUTE WS-Y1 = WS-Y + 1
                     COMPUTE WS-Y2 = WS-Y + 2
                     CALL "GX-FULL" USING WS-BX WS-Y1 WS-BZ WS-FULL1
                     CALL "GX-FULL" USING WS-BX WS-Y2 WS-BZ WS-FULL2
                     IF WS-FULL1 = 0 AND WS-FULL2 = 0
*>                       four times the squared distance of the cell's centre to the origin
                         COMPUTE WS-D = (2 * WS-BX + 1) * (2 * WS-BX + 1) + (2 * WS-Y + 1) * (2 * WS-Y + 1) + (2 * WS-BZ + 1) * (2 * WS-BZ + 1)
                         IF WS-BEST < 0 OR WS-D < WS-BEST
                             MOVE WS-D TO WS-BEST
                             MOVE WS-BX TO WS-SX
                             MOVE WS-Y TO WS-SY
                             MOVE WS-BZ TO WS-SZ
                         END-IF
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     IF WS-BEST < 0
         MOVE 2 TO L-KIND
         GOBACK
     END-IF
     MOVE 1 TO L-KIND
     CALL "GX-TALLEST" USING WS-SX WS-SY WS-SZ WS-SIXTEEN WS-TRUE WS-TX WS-TY WS-TZ
     MOVE WS-TX TO L-EX
     COMPUTE L-EY = WS-TY + 10
     MOVE WS-TZ TO L-EZ
     COMPUTE WS-Y = L-EY + 2
     CALL "GX-TALLEST" USING L-EX WS-Y L-EZ WS-FIVE WS-FALSE L-AX L-AY L-AZ
     ADD 1 TO L-AY
     GOBACK.

 CHUNK-OF-V.
     COMPUTE WS-F = WS-VX / 16
     COMPUTE WS-CX = FUNCTION INTEGER(WS-F)
     COMPUTE WS-F = WS-VZ / 16
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-F).
 END PROGRAM GX-EXPECT.

 COPY CORETEST.
 COPY PORTALTEST.
