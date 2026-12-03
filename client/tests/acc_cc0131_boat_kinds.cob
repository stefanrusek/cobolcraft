*> Acceptance test of CC-0131 for the other boat kinds and the other ways a ride goes, client side, through the real core (a hosted superflat world of
*> the standard content set, joined over the memory connection). The pool and the player's place are those of acc_cc0131_board_boat.
*>   - A bamboo raft: the seat is 0.5 - 0.6 above the raft's origin (44-8 sections 3.6 and 16.2); boarding shows the overlay message mount.onboard (16.1).
*>   - The core's correction (16.5): the raft's row is put 12 blocks away in the replica, the client reports it, the core refuses the report
*>     (44-7 section 10.4.1 step 4) and answers with Move Vehicle; the client snaps the raft back.
*>   - A second passenger (16.6): the core cannot seat a second player here, so the Set Passengers that names another entity first and the player second
*>     is built with the protocol encoders and read by the client; the seat is 0.6 behind and the raft is not steered.
*>   - An oak chest boat: one seat, 0.15 towards the bow.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0131-BOAT-KINDS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY COREAPI.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0131k".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 25.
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
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-OTHER               BINARY-LONG VALUE 777777.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-KIND                PIC X(24).
 01 WS-OLD-Z               FLOAT-LONG.
 01 WS-OK                  BINARY-LONG.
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
     MOVE "acceptance CC-0131 kinds: Given a superflat world of the standard content set is open" TO TL-CASE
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
     PERFORM TO-EDGE

*>   The raft.
     MOVE "bamboo_raft" TO WS-KIND
     PERFORM SUMMON-AND-BOARD
     MOVE "acceptance CC-0131 kinds: Given a bamboo raft floats on the pool When I use it Then I ride it" TO TL-CASE
     MOVE EN-ID(WS-ROW) TO TL-EXPECTED-N
     MOVE PL-VEHICLE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0131 kinds: Then the overlay message of boarding is shown for 60 ticks (mount.onboard, less the 5 ticks since)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF HX-AB-TIME >= 50 AND HX-AB-TIME <= 60 AND HX-AB-ANIM = 0 AND (HX-AB(1:13) = "mount.onboard" OR HX-AB(1:6) = "Press ")
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0131 kinds: Then I sit 0.5 - 0.6 above the raft's origin, at its place (to 0.001)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(PL-X - EN-X(WS-ROW)) < 0.001 AND FUNCTION ABS(PL-Z - EN-Z(WS-ROW)) < 0.001
             AND FUNCTION ABS(PL-Y - EN-Y(WS-ROW) + 0.1) < 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE EN-Z(WS-ROW) TO WS-Z0
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-DOWN
     MOVE 9 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-UP
     MOVE 30 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE Z"data get entity Alice Pos[2] 1000" TO WS-QUERY
     PERFORM ASK-CORE
     MOVE "acceptance CC-0131 kinds: When I hold forward for 10 ticks Then the raft has moved more than 1 block and the core has me on it (to 0.1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF EN-Z(WS-ROW) - WS-Z0 > 1 AND FUNCTION ABS(WS-ANSWER - EN-Z(WS-ROW)) < 0.1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The correction: the raft's row 12 blocks off (144 > 100, 44-7 section 10.4.1 step 4).
     MOVE EN-Z(WS-ROW) TO WS-OLD-Z
     COMPUTE EN-X(WS-ROW) = EN-X(WS-ROW) + 12
     MOVE 4 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0131 kinds: Given the client has the raft 12 blocks from where the core has it When it reports that Then the core's Move Vehicle snaps the raft back and I am on its seat" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(EN-X(WS-ROW) - WS-BX - 0.5) < 0.5 AND FUNCTION ABS(EN-Z(WS-ROW) - WS-OLD-Z) < 0.5 AND FUNCTION ABS(PL-X - EN-X(WS-ROW)) < 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The second passenger: Set Passengers (0x6D) raft, [another entity, the player].
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER EN-ID(WS-ROW)
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-TWO
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-OTHER
     CALL "PB-PUT-VARINT" USING PB-BUFFER PL-ENTITY-ID
     CALL "PLAY-PASSENGERS-READ" USING CLIENT-STATE PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     MOVE 30 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE EN-Z(WS-ROW) TO WS-OLD-Z
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-DOWN
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-W WS-UP
     MOVE "acceptance CC-0131 kinds: Given Set Passengers names me second on the raft Then I do not steer it, I sit 0.6 behind its middle, and forward does not move it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-RIDE-MODE = 2 AND FUNCTION ABS(PL-Z - EN-Z(WS-ROW) + 0.6 * FUNCTION COS(EN-YAW(WS-ROW) * FUNCTION PI / 180)) < 0.001
             AND FUNCTION ABS(PL-X - EN-X(WS-ROW) - 0.6 * FUNCTION SIN(EN-YAW(WS-ROW) * FUNCTION PI / 180)) < 0.001
             AND FUNCTION ABS(EN-Z(WS-ROW) - WS-OLD-Z) < 0.02
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Sneak: the core ends the ride (its Set Passengers has no passenger).
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-SHIFT WS-DOWN
     MOVE 3 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY-SHIFT WS-UP
     MOVE 3 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0131 kinds: When I press sneak Then I ride nothing" TO TL-CASE
     MOVE -1 TO TL-EXPECTED-N
     MOVE PL-VEHICLE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The chest boat.
     MOVE Z"kill @e[type=minecraft:bamboo_raft]" TO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     PERFORM TO-EDGE
     MOVE "oak_chest_boat" TO WS-KIND
     PERFORM SUMMON-AND-BOARD
     MOVE Z"data get entity Alice Pos[2] 1000" TO WS-QUERY
     PERFORM ASK-CORE
     MOVE "acceptance CC-0131 kinds: Given an oak chest boat floats on the pool When I use it Then I ride it, 0.15 towards its bow and 0.1875 - 0.6 above its origin, and so has me the core" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-VEHICLE = EN-ID(WS-ROW) AND FUNCTION ABS(PL-Z - EN-Z(WS-ROW) - 0.15) < 0.001 AND FUNCTION ABS(PL-X - EN-X(WS-ROW)) < 0.001
             AND FUNCTION ABS(PL-Y - EN-Y(WS-ROW) + 0.4125) < 0.001 AND FUNCTION ABS(WS-ANSWER - PL-Z) < 0.01
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 TO-EDGE.
*>   The player at the pool's edge facing +Z, looking 31 degrees down.
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 31"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 20 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N.

 SUMMON-AND-BOARD.
*>   A boat of the kind WS-KIND 3 blocks ahead on the pool; 100 ticks to settle; used with the right button; 5 ticks.
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 3
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:" FUNCTION TRIM(WS-KIND) " " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 100 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > EN-COUNT
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = WS-KIND
             MOVE WS-R TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0131 kinds: the client has the summoned boat" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-ROW = 0
         STOP RUN
     END-IF
     MOVE 1 TO IN-CAPTURED
     CALL "TEST-RIGHT" USING CLIENT-STATE
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N.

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
 END PROGRAM ACC-CC0131-BOAT-KINDS.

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
