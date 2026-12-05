*> Implementation test of feature 003, slice 9 (pistons and shulker boxes on the client): the branches of the client's moving
*> blocks that the contract and acceptance tests leave out. The Block Event (05a 0x07) and the Block Update (05a 0x08) go
*> through the packet entry; a chunk's block entity list goes through MB-CHUNK. Rules: docs/protocol/30-redstone-3-pistons.md
*> sections 1, 3.2, 6, 7.4, 7.6, 10.1 and 12.3; 07 section 7.3 (the block state codec of 7.6); 31 part 1 sections 13.1 and
*> 13.3; specs/003-vanilla-movement/contracts/moving-blocks.md sections 1 and 4. The world is the standard set's, one chunk
*> at (0, 0); every piston faces east (data 5) in the row z of its case, y 64.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE9-COVER.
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
 01 WS-STONE               BINARY-LONG.
 01 WS-TORCH               BINARY-LONG.
 01 WS-PISTON              BINARY-LONG.
 01 WS-PISTON-N            BINARY-LONG.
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
 01 WS-DATA                BINARY-LONG.
 01 WS-BLOCK-ID            BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-E                   PIC -(5)9.
 01 WS-F                   PIC 9.9.
 01 WS-P                   BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-PACKET              BINARY-LONG.
 01 WS-BE-COUNT            BINARY-LONG.
 01 WS-BE-HEADS.
    05 WS-BE-HEAD          BINARY-LONG OCCURS 2560 TIMES.
 01 WS-BE-DATA             PIC X(262144).
 01 WS-NAME                PIC X(32).
 01 WS-LEN                 BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-EXT                 BINARY-LONG.
 01 WS-SRC                 BINARY-LONG.
 01 WS-FLOAT               FLOAT-SHORT.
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
     MOVE "torch" TO WS-KEY
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-TORCH
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-PISTON
     MOVE "extended=false,facing=north" TO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-PISTON-N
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
     MOVE "f3 slice9: setup: the states of the standard set are found" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-STONE > 0 AND WS-TORCH > 0 AND WS-PISTON > 0 AND WS-PISTON-N > 0 AND WS-PISTON-OUT > 0 AND WS-STICKY-IN > 0
             AND WS-STICKY-OUT > 0 AND WS-HEAD > 0 AND WS-HEAD-STICKY > 0 AND WS-MOVING > 0 AND WS-MOVING-STICKY > 0
             AND WS-BOX > 0 AND WS-PISTON NOT = WS-PISTON-N AND WS-MOVING NOT = WS-MOVING-STICKY
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 5 TO WS-DATA

*>   A. Two blocks in a line (30 part 3 section 6 step 6: the block farthest from the piston moves first, and a destination
*>   cell is taken out of the vacated cells): the piston at (1, 64, 1), stones at (2, 64, 1) and (3, 64, 1); type 0.
     MOVE 1 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-PISTON TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-STONE TO WS-STATE PERFORM PUT-CELL
     MOVE 3 TO WS-X MOVE WS-STONE TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-X
     MOVE 0 TO WS-TYPE
     PERFORM FEED-EVENT
     MOVE 4 TO WS-X
     MOVE "f3 slice9: 30-3 6 step 6: two stones in a line: the far stone's record is one cell on (stone, extending, no source)" TO TL-CASE
     MOVE "found 1 kind 1 moved stone facing 5 extending 1 source 0 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 3 TO WS-X
     MOVE "f3 slice9: 30-3 6 steps 6 and 8: the near stone's record is in the far stone's old cell, which is not written as air" TO TL-CASE
     MOVE "found 1 kind 1 moved stone facing 5 extending 1 source 0 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 2 TO WS-X
     MOVE "f3 slice9: 30-3 6 step 7: the head's record is in the near stone's old cell (the head, extending, source)" TO TL-CASE
     MOVE "found 1 kind 1 moved head facing 5 extending 1 source 1 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 1 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 type 0 step 2: the piston's cell is the extended base" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell piston-out" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   B. The contract event of a plain piston whose head is still half built (30 part 3 section 3.2 types 1 and 2, steps 1, 2
*>   and 5; 7.4: the forced finish of a source piston's record leaves air): type 1 at the piston of A, no tick in between.
     MOVE 1 TO WS-TYPE
     PERFORM FEED-EVENT
     MOVE 2 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 step 1 and 7.4: the half-built head is finished at once: its record is gone and the cell is air" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell air" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 1 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 step 2: a plain piston's base is a moving piston of type normal with the retracted piston's record" TO TL-CASE
     MOVE "found 1 kind 1 moved piston facing 5 extending 0 source 1 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 3 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 step 5: a plain piston touches nothing past its head: the near stone's record stays" TO TL-CASE
     MOVE "found 1 kind 1 moved stone facing 5 extending 1 source 0 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   C. The contract event of a sticky piston while its extension is under way (3.2 step 4.2: a block two ahead that is still
*>   moving out is finished at once; 7.4: the forced finish of a pushed block places it): the sticky piston at (1, 64, 3), a
*>   stone at (2, 64, 3); type 0, then type 1.
     MOVE 3 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-STICKY-IN TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-STONE TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-X
     MOVE 0 TO WS-TYPE
     PERFORM FEED-EVENT
     MOVE 3 TO WS-X
     MOVE "f3 slice9: setup: the sticky piston's extend event leaves the pushed stone's record two ahead" TO TL-CASE
     MOVE "found 1 kind 1 moved stone facing 5 extending 1 source 0 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 2 TO WS-X
     MOVE "f3 slice9: 30-3 6 step 7: a sticky piston's head record carries the sticky head in a moving piston of type sticky" TO TL-CASE
     MOVE "found 1 kind 1 moved head-sticky facing 5 extending 1 source 1 progress 0.0 cell moving-sticky" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 1 TO WS-X
     MOVE 1 TO WS-TYPE
     PERFORM FEED-EVENT
     MOVE 3 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 step 4.2 and 7.4: the stone still moving out two ahead is finished: no record, the cell is the stone" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell stone" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 2 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 steps 1 and 4.4: the half-built sticky head is gone (air) and nothing is pulled into its cell" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell air" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 1 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 step 2: the sticky base is a moving piston of type sticky with the retracted sticky piston's record" TO TL-CASE
     MOVE "found 1 kind 1 moved sticky-in facing 5 extending 0 source 1 progress 0.0 cell moving-sticky" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   D. The drop event (3.2 step 4.3, otherwise; 12.5 last paragraph: type 2 removes the head and leaves the cell two ahead):
*>   the extended sticky piston at (1, 64, 5), its head at (2, 64, 5), a stone at (3, 64, 5); type 2.
     MOVE 5 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-STICKY-OUT TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-HEAD-STICKY TO WS-STATE PERFORM PUT-CELL
     MOVE 3 TO WS-X MOVE WS-STONE TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-X
     MOVE 2 TO WS-TYPE
     PERFORM FEED-EVENT
     MOVE 2 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 step 4.3 (12.5): a type 2 event removes the sticky piston's head: air, no record" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell air" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 3 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 step 4.3 (12.5): a type 2 event leaves the stone two ahead where it was" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell stone" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 1 TO WS-X
     MOVE "f3 slice9: 30-3 3.2 step 2: the base of the type 2 event carries the retracted sticky piston" TO TL-CASE
     MOVE "found 1 kind 1 moved sticky-in facing 5 extending 0 source 1 progress 0.0 cell moving-sticky" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   E. Another type (3.2: any other type value does nothing): the piston at (1, 64, 7), a stone at (2, 64, 7); type 3.
     MOVE 7 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-PISTON TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-STONE TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-X
     MOVE 3 TO WS-TYPE
     PERFORM FEED-EVENT
     MOVE "f3 slice9: 30-3 3.2: a Block Event of type 3 leaves the piston as it was" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell piston" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 2 TO WS-X
     MOVE "f3 slice9: 30-3 3.2: a Block Event of type 3 leaves the stone before the piston as it was" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell stone" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   F. A destroyed block (12.3: a torch at the start cell is destroyed, then the head moves in; nothing is pushed; 6 step 5):
*>   the piston at (1, 64, 9), a torch at (2, 64, 9); type 0.
     MOVE 9 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-PISTON TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-TORCH TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-X
     MOVE 0 TO WS-TYPE
     PERFORM FEED-EVENT
     MOVE 2 TO WS-X
     MOVE "f3 slice9: 30-3 12.3: with a torch before the piston the head moves into the torch's cell" TO TL-CASE
     MOVE "found 1 kind 1 moved head facing 5 extending 1 source 1 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 3 TO WS-X
     MOVE "f3 slice9: 30-3 12.3: the torch is destroyed, not pushed: the cell past it is air and has no record" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell air" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 1 TO WS-X
     MOVE "f3 slice9: 30-3 12.3: the piston with the torch before it is the extended base" TO TL-CASE
     MOVE "found 0 kind 0 moved air facing 0 extending 0 source 0 progress 0.0 cell piston-out" TO TL-EXPECTED
     PERFORM RECORD-TEXT

*>   G. A lid and a Block Update that states the box again (05a 0x08; 31 part 1 section 13.1: status, progress and open count
*>   belong to the box's block entity; 13.3): the box at (5, 64, 11), Block Event 1 with parameter 1, one tick, then the Block
*>   Update of the same state; then a Block Update of stone (moving-blocks contract section 4).
     MOVE 11 TO WS-Z
     MOVE 5 TO WS-X MOVE WS-BOX TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-TYPE
     MOVE 1 TO WS-DATA
     PERFORM FEED-EVENT
     CALL "MB-TICK" USING CLIENT-STATE
     MOVE "f3 slice9: setup: 31-1 13.3: Block Event 1 with parameter 1 makes the lid opening, 0.1 after one tick" TO TL-CASE
     MOVE "found 1 kind 2 state box facing 1 status 1 count 1 progress 0.1" TO TL-EXPECTED
     PERFORM LID-TEXT
     MOVE WS-BOX TO WS-STATE
     PERFORM FEED-UPDATE
     MOVE "f3 slice9: 31-1 13.1: a Block Update that states the same box leaves the lid's record as it was" TO TL-CASE
     MOVE "found 1 kind 2 state box facing 1 status 1 count 1 progress 0.1" TO TL-EXPECTED
     PERFORM LID-TEXT
     CALL "MB-TICK" USING CLIENT-STATE
     MOVE "f3 slice9: 31-1 13.2: the lid goes on opening after that Block Update (0.2)" TO TL-CASE
     MOVE "found 1 kind 2 state box facing 1 status 1 count 1 progress 0.2" TO TL-EXPECTED
     PERFORM LID-TEXT
     MOVE WS-STONE TO WS-STATE
     PERFORM FEED-UPDATE
     MOVE "f3 slice9: contract moving-blocks 4: a Block Update that makes the cell stone ends the lid's record" TO TL-CASE
     MOVE "found 0 kind 0 state air facing 0 status 0 count 0 progress 0.0" TO TL-EXPECTED
     PERFORM LID-TEXT
     MOVE 5 TO WS-DATA

*>   H. A replica that differs from the server's world (10.1: the event runs on the client's own copy): the replica's piston
*>   at (1, 64, 13) has a shulker box with an opening lid at (2, 64, 13) where the server has the head; type 1. Step 1 of 3.2
*>   finishes only a moving piston entity; step 5 removes the block before a plain piston.
     MOVE 13 TO WS-Z
     MOVE 1 TO WS-X MOVE WS-PISTON TO WS-STATE PERFORM PUT-CELL
     MOVE 2 TO WS-X MOVE WS-BOX TO WS-STATE PERFORM PUT-CELL
     MOVE 1 TO WS-TYPE
     MOVE 1 TO WS-DATA
     PERFORM FEED-EVENT
     MOVE "f3 slice9: setup: the box before the piston has an opening lid's record" TO TL-CASE
     MOVE "found 1 kind 2 state box facing 1 status 1 count 1 progress 0.0" TO TL-EXPECTED
     PERFORM LID-TEXT
     MOVE 5 TO WS-DATA
     MOVE 1 TO WS-X
     PERFORM FEED-EVENT
     MOVE "f3 slice9: 30-3 3.2 step 2: with a box where the head would be the base still becomes the moving piston with its record" TO TL-CASE
     MOVE "found 1 kind 1 moved piston facing 5 extending 0 source 1 progress 0.0 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 2 TO WS-X
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLK
     MOVE "f3 slice9: 30-3 3.2 steps 1 and 5: the lid's record is no moving piston (nothing placed from it); the cell before the piston is air" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   I. A chunk's moving piston entries (7.6): at (5, 64, 15) blockState the name of the piston (its default state, section 1:
*>   facing north, not extended), extending 0, source 1; at (6, 64, 15) a block name the registry does not hold (7.6 setLevel:
*>   air); at (7, 64, 15) a compound whose properties are invalid, a byte for facing (07 section 7.3: the default state).
     MOVE 15 TO WS-Z
     MOVE 5 TO WS-X MOVE WS-MOVING TO WS-STATE PERFORM PUT-CELL
     MOVE 6 TO WS-X MOVE WS-MOVING TO WS-STATE PERFORM PUT-CELL
     MOVE 7 TO WS-X MOVE WS-MOVING TO WS-STATE PERFORM PUT-CELL
     MOVE 0 TO WS-P
     CALL "PB-RESET" USING PB-BUFFER
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 8 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "blockState" TO WS-NAME MOVE 10 TO WS-LEN PERFORM PUT-TEXT
     MOVE "minecraft:piston" TO WS-NAME MOVE 16 TO WS-LEN PERFORM PUT-TEXT
     MOVE 0 TO WS-EXT
     MOVE 1 TO WS-SRC
     PERFORM PUT-REST
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 0 TO WS-I
     MOVE 5 TO WS-X
     PERFORM ADD-ENTRY
     CALL "PB-RESET" USING PB-BUFFER
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 8 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "blockState" TO WS-NAME MOVE 10 TO WS-LEN PERFORM PUT-TEXT
     MOVE "minecraft:no_such_block" TO WS-NAME MOVE 23 TO WS-LEN PERFORM PUT-TEXT
     MOVE 1 TO WS-EXT
     MOVE 0 TO WS-SRC
     PERFORM PUT-REST
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 1 TO WS-I
     MOVE 6 TO WS-X
     PERFORM ADD-ENTRY
     CALL "PB-RESET" USING PB-BUFFER
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "blockState" TO WS-NAME MOVE 10 TO WS-LEN PERFORM PUT-TEXT
     MOVE 8 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "id" TO WS-NAME MOVE 2 TO WS-LEN PERFORM PUT-TEXT
     MOVE "minecraft:piston" TO WS-NAME MOVE 16 TO WS-LEN PERFORM PUT-TEXT
     MOVE 10 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "properties" TO WS-NAME MOVE 10 TO WS-LEN PERFORM PUT-TEXT
     MOVE 1 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "facing" TO WS-NAME MOVE 6 TO WS-LEN PERFORM PUT-TEXT
     MOVE 5 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     PERFORM PUT-REST
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE 2 TO WS-I
     MOVE 7 TO WS-X
     PERFORM ADD-ENTRY
     MOVE 3 TO WS-BE-COUNT
     CALL "MB-CHUNK" USING CLIENT-STATE WS-CHX WS-CHZ WS-BE-COUNT WS-BE-HEADS WS-BE-DATA
     MOVE 5 TO WS-X
     MOVE "f3 slice9: 30-3 7.6: a chunk entry with source 1 and blockState minecraft:piston starts a source record of the default piston" TO TL-CASE
     MOVE "found 1 kind 1 moved piston-north facing 5 extending 0 source 1 progress 0.5 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 6 TO WS-X
     MOVE "f3 slice9: 30-3 7.6: a chunk entry whose blockState names no block of the registry starts a record that carries air" TO TL-CASE
     MOVE "found 1 kind 1 moved air facing 5 extending 1 source 0 progress 0.5 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     MOVE 7 TO WS-X
     MOVE "f3 slice9: 07 7.3: a blockState compound whose properties hold a byte, not a string, gives the block's default state" TO TL-CASE
     MOVE "found 1 kind 1 moved piston-north facing 5 extending 1 source 0 progress 0.5 cell moving" TO TL-EXPECTED
     PERFORM RECORD-TEXT
     STOP RUN.

 PUT-CELL.
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE.

*> Block Event (05a 0x07, id 7) of the cell (WS-X, WS-Y, WS-Z): action WS-TYPE, parameter WS-DATA, the block id of the cell.
 FEED-EVENT.
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLK
     MOVE ST-BLOCK(WS-STATE + 1) TO WS-BLOCK-ID
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-POSITION" USING PB-BUFFER WS-X WS-Y WS-Z
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-TYPE
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-DATA
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-BLOCK-ID
     MOVE 0 TO PB-POS
     MOVE 7 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

*> Block Update (05a 0x08, id 8) of the cell (WS-X, WS-Y, WS-Z) to the state WS-STATE.
 FEED-UPDATE.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-POSITION" USING PB-BUFFER WS-X WS-Y WS-Z
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-STATE
     MOVE 0 TO PB-POS
     MOVE 8 TO WS-PACKET
     CALL "PROTO-PACKET" USING CLIENT-STATE WS-CONN PB-BUFFER WS-PACKET.

 PUT-BYTE.
     CALL "PB-PUT-UBYTE" USING PB-BUFFER WS-BYTE.

*> A name or string payload: the length (2 bytes) and the text WS-NAME(1:WS-LEN).
 PUT-TEXT.
     MOVE 0 TO WS-BYTE PERFORM PUT-BYTE
     MOVE WS-LEN TO WS-BYTE PERFORM PUT-BYTE
     CALL "PB-APPEND-BYTES" USING PB-BUFFER WS-NAME WS-LEN.

*> The other keys of 7.6: facing 5 (byte), progress 0.5 (float), extending WS-EXT, source WS-SRC (bytes).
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
     MOVE WS-EXT TO WS-BYTE PERFORM PUT-BYTE
     MOVE 1 TO WS-BYTE PERFORM PUT-BYTE
     MOVE "source" TO WS-NAME MOVE 6 TO WS-LEN PERFORM PUT-TEXT
     MOVE WS-SRC TO WS-BYTE PERFORM PUT-BYTE.

*> The tag in PB-BUFFER becomes entry WS-I (from 0) of the chunk's list: local (WS-X, 64, WS-Z), type 11, data after WS-P bytes.
 ADD-ENTRY.
     COMPUTE WS-Q = WS-I * 5
     MOVE WS-X TO WS-BE-HEAD(WS-Q + 1)
     MOVE WS-Y TO WS-BE-HEAD(WS-Q + 2)
     MOVE WS-Z TO WS-BE-HEAD(WS-Q + 3)
     MOVE 11 TO WS-BE-HEAD(WS-Q + 4)
     MOVE PB-LENGTH TO WS-BE-HEAD(WS-Q + 5)
     SET ADDRESS OF B-AREA TO PB-ADDR
     MOVE B-AREA(1:PB-LENGTH) TO WS-BE-DATA(WS-P + 1:PB-LENGTH)
     ADD PB-LENGTH TO WS-P.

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
         WHEN WS-TORCH
             STRING "torch" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-PISTON
             STRING "piston" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         WHEN WS-PISTON-N
             STRING "piston-north" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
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
         WHEN WS-BOX
             STRING "box" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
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
     STRING " kind " FUNCTION TRIM(WS-E) " state " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-STATE TO WS-STATE
     PERFORM STATE-NAME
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
 END PROGRAM TEST-F3-SLICE9-COVER.
 COPY CLTEST.
