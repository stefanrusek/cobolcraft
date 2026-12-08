*> Acceptance test of CC-0180 (docs/protocol/45-entity-nbt-9 section 3.1 and 3.3, 38 section 9.1 item 6, 21 section 6.4.5, 35-7 section 10.3, 39 section 7.3 to 7.5): the open exit portal
*> of the End survives leaving the world and opening it again. Two players travel to the End of a standard world, the fight scans its state (inactive podium, a dragon), the dragon dies
*> (health 0, the 200 ticks of its death), the exit portal is open; Alice sees the credits and comes back, Bob stands in the portal with the credits showing; the world is saved.
*> The program then runs itself again (argument "reload" and the podium's y): a new process, as after the game was quit, opens the saved folder: the fight state is read back (killed,
*> previously killed, the portal location, 19 gateways, needs_state_scanning false), Bob (seenCredits saved, wonGame not) is taken to the overworld by the portal he stands in, the portal
*> blocks are still there after the first fight ticks, no dragon and no boss bar came back, and Alice, stepping in, reaches the overworld without the credits. The same again after a
*> save and a reopen inside that process (leave to the title screen, open the world again). Last, a world saved in the broken state by the earlier version (portal closed again, the state
*> saying killed with the scan pending): the fight makes a dragon, and killing her opens the portal. Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0180-END-RELOAD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY NETHERDIM.
 COPY ENDTRAVEL.
 COPY ENDFIGHT.
 COPY DRAGSTATE.
 COPY FIGHTRT.
 01 WS-ARGS                BINARY-LONG.
 01 WS-ARG                 PIC X(32).
 01 WS-COMMAND             PIC X(1200).
 01 WS-STATUS              BINARY-LONG.
 01 WS-SKIP                BINARY-LONG.
 01 WS-FOLDER              PIC X(64) VALUE "build/core-test-endsave".
 01 WS-FOLDER-Z            PIC X(64) VALUE Z"build/core-test-endsave".
 01 WS-CREATED             BINARY-LONG.
 01 WS-NAME-A              PIC X(16) VALUE "Alice".
 01 WS-LENGTH-A            BINARY-LONG VALUE 5.
 01 WS-NAME-B              PIC X(16) VALUE "Bob".
 01 WS-LENGTH-B            BINARY-LONG VALUE 3.
 01 WS-ALICE               BINARY-LONG.
 01 WS-BOB                 BINARY-LONG.
 01 WS-ROW-A               BINARY-LONG.
 01 WS-ROW-B               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-STATE               BINARY-LONG.
 01 WS-BEDROCK             BINARY-LONG.
 01 WS-PORTAL              BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-P-TEXT              PIC 9(4).
 01 WS-TOP                 BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-DRAGONS             BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-TWELVE              BINARY-LONG VALUE 12.
 01 WS-FORTY               BINARY-LONG VALUE 40.
 01 WS-DEATH               BINARY-LONG VALUE 205.
 01 WS-GET                 BINARY-LONG VALUE 3.
 01 WS-SET                 BINARY-LONG VALUE 4.
 01 WS-IDS                 PIC X(1024).
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     ACCEPT WS-ARGS FROM ARGUMENT-NUMBER
     IF WS-ARGS > 0
         PERFORM RELOADED
         STOP RUN
     END-IF
     CALL "PT-OPEN-IN" USING WS-SKIP WS-FOLDER
     IF WS-SKIP = 1
         MOVE "acceptance CC-0180 end reload: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
*>   the real End generator (the portal tests keep the placeholder island)
     MOVE 0 TO ND-PLACEHOLDER
     PERFORM FIND-STATES
     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
     CALL "TEST-JOIN" USING WS-NAME-B WS-LENGTH-B WS-BOB
     MOVE CN-PLAYER(WS-BOB) TO WS-ROW-B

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

*>   Both travel through an end portal block of the overworld and stand on the central island.
     MOVE 10 TO WS-X MOVE 100 TO WS-Y MOVE 10 TO WS-Z
     CALL "WORLD-SET-BLOCK" USING DIM-STANDARD-OVERWORLD WS-X WS-Y WS-Z WS-PORTAL
     MOVE 10.5 TO PL-X(WS-ROW-A) PL-X(WS-ROW-B)
     MOVE 100.0 TO PL-Y(WS-ROW-A) PL-Y(WS-ROW-B)
     MOVE 10.5 TO PL-Z(WS-ROW-A) PL-Z(WS-ROW-B)
     CALL "TEST-TICKS" USING WS-TWO
     MOVE "acceptance CC-0180 end reload: Given Alice and Bob travelled to the End of a standard world (row 5 each)" TO TL-CASE
     MOVE 55 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-DIM(WS-ROW-A) * 10 + PL-DIM(WS-ROW-B)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM PLACE-ALICE
     MOVE 20.5 TO PL-X(WS-ROW-B)
     COMPUTE PL-Y(WS-ROW-B) = WS-P + 2
     MOVE 2.5 TO PL-Z(WS-ROW-B)
     CALL "CHUNKS-FOLLOW" USING WS-BOB
     CALL "TEST-TICKS" USING WS-FORTY
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     MOVE 1 TO WS-X MOVE WS-P TO WS-Y MOVE 0 TO WS-Z
     CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
     MOVE "acceptance CC-0180 end reload: Given the fight scanned its state: the portal location (0, P, 0) is stored, the portal is closed, not killed" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 1000000 + WS-P
     COMPUTE TL-OBSERVED-N = 1000000 * EF-HAS-PORTAL + EF-PORTAL(2) + EF-PORTAL(1) * 7 + EF-PORTAL(3) * 13 + WS-STATE * 17 + EF-KILLED * 19
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "ES-DRAGONS" USING WS-DRAGONS
     MOVE "acceptance CC-0180 end reload: Given the fight made its dragon (one ender dragon in the world)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-DRAGONS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The dragon dies: health 0, then the 200 ticks of its death (21 section 6.4.4).
     MOVE 0 TO DG-HP
     CALL "TEST-TICKS" USING WS-DEATH
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     CALL "ES-DRAGONS" USING WS-DRAGONS
     MOVE "acceptance CC-0180 end reload: Given the dragon was killed (killed 1, previously killed 1, 19 gateways left, no dragon)" TO TL-CASE
     MOVE 11190 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EF-KILLED * 10000 + EF-PREVIOUS * 1000 + EF-GATEWAY-COUNT * 10 + WS-DRAGONS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "ES-PORTAL-COUNT" USING WS-P WS-COUNT
     MOVE "acceptance CC-0180 end reload: Given the exit portal is open (35-7 10.3: the 21 inner cells of the portal layer less the pillar are end_portal)" TO TL-CASE
     MOVE 20 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Alice uses the portal: the credits, PERFORM_RESPAWN, the overworld; then she is back in the End.
     MOVE 1.5 TO PL-X(WS-ROW-A)
     MOVE WS-P TO PL-Y(WS-ROW-A)
     MOVE 0.5 TO PL-Z(WS-ROW-A)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE 0 TO WS-A
     CALL "TEST-CLIENT-COMMAND" USING WS-ALICE WS-A
     CALL "TEST-TICKS" USING WS-ONE
     MOVE "acceptance CC-0180 end reload: Given the open portal worked: Alice saw the credits and is in the overworld (row 3, seenCredits 1, wonGame 0)" TO TL-CASE
     MOVE 310 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-DIM(WS-ROW-A) * 100 + ET-SEEN(WS-ROW-A) * 10 + ET-WON(WS-ROW-A)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM RETURN-ALICE
     CALL "TEST-TICKS" USING WS-TWELVE
*>   Bob steps into the exit portal: the credits show (wonGame), and he is still there when the world is saved.
     MOVE -1.5 TO PL-X(WS-ROW-B)
     MOVE WS-P TO PL-Y(WS-ROW-B)
     MOVE 0.5 TO PL-Z(WS-ROW-B)
     CALL "TEST-TICKS" USING WS-TWO
     MOVE "acceptance CC-0180 end reload: Given Alice is back in the End (row 5) and Bob stands in the exit portal with the credits showing (row 5, wonGame 1)" TO TL-CASE
     MOVE 551 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-DIM(WS-ROW-A) * 100 + PL-DIM(WS-ROW-B) * 10 + ET-WON(WS-ROW-B)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-SAVE"

*>   The game is quit and started again: a new process opens the saved world.
     MOVE WS-P TO WS-P-TEXT
     MOVE SPACES TO WS-COMMAND
     STRING FUNCTION TRIM(FUNCTION MODULE-PATH) " reload " WS-P-TEXT DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     STOP RUN RETURNING WS-STATUS.

 RELOADED.
     ACCEPT WS-ARG FROM ARGUMENT-VALUE
     ACCEPT WS-ARG FROM ARGUMENT-VALUE
     MOVE WS-ARG(1:4) TO WS-P-TEXT
     MOVE WS-P-TEXT TO WS-P
     MOVE 0 TO ND-PLACEHOLDER
     CALL "PT-SETTINGS" USING WS-SKIP CORE-SETTINGS
     CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
     PERFORM FIND-STATES
     MOVE "acceptance CC-0180 end reload: When the game is started again and the saved world is opened (an existing world: created 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-CREATED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     MOVE "acceptance CC-0180 end reload: Then the fight state read back says killed 1, previously killed 1, 19 gateways and the portal at (0, P, 0)" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 112900000 + WS-P
     COMPUTE TL-OBSERVED-N = EF-KILLED * 100000000 + EF-PREVIOUS * 10000000 + EF-HAS-PORTAL * 1000000 + EF-GATEWAY-COUNT * 100000
         + EF-PORTAL(2) + EF-PORTAL(1) * 7 + EF-PORTAL(3) * 13
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0180 end reload: Then the state scan is not pending (45-9 3.3: needs_state_scanning was cleared by the first scan and saved)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE EF-SCAN TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
     CALL "TEST-JOIN" USING WS-NAME-B WS-LENGTH-B WS-BOB
     MOVE CN-PLAYER(WS-BOB) TO WS-ROW-B
     MOVE "acceptance CC-0180 end reload: When Alice and Bob join again Then both are in the End (row 5 each)" TO TL-CASE
     MOVE 55 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-DIM(WS-ROW-A) * 10 + PL-DIM(WS-ROW-B)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-DRAIN-IDS" USING WS-BOB WS-IDS
     CALL "TEST-TICKS" USING WS-TWO
     CALL "TEST-COUNT-WIN-GAME" USING WS-BOB WS-COUNT
     MOVE "acceptance CC-0180 end reload: Then Bob, who stood in the portal with the credits showing, is taken to the overworld (row 3) with no Game Event 4" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-DIM(WS-ROW-B) * 10 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING WS-FORTY
     PERFORM CHECK-OPEN
     MOVE 1.5 TO PL-X(WS-ROW-A)
     MOVE WS-P TO PL-Y(WS-ROW-A)
     MOVE 0.5 TO PL-Z(WS-ROW-A)
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     CALL "TEST-TICKS" USING WS-ONE
     CALL "TEST-COUNT-WIN-GAME" USING WS-ALICE WS-COUNT
     MOVE "acceptance CC-0180 end reload: When Alice steps into the exit portal Then she is in the overworld (row 3) in that tick with no Game Event 4" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-DIM(WS-ROW-A) * 10 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The world is left and opened again inside this process (the title screen, then the world again).
     PERFORM RETURN-ALICE
     CALL "TEST-TICKS" USING WS-TWO
     CALL "CORE-SAVE"
     CALL "CORE-CONN-CLOSED" USING WS-ALICE
     CALL "CORE-CONN-CLOSED" USING WS-BOB
     CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
     MOVE "acceptance CC-0180 end reload: When the world is saved, left and opened again in the same run Then Alice joins in the End (row 5)" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW-A) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING WS-FORTY
     PERFORM CHECK-OPEN
     MOVE 1.5 TO PL-X(WS-ROW-A)
     MOVE WS-P TO PL-Y(WS-ROW-A)
     MOVE 0.5 TO PL-Z(WS-ROW-A)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE "acceptance CC-0180 end reload: When Alice steps into the exit portal after that second reopen Then she is in the overworld (row 3)" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW-A) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A world saved in the broken state (the note of CC-0180): the exit portal closed again by the scan of an earlier version, the saved state still saying killed, previously
*>   killed and scan pending (that version never cleared the flag). 45-9 3.3: no active portal means not killed before, so not killed: the fight makes a dragon, and her death opens the portal.
     PERFORM RETURN-ALICE
     CALL "TEST-TICKS" USING WS-TWO
     MOVE DIM-STANDARD-END TO WS-A
     MOVE 0 TO WS-STATUS
     CALL "FIGHT-PORTAL" USING WS-A WS-STATUS
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     MOVE 1 TO EF-SCAN
*>   That version never wrote a dragon_uuid (CC-0224), so the faked save holds none.
     MOVE 0 TO EF-HAS-UUID
     CALL "END-FIGHT-IO" USING WS-SET END-FIGHT
     CALL "ES-PORTAL-COUNT" USING WS-P WS-COUNT
     MOVE "acceptance CC-0180 end reload: Given a world saved by the earlier version in the broken state (portal closed, killed 1, previously killed 1, scan pending)" TO TL-CASE
     MOVE 1110 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EF-KILLED * 1000 + EF-PREVIOUS * 100 + EF-SCAN * 10 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-SAVE"
     CALL "CORE-CONN-CLOSED" USING WS-ALICE
     CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
     CALL "TEST-TICKS" USING WS-FORTY
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     CALL "ES-DRAGONS" USING WS-DRAGONS
     MOVE "acceptance CC-0180 end reload: When that world is opened and Alice joins in the End Then the fight is not killed and has made one dragon (scan done)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EF-KILLED * 1000 + EF-PREVIOUS * 100 + EF-SCAN * 10 + WS-DRAGONS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO DG-HP
     CALL "TEST-TICKS" USING WS-DEATH
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     CALL "ES-PORTAL-COUNT" USING WS-P WS-COUNT
     MOVE "acceptance CC-0180 end reload: When that dragon is killed Then the exit portal is open again (20 end_portal blocks, killed 1)" TO TL-CASE
     MOVE 120 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EF-KILLED * 100 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> After the first fight ticks of a reopened world with a player on the central island: the portal is still open, no dragon, no boss bar, the fight still killed.
 CHECK-OPEN.
     CALL "ES-PORTAL-COUNT" USING WS-P WS-COUNT
     MOVE "acceptance CC-0180 end reload: Then 40 ticks later the exit portal is still open (20 end_portal blocks in the portal layer)" TO TL-CASE
     MOVE 20 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-X MOVE WS-P TO WS-Y MOVE 0 TO WS-Z
     CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
     MOVE "acceptance CC-0180 end reload: Then the pillar stands in its middle (bedrock at (0, P, 0))" TO TL-CASE
     MOVE WS-BEDROCK TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     CALL "ES-DRAGONS" USING WS-DRAGONS
     MOVE "acceptance CC-0180 end reload: Then no dragon came back (killed 1, previously killed 1, no ender dragon, no boss bar, scan not pending)" TO TL-CASE
     MOVE 11000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = EF-KILLED * 10000 + EF-PREVIOUS * 1000 + WS-DRAGONS * 100 + FR-BAR * 10 + EF-SCAN
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 FIND-STATES.
     MOVE "bedrock" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-BEDROCK
     MOVE "end_portal" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-PORTAL.

*> Alice stands on the island's side (chunk 1), chunk (0, 0) in her view.
 PLACE-ALICE.
     MOVE 24.5 TO PL-X(WS-ROW-A)
     COMPUTE PL-Y(WS-ROW-A) = WS-P + 2
     MOVE 0.5 TO PL-Z(WS-ROW-A)
     CALL "CHUNKS-FOLLOW" USING WS-ALICE.

*> Alice is in the End again, on the island's side.
 RETURN-ALICE.
     MOVE DIM-STANDARD-END TO WS-A
     MOVE 24.5 TO WS-FX
     COMPUTE WS-FY = WS-P + 2
     MOVE 0.5 TO WS-FZ
     CALL "DIM-SWITCH" USING WS-ROW-A WS-A WS-FX WS-FY WS-FZ.
 END PROGRAM ACC-CC0180-END-RELOAD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ES-PORTAL-COUNT.
*> USING the podium's y, count out: the end_portal blocks of the End in the 9 x 9 cells round (0, y, 0).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 01 WS-KEY                 PIC X(48) VALUE "end_portal".
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-PORTAL              BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE DIM-STANDARD-END.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 LINKAGE SECTION.
 01 L-Y                    BINARY-LONG.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-Y L-COUNT.
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-PORTAL
     MOVE 0 TO L-COUNT
     MOVE L-Y TO WS-Y
     PERFORM VARYING WS-X FROM -4 BY 1 UNTIL WS-X > 4
         PERFORM VARYING WS-Z FROM -4 BY 1 UNTIL WS-Z > 4
             CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
             IF WS-STATE = WS-PORTAL
                 ADD 1 TO L-COUNT
             END-IF
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM ES-PORTAL-COUNT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ES-DRAGONS.
*> USING count out: the entities of type minecraft:ender_dragon in the tracker.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-KEY                 PIC X(112) VALUE "minecraft:ender_dragon".
 01 WS-TYPE                BINARY-LONG.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-COUNT.
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE 0 TO L-COUNT
     PERFORM VARYING WS-E FROM 1 BY 1 UNTIL WS-E > EN-COUNT
         IF EN-USED(WS-E) = 1 AND EN-TYPE(WS-E) = WS-TYPE
             ADD 1 TO L-COUNT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM ES-DRAGONS.

 COPY CORETEST.
 COPY PORTALTEST.
