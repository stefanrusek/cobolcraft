*> Acceptance test of CC-0134 (a boat is a solid entity that a player stands on), client side, through the real core (a hosted superflat world of
*> the standard content set, joined over the memory connection). docs/protocol/59 section 8.5: a boat is a collider of a player's move unless the
*> player rides it; a move stopped from below by its box sets the ground flag; the step-up takes the top of its box as a height (0.5625 is within
*> the step height 0.6). 44-8 section 16.10: a player who leaves a boat over water is put on top of the boat's box, and now stays there.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0134-STAND-ON-BOAT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY COREAPI.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0134".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Boat".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Boat".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-JOINED              BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-T                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 6 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-REASON              PIC X(64) VALUE Z"multiplayer.disconnect.server_shutdown".
 01 WS-REST                FLOAT-LONG.
 01 WS-KEY-W               BINARY-LONG VALUE CC-KEY-W.
 01 WS-KEY-SHIFT           BINARY-LONG VALUE CC-KEY-LEFT-SHIFT.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-BOAT-ID             BINARY-LONG.
 01 WS-X0                  FLOAT-LONG.
 01 WS-Z0                  FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-LEFT-X              FLOAT-LONG.
 01 WS-LEFT-Y              FLOAT-LONG.
 01 WS-LEFT-Z              FLOAT-LONG.
 01 WS-QUERY               PIC X(257).
 01 WS-AREA                PIC X(4096).
 01 WS-ANSWER              FLOAT-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-LEN                 BINARY-LONG.
 01 WS-NUMBER              PIC X(40).
 01 WS-CORE-X              FLOAT-LONG.
 01 WS-CORE-Z              FLOAT-LONG.
 01 WS-YAW0                FLOAT-LONG.
 01 WS-PYAW0               FLOAT-LONG.
 01 WS-KEY-D               BINARY-LONG VALUE CC-KEY-D.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-MAX-Y               FLOAT-LONG.
 01 WS-MIN-Y               FLOAT-LONG.
 01 WS-KIND                PIC X(24).
 01 WS-CORE-Y              FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0134 Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE Z"time set noon" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The pool: the top layer of the ground, x - 4 to x + 4, z + 2 to z + 10.
     COMPUTE WS-E(1) = WS-BX - 4
     COMPUTE WS-E(2) = WS-GY - 1
     COMPUTE WS-E(3) = WS-BZ + 2
     COMPUTE WS-E(4) = WS-BX + 4
     COMPUTE WS-E(5) = WS-BZ + 10
     MOVE LOW-VALUES TO WS-LINE
     STRING "fill " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " "
         FUNCTION TRIM(WS-E(4)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(5)) " minecraft:water"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
*>   The game mode survival: the fall of a creative player is not at issue, and the core checks a survival player's ground claims.
     MOVE Z"gamemode survival Alice" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE Z"gamerule fall_damage false" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE

*>   1. A boat floats on the pool; I am put 2 blocks above its middle and fall onto it.
     MOVE "oak_boat" TO WS-KIND
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 6
     PERFORM SUMMON-BOAT
     MOVE 100 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM FIND-BOAT
     COMPUTE WS-E(2) = WS-GY + 2
     PERFORM PLACE-PLAYER
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-TOP = EN-Y(WS-ROW) + 0.5625
     MOVE "acceptance CC-0134 Given a boat floats on water When I fall onto it from 2 blocks above Then I stand on top of its box, on the ground" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(PL-Y - WS-TOP) < 0.01 AND PL-ON-GROUND = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE Z"data get entity Alice Pos[1] 1000" TO WS-QUERY
     PERFORM ASK-CORE
     MOVE WS-ANSWER TO WS-CORE-Y
     MOVE Z"data get entity Alice OnGround" TO WS-QUERY
     PERFORM ASK-CORE
     MOVE "acceptance CC-0134 Then the core has me there too, on the ground (its y within 0.01 of the boat's top; OnGround 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(WS-CORE-Y - WS-TOP) < 0.01 AND FUNCTION ABS(WS-ANSWER * 1000 - 1) < 0.01
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   2. I board that boat and leave it at once: the place 1.27 blocks ahead is over water, so I am put on top of the boat's box, and stay.
     COMPUTE WS-E(2) = WS-GY
     COMPUTE WS-E(3) = WS-BZ + 3
     MOVE Z"kill @e[type=minecraft:oak_boat]" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     PERFORM SUMMON-BOAT
     MOVE WS-BZ TO WS-E(3)
     PERFORM PLACE-PLAYER
     MOVE 100 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM FIND-BOAT
     MOVE 1 TO IN-CAPTURED
     CALL "TEST-RIGHT" USING CLIENT-STATE
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM LEAVE-BOAT
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-TOP = EN-Y(WS-ROW) + 0.5625
     MOVE "acceptance CC-0134 Given I rode a boat on water When I leave it Then 20 ticks later I still stand on top of its box, on the ground, and ride nothing" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-VEHICLE = -1 AND FUNCTION ABS(PL-Y - WS-TOP) < 0.01 AND PL-ON-GROUND = 1 AND FUNCTION ABS(PL-Z - EN-Z(WS-ROW)) < 0.3
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   3. A boat on the grass: I walk into its side and step up onto it (its top is 0.5625 above the ground, within the step height 0.6).
     MOVE Z"kill @e[type=minecraft:oak_boat]" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE "birch_boat" TO WS-KIND
     COMPUTE WS-E(1) = WS-BX - 7
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 3
     PERFORM SUMMON-BOAT
     MOVE WS-BZ TO WS-E(3)
     PERFORM PLACE-PLAYER
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     PERFORM FIND-BOAT
     MOVE WS-GY TO WS-MAX-Y WS-MIN-Y
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-DOWN
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 60 OR PL-Z > EN-Z(WS-ROW)
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         COMPUTE WS-MAX-Y = FUNCTION MAX(WS-MAX-Y, PL-Y)
         COMPUTE WS-MIN-Y = FUNCTION MIN(WS-MIN-Y, PL-Y)
     END-PERFORM
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-UP
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE Z"data get entity Alice Pos[1] 1000" TO WS-QUERY
     PERFORM ASK-CORE
     MOVE "acceptance CC-0134 Given a boat stands on the ground When I walk into its side Then I step up onto it and stand over its middle, 0.5625 above the ground, and so has me the core" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-Z > EN-Z(WS-ROW) AND FUNCTION ABS(PL-Y - WS-GY - 0.5625) < 0.001 AND FUNCTION ABS(WS-MAX-Y - WS-GY - 0.5625) < 0.001
             AND FUNCTION ABS(WS-MIN-Y - WS-GY) < 0.001 AND PL-ON-GROUND = 1 AND FUNCTION ABS(WS-ANSWER - PL-Y) < 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 SUMMON-BOAT.
*>   A boat of the kind WS-KIND at the middle of the cell WS-E(1), WS-E(3), at the height WS-E(2).
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:" FUNCTION TRIM(WS-KIND) " " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE.

 PLACE-PLAYER.
*>   The player at the middle of the cell WS-E(1), WS-E(3), at the height WS-E(2), facing +Z, looking 31 degrees down.
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 31"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE.

 FIND-BOAT.
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = WS-KIND
             MOVE WS-R TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0134 the client has the summoned boat" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-ROW = 0
         STOP RUN
     END-IF.

 LEAVE-BOAT.
*>   Sneak down, a tick at a time until the ride has ended (10 at most), sneak up: WS-LEFT-* is where the player is at the end of the step that ended it.
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-SHIFT WS-DOWN
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 10 OR PL-VEHICLE = -1
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     END-PERFORM
     MOVE PL-X TO WS-LEFT-X
     MOVE PL-Y TO WS-LEFT-Y
     MOVE PL-Z TO WS-LEFT-Z
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-SHIFT WS-UP.

 ASK-CORE.
*>   The number at the end of the console's reply to WS-QUERY ("... is <n>"), over 1000; the lines waiting before it are dropped.
     MOVE 1 TO CB-LENGTH
     PERFORM UNTIL CB-LENGTH = 0
         SET CB-ADDR TO ADDRESS OF WS-AREA
         MOVE 4096 TO CB-CAPACITY
         MOVE 0 TO CB-LENGTH
         CALL "CORE-CONSOLE-DRAIN" USING CORE-BUFFER
     END-PERFORM
     CALL "CORE-CONSOLE" USING WS-QUERY
     MOVE SPACES TO WS-AREA
     SET CB-ADDR TO ADDRESS OF WS-AREA
     MOVE 4096 TO CB-CAPACITY
     MOVE 0 TO CB-LENGTH
     CALL "CORE-CONSOLE-DRAIN" USING CORE-BUFFER
     MOVE 0 TO WS-ANSWER WS-AT
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > CB-LENGTH - 3
         IF WS-AREA(WS-T:4) = " is "
             COMPUTE WS-AT = WS-T + 4
         END-IF
     END-PERFORM
     IF WS-AT > 0 AND WS-AT <= CB-LENGTH
         COMPUTE WS-LEN = CB-LENGTH - WS-AT + 1
         MOVE SPACES TO WS-NUMBER
         MOVE WS-AREA(WS-AT:WS-LEN) TO WS-NUMBER
         INSPECT WS-NUMBER REPLACING ALL X"0A" BY SPACE
         COMPUTE WS-ANSWER = FUNCTION NUMVAL(WS-NUMBER) / 1000
     END-IF.
 END PROGRAM ACC-CC0134-STAND-ON-BOAT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-RIGHT.
*> USING CLIENT-STATE: a press and a release of the right mouse button, one frame of 1 ms each.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CCSHIM.
 01 WS-EVENT.
    05 WS-KIND             BINARY-LONG.
    05 WS-A                BINARY-LONG.
    05 WS-B                BINARY-LONG.
    05 WS-C                BINARY-LONG.
    05 WS-X                FLOAT-SHORT.
    05 WS-Y                FLOAT-SHORT.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-MS                  BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     INITIALIZE WS-EVENT
     MOVE CC-EV-BUTTON-DOWN TO WS-KIND
     MOVE CC-BUTTON-RIGHT TO WS-A
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     MOVE CC-EV-BUTTON-UP TO WS-KIND
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENT WS-ONE WS-MS
     GOBACK.
 END PROGRAM TEST-RIGHT.
 COPY CLTEST.
