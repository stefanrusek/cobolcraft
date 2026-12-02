*> Acceptance test, edge case "server move", core (specs/003-vanilla-movement tasks T247; contracts/player-motion-wire.md section
*> 1, the row "Player Info Update changing the receiver's game mode to spectator"; docs/protocol/59 section 2.4; 05a 0x47; 09
*> section 3.6): a change of a player's game mode is told to every player in play, the player itself included, as a Player Info
*> Update with the action UPDATE_GAME_MODE.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-SPECTATOR-INFO.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY PROTO.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-BOB                 BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-71                  BINARY-LONG VALUE 71.
 01 WS-FOUND               BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-TEXT                PIC X(4096).
 01 WS-LINE                PIC X(256).
 01 WS-PATH                PIC X(256) VALUE "contract/fixtures/wire/play-s2c-47-player-info-update-game-mode.hex".
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE "Bobby" TO WS-NAME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-BOB
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     CALL "TEST-DRAIN-IDS" USING WS-BOB WS-TEXT
     MOVE Z"gamemode spectator Alice" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE "edge server move: setup: the command made Alice a spectator" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 3 TO TL-EXPECTED-N
     MOVE PL-MODE(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-71 PB-BUFFER WS-FOUND
     MOVE "edge server move: given Alice's game mode changes to spectator then she is sent a Player Info Update" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "edge server move: given that Player Info Update then it equals play-s2c-47-player-info-update-game-mode.hex" TO TL-CASE
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     CALL "TEST-DRAIN-PACKET" USING WS-BOB WS-71 PB-BUFFER WS-FOUND
     MOVE "edge server move: given Alice's game mode changes then Bobby is sent the Player Info Update too" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-CONSOLE" USING WS-LINE
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-71 PB-BUFFER WS-FOUND
     MOVE "edge server move: given the same game mode again then no Player Info Update is sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-F3US1-SPECTATOR-INFO.
 COPY CORETEST.
