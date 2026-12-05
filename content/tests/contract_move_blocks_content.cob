*> Contract test, provider side, of specs/003-vanilla-movement/contracts/block-movement.md (content to client and core): the movement
*> tables of contract/copy/CTBSHAPE.cpy that BSH-BUILD fills through BSH-MOVE-BUILD (content/src/block-movement.cob) and the entry
*> BSH-COLL-AT, under each content set. Expected values: docs/protocol/29a section 1.2 (fluids), 30 part 3 sections 5.1 and 5.4 (push
*> reactions), 51 section 3.8.5 (scaffolding), the rows of BOUNCE-OF-KEY in core/src/fall-rules.cob (restitution, unchanged in
*> Foundational), docs/design/standin-content.md section 2.2 (the cobolcraft blocks). States are found with TEST-STATE-OF.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOVE-BLOCKS-CONTENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONTENT.
 COPY CTBSHAPE.
 COPY CTBSCTX.
 01 WS-KEY                  PIC X(40).
 01 WS-PROPS                PIC X(80).
 01 WS-STATE                BINARY-LONG.
 01 WS-S                    BINARY-LONG.
 01 WS-Q                    BINARY-LONG.
 01 WS-I                    BINARY-LONG.
 01 WS-CELL-Y               BINARY-LONG.
 01 WS-SHAPE                BINARY-LONG.
 01 WS-WANT                 BINARY-LONG.
 01 WS-EDITS.
    05 WS-EDIT              PIC Z(8)9 OCCURS 6 TIMES.
 01 WS-TAG                 PIC X(112).
 01 WS-SET                 PIC X(16).
 01 WS-WHY                 PIC X(100).
 01 WS-EXP                 PIC X(60).
 01 WS-BIT                 BINARY-LONG.
 01 WS-BIT-EXP             BINARY-LONG.
 01 WS-ROW-P               BINARY-LONG.
 01 WS-ROW-I               BINARY-LONG.
 01 WS-ROW-E               PIC -(9)9.
 01 WS-SHIFT               BINARY-LONG.
 01 WS-POSE                BINARY-LONG.
 01 WS-POSE-E              PIC -9.9(3).
 01 WS-OUT-A               FLOAT-LONG.
 01 WS-OUT-B               FLOAT-LONG.
 01 WS-OUT-C               FLOAT-LONG.
 01 WS-FALL-G.
    05 WS-FALL-V           FLOAT-LONG OCCURS 3 TIMES.
 01 WS-FALL-KIND           BINARY-LONG.
 01 WS-FALL-E              PIC -9.9(4).
 01 WS-ROW-G.
    05 WS-ROW-N            BINARY-LONG OCCURS 10 TIMES.
 PROCEDURE DIVISION.
*>   The standard set. Fluids (29a section 1.2: the liquid block's level, 0 the source, 8 and over falling; a waterlogged state holds
*>   a water source; kelp, seagrass and the bubble column are always wet).
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     CALL "BSH-BUILD"
     MOVE "water" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, water level=0: fluid water" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, water level=0: level 0 (source)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-LEVEL(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "water" TO WS-KEY
     MOVE "level=3" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, water level=3: fluid water" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, water level=3: level 3 (amount 5)" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE BSH-LEVEL(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "water" TO WS-KEY
     MOVE "level=8" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, water level=8: fluid water" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, water level=8: level 8 (falling)" TO TL-CASE
     MOVE 8 TO TL-EXPECTED-N
     MOVE BSH-LEVEL(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "lava" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, lava level=0: fluid lava" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, lava level=0: level 0 (source)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-LEVEL(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "lava" TO WS-KEY
     MOVE "level=7" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, lava level=7: fluid lava" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, lava level=7: level 7 (amount 1)" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     MOVE BSH-LEVEL(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "oak_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=true" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, oak_slab type=bottom,waterlogged=true: fluid water" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, oak_slab type=bottom,waterlogged=true: level 0 (source)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-LEVEL(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "oak_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, oak_slab type=bottom,waterlogged=false: no fluid" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "seagrass" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, seagrass : fluid water (always wet)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, stone : no fluid" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, stone : level 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-LEVEL(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   Restitution in thousandths: the rows BOUNCE-OF-KEY (core/src/fall-rules.cob) holds today.
     MOVE "slime_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, slime_block : restitution 1.0" TO TL-CASE
     MOVE 1000 TO TL-EXPECTED-N
     MOVE BSH-BOUNCE(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "shelf_mushroom" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, shelf_mushroom : restitution 0.75" TO TL-CASE
     MOVE 750 TO TL-EXPECTED-N
     MOVE BSH-BOUNCE(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "white_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, white_bed part=foot: restitution 0.75" TO TL-CASE
     MOVE 750 TO TL-EXPECTED-N
     MOVE BSH-BOUNCE(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "red_bed" TO WS-KEY
     MOVE "part=head" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, red_bed part=head: restitution 0.75" TO TL-CASE
     MOVE 750 TO TL-EXPECTED-N
     MOVE BSH-BOUNCE(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, stone : restitution 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-BOUNCE(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "honey_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, honey_block : restitution 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-BOUNCE(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   Push reactions (30 part 3 section 5.4): 0 PUSH_PULL, 1 PUSH, 2 POPPED, 3 IMMOVEABLE; the block entity bit (128) and the
*>   unbreakable bit (256) of BSH-FLAGS (30 part 3 section 5.1 rules 5 and 7).
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, stone : PUSH_PULL" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-PUSH(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "white_glazed_terracotta" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, white_glazed_terracotta : PUSH" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE BSH-PUSH(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "torch" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, torch : POPPED" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE BSH-PUSH(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "oak_button" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, oak_button : POPPED" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE BSH-PUSH(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "obsidian" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, obsidian : IMMOVEABLE" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE BSH-PUSH(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "piston" TO WS-KEY
     MOVE "extended=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, piston extended=false: IMMOVEABLE" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE BSH-PUSH(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, stone: block entity bit of BSH-FLAGS" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     DIVIDE BSH-FLAGS(WS-S) BY 128 GIVING WS-Q
     DIVIDE WS-Q BY 2 GIVING WS-Q REMAINDER TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, stone: unbreakable bit of BSH-FLAGS" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     DIVIDE BSH-FLAGS(WS-S) BY 256 GIVING WS-Q
     DIVIDE WS-Q BY 2 GIVING WS-Q REMAINDER TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "chest" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, chest: block entity bit of BSH-FLAGS" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     DIVIDE BSH-FLAGS(WS-S) BY 128 GIVING WS-Q
     DIVIDE WS-Q BY 2 GIVING WS-Q REMAINDER TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, chest: unbreakable bit of BSH-FLAGS" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     DIVIDE BSH-FLAGS(WS-S) BY 256 GIVING WS-Q
     DIVIDE WS-Q BY 2 GIVING WS-Q REMAINDER TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "hopper" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, hopper: block entity bit of BSH-FLAGS" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     DIVIDE BSH-FLAGS(WS-S) BY 128 GIVING WS-Q
     DIVIDE WS-Q BY 2 GIVING WS-Q REMAINDER TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, hopper: unbreakable bit of BSH-FLAGS" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     DIVIDE BSH-FLAGS(WS-S) BY 256 GIVING WS-Q
     DIVIDE WS-Q BY 2 GIVING WS-Q REMAINDER TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "bedrock" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, bedrock: block entity bit of BSH-FLAGS" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     DIVIDE BSH-FLAGS(WS-S) BY 128 GIVING WS-Q
     DIVIDE WS-Q BY 2 GIVING WS-Q REMAINDER TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: standard set, bedrock: unbreakable bit of BSH-FLAGS" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     DIVIDE BSH-FLAGS(WS-S) BY 256 GIVING WS-Q
     DIVIDE WS-Q BY 2 GIVING WS-Q REMAINDER TL-OBSERVED-N
     PERFORM ASSERT-N
*>   BSH-COLL-AT (contract section 3): BSH-COLL-ID for the kinds 0 and 1; the three cases of 51 section 3.8.5 for scaffolding.
     MOVE 0 TO BSX-FEET-Y BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING BSX-SNOW-WALKER
     MOVE -1 TO BSX-NOCLIP
     MOVE 10 TO WS-CELL-Y
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, stone: its BSH-CTX kind is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-CTX(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "BSH-COLL-ID" USING WS-STATE WS-WANT
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: standard set, stone: BSH-COLL-AT answers the id of BSH-COLL-ID" TO TL-CASE
     MOVE WS-WANT TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "oak_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, oak_slab: its BSH-CTX kind is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-CTX(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "BSH-COLL-ID" USING WS-STATE WS-WANT
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: standard set, oak_slab: BSH-COLL-AT answers the id of BSH-COLL-ID" TO TL-CASE
     MOVE WS-WANT TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "light" TO WS-KEY
     MOVE "level=15,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: standard set, light: its BSH-CTX kind is 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE BSH-CTX(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "BSH-COLL-ID" USING WS-STATE WS-WANT
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: standard set, light: BSH-COLL-AT answers the id of BSH-COLL-ID" TO TL-CASE
     MOVE WS-WANT TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "scaffolding" TO WS-KEY
     MOVE "bottom=false,distance=0,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     CALL "BSH-COLL-ID" USING WS-STATE WS-WANT
     MOVE 11 TO BSX-FEET-Y
     MOVE 0 TO BSX-DESCENDING
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: scaffolding at y 10, feet 11.0, not descending: the stable shape (51 3.8.5 case 1)" TO TL-CASE
     MOVE WS-WANT TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO BSX-DESCENDING
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: scaffolding distance 0 at y 10, feet 11.0, descending: empty (51 3.8.5 case 3)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO BSX-DESCENDING
     MOVE 10.5 TO BSX-FEET-Y
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: scaffolding distance 0 at y 10, feet 10.5: empty (inside the cell, no plate)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "scaffolding" TO WS-KEY
     MOVE "bottom=true,distance=1,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: scaffolding bottom, distance 1 at y 10, feet 10.5: the plate, one box" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SHAPE > 1
         MOVE BSH-N(WS-SHAPE + 1) TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE "contract movement blocks: the plate is (0,0,0) to (16,2,16) pixels (51 3.8.5 case 2)" TO TL-CASE
     MOVE "0 0 0 16000 2000 16000" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     IF WS-SHAPE > 1
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
             MOVE BSH-V(WS-SHAPE + 1, 1, WS-I) TO WS-EDIT(WS-I)
         END-PERFORM
         STRING FUNCTION TRIM(WS-EDIT(1)) " " FUNCTION TRIM(WS-EDIT(2)) " " FUNCTION TRIM(WS-EDIT(3)) " "
             FUNCTION TRIM(WS-EDIT(4)) " " FUNCTION TRIM(WS-EDIT(5)) " " FUNCTION TRIM(WS-EDIT(6)) DELIMITED BY SIZE INTO TL-OBSERVED
     END-IF
     PERFORM ASSERT-T
     MOVE 9 TO BSX-FEET-Y
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: scaffolding bottom, distance 1 at y 10, feet 9.0: empty (below the plate)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   BSH-COLL-AT on the examples of 59 section 10.6 (T064), the cell at y 10: scaffolding by height and shift, powder snow by fall
*>   distance, boots, height and shift; a moving piston and a shulker box without a moving block record (51 sections 3.8.8, 3.8.9).
     MOVE "scaffolding" TO WS-KEY
     MOVE "bottom=false,distance=0,waterlogged=false" TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING
     MOVE 0 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 on top of a scaffolding of distance 0 without shift: the stable shape holds" TO TL-CASE
     MOVE "stable" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "scaffolding" TO WS-KEY
     MOVE "bottom=false,distance=0,waterlogged=false" TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE
     MOVE 1 TO BSX-DESCENDING
     MOVE 0 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 on top of a scaffolding with shift: empty" TO TL-CASE
     MOVE "id 0" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 3.0 TO BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING
     MOVE 0 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 powder snow, fall distance 3: the box 0.9 high" TO TL-CASE
     MOVE "box 0 0 0 16000 14400 16000" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 3.0 TO BSX-FALL-DISTANCE
     MOVE 1 TO BSX-DESCENDING
     MOVE 1 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 powder snow, fall distance 3 with shift and boots: still the box 0.9 high" TO TL-CASE
     MOVE "box 0 0 0 16000 14400 16000" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 2.5 TO BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING
     MOVE 0 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 powder snow, fall distance 2.5 without boots: empty" TO TL-CASE
     MOVE "id 0" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING
     MOVE 1 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 powder snow, leather boots, feet above the cell, no shift: the full cube" TO TL-CASE
     MOVE "id 1" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE
     MOVE 1 TO BSX-DESCENDING
     MOVE 1 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 powder snow, leather boots, feet above the cell, shift: empty" TO TL-CASE
     MOVE "id 0" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 10.5 TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING
     MOVE 1 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 powder snow, leather boots, feet inside the cell: empty" TO TL-CASE
     MOVE "id 0" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING
     MOVE 0 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 59 10.6 powder snow, no boots, feet above the cell: empty" TO TL-CASE
     MOVE "id 0" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "moving_piston" TO WS-KEY
     MOVE "facing=north,type=normal" TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING
     MOVE 0 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 51 3.8.9 a moving piston without a record: empty" TO TL-CASE
     MOVE "id 0" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PROPS
     MOVE 11.0 TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING
     MOVE 0 TO BSX-SNOW-WALKER
     MOVE "contract movement blocks: 51 3.8.8 a shulker box without a record: the full cube" TO TL-CASE
     MOVE "id 1" TO TL-EXPECTED
     PERFORM SHAPE-CASE
     MOVE 0 TO BSX-FEET-Y BSX-FALL-DISTANCE
     MOVE 0 TO BSX-DESCENDING BSX-SNOW-WALKER
*>   The movement rows of data-model section 3 (specs/003-vanilla-movement; T055). The tag-defined values come from the open set's
*>   tags: the test makes sure of the members it asserts (TEST-TAG-NEED) and builds the tables again.
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "ladder" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "vine" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "scaffolding" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:suppresses_bounce" TO WS-TAG
     MOVE "honey_block" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:causes_suffocation" TO WS-TAG
     MOVE "stone" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:causes_suffocation" TO WS-TAG
     MOVE "oak_slab" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:fall_damage_resetting" TO WS-TAG
     MOVE "cobweb" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:fall_damage_resetting" TO WS-TAG
     MOVE "sweet_berry_bush" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:fall_damage_resetting" TO WS-TAG
     MOVE "ladder" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:fences" TO WS-TAG
     MOVE "oak_fence" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:walls" TO WS-TAG
     MOVE "cobblestone_wall" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
*>   BSH-BUILD builds once per set type: the tables are built again for the changed tags.
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE "standard set" TO WS-SET
     MOVE "ice" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "friction (59 4.2)" TO WS-WHY
     MOVE "980/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "packed_ice" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "friction (59 4.2)" TO WS-WHY
     MOVE "980/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "blue_ice" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "friction (59 4.2)" TO WS-WHY
     MOVE "989/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "frosted_ice" TO WS-KEY
     MOVE "age=0" TO WS-PROPS
     MOVE "friction (59 4.2)" TO WS-WHY
     MOVE "980/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "slime_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "friction, restitution, step slow-down, slime landing (59 8.2, 10.3, 12.4)" TO WS-WHY
     MOVE "800/0/0/1000/0/0/0/1/3/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "white_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "orange_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "magenta_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "light_blue_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "yellow_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "lime_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "pink_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "gray_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "light_gray_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "cyan_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "purple_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "blue_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "brown_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "green_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "red_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "black_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "shelf_mushroom" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "restitution 0.75, half fall distance (59 10.1, 12.4)" TO WS-WHY
     MOVE "0/0/0/750/0/0/0/0/1/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "straw_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE "the straw bed has neither (59 10.1)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "soul_sand" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "speed 0.4 (59 8.3)" TO WS-WHY
     MOVE "0/400/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "honey_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "speed 0.4, jump 0.5, slide, fall multiplier 0.2 (59 8.3, 8.4, 10.4, 12.4)" TO WS-WHY
     MOVE "0/400/500/0/0/0/4/0/2/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "hay_block" TO WS-KEY
     MOVE "axis=y" TO WS-PROPS
     MOVE "fall multiplier 0.2 (59 12.4)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/2/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "pointed_dripstone" TO WS-KEY
     MOVE "thickness=tip,vertical_direction=up,waterlogged=false" TO WS-PROPS
     MOVE "upward tip (59 12.4)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/5/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "pointed_dripstone" TO WS-KEY
     MOVE "thickness=tip,vertical_direction=down,waterlogged=false" TO WS-PROPS
     MOVE "a downward tip lands by default (59 12.4)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "pointed_dripstone" TO WS-KEY
     MOVE "thickness=base,vertical_direction=up,waterlogged=false" TO WS-PROPS
     MOVE "no tip lands by default (59 12.4)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "cobweb" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "stuck (59 10.2)" TO WS-WHY
     MOVE "0/0/0/0/0/0/1/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "sweet_berry_bush" TO WS-KEY
     MOVE "age=0" TO WS-PROPS
     MOVE "stuck (59 10.2)" TO WS-WHY
     MOVE "0/0/0/0/0/0/2/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "stuck, no fall damage, shape by the entity (59 10.2, 10.6, 12.4)" TO WS-WHY
     MOVE "0/0/0/0/0/0/3/0/4/5" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "bubble_column" TO WS-KEY
     MOVE "drag=false" TO WS-PROPS
     MOVE "column up (59 10.2)" TO WS-WHY
     MOVE "0/0/0/0/0/0/5/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "bubble_column" TO WS-KEY
     MOVE "drag=true" TO WS-PROPS
     MOVE "column down (59 10.2)" TO WS-WHY
     MOVE "0/0/0/0/0/0/6/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PROPS
     MOVE "ladder (59 7.3)" TO WS-WHY
     MOVE "0/0/0/0/3/1/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "ladder" TO WS-KEY
     MOVE "facing=south,waterlogged=false" TO WS-PROPS
     MOVE "ladder (59 7.3)" TO WS-WHY
     MOVE "0/0/0/0/3/2/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "ladder" TO WS-KEY
     MOVE "facing=west,waterlogged=false" TO WS-PROPS
     MOVE "ladder (59 7.3)" TO WS-WHY
     MOVE "0/0/0/0/3/3/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "ladder" TO WS-KEY
     MOVE "facing=east,waterlogged=false" TO WS-PROPS
     MOVE "ladder (59 7.3)" TO WS-WHY
     MOVE "0/0/0/0/3/4/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "vine" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "climbable tag (59 7.3)" TO WS-WHY
     MOVE "0/0/0/0/1/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "scaffolding" TO WS-KEY
     MOVE "bottom=false,distance=0,waterlogged=false" TO WS-PROPS
     MOVE "scaffolding, no sneak hold (59 7.3, 10.6)" TO WS-WHY
     MOVE "0/0/0/0/2/0/0/0/0/2" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "oak_trapdoor" TO WS-KEY
     MOVE "facing=south,half=bottom,open=true,powered=false,waterlogged=false" TO WS-PROPS
     MOVE "open trapdoor (59 7.3)" TO WS-WHY
     MOVE "0/0/0/0/4/2/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "oak_trapdoor" TO WS-KEY
     MOVE "facing=east,half=bottom,open=false,powered=false,waterlogged=false" TO WS-PROPS
     MOVE "a closed trapdoor does not climb (59 7.3)" TO WS-WHY
     MOVE "0/0/0/0/0/4/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "moving_piston" TO WS-KEY
     MOVE "facing=north,type=normal" TO WS-PROPS
     MOVE "shape of its record (59 10.5)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/6" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PROPS
     MOVE "lid shape of its record (59 10.5)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/7" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "white_shulker_box" TO WS-KEY
     MOVE "facing=up" TO WS-PROPS
     MOVE "lid shape of its record (59 10.5)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/7" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "the defaults" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "mud" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "no movement rule beyond its shape (59 10.1)" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "honey_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "suppresses bounce (59 8.2: tag suppresses_bounce)" TO WS-WHY
     MOVE 1 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "slime_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "does not suppress bounce" TO WS-WHY
     MOVE 1 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "suffocating: in tag causes_suffocation and a full cube (24 part 1 section 12; 59 4.4)" TO WS-WHY
     MOVE 2 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "oak_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     MOVE "in the tag but no full cube: not suffocating" TO WS-WHY
     MOVE 2 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "cobweb" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "not in the tag: not suffocating" TO WS-WHY
     MOVE 2 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "solid for fluid flow: a full cube (29a section 1.4 step 3)" TO WS-WHY
     MOVE 4 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "ice" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "ice is never a solid face for a flow (29a section 1.4)" TO WS-WHY
     MOVE 4 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "oak_slab" TO WS-KEY
     MOVE "type=bottom,waterlogged=false" TO WS-PROPS
     MOVE "no full cube: not solid for a flow" TO WS-WHY
     MOVE 4 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "cobweb" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "resets a fall in the clip (59 12.3: tag fall_damage_resetting)" TO WS-WHY
     MOVE 8 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PROPS
     MOVE "resets a fall in the clip (59 12.3)" TO WS-WHY
     MOVE 8 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "does not reset a fall in the clip" TO WS-WHY
     MOVE 8 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "oak_fence" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "a fence is a supporting block of the legacy cell (30 part 8 section 14.1.3)" TO WS-WHY
     MOVE 16 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "cobblestone_wall" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "a wall likewise" TO WS-WHY
     MOVE 16 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "oak_fence_gate" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "a fence gate likewise" TO WS-WHY
     MOVE 16 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "no fence, wall or fence gate" TO WS-WHY
     MOVE 16 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "potent_sulfur" TO WS-KEY
     MOVE "potent_sulfur_state=erupting" TO WS-PROPS
     MOVE "an erupting geyser (31 part 8 section 9.6)" TO WS-WHY
     MOVE 32 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "potent_sulfur" TO WS-KEY
     MOVE "potent_sulfur_state=continuous" TO WS-PROPS
     MOVE "a continuous geyser" TO WS-WHY
     MOVE 32 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "potent_sulfur" TO WS-KEY
     MOVE "potent_sulfur_state=dry" TO WS-PROPS
     MOVE "a dry sulfur block launches nothing" TO WS-WHY
     MOVE 32 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "geyser-passable: air (31 part 8 section 9.5)" TO WS-WHY
     MOVE 64 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "water" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     MOVE "geyser-passable: the water block" TO WS-WHY
     MOVE 64 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "torch" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "geyser-passable: an empty collision shape" TO WS-WHY
     MOVE 64 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "not geyser-passable" TO WS-WHY
     MOVE 64 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
*>   BSH-FALL-ON (T066): one case per row of the table of 59 section 12.4, as factor/added/multiplier/kind (kind 0 no call,
*>   1 fall damage, 2 stalagmite damage).
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "ordinary block" TO WS-WHY
     MOVE "1.0/0.0/1.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "farmland" TO WS-KEY
     MOVE "moisture=0" TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "farmland" TO WS-WHY
     MOVE "1.0/0.0/1.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "turtle_egg" TO WS-KEY
     MOVE "eggs=1,hatch=0" TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "turtle egg" TO WS-WHY
     MOVE "1.0/0.0/1.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "pointed_dripstone" TO WS-KEY
     MOVE "thickness=base,vertical_direction=up,waterlogged=false" TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "non-tip dripstone" TO WS-WHY
     MOVE "1.0/0.0/1.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "pointed_dripstone" TO WS-KEY
     MOVE "thickness=tip,vertical_direction=down,waterlogged=false" TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "downward tip" TO WS-WHY
     MOVE "1.0/0.0/1.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "white_bed" TO WS-KEY
     MOVE "part=foot" TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "bed: half distance" TO WS-WHY
     MOVE "0.5/0.0/1.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "shelf_mushroom" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "shelf mushroom: half distance" TO WS-WHY
     MOVE "0.5/0.0/1.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "hay_block" TO WS-KEY
     MOVE "axis=y" TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "hay bale: multiplier 0.2" TO WS-WHY
     MOVE "1.0/0.0/0.2/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "honey_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "honey block: multiplier 0.2" TO WS-WHY
     MOVE "1.0/0.0/0.2/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "slime_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "slime, shift not held: multiplier 0" TO WS-WHY
     MOVE "1.0/0.0/0.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "slime_block" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 1 TO WS-SHIFT
     MOVE "slime, shift held: no call" TO WS-WHY
     MOVE "1.0/0.0/1.0/0" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 1 TO WS-SHIFT
     MOVE "ordinary block, shift held: as without" TO WS-WHY
     MOVE "1.0/0.0/1.0/1" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "powder snow: never a call" TO WS-WHY
     MOVE "1.0/0.0/1.0/0" TO WS-EXP
     PERFORM FALL-CASE
     MOVE "pointed_dripstone" TO WS-KEY
     MOVE "thickness=tip,vertical_direction=up,waterlogged=false" TO WS-PROPS
     MOVE 0 TO WS-SHIFT
     MOVE "upward tip: distance + 2.5, multiplier 2, stalagmite" TO WS-WHY
     MOVE "1.0/2.5/2.0/2" TO WS-EXP
     PERFORM FALL-CASE
*>   PLAYER-POSE-BOX (T068), the standard set: half width/height/eye height of every pose of 53 section 2.1.
     MOVE 0 TO WS-POSE
     MOVE "standing" TO WS-WHY
     MOVE "0.300/1.800/1.620" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 5 TO WS-POSE
     MOVE "crouching" TO WS-WHY
     MOVE "0.300/1.500/1.270" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 3 TO WS-POSE
     MOVE "swimming (and crawling)" TO WS-WHY
     MOVE "0.300/0.600/0.400" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 1 TO WS-POSE
     MOVE "fall flying (gliding)" TO WS-WHY
     MOVE "0.300/0.600/0.400" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 4 TO WS-POSE
     MOVE "spin attack" TO WS-WHY
     MOVE "0.300/0.600/0.400" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 2 TO WS-POSE
     MOVE "sleeping" TO WS-WHY
     MOVE "0.100/0.200/0.200" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 7 TO WS-POSE
     MOVE "dying" TO WS-WHY
     MOVE "0.100/0.200/1.620" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 6 TO WS-POSE
     MOVE "long jumping, an unlisted pose: the standing entry" TO WS-WHY
     MOVE "0.300/1.800/1.620" TO WS-EXP
     PERFORM POSE-CASE
*>   The cobolcraft set (docs/design/standin-content.md section 2.2: no fluid, no bouncing block, every block PUSH_PULL).
     MOVE CT-TYPE-COBOLCRAFT TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     CALL "BSH-BUILD"
     MOVE "cobolcraft:glowtube" TO WS-KEY
     MOVE "lit=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE "contract movement blocks: cobolcraft set, cobolcraft:glowtube lit=false: no fluid" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-FLUID(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: cobolcraft set, cobolcraft:glowtube lit=false: restitution 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-BOUNCE(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract movement blocks: cobolcraft set, cobolcraft:glowtube lit=false: PUSH_PULL" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE BSH-PUSH(WS-S) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "cobolcraft:greystone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     CALL "BSH-COLL-ID" USING WS-STATE WS-WANT
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE "contract movement blocks: cobolcraft set, greystone: BSH-COLL-AT answers the id of BSH-COLL-ID (the full cube)" TO TL-CASE
     MOVE WS-WANT TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   The cobolcraft set: a block without a movement rule has the defaults; a block the open set's climbable tag holds climbs.
     MOVE "cobolcraft set" TO WS-SET
*>   PLAYER-POSE-BOX (T068), the cobolcraft set: half width/height/eye height of every pose of docs/design/standin-content.md section 3 (the operator uses the standard player box)
*>   and 53 section 2.1.
     MOVE 0 TO WS-POSE
     MOVE "standing" TO WS-WHY
     MOVE "0.300/1.800/1.620" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 5 TO WS-POSE
     MOVE "crouching" TO WS-WHY
     MOVE "0.300/1.500/1.270" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 3 TO WS-POSE
     MOVE "swimming (and crawling)" TO WS-WHY
     MOVE "0.300/0.600/0.400" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 1 TO WS-POSE
     MOVE "fall flying (gliding)" TO WS-WHY
     MOVE "0.300/0.600/0.400" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 4 TO WS-POSE
     MOVE "spin attack" TO WS-WHY
     MOVE "0.300/0.600/0.400" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 2 TO WS-POSE
     MOVE "sleeping" TO WS-WHY
     MOVE "0.100/0.200/0.200" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 7 TO WS-POSE
     MOVE "dying" TO WS-WHY
     MOVE "0.100/0.200/1.620" TO WS-EXP
     PERFORM POSE-CASE
     MOVE 6 TO WS-POSE
     MOVE "long jumping, an unlisted pose: the standing entry" TO WS-WHY
     MOVE "0.300/1.800/1.620" TO WS-EXP
     PERFORM POSE-CASE
     MOVE "cobolcraft:greystone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "the defaults" TO WS-WHY
     MOVE "0/0/0/0/0/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     MOVE "cobolcraft:greystone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "solid for fluid flow: a full cube" TO WS-WHY
     MOVE 4 TO WS-BIT
     MOVE 1 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "cobolcraft:greystone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "not geyser-passable" TO WS-WHY
     MOVE 64 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "cobolcraft:greystone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "does not reset a fall in the clip" TO WS-WHY
     MOVE 8 TO WS-BIT
     MOVE 0 TO WS-BIT-EXP
     PERFORM FLAG-CASE
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "cobolcraft:greystone" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
*>   BSH-BUILD builds once per set type: the tables are built again for the changed tags.
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE "cobolcraft:greystone" TO WS-KEY
     MOVE SPACES TO WS-PROPS
     MOVE "a member of the open set's climbable tag climbs (59 7.3)" TO WS-WHY
     MOVE "0/0/0/0/1/0/0/0/0/0" TO WS-EXP
     PERFORM ROW-CASE
     STOP RUN.

 ROW-CASE.
*>   slip/speed/jump/bounce/climb/facing/inside/step/fall/ctx of the state WS-KEY WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE SPACES TO TL-CASE TL-OBSERVED
     STRING "contract movement blocks: " FUNCTION TRIM(WS-SET) ", " FUNCTION TRIM(WS-KEY) " " FUNCTION TRIM(WS-PROPS) ": "
         FUNCTION TRIM(WS-WHY) DELIMITED BY SIZE INTO TL-CASE
     MOVE BSH-SLIP(WS-S) TO WS-ROW-N(1)
     MOVE BSH-SPEED(WS-S) TO WS-ROW-N(2)
     MOVE BSH-JUMP(WS-S) TO WS-ROW-N(3)
     MOVE BSH-BOUNCE(WS-S) TO WS-ROW-N(4)
     MOVE BSH-CLIMB(WS-S) TO WS-ROW-N(5)
     MOVE BSH-FACING(WS-S) TO WS-ROW-N(6)
     MOVE BSH-INSIDE(WS-S) TO WS-ROW-N(7)
     MOVE BSH-STEP(WS-S) TO WS-ROW-N(8)
     MOVE BSH-FALL(WS-S) TO WS-ROW-N(9)
     MOVE BSH-CTX(WS-S) TO WS-ROW-N(10)
     MOVE 1 TO WS-ROW-P
     PERFORM VARYING WS-ROW-I FROM 1 BY 1 UNTIL WS-ROW-I > 10
         MOVE WS-ROW-N(WS-ROW-I) TO WS-ROW-E
         IF WS-ROW-I > 1
             STRING "/" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-ROW-P
         END-IF
         STRING FUNCTION TRIM(WS-ROW-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-ROW-P
     END-PERFORM
     MOVE WS-EXP TO TL-EXPECTED
     PERFORM ASSERT-T.

 SHAPE-CASE.
*>   BSH-COLL-AT of the state WS-KEY WS-PROPS in the cell at WS-CELL-Y: "stable" the id of BSH-COLL-ID, "id n" the shape id 0 or 1,
*>   "box ..." the six values of a one-box shape.
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     CALL "BSH-COLL-ID" USING WS-STATE WS-WANT
     MOVE -1 TO WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-CELL-Y BSX-CONTEXT WS-SHAPE
     MOVE SPACES TO TL-OBSERVED
     EVALUATE TRUE
         WHEN TL-EXPECTED = "stable" AND WS-SHAPE = WS-WANT AND WS-SHAPE > 1
             MOVE "stable" TO TL-OBSERVED
         WHEN WS-SHAPE = 0
             MOVE "id 0" TO TL-OBSERVED
         WHEN WS-SHAPE = 1
             MOVE "id 1" TO TL-OBSERVED
         WHEN WS-SHAPE > 1 AND BSH-N(WS-SHAPE + 1) = 1
             MOVE 5 TO WS-ROW-P
             MOVE "box " TO TL-OBSERVED
             PERFORM VARYING WS-ROW-I FROM 1 BY 1 UNTIL WS-ROW-I > 6
                 MOVE BSH-V(WS-SHAPE + 1, 1, WS-ROW-I) TO WS-ROW-E
                 STRING FUNCTION TRIM(WS-ROW-E) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-ROW-P
             END-PERFORM
         WHEN OTHER
             MOVE WS-SHAPE TO WS-ROW-E
             STRING "shape " FUNCTION TRIM(WS-ROW-E) DELIMITED BY SIZE INTO TL-OBSERVED
     END-EVALUATE
     PERFORM ASSERT-T.

 FLAG-CASE.
*>   the bit WS-BIT of BSH-FLAGS of the state WS-KEY WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     COMPUTE WS-S = WS-STATE + 1
     MOVE SPACES TO TL-CASE
     MOVE WS-BIT TO WS-ROW-E
     STRING "contract movement blocks: " FUNCTION TRIM(WS-SET) ", " FUNCTION TRIM(WS-KEY) " " FUNCTION TRIM(WS-PROPS) ": bit "
         FUNCTION TRIM(WS-ROW-E) " of BSH-FLAGS, " FUNCTION TRIM(WS-WHY) DELIMITED BY SIZE INTO TL-CASE
     DIVIDE BSH-FLAGS(WS-S) BY WS-BIT GIVING WS-ROW-P
     COMPUTE TL-OBSERVED-N = FUNCTION MOD(WS-ROW-P, 2)
     MOVE WS-BIT-EXP TO TL-EXPECTED-N
     PERFORM ASSERT-N.

 FALL-CASE.
*>   BSH-FALL-ON of the state WS-KEY WS-PROPS with the shift input WS-SHIFT
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STATE
     MOVE SPACES TO TL-CASE TL-OBSERVED
     STRING "contract movement blocks: " FUNCTION TRIM(WS-SET) ", BSH-FALL-ON 59 12.4, " FUNCTION TRIM(WS-KEY) " "
         FUNCTION TRIM(WS-PROPS) ": " FUNCTION TRIM(WS-WHY) DELIMITED BY SIZE INTO TL-CASE
     MOVE -1 TO WS-FALL-V(1) WS-FALL-V(2) WS-FALL-V(3) WS-FALL-KIND
     MOVE -1 TO WS-OUT-A WS-OUT-B WS-OUT-C
     CALL "BSH-FALL-ON" USING WS-STATE WS-SHIFT WS-OUT-A WS-OUT-B WS-OUT-C WS-FALL-KIND
     MOVE WS-OUT-A TO WS-FALL-V(1)
     MOVE WS-OUT-B TO WS-FALL-V(2)
     MOVE WS-OUT-C TO WS-FALL-V(3)
     MOVE 1 TO WS-ROW-P
     PERFORM VARYING WS-ROW-I FROM 1 BY 1 UNTIL WS-ROW-I > 3
         COMPUTE WS-FALL-E ROUNDED = WS-FALL-V(WS-ROW-I)
         STRING FUNCTION TRIM(WS-FALL-E)(1:3) "/" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-ROW-P
     END-PERFORM
     MOVE WS-FALL-KIND TO WS-ROW-E
     STRING FUNCTION TRIM(WS-ROW-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-ROW-P
     MOVE WS-EXP TO TL-EXPECTED
     PERFORM ASSERT-T.

 POSE-CASE.
*>   PLAYER-POSE-BOX of the pose WS-POSE under the open set
     MOVE SPACES TO TL-CASE TL-OBSERVED
     MOVE WS-POSE TO WS-ROW-E
     STRING "contract movement blocks: " FUNCTION TRIM(WS-SET) ", PLAYER-POSE-BOX pose " FUNCTION TRIM(WS-ROW-E) " "
         FUNCTION TRIM(WS-WHY) DELIMITED BY SIZE INTO TL-CASE
     MOVE -1 TO WS-FALL-V(1) WS-FALL-V(2) WS-FALL-V(3)
     MOVE -1 TO WS-OUT-A WS-OUT-B WS-OUT-C
     CALL "PLAYER-POSE-BOX" USING WS-POSE WS-OUT-A WS-OUT-B WS-OUT-C
     MOVE WS-OUT-A TO WS-FALL-V(1)
     MOVE WS-OUT-B TO WS-FALL-V(2)
     MOVE WS-OUT-C TO WS-FALL-V(3)
     MOVE 1 TO WS-ROW-P
     PERFORM VARYING WS-ROW-I FROM 1 BY 1 UNTIL WS-ROW-I > 3
         COMPUTE WS-POSE-E ROUNDED = WS-FALL-V(WS-ROW-I)
         IF WS-ROW-I > 1
             STRING "/" DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-ROW-P
         END-IF
         STRING FUNCTION TRIM(WS-POSE-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-ROW-P
     END-PERFORM
     MOVE WS-EXP TO TL-EXPECTED
     PERFORM ASSERT-T.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 ASSERT-T.
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM CONTRACT-MOVE-BLOCKS-CONTENT.
 COPY TESTSTATE.
