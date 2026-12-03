*> Acceptance test of CC-0130 (a boat floats at its waterline) and CC-0131 (the player boards, steers and leaves a boat), client side, through the
*> real core (a hosted superflat world of the standard content set, joined over the memory connection; no test double).
*> A 9 x 9 pool of water sources replaces the top layer of the ground in front of the player; an oak boat is summoned over it, 3 blocks ahead.
*> docs/protocol/44-8 sections 3.4 and 12.1: in still water the boat rests with the waterline 0.365625 above its origin; a source is 8 / 9 high.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0131-BOARD-BOAT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY COREAPI.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0131".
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
     MOVE "acceptance CC-0131 Given a superflat world of the standard content set is open" TO TL-CASE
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
*>   The player at the pool's edge facing +Z, looking 31 degrees down (at the boat).
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 31"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-E(3) = WS-BZ + 3
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:oak_boat " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 100 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "oak_boat"
             MOVE WS-R TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0130 Given an oak boat is summoned over a pool of water Then the client has it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-ROW = 0
         STOP RUN
     END-IF
     MOVE EN-ID(WS-ROW) TO WS-BOAT-ID
*>   The resting place: the water's surface (the cell's floor + 8 / 9) less 0.365625.
     COMPUTE WS-REST = WS-GY - 1 + 8 / 9 - 0.365625
     MOVE "acceptance CC-0130 When 100 ticks have passed Then the boat rests with the water's surface 0.365625 above its origin (to 0.01)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(EN-Y(WS-ROW) - WS-REST) < 0.01
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "acceptance CC-0131 Given I stand at the water's edge and look at the boat Then the boat is my target" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF TG-ENTITY-HIT = 1 AND TG-ENTITY = WS-BOAT-ID
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO IN-CAPTURED
     CALL "TEST-RIGHT" USING CLIENT-STATE
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0131 When I use the boat Then I ride it (Set Passengers names me)" TO TL-CASE
     MOVE WS-BOAT-ID TO TL-EXPECTED-N
     MOVE PL-VEHICLE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0131 Then I sit on its seat: at the boat's place, 0.1875 - 0.6 above its origin (to 0.001)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(PL-X - EN-X(WS-ROW)) < 0.001 AND FUNCTION ABS(PL-Z - EN-Z(WS-ROW)) < 0.001
             AND FUNCTION ABS(PL-Y - EN-Y(WS-ROW) + 0.4125) < 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Forward for 40 ticks: the boat's speed tends to 0.4 a tick (44-8 section 12.1), 12.2 blocks in 40 ticks from rest; the pool ends 6 blocks ahead.
     MOVE EN-X(WS-ROW) TO WS-X0
     MOVE EN-Z(WS-ROW) TO WS-Z0
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-DOWN
     MOVE 14 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-UP
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-D = EN-Z(WS-ROW) - WS-Z0
     MOVE "acceptance CC-0131 When I hold forward for 15 ticks Then the boat has moved more than 2 blocks the way it faces and I am on its seat" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-D > 2 AND FUNCTION ABS(PL-Z - EN-Z(WS-ROW)) < 0.001 AND FUNCTION ABS(PL-X - EN-X(WS-ROW)) < 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Right for 6 ticks: deltaRotation grows by 1 a tick and decays by 0.9 (44-8 section 3.5): 13.1 degrees after the 5 ticks that see the key.
     MOVE EN-YAW(WS-ROW) TO WS-YAW0
     MOVE PL-YAW TO WS-PYAW0
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-D WS-DOWN
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-D WS-UP
     MOVE "acceptance CC-0131 When I hold right for 6 ticks Then the boat has turned more than 10 degrees to the right and my view has turned with it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF EN-YAW(WS-ROW) - WS-YAW0 > 10 AND FUNCTION ABS((PL-YAW - WS-PYAW0) - (EN-YAW(WS-ROW) - WS-YAW0)) < 0.01
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
*>   The core's own place of the player, asked through its console: on the seat of the boat it was told of (Move Vehicle), where this client has the boat.
     MOVE Z"data get entity Alice Pos[0] 1000" TO WS-QUERY
     PERFORM ASK-CORE
     MOVE WS-ANSWER TO WS-CORE-X
     MOVE Z"data get entity Alice Pos[2] 1000" TO WS-QUERY
     PERFORM ASK-CORE
     MOVE WS-ANSWER TO WS-CORE-Z
     MOVE "acceptance CC-0131 Then the core has me on the seat of the boat where I steered it (to 0.1), more than 4 blocks from where I boarded" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(WS-CORE-X - EN-X(WS-ROW)) < 0.1 AND FUNCTION ABS(WS-CORE-Z - EN-Z(WS-ROW)) < 0.1 AND WS-CORE-Z - WS-Z0 > 4
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Sneak: the ride ends.
     PERFORM LEAVE-BOAT
     MOVE "acceptance CC-0131 When I press sneak Then I ride nothing" TO TL-CASE
     MOVE -1 TO TL-EXPECTED-N
     MOVE PL-VEHICLE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The dismount location (44-8 section 16.10): I look along the boat (17.8 degrees), the point 1.2722768 that way is over the pool's water,
*>   so the base vehicle location: the top of the boat's box.
     MOVE "acceptance CC-0131 Given the place 1.27 blocks the way I look is over water When the ride ends Then I am on top of the boat's box (0.5625 above its origin)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(WS-LEFT-X - EN-X(WS-ROW)) < 0.05 AND FUNCTION ABS(WS-LEFT-Z - EN-Z(WS-ROW)) < 0.05
             AND FUNCTION ABS(WS-LEFT-Y - EN-Y(WS-ROW) - 0.5625) < 0.01
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A boat on the grass beside the pool: on land the drag is the ground's friction (0.6 for grass, 44-8 section 3.4), so forward tends to 0.1 a tick.
     COMPUTE WS-E(1) = WS-BX - 6
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 34"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-E(3) = WS-BZ + 2
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:birch_boat " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "birch_boat"
             MOVE WS-R TO WS-ROW
         END-IF
     END-PERFORM
     IF WS-ROW = 0
         MOVE 1 TO WS-ROW
     END-IF
     CALL "TEST-RIGHT" USING CLIENT-STATE
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0131 Given a boat stands on the grass When I use it Then I ride it" TO TL-CASE
     MOVE EN-ID(WS-ROW) TO TL-EXPECTED-N
     MOVE PL-VEHICLE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE EN-Z(WS-ROW) TO WS-Z0
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-DOWN
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-UP
     MOVE 10 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE Z"data get entity Alice Pos[2] 1000" TO WS-QUERY
     PERFORM ASK-CORE
     COMPUTE WS-D = EN-Z(WS-ROW) - WS-Z0
     MOVE "acceptance CC-0131 When I hold forward for 11 ticks Then the boat has moved between 0.5 and 1.2 blocks, stands on the ground, and the core has me there" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-D > 0.5 AND WS-D < 1.2 AND FUNCTION ABS(EN-Y(WS-ROW) - WS-GY) < 0.001 AND FUNCTION ABS(WS-ANSWER - EN-Z(WS-ROW)) < 0.1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   On land: I look along +Z (yaw 0), the point 1.2722768 ahead is air over grass: I stand there, on the ground.
     PERFORM LEAVE-BOAT
     MOVE "acceptance CC-0131 Given the place 1.27 blocks the way I look is free ground When the ride ends Then I stand there, on the ground" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-VEHICLE = -1 AND FUNCTION ABS(WS-LEFT-X - EN-X(WS-ROW)) < 0.01 AND FUNCTION ABS(WS-LEFT-Z - EN-Z(WS-ROW) - 1.2722768) < 0.01
             AND FUNCTION ABS(WS-LEFT-Y - WS-GY) < 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE Z"data get entity Alice Pos[2] 1000" TO WS-QUERY
     PERFORM ASK-CORE
     MOVE "acceptance CC-0131 Then 5 ticks later I still stand there and so has me the core (to 0.01)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(PL-Z - WS-LEFT-Z) < 0.01 AND FUNCTION ABS(PL-Y - WS-GY) < 0.001 AND FUNCTION ABS(WS-ANSWER - PL-Z) < 0.01
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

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
 END PROGRAM ACC-CC0131-BOARD-BOAT.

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
