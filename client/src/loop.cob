*> The client's main loop (research R6; contracts/test-harness.md §2; client-surface.md §1, §2):
*> CL-INIT empties a client state; CL-START prepares it without a window (game directory, server
*> list, the pack stack, language, font and UI atlas, block and entity atlases, baked models, item
*> icons, the title screen); CL-STEP is one frame: the frame's events, the screen's input (on the
*> world screen also looking and the fly toggle, physics.cob), a hosted world's core ticks and
*> console lines (sp-host.cob SP-PUMP), sprinting (controls.cob), the client tick (every 50 ms in
*> play, not while a single-player pause is in effect: the player's movement and its Move Player
*> once loaded, then Client Tick End), the target block or entity (raycast.cob, world screen) and the block, use,
*> eat, attack and hotbar controls (controls.cob), the connections pumped without waiting, the
*> server packs fetched and applied (packs/download.cob), the sky, meshing of changed sections,
*> then the screen model, the UI and the render list; CL-RUN repeats frames over the window
*> (cc_win_poll, CL-STEP, SUBMIT-FRAME) until the run ends; CL-MAIN is the program: the command
*> line, CL-START, the window and Vulkan, CL-RUN, exit status 0. One thread throughout.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CL-INIT.
*> USING CLIENT-STATE: a new client: everything empty, the title screen, no connection
*> (compression off), no world, the single-player settings (SP-DEFAULTS).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     INITIALIZE CLIENT-STATE
     MOVE SCR-TITLE TO SM-SCREEN
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         MOVE -1 TO CN-THRESHOLD(WS-I)
     END-PERFORM
     MOVE 1000 TO SK-U
     MOVE CL-MESH-BUDGET-US TO MB-BUDGET-US
     MOVE CL-TSORT-QUADS TO TS-BUDGET
     MOVE CL-TSORT-SECTIONS TO TS-SECTION-BUDGET
     MOVE 2 TO CL-GUI-SCALE
     MOVE 20 TO PL-MAX-HEALTH
     CALL "ATTR-MAP-RESET" USING CLIENT-STATE
     MOVE 300 TO PL-MAX-AIR PL-AIR
     MOVE -1 TO PL-VEHICLE
     MOVE -2000 TO HB-LAST-TIME
     MOVE 1 TO CL-PARTIAL
*>   Title times (57-5 section 3.1: 10, 70, 20 ticks).
     MOVE 10 TO HX-T-IN
     MOVE 70 TO HX-T-STAY
     MOVE 20 TO HX-T-OUT
     CALL "OPTIONS-DEFAULTS" USING CLIENT-STATE
     CALL "OPTIONS-APPLY" USING CLIENT-STATE
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE "/usr/bin/open" TO CL-OPENER
     MOVE 13 TO CL-OPENER-LENGTH
     CALL "SP-DEFAULTS" USING CLIENT-STATE
     GOBACK.
 END PROGRAM CL-INIT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CL-START.
*> USING CLIENT-STATE (name and game directory set): everything a run needs except the window
*> (game directory, the generated packs' status (PACKS-STATUS-CHECK), server list, the enabled packs of options.dat, the download cache trimmed,
*> the local packs, the pack
*> stack, language, font, block, entity and environment atlases,
*> models).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-SCREEN              BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     CALL "GAME-DIR-SETUP" USING CLIENT-STATE
     CALL "PACKS-STATUS-CHECK" USING CLIENT-STATE
     CALL "SERVERS-LOAD" USING CLIENT-STATE
     CALL "OPTIONS-LOAD" USING CLIENT-STATE
     CALL "OPTIONS-APPLY" USING CLIENT-STATE
     CALL "PACK-CACHE-VACUUM" USING CLIENT-STATE
     CALL "LOCAL-PACKS-SCAN" USING CLIENT-STATE
     CALL "PACK-STACK-BUILD" USING CLIENT-STATE
     CALL "TINT-MAPS-LOAD" USING CLIENT-STATE
     CALL "LANG-LOAD" USING CLIENT-STATE
     CALL "FONT-LOAD" USING CLIENT-STATE
     CALL "ATLAS-BUILD" USING CLIENT-STATE
     CALL "ENTITY-ATLAS-BUILD" USING CLIENT-STATE
     CALL "ENVIRONMENT-ATLAS-BUILD" USING CLIENT-STATE
     CALL "GLINT-TEXTURES-BUILD" USING CLIENT-STATE
     CALL "WATER-OVERLAY-TEXTURE-BUILD" USING CLIENT-STATE
     CALL "PARTICLE-ATLAS-BUILD" USING CLIENT-STATE
     CALL "MODELS-BAKE" USING CLIENT-STATE
     CALL "ITEMDEFS-LOAD" USING CLIENT-STATE
     MOVE 854 TO IN-WIN-W
     MOVE 480 TO IN-WIN-H
     MOVE SCR-TITLE TO WS-SCREEN
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     GOBACK.
 END PROGRAM CL-START.


 IDENTIFICATION DIVISION.
 PROGRAM-ID. CL-CLOCK.
*> USING milliseconds out (BINARY-DOUBLE): the wall clock in whole milliseconds (gettimeofday: a struct timeval of seconds and microseconds; CURRENT-DATE
*> counts hundredths only, and a frame time quantised to 10 ms makes the partial tick of an interpolated frame jitter by up to 0.2 of a tick).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
*> The timeval is cleared first: macOS writes 4 bytes of microseconds, Linux 8, and both read as one little-endian 8-byte field.
 01 WS-TIMEVAL.
    05 WS-SEC              BINARY-DOUBLE.
    05 WS-USEC             BINARY-DOUBLE.
 01 WS-NO-ZONE             BINARY-DOUBLE VALUE 0.
 01 WS-RC                  BINARY-LONG.
 LINKAGE SECTION.
 01 L-MS                   BINARY-DOUBLE.
 PROCEDURE DIVISION USING L-MS.
     MOVE 0 TO WS-SEC WS-USEC
     CALL STATIC "gettimeofday" USING BY REFERENCE WS-TIMEVAL BY VALUE WS-NO-ZONE RETURNING WS-RC
     COMPUTE L-MS = WS-SEC * 1000 + WS-USEC / 1000
     GOBACK.
 END PROGRAM CL-CLOCK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CL-RUN.
*> USING CLIENT-STATE (window open, Vulkan ready): frames until the run ends (close request or the
*> quit control); the cursor is captured while the world is shown; at the end a hosted world is
*> stopped (saved, SP-STOP) and the connections are closed.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-EVENTS              PIC X(6144).
 01 WS-CAPACITY            BINARY-LONG VALUE 6144.
 01 WS-COUNT               BINARY-LONG.
 01 WS-RC                  BINARY-LONG.
 01 WS-NOW                 BINARY-DOUBLE.
 01 WS-FB-W                BINARY-LONG.
 01 WS-FB-H                BINARY-LONG.
 01 WS-CAPTURE             BINARY-LONG.
 01 WS-PRESENTED           BINARY-LONG.
 01 WS-CONN                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 1 TO MB-CREDIT-ON
*>   Frames between client ticks show the interpolated state (smooth.cob).
     MOVE 1 TO CL-INTERP
     MOVE CL-MESH-CREDIT-US TO MB-CREDIT
     PERFORM UNTIL CL-QUIT = 1
         CALL STATIC "cc_win_poll" USING BY REFERENCE WS-EVENTS BY VALUE WS-CAPACITY
             BY REFERENCE WS-COUNT RETURNING WS-RC
         CALL STATIC "cc_win_size" USING BY REFERENCE IN-WIN-W BY REFERENCE IN-WIN-H
             BY REFERENCE WS-FB-W BY REFERENCE WS-FB-H
         CALL "CL-CLOCK" USING WS-NOW
         CALL "CL-STEP" USING CLIENT-STATE WS-EVENTS WS-COUNT WS-NOW
         MOVE 0 TO WS-CAPTURE
         IF SM-SCREEN = SCR-WORLD
             MOVE 1 TO WS-CAPTURE
         END-IF
         IF WS-CAPTURE NOT = IN-CAPTURED
             MOVE WS-CAPTURE TO IN-CAPTURED
             CALL STATIC "cc_win_capture_cursor" USING BY VALUE WS-CAPTURE
         END-IF
         CALL "SUBMIT-FRAME" USING CLIENT-STATE WS-PRESENTED
     END-PERFORM
     CALL "SP-STOP" USING CLIENT-STATE
     PERFORM VARYING WS-CONN FROM 1 BY 1 UNTIL WS-CONN > 2
         CALL "NET-CLOSE" USING CLIENT-STATE WS-CONN
     END-PERFORM
     GOBACK.
 END PROGRAM CL-RUN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CL-MAIN.
*> The client program (never returns): collects the command line, prepares the client (fatal on a
*> missing or invalid name), opens the window and Vulkan, runs, shuts down and exits with status 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLARGS.
 01 WS-I                   BINARY-LONG.
 01 WS-RC                  BINARY-LONG.
 01 WS-W                   BINARY-LONG VALUE 854.
 01 WS-H                   BINARY-LONG VALUE 480.
 01 WS-VISIBLE             BINARY-LONG VALUE 1.
 01 WS-TITLE               PIC X(16) VALUE Z"CobolCraft".
 PROCEDURE DIVISION.
     INITIALIZE CL-ARGS
     ACCEPT AR-COUNT FROM ARGUMENT-NUMBER
     MOVE FUNCTION MIN(AR-COUNT, 16) TO AR-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > AR-COUNT
         ACCEPT AR-TEXT(WS-I) FROM ARGUMENT-VALUE
         MOVE FUNCTION LENGTH(FUNCTION TRIM(AR-TEXT(WS-I) TRAILING)) TO AR-LENGTH(WS-I)
     END-PERFORM
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "ARGS-PARSE" USING CLIENT-STATE CL-ARGS
     CALL "CL-START" USING CLIENT-STATE
     CALL "WORLD-OPEN-ARG" USING CLIENT-STATE
     CALL STATIC "cc_win_open" USING BY VALUE WS-W BY VALUE WS-H BY REFERENCE WS-TITLE
         BY VALUE WS-VISIBLE RETURNING WS-RC
     CALL STATIC "cc_vk_init" RETURNING WS-RC
     CALL "CL-RUN" USING CLIENT-STATE
     CALL STATIC "cc_vk_shutdown"
     CALL STATIC "cc_win_close"
     STOP RUN RETURNING 0.
 END PROGRAM CL-MAIN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CL-STEP.
*> USING CLIENT-STATE, events (24-byte records, shim-abi §8), event count, clock (BINARY-DOUBLE ms).
*> The cc_stat_phase calls tell the shim's CC_GPU_STATS output which part of the frame runs (nothing otherwise).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-I                   BINARY-LONG.
 01 WS-CONN                BINARY-LONG.
 01 WS-ID                  BINARY-LONG VALUE 13.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PY                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-BUDGET              BINARY-LONG VALUE 64.
 01 WS-INSIDE              BINARY-LONG.
 01 WS-RANDOM              FLOAT-LONG.
 01 WS-SHOT-RC             BINARY-LONG.
 01 WS-SMOOTH-MODE         BINARY-LONG.
 01 WS-RIDE-ROW            BINARY-LONG.
 01 WS-RIDE-RAFT           BINARY-LONG.
 01 B-EVENTS BASED.
    05 B-EVENT             PIC X(24) OCCURS 4096 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-EVENTS               PIC X.
 01 L-COUNT                BINARY-LONG.
 01 L-NOW                  BINARY-DOUBLE.
 PROCEDURE DIVISION USING CLIENT-STATE L-EVENTS L-COUNT L-NOW.
     CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-INPUT
     MOVE L-NOW TO CL-NOW-MS
     ADD 1 TO CL-FRAMES
     SET ADDRESS OF B-EVENTS TO ADDRESS OF L-EVENTS
     CALL "INPUT-BEGIN-FRAME" USING CLIENT-STATE
     CALL STATIC "cc_vk_screenshot_result" RETURNING WS-SHOT-RC
     CALL "SHOT-POLL" USING CLIENT-STATE WS-SHOT-RC
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > L-COUNT
         CALL "INPUT-EVENT" USING CLIENT-STATE B-EVENT(WS-I)
     END-PERFORM
     IF IN-CLOSE = 1
         MOVE 1 TO CL-QUIT
     END-IF
     CALL "SHOT-INPUT" USING CLIENT-STATE
     CALL "STARTUP-COMMANDS" USING CLIENT-STATE
     CALL "STARTUP-ATTACK" USING CLIENT-STATE
     CALL "SCREEN-INPUT" USING CLIENT-STATE
     CALL "DEBUG-OVERLAY-INPUT" USING CLIENT-STATE
     CALL "CAMERA-INPUT" USING CLIENT-STATE
     IF SM-SCREEN = SCR-WORLD AND PL-SLEEP = 0
         CALL "PHYS-INPUT" USING CLIENT-STATE
*>       The rider of a boat cannot turn more than 105 degrees from its bow (riding.cob).
         CALL "RIDE-TURNED" USING CLIENT-STATE
     END-IF
*>   A hosted world (US16): its due core ticks, unless paused; its console lines.
     IF SP-ACTIVE = 1
         CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-PUMP
         CALL "SP-PUMP" USING CLIENT-STATE
     END-IF
     CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-CLIENT-TICK
     IF CN-PHASE(CONN-GAME) = PH-PLAY
         CALL "CONTROLS-SNEAK" USING CLIENT-STATE
         CALL "CONTROLS-WAKE" USING CLIENT-STATE
     END-IF
*>   A client tick every 50 ms in play: once loaded the player moves and the server hears of it,
*>   then Client Tick End, and the day advances one tick.
     IF CN-PHASE(CONN-GAME) = PH-PLAY AND L-NOW >= CL-NEXT-TICK AND SP-PAUSED = 0
         MOVE CONN-GAME TO WS-CONN
         CALL "LOAD-WAIT-TICK" USING CLIENT-STATE
         IF PL-LOADED = 1
             MOVE PL-X TO WS-PX
             MOVE PL-Y TO WS-PY
             MOVE PL-Z TO WS-PZ
             CALL "SMOOTH-STORE" USING CLIENT-STATE
*>           A player in a boat does not move by itself (riding.cob; 44-8 section 16.2): the ride's tick follows the entities' interpolation step below.
             CALL "RIDE-BOAT-ROW" USING CLIENT-STATE WS-RIDE-ROW WS-RIDE-RAFT
             IF PL-SLEEP = 0 AND WS-RIDE-ROW = 0
                 CALL "PHYS-TICK" USING CLIENT-STATE
             END-IF
             CALL "SMOOTH-WALK" USING CLIENT-STATE
             CALL "ENTITIES-SWIM-TICK" USING CLIENT-STATE
             CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
             MOVE 2 TO WS-SMOOTH-MODE
             CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-SMOOTH-MODE
*>           The step of this tick of every entity on its way to a received position (44-8 section 15; entities-lerp.cob).
             CALL "ENTITIES-LERP-TICK" USING CLIENT-STATE
             IF WS-RIDE-ROW > 0
                 CALL "RIDE-TICK" USING CLIENT-STATE
             END-IF
             CALL "BELL-TICK" USING CLIENT-STATE
             CALL "SHULKER-TICK" USING CLIENT-STATE
*>           The block entity phase (59 section 2.1), after the player's tick: the moving pistons and shulker lids of the
*>           overlay advance and push the player (moving-blocks-client.cob), then the geyser launch.
             CALL "MB-TICK" USING CLIENT-STATE
             CALL "PHYS-GEYSERS" USING CLIENT-STATE
             COMPUTE CL-SPEED = FUNCTION SQRT((PL-X - WS-PX) ** 2 + (PL-Y - WS-PY) ** 2 + (PL-Z - WS-PZ) ** 2)
*>           A passenger of a boat sends the packets of 44-8 section 16.3 in place of the Move Player selection.
             IF WS-RIDE-ROW > 0
                 CALL "RIDE-SEND" USING CLIENT-STATE WS-CONN
             ELSE
                 CALL "CLP-MOVE-SEND" USING CLIENT-STATE WS-CONN
             END-IF
         END-IF
         CALL "CLP-SEND-SIMPLE" USING CLIENT-STATE WS-CONN WS-ID
         COMPUTE PL-TIME = FUNCTION MOD(PL-TIME + 1, 24000)
         ADD 1 TO PL-DAY-TICKS
         ADD 1 TO PL-GAME-TIME
         CALL "CHAT-TICK" USING CLIENT-STATE
         CALL "HUD-TITLE-TICK" USING CLIENT-STATE
         CALL "BOSS-TICK" USING CLIENT-STATE
         CALL "LIGHTMAP-TICK" USING CLIENT-STATE
         CALL "HUD-TICK" USING CLIENT-STATE
         CALL "CREATIVE-TICK" USING CLIENT-STATE
         CALL "SMITH-CYCLE-TICK" USING CLIENT-STATE
*>       The animate tick comes before the particle engine tick (42-6 section 1.1; CC-0089).
         IF PL-LOADED = 1
             CALL "ANIMATE-TICK" USING CLIENT-STATE
         END-IF
*>       The block particles of the explosions recorded since the last tick (42-7 section 3.2; CC-0102).
         CALL "EXPLOSION-TICK" USING CLIENT-STATE
         CALL "PARTICLES-TICK" USING CLIENT-STATE
         CALL "PORTAL-BE-TICK" USING CLIENT-STATE
*>       The portal process, and the End's flash clock (39 section 9, 38 section 11).
         CALL "DIMFX-PORTAL-INSIDE" USING CLIENT-STATE WS-INSIDE
         COMPUTE WS-RANDOM = FUNCTION RANDOM
         CALL "DIMFX-PORTAL-TICK" USING CLIENT-STATE WS-INSIDE WS-RANDOM
         ADD 1 TO DX-CLOCK
         CALL "DIMFX-FLASH-TICK" USING CLIENT-STATE
         ADD CL-TICK-MS TO CL-NEXT-TICK
         IF CL-NEXT-TICK <= L-NOW
             COMPUTE CL-NEXT-TICK = L-NOW + CL-TICK-MS
         END-IF
     END-IF
*>   The target (world screen only) and, in play, the block controls (which abort a break once the
*>   world is left), the hotbar (world and inventory screens) and the throw keys (world screen;
*>   on a container screen MENU-POINTER throws from a slot or the cursor).
     CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-CONTROLS
     CALL "SMOOTH-PARTIAL" USING CLIENT-STATE
     MOVE 0 TO TG-HIT TG-ENTITY-HIT
     IF SM-SCREEN = SCR-WORLD
         CALL "RAYCAST" USING CLIENT-STATE
     END-IF
     IF CN-PHASE(CONN-GAME) = PH-PLAY
         CALL "CONTROLS-INPUT" USING CLIENT-STATE
         CALL "HAND-INPUT" USING CLIENT-STATE
         CALL "USE-ITEM-INPUT" USING CLIENT-STATE
         IF SM-SCREEN = SCR-WORLD
             CALL "CONTROLS-HOTBAR" USING CLIENT-STATE
         END-IF
         IF SM-SCREEN = SCR-WORLD
             CALL "CONTROLS-THROW" USING CLIENT-STATE
             CALL "CONTROLS-SWAP" USING CLIENT-STATE
         END-IF
         IF SM-SCREEN = SCR-INVENTORY OR SM-SCREEN = SCR-BENCH OR SM-SCREEN = SCR-CONTAINER
             CALL "MENU-POINTER" USING CLIENT-STATE
         END-IF
         IF SM-SCREEN = SCR-CONTAINER
             CALL "MENU-EXTRA-INPUT" USING CLIENT-STATE
         END-IF
     END-IF
*>   The connections, never waiting (what this frame queued goes out now).
     CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-NET
     IF SM-SCREEN = SCR-SERVER-LIST
         CALL "SERVER-LIST-PING" USING CLIENT-STATE
     END-IF
     PERFORM VARYING WS-CONN FROM 1 BY 1 UNTIL WS-CONN > 2
         IF CN-PHASE(WS-CONN) NOT = PH-NONE
             CALL "NET-PUMP" USING CLIENT-STATE WS-CONN
         END-IF
     END-PERFORM
     CALL "PACKS-PUMP" USING CLIENT-STATE
*>   Daylight (SKY-UPDATE) is a draw-time uniform (SUBMIT-FRAME, cc_vk_daylight): no section is meshed again.
     CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-WORLD
*>   The pictures per lighting mode (light-shots.cob): the clocks held still before the sky reads them, the render list cut down to the scene after it is built.
     CALL "LIGHT-SHOTS" USING CLIENT-STATE
     CALL "SKY-UPDATE" USING CLIENT-STATE
     CALL "DIMFX-ENV" USING CLIENT-STATE
     CALL "ANIM-TICK" USING CLIENT-STATE CL-NOW-MS
     CALL "MESH-DIRTY" USING CLIENT-STATE WS-BUDGET
     CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-UI
     CALL "SCREEN-BUILD" USING CLIENT-STATE
     CALL "UI-RENDER" USING CLIENT-STATE
     CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-RENDER-LIST
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     CALL "LIGHT-SHOTS-STILL" USING CLIENT-STATE
     GOBACK.
 END PROGRAM CL-STEP.
