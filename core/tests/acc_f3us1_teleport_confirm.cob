*> Acceptance test, edge case "server move", core (specs/003-vanilla-movement/spec.md; tasks T228): the one teleport entry, the
*> confirmation rules and the known movement (docs/protocol/59 section 13.2 and 13.5; 05c "Accept Teleportation", "Client Tick
*> End"; data-model section 7). Alice (survival) stands on an obsidian platform (x 17 to 23, z 17 to 25, top at y 101) of a world
*> opened as the cobolcraft set with the standard tables. Expected values are those of 59 section 13.2 and its worked example.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-TELEPORT-CONFIRM.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY PLMOTION.
 COPY CTBSHAPE.
 COPY PROTO.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-STATE               BINARY-LONG.
 01 WS-MOVE                BINARY-LONG VALUE 30.
 01 WS-FX                  FLOAT-LONG VALUE 20.5.
 01 WS-FY                  FLOAT-LONG VALUE 101.
 01 WS-FZ                  FLOAT-LONG VALUE 20.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG VALUE 1.
 01 WS-TICKS               BINARY-LONG.
 01 WS-TEXT                PIC X(4096).
 01 WS-73                  BINARY-LONG VALUE 73.
 01 WS-13                  BINARY-LONG VALUE 13.
 01 WS-34                  BINARY-LONG VALUE 34.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-FOUND               BINARY-LONG.
 01 WS-GOT                 BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-T0                  BINARY-LONG.
 01 WS-TID                 BINARY-LONG.
 01 WS-TX                  FLOAT-LONG.
 01 WS-TY                  FLOAT-LONG.
 01 WS-TZ                  FLOAT-LONG.
 01 WS-TVX                 FLOAT-LONG.
 01 WS-TVY                 FLOAT-LONG.
 01 WS-TVZ                 FLOAT-LONG.
 01 WS-TYAW                FLOAT-SHORT.
 01 WS-TPITCH              FLOAT-SHORT.
 01 WS-TFLAGS              BINARY-LONG.
 01 WS-GX                  FLOAT-LONG.
 01 WS-GY                  FLOAT-LONG.
 01 WS-GZ                  FLOAT-LONG.
 01 WS-GVX                 FLOAT-LONG.
 01 WS-GVY                 FLOAT-LONG.
 01 WS-GVZ                 FLOAT-LONG.
 01 WS-GYAW                FLOAT-SHORT.
 01 WS-GPITCH              FLOAT-SHORT.
 01 WS-GFLAGS              BINARY-LONG.
 01 WS-GID                 BINARY-LONG.
 01 WS-ITEM                BINARY-LONG.
 01 WS-ITEM-ROW            PIC X(270).
 01 WS-STATUS              BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-FACE                BINARY-LONG VALUE 1.
 01 WS-SEQ                 BINARY-LONG VALUE 1.
 01 WS-AIR                 BINARY-LONG.
 01 WS-ENT-KEY             PIC X(112).
 01 WS-TYPE                BINARY-LONG.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-NAU                 BINARY-LONG.
 01 WS-MX                  FLOAT-LONG.
 01 WS-MY                  FLOAT-LONG.
 01 WS-MZ                  FLOAT-LONG.
 01 WS-MYAW                FLOAT-SHORT VALUE 0.
 01 WS-HAND0               BINARY-LONG VALUE 0.
 01 WS-SNEAK0              BINARY-LONG VALUE 0.
 01 WS-MV-FLAGS            BINARY-LONG VALUE 1.
 01 WS-SAVE-X              FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     CALL "TEST-STANDARD-TABLES"
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     PERFORM VARYING WS-CX FROM 13 BY 1 UNTIL WS-CX > 26
         PERFORM VARYING WS-CZ FROM 17 BY 1 UNTIL WS-CZ > 25
             PERFORM VARYING WS-CY FROM 98 BY 1 UNTIL WS-CY > 104
                 MOVE "air" TO WS-KEY
                 IF WS-CY = 100 AND WS-CX >= 17 AND WS-CX <= 23
                     MOVE "obsidian" TO WS-KEY
                 END-IF
                 PERFORM PLACE-AT
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE "air" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-AIR
     MOVE "edge server move: given a joined player then its join teleport is confirmed" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CN-TELEPORT-ACKED(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 31 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE 30 TO WS-MOVE
     MOVE 3 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS

*>   The known movement (59 section 13.2): the displacement of the last accepted movement packet.
     MOVE 20.7 TO WS-FX
     MOVE 20.6 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE "edge server move: given an accepted packet moving (0.2, 0, 0.1) then the known movement x is 0.2 (59 13.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-X(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge server move: given that packet then the known movement y is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-Y(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge server move: given that packet then the known movement z is 0.1" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-Z(WS-ROW) * 10000000
     PERFORM ASSERT-N
     PERFORM TICK-END
     MOVE "edge server move: given a Client Tick End after an accepted packet then the known movement stays (x 0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-X(WS-ROW) * 10000000
     PERFORM ASSERT-N
     PERFORM TICK-END
     MOVE "edge server move: given a Client Tick End with no accepted packet since the last then the known movement x is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-X(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge server move: given that Client Tick End then the known movement z is 0" TO TL-CASE
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-Z(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 20.9 TO WS-FX
     PERFORM SEND-MOVE
     MOVE 32 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE 30 TO WS-MOVE
     MOVE "edge server move: given a packet without a position change then the known movement is zero (59 13.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-X(WS-ROW) * 10000000
     PERFORM ASSERT-N

*>   The teleport entry's record, an absolute teleport (59 section 13.2 "What the server does with its own record").
     MOVE 21.1 TO WS-FX
     PERFORM SEND-MOVE
     MOVE CN-TELEPORT-ID(WS-ALICE) TO WS-T0
     MOVE 0.3 TO PM-VX(WS-ROW)
     MOVE 1 TO PM-REC-COUNT(WS-ROW)
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE 21.5 TO WS-TX WS-TZ
     MOVE 101 TO WS-TY
     MOVE 0 TO WS-TVX WS-TVY WS-TVZ WS-TPITCH WS-TFLAGS
     MOVE 90 TO WS-TYAW
     PERFORM TELEPORT
     MOVE "edge server move: given an absolute teleport then the player's x is the packet's (21.5)" TO TL-CASE
     MOVE 215000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given an absolute teleport then the player's yaw is the packet's (90)" TO TL-CASE
     MOVE 90 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW(WS-ROW)
     PERFORM ASSERT-N
     MOVE "edge server move: given no DELTA flag then the server velocity x is the packet's delta (0), not the old 0.3" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge server move: given a teleport then this tick's movement records are cleared" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PM-REC-COUNT(WS-ROW) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given a teleport then the teleport id is one more" TO TL-CASE
     COMPUTE TL-EXPECTED-N = WS-T0 + 1
     MOVE CN-TELEPORT-ID(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given a teleport then it is awaited (unconfirmed)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CN-TELEPORT-ACKED(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given a teleport then the awaited position x is the new position (21.5)" TO TL-CASE
     MOVE 215000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-AWAIT-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given a teleport then the tick of the send is remembered" TO TL-CASE
     MOVE CW-TICKS TO TL-EXPECTED-N
     MOVE PA-AWAIT-TICK(WS-ROW) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM READ-POSITION
     MOVE "edge server move: given a teleport then one Player Position is sent" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given that Player Position then it carries the new id" TO TL-CASE
     COMPUTE TL-EXPECTED-N = WS-T0 + 1
     MOVE WS-GID TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given that Player Position then it carries the change as given (x 21.5)" TO TL-CASE
     MOVE 215000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GX * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given that Player Position then it carries the flags as given (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-GFLAGS TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   While unconfirmed (59 section 13.2; 05c): a Move Player changes the rotation only; Use Item On does nothing.
     MOVE 22 TO WS-FX
     MOVE 21.5 TO WS-FZ
     MOVE 45 TO WS-YAW
     MOVE 10 TO WS-PITCH
     MOVE 31 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE "edge server move: given an unconfirmed teleport when a Move Player arrives then its position is discarded (x 21.5)" TO TL-CASE
     MOVE 215000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given that Move Player then its yaw is taken (45)" TO TL-CASE
     MOVE 45 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW(WS-ROW)
     PERFORM ASSERT-N
     MOVE "edge server move: given that Move Player then its pitch is taken (10)" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-PITCH(WS-ROW)
     PERFORM ASSERT-N
     MOVE "minecraft:obsidian" TO WS-ENT-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-ENT-KEY WS-ITEM WS-ITEM-ROW WS-STATUS
     MOVE 0 TO PL-HELD(WS-ROW)
     MOVE WS-ITEM TO PL-SLOT-ITEM(WS-ROW, 1)
     MOVE 8 TO PL-SLOT-COUNT(WS-ROW, 1)
     MOVE 0 TO PL-SLOT-VAR(WS-ROW, 1)
     MOVE 19 TO WS-BX
     MOVE 100 TO WS-BY
     MOVE 21 TO WS-BZ
     CALL "TEST-USE-ON" USING WS-ALICE WS-BX WS-BY WS-BZ WS-FACE WS-SEQ
     MOVE 101 TO WS-BY
     CALL "TEST-BLOCK-AT" USING WS-BX WS-BY WS-BZ WS-STATE
     MOVE "edge server move: given an unconfirmed teleport when Use Item On arrives then no block is placed (05c)" TO TL-CASE
     MOVE WS-AIR TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given that Use Item On then the held stack is whole (8)" TO TL-CASE
     MOVE 8 TO TL-EXPECTED-N
     MOVE PL-SLOT-COUNT(WS-ROW, 1) TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   The re-send: a movement packet strictly more than 20 ticks after the last send.
     MOVE 20 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE 32 TO WS-MOVE
     MOVE 50 TO WS-YAW
     PERFORM SEND-MOVE
     PERFORM READ-POSITION
     MOVE "edge server move: given a Move Player exactly 20 ticks after the send then nothing is re-sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE 60 TO WS-YAW
     PERFORM SEND-MOVE
     PERFORM READ-POSITION
     MOVE "edge server move: given a Move Player 21 ticks after the send then a Player Position is re-sent" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given the re-send then it has a new id" TO TL-CASE
     COMPUTE TL-EXPECTED-N = WS-T0 + 2
     MOVE WS-GID TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given the re-send then it is absolute (flags 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-GFLAGS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given the re-send then it carries the awaited position (x 21.5)" TO TL-CASE
     MOVE 215000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GX * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given the re-send then it carries the server's yaw before the packet (50)" TO TL-CASE
     MOVE 50 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GYAW
     PERFORM ASSERT-N
     MOVE "edge server move: given the re-send then its velocity is zero" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (FUNCTION ABS(WS-GVX) + FUNCTION ABS(WS-GVY) + FUNCTION ABS(WS-GVZ)) * 10000000
     PERFORM ASSERT-N
     MOVE "edge server move: given the re-send then the packet's yaw is still taken (60)" TO TL-CASE
     MOVE 60 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW(WS-ROW)
     PERFORM ASSERT-N
     MOVE 70 TO WS-YAW
     PERFORM SEND-MOVE
     PERFORM READ-POSITION
     MOVE "edge server move: given a second Move Player at once then nothing more is re-sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 30 TO WS-MOVE

*>   The answer: only the newest id counts; it is then a movement from the awaited position with the flags false.
     COMPUTE WS-TID = WS-T0 + 1
     MOVE 21.7 TO WS-TX
     MOVE 101 TO WS-TY
     MOVE 21.5 TO WS-TZ
     MOVE 30 TO WS-TYAW
     MOVE 0 TO WS-TPITCH
     PERFORM ACCEPT-WITH
     MOVE "edge server move: given an Accept Teleportation with an older id then the teleport stays unconfirmed" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CN-TELEPORT-ACKED(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given the older id then the position is unchanged (x 21.5)" TO TL-CASE
     MOVE 215000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     COMPUTE WS-TID = WS-T0 + 2
     MOVE 1 TO PL-ON-GROUND(WS-ROW)
     PERFORM ACCEPT-WITH
     MOVE "edge server move: given an Accept Teleportation with the newest id then the teleport is confirmed" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CN-TELEPORT-ACKED(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given the answer then its position is handled as a movement (x 21.7)" TO TL-CASE
     MOVE 217000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given the answer then its yaw is taken (30)" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW(WS-ROW)
     PERFORM ASSERT-N
     MOVE "edge server move: given the answer then the on-ground flag is false" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND(WS-ROW) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge server move: given the answer then the movement is from the awaited position (known movement x 0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-X(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 22.5 TO WS-TX
     PERFORM ACCEPT-WITH
     MOVE "edge server move: given a second answer while none is awaited then it is ignored (x 21.7)" TO TL-CASE
     MOVE 217000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     ADD 1 TO WS-SEQ
     MOVE 100 TO WS-BY
     CALL "TEST-USE-ON" USING WS-ALICE WS-BX WS-BY WS-BZ WS-FACE WS-SEQ
     MOVE 101 TO WS-BY
     CALL "TEST-BLOCK-AT" USING WS-BX WS-BY WS-BZ WS-STATE
     MOVE "edge server move: given a confirmed teleport when Use Item On arrives then the block is placed" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-STATE NOT = WS-AIR
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N

*>   The lift's form: all nine flags (59 section 13.6): position and rotation relative, the velocity the known movement plus
*>   the delta (rotation unchanged, so no rotation of it).
     MOVE 9 TO PM-VX(WS-ROW) PM-VY(WS-ROW) PM-VZ(WS-ROW)
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE 0 TO WS-TX WS-TZ WS-TVX WS-TVY WS-TVZ WS-TYAW WS-TPITCH
     MOVE 0.0625 TO WS-TY
     MOVE 511 TO WS-TFLAGS
     PERFORM TELEPORT
     MOVE "edge server move: given a teleport with all nine flags then y is the old y plus the change (101.0625)" TO TL-CASE
     MOVE 1010625 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given all nine flags then x is unchanged (21.7)" TO TL-CASE
     MOVE 217000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given all nine flags then the yaw is unchanged (30)" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW(WS-ROW)
     PERFORM ASSERT-N
     MOVE "edge server move: given the DELTA flags then the server velocity x is the known movement (0.2), not its own 9" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge server move: given the DELTA flags then the server velocity y is the known movement (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     PERFORM READ-POSITION
     MOVE "edge server move: given all nine flags then the packet carries the change as given (y 0.0625)" TO TL-CASE
     MOVE 625 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GY * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given all nine flags then the packet carries the flags 0x1FF" TO TL-CASE
     MOVE 511 TO TL-EXPECTED-N
     MOVE WS-GFLAGS TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   A second teleport before the answer: its own id, the awaited position after both; only the newest id confirms.
     PERFORM TELEPORT
     MOVE "edge server move: given a second lift before the answer then the awaited y is after both (101.125)" TO TL-CASE
     MOVE 1011250 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-AWAIT-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given a second lift then it has its own new id" TO TL-CASE
     COMPUTE TL-EXPECTED-N = WS-T0 + 4
     MOVE CN-TELEPORT-ID(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     COMPUTE WS-TID = WS-T0 + 3
     MOVE 21.7 TO WS-TX
     MOVE 101.125 TO WS-TY
     MOVE 21.5 TO WS-TZ
     MOVE 30 TO WS-TYAW
     PERFORM ACCEPT-WITH
     MOVE "edge server move: given the answer to the first of two lifts then the teleport stays unconfirmed" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CN-TELEPORT-ACKED(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     COMPUTE WS-TID = WS-T0 + 4
     PERFORM ACCEPT-WITH
     MOVE "edge server move: given the answer to the second lift then the teleport is confirmed" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CN-TELEPORT-ACKED(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   The worked example of 13.2: old velocity (0, -0.0784, 0.2), yaw 0; DELTA_X, DELTA_Y, DELTA_Z and ROTATE_DELTA with a new
*>   yaw of 90 give (-0.2, -0.0784, 0.0000) to within the sine table's precision. The known movement is made by two packets in
*>   the air.
     MOVE 20.5 TO WS-FX WS-FZ
     MOVE 103 TO WS-FY
     MOVE 0 TO WS-YAW WS-PITCH WS-FLAGS
     MOVE 31 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE 30 TO WS-MOVE
     MOVE 102.9216 TO WS-FY
     MOVE 20.7 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE "edge server move: worked 13.2 setup: the known movement is (0, -0.0784, 0.2) (y)" TO TL-CASE
     MOVE -784000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PA-KNOWN-Y(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 20.5 TO WS-TX WS-TZ
     MOVE 101 TO WS-TY
     MOVE 0 TO WS-TVX WS-TVY WS-TVZ WS-TPITCH
     MOVE 90 TO WS-TYAW
     MOVE 480 TO WS-TFLAGS
     PERFORM TELEPORT
     MOVE "edge server move: worked 13.2: DELTA flags with ROTATE_DELTA and a new yaw of 90 give the server velocity x -0.2" TO TL-CASE
     MOVE -2000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: worked 13.2: the server velocity y is -0.0784" TO TL-CASE
     MOVE -784 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: worked 13.2: the server velocity z is 0.0000" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VZ(WS-ROW) * 10000
     PERFORM ASSERT-N
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE

*>   Mixed flags: X relative, the rest absolute; DELTA_Y alone: the flagged axis is the known movement plus the delta, the
*>   unflagged axes the delta alone.
     MOVE 1 TO WS-FLAGS
     MOVE 90 TO WS-YAW
     MOVE 20.7 TO WS-FX
     MOVE 101 TO WS-FY
     MOVE 20.5 TO WS-FZ
     MOVE 31 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE 30 TO WS-MOVE
     MOVE 9 TO PM-VX(WS-ROW) PM-VY(WS-ROW) PM-VZ(WS-ROW)
     MOVE 1 TO WS-TX
     MOVE 101 TO WS-TY
     MOVE 20.5 TO WS-TZ
     MOVE 0.1 TO WS-TVX
     MOVE 0.2 TO WS-TVY
     MOVE 0.3 TO WS-TVZ
     MOVE 0 TO WS-TYAW WS-TPITCH
     MOVE 65 TO WS-TFLAGS
     PERFORM TELEPORT
     MOVE "edge server move: given the X flag alone then x is the old x plus the change (21.7)" TO TL-CASE
     MOVE 217000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "edge server move: given no Y_ROT flag then the yaw is the packet's (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-YAW(WS-ROW)
     PERFORM ASSERT-N
     MOVE "edge server move: given DELTA_Y alone then the server velocity x is the delta alone (0.1)" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge server move: given DELTA_Y alone then the server velocity y is the known movement plus the delta (0 + 0.2)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge server move: given DELTA_Y alone then the server velocity z is the delta alone (0.3)" TO TL-CASE
     MOVE 3000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VZ(WS-ROW) * 10000000
     PERFORM ASSERT-N
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE

*>   The pitch is clamped to 90 after the X_ROT sum.
     MOVE 30 TO WS-PITCH
     MOVE 0 TO WS-YAW
     MOVE 32 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE 30 TO WS-MOVE
     MOVE 0 TO WS-TX WS-TY WS-TZ WS-TVX WS-TVY WS-TVZ WS-TYAW
     MOVE 80 TO WS-TPITCH
     MOVE 23 TO WS-TFLAGS
     PERFORM TELEPORT
     MOVE "edge server move: given X_ROT with pitch 30 + 80 then the pitch is clamped to 90" TO TL-CASE
     MOVE 90 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-PITCH(WS-ROW)
     PERFORM ASSERT-N

*>   The id after 2147483647 is 0.
     MOVE 2147483647 TO CN-TELEPORT-ID(WS-ALICE)
     CALL "PLAYER-TELEPORT-HERE" USING WS-ROW
     MOVE "edge server move: given the teleport id 2147483647 then the next id is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CN-TELEPORT-ID(WS-ALICE) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE

*>   Move Vehicle is dropped while unconfirmed: Alice rides a saddled tame nautilus.
     MOVE 0 TO WS-PITCH WS-YAW
     MOVE 31 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE 30 TO WS-MOVE
     MOVE PL-X(WS-ROW) TO WS-MX
     MOVE 101 TO WS-MY
     COMPUTE WS-MZ = PL-Z(WS-ROW) + 2
     MOVE "minecraft:nautilus" TO WS-ENT-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-ENT-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-MX WS-MY WS-MZ WS-MYAW WS-NAU
     MOVE 1 TO EN-TAMED(WS-NAU) EN-SADDLE(WS-NAU)
     MOVE 0 TO EN-MOBAGE(WS-NAU)
     CALL "TEST-INTERACT" USING WS-ALICE EN-ID(WS-NAU) WS-HAND0 WS-SNEAK0
     MOVE "edge server move: setup: the player rides the nautilus" TO TL-CASE
     MOVE WS-ROW TO TL-EXPECTED-N
     MOVE EN-RIDER(WS-NAU) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "PLAYER-TELEPORT-HERE" USING WS-ROW
     MOVE EN-X(WS-NAU) TO WS-SAVE-X
     COMPUTE WS-TX = EN-X(WS-NAU) + 0.25
     MOVE EN-Y(WS-NAU) TO WS-TY
     MOVE EN-Z(WS-NAU) TO WS-TZ
     PERFORM MOVE-VEHICLE
     MOVE "edge server move: given an unconfirmed teleport when a Move Vehicle arrives then it is dropped" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-SAVE-X * 10000
     COMPUTE TL-OBSERVED-N ROUNDED = EN-X(WS-NAU) * 10000
     PERFORM ASSERT-N
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE
     PERFORM MOVE-VEHICLE
     MOVE "edge server move: given the teleport confirmed when the same Move Vehicle arrives then the vehicle moves" TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = (WS-SAVE-X + 0.25) * 10000
     COMPUTE TL-OBSERVED-N ROUNDED = EN-X(WS-NAU) * 10000
     PERFORM ASSERT-N
     STOP RUN.

*> The teleport entry with the change WS-TX to WS-TFLAGS.
 TELEPORT.
     CALL "PLAYER-TELEPORT" USING WS-ROW WS-TX WS-TY WS-TZ WS-TVX WS-TVY WS-TVZ WS-TYAW WS-TPITCH WS-TFLAGS.

*> The first Player Position (73) the connection of Alice holds, decoded into WS-GID to WS-GFLAGS (the connection is drained).
 READ-POSITION.
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-73 PB-BUFFER WS-FOUND
     MOVE 0 TO WS-GID WS-GX WS-GY WS-GZ WS-GVX WS-GVY WS-GVZ WS-GYAW WS-GPITCH
     MOVE -1 TO WS-GFLAGS
     IF WS-FOUND = 1
         MOVE 0 TO PB-POS
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GID
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GX
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GY
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GZ
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GVX
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GVY
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-GVZ
         CALL "PB-GET-FLOAT" USING PB-BUFFER WS-GYAW
         CALL "PB-GET-FLOAT" USING PB-BUFFER WS-GPITCH
         CALL "PB-GET-INT" USING PB-BUFFER WS-GFLAGS
     END-IF.

*> Accept Teleportation with the id WS-TID and the position and rotation WS-TX, WS-TY, WS-TZ, WS-TYAW, WS-TPITCH.
 ACCEPT-WITH.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-TID
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TX
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TZ
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-TYAW
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-TPITCH
     CALL "TEST-FEED-BUFFER" USING WS-ALICE PB-BUFFER.

*> Client Tick End (05c 0x0D).
 TICK-END.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-13
     CALL "TEST-FEED-BUFFER" USING WS-ALICE PB-BUFFER.

*> Move Vehicle (05c 0x22) to (WS-TX, WS-TY, WS-TZ), yaw 0, pitch 0, on the ground.
 MOVE-VEHICLE.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-34
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TX
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TY
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-TZ
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-MYAW
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-MYAW
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-MV-FLAGS
     CALL "TEST-FEED-BUFFER" USING WS-ALICE PB-BUFFER.

 SEND-MOVE.
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS.

 PLACE-AT.
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STATE.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-F3US1-TELEPORT-CONFIRM.
 COPY CORETEST.
