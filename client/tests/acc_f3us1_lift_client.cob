*> Acceptance test, scenario US1-20, client (specs/003-vanilla-movement tasks T291; docs/protocol/59 section 13.6, the worked
*> examples "farmland turns to dirt under a standing player" and "under a walking player", cases A and B): the lift's Player
*> Position (the fixture: change (0, 0.0625, 0), all nine relative flags) raises the Player from its own position and leaves
*> its velocity; the Accept Teleportation that follows and, for the standing Player, the Move Player Pos of the next tick
*> equal their fixtures. The Player of TEST-PLAY over the standard set's states, the farmland at (10, 63, 20).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-LIFT-CLIENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CTBSHAPE.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 COPY CCSHIM.
 01 WS-FARM                BINARY-LONG.
 01 WS-DIRT                BINARY-LONG.
 01 WS-PATH                PIC X(256).
 01 WS-INDEX               BINARY-LONG VALUE 1.
 01 WS-FOUND               BINARY-LONG.
 01 WS-8                   BINARY-LONG VALUE 8.
 01 WS-SAVE-Z              FLOAT-LONG.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-PACKET              BINARY-LONG VALUE 7.
 01 WS-KEY                 PIC X(40).
 01 WS-PAIRS               PIC X(80).
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-STONE               BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-CHX                 BINARY-LONG VALUE 0.
 01 WS-CHZ                 BINARY-LONG VALUE 1.
 01 WS-NEWROW              BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-DATA                BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG VALUE 0.
 01 WS-TICKS               BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "TEST-STEP" USING CLIENT-STATE
*>   The standard set's states over a replica of the chunk (0, 1).
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 0 TO ST-READY SB-READY BSH-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-CHX WS-CHZ WS-NEWROW
     MOVE SPACES TO WS-PAIRS
     MOVE "dirt" TO WS-KEY
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-DIRT
     MOVE "stone" TO WS-KEY
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-STONE
     MOVE "farmland" TO WS-KEY
     MOVE "moisture=0" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-FARM
     MOVE "N" TO TL-MODE
     MOVE 1 TO PL-ENTITY-ID
     MOVE 0 TO PL-YAW PL-PITCH

*>   Standing: feet (10.5, 63.9375, 20.5), velocity (0, -0.0784, 0), onGround true.
     MOVE 10 TO WS-X
     MOVE 63 TO WS-Y
     MOVE 20 TO WS-Z
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-FARM
     MOVE 21 TO WS-Z
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-FARM
     MOVE 10.5 TO PL-X PL-SENT-X
     MOVE 63.9375 TO PL-Y PL-SENT-Y
     MOVE 20.5 TO PL-Z PL-SENT-Z
     MOVE 0 TO PL-VX PL-VZ PL-SENT-TICKS
     MOVE -0.0784 TO PL-VY
     MOVE 1 TO PL-ON-GROUND PL-SENT-FLAGS
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "acceptance US1-20 client: setup: the Player stands on the farmland (y 63.9375, on the ground)" TO TL-CASE
     MOVE 6393751 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 100000 * 1 + PL-ON-GROUND
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-lift.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "acceptance US1-20 client: given the lift then the standing Player is raised from its own position to y 64.0" TO TL-CASE
     MOVE 640000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-20 client: given the lift then the velocity is still (0, -0.0784, 0)" TO TL-CASE
     MOVE -784000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (PL-VX + PL-VY + PL-VZ) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-20 client: given the lift then onGround is still true" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND
     MOVE "acceptance US1-20 client: given the lift then the Accept Teleportation equals play-c2s-00-accept-teleportation-lift.hex" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-00-accept-teleportation-lift.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
*>   The Block Update makes the cell dirt; the next tick: no movement, onGround true, velocity (0, -0.0784, 0).
     MOVE 20 TO WS-Z
     PERFORM DIRT-UPDATE
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "acceptance US1-20 client: given the dirt then the next tick does not move the Player (y 64.0)" TO TL-CASE
     MOVE 640000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-20 client: given the dirt then the next tick leaves onGround true and the velocity (0, -0.0784, 0)" TO TL-CASE
     MOVE -783999 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (PL-VX + PL-VY + PL-VZ) * 10000000 + PL-ON-GROUND
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The Move Player of that tick: against the position last sent before the lift, the sender gives Move Player Pos.
     MOVE 63.9375 TO PL-SENT-Y
     MOVE 0 TO PL-SENT-TICKS
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     CALL "CLP-MOVE-SEND" USING CLIENT-STATE WS-CONN
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND
     MOVE "acceptance US1-20 client: given that tick then its Move Player Pos equals play-c2s-1e-move-player-pos-lift.hex" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-1e-move-player-pos-lift.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE "N" TO TL-MODE

*>   Walking, case A (the next cell is farmland): velocity (0, -0.0784, 0.1178591), forward held, one tick past the server's
*>   position: z 20.5 plus the steady step 0.215859068; the lift raises it, the velocity stays, the next tick walks on.
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-FARM
     MOVE 1 TO IN-KEY-DOWN(CC-KEY-W + 1)
     MOVE 63.9375 TO WS-FY
     PERFORM WALKING-STATE
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-lift.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "acceptance US1-20 client: walking A: the lift raises the Player at its own place (y 64.0)" TO TL-CASE
     MOVE 640000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-20 client: walking A: z is unchanged by the lift (20.7158591)" TO TL-CASE
     MOVE 20715859 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Z * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-20 client: walking A: the velocity z is unchanged (0.1178591)" TO TL-CASE
     MOVE 117859 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM DIRT-UPDATE
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "acceptance US1-20 client: walking A: the next tick walks on to z 20.9317181 (the momentum is kept)" TO TL-CASE
     MOVE 20931718 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Z * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-20 client: walking A: the next tick stays at y 64.0 on the ground" TO TL-CASE
     MOVE 640000001 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000 + PL-ON-GROUND
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Walking, case B (the next cell is a full block, top y 64.0): the client had stepped up to y 64.0 before the packet; it is
*>   still raised, to y 64.0625; the next tick moves down 0.0625 and forward.
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-FARM
     MOVE 21 TO WS-Z
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STONE
     MOVE 20 TO WS-Z
     MOVE 64 TO WS-FY
     PERFORM WALKING-STATE
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-lift.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE "acceptance US1-20 client: walking B: a Player no longer on the changed block is still raised (y 64.0625)" TO TL-CASE
     MOVE 640625000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM DIRT-UPDATE
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "acceptance US1-20 client: walking B: the next tick moves down 0.0625 to y 64.0 on the ground" TO TL-CASE
     MOVE 640000001 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000 + PL-ON-GROUND
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-20 client: walking B: the next tick moves forward to z 20.9317181" TO TL-CASE
     MOVE 20931718 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Z * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The walking Player of the worked example at feet height WS-FY: z 20.5 plus one steady step, the steady stored velocity.
 WALKING-STATE.
     MOVE 10.5 TO PL-X
     MOVE WS-FY TO PL-Y
     COMPUTE PL-Z = 20.5 + 0.215859068
     MOVE 0 TO PL-VX PL-YAW PL-PITCH
     MOVE -0.0784 TO PL-VY
     COMPUTE PL-VZ = 0.215859068 - 0.098
     MOVE 1 TO PL-ON-GROUND
     MOVE 0 TO PL-FALL-DISTANCE.

*> Block Update (05b 0x08): the cell (10, 63, WS-Z) is dirt.
 DIRT-UPDATE.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-POSITION" USING PB-BUFFER WS-X WS-Y WS-Z
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-DIRT
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-8.
 END PROGRAM ACC-F3US1-LIFT-CLIENT.
 COPY CLTEST.
