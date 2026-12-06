*> Acceptance test of feature 003, user story 1, scenario 11: flight (docs/protocol/59 section 7.8 and 6.4; 13 section 1.4 for the
*> window of the toggle): the second jump press inside the window turns flight on (the worked double tap while jumping: the tick moves
*> up 0.3981360 and ends with vy 0.2388816), the vertical speeds (0.15, 0.24, ... toward 0.375), the horizontal speeds (0.049,
*> 0.09359, ... toward 0.5444446; 1.0888892 sprinting), the glide to a stop (y x 0.6, z x 0.91 a tick), a press on the seventh tick
*> after the first being a new first press, the toggle off, landing ending the flight, a spectator flying at once.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-FLY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PATH                PIC X(256).
 01 WS-TEXT                PIC X(1024).
 01 WS-SENT                BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE 1 TO CL-FOV-EFFECT
     MOVE "contract/fixtures/wire/play-s2c-41-player-abilities-creative.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
*>   The toggle on (59 section 7.8 worked: the first press on tick 1, the key up on tick 2, the second press on tick 3).
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     PERFORM KEY-DOWN
     MOVE "acceptance US1-11: Given a creative Player, When jump is pressed again 2 ticks after the first press, Then it flies" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-FLYING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-11: Then the tick of the toggle moves up 0.3981360 (0.2481360 + 0.15)" TO TL-CASE
     MOVE 0.3981360 TO WS-WANT
     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
     PERFORM NEAR
     MOVE "acceptance US1-11: Then it ends with vy 0.2388816 (0.6 of it)" TO TL-CASE
     MOVE 0.2388816 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "acceptance US1-11: Then Player Abilities with the flying bit is sent once" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "2802" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM KEY-UP
     MOVE 30 TO WS-N
     PERFORM RUN-TICKS
*>   Up and down.
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-11: Given a Player flying at rest, When jump is held, Then it rises" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0.15 0.24 0.294 0.3264 0.34584 0.357504" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 39 TO WS-N
     PERFORM RUN-TICKS
     PERFORM ONE-TICK
     MOVE "acceptance US1-11: Then the rise settles at 0.375 blocks a tick (7.5 blocks a second)" TO TL-CASE
     MOVE 0.375 TO WS-WANT
     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
     PERFORM NEAR
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-11: When jump is released, Then the rise glides to a stop" TO WS-NAME
     MOVE "0.225 0.135 0.081 0.0486" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 30 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 29 TO WS-N
     PERFORM RUN-TICKS
     PERFORM ONE-TICK
     MOVE "acceptance US1-11: When shift is held, Then the Player descends 0.375 blocks a tick" TO TL-CASE
     MOVE -0.375 TO WS-WANT
     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
     PERFORM NEAR
     PERFORM KEY-UP
     MOVE 30 TO WS-N
     PERFORM RUN-TICKS
*>   Forward.
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-11: Given a Player flying at rest, When forward is held, Then the speed builds up" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.049 0.09359 0.1341669 0.1710919" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM FLY-LAPS
     PERFORM ONE-TICK
     MOVE "acceptance US1-11: Then it settles at 0.5444446 blocks a tick (10.89 blocks a second)" TO TL-CASE
     MOVE 0.5444446 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-11: When forward is released, Then the Player glides (0.4954446, then x 0.91)" TO WS-NAME
     MOVE "0.4954446 0.4508546" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 80 TO WS-N
     PERFORM RUN-TICKS
     PERFORM ONE-TICK
     MOVE "acceptance US1-11: Then the glide has come to a stop" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 40 TO WS-N
     PERFORM FLY-LAPS
     PERFORM ONE-TICK
     MOVE "acceptance US1-11: When the Player sprints, Then it settles at 1.0888892 blocks a tick (21.78 blocks a second)" TO TL-CASE
     MOVE 1.0888892 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE "acceptance US1-11: Then the field of view modifier is 1.265 (53 section 8.1: 1.1 flying x (0.13 / 0.1 + 1) / 2)" TO TL-CASE
     MOVE 1.265 TO WS-WANT
     MOVE PL-FOV-MOD TO WS-GOT
     PERFORM NEAR5
     PERFORM KEY-UP
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
     MOVE 16 TO WS-N
     PERFORM FLY-LAPS
*>   The window (13 section 1.4): the seventh tick after the first press is a new first press; the press 2 ticks later toggles.
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     MOVE 5 TO WS-N
     PERFORM RUN-TICKS
     PERFORM KEY-DOWN
     MOVE "acceptance US1-11: When jump is pressed again 7 ticks after the first press, Then the Player still flies" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-FLYING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM KEY-UP
     PERFORM KEY-DOWN
     MOVE "acceptance US1-11: Then that press started the window again: a press 2 ticks later ends the flight" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-FLYING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "acceptance US1-11: Then Player Abilities without the flying bit is sent once" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "2800" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM KEY-UP
     MOVE 80 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-11: Then the Player falls to the floor (y 10)" TO TL-CASE
     MOVE 10 TO WS-WANT
     MOVE PL-Y TO WS-GOT
     PERFORM NEAR
*>   Landing ends the flight (59 section 2.2 step 29).
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     MOVE "acceptance US1-11: Given the Player flying again above the floor" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-FLYING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 20 TO WS-N
     PERFORM RUN-TICKS
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE 0 TO WS-SENT
     INSPECT WS-TEXT TALLYING WS-SENT FOR ALL "2800"
     MOVE "acceptance US1-11: When it descends onto the floor, Then the flight ends and Player Abilities is sent once (y 10)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-FLYING = 0 AND WS-SENT = 1 AND PL-Y = 10
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     PERFORM KEY-UP
     MOVE 5 TO WS-N
     PERFORM RUN-TICKS
*>   A spectator flies at once (59 section 7.8).
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE 3 TO PL-MODE
     PERFORM ONE-TICK
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "acceptance US1-11: Given a spectator with mayfly, When a tick runs, Then it flies and Player Abilities is sent" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "1 2802" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION CHAR(PL-FLYING + 49) " " WS-TEXT(1:20) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The field of view follows the movement speed attribute, not the sprint flag (research R19; 53 sections 8.1 and 8.2): with the
*>   attribute at 0.15, not sprinting and not flying, the target is (0.15 / 0.1 + 1) / 2 = 1.25 and a tick moves half the way from 1.
     MOVE 0 TO PL-FLYING PL-SPRINTING
     MOVE 0.15 TO PL-ATTR-SPEED
     MOVE 1 TO PL-FOV-MOD
     CALL "PHYS-FOV" USING CLIENT-STATE
     MOVE "edge case field of view: Given the movement speed attribute 0.15 without a sprint, When a tick runs, Then the modifier is 1.125" TO TL-CASE
     MOVE 1.125 TO WS-WANT
     MOVE PL-FOV-MOD TO WS-GOT
     PERFORM NEAR
     STOP RUN.

*> WS-N laps of five ticks, each from z 0.5 (the test world is one chunk wide; the velocity is not touched).
 FLY-LAPS.
     PERFORM WS-N TIMES
         MOVE 0.5 TO PL-Z
         PERFORM 5 TIMES
             PERFORM ONE-TICK
         END-PERFORM
     END-PERFORM
     MOVE 0.5 TO PL-Z.

 KEY-DOWN.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 KEY-UP.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-FLY.
 COPY CLTEST.
