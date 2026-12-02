*> Acceptance test of US3-3 on the client (client-surface section 3: fly toggle Space twice, Space rises, Left Shift descends;
*> docs/protocol/59 section 7.8 and 13 section 1.4: the second press on one of the six ticks after the first; 59 section 6.4: 0.15
*> added to the vertical speed a tick, 0.6 of it kept; 09 section 3.2 Player Abilities 0x28 flags 0x02 while flying): a creative
*> Player starts and stops flying with the double press, telling the server each time; flying, Space held for four ticks rises
*> 0.15 + 0.24 + 0.294 + 0.3264 and Left Shift held for two ticks descends 0.15 + 0.24; a survival Player cannot fly, and two
*> presses eight ticks apart do not toggle.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-US3-FLY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PATH                PIC X(256).
 01 WS-SPACE               BINARY-LONG VALUE CC-KEY-SPACE.
 01 WS-SHIFT               BINARY-LONG VALUE CC-KEY-LEFT-SHIFT.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-THREE               BINARY-LONG VALUE 3.
 01 WS-SIX                 BINARY-LONG VALUE 6.
 01 WS-FORTY               BINARY-LONG VALUE 40.
 01 WS-START               FLOAT-LONG.
 01 WS-RISE                PIC -(4)9.9(4).
 01 WS-FALL                PIC -(4)9.9(4).
 01 WS-TEXT                PIC X(1024).
 01 WS-SENT                BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
*>   Survival: the double press does not fly.
     CALL "TEST-TICKS" USING CLIENT-STATE WS-THREE
     MOVE "contract/fixtures/wire/play-s2c-41-player-abilities-survival.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     PERFORM TAP-TWICE
     MOVE "acceptance US3-3 given survival when Space is pressed twice, the second press 2 ticks after the first, then the "
         & "Player does not fly" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-FLYING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-UP
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FORTY

*>   Creative: presses 8 ticks apart do not toggle.
     MOVE "contract/fixtures/wire/play-s2c-41-player-abilities-creative.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-DOWN
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-UP
     CALL "TEST-TICKS" USING CLIENT-STATE WS-SIX
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-DOWN
     MOVE "acceptance US3-3 given creative when Space is pressed twice 8 ticks apart then the "
         & "Player does not fly" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-FLYING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-UP
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FORTY
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD

*>   Creative: the double press flies and tells the server.
     PERFORM TAP-TWICE
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE 0 TO WS-SENT
     INSPECT WS-TEXT TALLYING WS-SENT FOR ALL "28"
     MOVE "acceptance US3-3 given creative when Space is pressed twice, the second press 2 ticks after the first, then the "
         & "Player flies and Player Abilities (flying) is sent" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PL-FLYING * 10 + WS-SENT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-UP
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FORTY

     MOVE PL-Y TO WS-START
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-DOWN
     CALL "TEST-TICKS" USING CLIENT-STATE WS-THREE
     COMPUTE WS-RISE ROUNDED = PL-Y - WS-START
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-UP
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FORTY
     MOVE PL-Y TO WS-START
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SHIFT WS-DOWN
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     COMPUTE WS-FALL ROUNDED = PL-Y - WS-START
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SHIFT WS-UP
     MOVE "acceptance US3-3 given flying at rest when Space is held for four ticks then the Player rises "
         & "1.0104 blocks, and Left Shift held for two ticks descends 0.39" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "1.0104 -0.3900" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-RISE) " " FUNCTION TRIM(WS-FALL) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FORTY

     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     PERFORM TAP-TWICE
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE 0 TO WS-SENT
     INSPECT WS-TEXT TALLYING WS-SENT FOR ALL "28"
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-UP
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FORTY
     MOVE "acceptance US3-3 given flying when Space is pressed twice, the second press 2 ticks after the first, then flying "
         & "stops (Player Abilities sent) and the Player falls to the floor" TO TL-CASE
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION CHAR(PL-FLYING + 49) " " FUNCTION CHAR(WS-SENT + 49) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-POSITION" USING CLIENT-STATE TL-OBSERVED
     MOVE "0 1 0.5000/10.0000/0.5000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 TAP-TWICE.
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-DOWN
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-UP
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-SPACE WS-DOWN.
 END PROGRAM ACC-US3-FLY.
 COPY CLTEST.
