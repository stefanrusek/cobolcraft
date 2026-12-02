*> Convergence acceptance test of feature 003, scenario US1-13 and success criterion SC-004 (specs/003-vanilla-movement/spec.md;
*> contracts/player-motion-wire.md section 3; gap T2, research R20): a joined Player goes through a course with every way of
*> moving against the core, once over the in-memory connection (Alice, the host of a single-player world) and once over a
*> network connection (Bobby, a guest of the same world opened to others, over loopback TCP). The world is a new superflat
*> world made from the generated vanilla packs (CC_GENERATED_DIR; a failing case without them); the floor's top is y -60.
*> Each part of the course starts with a teleport command (a teleport is no movement correction); from there to the end of
*> the part the core must answer no Player Position, except the lift of the trampled farmland, and close no connection, and
*> the core's accepted position must be the client's. In sprint flight over chunks not yet loaded the Player must not stop.
*> The course, one lane per part (x = 20 + 6 n, toward +z): walk, sprint, sprint jump, sneak; ice; a ladder; water (wade,
*> rise, swim); soul sand; honey; cobweb, scaffolding and powder snow with shift changing; a plain, a slime and a honey
*> piston; trampled farmland; lava; flight and sprint flight; a shulker box.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-NO-PULLBACK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONVH.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-DIR                 PIC X(64) VALUE "build/conv-f3us1-no-pullback".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 28.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-FOLDER              PIC X(80) VALUE "NoPullback".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 10.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-ALICE               BINARY-LONG.
 01 WS-BOBBY               BINARY-LONG.
 01 WS-WHO                 BINARY-LONG.
 01 WS-WHO-NAME            PIC X(16).
 01 WS-KIND                PIC X(8).
 01 WS-JOINED              BINARY-LONG.
 01 WS-DIR-ENV             PIC X(1024).
 01 WS-FILE                PIC X(1100).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-LINE                PIC X(64).
 01 WS-LINE-LENGTH         BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-W                   BINARY-LONG VALUE CC-KEY-W.
 01 WS-CTRL                BINARY-LONG VALUE CC-KEY-LEFT-CONTROL.
 01 WS-SPACE               BINARY-LONG VALUE CC-KEY-SPACE.
 01 WS-SHIFT               BINARY-LONG VALUE CC-KEY-LEFT-SHIFT.
 01 WS-ESCAPE              BINARY-LONG VALUE CC-KEY-ESCAPE.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-BUTTON              BINARY-LONG VALUE CC-BUTTON-RIGHT.
 01 WS-BDOWN               BINARY-LONG VALUE CC-EV-BUTTON-DOWN.
 01 WS-BUP                 BINARY-LONG VALUE CC-EV-BUTTON-UP.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160).
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-X2                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-Y2                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-Z2                  BINARY-LONG.
 01 WS-TP0                 BINARY-LONG.
 01 WS-TP1                 BINARY-LONG.
 01 WS-SX                  FLOAT-LONG.
 01 WS-SY                  FLOAT-LONG.
 01 WS-SZ                  FLOAT-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
*> One part of the course.
 01 WS-SEG                 PIC X(40).
 01 WS-START               PIC X(32).
 01 WS-K1                  BINARY-LONG.
 01 WS-K2                  BINARY-LONG.
 01 WS-K3                  BINARY-LONG.
 01 WS-TOGGLE              BINARY-LONG.
 01 WS-SHIFT-NOW           BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-EXTRA               BINARY-LONG.
 01 WS-MIN-DZ              FLOAT-LONG.
 01 WS-POWER               BINARY-LONG.
 01 WS-PX                  BINARY-LONG.
 01 WS-PY                  BINARY-LONG.
 01 WS-PZ                  BINARY-LONG.
 01 WS-Z0                  FLOAT-LONG.
 01 WS-ZPREV               FLOAT-LONG.
 01 WS-MIN-STEP            FLOAT-LONG.
 01 WS-DIFF                FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     MOVE SPACES TO WS-DIR-ENV
     ACCEPT WS-DIR-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-DIR-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-DIR-ENV
     END-IF
     MOVE SPACES TO WS-FILE
     STRING FUNCTION TRIM(WS-DIR-ENV TRAILING) "/vanilla-data/pack.mcmeta" X"00" DELIMITED BY SIZE INTO WS-FILE
     CALL "CBL_CHECK_FILE_EXIST" USING WS-FILE WS-FILE-INFO
     IF RETURN-CODE NOT = 0
         MOVE "acceptance US1-13: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     CALL "CV-INIT" USING CONVH WS-DIR WS-DIR-LENGTH
     CALL "CV-CLIENT-ADD" USING CONVH WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE "Bobby" TO WS-NAME
     CALL "CV-CLIENT-ADD" USING CONVH WS-NAME WS-NAME-LENGTH WS-BOBBY
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-I)
         MOVE SPACES TO CL-GENERATED-DIR
         MOVE WS-DIR-ENV TO CL-GENERATED-DIR
         MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-DIR-ENV TRAILING)) TO CL-GENERATED-DIR-LENGTH
         CALL "PACKS-RELOAD" USING CLIENT-STATE
     END-PERFORM
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "CV-HOST-OPEN" USING CONVH WS-ALICE WS-FOLDER WS-FOLDER-LENGTH WS-MODE
     CALL "CV-UNTIL-PLAY" USING CONVH WS-ALICE WS-JOINED
     MOVE "acceptance US1-13: given the generated packs when the world is made then the host is in play" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The in-memory connection.
     MOVE WS-ALICE TO WS-WHO
     MOVE "Alice" TO WS-WHO-NAME
     MOVE "memory" TO WS-KIND
     PERFORM COURSE

*>   The network connection: the world is opened to others; Bobby joins over loopback TCP.
     CALL "CV-KEY" USING CONVH WS-ALICE WS-ESCAPE
     MOVE 5 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     MOVE "/tp Alice 0.5 -60 -20.5" TO WS-LINE
     MOVE 23 TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE 0 TO SP-GUEST-MODE
     MOVE 1 TO SP-GUEST-OPERATOR
     CALL "SP-OPEN-OTHERS" USING CLIENT-STATE
     CALL "CV-JOIN" USING CONVH WS-BOBBY SP-PORT
     CALL "CV-UNTIL-PLAY" USING CONVH WS-BOBBY WS-JOINED
     MOVE "acceptance US1-13: given the world opened to others when Bobby joins over the network then he is in play" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     MOVE WS-BOBBY TO WS-WHO
     MOVE "Bobby" TO WS-WHO-NAME
     MOVE "network" TO WS-KIND
     PERFORM COURSE
     STOP RUN.

*> The whole course for the Player WS-WHO (WS-WHO-NAME, connection kind WS-KIND).
 COURSE.
     PERFORM BUILD-COURSE
     MOVE "survival" TO WS-KEY
     PERFORM SET-MODE
     PERFORM CLEAR-SEG
     MOVE "walk" TO WS-SEG
     MOVE "20.5 -60 2.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE 30 TO WS-TICKS
     MOVE 5 TO WS-MIN-DZ
     PERFORM RUN-SEG
     MOVE "sprint" TO WS-SEG
     MOVE WS-CTRL TO WS-K2
     MOVE 7 TO WS-MIN-DZ
     PERFORM RUN-SEG
     MOVE "sprint jump" TO WS-SEG
     MOVE WS-SPACE TO WS-K3
     MOVE 8 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "sneak" TO WS-SEG
     MOVE "20.5 -60 2.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE WS-SHIFT TO WS-K2
     MOVE 30 TO WS-TICKS
     MOVE 1.5 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "ice" TO WS-SEG
     MOVE "26.5 -60 2.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE 40 TO WS-TICKS
     MOVE 4 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "climb a ladder" TO WS-SEG
     MOVE "32.5 -60 5.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE 60 TO WS-TICKS
     MOVE 1 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "water, wading" TO WS-SEG
     MOVE "38.5 -60 4.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE 25 TO WS-TICKS
     MOVE 1 TO WS-MIN-DZ
     PERFORM RUN-SEG
     MOVE "water, rising" TO WS-SEG
     MOVE WS-SPACE TO WS-K1
     MOVE 20 TO WS-TICKS
     MOVE 0 TO WS-MIN-DZ
     PERFORM RUN-SEG
     MOVE "water, swimming" TO WS-SEG
     MOVE WS-CTRL TO WS-K1
     MOVE WS-W TO WS-K2
     MOVE 25 TO WS-TICKS
     MOVE 1 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "soul sand" TO WS-SEG
     MOVE "44.5 -60 2.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE 40 TO WS-TICKS
     MOVE 3 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "honey" TO WS-SEG
     MOVE "50.5 -60 2.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE WS-SPACE TO WS-K2
     MOVE 50 TO WS-TICKS
     MOVE 2 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "cobweb, shift changing" TO WS-SEG
     MOVE "56.5 -60 3.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE 1 TO WS-TOGGLE
     MOVE 60 TO WS-TICKS
     MOVE 1 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "scaffolding, shift changing" TO WS-SEG
     MOVE "62.5 -57 6.5" TO WS-START
     MOVE 1 TO WS-TOGGLE
     MOVE 40 TO WS-TICKS
     PERFORM RUN-SEG
     MOVE "scaffolding, climbing" TO WS-SEG
     MOVE 0 TO WS-TOGGLE
     MOVE WS-SPACE TO WS-K1
     MOVE 30 TO WS-TICKS
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "powder snow, shift changing" TO WS-SEG
     MOVE "68.5 -60 3.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE 1 TO WS-TOGGLE
     MOVE 60 TO WS-TICKS
     MOVE 1 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "a plain piston" TO WS-SEG
     MOVE "72.3 -60 30.5" TO WS-START
     MOVE 1 TO WS-POWER
     MOVE 69 TO WS-PX
     MOVE -60 TO WS-PY
     MOVE 30 TO WS-PZ
     MOVE 20 TO WS-TICKS
     PERFORM RUN-SEG
     MOVE "a slime piston" TO WS-SEG
     MOVE "76.5 -58 30.5" TO WS-START
     MOVE 76 TO WS-PX
     MOVE -61 TO WS-PY
     MOVE 40 TO WS-TICKS
     PERFORM RUN-SEG
     MOVE "a honey piston" TO WS-SEG
     MOVE "71.5 -58.0625 34.5" TO WS-START
     MOVE 69 TO WS-PX
     MOVE -59 TO WS-PY
     MOVE 34 TO WS-PZ
     MOVE 20 TO WS-TICKS
     PERFORM RUN-SEG
     PERFORM CLEAR-SEG
     MOVE "trampled farmland" TO WS-SEG
*>   A fall of 5 blocks (the trample is certain; 2 damage): the landing comes after the count of the part has started.
     MOVE "86.5 -55.0625 31.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE 30 TO WS-TICKS
     MOVE 1 TO WS-EXTRA
     MOVE 1 TO WS-MIN-DZ
     PERFORM RUN-SEG
     MOVE "creative" TO WS-KEY
     PERFORM SET-MODE
     PERFORM CLEAR-SEG
     MOVE "lava" TO WS-SEG
     MOVE "92.5 -60 4.5" TO WS-START
     MOVE WS-W TO WS-K1
     MOVE WS-SPACE TO WS-K2
     MOVE 40 TO WS-TICKS
     MOVE 0.5 TO WS-MIN-DZ
     PERFORM RUN-SEG
     PERFORM FLIGHT
     MOVE "survival" TO WS-KEY
     PERFORM SET-MODE
     PERFORM SHULKER
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
     CALL "NPB-ALIVE" USING WS-WHO-NAME WS-N
     MOVE SPACES TO TL-CASE
     STRING "acceptance US1-13 " FUNCTION TRIM(WS-KIND) ": given the whole course then the Player is alive and in play (no disconnect)"
         DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N = 1 AND CN-PHASE(CONN-GAME) = PH-PLAY AND PL-LOADED = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 CLEAR-SEG.
     MOVE 0 TO WS-K1 WS-K2 WS-K3 WS-TOGGLE WS-EXTRA WS-POWER
     MOVE 0 TO WS-MIN-DZ.

*> One part: the teleport to WS-START, then WS-TICKS ticks with the keys WS-K1 to WS-K3 held (shift changing every 5 ticks
*> with WS-TOGGLE; a redstone block set at (WS-PX, WS-PY, WS-PZ) first with WS-POWER), then 12 ticks without a key.
 RUN-SEG.
     MOVE SPACES TO WS-LINE
     STRING "/tp " FUNCTION TRIM(WS-WHO-NAME) " " FUNCTION TRIM(WS-START) DELIMITED BY SIZE INTO WS-LINE
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-LINE)) TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
     MOVE 0 TO PL-YAW PL-PITCH
     MOVE PL-Z TO WS-Z0
     CALL "NPB-TELEPORTS" USING WS-WHO-NAME WS-TP0
     IF WS-POWER = 1
         MOVE "redstone_block" TO WS-KEY
         MOVE SPACES TO WS-PAIRS
         CALL "NPB-PUT" USING WS-KEY WS-PAIRS WS-PX WS-PY WS-PZ
     END-IF
     IF WS-K1 NOT = 0
         CALL "CV-KEY-SET" USING CONVH WS-WHO WS-K1 WS-DOWN
     END-IF
     IF WS-K2 NOT = 0
         CALL "CV-KEY-SET" USING CONVH WS-WHO WS-K2 WS-DOWN
     END-IF
     IF WS-K3 NOT = 0
         CALL "CV-KEY-SET" USING CONVH WS-WHO WS-K3 WS-DOWN
     END-IF
     MOVE 0 TO WS-SHIFT-NOW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-TICKS
         IF WS-TOGGLE = 1 AND FUNCTION MOD(WS-I, 5) = 0
             IF WS-SHIFT-NOW = 0
                 CALL "CV-KEY-SET" USING CONVH WS-WHO WS-SHIFT WS-DOWN
                 MOVE 1 TO WS-SHIFT-NOW
             ELSE
                 CALL "CV-KEY-SET" USING CONVH WS-WHO WS-SHIFT WS-UP
                 MOVE 0 TO WS-SHIFT-NOW
             END-IF
         ELSE
             CALL "CV-STEPS" USING CONVH WS-ONE
         END-IF
     END-PERFORM
     IF WS-SHIFT-NOW = 1
         CALL "CV-KEY-SET" USING CONVH WS-WHO WS-SHIFT WS-UP
     END-IF
     IF WS-K3 NOT = 0
         CALL "CV-KEY-SET" USING CONVH WS-WHO WS-K3 WS-UP
     END-IF
     IF WS-K2 NOT = 0
         CALL "CV-KEY-SET" USING CONVH WS-WHO WS-K2 WS-UP
     END-IF
     IF WS-K1 NOT = 0
         CALL "CV-KEY-SET" USING CONVH WS-WHO WS-K1 WS-UP
     END-IF
     MOVE 12 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     PERFORM CHECK-SEG.

*> The checks of a part: Player Position packets since its start, the accepted position, the advance, the connection.
 CHECK-SEG.
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
     CALL "NPB-TELEPORTS" USING WS-WHO-NAME WS-TP1
     MOVE SPACES TO TL-CASE
     STRING "acceptance US1-13 " FUNCTION TRIM(WS-KIND) ": " FUNCTION TRIM(WS-SEG)
         ": Player Position packets after the teleport to the start (1 for the lift of the farmland, else 0)" DELIMITED BY SIZE INTO TL-CASE
     MOVE WS-EXTRA TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-TP1 - WS-TP0
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "NPB-POS" USING WS-WHO-NAME WS-SX WS-SY WS-SZ
     COMPUTE WS-DIFF = FUNCTION ABS(WS-SX - PL-X) + FUNCTION ABS(WS-SY - PL-Y) + FUNCTION ABS(WS-SZ - PL-Z)
     MOVE SPACES TO TL-CASE
     STRING "acceptance US1-13 " FUNCTION TRIM(WS-KIND) ": " FUNCTION TRIM(WS-SEG)
         ": the core's accepted position is within 0.3 of the client's (observed: the distance in thousandths when it is not)"
         DELIMITED BY SIZE INTO TL-CASE
     MOVE 0 TO TL-EXPECTED-N TL-OBSERVED-N
     IF WS-DIFF > 0.3
         COMPUTE TL-OBSERVED-N ROUNDED = WS-DIFF * 1000
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-MIN-DZ > 0
         MOVE SPACES TO TL-CASE
         STRING "acceptance US1-13 " FUNCTION TRIM(WS-KIND) ": " FUNCTION TRIM(WS-SEG)
             ": the Player went along the lane (observed: the advance in thousandths when it is too short)" DELIMITED BY SIZE INTO TL-CASE
         MOVE 0 TO TL-EXPECTED-N TL-OBSERVED-N
         IF PL-Z - WS-Z0 < WS-MIN-DZ
             COMPUTE TL-OBSERVED-N ROUNDED = (PL-Z - WS-Z0) * 1000
             IF TL-OBSERVED-N = 0
                 MOVE -1 TO TL-OBSERVED-N
             END-IF
         END-IF
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-IF
     MOVE SPACES TO TL-CASE
     STRING "acceptance US1-13 " FUNCTION TRIM(WS-KIND) ": " FUNCTION TRIM(WS-SEG) ": the connection is still in play"
         DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF CN-PHASE(CONN-GAME) = PH-PLAY AND PL-LOADED = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> Flight and sprint flight (creative): the double tap, 40 ticks rising, 40 ticks forward, 200 ticks of sprint flight toward
*> +z over chunks the client has not yet (about 218 blocks); the shortest step of its last 150 ticks is kept.
 FLIGHT.
     PERFORM CLEAR-SEG
     MOVE "flight and sprint flight" TO WS-SEG
     MOVE SPACES TO WS-LINE
     STRING "/tp " FUNCTION TRIM(WS-WHO-NAME) " 100.5 -60 2.5" DELIMITED BY SIZE INTO WS-LINE
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-LINE)) TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
     MOVE 0 TO PL-YAW PL-PITCH
     MOVE PL-Z TO WS-Z0
     CALL "NPB-TELEPORTS" USING WS-WHO-NAME WS-TP0
     CALL "CV-KEY-SET" USING CONVH WS-WHO WS-SPACE WS-DOWN
     CALL "CV-KEY-SET" USING CONVH WS-WHO WS-SPACE WS-UP
     CALL "CV-KEY-SET" USING CONVH WS-WHO WS-SPACE WS-DOWN
     MOVE 40 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "CV-KEY-SET" USING CONVH WS-WHO WS-SPACE WS-UP
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
     MOVE SPACES TO TL-CASE
     STRING "acceptance US1-13 " FUNCTION TRIM(WS-KIND) ": flight: the double tap of jump makes the creative Player fly"
         DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-FLYING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CV-KEY-SET" USING CONVH WS-WHO WS-W WS-DOWN
     MOVE 40 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "CV-KEY-SET" USING CONVH WS-WHO WS-CTRL WS-DOWN
     MOVE 99 TO WS-MIN-STEP
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 200
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
         MOVE PL-Z TO WS-ZPREV
         CALL "CV-STEPS" USING CONVH WS-ONE
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
         IF WS-I > 50 AND PL-Z - WS-ZPREV < WS-MIN-STEP
             COMPUTE WS-MIN-STEP = PL-Z - WS-ZPREV
         END-IF
     END-PERFORM
     CALL "CV-KEY-SET" USING CONVH WS-WHO WS-CTRL WS-UP
     CALL "CV-KEY-SET" USING CONVH WS-WHO WS-W WS-UP
     MOVE 60 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     MOVE SPACES TO TL-CASE
     STRING "acceptance US1-13 " FUNCTION TRIM(WS-KIND) ": sprint flight over chunks not yet loaded: the Player does not stop "
         "(observed: the shortest step of the last 150 ticks in thousandths when it is under 1.0)" DELIMITED BY SIZE INTO TL-CASE
     MOVE 0 TO TL-EXPECTED-N TL-OBSERVED-N
     IF WS-MIN-STEP < 1.0
         COMPUTE TL-OBSERVED-N ROUNDED = WS-MIN-STEP * 1000
         IF TL-OBSERVED-N = 0
             MOVE -1 TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 150 TO WS-MIN-DZ
     PERFORM CHECK-SEG
     MOVE SPACES TO WS-LINE
     STRING "/tp " FUNCTION TRIM(WS-WHO-NAME) " 80.5 -59 30.5" DELIMITED BY SIZE INTO WS-LINE
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-LINE)) TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES.

*> The shulker box at (80, -60, 30): the Player stands on it (the teleport after the flight), looks down and opens it.
 SHULKER.
     PERFORM CLEAR-SEG
     MOVE "a shulker box" TO WS-SEG
     MOVE 20 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
     MOVE 0 TO PL-YAW
     MOVE 90 TO PL-PITCH
     MOVE PL-Z TO WS-Z0
     MOVE 2 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     CALL "NPB-TELEPORTS" USING WS-WHO-NAME WS-TP0
     CALL "CV-BUTTON-SET" USING CONVH WS-WHO WS-BUTTON WS-BDOWN
     CALL "CV-BUTTON-SET" USING CONVH WS-WHO WS-BUTTON WS-BUP
     MOVE 20 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-WHO)
     MOVE SPACES TO TL-CASE
     STRING "acceptance US1-13 " FUNCTION TRIM(WS-KIND) ": a shulker box: the lid lifts the Player half a block (y -58.5)"
         DELIMITED BY SIZE INTO TL-CASE
     MOVE -585000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM CHECK-SEG.

*> "/gamemode <WS-KEY> <name>" by the host, then 5 frames.
 SET-MODE.
     MOVE SPACES TO WS-LINE
     STRING "/gamemode " FUNCTION TRIM(WS-KEY) " " FUNCTION TRIM(WS-WHO-NAME) DELIMITED BY SIZE INTO WS-LINE
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-LINE)) TO WS-LINE-LENGTH
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 5 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES.

*> The blocks of the course (set again before each run: the pistons, the farmland and the shulker box are used up by a run).
 BUILD-COURSE.
     MOVE SPACES TO WS-PAIRS
*>   The pistons of the last run lose their power and draw back.
     MOVE "air" TO WS-KEY
     MOVE 69 TO WS-X1 WS-X2
     MOVE -60 TO WS-Y1
     MOVE -59 TO WS-Y2
     MOVE 30 TO WS-Z1
     MOVE 34 TO WS-Z2
     PERFORM FILL
     MOVE "dirt" TO WS-KEY
     MOVE 76 TO WS-X1 WS-X2
     MOVE -61 TO WS-Y1 WS-Y2
     MOVE 30 TO WS-Z1 WS-Z2
     PERFORM FILL
     MOVE 10 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES
     MOVE "air" TO WS-KEY
     MOVE 70 TO WS-X1
     MOVE 82 TO WS-X2
     MOVE -60 TO WS-Y1
     MOVE -56 TO WS-Y2
     MOVE 29 TO WS-Z1
     MOVE 35 TO WS-Z2
     PERFORM FILL
*>   Ice.
     MOVE "ice" TO WS-KEY
     MOVE 25 TO WS-X1
     MOVE 27 TO WS-X2
     MOVE -61 TO WS-Y1 WS-Y2
     MOVE 2 TO WS-Z1
     MOVE 24 TO WS-Z2
     PERFORM FILL
*>   The wall at z 8 with a ladder on its north side.
     MOVE "stone" TO WS-KEY
     MOVE 31 TO WS-X1
     MOVE 33 TO WS-X2
     MOVE -60 TO WS-Y1
     MOVE -57 TO WS-Y2
     MOVE 8 TO WS-Z1 WS-Z2
     PERFORM FILL
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PAIRS
     MOVE 32 TO WS-X1 WS-X2
     MOVE 7 TO WS-Z1 WS-Z2
     PERFORM FILL
     MOVE SPACES TO WS-PAIRS
*>   The basins: glass x 36 to 40 and 90 to 94, z 3 to 11, y -60 to -58; water and lava inside, 2 deep.
     MOVE 36 TO WS-X1
     MOVE "water" TO WS-KEY
     PERFORM BASIN
     MOVE 90 TO WS-X1
     MOVE "lava" TO WS-KEY
     PERFORM BASIN
*>   Soul sand and honey strips.
     MOVE "soul_sand" TO WS-KEY
     MOVE 43 TO WS-X1
     MOVE 45 TO WS-X2
     MOVE -61 TO WS-Y1 WS-Y2
     MOVE 4 TO WS-Z1
     MOVE 20 TO WS-Z2
     PERFORM FILL
     MOVE "honey_block" TO WS-KEY
     MOVE 49 TO WS-X1
     MOVE 51 TO WS-X2
     PERFORM FILL
*>   Cobweb, scaffolding, powder snow.
     MOVE "cobweb" TO WS-KEY
     MOVE 55 TO WS-X1
     MOVE 57 TO WS-X2
     MOVE -60 TO WS-Y1
     MOVE -59 TO WS-Y2
     MOVE 5 TO WS-Z1
     MOVE 6 TO WS-Z2
     PERFORM FILL
     MOVE "scaffolding" TO WS-KEY
     MOVE "bottom=false,distance=0,waterlogged=false" TO WS-PAIRS
     MOVE 62 TO WS-X1 WS-X2
     MOVE -60 TO WS-Y1
     MOVE -58 TO WS-Y2
     MOVE 6 TO WS-Z1 WS-Z2
     PERFORM FILL
     MOVE SPACES TO WS-PAIRS
     MOVE "powder_snow" TO WS-KEY
     MOVE 67 TO WS-X1
     MOVE 69 TO WS-X2
     MOVE -60 TO WS-Y1 WS-Y2
     MOVE 5 TO WS-Z1
     MOVE 7 TO WS-Z2
     PERFORM FILL
*>   The pistons: plain (70, -60, 30) east with a stone; slime (76, -60, 30) up with a slime block; honey (70, -59, 34) east
*>   with a honey block over air.
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     MOVE 70 TO WS-X
     MOVE -60 TO WS-Y
     MOVE 30 TO WS-Z
     PERFORM PUT-BLOCK
     MOVE -59 TO WS-Y
     MOVE 34 TO WS-Z
     PERFORM PUT-BLOCK
     MOVE "extended=false,facing=up" TO WS-PAIRS
     MOVE 76 TO WS-X
     MOVE -60 TO WS-Y
     MOVE 30 TO WS-Z
     PERFORM PUT-BLOCK
     MOVE SPACES TO WS-PAIRS
     MOVE "slime_block" TO WS-KEY
     MOVE -59 TO WS-Y
     PERFORM PUT-BLOCK
     MOVE "stone" TO WS-KEY
     MOVE 71 TO WS-X
     MOVE -60 TO WS-Y
     PERFORM PUT-BLOCK
     MOVE "honey_block" TO WS-KEY
     MOVE -59 TO WS-Y
     MOVE 34 TO WS-Z
     PERFORM PUT-BLOCK
*>   The shulker box and the farmland.
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PAIRS
     MOVE 80 TO WS-X
     MOVE -60 TO WS-Y
     MOVE 30 TO WS-Z
     PERFORM PUT-BLOCK
     MOVE "farmland" TO WS-KEY
     MOVE "moisture=7" TO WS-PAIRS
     MOVE 85 TO WS-X1
     MOVE 87 TO WS-X2
     MOVE -61 TO WS-Y1 WS-Y2
     MOVE 30 TO WS-Z1
     MOVE 44 TO WS-Z2
     PERFORM FILL
     MOVE SPACES TO WS-PAIRS
     MOVE 20 TO WS-FRAMES
     CALL "CV-STEPS" USING CONVH WS-FRAMES.

*> A glass basin from x WS-X1 (5 wide), z 3 to 11, y -60 to -58, with the fluid WS-KEY (sources) inside, 2 deep.
 BASIN.
     MOVE WS-KEY TO WS-SEG
     COMPUTE WS-X2 = WS-X1 + 4
     MOVE -60 TO WS-Y1
     MOVE -58 TO WS-Y2
     MOVE 3 TO WS-Z1
     MOVE 11 TO WS-Z2
     MOVE "glass" TO WS-KEY
     PERFORM FILL
     ADD 1 TO WS-X1
     SUBTRACT 1 FROM WS-X2
     MOVE 4 TO WS-Z1
     MOVE 10 TO WS-Z2
     MOVE "air" TO WS-KEY
     PERFORM FILL
     MOVE -59 TO WS-Y2
     MOVE WS-SEG TO WS-KEY
     MOVE "level=0" TO WS-PAIRS
     PERFORM FILL
     MOVE SPACES TO WS-PAIRS.

 FILL.
     PERFORM VARYING WS-X FROM WS-X1 BY 1 UNTIL WS-X > WS-X2
         PERFORM VARYING WS-Y FROM WS-Y1 BY 1 UNTIL WS-Y > WS-Y2
             PERFORM VARYING WS-Z FROM WS-Z1 BY 1 UNTIL WS-Z > WS-Z2
                 PERFORM PUT-BLOCK
             END-PERFORM
         END-PERFORM
     END-PERFORM.

 PUT-BLOCK.
     CALL "NPB-PUT" USING WS-KEY WS-PAIRS WS-X WS-Y WS-Z.
 END PROGRAM ACC-F3US1-NO-PULLBACK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. NPB-PUT.
*> USING key (PIC X(112)), pairs (PIC X(160)), x, y, z: the state of that block and properties is set in the dimension of the
*> core's first player (LEVEL-SET-BLOCK, flags 3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 3.
 01 WS-BUDGET              BINARY-LONG VALUE 512.
 01 WS-RESULT              BINARY-LONG.
 LINKAGE SECTION.
 01 L-KEY                  PIC X(112).
 01 L-PAIRS                PIC X(160).
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING L-KEY L-PAIRS L-X L-Y L-Z.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1
             CALL "BLOCKS-STATE-OF" USING L-KEY L-PAIRS WS-STATE
             CALL "LEVEL-SET-BLOCK" USING PL-DIM(WS-ROW) L-X L-Y L-Z WS-STATE WS-FLAGS WS-BUDGET WS-RESULT
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM NPB-PUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. NPB-TELEPORTS.
*> USING name (PIC X(16)), count out (BINARY-LONG): the teleport id the core last used on the connection of that player (the
*> number of Player Position packets it has sent there).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-NAME                 PIC X(16).
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-NAME L-COUNT.
     MOVE 0 TO L-COUNT
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1 AND PL-NAME(WS-ROW) = L-NAME
             MOVE CN-TELEPORT-ID(PL-CONN(WS-ROW)) TO L-COUNT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM NPB-TELEPORTS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. NPB-POS.
*> USING name (PIC X(16)), x, y, z out (FLOAT-LONG): the accepted position of that player in the core.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-NAME                 PIC X(16).
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 PROCEDURE DIVISION USING L-NAME L-X L-Y L-Z.
     MOVE 0 TO L-X L-Y L-Z
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1 AND PL-NAME(WS-ROW) = L-NAME
             MOVE PL-X(WS-ROW) TO L-X
             MOVE PL-Y(WS-ROW) TO L-Y
             MOVE PL-Z(WS-ROW) TO L-Z
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM NPB-POS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. NPB-ALIVE.
*> USING name (PIC X(16)), answer out (BINARY-LONG): 1 when that player is in the core and alive.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-NAME                 PIC X(16).
 01 L-ANSWER               BINARY-LONG.
 PROCEDURE DIVISION USING L-NAME L-ANSWER.
     MOVE 0 TO L-ANSWER
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 64
         IF PL-USED(WS-ROW) = 1 AND PL-NAME(WS-ROW) = L-NAME AND PL-STATE(WS-ROW) = PS-ALIVE
             MOVE 1 TO L-ANSWER
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM NPB-ALIVE.
