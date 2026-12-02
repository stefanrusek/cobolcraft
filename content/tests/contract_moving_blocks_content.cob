*> Contract test, provider side (content), of specs/003-vanilla-movement/contracts/moving-blocks.md section 3, over the test world of
*> content/tests/MOWORLD.cpy with the standard set: the structure resolver (PST-RESOLVE, lists in PSTATE.cpy) and the move plan on
*> the examples of docs/protocol/30-redstone-3-pistons.md section 12; MOVING-TICK (30 part 3 section 7.2; 31 part 1 sections 13.2
*> and 14 example 6); MOVING-SHAPE (51 sections 3.8.8 and 3.8.9, the no-clip direction of 30 part 3 section 7.5); MOVING-PUSH
*> (30 part 3 sections 8.1, 8.4 and 12.7; 51 section 3.8.8 for the lid's swept slab).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOVING-BLOCKS-CONTENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONTENT.
 COPY CTMWORLD.
 COPY CTMOVING.
 COPY CTMOTION.
 01 WS-MVEC.
    05 WS-MV               FLOAT-LONG OCCURS 3 TIMES.
 01 WS-MKIND               BINARY-LONG.
 01 WS-MFROMG.
    05 WS-MFROM            FLOAT-LONG OCCURS 3 TIMES.
 01 WS-MTOG.
    05 WS-MTO              FLOAT-LONG OCCURS 3 TIMES.
 COPY CTBSHAPE.
 COPY PSTATE.
 01 WS-KEY                 PIC X(40).
 01 WS-PROPS               PIC X(80).
 01 WS-STONE               BINARY-LONG.
 01 WS-OBSIDIAN            BINARY-LONG.
 01 WS-TORCH               BINARY-LONG.
 01 WS-SLIME               BINARY-LONG.
 01 WS-HONEY               BINARY-LONG.
 01 WS-PISTON              BINARY-LONG.
 01 WS-STICKY              BINARY-LONG.
 01 WS-BOX-STATE           BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-PX                  BINARY-LONG VALUE 0.
 01 WS-PY                  BINARY-LONG VALUE 0.
 01 WS-PZ                  BINARY-LONG VALUE 0.
 01 WS-EAST                BINARY-LONG VALUE 5.
 01 WS-EXT                 BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-E                   PIC -(5)9.
 01 WS-F                   PIC -(3)9.999.
 01 WS-ENDED               BINARY-LONG.
 01 WS-NOTICE              BINARY-LONG.
 01 WS-NOCLIP              BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-STEP                BINARY-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-DIR                 BINARY-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-IS-SLIME            BINARY-LONG.
 01 WS-PLAN-IN.
    05 WS-I1               BINARY-LONG VALUE 1.
    05 WS-I3               BINARY-LONG VALUE 4.
    05 WS-ZERO             BINARY-LONG VALUE 0.
    05 WS-ZERO2            BINARY-LONG VALUE 0.
    05 WS-ZERO3            BINARY-LONG VALUE 0.
    05 WS-ZERO4            BINARY-LONG VALUE 0.
    05 WS-ZERO5            BINARY-LONG VALUE 0.
    05 WS-NP               BINARY-LONG VALUE 1.
    05 WS-PY4              BINARY-LONG VALUE 4.
    05 WS-PZ4              BINARY-LONG VALUE 4.
 01 WS-PLG.
    05 WS-PL               BINARY-LONG OCCURS 64 TIMES.
 01 WS-DLG.
    05 WS-DL               BINARY-LONG OCCURS 64 TIMES.
 01 WS-OPG.
    05 WS-OP               BINARY-LONG OCCURS 64 TIMES.
 01 WS-NOPS                BINARY-LONG.
 01 WS-C.
    05 WS-C1               BINARY-LONG.
    05 WS-C2               BINARY-LONG.
    05 WS-C3               BINARY-LONG.
    05 WS-C4               BINARY-LONG.
    05 WS-C5               BINARY-LONG.
    05 WS-C6               BINARY-LONG.
    05 WS-C7               BINARY-LONG.
 01 WS-PLAN                BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     CALL "BSH-BUILD"
     MOVE SPACES TO WS-PROPS
     MOVE "stone" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STONE
     MOVE "obsidian" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-OBSIDIAN
     MOVE "torch" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-TORCH
     MOVE "slime_block" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SLIME
     MOVE "honey_block" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-HONEY
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-PISTON
     MOVE "sticky_piston" TO WS-KEY
     MOVE "extended=true,facing=east" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STICKY
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-BOX-STATE
     SET MW-CELL-PROGRAM TO ENTRY "TEST-MOWORLD-CELL"
     SET MW-MOVING-PROGRAM TO NULL
     MOVE 1 TO MW-HANDLE
     MOVE -64 TO MW-MIN-Y
     MOVE 384 TO MW-HEIGHT
     MOVE 0 TO MW-FAST-LAVA

*>   The resolver (30 part 3 section 12).
     PERFORM NEW-PISTON
     MOVE 1 TO WS-X
     PERFORM SET-STONE
     MOVE "contract moving blocks content: 12.1 a stone before an extending piston is the one pushed block" TO TL-CASE
     MOVE "ok 1 push 1,0,0 destroy" TO TL-EXPECTED
     PERFORM RESOLVE-EXTEND
     PERFORM VARYING WS-X FROM 2 BY 1 UNTIL WS-X > 12
         PERFORM SET-STONE
     END-PERFORM
     MOVE "contract moving blocks content: 12.2 twelve stones are pushed" TO TL-CASE
     MOVE "ok 1 push 1,0,0 2,0,0 3,0,0 4,0,0 5,0,0 6,0,0 7,0,0 8,0,0 9,0,0 10,0,0 11,0,0 12,0,0 destroy" TO TL-EXPECTED
     PERFORM RESOLVE-EXTEND
     MOVE 13 TO WS-X
     PERFORM SET-STONE
     MOVE "contract moving blocks content: 12.2 a thirteenth stone blocks the piston" TO TL-CASE
     MOVE 1 TO WS-EXT
     CALL "PST-RESOLVE" USING MW-WORLD WS-PX WS-PY WS-PZ WS-EAST WS-EXT WS-OK
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-OK TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM NEW-PISTON
     MOVE 1 TO WS-X
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-OBSIDIAN
     MOVE "contract moving blocks content: 12.3 obsidian blocks the piston" TO TL-CASE
     MOVE 1 TO WS-EXT
     CALL "PST-RESOLVE" USING MW-WORLD WS-PX WS-PY WS-PZ WS-EAST WS-EXT WS-OK
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-OK TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-TORCH
     MOVE "contract moving blocks content: 12.3 a torch is destroyed and nothing is pushed" TO TL-CASE
     MOVE "ok 1 push destroy 1,0,0" TO TL-EXPECTED
     PERFORM RESOLVE-EXTEND
     PERFORM NEW-PISTON
     MOVE 1 TO WS-X
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-SLIME
     MOVE 1 TO WS-Y
     PERFORM SET-STONE
     MOVE 0 TO WS-Y
     MOVE 1 TO WS-Z
     PERFORM SET-STONE
     MOVE "contract moving blocks content: 12.4 a slime block takes the stones above and south of it" TO TL-CASE
     MOVE "ok 1 push 1,0,0 1,1,0 1,0,1 destroy" TO TL-EXPECTED
     PERFORM RESOLVE-EXTEND
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-HONEY
     MOVE "contract moving blocks content: 12.4 honey beside the slime block is not dragged" TO TL-CASE
     MOVE "ok 1 push 1,0,0 1,1,0 destroy" TO TL-EXPECTED
     PERFORM RESOLVE-EXTEND
     PERFORM NEW-PISTON
     CALL "TEST-MOWORLD-SET" USING WS-PX WS-PY WS-PZ WS-STICKY
     MOVE 2 TO WS-X
     PERFORM SET-STONE
     MOVE "contract moving blocks content: 12.5 a retracting sticky piston pulls the stone two ahead" TO TL-CASE
     MOVE "ok 1 push 2,0,0 destroy" TO TL-EXPECTED
     MOVE 0 TO WS-EXT
     PERFORM RESOLVE

*>   The move plan (30 part 3 section 6, example 12.1 on the grid of the plan: piston (4,4,4) facing east, the pushed cell 821).
     MOVE 821 TO WS-PL(1)
     CALL "RS1-PISTON-MOVEPLAN" USING WS-I1 WS-EAST WS-I3 WS-PY4 WS-PZ4 WS-ZERO WS-NP WS-PLG WS-ZERO2 WS-DLG WS-ZERO3 WS-ZERO4
         WS-ZERO5 WS-NOPS WS-OPG
     MOVE "contract moving blocks content: 12.1 the plan is a moving block at the destination, the head, and their notices" TO TL-CASE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-NOPS OR WS-I > 8
         MOVE WS-OP(WS-I) TO WS-E
         STRING FUNCTION TRIM(WS-E) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     END-PERFORM
     MOVE "30822 40821 80821 90821" TO TL-EXPECTED
     PERFORM ASSERT-T
     MOVE 1 TO WS-C1 WS-C3 WS-C5 WS-C6
     MOVE 0 TO WS-C2 WS-C4 WS-C7
     CALL "RS1-PISTON-CONTRACT-PLAN" USING WS-C1 WS-C2 WS-C3 WS-C4 WS-C5 WS-C6 WS-C7 WS-PLAN
     MOVE "contract moving blocks content: 12.5 a sticky retraction of type 1 before a pushable block moves blocks (plan 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-PLAN TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 2 TO WS-C3
     CALL "RS1-PISTON-CONTRACT-PLAN" USING WS-C1 WS-C2 WS-C3 WS-C4 WS-C5 WS-C6 WS-C7 WS-PLAN
     MOVE "contract moving blocks content: 12.5 a retraction of type 2 only removes the head (plan 2)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE WS-PLAN TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   MOVING-TICK, a moving piston (30 part 3 section 7.2): 0.5, 1.0, then the end with the neighbour notice.
     PERFORM NEW-STONE-RECORD
     MOVE "contract moving blocks content: a moving piston has progress 0.5 after its first tick" TO TL-CASE
     MOVE "old 0.000 now 0.500 status 0 ended 0 notice 0" TO TL-EXPECTED
     PERFORM TICK-ONCE
     MOVE "contract moving blocks content: a moving piston has progress 1 after its second tick" TO TL-CASE
     MOVE "old 0.500 now 1.000 status 0 ended 0 notice 0" TO TL-EXPECTED
     PERFORM TICK-ONCE
     MOVE "contract moving blocks content: a moving piston ends on its third tick and tells the neighbours" TO TL-CASE
     MOVE "old 1.000 now 1.000 status 0 ended 1 notice 1" TO TL-EXPECTED
     PERFORM TICK-ONCE
*>   MOVING-TICK, a lid (31 part 1 section 13.2 and section 14 example 6).
     PERFORM NEW-LID-RECORD
     MOVE "contract moving blocks content: an opening lid has progress 0.1 after its first tick and tells the neighbours" TO TL-CASE
     MOVE "old 0.000 now 0.100 status 1 ended 0 notice 1" TO TL-EXPECTED
     PERFORM TICK-ONCE
     MOVE "contract moving blocks content: an opening lid tells nobody on its second tick" TO TL-CASE
     MOVE "old 0.100 now 0.200 status 1 ended 0 notice 0" TO TL-EXPECTED
     PERFORM TICK-ONCE
     PERFORM 7 TIMES
         CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     END-PERFORM
     MOVE "contract moving blocks content: an opening lid is opened on its tenth tick" TO TL-CASE
     MOVE "old 0.900 now 1.000 status 2 ended 1 notice 1" TO TL-EXPECTED
     PERFORM TICK-ONCE
     MOVE "contract moving blocks content: an opened lid stays at 1" TO TL-CASE
     MOVE "old 1.000 now 1.000 status 2 ended 0 notice 0" TO TL-EXPECTED
     PERFORM TICK-ONCE
     MOVE 3 TO MV-STATUS
     MOVE "contract moving blocks content: a closing lid tells the neighbours on its first tick" TO TL-CASE
     MOVE "old 1.000 now 0.900 status 3 ended 0 notice 1" TO TL-EXPECTED
     PERFORM TICK-ONCE
     PERFORM 8 TIMES
         CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     END-PERFORM
     MOVE "contract moving blocks content: a closing lid is closed on its tenth tick" TO TL-CASE
     MOVE "old 0.100 now 0.000 status 0 ended 1 notice 1" TO TL-EXPECTED
     PERFORM TICK-ONCE

*>   MOVING-SHAPE (51 section 3.8.9 example: an extending source piston facing up at progress 0.5).
     PERFORM NEW-STONE-RECORD
     MOVE 1 TO MV-FACING MV-SOURCE
     MOVE 0.5 TO MV-PROGRESS
     MOVE -1 TO WS-NOCLIP
     MOVE "contract moving blocks content: the head of an extending piston facing up at 0.5 is the short head 8 pixels down" TO TL-CASE
     MOVE "0,4,0,16,8,16 6,-8,6,10,4,10" TO TL-EXPECTED
     PERFORM SHAPE-TEXT
     MOVE 1 TO WS-NOCLIP
     MOVE "contract moving blocks content: with the no-clip direction of its movement the moving block has no shape" TO TL-CASE
     MOVE SPACES TO TL-EXPECTED
     PERFORM SHAPE-TEXT
     PERFORM NEW-STONE-RECORD
     MOVE 0.5 TO MV-PROGRESS
     MOVE -1 TO WS-NOCLIP
     MOVE "contract moving blocks content: a stone pushed east at 0.5 is the cube 8 pixels west of its cell" TO TL-CASE
     MOVE "-8,0,0,8,16,16" TO TL-EXPECTED
     PERFORM SHAPE-TEXT
     PERFORM NEW-LID-RECORD
     MOVE 0.5 TO MV-PROGRESS
     MOVE "contract moving blocks content: a lid facing up at 0.5 is the cube 4 pixels higher (51 section 3.8.8)" TO TL-CASE
     MOVE "0,0,0,16,20,16" TO TL-EXPECTED
     PERFORM SHAPE-TEXT

*>   MOVING-PUSH (30 part 3 section 12.7): the stone of cell (2,64,0) moves east from x 1; the slab is x 2 to 2.5.
     PERFORM NEW-STONE-RECORD
     MOVE 1 TO WS-STEP
     MOVE 2.2 TO WS-B(1)
     MOVE 64.0 TO WS-B(2)
     MOVE 0.2 TO WS-B(3)
     MOVE 2.8 TO WS-B(4)
     MOVE 65.8 TO WS-B(5)
     MOVE 0.8 TO WS-B(6)
     MOVE "contract moving blocks content: 12.7 a box 0.3 inside the slab is pushed east by 0.31" TO TL-CASE
     MOVE "dir 5 distance 0.310 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT
     MOVE WS-SLIME TO MV-STATE
     MOVE "contract moving blocks content: a slime block also launches the box" TO TL-CASE
     MOVE "dir 5 distance 0.310 slime 1" TO TL-EXPECTED
     PERFORM PUSH-TEXT
     MOVE WS-STONE TO MV-STATE
     MOVE 2.6 TO WS-B(1)
     MOVE 3.2 TO WS-B(4)
     MOVE "contract moving blocks content: a box beyond the slab is not pushed" TO TL-CASE
     MOVE "dir 5 distance 0.000 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT
*>   The base rule (30 part 3 section 8.4): a retracting source piston facing east in cell (0,64,0), a box 0.1 inside the cell.
     PERFORM NEW-STONE-RECORD
     MOVE 0 TO MV-X MV-EXTENDING
     MOVE 1 TO MV-SOURCE
     MOVE WS-PISTON TO MV-STATE
     MOVE 2 TO WS-STEP
     MOVE 0.9 TO WS-B(1)
     MOVE 1.5 TO WS-B(4)
     MOVE "contract moving blocks content: a box 0.1 inside the base cell of a retracting piston goes back east by 0.12" TO TL-CASE
     MOVE "dir 5 distance 0.120 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT
*>   The lid (51 section 3.8.8): facing up in cell (0,64,0), stored progress 0 to 0.1: the slab is y 65 to 65.1.
     PERFORM NEW-LID-RECORD
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     MOVE 1 TO WS-STEP
     MOVE 0.2 TO WS-B(1)
     MOVE 0.8 TO WS-B(4)
     MOVE 65.05 TO WS-B(2)
     MOVE 66.85 TO WS-B(5)
     MOVE "contract moving blocks content: a box in the slab of an opening lid is pushed up by 0.11" TO TL-CASE
     MOVE "dir 1 distance 0.110 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT
     MOVE 65.2 TO WS-B(2)
     MOVE 67.0 TO WS-B(5)
     MOVE "contract moving blocks content: a box above the slab of the lid is not pushed" TO TL-CASE
     MOVE "dir 1 distance 0.000 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT

*>   The engine entries of section 3 on a player's motion state (59 sections 9.2 and 10.5; 30 part 3 sections 8.1, 8.3, 12.7).
     PERFORM NEW-STONE-RECORD
     PERFORM NEW-MOTION
     MOVE 2.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "contract moving blocks content: MOTION-PISTON 12.7: a player 0.3 inside the slab is moved east by 0.31" TO TL-CASE
     MOVE 28100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 10000
     PERFORM ASSERT-N
     MOVE "contract moving blocks content: MOTION-PISTON leaves no movement record (59 9.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-REC-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE WS-SLIME TO MV-STATE
     PERFORM NEW-MOTION
     MOVE 2.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "contract moving blocks content: MOTION-PISTON with a slime block sets the velocity on the axis to 1.0" TO TL-CASE
     MOVE 10000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VX * 10000
     PERFORM ASSERT-N
     PERFORM NEW-MOTION
     MOVE 0.5 TO MO-X MO-Z
     MOVE 100 TO MO-Y
     MOVE 0.51 TO WS-MV(1)
     MOVE 0 TO WS-MV(2) WS-MV(3)
     MOVE MO-KIND-PISTON TO WS-MKIND
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-MVEC WS-MKIND
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-MVEC WS-MKIND
     MOVE "contract moving blocks content: MOTION-MOVE with the mover kind piston moves at most 0.51 on an axis in a tick" TO TL-CASE
     MOVE 10100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-X * 10000
     PERFORM ASSERT-N
     MOVE 1 TO MO-REC-COUNT
     MOVE MO-X TO WS-MFROM(1) WS-MTO(1)
     MOVE MO-Y TO WS-MFROM(2) WS-MTO(2)
     MOVE MO-Z TO WS-MFROM(3) WS-MTO(3)
     CALL "MOTION-BLOCKS-ONCE" USING MO-STATE MW-WORLD WS-MFROMG WS-MTOG
     MOVE "contract moving blocks content: MOTION-BLOCKS-ONCE drops the latest movement record" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-REC-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   MOTION-SHULKER (31 part 1 section 13.5; 59 section 10.5): the lid of section 14 example 6 after its first tick, a player
*>   standing on the box.
     PERFORM NEW-LID-RECORD
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     PERFORM NEW-MOTION
     MOVE 0.5 TO MO-X MO-Z
     MOVE 65 TO MO-Y
     MOVE 0.3 TO MO-VZ
     CALL "MOTION-SHULKER" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "contract moving blocks content: MOTION-SHULKER moves a player on an opening lid up by 0.11" TO TL-CASE
     MOVE 651100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-Y * 10000
     PERFORM ASSERT-N
     MOVE "contract moving blocks content: MOTION-SHULKER leaves the velocity (no pending multiplier)" TO TL-CASE
     MOVE 3000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MO-VZ * 10000
     PERFORM ASSERT-N
     MOVE "contract moving blocks content: a shulker move is recorded for the next pass (59 9.2)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-REC-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

*> A cleared motion state of a standing player with no effects.
 NEW-MOTION.
     INITIALIZE MO-STATE
     MOVE -1 TO MO-JUMP-BOOST MO-LEVITATION
     MOVE 0 TO MWC-FEET-Y MWC-FALL-DISTANCE MWC-DESCENDING MWC-SNOW-WALKER
     MOVE -1 TO MWC-NOCLIP.

 NEW-PISTON.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-X WS-Y WS-Z
     CALL "TEST-MOWORLD-SET" USING WS-PX WS-PY WS-PZ WS-PISTON.

 SET-STONE.
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STONE.

 RESOLVE-EXTEND.
     MOVE 1 TO WS-EXT
     PERFORM RESOLVE.

 RESOLVE.
     CALL "PST-RESOLVE" USING MW-WORLD WS-PX WS-PY WS-PZ WS-EAST WS-EXT WS-OK
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     MOVE WS-OK TO WS-E
     STRING "ok " FUNCTION TRIM(WS-E) " push" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PS-NPUSH
         MOVE PS-P-X(WS-I) TO WS-E
         STRING " " FUNCTION TRIM(WS-E) "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         MOVE PS-P-Y(WS-I) TO WS-E
         STRING FUNCTION TRIM(WS-E) "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         MOVE PS-P-Z(WS-I) TO WS-E
         STRING FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     END-PERFORM
     STRING " destroy" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PS-NDEST
         MOVE PS-D-X(WS-I) TO WS-E
         STRING " " FUNCTION TRIM(WS-E) "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         MOVE PS-D-Y(WS-I) TO WS-E
         STRING FUNCTION TRIM(WS-E) "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         MOVE PS-D-Z(WS-I) TO WS-E
         STRING FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     END-PERFORM
     PERFORM ASSERT-T.

 NEW-STONE-RECORD.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE 1 TO MV-HANDLE
     MOVE 2 TO MV-X
     MOVE 64 TO MV-Y
     MOVE 0 TO MV-Z
     MOVE WS-STONE TO MV-STATE
     MOVE 5 TO MV-FACING
     MOVE 1 TO MV-EXTENDING
     MOVE 0 TO MV-SOURCE.

 NEW-LID-RECORD.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-SHULKER TO MV-KIND
     MOVE 1 TO MV-HANDLE
     MOVE 0 TO MV-X MV-Z
     MOVE 64 TO MV-Y
     MOVE WS-BOX-STATE TO MV-STATE
     MOVE 1 TO MV-FACING
     MOVE 1 TO MV-STATUS MV-OPEN-COUNT.

 TICK-ONCE.
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     COMPUTE WS-F ROUNDED = MV-PROGRESS-OLD
     STRING "old " FUNCTION TRIM(WS-F) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     COMPUTE WS-F ROUNDED = MV-PROGRESS
     STRING " now " FUNCTION TRIM(WS-F) " status " FUNCTION CHAR(MV-STATUS + 49) " ended " FUNCTION CHAR(WS-ENDED + 49)
         " notice " FUNCTION CHAR(WS-NOTICE + 49) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     PERFORM ASSERT-T.

 SHAPE-TEXT.
     CALL "MOVING-SHAPE" USING MV-RECORD WS-NOCLIP WS-SHAPE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > BSH-N(WS-SHAPE + 1)
         IF WS-I > 1
             STRING " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         END-IF
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 6
             COMPUTE WS-E = BSH-V(WS-SHAPE + 1, WS-I, WS-J) / 1000
             IF WS-J > 1
                 STRING "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
             END-IF
             STRING FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         END-PERFORM
     END-PERFORM
     PERFORM ASSERT-T.

 PUSH-TEXT.
     CALL "MOVING-PUSH" USING MV-RECORD WS-STEP WS-BOX WS-DIR WS-DIST WS-IS-SLIME
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-DIR TO WS-E
     COMPUTE WS-F ROUNDED = WS-DIST
     STRING "dir " FUNCTION TRIM(WS-E) " distance " FUNCTION TRIM(WS-F) " slime " FUNCTION CHAR(WS-IS-SLIME + 49)
         DELIMITED BY SIZE INTO TL-OBSERVED
     PERFORM ASSERT-T.

 ASSERT-T.
     MOVE SPACE TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM CONTRACT-MOVING-BLOCKS-CONTENT.
 COPY TESTSTATE.
 COPY MOWORLD.
