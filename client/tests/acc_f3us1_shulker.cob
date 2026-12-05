*> Acceptance test, scenario US1-18, client, shulker boxes (specs/003-vanilla-movement tasks T280; docs/protocol/59 section 10.5
*> worked "shulker lid"; 31 part 1 sections 13.2, 13.5 and 14 example 6; 51 section 3.8.8): the Block Event of a shulker box
*> starts its lid, and the block entity phase of each client tick, after the Player's tick, pushes the Player out of the
*> lid's swept slab: up by 0.11 on the first opening tick under the Player, sideways beside a lid. The Player of TEST-PLAY
*> over the standard set's states.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-SHULKER.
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

*>   A box that faces up at (8, 10, 8), the Player on it.
     MOVE 10 TO WS-Y
     MOVE 8 TO WS-X WS-Z
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 8.5 TO WS-FX WS-FZ
     MOVE 11 TO WS-FY
     PERFORM PLACE-PLAYER
     MOVE "acceptance US1-18 client: setup: the Player stands on the closed shulker box (y 11)" TO TL-CASE
     MOVE 110000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-TYPE WS-DATA
     PERFORM BLOCK-EVENT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given the Player on a shulker box when its first opening tick runs then it is lifted 0.1100000 (59 10.5 worked)" TO TL-CASE
     MOVE 111100000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 client: given that lift then onGround is false" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 14 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "acceptance US1-18 client: given the lid is opened then the Player stands on it half a block higher (y 11.5)" TO TL-CASE
     MOVE 115000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance US1-18 client: given the lid is opened then the Player is on the ground" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A box that faces east at (3, 10, 3); the Player beside its east face, 0.05 inside the first slab (x 4 to 4.1).
     MOVE 3 TO WS-X WS-Z
     MOVE "facing=east" TO WS-PAIRS
     PERFORM PUT-BLOCK
     MOVE 4.35 TO WS-FX
     MOVE 10 TO WS-FY
     MOVE 3.5 TO WS-FZ
     PERFORM PLACE-PLAYER
     PERFORM BLOCK-EVENT
     PERFORM RUN-TICK
     MOVE "acceptance US1-18 client: given the Player beside a lid that opens east when its first opening tick runs then it is pushed east 0.11 (x 4.46)" TO TL-CASE
     MOVE 44600000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X * 10000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 12 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "acceptance US1-18 client: given the lid is opened then the Player is beside it, out of the box (x at least 4.8)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-X - 0.3 >= 4.4999999
         MOVE 1 TO TL-OBSERVED-N
     END-IF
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
 END PROGRAM ACC-F3US1-SHULKER.
 COPY CLTEST.
