*> Acceptance test of CC-0158 (docs/design/builtin-ui-art.md section 6.3, Decision UI-30; docs/protocol/39-portals.md section 7.5; 05a Game Event 4; 05c Client
*> Command): Game Event 4 (WIN_GAME) opens the end poem screen; its 13 lines (17 rows at a pitch of 12 GUI pixels, an empty row after lines 2, 6, 9 and 11) start
*> below the bottom edge and move up 1 GUI pixel every 50 ms, centred; in the first frame with the scroll at H + 204 the screen closes by itself, and Escape closes
*> it at once; closing sends Client Command PERFORM_RESPAWN (0x0C, action 0) once and shows the world screen. The window is 640 x 480, so the GUI is 320 x 240 at
*> scale 2. The expected lines are transcribed from the table of section 6.3.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0158-END-POEM.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-EVENT               BINARY-LONG VALUE 4.
 01 WS-VALUE               FLOAT-SHORT VALUE 0.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-KEY                 BINARY-LONG.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-COUNT               BINARY-LONG.
 01 WS-SEEN                BINARY-LONG.
 01 WS-STEPS               BINARY-LONG.
 01 WS-WIDTH               BINARY-LONG.
 01 WS-LENGTH              BINARY-LONG.
 01 WS-PTR                 BINARY-LONG.
 01 WS-ED                  PIC -(5)9.
 01 WS-TEXTS               PIC X(1024).
 01 WS-POEM                PIC X(1024).
 01 WS-YS                  PIC X(240).
 01 WS-HEX                 PIC X(1024).
 01 WS-PADDED              PIC X(1026).
 01 WS-MEASURE             PIC X(256).
 01 WS-LINES.
    05 FILLER PIC X(64) VALUE "You came through the dark door, and the sky let you pass.".
    05 FILLER PIC X(64) VALUE "The work is finished. Put down the sword.".
    05 FILLER PIC X(64) VALUE "Every stone here was counted before you touched it.".
    05 FILLER PIC X(64) VALUE "Every wave on the water was written out by hand,".
    05 FILLER PIC X(64) VALUE "line after line, in a language older than you,".
    05 FILLER PIC X(64) VALUE "a language made for ledgers, that learned to hold a sunrise.".
    05 FILLER PIC X(64) VALUE "Someone read the world closely, to write it down again.".
    05 FILLER PIC X(64) VALUE "Someone else checked the reading.".
    05 FILLER PIC X(64) VALUE "Then it was built from the words alone.".
    05 FILLER PIC X(64) VALUE "You walked in it. That was the last step,".
    05 FILLER PIC X(64) VALUE "the one that no one could write for you.".
    05 FILLER PIC X(64) VALUE "Go back up. The morning is still there.".
    05 FILLER PIC X(64) VALUE "Build something.".
 01 WS-LINE-TABLE REDEFINES WS-LINES.
    05 WS-LINE             PIC X(64) OCCURS 13 TIMES.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 640 TO IN-WIN-W
     MOVE 480 TO IN-WIN-H
     MOVE 0 TO IN-CAPTURED
     CALL "TEST-STEP" USING CLIENT-STATE
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-HEX WS-THRESHOLD
     MOVE SPACES TO WS-POEM
     MOVE 1 TO WS-PTR
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 13
         IF WS-I > 1
             STRING "|" DELIMITED BY SIZE INTO WS-POEM WITH POINTER WS-PTR
         END-IF
         STRING FUNCTION TRIM(WS-LINE(WS-I) TRAILING) DELIMITED BY SIZE INTO WS-POEM WITH POINTER WS-PTR
     END-PERFORM

*>   Game Event 4 opens the screen.
     CALL "TEST-GAME-EVENT" USING CLIENT-STATE WS-CONN WS-EVENT WS-VALUE
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0158 end poem: Given I am in play When Game Event 4 (WIN_GAME) arrives Then the end poem screen is open" TO TL-CASE
     MOVE SCR-POEM TO TL-EXPECTED-N
     MOVE SM-SCREEN TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   1000 ms: scroll 20. Rows 1 and 2 are in view at y 220 and 232; row 4 (line 3) would be at 256.
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-SCREEN-TEXTS" USING CLIENT-STATE WS-TEXTS
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0158 end poem: Then 1000 ms later the screen shows the first two lines and nothing else" TO TL-CASE
     MOVE SPACES TO TL-EXPECTED
     STRING FUNCTION TRIM(WS-LINE(1) TRAILING) "|" FUNCTION TRIM(WS-LINE(2) TRAILING) DELIMITED BY SIZE INTO TL-EXPECTED
     MOVE WS-TEXTS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM LIST-YS
     MOVE "acceptance CC-0158 end poem: Then their tops are at y 220 and 232 (H - 20, pitch 12)" TO TL-CASE
     MOVE "220 232" TO TL-EXPECTED
     MOVE WS-YS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE WS-LINE(1) TO WS-MEASURE
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-LINE(1) TRAILING)) TO WS-LENGTH
     CALL "UI-TEXT-WIDTH" USING CLIENT-STATE WS-MEASURE WS-LENGTH WS-WIDTH
     MOVE "acceptance CC-0158 end poem: Then the first line is centred: x = (320 - its width) div 2" TO TL-CASE
     COMPUTE TL-EXPECTED-N = (320 - WS-WIDTH) / 2
     MOVE -1 TO TL-OBSERVED-N
     IF SM-WIDGET-COUNT > 0
         MOVE SM-W-X(1) TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0158 end poem: Then every widget of the screen is a label" TO TL-CASE
     MOVE 0 TO WS-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > SM-WIDGET-COUNT
         IF SM-W-KIND(WS-I) = WK-LABEL
             ADD 1 TO WS-COUNT
         END-IF
     END-PERFORM
     MOVE 2 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-COUNT * 2 - SM-WIDGET-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   3000 ms: scroll 60. Lines 1 to 4 in view: rows 1, 2, 4 and 5 (the empty row 3 after the first stanza).
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM LIST-YS
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0158 end poem: When 2000 ms more pass Then four lines show at y 180, 192, 216 and 228: the text moved up 40 and an empty row follows the first stanza" TO TL-CASE
     MOVE "180 192 216 228" TO TL-EXPECTED
     MOVE WS-YS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A key that is not Escape does nothing (E is the inventory key, T the chat key).
     MOVE CC-KEY-E TO WS-KEY
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-UP
     MOVE CC-KEY-T TO WS-KEY
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-UP
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0158 end poem: When I press E and T Then the end poem screen stays open" TO TL-CASE
     MOVE SCR-POEM TO TL-EXPECTED-N
     MOVE SM-SCREEN TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   11000 ms: scroll 220. All 17 rows are in view: row 1 at y 20, row 17 at y 212.
     MOVE 156 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-SCREEN-TEXTS" USING CLIENT-STATE WS-TEXTS
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0158 end poem: Then at 11000 ms the screen shows the 13 lines of the poem in order" TO TL-CASE
     MOVE WS-POEM TO TL-EXPECTED
     MOVE WS-TEXTS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM LIST-YS
     MOVE "acceptance CC-0158 end poem: Then the lines are on rows 1, 2, 4 to 7, 9 to 11, 13, 14, 16 and 17 (y = 20 + 12 a row)" TO TL-CASE
     MOVE "20 32 56 68 80 92 116 128 140 164 176 200 212" TO TL-EXPECTED
     MOVE WS-YS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   22150 ms: scroll 443, one short of the end (240 + 17 x 12 = 444). Row 17 is at y -11, still in view.
     MOVE 223 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-SCREEN-TEXTS" USING CLIENT-STATE WS-TEXTS
     MOVE "acceptance CC-0158 end poem: Then at 22150 ms (scroll 443) only the last line is left, at y -11" TO TL-CASE
     MOVE "Build something." TO TL-EXPECTED
     MOVE WS-TEXTS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM LIST-YS
     MOVE "acceptance CC-0158 end poem: Then its top is at y -11" TO TL-CASE
     MOVE "-11" TO TL-EXPECTED
     MOVE WS-YS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM COUNT-RESPAWNS
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0158 end poem: Then the screen is still open and no Client Command was sent while it scrolled" TO TL-CASE
     COMPUTE TL-EXPECTED-N = SCR-POEM * 10
     COMPUTE TL-OBSERVED-N = SM-SCREEN * 10 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   22200 ms: scroll 444: the screen closes by itself in this frame.
     MOVE 1 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0158 end poem: When the scroll reaches 444 (22200 ms) Then the world screen is back in that frame" TO TL-CASE
     MOVE SCR-WORLD TO TL-EXPECTED-N
     MOVE SM-SCREEN TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-STEP" USING CLIENT-STATE
     PERFORM COUNT-RESPAWNS
     MOVE "acceptance CC-0158 end poem: Then the server received one Client Command PERFORM_RESPAWN (0c 00)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM COUNT-RESPAWNS
     MOVE "acceptance CC-0158 end poem: Then no second one follows in the next frames" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Opened again, the text starts from the bottom again; Escape closes it at once.
     CALL "TEST-GAME-EVENT" USING CLIENT-STATE WS-CONN WS-EVENT WS-VALUE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM LIST-YS
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0158 end poem: Given the screen opens a second time Then 1000 ms later its first two lines are at y 220 and 232 again" TO TL-CASE
     MOVE "220 232" TO TL-EXPECTED
     MOVE WS-YS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE CC-KEY-ESCAPE TO WS-KEY
     CALL "TEST-KEY" USING CLIENT-STATE WS-KEY
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0158 end poem: When I press Escape Then the world screen is back (not the pause menu)" TO TL-CASE
     MOVE SCR-WORLD TO TL-EXPECTED-N
     MOVE SM-SCREEN TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-STEP" USING CLIENT-STATE
     PERFORM COUNT-RESPAWNS
     MOVE "acceptance CC-0158 end poem: Then the server received one Client Command PERFORM_RESPAWN (0c 00) for the Escape" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The tops of the screen's widgets, in order, as "y y y".
 LIST-YS.
     MOVE SPACES TO WS-YS
     MOVE 1 TO WS-PTR
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > SM-WIDGET-COUNT
         MOVE SM-W-Y(WS-I) TO WS-ED
         IF WS-I > 1
             STRING " " DELIMITED BY SIZE INTO WS-YS WITH POINTER WS-PTR
         END-IF
         STRING FUNCTION TRIM(WS-ED) DELIMITED BY SIZE INTO WS-YS WITH POINTER WS-PTR
     END-PERFORM.

*> The Client Commands with action 0 among the packets the server side received since the last read (id + body as hex: "0c00").
 COUNT-RESPAWNS.
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-HEX WS-THRESHOLD
     MOVE SPACES TO WS-PADDED
     MOVE WS-HEX TO WS-PADDED(2:1024)
     MOVE 0 TO WS-COUNT
     INSPECT WS-PADDED TALLYING WS-COUNT FOR ALL " 0c00 ".
 END PROGRAM ACC-CC0158-END-POEM.

 COPY CLTEST.
