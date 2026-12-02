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
     STOP RUN.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 ASSERT-T.
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM CONTRACT-MOVE-BLOCKS-CONTENT.
 COPY TESTSTATE.
