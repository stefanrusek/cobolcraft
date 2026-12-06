*> The end poem screen (CC-0158; docs/design/builtin-ui-art.md section 6.3, Decision UI-30; docs/protocol/39-portals.md section 7.5). Game Event 4 WIN_GAME opens
*> it (proto-packet.cob). Its 13 lines are the keys cobolcraft.screen.end_poem.line.01 to .13 of the built-in language file (CLLANG.cpy), on 17 rows at a pitch of
*> 12 GUI pixels (an empty row after lines 2, 6, 9 and 11). The scroll s is the whole number of 50 ms steps since the screen opened (SM-POEM-START, set by
*> SCREEN-OPEN); row r has its top at H - s + (r - 1) x 12, and a line is drawn while -12 < y < H, centred, as a label. In the first frame with s >= H + 17 x 12
*> the screen closes by itself; Escape closes it at once (SCREEN-INPUT). Closing sends Client Command PERFORM_RESPAWN and shows the world screen.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. POEM-BUILD.
*> USING CLIENT-STATE, GUI width, GUI height: the lines in view; past the end, the close and the world screen's HUD for this frame.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-ROW-DATA.
    05 FILLER PIC X(26) VALUE "01020405060709101113141617".
 01 WS-ROW-TABLE REDEFINES WS-ROW-DATA.
    05 WS-ROW              PIC 99 OCCURS 13 TIMES.
 01 WS-LINES               BINARY-LONG VALUE 13.
 01 WS-ROWS                BINARY-LONG VALUE 17.
 01 WS-PITCH               BINARY-LONG VALUE 12.
 01 WS-STEP-MS             BINARY-LONG VALUE 50.
 01 WS-S                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-KIND                BINARY-LONG VALUE WK-LABEL.
 01 WS-Z1                  BINARY-LONG VALUE 0.
 01 WS-Z2                  BINARY-LONG VALUE 0.
 01 WS-Z3                  BINARY-LONG VALUE 0.
 01 WS-STATE               BINARY-LONG VALUE 0.
 01 WS-NUMBER              PIC 99.
 01 WS-KEY                 PIC X(80) VALUE "cobolcraft.screen.end_poem.line.00".
 01 WS-KEY-LENGTH          BINARY-LONG VALUE 34.
 01 WS-TEXT                PIC X(512).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-WIDTH               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-GW                   BINARY-LONG.
 01 L-GH                   BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-GW L-GH.
     COMPUTE WS-S = (CL-NOW-MS - SM-POEM-START) / WS-STEP-MS
     IF WS-S >= L-GH + WS-ROWS * WS-PITCH
         CALL "POEM-CLOSE" USING CLIENT-STATE
         CALL "HUD-BUILD" USING CLIENT-STATE L-GW L-GH
         GOBACK
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-LINES
         MOVE WS-ROW(WS-I) TO WS-R
         COMPUTE WS-Y = L-GH - WS-S + (WS-R - 1) * WS-PITCH
         IF WS-Y > 0 - WS-PITCH AND WS-Y < L-GH
             MOVE WS-I TO WS-NUMBER
             MOVE WS-NUMBER TO WS-KEY(33:2)
             CALL "LANG-GET" USING CLIENT-STATE WS-KEY WS-KEY-LENGTH WS-TEXT WS-LENGTH
             CALL "UI-TEXT-WIDTH" USING CLIENT-STATE WS-TEXT WS-LENGTH WS-WIDTH
             COMPUTE WS-X = (L-GW - WS-WIDTH) / 2
             CALL "WIDGET-ADD" USING CLIENT-STATE WS-KIND WS-Z1 WS-Z2 WS-X WS-Y WS-WIDTH WS-Z3
                 WS-TEXT WS-LENGTH WS-STATE
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM POEM-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. POEM-CLOSE.
*> USING CLIENT-STATE: the screen closes: Client Command action 0 PERFORM_RESPAWN on the game connection (DEATH-RESPAWN, screens/death.cob), then the world screen.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-WORLD.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     CALL "DEATH-RESPAWN" USING CLIENT-STATE
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     GOBACK.
 END PROGRAM POEM-CLOSE.
