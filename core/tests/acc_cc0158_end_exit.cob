*> Acceptance test of CC-0158 (docs/protocol/39-portals.md section 7.3 step 1 and section 7.5; docs/design/builtin-ui-art.md section 6.3): a player in the End who
*> has not seen the credits and whose portal cooldown is over steps into an end portal block: Game Event 4 (WIN_GAME) is sent once and the portal does not move her,
*> however long she stays in it, until Client Command PERFORM_RESPAWN, which takes her to the overworld; having seen the credits, the portal takes her out at once and
*> sends no Game Event 4; a player who dies after WIN_GAME respawns by the death rule and the exit portal acts on her again. Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0158-END-EXIT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY NETHERDIM.
 COPY ENDTRAVEL.
 01 WS-SKIP                BINARY-LONG.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-FIVE                BINARY-LONG VALUE 5.
 01 WS-KEY                 PIC X(48).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-PORTAL              BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-IDS                 PIC X(1024).
 01 WS-LINE                PIC X(257).
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     CALL "PT-OPEN" USING WS-SKIP
     IF WS-SKIP = 1
         MOVE "acceptance CC-0158 end exit: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE 0 TO ND-PLACEHOLDER
*>   a fixed level seed: the generated terrain is then the same on every run
     MOVE 12345 TO CW-SEED
     MOVE "end_portal" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-PORTAL
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW

*>   She is in the End, away from any portal, long enough for the portal cooldown to be over.
     MOVE 5 TO WS-A
     CALL "DIM-SWITCH" USING WS-ROW WS-A PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW)
     MOVE 0.5 TO PL-X(WS-ROW)
     MOVE 90.0 TO PL-Y(WS-ROW)
     MOVE 0.5 TO PL-Z(WS-ROW)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE 0 TO ET-COOLDOWN(WS-ROW)
     MOVE "acceptance CC-0158 end exit: Given I am in the End (row 5), have not seen the credits and my portal cooldown is over" TO TL-CASE
     MOVE 500 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-DIM(WS-ROW) * 100 + ET-SEEN(WS-ROW) * 10 + ET-COOLDOWN(WS-ROW)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The exit portal: an end portal block of the End.
     MOVE 0 TO WS-X MOVE 70 TO WS-Y MOVE 0 TO WS-Z
     CALL "WORLD-SET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-PORTAL
     MOVE 0.5 TO PL-X(WS-ROW)
     MOVE 70.0 TO PL-Y(WS-ROW)
     MOVE 0.5 TO PL-Z(WS-ROW)
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     CALL "TEST-TICKS" USING WS-ONE
     PERFORM COUNT-WIN-GAME
     MOVE "acceptance CC-0158 end exit: When I step into the exit portal Then one Game Event 4 (WIN_GAME) is sent in that tick" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING WS-FIVE
     PERFORM COUNT-WIN-GAME
     MOVE "acceptance CC-0158 end exit: Then five ticks later, still in the portal, I am still in the End (row 5)" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0158 end exit: Then no second Game Event 4 was sent in those five ticks" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The screen closes: Client Command PERFORM_RESPAWN.
     MOVE 0 TO WS-A
     CALL "TEST-CLIENT-COMMAND" USING WS-ALICE WS-A
     CALL "TEST-TICKS" USING WS-ONE
     MOVE "acceptance CC-0158 end exit: When the client sends Client Command PERFORM_RESPAWN Then I am in the overworld (row 3)" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Having seen the credits, the exit portal takes her out at once and sends no Game Event 4.
     MOVE 5 TO WS-A
     CALL "DIM-SWITCH" USING WS-ROW WS-A PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW)
     MOVE 0.5 TO PL-X(WS-ROW)
     MOVE 90.0 TO PL-Y(WS-ROW)
     MOVE 0.5 TO PL-Z(WS-ROW)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE 0 TO ET-COOLDOWN(WS-ROW)
     MOVE 70.0 TO PL-Y(WS-ROW)
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     CALL "TEST-TICKS" USING WS-ONE
     PERFORM COUNT-WIN-GAME
     MOVE "acceptance CC-0158 end exit: Given I have seen the credits When I step into the exit portal again Then I am in the overworld (row 3) in that tick" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0158 end exit: Then no Game Event 4 is sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A player who dies after WIN_GAME: the Client Command of her death screen is the death respawn, and the exit portal acts on her again afterwards.
     MOVE 0 TO ET-SEEN(WS-ROW)
     MOVE 5 TO WS-A
     CALL "DIM-SWITCH" USING WS-ROW WS-A PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW)
     MOVE 0.5 TO PL-X(WS-ROW)
     MOVE 90.0 TO PL-Y(WS-ROW)
     MOVE 0.5 TO PL-Z(WS-ROW)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE 0 TO ET-COOLDOWN(WS-ROW)
     MOVE 70.0 TO PL-Y(WS-ROW)
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     CALL "TEST-TICKS" USING WS-ONE
     PERFORM COUNT-WIN-GAME
     MOVE "acceptance CC-0158 end exit: Given I have not seen the credits and stepped into the exit portal (one Game Event 4, still in the End)" TO TL-CASE
     MOVE 51 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-DIM(WS-ROW) * 10 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE LOW-VALUES TO WS-LINE
     STRING "kill Alice" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE "acceptance CC-0158 end exit: And I died there" TO TL-CASE
     MOVE PS-DEAD TO TL-EXPECTED-N
     MOVE PL-STATE(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-A
     CALL "TEST-CLIENT-COMMAND" USING WS-ALICE WS-A
     CALL "TEST-TICKS" USING WS-ONE
     MOVE "acceptance CC-0158 end exit: When the client sends Client Command PERFORM_RESPAWN Then I am alive in the overworld (row 3)" TO TL-CASE
     COMPUTE TL-EXPECTED-N = PS-ALIVE * 10 + 3
     COMPUTE TL-OBSERVED-N = PL-STATE(WS-ROW) * 10 + PL-DIM(WS-ROW)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 5 TO WS-A
     CALL "DIM-SWITCH" USING WS-ROW WS-A PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW)
     MOVE 0.5 TO PL-X(WS-ROW)
     MOVE 90.0 TO PL-Y(WS-ROW)
     MOVE 0.5 TO PL-Z(WS-ROW)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE 0 TO ET-COOLDOWN(WS-ROW)
     MOVE 70.0 TO PL-Y(WS-ROW)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE "acceptance CC-0158 end exit: When I step into the exit portal after that respawn Then I am in the overworld (row 3) in that tick" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The Game Events 4 (WIN_GAME) among the packets sent to her since the last drain.
 COUNT-WIN-GAME.
     CALL "TEST-COUNT-WIN-GAME" USING WS-ALICE WS-COUNT.
 END PROGRAM ACC-CC0158-END-EXIT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-COUNT-WIN-GAME.
*> USING connection id, count out: drains the connection and counts its Game Event packets (id 39: UByte event, Float value) whose event is 4 (WIN_GAME); the
*> weather Game Events of a dimension change are not counted.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==PK-==.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PACKET-ID           BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-EVENT               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ID                   BINARY-LONG.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-ID L-COUNT.
     MOVE 0 TO L-COUNT
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-INIT" USING PK-BUFFER WS-CAPACITY
     CALL "TEST-DRAIN" USING L-ID PB-BUFFER WS-CLOSE
     MOVE 0 TO WS-OUTCOME
     PERFORM UNTIL WS-OUTCOME NOT = 0
         CALL "TEST-NEXT-PACKET" USING PB-BUFFER PK-BUFFER WS-THRESHOLD WS-PACKET-ID WS-OUTCOME
         IF WS-OUTCOME = 0 AND WS-PACKET-ID = 39
             CALL "PB-GET-UBYTE" USING PK-BUFFER WS-EVENT
             IF WS-EVENT = 4
                 ADD 1 TO L-COUNT
             END-IF
         END-IF
     END-PERFORM
     CALL "PB-FREE" USING PB-BUFFER
     CALL "PB-FREE" USING PK-BUFFER
     GOBACK.
 END PROGRAM TEST-COUNT-WIN-GAME.

 COPY CORETEST.
 COPY PORTALTEST.
