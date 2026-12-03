*> The screen model (data-model §13; client-surface.md §3 controls; 08 §10.8.6 texts): SCREEN-OPEN
*> shows a screen; SCREEN-BUILD writes the current screen's widgets each frame (GUI pixels: the
*> window divided by CL-GUI-SCALE); SCREEN-INPUT routes the frame's clicks, typed text and keys to
*> the current screen; SCREEN-ACTION carries out what a widget does; WIDGET-ADD and WIDGET-ADD-KEY
*> append widgets (WIDGET-ADD-KEY takes its text from the language). The world screen shows the HUD
*> (hud.cob: crosshair, hotbar and chat area); E opens the inventory screen from the world and closes
*> it again; C opens the crafting screen (crafting.cob) from the world and closes it again; T opens
*> the chat screen (chat.cob) from the world, / opens it with / typed (a command, US14). The death
*> screen (death.cob) opens on Player Combat Kill and its respawn control sends Client Command.
*> Single-player (US16): the world list (world-list.cob), the create-world and confirm-delete
*> screens, and the pause menu's quit-world control (sp-host.cob). Opening to others (US17): the
*> pause menu's open-to-others screen (open-to-others.cob). Packs (US18): the title screen's
*> Resource Packs opens the pack selection screen (pack-select.cob) and its confirmation screen
*> (pack-confirm.cob); a server's pack offer opens the pack prompt (pack-prompt.cob). The end poem
*> (poem.cob) opens on Game Event 4, closes by itself or on Escape, and sends Client Command.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SCREEN-OPEN.
*> USING CLIENT-STATE, screen id (SCR-*): nothing focused; the server list asks every entry for its
*> status again; chat opens with an empty line, scrolled to the newest message; the world list is
*> read from saves/ again, nothing selected; the create-world screen starts with the default name
*> survival and the standard type; the open-to-others screen starts with survival guests and no guest operators; the
*> pack screen lists resourcepacks/ again (LOCAL-PACKS-SCAN), nothing selected; the end poem starts its scroll. Leaving the
*> inventory screen in play closes it (INVENTORY-CLOSE: the carried stack back, Container Close).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 01 WS-KEY                 PIC X(80) VALUE "cobolcraft.screen.create_world.default_name".
 01 WS-KEY-LENGTH          BINARY-LONG VALUE 43.
 01 WS-TEXT                PIC X(512).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-Z1                   BINARY-LONG VALUE 0.
 01 WS-Z2                   BINARY-LONG VALUE 0.
 01 WS-Z3                   BINARY-LONG VALUE 0.
 01 WS-PREVIOUS            BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SCREEN               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SCREEN.
     MOVE SM-SCREEN TO WS-PREVIOUS
     IF SM-SCREEN = SCR-INVENTORY AND L-SCREEN NOT = SCR-INVENTORY
             AND CN-PHASE(CONN-GAME) = PH-PLAY
         CALL "INVENTORY-CLOSE" USING CLIENT-STATE
     END-IF
     IF (SM-SCREEN = SCR-BENCH AND L-SCREEN NOT = SCR-BENCH
             OR SM-SCREEN = SCR-CONTAINER AND L-SCREEN NOT = SCR-CONTAINER) AND BM-ID > 0
             AND CN-PHASE(CONN-GAME) = PH-PLAY
         CALL "INVENTORY-CLOSE" USING CLIENT-STATE
     END-IF
     IF SM-SCREEN = SCR-CREATIVE AND L-SCREEN NOT = SCR-CREATIVE
         MOVE 0 TO PL-CARRIED-COUNT PL-CARRIED-ITEM CR-SCROLLING
     END-IF
     MOVE L-SCREEN TO SM-SCREEN
     MOVE 0 TO SM-FOCUS SM-WIDGET-COUNT RK-SEARCH-FOCUS RK-GHOST-W
     IF L-SCREEN = SCR-CREATIVE
         CALL "CREATIVE-ENTER" USING CLIENT-STATE
     END-IF
     IF L-SCREEN = SCR-SERVER-LIST
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > SL-COUNT
             MOVE SLS-NONE TO SL-STATUS(WS-I)
         END-PERFORM
     END-IF
     IF L-SCREEN = SCR-CHAT
         MOVE SPACES TO CH-LINE
         MOVE 0 TO CH-LINE-LENGTH CH-SCROLL CS-COUNT CS-ANSWERS CS-ASKED-LENGTH CS-SHOWN
     END-IF
     IF L-SCREEN = SCR-WORLD-LIST
         CALL "WORLDS-LIST" USING CLIENT-STATE
         MOVE 0 TO SM-SELECTED SP-CREATE-REFUSED
     END-IF
     IF L-SCREEN = SCR-FLAT-PRESETS
         MOVE 0 TO SM-SELECTED
     END-IF
*>   Coming back from the superflat editor keeps the create-world screen as it was (name, seed, mode, type, preset).
     IF L-SCREEN = SCR-CREATE-WORLD AND WS-PREVIOUS NOT = SCR-FLAT-EDIT
         CALL "LANG-GET" USING CLIENT-STATE WS-KEY WS-KEY-LENGTH WS-TEXT WS-LENGTH
         MOVE WS-TEXT(1:64) TO SM-EDIT-NAME
         MOVE FUNCTION MIN(WS-LENGTH, 64) TO SM-EDIT-NAME-LENGTH
         MOVE 0 TO SP-CREATE-MODE SP-CREATE-TYPE SP-CREATE-REFUSED SM-EDIT-SEED-LENGTH
         *>       the default of a superflat world is the world preset `flat` (56 section 3.1 and 2.6), until a preset is used on the preset screen
         MOVE "flat" TO SP-FLAT-PRESET
         MOVE SPACES TO SM-EDIT-SEED
*>       The name field has the focus (1); the seed field is the second (2).
         MOVE 1 TO SM-FOCUS
*>       Without good packs a standard world cannot be made: the control starts at cobolcraft (WT-24).
         IF CL-PACKS-STATUS NOT = 0
             MOVE 1 TO SP-CREATE-TYPE
         END-IF
     END-IF
     IF L-SCREEN = SCR-OPEN-TO-OTHERS
         MOVE 0 TO SP-GUEST-MODE SP-GUEST-OPERATOR
     END-IF
     IF L-SCREEN = SCR-PACKS
         CALL "LOCAL-PACKS-SCAN" USING CLIENT-STATE
         MOVE 0 TO SM-SELECTED
     END-IF
*>   The end poem scrolls from the moment it opens (builtin-ui-art 6.3).
     IF L-SCREEN = SCR-POEM
         MOVE CL-NOW-MS TO SM-POEM-START
     END-IF
     GOBACK.
 END PROGRAM SCREEN-OPEN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SCREEN-WORLD-BEHIND.
*> USING CLIENT-STATE, behind (BINARY-LONG out): 1 when the world is drawn for the current screen (RENDER-LIST-BUILD): the world screen and the pause
*> menu always, and in play (the game connection in the play phase) every screen laid over the world: the inventory, the crafting table, the
*> containers, chat, the editors of signs, books, command blocks and forms, the options and the open-to-others screens (12 section 5.6: a screen
*> of the game is drawn over the world, with the dimmed gradient of UI-DIM-QUADS; the title, list, create-world and pack screens, the connecting
*> screen and the death screen have their own background and keep none of the world).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-BEHIND               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-BEHIND.
     MOVE 0 TO L-BEHIND
     EVALUATE SM-SCREEN
         WHEN SCR-WORLD
         WHEN SCR-PAUSE
             MOVE 1 TO L-BEHIND
         WHEN SCR-INVENTORY
         WHEN SCR-BENCH
         WHEN SCR-CONTAINER
         WHEN SCR-CHAT
         WHEN SCR-SIGN
         WHEN SCR-BOOK
         WHEN SCR-CREATIVE
         WHEN SCR-CMDBLOCK
         WHEN SCR-FORM
         WHEN SCR-OPTIONS
         WHEN SCR-OPEN-TO-OTHERS
             IF CN-PHASE(CONN-GAME) = PH-PLAY
                 MOVE 1 TO L-BEHIND
             END-IF
     END-EVALUATE
     GOBACK.
 END PROGRAM SCREEN-WORLD-BEHIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SCREEN-BUILD.
*> USING CLIENT-STATE: the widgets of the current screen. A screen over the world (SCREEN-WORLD-BEHIND) starts with the F3 overlay's lines when it
*> is on, so the overlay shows over the dimmed world and under the screen's own widgets (DEBUG-OVERLAY-ADD; the world screen's HUD adds it itself).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-GW                  BINARY-LONG.
 01 WS-GH                  BINARY-LONG.
 01 WS-BEHIND              BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO SM-WIDGET-COUNT TT-COUNT
*>   The GUI scale: the largest whole number, 1 to 8, that leaves the GUI at least 320 x 240 (12 section
*>   5.1; builtin-ui-art 4.13.6); below the minimum window the GUI keeps the 320 x 240 layout.
     COMPUTE CL-GUI-SCALE = FUNCTION MAX(1, FUNCTION MIN(CL-MAX-GUI-SCALE,
         FUNCTION MIN(IN-WIN-W / CL-MIN-GUI-W, IN-WIN-H / CL-MIN-GUI-H)))
*>   The guiScale option (0 = automatic) is a limit below the automatic scale.
     IF CL-GUI-OPTION > 0
         COMPUTE CL-GUI-SCALE = FUNCTION MIN(CL-GUI-SCALE, CL-GUI-OPTION)
     END-IF
     COMPUTE WS-GW = FUNCTION MAX(IN-WIN-W / CL-GUI-SCALE, CL-MIN-GUI-W)
     COMPUTE WS-GH = FUNCTION MAX(IN-WIN-H / CL-GUI-SCALE, CL-MIN-GUI-H)
     IF SM-SCREEN NOT = SCR-WORLD AND CL-DEBUG = 1
         CALL "SCREEN-WORLD-BEHIND" USING CLIENT-STATE WS-BEHIND
         IF WS-BEHIND = 1
             CALL "DEBUG-OVERLAY-ADD" USING CLIENT-STATE WS-GW WS-GH
         END-IF
     END-IF
     EVALUATE SM-SCREEN
         WHEN SCR-TITLE
             CALL "TITLE-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-SERVER-LIST
             CALL "SERVER-LIST-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-EDIT-SERVER
             CALL "EDIT-SERVER-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-CONNECTING
             CALL "CONNECTING-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-PAUSE
             CALL "PAUSE-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-WORLD
             CALL "HUD-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-INVENTORY
             CALL "INVENTORY-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-BENCH
             CALL "BENCH-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-CONTAINER
             CALL "CONTAINER-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-CHAT
             CALL "CHAT-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-DEATH
             CALL "DEATH-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-WORLD-LIST
             CALL "WORLD-LIST-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-CREATE-WORLD
             CALL "CREATE-WORLD-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-FLAT-EDIT
             CALL "FLAT-EDIT-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-FLAT-PRESETS
             CALL "FLAT-PRESETS-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-CONFIRM-DELETE
             CALL "CONFIRM-DELETE-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-OPEN-TO-OTHERS
             CALL "OPEN-TO-OTHERS-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-PACKS
             CALL "PACK-SELECT-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-PACK-CONFIRM
             CALL "PACK-CONFIRM-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-PACK-PROMPT
             CALL "PACK-PROMPT-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-OPTIONS
             CALL "OPTIONS-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-SIGN
             CALL "SIGN-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-BOOK
             CALL "BOOK-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-CREATIVE
             CALL "CREATIVE-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-CMDBLOCK
             CALL "CMDBLOCK-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-FORM
             CALL "FORM-BUILD" USING CLIENT-STATE WS-GW WS-GH
         WHEN SCR-POEM
             CALL "POEM-BUILD" USING CLIENT-STATE WS-GW WS-GH
     END-EVALUATE
     IF CN-PHASE(CONN-GAME) = PH-PLAY
         CALL "RECIPE-TOAST-BUILD" USING CLIENT-STATE WS-GW
     END-IF
     GOBACK.
 END PROGRAM SCREEN-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SCREEN-INPUT.
*> USING CLIENT-STATE: a click on a widget (not a label, an overlay or a disabled widget) focuses a
*> field or does the widget's action; typed text
*> goes into the focused field, Backspace deletes its last character and Enter confirms; Escape
*> opens the pause menu from the world, returns to the world from it and to it from the
*> open-to-others screen, cancels editing, and leaves
*> the server list and the world list for the title screen, and the create-world and confirm-delete
*> screens for the world list; typed text goes to the create-world name (create-world.cob);
*> Escape leaves the pack screen as Done does and the pack confirmation for the pack screen;
*> Escape and E close the inventory screen, E opens it from the world; T opens chat
*> from the world (the screen the frame began on, so the T typed with it and a line just sent do
*> not reopen it), / opens it the same way with / typed, Escape closes chat; on the chat screen
*> the frame's typed text, keys and wheel go to the chat line (chat.cob).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-I                   BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-ACTION              BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-SCREEN              BINARY-LONG.
 01 WS-WAS                 BINARY-LONG.
 01 WS-KEYC                BINARY-LONG.
 01 WS-FIELD               BINARY-LONG.
 01 WS-Z1                   BINARY-LONG VALUE 0.
 01 WS-Z2                   BINARY-LONG VALUE 0.
 01 WS-Z3                   BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     IF IN-BUTTON-PRESSED(1) = 1
         COMPUTE WS-X = IN-CLICK-X / CL-GUI-SCALE
         COMPUTE WS-Y = IN-CLICK-Y / CL-GUI-SCALE
         MOVE 0 TO WS-HIT
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > SM-WIDGET-COUNT
             IF SM-W-KIND(WS-I) NOT = WK-LABEL AND SM-W-KIND(WS-I) NOT = WK-OVERLAY
                     AND SM-W-KIND(WS-I) NOT = WK-SPRITE AND SM-W-KIND(WS-I) NOT = WK-METER
                     AND SM-W-KIND(WS-I) NOT = WK-SHEET
                     AND SM-W-STATE(WS-I) NOT = 2 AND SM-W-ACTION(WS-I) NOT = ACT-NONE
                     AND SM-W-ACTION(WS-I) NOT = ACT-CREATIVE-TAB
                     AND WS-X >= SM-W-X(WS-I)
                     AND WS-X < SM-W-X(WS-I) + SM-W-W(WS-I) AND WS-Y >= SM-W-Y(WS-I)
                     AND WS-Y < SM-W-Y(WS-I) + SM-W-H(WS-I)
                 MOVE WS-I TO WS-HIT
             END-IF
         END-PERFORM
         IF WS-HIT > 0
             CALL "SCREEN-ACTION" USING CLIENT-STATE SM-W-ACTION(WS-HIT) SM-W-ARG(WS-HIT)
         END-IF
     END-IF
*>   40-7 3.3: a creative tab is selected on the release of the left button over it (the press only consumes the event).
     IF IN-BUTTON-RELEASED(1) = 1
         COMPUTE WS-X = IN-CURSOR-X / CL-GUI-SCALE
         COMPUTE WS-Y = IN-CURSOR-Y / CL-GUI-SCALE
         MOVE 0 TO WS-HIT
         PERFORM VARYING WS-I FROM SM-WIDGET-COUNT BY -1 UNTIL WS-I < 1
             IF SM-W-ACTION(WS-I) = ACT-CREATIVE-TAB AND SM-W-STATE(WS-I) NOT = 2
                     AND WS-X >= SM-W-X(WS-I) AND WS-X < SM-W-X(WS-I) + SM-W-W(WS-I)
                     AND WS-Y >= SM-W-Y(WS-I) AND WS-Y < SM-W-Y(WS-I) + SM-W-H(WS-I)
                 MOVE WS-I TO WS-HIT
             END-IF
         END-PERFORM
         IF WS-HIT > 0
             CALL "SCREEN-ACTION" USING CLIENT-STATE SM-W-ACTION(WS-HIT) SM-W-ARG(WS-HIT)
         END-IF
     END-IF
     MOVE SM-SCREEN TO WS-WAS
     IF SM-SCREEN = SCR-EDIT-SERVER
         CALL "EDIT-SERVER-INPUT" USING CLIENT-STATE
     END-IF
     IF SM-SCREEN = SCR-CHAT
         CALL "CHAT-INPUT" USING CLIENT-STATE
     END-IF
     IF SM-SCREEN = SCR-OPTIONS
         CALL "OPTIONS-INPUT" USING CLIENT-STATE
     END-IF
     IF SM-SCREEN = SCR-CREATE-WORLD AND WS-WAS = SCR-CREATE-WORLD
         CALL "CREATE-WORLD-INPUT" USING CLIENT-STATE
     END-IF
     MOVE KB-CODE(KB-CHAT) TO WS-KEYC
     IF IN-KEY-PRESSED(WS-KEYC + 1) = 1 AND WS-WAS = SCR-WORLD AND SM-SCREEN = SCR-WORLD
         MOVE SCR-CHAT TO WS-SCREEN
         CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     END-IF
     MOVE KB-CODE(KB-COMMAND) TO WS-KEYC
     IF IN-KEY-PRESSED(WS-KEYC + 1) = 1 AND WS-WAS = SCR-WORLD AND SM-SCREEN = SCR-WORLD
         MOVE SCR-CHAT TO WS-SCREEN
         CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
         MOVE "/" TO CH-LINE(1:1)
         MOVE 1 TO CH-LINE-LENGTH
         CALL "CHAT-SUGGEST" USING CLIENT-STATE
     END-IF
     IF IN-KEY-PRESSED(CC-KEY-ESCAPE + 1) = 1
         MOVE 0 TO WS-SCREEN
         EVALUATE SM-SCREEN
             WHEN SCR-WORLD
                 MOVE SCR-PAUSE TO WS-SCREEN
             WHEN SCR-PAUSE
                 MOVE SCR-WORLD TO WS-SCREEN
             WHEN SCR-OPEN-TO-OTHERS
                 MOVE SCR-PAUSE TO WS-SCREEN
             WHEN SCR-OPTIONS
                 MOVE OP-RETURN TO WS-SCREEN
             WHEN SCR-PACK-CONFIRM
                 MOVE SCR-PACKS TO WS-SCREEN
             WHEN SCR-PACKS
                 MOVE ACT-PACKS-DONE TO WS-ACTION
                 CALL "PACK-SELECT-ACTION" USING CLIENT-STATE WS-ACTION
             WHEN SCR-EDIT-SERVER
                 MOVE SCR-SERVER-LIST TO WS-SCREEN
             WHEN SCR-SERVER-LIST
             WHEN SCR-WORLD-LIST
                 MOVE SCR-TITLE TO WS-SCREEN
             WHEN SCR-CREATE-WORLD
             WHEN SCR-CONFIRM-DELETE
                 MOVE SCR-WORLD-LIST TO WS-SCREEN
             WHEN SCR-FLAT-EDIT
                 MOVE SCR-CREATE-WORLD TO WS-SCREEN
             WHEN SCR-FLAT-PRESETS
                 MOVE SCR-FLAT-EDIT TO WS-SCREEN
             WHEN SCR-POEM
*>               The end poem closes at once: Client Command PERFORM_RESPAWN and the world screen (builtin-ui-art 6.3).
                 CALL "POEM-CLOSE" USING CLIENT-STATE
             WHEN SCR-INVENTORY
             WHEN SCR-BENCH
             WHEN SCR-CONTAINER
             WHEN SCR-CREATIVE
             WHEN SCR-CHAT
                 MOVE SCR-WORLD TO WS-SCREEN
         END-EVALUATE
         IF WS-SCREEN > 0
             CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
         END-IF
     END-IF
     IF SM-SCREEN = SCR-INVENTORY OR SM-SCREEN = SCR-BENCH
         CALL "RECIPE-BOOK-INPUT" USING CLIENT-STATE
     END-IF
     MOVE KB-CODE(KB-INVENTORY) TO WS-KEYC
     MOVE 0 TO WS-FIELD
     IF SM-SCREEN = SCR-CONTAINER AND BM-TYPE = 8 AND BX-COUNT(1) > 0
         MOVE 1 TO WS-FIELD
     END-IF
     IF SM-SCREEN = SCR-CREATIVE AND CR-TAB = 7
         MOVE 1 TO WS-FIELD
     END-IF
     IF IN-KEY-PRESSED(WS-KEYC + 1) = 1 AND RK-SEARCH-FOCUS = 0 AND WS-FIELD = 0
         MOVE 0 TO WS-SCREEN
         EVALUATE SM-SCREEN
             WHEN SCR-WORLD
                 MOVE SCR-INVENTORY TO WS-SCREEN
                 IF PL-MODE = 1
                     MOVE SCR-CREATIVE TO WS-SCREEN
                 END-IF
             WHEN SCR-INVENTORY
             WHEN SCR-BENCH
             WHEN SCR-CONTAINER
             WHEN SCR-CREATIVE
                 MOVE SCR-WORLD TO WS-SCREEN
         END-EVALUATE
         IF WS-SCREEN > 0
             CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
         END-IF
     END-IF
     IF WS-WAS = SCR-SIGN
         CALL "SIGN-INPUT" USING CLIENT-STATE
     END-IF
     IF WS-WAS = SCR-BOOK
         CALL "BOOK-INPUT" USING CLIENT-STATE
     END-IF
     IF WS-WAS = SCR-CREATIVE AND SM-SCREEN = SCR-CREATIVE
         CALL "CREATIVE-INPUT" USING CLIENT-STATE
     END-IF
     IF WS-WAS = SCR-CMDBLOCK AND SM-SCREEN = SCR-CMDBLOCK
         CALL "CMDBLOCK-INPUT" USING CLIENT-STATE
     END-IF
     IF WS-WAS = SCR-FORM AND SM-SCREEN = SCR-FORM
         CALL "FORM-INPUT" USING CLIENT-STATE
     END-IF
     GOBACK.
 END PROGRAM SCREEN-INPUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SCREEN-ACTION.
*> USING CLIENT-STATE, action (ACT-*), argument.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-SCREEN              BINARY-LONG.
 01 WS-CONN                BINARY-LONG.
 01 WS-NEXT                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-Z1                   BINARY-LONG VALUE 0.
 01 WS-Z2                   BINARY-LONG VALUE 0.
 01 WS-Z3                   BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ACTION               BINARY-LONG.
 01 L-ARG                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ACTION L-ARG.
     MOVE 0 TO WS-SCREEN
     EVALUATE L-ACTION
         WHEN ACT-MULTIPLAYER
         WHEN ACT-CANCEL
             MOVE SCR-SERVER-LIST TO WS-SCREEN
         WHEN ACT-QUIT
             MOVE 1 TO CL-QUIT
         WHEN ACT-BACK
             MOVE SCR-TITLE TO WS-SCREEN
         WHEN ACT-SELECT
             MOVE L-ARG TO SM-SELECTED
         WHEN ACT-ADD
             MOVE 0 TO SM-EDIT-INDEX SM-EDIT-NAME-LENGTH SM-EDIT-ADDR-LENGTH
             MOVE SPACES TO SM-EDIT-NAME SM-EDIT-ADDR
             MOVE SCR-EDIT-SERVER TO WS-SCREEN
         WHEN ACT-EDIT
             IF SM-SELECTED > 0
                 MOVE SM-SELECTED TO SM-EDIT-INDEX
                 MOVE SL-NAME(SM-SELECTED) TO SM-EDIT-NAME
                 MOVE SL-NAME-LENGTH(SM-SELECTED) TO SM-EDIT-NAME-LENGTH
                 MOVE SL-ADDR(SM-SELECTED) TO SM-EDIT-ADDR
                 MOVE SL-ADDR-LENGTH(SM-SELECTED) TO SM-EDIT-ADDR-LENGTH
                 MOVE SCR-EDIT-SERVER TO WS-SCREEN
             END-IF
         WHEN ACT-REMOVE
             IF SM-SELECTED > 0
                 PERFORM VARYING WS-I FROM SM-SELECTED BY 1 UNTIL WS-I >= SL-COUNT
                     MOVE SL-ENTRY(WS-I + 1) TO SL-ENTRY(WS-I)
                 END-PERFORM
                 SUBTRACT 1 FROM SL-COUNT
                 MOVE 0 TO SM-SELECTED
                 CALL "SERVERS-SAVE" USING CLIENT-STATE
             END-IF
         WHEN ACT-DONE
             IF SM-EDIT-INDEX = 0 AND SL-COUNT < CL-MAX-SERVERS
                 ADD 1 TO SL-COUNT
                 MOVE SL-COUNT TO SM-EDIT-INDEX
                 INITIALIZE SL-ENTRY(SL-COUNT)
             END-IF
             IF SM-EDIT-INDEX > 0
                 MOVE SM-EDIT-NAME TO SL-NAME(SM-EDIT-INDEX)
                 MOVE SM-EDIT-NAME-LENGTH TO SL-NAME-LENGTH(SM-EDIT-INDEX)
                 MOVE SM-EDIT-ADDR TO SL-ADDR(SM-EDIT-INDEX)
                 MOVE SM-EDIT-ADDR-LENGTH TO SL-ADDR-LENGTH(SM-EDIT-INDEX)
                 CALL "SERVERS-SAVE" USING CLIENT-STATE
             END-IF
             MOVE SCR-SERVER-LIST TO WS-SCREEN
         WHEN ACT-FIELD-NAME
             MOVE 1 TO SM-FOCUS
         WHEN ACT-FIELD-ADDRESS
*>           (create-world: ACT-FIELD-SEED, the same value, focuses its second field)
             MOVE 2 TO SM-FOCUS
         WHEN ACT-JOIN
             IF SM-SELECTED > 0
                 MOVE SM-SELECTED TO RP-ENTRY-JOINED
                 MOVE SL-ADDR(SM-SELECTED) TO SM-CONNECT-ADDR
                 MOVE SL-ADDR-LENGTH(SM-SELECTED) TO SM-CONNECT-ADDR-LENGTH
                 MOVE 0 TO SM-MESSAGE-LENGTH
                 MOVE SCR-CONNECTING TO WS-SCREEN
                 CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
                 MOVE 0 TO WS-SCREEN
                 MOVE CONN-GAME TO WS-CONN
                 MOVE PH-LOGIN TO WS-NEXT
                 CALL "NET-OPEN" USING CLIENT-STATE WS-CONN SM-CONNECT-ADDR
                     SM-CONNECT-ADDR-LENGTH WS-NEXT
             END-IF
         WHEN ACT-RESUME
             MOVE SCR-WORLD TO WS-SCREEN
         WHEN ACT-SIGN-DONE
             CALL "SIGN-LEAVE" USING CLIENT-STATE
         WHEN ACT-CREATIVE-TAB THRU ACT-CREATIVE-HOTBAR
             CALL "CREATIVE-ACTION" USING CLIENT-STATE L-ACTION L-ARG
         WHEN ACT-CMD-MODE THRU ACT-CMD-DONE
             CALL "CMDBLOCK-ACTION" USING CLIENT-STATE L-ACTION
         WHEN ACT-EF-FOCUS THRU ACT-TI-DONE
             CALL "FORM-ACTION" USING CLIENT-STATE L-ACTION L-ARG
         WHEN ACT-BOOK-DONE THRU ACT-BOOK-CANCEL
             CALL "BOOK-ACTION" USING CLIENT-STATE L-ACTION L-ARG
         WHEN ACT-MENU-BUTTON
             CALL "MENU-BUTTON-CLICK" USING CLIENT-STATE L-ARG
         WHEN ACT-BEACON-PRIMARY THRU ACT-TRADE-SELECT
             CALL "MENU-ACTION" USING CLIENT-STATE L-ACTION L-ARG
         WHEN ACT-SLOT
*>           The slot clicks of every container screen are MENU-POINTER's.
             CONTINUE
         WHEN ACT-RESPAWN
             CALL "DEATH-RESPAWN" USING CLIENT-STATE
         WHEN ACT-RB-BOOK
         WHEN ACT-RB-TAB
         WHEN ACT-RB-FILTER
         WHEN ACT-RB-PAGE
         WHEN ACT-RB-CELL
         WHEN ACT-RB-SEARCH
             CALL "RECIPE-BOOK-ACTION" USING CLIENT-STATE L-ACTION L-ARG
         WHEN ACT-SINGLE-PLAYER
             MOVE SCR-WORLD-LIST TO WS-SCREEN
         WHEN ACT-PLAY-WORLD
             CALL "WORLD-PLAY" USING CLIENT-STATE
         WHEN ACT-NEW-WORLD
             MOVE SCR-CREATE-WORLD TO WS-SCREEN
         WHEN ACT-DELETE-WORLD
             IF SM-SELECTED > 0
                 MOVE SCR-CONFIRM-DELETE TO WS-SCREEN
             END-IF
         WHEN ACT-CREATE-WORLD
             CALL "CREATE-WORLD-CREATE" USING CLIENT-STATE
         WHEN ACT-FLAT-CUSTOMIZE THRU ACT-FLAT-BACK
             CALL "FLAT-ACTION" USING CLIENT-STATE L-ACTION
         WHEN ACT-WORLD-MODE
             COMPUTE SP-CREATE-MODE = 1 - SP-CREATE-MODE
         WHEN ACT-WORLD-TYPE
             CALL "CREATE-WORLD-TYPE" USING CLIENT-STATE
         WHEN ACT-OPEN-PACK-FOLDER
             CALL "PACK-FOLDER-OPEN" USING CLIENT-STATE
         WHEN ACT-CONFIRM-DELETE
             CALL "CONFIRM-DELETE-DELETE" USING CLIENT-STATE
         WHEN ACT-QUIT-WORLD
             CALL "SP-QUIT" USING CLIENT-STATE
         WHEN ACT-OPEN-TO-OTHERS
             MOVE SCR-OPEN-TO-OTHERS TO WS-SCREEN
         WHEN ACT-GUEST-MODE
             COMPUTE SP-GUEST-MODE = 1 - SP-GUEST-MODE
         WHEN ACT-GUEST-OPERATOR
             COMPUTE SP-GUEST-OPERATOR = 1 - SP-GUEST-OPERATOR
         WHEN ACT-OPEN-WORLD
             CALL "SP-OPEN-OTHERS" USING CLIENT-STATE
         WHEN ACT-PAUSE
             MOVE SCR-PAUSE TO WS-SCREEN
         WHEN ACT-PACKS
             MOVE SCR-PACKS TO WS-SCREEN
         WHEN ACT-PACK-ENABLE
         WHEN ACT-PACK-DISABLE
         WHEN ACT-PACK-UP
         WHEN ACT-PACK-DOWN
         WHEN ACT-PACK-CONFIRM
         WHEN ACT-PACKS-DONE
             CALL "PACK-SELECT-ACTION" USING CLIENT-STATE L-ACTION
         WHEN ACT-OPTIONS
             MOVE SM-SCREEN TO OP-RETURN
             MOVE 0 TO OP-PAGE OP-REBIND
             MOVE SCR-OPTIONS TO WS-SCREEN
         WHEN ACT-OPTION
         WHEN ACT-OPTIONS-PREV
         WHEN ACT-OPTIONS-NEXT
             CALL "OPTIONS-ACTION" USING CLIENT-STATE L-ACTION L-ARG
         WHEN ACT-OPTIONS-DONE
             MOVE OP-RETURN TO WS-SCREEN
         WHEN ACT-PACK-ACCEPT
         WHEN ACT-PACK-DECLINE
             COMPUTE WS-I = ACT-PACK-DECLINE - L-ACTION
             CALL "PACK-PROMPT-ANSWER" USING CLIENT-STATE WS-I
         WHEN ACT-DISCONNECT
             MOVE CONN-GAME TO WS-CONN
             CALL "NET-CLOSE" USING CLIENT-STATE WS-CONN
             CALL "WORLD-CLEAR" USING CLIENT-STATE
             MOVE 0 TO SM-MESSAGE-LENGTH
             MOVE SCR-SERVER-LIST TO WS-SCREEN
     END-EVALUATE
     IF WS-SCREEN > 0
         CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     END-IF
     GOBACK.
 END PROGRAM SCREEN-ACTION.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WIDGET-ADD-KEY.
*> USING CLIENT-STATE, kind, action, x, y, width, height, lang key (PIC X(80)), key length: a widget
*> (argument 0, normal state) showing the key's text.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-TEXT                PIC X(512).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO2               BINARY-LONG VALUE 0.
 01 WS-Z1                   BINARY-LONG VALUE 0.
 01 WS-Z2                   BINARY-LONG VALUE 0.
 01 WS-Z3                   BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-KIND                 BINARY-LONG.
 01 L-ACTION               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-W                    BINARY-LONG.
 01 L-H                    BINARY-LONG.
 01 L-KEY                  PIC X(80).
 01 L-KEY-LENGTH           BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-KIND L-ACTION L-X L-Y L-W L-H L-KEY L-KEY-LENGTH.
     CALL "LANG-GET" USING CLIENT-STATE L-KEY L-KEY-LENGTH WS-TEXT WS-LENGTH
     CALL "WIDGET-ADD" USING CLIENT-STATE L-KIND L-ACTION WS-Z1 L-X L-Y L-W L-H WS-TEXT WS-LENGTH
         WS-Z2
     GOBACK.
 END PROGRAM WIDGET-ADD-KEY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WIDGET-ADD.
*> USING CLIENT-STATE, kind, action, argument, x, y, width, height, text (PIC X(512)), length,
*> state: appends a widget while the screen model has room (texts are cut at 256 bytes).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-Z1                   BINARY-LONG VALUE 0.
 01 WS-Z2                   BINARY-LONG VALUE 0.
 01 WS-Z3                   BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-KIND                 BINARY-LONG.
 01 L-ACTION               BINARY-LONG.
 01 L-ARG                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-W                    BINARY-LONG.
 01 L-H                    BINARY-LONG.
 01 L-TEXT                 PIC X(512).
 01 L-LENGTH               BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-KIND L-ACTION L-ARG L-X L-Y L-W L-H L-TEXT L-LENGTH
         L-STATE.
     IF SM-WIDGET-COUNT < CL-MAX-WIDGETS
         ADD 1 TO SM-WIDGET-COUNT
         MOVE L-KIND TO SM-W-KIND(SM-WIDGET-COUNT)
         MOVE L-ACTION TO SM-W-ACTION(SM-WIDGET-COUNT)
         MOVE L-ARG TO SM-W-ARG(SM-WIDGET-COUNT)
         MOVE L-X TO SM-W-X(SM-WIDGET-COUNT)
         MOVE L-Y TO SM-W-Y(SM-WIDGET-COUNT)
         MOVE L-W TO SM-W-W(SM-WIDGET-COUNT)
         MOVE L-H TO SM-W-H(SM-WIDGET-COUNT)
         MOVE L-TEXT TO SM-W-TEXT(SM-WIDGET-COUNT)
         MOVE FUNCTION MIN(L-LENGTH, 256) TO SM-W-LENGTH(SM-WIDGET-COUNT)
         MOVE L-STATE TO SM-W-STATE(SM-WIDGET-COUNT)
         MOVE 0 TO SM-W-SPRITE(SM-WIDGET-COUNT) SM-W-COLOUR(SM-WIDGET-COUNT)
         MOVE 0 TO SM-W-ALPHA(SM-WIDGET-COUNT) SM-W-SCALE(SM-WIDGET-COUNT)
     END-IF
     GOBACK.
 END PROGRAM WIDGET-ADD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WIDGET-COLOUR.
*> USING CLIENT-STATE, colour (RGB integer): the text colour of the widget added last.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-RGB                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-RGB.
     MOVE L-RGB TO SM-W-COLOUR(SM-WIDGET-COUNT)
     GOBACK.
 END PROGRAM WIDGET-COLOUR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WIDGET-ALPHA.
*> USING CLIENT-STATE, alpha (1 to 255): the alpha of the overlay or of the label's glyphs of the widget added last (the 0 to 255 byte of a vanilla ARGB colour).
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ALPHA                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ALPHA.
     MOVE L-ALPHA TO SM-W-ALPHA(SM-WIDGET-COUNT)
     GOBACK.
 END PROGRAM WIDGET-ALPHA.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WIDGET-SCALE.
*> USING CLIENT-STATE, scale (a whole number of times the text size): the text scale of the label added last (the title is drawn at 4, the subtitle at 2).
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SCALE                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SCALE.
     MOVE L-SCALE TO SM-W-SCALE(SM-WIDGET-COUNT)
     GOBACK.
 END PROGRAM WIDGET-SCALE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEXT-FIT.
*> USING CLIENT-STATE, text (PIC X(512), UTF-8), length (in and out), maximum width (GUI pixels): the text cut
*> at a character boundary and ended with "..." so that it is no wider than the maximum; a text that fits stays.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-WIDTH               BINARY-LONG.
 01 WS-SHORT               PIC X(256).
 01 WS-LIMIT               BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-TEXT                 PIC X(512).
 01 L-LENGTH               BINARY-LONG.
 01 L-MAX                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-TEXT L-LENGTH L-MAX.
     MOVE L-TEXT(1:256) TO WS-SHORT
     MOVE FUNCTION MIN(L-LENGTH, 256) TO WS-LIMIT
     CALL "UI-TEXT-WIDTH" USING CLIENT-STATE WS-SHORT WS-LIMIT WS-WIDTH
     IF WS-WIDTH > L-MAX
         PERFORM UNTIL WS-LIMIT = 0 OR WS-WIDTH <= L-MAX
             SUBTRACT 1 FROM WS-LIMIT
*>           Never stop inside a multi-byte character (a continuation byte is 128 to 191).
             PERFORM UNTIL WS-LIMIT = 0
                 COMPUTE WS-BYTE = FUNCTION ORD(L-TEXT(WS-LIMIT + 1:1)) - 1
                 IF WS-BYTE >= 128 AND WS-BYTE < 192
                     SUBTRACT 1 FROM WS-LIMIT
                 ELSE
                     EXIT PERFORM
                 END-IF
             END-PERFORM
             MOVE SPACES TO WS-SHORT
             MOVE L-TEXT(1:WS-LIMIT) TO WS-SHORT
             MOVE "..." TO WS-SHORT(WS-LIMIT + 1:3)
             COMPUTE WS-BYTE = WS-LIMIT + 3
             CALL "UI-TEXT-WIDTH" USING CLIENT-STATE WS-SHORT WS-BYTE WS-WIDTH
         END-PERFORM
         MOVE SPACES TO L-TEXT
         COMPUTE L-LENGTH = WS-LIMIT + 3
         MOVE WS-SHORT(1:L-LENGTH) TO L-TEXT(1:L-LENGTH)
     END-IF
     GOBACK.
 END PROGRAM TEXT-FIT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LABELS-WRAPPED.
*> USING CLIENT-STATE, text (PIC X(512)), length, x, y, maximum width (GUI pixels), next y out: the text as
*> label lines (one widget each, a line of the font's height plus 2 apart), broken at spaces so that no line
*> is wider than the maximum (a word wider than that goes alone on its line). The y below the last line.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-START               BINARY-LONG.
 01 WS-END                 BINARY-LONG.
 01 WS-TRY                 BINARY-LONG.
 01 WS-BEST                BINARY-LONG.
 01 WS-LINE                PIC X(512).
 01 WS-LINE-LENGTH         BINARY-LONG.
 01 WS-WIDTH               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-Z1                  BINARY-LONG VALUE 0.
 01 WS-Z2                  BINARY-LONG VALUE 0.
 01 WS-Z3                  BINARY-LONG VALUE 0.
 01 WS-Z4                  BINARY-LONG VALUE 0.
 01 WS-STATE               BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-TEXT                 PIC X(512).
 01 L-LENGTH               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-MAX                  BINARY-LONG.
 01 L-NEXT-Y               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-TEXT L-LENGTH L-X L-Y L-MAX L-NEXT-Y.
     MOVE WK-LABEL TO WS-KIND
     MOVE L-Y TO L-NEXT-Y
     MOVE 1 TO WS-START
     PERFORM UNTIL WS-START > L-LENGTH
*>       The longest run from the start that fits, ending at a space or at the text's end.
         MOVE 0 TO WS-BEST
         PERFORM VARYING WS-TRY FROM WS-START BY 1 UNTIL WS-TRY > L-LENGTH
             IF WS-TRY = L-LENGTH OR L-TEXT(WS-TRY + 1:1) = SPACE
                 MOVE SPACES TO WS-LINE
                 COMPUTE WS-LINE-LENGTH = WS-TRY - WS-START + 1
                 MOVE L-TEXT(WS-START:WS-LINE-LENGTH) TO WS-LINE
                 CALL "UI-TEXT-WIDTH" USING CLIENT-STATE WS-LINE WS-LINE-LENGTH WS-WIDTH
                 IF WS-WIDTH <= L-MAX OR WS-BEST = 0
                     MOVE WS-TRY TO WS-BEST
                 END-IF
             END-IF
         END-PERFORM
         MOVE WS-BEST TO WS-END
         COMPUTE WS-LINE-LENGTH = WS-END - WS-START + 1
         MOVE SPACES TO WS-LINE
         MOVE L-TEXT(WS-START:WS-LINE-LENGTH) TO WS-LINE
         CALL "WIDGET-ADD" USING CLIENT-STATE WS-KIND WS-Z1 WS-Z2 L-X L-NEXT-Y WS-Z3 WS-Z4
             WS-LINE WS-LINE-LENGTH WS-STATE
         COMPUTE L-NEXT-Y = L-NEXT-Y + FN-HEIGHT + 2
         COMPUTE WS-START = WS-END + 2
     END-PERFORM
     GOBACK.
 END PROGRAM LABELS-WRAPPED.
