*> The movement tables of contract/copy/CTBSHAPE.cpy and the collision entry of
*> specs/003-vanilla-movement/contracts/block-movement.md:
*>   BSH-MOVE-BUILD   no parameters; called by BSH-BUILD (content/src/block-shapes.cob) once the shape tables of the open set are
*>                    built: fills BSH-FLUID and BSH-LEVEL (29a section 1.2), BSH-BOUNCE (59 section 8.2), BSH-PUSH and the block
*>                    entity and unbreakable bits of BSH-FLAGS (30 part 3 sections 5.1 and 5.4) for every state.
*>   BLOCKS-PUSH-OF   the push reaction of a block row (moved unchanged from core/src/block-props.cob).
*>   BSH-COLL-AT USING state id, block y (BINARY-LONG), BSX-CONTEXT (CTBSCTX.cpy), shape id out (BINARY-LONG): the collision shape of
*>                    the cell for the entity of the context (59 section 10.6): the id of BSH-COLL-ID for the context kinds 0 and 1
*>                    of BSH-CTX, the answer of BSH-SCAFFOLD-COLL for the kinds 2 to 4 (51 section 3.8.5).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BSH-MOVE-BUILD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 COPY CTBSHAPE.
 01 WS-S                   BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-ROW                 PIC X(819).
 01 WS-FIRST               BINARY-LONG.
 01 WS-STATES              BINARY-LONG.
 01 WS-IDX                 BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-BARE                PIC X(48).
 01 WS-FULL                PIC X(48).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-FULL-LENGTH         BINARY-LONG.
 01 WS-FLUID               BINARY-LONG.
 01 WS-LIQUID              BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-WET                 BINARY-LONG.
 01 WS-BOUNCE              BINARY-LONG.
 01 WS-PUSH                BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-NAME                PIC X(24).
 01 WS-VALUE               PIC X(16).
 PROCEDURE DIVISION.
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > BSH-MAX-STATES
         MOVE 0 TO BSH-SPEED(WS-S) BSH-JUMP(WS-S) BSH-BOUNCE(WS-S) BSH-FACING(WS-S) BSH-INSIDE(WS-S) BSH-STEP(WS-S)
         MOVE 0 TO BSH-FALL(WS-S) BSH-FLUID(WS-S) BSH-LEVEL(WS-S) BSH-FLAGS(WS-S) BSH-PUSH(WS-S)
     END-PERFORM
     MOVE 0 TO WS-ID
     CALL "BLOCK-ROW-AT" USING WS-ID WS-ROW WS-STATUS WS-COUNT
     PERFORM VARYING WS-ID FROM 0 BY 1 UNTIL WS-ID >= WS-COUNT
         CALL "BLOCK-ROW-AT" USING WS-ID WS-ROW WS-STATUS WS-COUNT
         MOVE WS-ROW TO CT-BLOCK-ROW
         COMPUTE WS-FIRST = FUNCTION NUMVAL(CT-BR-FIRST-STATE)
         COMPUTE WS-STATES = FUNCTION MIN(FUNCTION NUMVAL(CT-BR-STATE-COUNT), BSH-MAX-STATES - WS-FIRST)
         MOVE SPACES TO WS-KEY
         MOVE CT-BR-KEY TO WS-KEY
         CALL "KEY-BARE" USING WS-KEY WS-BARE
         CALL "KEY-NAMESPACED" USING WS-KEY WS-FULL
         COMPUTE WS-LENGTH = FUNCTION LENGTH(FUNCTION TRIM(WS-BARE))
         COMPUTE WS-FULL-LENGTH = FUNCTION LENGTH(FUNCTION TRIM(WS-FULL))
*>       The fluid of the block (29a section 1.2): the liquid blocks, whose level property is the fluid level; the blocks that are
*>       always wet hold a water source; a waterlogged state holds a water source.
         MOVE 0 TO WS-FLUID WS-LIQUID WS-WET
         EVALUATE WS-BARE
             WHEN "water"
                 MOVE 1 TO WS-FLUID WS-LIQUID
             WHEN "lava"
                 MOVE 2 TO WS-FLUID
                 MOVE 1 TO WS-LIQUID
             WHEN "kelp"
             WHEN "kelp_plant"
             WHEN "seagrass"
             WHEN "tall_seagrass"
             WHEN "bubble_column"
                 MOVE 1 TO WS-FLUID
             WHEN OTHER
                 INSPECT CT-BR-PROPS TALLYING WS-WET FOR ALL "waterlogged"
         END-EVALUATE
         IF WS-LIQUID = 1 OR WS-WET > 0
             CALL "BSH-PROPS-SPLIT" USING CT-BR-PROPS
         END-IF
*>       The restitution (59 section 8.2), the rows BOUNCE-OF-KEY of the core held: the slime block, the shelf mushroom, every bed.
         MOVE 0 TO WS-BOUNCE
         EVALUATE TRUE
             WHEN WS-BARE = "slime_block"
                 MOVE 1000 TO WS-BOUNCE
             WHEN WS-BARE = "shelf_mushroom"
                 MOVE 750 TO WS-BOUNCE
             WHEN WS-LENGTH > 4 AND WS-BARE(WS-LENGTH - 3:4) = "_bed"
                 MOVE 750 TO WS-BOUNCE
         END-EVALUATE
*>       The push reaction (30 part 3 section 5.4), the block entity test and the unbreakable test (section 5.1 rules 7 and 5).
         CALL "BLOCKS-PUSH-OF" USING CT-BR-KEY CT-BR-PUSH WS-PUSH
         MOVE 0 TO WS-FLAGS
         PERFORM VARYING WS-TYPE FROM 0 BY 1 UNTIL WS-TYPE > 48 OR WS-FLAGS > 0
             CALL "BE-VALID-BLOCK" USING WS-TYPE WS-FULL WS-FULL-LENGTH WS-OK
             IF WS-OK = 1
                 MOVE BSH-FLAG-ENTITY TO WS-FLAGS
             END-IF
         END-PERFORM
         IF FUNCTION NUMVAL(CT-BR-HARDNESS) < 0
             ADD BSH-FLAG-UNBREAKABLE TO WS-FLAGS
         END-IF
         PERFORM VARYING WS-IDX FROM 0 BY 1 UNTIL WS-IDX >= WS-STATES
             COMPUTE WS-S = WS-FIRST + WS-IDX + 1
             MOVE WS-BOUNCE TO BSH-BOUNCE(WS-S)
             MOVE WS-PUSH TO BSH-PUSH(WS-S)
             MOVE WS-FLAGS TO BSH-FLAGS(WS-S)
             MOVE WS-FLUID TO BSH-FLUID(WS-S)
             IF WS-LIQUID = 1
                 CALL "BSH-PROPS-PICK" USING WS-IDX
                 MOVE "level" TO WS-NAME
                 CALL "BSH-PROP-VALUE" USING WS-NAME WS-VALUE
                 COMPUTE WS-LEVEL = FUNCTION NUMVAL(WS-VALUE)
                 MOVE WS-LEVEL TO BSH-LEVEL(WS-S)
             END-IF
             IF WS-WET > 0
                 CALL "BSH-PROPS-PICK" USING WS-IDX
                 MOVE "waterlogged" TO WS-NAME
                 CALL "BSH-PROP-VALUE" USING WS-NAME WS-VALUE
                 IF WS-VALUE = "true"
                     MOVE 1 TO BSH-FLUID(WS-S)
                 END-IF
             END-IF
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM BSH-MOVE-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BLOCKS-PUSH-OF.
*> USING the block key (PIC X(35)), the Push column text (PIC X(10)), the push reaction out (0 PUSH_PULL, 1 PUSH, 2 POPPED, 3 IMMOVEABLE; 30-3 section 5.4): the column where it names one; the Push
*> column of the document rows is partly blank, so the lists of 30-3 section 5.4 decide those blocks: the IMMOVEABLE ones, and the POPPED ones the column leaves blank (the torches, buttons,
*> pressure plates, beds, doors, potted plants and the named plants and small blocks below).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KEY                 PIC X(48).
 01 WS-BARE                PIC X(48).
 01 WS-LEN                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-IMMOVEABLE.
    05 FILLER PIC X(16) VALUE "piston".
    05 FILLER PIC X(16) VALUE "sticky_piston".
    05 FILLER PIC X(16) VALUE "piston_head".
    05 FILLER PIC X(16) VALUE "moving_piston".
    05 FILLER PIC X(16) VALUE "obsidian".
    05 FILLER PIC X(16) VALUE "nether_portal".
 01 WS-IMM-TABLE REDEFINES WS-IMMOVEABLE.
    05 WS-IMM              PIC X(16) OCCURS 6 TIMES.
 01 WS-POPPED.
    05 FILLER PIC X(20) VALUE "allium".
    05 FILLER PIC X(20) VALUE "azure_bluet".
    05 FILLER PIC X(20) VALUE "blue_orchid".
    05 FILLER PIC X(20) VALUE "brown_mushroom".
    05 FILLER PIC X(20) VALUE "bush".
    05 FILLER PIC X(20) VALUE "cactus".
    05 FILLER PIC X(20) VALUE "cactus_flower".
    05 FILLER PIC X(20) VALUE "cake".
    05 FILLER PIC X(20) VALUE "carved_pumpkin".
    05 FILLER PIC X(20) VALUE "cobweb".
    05 FILLER PIC X(20) VALUE "cornflower".
    05 FILLER PIC X(20) VALUE "dandelion".
    05 FILLER PIC X(20) VALUE "dead_bush".
    05 FILLER PIC X(20) VALUE "fern".
    05 FILLER PIC X(20) VALUE "fire".
    05 FILLER PIC X(20) VALUE "flower_pot".
    05 FILLER PIC X(20) VALUE "golden_dandelion".
    05 FILLER PIC X(20) VALUE "jack_o_lantern".
    05 FILLER PIC X(20) VALUE "ladder".
    05 FILLER PIC X(20) VALUE "lever".
    05 FILLER PIC X(20) VALUE "lily_of_the_valley".
    05 FILLER PIC X(20) VALUE "oxeye_daisy".
    05 FILLER PIC X(20) VALUE "poppy".
    05 FILLER PIC X(20) VALUE "red_mushroom".
    05 FILLER PIC X(20) VALUE "red_shrub".
    05 FILLER PIC X(20) VALUE "redstone_wire".
    05 FILLER PIC X(20) VALUE "repeater".
    05 FILLER PIC X(20) VALUE "seagrass".
    05 FILLER PIC X(20) VALUE "short_dry_grass".
    05 FILLER PIC X(20) VALUE "short_grass".
    05 FILLER PIC X(20) VALUE "snow".
    05 FILLER PIC X(20) VALUE "soul_fire".
    05 FILLER PIC X(20) VALUE "straw_bed".
    05 FILLER PIC X(20) VALUE "sugar_cane".
    05 FILLER PIC X(20) VALUE "tall_dry_grass".
    05 FILLER PIC X(20) VALUE "tall_seagrass".
    05 FILLER PIC X(20) VALUE "torch".
    05 FILLER PIC X(20) VALUE "torchflower".
    05 FILLER PIC X(20) VALUE "wall_torch".
    05 FILLER PIC X(20) VALUE "wheat".
    05 FILLER PIC X(20) VALUE "wither_rose".
    05 FILLER PIC X(20) VALUE "red_tulip".
    05 FILLER PIC X(20) VALUE "orange_tulip".
    05 FILLER PIC X(20) VALUE "white_tulip".
    05 FILLER PIC X(20) VALUE "pink_tulip".
 01 WS-POP-TABLE REDEFINES WS-POPPED.
    05 WS-POP              PIC X(20) OCCURS 44 TIMES.
 LINKAGE SECTION.
 01 L-KEY                  PIC X(35).
 01 L-TEXT                 PIC X(10).
 01 L-PUSH                 BINARY-LONG.
 PROCEDURE DIVISION USING L-KEY L-TEXT L-PUSH.
     MOVE 0 TO L-PUSH
     MOVE SPACES TO WS-KEY
     MOVE L-KEY TO WS-KEY
     CALL "KEY-BARE" USING WS-KEY WS-BARE
     COMPUTE WS-LEN = FUNCTION LENGTH(FUNCTION TRIM(WS-BARE))
     EVALUATE L-TEXT
         WHEN "PUSH"
             MOVE 1 TO L-PUSH
         WHEN "POPPED"
             MOVE 2 TO L-PUSH
         WHEN "IMMOVEABLE"
             MOVE 3 TO L-PUSH
     END-EVALUATE
     IF L-PUSH = 0
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
             IF WS-BARE = WS-IMM(WS-I)
                 MOVE 3 TO L-PUSH
             END-IF
         END-PERFORM
     END-IF
     IF L-PUSH = 0
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 44
             IF WS-BARE = WS-POP(WS-I)
                 MOVE 2 TO L-PUSH
             END-IF
         END-PERFORM
     END-IF
     IF L-PUSH = 0
         EVALUATE TRUE
             WHEN WS-LEN >= 7 AND WS-BARE(WS-LEN - 6:7) = "_button"
                 MOVE 2 TO L-PUSH
             WHEN WS-LEN >= 15 AND WS-BARE(WS-LEN - 14:15) = "_pressure_plate"
                 MOVE 2 TO L-PUSH
             WHEN WS-LEN >= 4 AND WS-BARE(WS-LEN - 3:4) = "_bed"
                 MOVE 2 TO L-PUSH
             WHEN WS-LEN >= 5 AND WS-BARE(WS-LEN - 4:5) = "_door"
                 MOVE 2 TO L-PUSH
             WHEN WS-LEN >= 6 AND WS-BARE(WS-LEN - 5:6) = "_torch"
                 MOVE 2 TO L-PUSH
             WHEN WS-LEN >= 7 AND WS-BARE(1:7) = "potted_"
                 MOVE 2 TO L-PUSH
         END-EVALUATE
     END-IF
     GOBACK.
 END PROGRAM BLOCKS-PUSH-OF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BSH-COLL-AT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-KIND                BINARY-LONG.
 LINKAGE SECTION.
 01 L-STATE                BINARY-LONG.
 01 L-CELL-Y               BINARY-LONG.
 COPY CTBSCTX.
 01 L-SHAPE                BINARY-LONG.
 PROCEDURE DIVISION USING L-STATE L-CELL-Y BSX-CONTEXT L-SHAPE.
     MOVE 0 TO WS-KIND
     IF L-STATE > 0 AND L-STATE < BSH-MAX-STATES AND BSH-READY = 1
         MOVE BSH-CTX(L-STATE + 1) TO WS-KIND
     END-IF
     IF WS-KIND >= 2 AND WS-KIND <= 4
         CALL "BSH-SCAFFOLD-COLL" USING L-STATE L-CELL-Y BSX-FEET-Y BSX-DESCENDING L-SHAPE
     ELSE
         CALL "BSH-COLL-ID" USING L-STATE L-SHAPE
     END-IF
     GOBACK.
 END PROGRAM BSH-COLL-AT.
