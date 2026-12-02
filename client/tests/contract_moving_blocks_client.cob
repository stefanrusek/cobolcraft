*> Contract test, consumer side (client), of specs/003-vanilla-movement/contracts/moving-blocks.md sections 1, 4 and 5 (tasks T272):
*> the Block Event of a piston runs the move on the client's replica (docs/protocol/30-redstone-3-pistons.md sections 3.2, 6 and
*> 10.1) and leaves the records and cell writes of the content contract's examples (12.1 extend, 12.5 contract, 12.3 a refused
*> move, and a replica that differs from the server's world); a server block update of a cell ends its record (7.4); a chunk's
*> moving piston entry starts one (7.6); a finished record lingers five ticks and then places its block (7.2); a chunk's and
*> the dimension's unload clear the overlay; a shulker box's Block Event drives a lid record of its own (31 part 1 section
*> 13.3), also for a box the renderer's list of 64 does not hold. The world is the standard set's, one chunk at (0, 0).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOVING-BLOCKS-CLIENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY PROTO.
 COPY TESTLIB.
 COPY CTMOVING.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-KEY                 PIC X(40).
 01 WS-PAIRS               PIC X(80).
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-STONE               BINARY-LONG.
 01 WS-OBSIDIAN            BINARY-LONG.
 01 WS-PISTON              BINARY-LONG.
 01 WS-PISTON-OUT          BINARY-LONG.
 01 WS-STICKY-OUT          BINARY-LONG.
 01 WS-STICKY-IN           BINARY-LONG.
 01 WS-HEAD                BINARY-LONG.
 01 WS-HEAD-STICKY         BINARY-LONG.
 01 WS-MOVING              BINARY-LONG.
 01 WS-MOVING-STICKY       BINARY-LONG.
 01 WS-BOX                 BINARY-LONG.
 01 WS-CHX                 BINARY-LONG VALUE 0.
 01 WS-CHZ                 BINARY-LONG VALUE 0.
 01 WS-NEWROW              BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG VALUE 64.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-DATA5               BINARY-LONG VALUE 5.
 01 WS-FOUND               BINARY-LONG.
 01 WS-E                   PIC -(5)9.
 01 WS-F                   PIC 9.9.
 01 WS-P                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-PACKET              BINARY-LONG.
 01 WS-LONG                BINARY-DOUBLE.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-ACTION              BINARY-LONG VALUE 1.
 01 WS-PARAM               BINARY-LONG.
 01 WS-BE-COUNT            BINARY-LONG.
 01 WS-BE-HEADS.
    05 WS-BE-HEAD          BINARY-LONG OCCURS 2560 TIMES.
 01 WS-BE-DATA             PIC X(262144).
 01 WS-NAME                PIC X(16).
 01 WS-LEN                 BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-FLOAT               FLOAT-SHORT.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-SHAPE0              BINARY-LONG.
 01 B-AREA                 PIC X(65536) BASED.
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 256 TO PL-HEIGHT
     MOVE PH-PLAY TO CN-PHASE(WS-CONN)
     CALL "NET-BUFFERS-INIT" USING CLIENT-STATE WS-CONN
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-CHX WS-CHZ WS-NEWROW
     MOVE SPACES TO WS-PAIRS
     MOVE "stone" TO WS-KEY
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-STONE
     MOVE "obsidian" TO WS-KEY
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-OBSIDIAN
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-PISTON
     MOVE "extended=true,facing=east" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-PISTON-OUT
     MOVE "sticky_piston" TO WS-KEY
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-STICKY-OUT
     MOVE "extended=false,facing=east" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-STICKY-IN
     MOVE "piston_head" TO WS-KEY
     MOVE "facing=east,short=false,type=normal" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-HEAD
     MOVE "facing=east,short=false,type=sticky" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-HEAD-STICKY
     MOVE "moving_piston" TO WS-KEY
     MOVE "facing=east,type=normal" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-MOVING
     MOVE "facing=east,type=sticky" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-MOVING-STICKY
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-BOX
     MOVE "contract moving blocks client: setup: the states of the standard set are found" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-STONE > 0 AND WS-PISTON > 0 AND WS-PISTON-OUT > 0 AND WS-HEAD > 0 AND WS-MOVING > 0 AND WS-BOX > 0
             AND WS-PISTON NOT = WS-PISTON-OUT AND WS-MOVING NOT = WS-MOVING-STICKY
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A. 12.1 extend: the piston at (1, 64, 1) faces east, a stone at (2, 64, 1); Block Event type 0, data 5.
     MOVE 1 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-PISTON TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-STONE TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-X
     MOVE 0 TO WS-TYPE
     CALL "MB-PISTON-EVENT" USING CLIENT-STATE WS-X WS-Y WS-Z WS-TYPE WS-DATA5
     MOVE 3 TO WS-X
     MOVE "contract moving blocks client: 12.1 the extend event leaves the pushed stone's record (piston, the stone, facing east, extending, no source)" TO TL-CASE
     MOVE "found 1 kind 1 moved stone facing 5 extending 1 source 0 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 2 TO WS-X
     MOVE "contract moving blocks client: 12.1 the extend event leaves the head's record (the head, facing east, extending, source)" TO TL-CASE
     MOVE "found 1 kind 1 moved head facing 5 extending 1 source 1 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 1 TO WS-X
     MOVE "contract moving blocks client: 12.1 the piston's cell is the extended base and has no record" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell piston-out" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   B. A server block update of a cell ends its record (7.4): Block Update of (3, 64, 1), Section Blocks Update of (2, 64, 1).
     CALL "PB-RESET" USING PB-BUFFER
     MOVE 3 TO WS-X
     CALL "PB-PUT-POSITION" USING PB-BUFFER WS-X WS-Y WS-Z
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-STONE
     MOVE 0 TO PB-POS
     MOVE 8 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET
     MOVE "contract moving blocks client: a Block Update of the stone's cell ends its record and the cell is the server's stone" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell stone" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     CALL "PB-RESET" USING PB-BUFFER
*>   Section (0, 4, 0): the long x << 42 | z << 20 | y is 4; one entry: state << 12 | local x 2 << 8 | local z 1 << 4 | local y 0.
     MOVE 4 TO WS-LONG
     CALL "PB-PUT-LONG" USING PB-BUFFER WS-LONG
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ONE
     COMPUTE WS-LONG = WS-HEAD * 4096 + 2 * 256 + 1 * 16
     CALL "PB-PUT-VARLONG" USING PB-BUFFER WS-LONG
     MOVE 0 TO PB-POS
     MOVE 86 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET
     MOVE 2 TO WS-X
     MOVE "contract moving blocks client: a Section Blocks Update of the head's cell ends its record and the cell is the server's head" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell head" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   C. 12.5 contract: the extended sticky piston at (1, 64, 3), its head at (2, 64, 3), a stone at (3, 64, 3); type 1.
     MOVE 3 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-STICKY-OUT TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-HEAD-STICKY TO WS-STATE PERFORM PUT-CELL
     MOVE 3 TO WS-X MOVE WS-STONE TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-X
     MOVE 1 TO WS-TYPE
     CALL "MB-PISTON-EVENT" USING CLIENT-STATE WS-X WS-Y WS-Z WS-TYPE WS-DATA5
     MOVE "contract moving blocks client: 12.5 the contract event leaves the base's record (the retracted sticky piston, facing east, not extending, source)" TO TL-CASE
     MOVE "found 1 kind 1 moved sticky-in facing 5 extending 0 source 1 progress 0.0 cell moving-sticky" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 2 TO WS-X
     MOVE "contract moving blocks client: 12.5 the pulled stone's record is in the head's cell (the stone, facing east, not extending, no source)" TO TL-CASE
     MOVE "found 1 kind 1 moved stone facing 5 extending 0 source 0 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 3 TO WS-X
     MOVE "contract moving blocks client: 12.5 the cell the stone left is air" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell air" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   D. 12.3 a refused move: obsidian before the piston at (1, 64, 5): nothing changes.
     MOVE 5 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-PISTON TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-OBSIDIAN TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-X
     MOVE 0 TO WS-TYPE
     CALL "MB-PISTON-EVENT" USING CLIENT-STATE WS-X WS-Y WS-Z WS-TYPE WS-DATA5
     MOVE "contract moving blocks client: 12.3 with obsidian before it the piston stays unextended" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell piston" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 2 TO WS-X
     MOVE "contract moving blocks client: 12.3 the obsidian keeps its cell and has no record" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell obsidian" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   E. A replica that differs from the server's world: the server pushed a stone the replica lacks; the client's own move
*>   makes the head only (10.1: moveBlocks runs with the client's own copy of the world).
     MOVE 7 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-PISTON TO WS-STATE PERFORM PUT-CELL
     MOVE 0 TO WS-TYPE
     CALL "MB-PISTON-EVENT" USING CLIENT-STATE WS-X WS-Y WS-Z WS-TYPE WS-DATA5
     MOVE 2 TO WS-X
     MOVE "contract moving blocks client: with nothing before the piston in the replica the event leaves the head's record" TO TL-CASE
     MOVE "found 1 kind 1 moved head facing 5 extending 1 source 1 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 3 TO WS-X
     MOVE "contract moving blocks client: with nothing before the piston in the replica no block is pushed" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell air" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   F. The ticks of a record (7.2): progress 0.5, then 1; five lingering ticks; on the eighth tick the record is gone and the
*>   moved state is placed.
     CALL "MB-TICK" USING CLIENT-STATE
     MOVE 2 TO WS-X
     MOVE "contract moving blocks client: after one tick the head's record is at progress 0.5" TO TL-CASE
     MOVE "found 1 kind 1 moved head facing 5 extending 1 source 1 progress 0.5 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     CALL "MB-TICK" USING CLIENT-STATE
     MOVE "contract moving blocks client: after two ticks the head's record is at progress 1" TO TL-CASE
     MOVE "found 1 kind 1 moved head facing 5 extending 1 source 1 progress 1.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     PERFORM 5 TIMES
         CALL "MB-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE "contract moving blocks client: the finished record lingers five more ticks (still there after seven)" TO TL-CASE
     PERFORM RECORD-TEXT
     CALL "MB-TICK" USING CLIENT-STATE
     MOVE "contract moving blocks client: on the eighth tick the record is gone and the head is placed in the cell" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell head" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   G. A chunk's moving piston entry starts a record (7.6): type 11 at (5, 64, 5) with the tag blockState minecraft:stone,
*>   facing 5, progress 0.5, extending 1, source 0; and at (6, 64, 5) with blockState the compound of a head.
     MOVE 5 TO WS-Z
     MOVE 5 TO WS-X MOVE WS-MOVING TO WS-STATE PERFORM PUT-CELL
     MOVE 6 TO WS-X MOVE WS-MOVING TO WS-STATE PERFORM PUT-CELL
     CALL "PB-RESET" USING PB-BUFFER
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 8 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "blockState" TO WS-NAME MOVE 10 TO WS-LEN PERFORM PUT-TEXT
     MOVE "minecraft:stone" TO WS-NAME MOVE 15 TO WS-LEN PERFORM PUT-TEXT
     PERFORM PUT-REST
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 5 TO WS-BE-HEAD(1)
     MOVE 64 TO WS-BE-HEAD(2)
     MOVE 5 TO WS-BE-HEAD(3)
     MOVE 11 TO WS-BE-HEAD(4)
     MOVE PB-LENGTH TO WS-BE-HEAD(5)
     SET ADDRESS OF B-AREA TO PB-ADDR
     MOVE B-AREA(1:PB-LENGTH) TO WS-BE-DATA(1:PB-LENGTH)
     MOVE PB-LENGTH TO WS-P
     CALL "PB-RESET" USING PB-BUFFER
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "blockState" TO WS-NAME MOVE 10 TO WS-LEN PERFORM PUT-TEXT
     MOVE 8 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "id" TO WS-NAME MOVE 2 TO WS-LEN PERFORM PUT-TEXT
     MOVE "minecraft:piston_head" TO WS-KEY
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 21 TO WS-BYTE PERFORM PUT-BYTE
     CALL "PB-APPEND-BYTES" USING PB-BUFFER WS-KEY WS-BYTE
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "properties" TO WS-NAME MOVE 10 TO WS-LEN PERFORM PUT-TEXT
     MOVE 8 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "facing" TO WS-NAME MOVE 6 TO WS-LEN PERFORM PUT-TEXT
     MOVE "east" TO WS-NAME MOVE 4 TO WS-LEN PERFORM PUT-TEXT
     MOVE 8 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "short" TO WS-NAME MOVE 5 TO WS-LEN PERFORM PUT-TEXT
     MOVE "false" TO WS-NAME MOVE 5 TO WS-LEN PERFORM PUT-TEXT
     MOVE 8 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "type" TO WS-NAME MOVE 4 TO WS-LEN PERFORM PUT-TEXT
     MOVE "normal" TO WS-NAME MOVE 6 TO WS-LEN PERFORM PUT-TEXT
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     PERFORM PUT-REST
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 6 TO WS-BE-HEAD(6)
     MOVE 64 TO WS-BE-HEAD(7)
     MOVE 5 TO WS-BE-HEAD(8)
     MOVE 11 TO WS-BE-HEAD(9)
     MOVE PB-LENGTH TO WS-BE-HEAD(10)
     SET ADDRESS OF B-AREA TO PB-ADDR
     MOVE B-AREA(1:PB-LENGTH) TO WS-BE-DATA(WS-P + 1:PB-LENGTH)
     MOVE 2 TO WS-BE-COUNT
     CALL "MB-CHUNK" USING CLIENT-STATE WS-CHX WS-CHZ WS-BE-COUNT WS-BE-HEADS WS-BE-DATA
     MOVE 5 TO WS-X
     MOVE "contract moving blocks client: a chunk's moving piston entry with blockState a block name starts a record (7.6)" TO TL-CASE
     MOVE "found 1 kind 1 moved stone facing 5 extending 1 source 0 progress 0.5 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE "contract moving blocks client: on load the previous progress is the progress too (7.6)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 5 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MV-PROGRESS-OLD * 10
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 6 TO WS-X
     MOVE "contract moving blocks client: a chunk's moving piston entry with blockState a compound starts a record of that state" TO TL-CASE
     MOVE "found 1 kind 1 moved head facing 5 extending 1 source 0 progress 0.5 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   H. A chunk's unload clears its records; the dimension's clears all.
     CALL "WORLD-FORGET" USING CLIENT-STATE WS-CHX WS-CHZ
     MOVE "contract moving blocks client: forgetting the chunk clears its records" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM COUNT-RECORDS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-CHX WS-CHZ WS-NEWROW
     MOVE 1 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-PISTON TO WS-STATE PERFORM PUT-CELL
     MOVE 0 TO WS-TYPE
     CALL "MB-PISTON-EVENT" USING CLIENT-STATE WS-X WS-Y WS-Z WS-TYPE WS-DATA5
     MOVE "contract moving blocks client: setup: a new extend leaves one record" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM COUNT-RECORDS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     MOVE "contract moving blocks client: clearing the replica (a change of dimension) clears the overlay" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM COUNT-RECORDS
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   I. A shulker box's Block Event drives a lid record of its own, also for the 70th box of a chunk (the renderer's list
*>   holds 64): opening, 0.1 a tick, opened on the tenth; closing; closed: no record.
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-CHX WS-CHZ WS-NEWROW
     PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 69
         COMPUTE WS-X = FUNCTION MOD(WS-I, 10)
         COMPUTE WS-Z = WS-I / 10
         MOVE WS-BOX TO WS-STATE
         PERFORM PUT-CELL
     END-PERFORM
     MOVE 9 TO WS-X
     MOVE 6 TO WS-Z
     MOVE 1 TO WS-PARAM
     CALL "SHULKER-EVENT" USING CLIENT-STATE WS-X WS-Y WS-Z WS-ACTION WS-PARAM
     MOVE "contract moving blocks client: the Block Event of the 70th shulker box of a chunk makes a lid record (opening, open count 1)" TO TL-CASE
     MOVE "found 1 kind 2 facing 1 status 1 count 1 progress 0.0" TO TL-EXPECTED
     PERFORM LID-TEXT
     CALL "MB-TICK" USING CLIENT-STATE
     MOVE "contract moving blocks client: after one tick the lid record is at progress 0.1" TO TL-CASE
     MOVE "found 1 kind 2 facing 1 status 1 count 1 progress 0.1" TO TL-EXPECTED
     PERFORM LID-TEXT
     MOVE 1 TO WS-SHAPE0
     MOVE 1 TO WS-SHAPE
     CALL "SHULKER-SHAPE" USING CLIENT-STATE WS-X WS-Y WS-Z WS-BOX WS-SHAPE
     MOVE "contract moving blocks client: SHULKER-SHAPE reads the lid record: the box of a lid at 0.1 is not the full cube" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SHAPE NOT = WS-SHAPE0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 9 TIMES
         CALL "MB-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE "contract moving blocks client: on the tenth tick the lid is opened at progress 1" TO TL-CASE
     MOVE "found 1 kind 2 facing 1 status 2 count 1 progress 1.0" TO TL-EXPECTED
     PERFORM LID-TEXT
     MOVE 0 TO WS-PARAM
     CALL "SHULKER-EVENT" USING CLIENT-STATE WS-X WS-Y WS-Z WS-ACTION WS-PARAM
     CALL "MB-TICK" USING CLIENT-STATE
     MOVE "contract moving blocks client: the close event makes the lid closing (0.9 after one tick)" TO TL-CASE
     MOVE "found 1 kind 2 facing 1 status 3 count 0 progress 0.9" TO TL-EXPECTED
     PERFORM LID-TEXT
     PERFORM 9 TIMES
         CALL "MB-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE "contract moving blocks client: on the tenth closing tick the lid is closed and its record is gone" TO TL-CASE
     MOVE "found 0 kind 0 facing 0 status 0 count 0 progress 0.0" TO TL-EXPECTED
     PERFORM LID-TEXT
     STOP RUN.

 PUT-CELL.
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE.

 PUT-BYTE.
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-BYTE.

*> A name or string payload: the length (2 bytes) and the text WS-NAME(1:WS-LEN).
 PUT-TEXT.
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE WS-LEN TO WS-BYTE PERFORM PUT-BYTE
     CALL "PB-APPEND-BYTES" USING PB-BUFFER WS-NAME WS-LEN.

*> The other keys of 7.6: facing 5 (byte), progress 0.5 (float), extending 1, source 0 (bytes).
 PUT-REST.
     MOVE 1 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "facing" TO WS-NAME MOVE 6 TO WS-LEN PERFORM PUT-TEXT
     MOVE 5 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 5 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "progress" TO WS-NAME MOVE 8 TO WS-LEN PERFORM PUT-TEXT
     MOVE 0.5 TO WS-FLOAT
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-FLOAT
     MOVE 1 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "extending" TO WS-NAME MOVE 9 TO WS-LEN PERFORM PUT-TEXT
     MOVE 1 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 1 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "source" TO WS-NAME MOVE 6 TO WS-LEN PERFORM PUT-TEXT
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE.

*> The record of the cell (WS-X, WS-Y, WS-Z) and the cell's state as text, compared with TL-EXPECTED.
 RECORD-TEXT.
     CALL "MB-RECORD-AT" USING CLIENT-STATE WS-X WS-Y WS-Z MV-RECORD WS-FOUND
     IF WS-FOUND = 0
         INITIALIZE MV-RECORD
     END-IF
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     MOVE WS-FOUND TO WS-E
     STRING "found " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-KIND TO WS-E
     STRING " kind " FUNCTION TRIM(WS-E) " moved " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-STATE TO WS-STATE
     PERFORM STATE-NAME
     MOVE MV-FACING TO WS-E
     STRING " facing " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-EXTENDING TO WS-E
     STRING " extending " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-SOURCE TO WS-E
     STRING " source " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     COMPUTE WS-F ROUNDED = MV-PROGRESS
     STRING " progress " WS-F " cell " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLK
     PERFORM STATE-NAME
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The name of the state WS-STATE among the states of the test, appended to TL-OBSERVED.
 STATE-NAME.
     EVALUATE WS-STATE
         WHEN 0
             STRING "air" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-STONE
             STRING "stone" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-OBSIDIAN
             STRING "obsidian" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-PISTON
             STRING "piston" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-PISTON-OUT
             STRING "piston-out" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-STICKY-IN
             STRING "sticky-in" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-STICKY-OUT
             STRING "sticky-out" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-HEAD
             STRING "head" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-HEAD-STICKY
             STRING "head-sticky" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-MOVING
             STRING "moving" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-MOVING-STICKY
             STRING "moving-sticky" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN OTHER
             MOVE WS-STATE TO WS-E
             STRING "state " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     END-EVALUATE.

*> The lid record of the cell as text, compared with TL-EXPECTED.
 LID-TEXT.
     CALL "MB-RECORD-AT" USING CLIENT-STATE WS-X WS-Y WS-Z MV-RECORD WS-FOUND
     IF WS-FOUND = 0
         INITIALIZE MV-RECORD
     END-IF
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     MOVE WS-FOUND TO WS-E
     STRING "found " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-KIND TO WS-E
     STRING " kind " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-FACING TO WS-E
     STRING " facing " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-STATUS TO WS-E
     STRING " status " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-OPEN-COUNT TO WS-E
     STRING " count " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     COMPUTE WS-F ROUNDED = MV-PROGRESS
     STRING " progress " WS-F DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The number of used records of the overlay into TL-OBSERVED-N.
 COUNT-RECORDS.
     MOVE 0 TO TL-OBSERVED-N
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MB-MAX
         IF MB-USED(WS-I) = 1
             ADD 1 TO TL-OBSERVED-N
         END-IF
     END-PERFORM.
 END PROGRAM CONTRACT-MOVING-BLOCKS-CLIENT.
 COPY CLTEST.
