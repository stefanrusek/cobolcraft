*> Acceptance test, scenario US1-18, client, pistons (specs/003-vanilla-movement tasks T279; docs/protocol/59 sections 2.1 and
*> 10.5 with its worked examples; 30 part 3 sections 7.2, 8 and 10.1): the Block Event of a piston makes the client's own moving
*> blocks, and the block entity phase of each client tick, after the Player's tick, moves the Player: a push by 0.51 on the
*> first moving tick, a slime block's launch, a honey block's carry, a retraction that leaves the Player, a pending stuck
*> multiplier dropped without scaling. The Player of TEST-PLAY over the standard set's states.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-PISTONS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CTBSHAPE.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-CAPACITY            BINARY-LONG VALUE 256.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-PACKET              BINARY-LONG VALUE 7.
 01 WS-KEY                 PIC X(40).
 01 WS-PAIRS               PIC X(80).
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-STONE               BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-CHX                 BINARY-LONG VALUE 0.
 01 WS-CHZ                 BINARY-LONG VALUE 0.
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
*>   The standard set's states over a replica of one chunk (0, 0) with a stone floor (top at y 10).
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 0 TO ST-READY SB-READY BSH-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-CHX WS-CHZ WS-NEWROW
     MOVE SPACES TO WS-PAIRS
     MOVE "stone" TO WS-KEY
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-STONE
     MOVE 9 TO WS-Y
     PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
         PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 15
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STONE
         END-PERFORM
     END-PERFORM
     MOVE "N" TO TL-MODE

*>   A push: the piston at (5, 10, 8) faces east, a stone at (6, 10, 8); the Player's box touches the stone's front face.
     MOVE 10 TO WS-Y
     MOVE 8 TO WS-Z
     MOVE 5 TO WS-X
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 6 TO WS-X
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STONE
     MOVE 7.3 TO WS-FX
     MOVE 10 TO WS-FY
     MOVE 8.5 TO WS-FZ
     PERFORM PLACE-PLAYER
     MOVE 5 TO WS-X
     MOVE 0 TO WS-TYPE
     MOVE 5 TO WS-DATA
     PERFORM BLOCK-EVENT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given the Player before a pushed block when the first moving tick runs then it is pushed 0.51 east (59 10.5)" TO TL-CASE
     MOVE 78100000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 client: given that push then onGround is false until the Player's next move" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given the second moving tick then the Player is pushed on to x 8.31 (the slab's far side plus 0.01)" TO TL-CASE
     MOVE 83100000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A pending stuck multiplier is dropped without scaling: a cobweb in the cell of the Player's upper body, beside the row.
     MOVE 10 TO WS-Z
     MOVE 5 TO WS-X
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 6 TO WS-X
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STONE
     MOVE 7 TO WS-X
     MOVE 11 TO WS-Y
     MOVE "cobweb" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 10 TO WS-Y
     MOVE 7.3 TO WS-FX
     MOVE 10.5 TO WS-FZ
     PERFORM PLACE-PLAYER
     MOVE "acceptance US1-18 client: setup: the Player's tick in the cobweb leaves a stuck multiplier pending (x 0.25)" TO TL-CASE
     MOVE 2500000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-STUCK-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 5 TO WS-X
     PERFORM BLOCK-EVENT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given a pending stuck multiplier when a piston pushes then the push is not scaled (0.51)" TO TL-CASE
     MOVE 78100000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   (The pass that runs at once after the move finds the Player still in the cobweb and leaves a new multiplier pending.)
     MOVE "acceptance US1-18 client: given that push then the velocity is (0, 0, 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (FUNCTION ABS(PL-VX) + FUNCTION ABS(PL-VY) + FUNCTION ABS(PL-VZ)) * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A slime block launches: the piston at (11, 10, 3) faces up, the slime block on it, the Player on the slime block.
     MOVE 3 TO WS-Z
     MOVE 11 TO WS-X
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=up" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 11 TO WS-Y
     MOVE "slime_block" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 11.5 TO WS-FX
     MOVE 12 TO WS-FY
     MOVE 3.5 TO WS-FZ
     PERFORM PLACE-PLAYER
     MOVE 10 TO WS-Y
     MOVE 1 TO WS-DATA
     PERFORM BLOCK-EVENT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given the Player on a slime block a piston moves up then its vy is set to 1.0 (59 10.5 worked)" TO TL-CASE
     MOVE 10000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 client: given that launch then the piston moved the Player up 0.51" TO TL-CASE
     MOVE 125100000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given the next Player tick then it moves up 1.0 (y 13.51)" TO TL-CASE
     MOVE 135100000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 client: given that tick then it ends with vy 0.9016000" TO TL-CASE
     MOVE 9016000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A honey block carries: the piston at (3, 11, 12) faces east, the honey block before it with air below (a honey block
*>   on the floor would drag the floor along and the move would be refused), the Player on the honey block.
     MOVE 12 TO WS-Z
     MOVE 11 TO WS-Y
     MOVE 3 TO WS-X
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 4 TO WS-X
     MOVE "honey_block" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 4.5 TO WS-FX
     MOVE 11.9375 TO WS-FY
     MOVE 12.5 TO WS-FZ
     PERFORM PLACE-PLAYER
     MOVE "acceptance US1-18 client: setup: the Player stands on the honey block" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 3 TO WS-X
     MOVE 5 TO WS-DATA
     PERFORM BLOCK-EVENT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given the Player on a honey block a piston starts moving east then it is carried 0.5 (59 10.5 worked)" TO TL-CASE
     MOVE 50000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given the Player lands on the moving honey again then the second piston tick carries it another 0.5" TO TL-CASE
     MOVE 55000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A retraction leaves the Player: an extended sticky piston at (3, 10, 3), its head at (4, 10, 3), a stone at (5, 10, 3)
*>   with the Player on it; the stone is pulled west from under the Player, who then falls to the floor.
     MOVE 3 TO WS-Z
     MOVE 10 TO WS-Y
     MOVE 3 TO WS-X
     MOVE "sticky_piston" TO WS-KEY
     MOVE "extended=true,facing=east" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 4 TO WS-X
     MOVE "piston_head" TO WS-KEY
     MOVE "facing=east,short=false,type=sticky" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 5 TO WS-X
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STONE
     MOVE 5.5 TO WS-FX
     MOVE 11 TO WS-FY
     MOVE 3.5 TO WS-FZ
     PERFORM PLACE-PLAYER
     MOVE 3 TO WS-X
     MOVE 1 TO WS-TYPE
     PERFORM BLOCK-EVENT
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "acceptance US1-18 client: given a stone pulled from under the Player then the Player is not moved sideways (x 5.5)" TO TL-CASE
     MOVE 55000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 14 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "acceptance US1-18 client: given the stone is gone then the Player has fallen to the floor (y 10)" TO TL-CASE
     MOVE 100000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The player at (WS-FX, WS-FY, WS-FZ), at rest, then two ticks to settle on what is below.
 PLACE-PLAYER.
     MOVE WS-FX TO PL-X PL-OX
     MOVE WS-FY TO PL-Y PL-OY
     MOVE WS-FZ TO PL-Z PL-OZ
     MOVE 0 TO PL-VX PL-VY PL-VZ PL-STUCK-X PL-STUCK-Y PL-STUCK-Z PL-FALL-DISTANCE
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS.

*> The state WS-KEY with the properties WS-PAIRS at (WS-X, WS-Y, WS-Z).
 PUT-BLOCK.
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE.

*> Block Event (05a 0x07) at (WS-X, WS-Y, WS-Z) with the action WS-TYPE and the parameter WS-DATA.
 BLOCK-EVENT.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-POSITION" USING PB-BUFFER WS-X WS-Y WS-Z
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-TYPE
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-DATA
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-BLOCK
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

 RUN-TICK.
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS.
 END PROGRAM ACC-F3US1-PISTONS.
 COPY CLTEST.
