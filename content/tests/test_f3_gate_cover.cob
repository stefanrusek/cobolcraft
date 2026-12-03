*> Implementation test of the lines of content/src that only client and core tests ran (the content gate of feature 003), over the
*> test world of content/tests/MOWORLD.cpy with the standard set. Every expected value is worked from the documents:
*>   MOTION-LEG-CELLS: docs/protocol/59-player-movement-simulation.md section 9.3, the corner vector of a leg whose smallest
*>     component is z.
*>   MOTION-MOVE with MOTION-STEP-UP: docs/protocol/51-block-shapes.md section 6.1 steps 6 and 7 (several candidate heights, tried
*>     in ascending order; the first that gains horizontal travel wins).
*>   MOTION-COLLIDES: the standing box of docs/protocol/53-player-poses.md section 2.1 (0.6 wide, 1.8 high) against a full cube.
*>   MOTION-BACKOFF: 53 section 5.3 step 2 (z alone) with the probe of 5.2.
*>   LV-RESTITUTE: docs/protocol/44-residual-mob-questions-5-overworld-hostile.md section 4.3 (59 section 8.2; gravity 0.08, the
*>     vertical drag 0.98 of 59 section 4.2).
*>   MOTION-CELL-FLOW, MOTION-FLUIDS: docs/protocol/29a-fluids.md sections 1.2 (block level to fluid state), 1.3 (own height),
*>     1.4 (flow vector) and 8.2, 8.3 (the current of a Player: the averaged flow times 0.014).
*>   MOVING-TICK: docs/protocol/31-block-entities-1-shared-model-and-containers.md section 13.2 (a closed lid).
*>   MOVING-PISTON-BOXES, MOVING-PUSH, MOTION-PISTON: docs/protocol/30-redstone-3-pistons.md sections 7.1, 7.5, 8.1, 8.2 and 8.4;
*>     the head boxes of 51 rule R-E26.
*>   PST-PUSHABLE, PST-RESOLVE, RS1-PSR-STICK, RS1-PSR-CELL: 30 part 3 sections 4.2, 4.3, 4.5, 5.1 and 5.3.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-GATE-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 COPY CTMOVING.
 COPY CTMCELLS.
 COPY PSTATE.
 01 GC-BUDGET              BINARY-LONG.
 01 GC-I                   BINARY-LONG.
 01 GC-J                   BINARY-LONG.
 01 GC-P                   BINARY-LONG.
 01 GC-ED                  PIC -(5)9.
 01 GC-FD                  PIC -(3)9.999.
 01 GC-TEXT                PIC X(200).
 01 GC-SLAB                BINARY-LONG.
 01 GC-CARPET              BINARY-LONG.
 01 GC-BEDROCK             BINARY-LONG.
 01 GC-OBSIDIAN            BINARY-LONG.
 01 GC-TORCH               BINARY-LONG.
 01 GC-PISTON-EAST         BINARY-LONG.
 01 GC-BOX-UP              BINARY-LONG.
 01 GC-FLOW1               BINARY-LONG.
 01 GC-FLOW2               BINARY-LONG.
 01 GC-FLOW3               BINARY-LONG.
 01 GC-FALL8               BINARY-LONG.
 01 GC-PUT                 BINARY-LONG.
 01 GC-FX                  FLOAT-LONG.
 01 GC-FY                  FLOAT-LONG.
 01 GC-FZ                  FLOAT-LONG.
 01 GC-HIT                 BINARY-LONG.
 01 GC-DX                  FLOAT-LONG.
 01 GC-DZ                  FLOAT-LONG.
 01 GC-VY                  FLOAT-LONG.
 01 GC-MOVED               FLOAT-LONG.
 01 GC-BLOCK               FLOAT-LONG.
 01 GC-SUPPRESS            BINARY-LONG.
 01 GC-RESULT              FLOAT-LONG.
 01 GC-FLUID               BINARY-LONG VALUE 1.
 01 GC-AMOUNT              BINARY-LONG.
 01 GC-FALLING             BINARY-LONG.
 01 GC-FLOW-X              FLOAT-LONG.
 01 GC-FLOW-Z              FLOAT-LONG.
 01 GC-ENDED               BINARY-LONG.
 01 GC-NOTICE              BINARY-LONG.
 01 GC-MODE                BINARY-LONG VALUE 2.
 01 GC-BOXES.
    05 GC-BN               BINARY-LONG.
    05 GC-BROW OCCURS 16 TIMES.
       10 GC-BV            BINARY-LONG OCCURS 6 TIMES.
 01 GC-STEP                BINARY-LONG.
 01 GC-EBOX.
    05 GC-E                FLOAT-LONG OCCURS 6 TIMES.
 01 GC-DIR                 BINARY-LONG.
 01 GC-DIST                FLOAT-LONG.
 01 GC-IS-SLIME            BINARY-LONG.
 01 GC-PX                  BINARY-LONG VALUE 0.
 01 GC-PY                  BINARY-LONG VALUE 0.
 01 GC-PZ                  BINARY-LONG VALUE 0.
 01 GC-EAST                BINARY-LONG VALUE 5.
 01 GC-FACING              BINARY-LONG VALUE 5.
 01 GC-EXT                 BINARY-LONG VALUE 1.
 01 GC-ALLOW               BINARY-LONG VALUE 1.
 01 GC-OK                  BINARY-LONG.
 01 GC-PUSHABLE            BINARY-LONG.
 01 GC-KA                  BINARY-LONG.
 01 GC-KB                  BINARY-LONG.
 01 GC-STICK               BINARY-LONG.
 01 GC-CELL-KIND           BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE "stone_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-SLAB
     MOVE SPACES TO WS-PROPS
     MOVE "white_carpet" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-CARPET
     MOVE "bedrock" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-BEDROCK
     MOVE "obsidian" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-OBSIDIAN
     MOVE "torch" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-TORCH
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-PISTON-EAST
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-BOX-UP
     MOVE "water" TO WS-KEY
     MOVE "level=1" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-FLOW1
     MOVE "level=2" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-FLOW2
     MOVE "level=3" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-FLOW3
     MOVE "level=8" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS GC-FALL8

*>   59 section 9.3, the corner walk of a leg whose smallest component is z. The leg d = (2, -1, 0) ends with the feet at
*>   (2.5, 64, 0.5), standing box: E is x 2.2 to 2.8, y 64 to 65.8, z 0.2 to 0.8 (shrunk by 1.0E-5), S is E moved by -d: x 0.2 to
*>   0.8, y 65 to 66.8. Signs (+1, -1, +1); |z| is the smallest, so the corner vector is (-sy, sx, -sz) = (1, 1, -1); p1 =
*>   (2.8, 65.8, 0.2), p0 = (0.8, 66.8, 0.2), in the cell (0, 66, 0). Directional order: y downward outermost, then x upward.
*>   (a) The cells of S: (0,66,0), (0,65,0), step 0.
*>   (b) Parameters: x 0.5 x (1 - 0.8) = 0.1, y 1 x 0.8 = 0.8, z the largest double. First advance x at 0.1 into (1,66,0): the
*>   entry point is (1.0, 66.7, 0.2), clamped to x 1.00001; the opposite cell is floor of (1.00001 - 0.6, 66.7 - 1.8, 0.2 + 0.6) =
*>   (0, 64, 0); the block x 0 to 1, y 66 down to 64 lists (1,66,0), (1,65,0), (0,64,0), (1,64,0), step 1. Second advance x at 0.6
*>   into (2,66,0): entry (2.0, 66.2, 0.2), opposite floor of (1.4, 64.4, 0.8) = (1, 64, 0): lists (2,66,0), (2,65,0), (2,64,0),
*>   step 2. Third advance y at 0.8 into (2,65,0): every cell of its block is listed. Then all parameters exceed 1.
*>   (c) The cells of E, (2,64,0) and (2,65,0), are listed.
     MOVE 0.3 TO MC-HALF
     MOVE 1.8 TO MC-HEIGHT
     MOVE 2.5 TO MC-END(1)
     MOVE 64 TO MC-END(2)
     MOVE 0.5 TO MC-END(3)
     MOVE 2 TO MC-D(1)
     MOVE -1 TO MC-D(2)
     MOVE 0 TO MC-D(3)
     MOVE 16 TO GC-BUDGET
     CALL "MOTION-LEG-CELLS" USING MC-LEG GC-BUDGET MC-CELLS
     MOVE "f3 gate cover: cells 59 9.3 leg (2, -1, 0): z is the smallest, corner (1, 1, -1); the blocks under the corner are listed" TO TL-CASE
     MOVE "0,66,0@0 0,65,0@0 1,66,0@1 1,65,0@1 0,64,0@1 1,64,0@1 2,66,0@2 2,65,0@2 2,64,0@2" TO TL-EXPECTED
     PERFORM ASSERT-CELLS

*>   51 section 6.1 steps 6 and 7. A stone floor at y 63; bottom slabs (top 0.5) in (0,64,1) and (0,64,2), a carpet (top 0.0625,
*>   1 pixel) in (1,64,1). The player stands at (1.0, 64, 0.5) on the ground (box x 0.7 to 1.3, z 0.2 to 0.8) and moves
*>   (0, 0, 1.3). r: z is stopped by the slab at z 1.0 (0.2 of travel). Candidate heights of the colliders in the grown box:
*>   0.0625 (the carpet) and 0.5 (the slabs), tried in ascending order. 0.0625: the slab still stops z at 1.0, no gain. 0.5: up
*>   0.5 is free and z is free over the slabs: the move is (0, 0.5, 1.3).
     CALL "TEST-MOWORLD-RESET"
     MOVE 63 TO WS-CY
     PERFORM VARYING WS-CX FROM 0 BY 1 UNTIL WS-CX > 1
         PERFORM VARYING WS-CZ FROM 0 BY 1 UNTIL WS-CZ > 3
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
         END-PERFORM
     END-PERFORM
     MOVE 64 TO WS-CY
     MOVE 0 TO WS-CX
     MOVE 1 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-SLAB
     MOVE 2 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-SLAB
     MOVE 1 TO WS-CX
     MOVE 1 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-CARPET
     PERFORM NEW-PLAYER
     MOVE 1 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE 0 TO WS-V(1) WS-V(2)
     MOVE 1.3 TO WS-V(3)
     MOVE MO-KIND-OWN TO WS-MKIND
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "f3 gate cover: step-up 51 6.1: carpet 0.0625 and slabs 0.5: the lower candidate gains nothing, 0.5 wins: z 0.5 to 1.8" TO TL-CASE
     MOVE 1.8 TO WS-WANT
     MOVE MO-Z TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: step-up 51 6.1: the winning candidate 0.5 puts the feet at 64.5" TO TL-CASE
     MOVE 64.5 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: step-up 51 6.1: the collided movement's y is 0.5" TO TL-CASE
     MOVE 0.5 TO WS-WANT
     MOVE MO-MOVE-Y TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: step-up 51 6.1: the collided movement's z is the requested 1.3" TO TL-CASE
     MOVE 1.3 TO WS-WANT
     MOVE MO-MOVE-Z TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: step-up 51 6.1: x stays 1.0" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   MOTION-COLLIDES: the standing box (53 section 2.1: 0.6 wide, 1.8 high) against the full cube of a stone in (0, 64, 0).
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     MOVE 64 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     PERFORM NEW-PLAYER
     MOVE 0.5 TO GC-FX GC-FZ
     MOVE 64.5 TO GC-FY
     MOVE "f3 gate cover: collides 53 2.1: feet inside the stone's cell: hit" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM COLLIDES-N
     MOVE 65 TO GC-FY
     MOVE "f3 gate cover: collides 53 2.1: feet on the stone's top face (y 65): no hit" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM COLLIDES-N
     MOVE 62.21 TO GC-FY
     MOVE "f3 gate cover: collides 53 2.1: feet 62.21, the box 1.8 high ends at 64.01, in the stone: hit" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM COLLIDES-N
     MOVE 62.19 TO GC-FY
     MOVE "f3 gate cover: collides 53 2.1: feet 62.19, the box ends at 63.99, under the stone: no hit" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM COLLIDES-N
     MOVE 64 TO GC-FY
     MOVE 1.29 TO GC-FX
     MOVE "f3 gate cover: collides 53 2.1: x 1.29, the box 0.6 wide starts at 0.99, in the stone: hit" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM COLLIDES-N
     MOVE 1.31 TO GC-FX
     MOVE "f3 gate cover: collides 53 2.1: x 1.31, the box starts at 1.01, beside the stone: no hit" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM COLLIDES-N

*>   53 section 5.3 step 2 (z alone), the probe of 5.2 with H 0.6. A stone in (0, 63, 0), top at y 64; the player's feet at y 64.
*>   Box min z 0.99 (centre 1.29), dz 0.065: the probe at 1.055 is past the block, the footprint could fall; |0.065| > 0.05 so
*>   dz = 0.015; the probe at 1.005 could fall; |0.015| <= 0.05 so dz = 0.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     MOVE 63 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 1.29 TO MO-Z
     MOVE 0 TO GC-DX
     MOVE 0.065 TO GC-DZ
     CALL "MOTION-BACKOFF" USING MO-STATE MW-WORLD GC-DX GC-DZ
     MOVE "f3 gate cover: edge 53 5.3 step 2: box min z 0.99, dz 0.065: reduced to 0.015, then to 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE GC-DZ TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: edge 53 5.3 step 2: the x of 0 stays 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE GC-DX TO WS-GOT
     PERFORM NEAR
*>   Toward -z: box max z 0.01 (centre -0.29), dz -0.03: the probe's max z at -0.02 is off the block; |-0.03| <= 0.05: dz = 0.
     MOVE -0.29 TO MO-Z
     MOVE 0 TO GC-DX
     MOVE -0.03 TO GC-DZ
     CALL "MOTION-BACKOFF" USING MO-STATE MW-WORLD GC-DX GC-DZ
     MOVE "f3 gate cover: edge 53 5.3 step 2: box max z 0.01, dz -0.03 (not over 0.05): 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE GC-DZ TO WS-GOT
     PERFORM NEAR
*>   Over the block (box min z 0.6, centre 0.9), dz 0.03: the probe at 0.63 overlaps the block: unchanged.
     MOVE 0.9 TO MO-Z
     MOVE 0 TO GC-DX
     MOVE 0.03 TO GC-DZ
     CALL "MOTION-BACKOFF" USING MO-STATE MW-WORLD GC-DX GC-DZ
     MOVE "f3 gate cover: edge 53 5.3 step 2: box min z 0.6, dz 0.03: the probe is over the block: unchanged" TO TL-CASE
     MOVE 0.03 TO WS-WANT
     MOVE GC-DZ TO WS-GOT
     PERFORM NEAR

*>   44 part 5 section 4.3 (59 section 8.2): r = moved y / vy, the gravity term r x 0.08, the drag term 1 + r x (0.98 - 1),
*>   the new vy = (gravity term - vy) x drag term x factor. vy -0.5, moved -0.25: r 0.5, gravity term 0.04, drag term 0.99.
     MOVE -0.5 TO GC-VY
     MOVE -0.25 TO GC-MOVED
     MOVE 1 TO GC-BLOCK
     MOVE 0 TO GC-SUPPRESS
     MOVE "f3 gate cover: bounce 44-5 4.3: vy -0.5 stopped after 0.25 on restitution 1.0: (0.04 + 0.5) x 0.99 = 0.5346" TO TL-CASE
     MOVE 0.5346 TO WS-WANT
     PERFORM RESTITUTE-NEAR
     MOVE 0.75 TO GC-BLOCK
     MOVE "f3 gate cover: bounce 44-5 4.3: the same on restitution 0.75: 0.40095" TO TL-CASE
     MOVE 0.40095 TO WS-WANT
     PERFORM RESTITUTE-NEAR
*>   Stopped after the whole distance: r 1, gravity term 0.08, drag term 0.98.
     MOVE -0.5 TO GC-MOVED
     MOVE 1 TO GC-BLOCK
     MOVE "f3 gate cover: bounce 44-5 4.3: vy -0.5 stopped after 0.5 on restitution 1.0: (0.08 + 0.5) x 0.98 = 0.5684" TO TL-CASE
     MOVE 0.5684 TO WS-WANT
     PERFORM RESTITUTE-NEAR
     MOVE 1 TO GC-SUPPRESS
     MOVE "f3 gate cover: bounce 44-5 4.3: an entity that suppresses the bounce: 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     PERFORM RESTITUTE-NEAR
     MOVE 0 TO GC-SUPPRESS
     MOVE 0 TO GC-BLOCK
     MOVE "f3 gate cover: bounce 44-5 4.3: a block without restitution: 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     PERFORM RESTITUTE-NEAR
     MOVE 1 TO GC-BLOCK
     MOVE -0.07 TO GC-VY
     MOVE -0.07 TO GC-MOVED
     MOVE "f3 gate cover: bounce 44-5 4.3: a downward speed 0.07 not above the gravity 0.08: 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     PERFORM RESTITUTE-NEAR

*>   29a section 1.4. The cell C (0, 64, 0) holds flowing water of block level 1 (1.2: amount 7, own height 7/9). East of it air,
*>   and under that air (1, 63, 0) flowing water of level 3 (amount 5, own height 5/9): delta = 7/9 - (5/9 - 0.8888889) = 10/9,
*>   x += 10/9. South (0, 64, 1) flowing water of level 2 (amount 6): delta = 7/9 - 6/9 = 1/9, z += 1/9. North and west: air
*>   over air, 0. The flow is (10, 1) / sqrt(101).
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     MOVE 64 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-FLOW1
     MOVE 1 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-FLOW2
     MOVE GC-FLOW3 TO GC-PUT
     PERFORM PUT-UNDER-EAST
     MOVE 7 TO GC-AMOUNT
     MOVE 0 TO GC-FALLING
     PERFORM FLOW-OF-C
     MOVE "f3 gate cover: flow 29a 1.4: level 3 water under the east air (delta 10/9), level 2 south (1/9): x 10 / sqrt(101)" TO TL-CASE
     MOVE 0.99503719 TO WS-WANT
     MOVE GC-FLOW-X TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: flow 29a 1.4: level 3 water under the east air, level 2 south: z 1 / sqrt(101)" TO TL-CASE
     MOVE 0.09950372 TO WS-WANT
     MOVE GC-FLOW-Z TO WS-GOT
     PERFORM NEAR
*>   A source under the east air (amount 8, own height 0.8888889): delta = 7/9 - 0 = 7/9. The flow is (7, 1) / sqrt(50).
     MOVE WS-WATER TO GC-PUT
     PERFORM PUT-UNDER-EAST
     PERFORM FLOW-OF-C
     MOVE "f3 gate cover: flow 29a 1.4: a source under the east air (delta 7/9), level 2 south (1/9): x 7 / sqrt(50)" TO TL-CASE
     MOVE 0.98994949 TO WS-WANT
     MOVE GC-FLOW-X TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: flow 29a 1.4: a source under the east air, level 2 south: z 1 / sqrt(50)" TO TL-CASE
     MOVE 0.14142136 TO WS-WANT
     MOVE GC-FLOW-Z TO WS-GOT
     PERFORM NEAR
*>   Air under the east air: only the south neighbour counts: (0, 1).
     MOVE 0 TO GC-PUT
     PERFORM PUT-UNDER-EAST
     PERFORM FLOW-OF-C
     MOVE "f3 gate cover: flow 29a 1.4: air under the east air adds nothing: x 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE GC-FLOW-X TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: flow 29a 1.4: air under the east air: z 1" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE GC-FLOW-Z TO WS-GOT
     PERFORM NEAR

*>   1.4 step 3, a falling state. C holds water of block level 8 (1.2: amount 8, falling; own height 8/9); east (1, 64, 0)
*>   flowing water of level 1 (amount 7): delta = 8/9 - 7/9 = 1/9, sum (1/9, 0). Nothing solid beside C: the flow is (1, 0).
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     MOVE 64 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-FALL8
     MOVE 1 TO WS-CX
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-FLOW1
     MOVE 8 TO GC-AMOUNT
     MOVE 1 TO GC-FALLING
     PERFORM FLOW-OF-C
     MOVE "f3 gate cover: flow 29a 1.4 step 3: falling water, a lower neighbour east, no solid face: x 1" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE GC-FLOW-X TO WS-GOT
     PERFORM NEAR
*>   A stone above the north neighbour (0, 65, -1) is a solid face: the result is normalize(1, 0, 0) + (0, -6, 0), normalised:
*>   (1, -6, 0) / sqrt(37): the horizontal part is 1 / sqrt(37) = 0.16439899.
     MOVE 0 TO WS-CX
     MOVE 65 TO WS-CY
     MOVE -1 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     PERFORM FLOW-OF-C
     MOVE "f3 gate cover: flow 29a 1.4 step 3: falling water, a stone above the north neighbour: x 1 / sqrt(37)" TO TL-CASE
     MOVE 0.16439899 TO WS-WANT
     MOVE GC-FLOW-X TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: flow 29a 1.4 step 3: falling water, a stone above the north neighbour: z 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE GC-FLOW-Z TO WS-GOT
     PERFORM NEAR
*>   The same world, a Player in C with the feet at (0.5, 64, 0.5) and vx 0.1 (8.2, 8.3): the block level 8 is a falling state
*>   of amount 8 (1.2), so its top is 64 + 8/9 and the height on the player 0.8888889 (not under 0.4: the flow is not scaled);
*>   one cell, so the averaged flow is the cell's; the current is the flow times 0.014: vx = 0.1 + 0.014 / sqrt(37).
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 64 TO MO-Y
     MOVE 0.1 TO MO-VX
     MOVE 3 TO MO-FALL-DISTANCE
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "f3 gate cover: fluids 29a 1.2, 8.3: a Player in level 8 water is in water" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE MO-IN-WATER TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: fluids 29a 1.2, 1.3, 8.2: level 8 water (amount 8) stands 8/9 high on the Player" TO TL-CASE
     MOVE 0.8888889 TO WS-WANT
     MOVE MO-WATER-HEIGHT TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: fluids 29a 1.4 step 3, 8.3: level 8 water is falling: the current is 0.014 / sqrt(37): vx 0.10230159" TO TL-CASE
     MOVE 0.10230159 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: fluids 29a 8.3: the current of the falling water leaves vz 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: fluids 29a 8.3 step 2: in water the fall distance is reset" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR

*>   31 part 1 section 13.2: a CLOSED lid's tick: progressOld = progress, progress = 0; no neighbour update, no status change.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-SHULKER TO MV-KIND
     MOVE 64 TO MV-Y
     MOVE GC-BOX-UP TO MV-STATE
     MOVE 1 TO MV-FACING
     MOVE 0 TO MV-STATUS
     MOVE 0.25 TO MV-PROGRESS
     MOVE 9 TO GC-ENDED GC-NOTICE
     CALL "MOVING-TICK" USING MV-RECORD GC-ENDED GC-NOTICE
     MOVE "f3 gate cover: lid 31-1 13.2: a closed lid's tick sets the progress to 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MV-PROGRESS TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: lid 31-1 13.2: a closed lid's tick keeps the old progress as the previous one" TO TL-CASE
     MOVE 0.25 TO WS-WANT
     MOVE MV-PROGRESS-OLD TO WS-GOT
     PERFORM NEAR
     MOVE "f3 gate cover: lid 31-1 13.2: a closed lid's tick: status closed, not ended, no notice (sum 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MV-STATUS + GC-ENDED + GC-NOTICE
     PERFORM ASSERT-N

*>   30 part 3 section 7.5, getCollisionRelatedBlockState: not extending, a source, the moved state a piston base: a piston
*>   head facing as the moved state with short = (progress > 0.25). 51 rule R-E26, east: platform (12,0,0,16,16,16), arm
*>   (-4,6,6,12,10,10), or (0,6,6,12,10,10) when short.
     PERFORM RETRACTING-BASE
     MOVE 0.5 TO MV-PROGRESS
     MOVE "f3 gate cover: piston 30-3 7.5, R-E26: retracting base facing east at 0.5 (above 0.25): the short head pushes" TO TL-CASE
     MOVE "12,0,0,16,16,16 0,6,6,12,10,10" TO TL-EXPECTED
     PERFORM BOXES-TEXT
     MOVE 0.25 TO MV-PROGRESS
     MOVE "f3 gate cover: piston 30-3 7.5, R-E26: retracting base facing east at 0.25 (not above 0.25): the long head pushes" TO TL-CASE
     MOVE "12,0,0,16,16,16 -4,6,6,12,10,10" TO TL-EXPECTED
     PERFORM BOXES-TEXT

*>   30 part 3 section 8.4 (retracting source only), the piston in the cell (0, 64, 0) facing east: the movement direction is
*>   west, back is east. A box that does not meet the cell (x 1.2 to 1.8) is not moved.
     PERFORM RETRACTING-BASE
     MOVE 0.5 TO MV-PROGRESS
     MOVE 2 TO GC-STEP
     MOVE 1.2 TO GC-E(1)
     MOVE 64 TO GC-E(2)
     MOVE 0.2 TO GC-E(3)
     MOVE 1.8 TO GC-E(4)
     MOVE 65.8 TO GC-E(5)
     MOVE 0.8 TO GC-E(6)
     MOVE "f3 gate cover: piston 30-3 8.4: a box beside the retracting piston's cell (x 1.2 to 1.8) is not moved back" TO TL-CASE
     MOVE "dir 5 distance 0.000 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT
*>   A box x 0.9 to 1.5 meets the cell: d1 = cell max x - box min x + 0.01 = 0.11; the box cut to the cell (x 0.9 to 1.0) gives
*>   d2 = 0.11; |d1 - d2| < 0.01, so d = min(0.11, 0.5) + 0.01 = 0.12 along back (east).
     MOVE 0.9 TO GC-E(1)
     MOVE 1.5 TO GC-E(4)
     MOVE "f3 gate cover: piston 30-3 8.4: a box 0.1 deep in the retracting piston's cell is moved back east by 0.12" TO TL-CASE
     MOVE "dir 5 distance 0.120 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT

*>   30 part 3 section 8.1 step 1: the collision shape of the moved state is empty (the default moved state of 7.1 is air):
*>   nothing is pushed. An extending block facing east in the cell (0, 64, 0) at progress 0; the box is in the cell behind it,
*>   where a full cube would push it.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE 64 TO MV-Y
     MOVE 5 TO MV-FACING
     MOVE 1 TO MV-EXTENDING
     MOVE 0 TO MV-STATE
     MOVE 1 TO GC-STEP
     MOVE 0.1 TO GC-E(1)
     MOVE 0.7 TO GC-E(4)
     MOVE "f3 gate cover: piston 30-3 8.1 step 1: a moved state with an empty collision shape (air) pushes nothing" TO TL-CASE
     MOVE "dir 5 distance 0.000 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT
*>   The same record moving a stone: the cube is at x -1 to 0 (offset step(east) x (0 - 1)), its movement area x 0 to 0.5; the
*>   box's min x 0.1 is 0.4 deep in it: push = min(0.4, 0.5) + 0.01 = 0.41.
     MOVE WS-STONE TO MV-STATE
     MOVE "f3 gate cover: piston 30-3 8.1: the same box before a moved stone is pushed 0.41 east" TO TL-CASE
     MOVE "dir 5 distance 0.410 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT

*>   30 part 3 section 8.2, the sticky test: on the ground and supported by the block at pos, or x and z inside the probe box.
*>   A honey block a piston facing east pulls west into the cell (1, 64, 0), before its first tick: the block and the probe box
*>   are at x 2 to 3 (7.1), y 64.9375 to 65.500001. A player at x 3.2 (box x 2.9 to 3.5, in the probe box; x outside 2 to 3)
*>   on the ground whose supporting block is the cell (1, 64, 0) is carried 0.5 west.
     CALL "TEST-MOWORLD-RESET"
     PERFORM HONEY-PLAYER
     MOVE 1 TO MO-SUPPORT
     MOVE 1 TO MO-SUPPORT-X
     MOVE 64 TO MO-SUPPORT-Y
     MOVE 0 TO MO-SUPPORT-Z
     PERFORM HONEY-RECORD
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 gate cover: piston 30-3 8.2: a player at x 3.2 supported by the honey block's cell is carried to 2.7" TO TL-CASE
     MOVE 2.7 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
*>   Supported by another cell, x outside the probe box: not carried.
     PERFORM HONEY-PLAYER
     MOVE 1 TO MO-SUPPORT
     MOVE 3 TO MO-SUPPORT-X
     MOVE 64 TO MO-SUPPORT-Y
     MOVE 0 TO MO-SUPPORT-Z
     PERFORM HONEY-RECORD
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 gate cover: piston 30-3 8.2: a player at x 3.2 supported by another cell stays" TO TL-CASE
     MOVE 3.2 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
*>   Without a supporting block, x outside the probe box: not carried.
     PERFORM HONEY-PLAYER
     PERFORM HONEY-RECORD
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 gate cover: piston 30-3 8.2: a player at x 3.2 without a supporting block stays" TO TL-CASE
     MOVE 3.2 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   30 part 3 section 5.1 rule 5: a state of destroy speed -1 (bedrock) is not pushable, whatever allowDestroy says.
     CALL "TEST-MOWORLD-RESET"
     MOVE 1 TO WS-CX
     MOVE 0 TO WS-CY WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-BEDROCK
     MOVE -1 TO GC-PUSHABLE
     CALL "PST-PUSHABLE" USING MW-WORLD WS-CX WS-CY WS-CZ GC-EAST GC-ALLOW GC-FACING GC-PUSHABLE
     MOVE "f3 gate cover: resolver 30-3 5.1 rule 5: bedrock (destroy speed -1) is not pushable" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE GC-PUSHABLE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "f3 gate cover: resolver 30-3 5.3: bedrock before an extending piston blocks it" TO TL-CASE
     MOVE "ok 0 push destroy" TO TL-EXPECTED
     PERFORM RESOLVE-TEXT
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     MOVE -1 TO GC-PUSHABLE
     CALL "PST-PUSHABLE" USING MW-WORLD WS-CX WS-CY WS-CZ GC-EAST GC-ALLOW GC-FACING GC-PUSHABLE
     MOVE "f3 gate cover: resolver 30-3 5.1 rule 7: a stone in the same cell is pushable" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE GC-PUSHABLE TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   4.3 step 7.4: the forward scan reaches a POPPED block: it joins toDestroy and the line ends. Piston at (0, 0, 0) facing
*>   east, a stone at (1, 0, 0), a torch at (2, 0, 0), a stone at (3, 0, 0) that the scan never reaches.
     MOVE 2 TO WS-CX
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-TORCH
     MOVE 3 TO WS-CX
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     MOVE "f3 gate cover: resolver 30-3 4.3 step 7.4: a torch behind the pushed stone is destroyed and ends the line" TO TL-CASE
     MOVE "ok 1 push 1,0,0 destroy 2,0,0" TO TL-EXPECTED
     PERFORM RESOLVE-TEXT

*>   4.3 step 2 (5.3 third item): an immovable cell beside a slime branch is ignored. A slime block at (1, 0, 0) with obsidian
*>   south of it at (1, 0, 1) and a stone above it at (1, 1, 0): the branch into the obsidian returns true without a block,
*>   the stone is dragged.
     CALL "TEST-MOWORLD-RESET"
     MOVE 1 TO WS-CX
     MOVE 0 TO WS-CY WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SLIME
     MOVE 1 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-OBSIDIAN
     MOVE 0 TO WS-CZ
     MOVE 1 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     MOVE "f3 gate cover: resolver 30-3 4.3 step 2: obsidian beside a slime block is ignored, the stone above is dragged" TO TL-CASE
     MOVE "ok 1 push 1,0,0 1,1,0 destroy" TO TL-EXPECTED
     PERFORM RESOLVE-TEXT

*>   4.5 canStickToEachOther on the kind codes of RS1-PSR-STICK (2 slime, 3 honey, any other not sticky).
     MOVE 2 TO GC-KA
     MOVE 0 TO GC-KB
     MOVE "f3 gate cover: resolver 30-3 4.5: slime and an ordinary block stick" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM STICK-N
     MOVE 0 TO GC-KA
     MOVE 3 TO GC-KB
     MOVE "f3 gate cover: resolver 30-3 4.5: an ordinary block and honey stick" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM STICK-N
     MOVE 3 TO GC-KA
     MOVE 2 TO GC-KB
     MOVE "f3 gate cover: resolver 30-3 4.5 rule 1: honey and slime do not stick" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM STICK-N
     MOVE 2 TO GC-KA
     MOVE 3 TO GC-KB
     MOVE "f3 gate cover: resolver 30-3 4.5 rule 2: slime and honey do not stick" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM STICK-N
     MOVE 2 TO GC-KA
     MOVE 2 TO GC-KB
     MOVE "f3 gate cover: resolver 30-3 4.5: slime and slime stick" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM STICK-N
     MOVE 3 TO GC-KA
     MOVE 3 TO GC-KB
     MOVE "f3 gate cover: resolver 30-3 4.5: honey and honey stick" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM STICK-N
     MOVE 0 TO GC-KA
     MOVE 0 TO GC-KB
     MOVE "f3 gate cover: resolver 30-3 4.5 rule 3: two ordinary blocks do not stick" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM STICK-N

*>   RS1-PSR-CELL: the kind of a cell is what the cell program answers as its state; an unloaded cell is air.
     CALL "TEST-MOWORLD-RESET"
     MOVE 4 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 6 TO WS-CZ
     MOVE 3 TO GC-PUT
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-PUT
     MOVE -1 TO GC-CELL-KIND
     CALL "RS1-PSR-CELL" USING MW-WORLD WS-CX WS-CY WS-CZ GC-CELL-KIND
     MOVE "f3 gate cover: resolver 30-3 4: the kind of a cell is the cell program's answer (3)" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE GC-CELL-KIND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 7 TO WS-CX
     MOVE -1 TO GC-CELL-KIND
     CALL "RS1-PSR-CELL" USING MW-WORLD WS-CX WS-CY WS-CZ GC-CELL-KIND
     MOVE "f3 gate cover: resolver 30-3 4: a cell never set is air (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE GC-CELL-KIND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "TEST-MOWORLD-UNLOAD" USING WS-CX WS-CY WS-CZ
     MOVE -1 TO GC-CELL-KIND
     CALL "RS1-PSR-CELL" USING MW-WORLD WS-CX WS-CY WS-CZ GC-CELL-KIND
     MOVE "f3 gate cover: resolver 30-3 4: an unloaded cell is air (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE GC-CELL-KIND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 ASSERT-CELLS.
     MOVE SPACES TO GC-TEXT
     MOVE 1 TO GC-P
     PERFORM VARYING GC-I FROM 1 BY 1 UNTIL GC-I > MC-COUNT OR GC-I > 12
         MOVE MC-X(GC-I) TO GC-ED
         STRING FUNCTION TRIM(GC-ED) "," DELIMITED BY SIZE INTO GC-TEXT WITH POINTER GC-P
         MOVE MC-Y(GC-I) TO GC-ED
         STRING FUNCTION TRIM(GC-ED) "," DELIMITED BY SIZE INTO GC-TEXT WITH POINTER GC-P
         MOVE MC-Z(GC-I) TO GC-ED
         STRING FUNCTION TRIM(GC-ED) "@" DELIMITED BY SIZE INTO GC-TEXT WITH POINTER GC-P
         MOVE MC-STEP(GC-I) TO GC-ED
         STRING FUNCTION TRIM(GC-ED) " " DELIMITED BY SIZE INTO GC-TEXT WITH POINTER GC-P
     END-PERFORM
     MOVE "T" TO TL-MODE
     MOVE GC-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> MOTION-COLLIDES of the feet position GC-FX, GC-FY, GC-FZ against TL-EXPECTED-N.
 COLLIDES-N.
     MOVE -1 TO GC-HIT
     CALL "MOTION-COLLIDES" USING MO-STATE MW-WORLD GC-FX GC-FY GC-FZ GC-HIT
     MOVE GC-HIT TO TL-OBSERVED-N
     PERFORM ASSERT-N.

 RESTITUTE-NEAR.
     MOVE -9 TO GC-RESULT
     CALL "LV-RESTITUTE" USING GC-VY GC-MOVED GC-BLOCK GC-SUPPRESS GC-RESULT
     MOVE GC-RESULT TO WS-GOT
     PERFORM NEAR.

*> The state GC-PUT (0 = air) in the cell (1, 63, 0), under the air east of C.
 PUT-UNDER-EAST.
     MOVE 1 TO WS-CX
     MOVE 63 TO WS-CY
     MOVE 0 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ GC-PUT.

*> The flow vector of the water in C = (0, 64, 0) with the amount GC-AMOUNT and the falling flag GC-FALLING.
 FLOW-OF-C.
     MOVE 0 TO WS-CX WS-CZ
     MOVE 64 TO WS-CY
     MOVE 9 TO GC-FLOW-X GC-FLOW-Z
     CALL "MOTION-CELL-FLOW" USING MW-WORLD WS-CX WS-CY WS-CZ GC-FLUID GC-AMOUNT GC-FALLING GC-FLOW-X GC-FLOW-Z.

*> A retracting source piston facing east in the cell (0, 64, 0): the moved state is the piston base.
 RETRACTING-BASE.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE 64 TO MV-Y
     MOVE 5 TO MV-FACING
     MOVE 0 TO MV-EXTENDING
     MOVE 1 TO MV-SOURCE
     MOVE GC-PISTON-EAST TO MV-STATE.

*> The boxes of MOVING-PISTON-BOXES in mode 2 (the collision related state), in pixels.
 BOXES-TEXT.
     CALL "MOVING-PISTON-BOXES" USING MV-RECORD GC-MODE GC-BOXES
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO GC-P
     PERFORM VARYING GC-I FROM 1 BY 1 UNTIL GC-I > GC-BN
         IF GC-I > 1
             STRING " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
         END-IF
         PERFORM VARYING GC-J FROM 1 BY 1 UNTIL GC-J > 6
             COMPUTE GC-ED = GC-BV(GC-I, GC-J) / 1000
             IF GC-J > 1
                 STRING "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
             END-IF
             STRING FUNCTION TRIM(GC-ED) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
         END-PERFORM
     END-PERFORM
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> MOVING-PUSH of the record for the box GC-EBOX in the step GC-STEP.
 PUSH-TEXT.
     CALL "MOVING-PUSH" USING MV-RECORD GC-STEP GC-EBOX GC-DIR GC-DIST GC-IS-SLIME
     MOVE SPACES TO TL-OBSERVED
     MOVE GC-DIR TO GC-ED
     COMPUTE GC-FD ROUNDED = GC-DIST
     STRING "dir " FUNCTION TRIM(GC-ED) " distance " FUNCTION TRIM(GC-FD) " slime " FUNCTION CHAR(GC-IS-SLIME + 49)
         DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> A player on the ground at (3.2, 64.9375, 0.5): on the top of a honey block (15 pixels high) of the row y 64.
 HONEY-PLAYER.
     PERFORM NEW-PLAYER
     MOVE 3.2 TO MO-X
     MOVE 64.9375 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND.

*> A honey block a retracting piston facing east pulls west into the cell (1, 64, 0), before its first tick.
 HONEY-RECORD.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE 1 TO MV-X
     MOVE 64 TO MV-Y
     MOVE 0 TO MV-Z
     MOVE WS-HONEY TO MV-STATE
     MOVE 5 TO MV-FACING
     MOVE 0 TO MV-EXTENDING
     MOVE 0 TO MV-SOURCE.

*> PST-RESOLVE of an extending piston at (0, 0, 0) facing east, as "ok <n> push <cells> destroy <cells>".
 RESOLVE-TEXT.
     CALL "PST-RESOLVE" USING MW-WORLD GC-PX GC-PY GC-PZ GC-EAST GC-EXT GC-OK
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO GC-P
     MOVE GC-OK TO GC-ED
     STRING "ok " FUNCTION TRIM(GC-ED) " push" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
     PERFORM VARYING GC-I FROM 1 BY 1 UNTIL GC-I > PS-NPUSH
         MOVE PS-P-X(GC-I) TO GC-ED
         STRING " " FUNCTION TRIM(GC-ED) "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
         MOVE PS-P-Y(GC-I) TO GC-ED
         STRING FUNCTION TRIM(GC-ED) "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
         MOVE PS-P-Z(GC-I) TO GC-ED
         STRING FUNCTION TRIM(GC-ED) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
     END-PERFORM
     STRING " destroy" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
     PERFORM VARYING GC-I FROM 1 BY 1 UNTIL GC-I > PS-NDEST
         MOVE PS-D-X(GC-I) TO GC-ED
         STRING " " FUNCTION TRIM(GC-ED) "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
         MOVE PS-D-Y(GC-I) TO GC-ED
         STRING FUNCTION TRIM(GC-ED) "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
         MOVE PS-D-Z(GC-I) TO GC-ED
         STRING FUNCTION TRIM(GC-ED) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER GC-P
     END-PERFORM
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 STICK-N.
     MOVE -1 TO GC-STICK
     CALL "RS1-PSR-STICK" USING GC-KA GC-KB GC-STICK
     MOVE GC-STICK TO TL-OBSERVED-N
     PERFORM ASSERT-N.

 COPY MOTICK.
 END PROGRAM TEST-F3-GATE-COVER.
 COPY TESTSTATE.
 COPY MOWORLD.
