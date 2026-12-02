*> The movement tables of contract/copy/CTBSHAPE.cpy and the collision entry of
*> specs/003-vanilla-movement/contracts/block-movement.md:
*>   BSH-MOVE-BUILD   no parameters; called by BSH-BUILD (content/src/block-shapes.cob) once the shape tables of the open set are
*>                    built: fills BSH-FLUID and BSH-LEVEL (29a section 1.2), BSH-PUSH and the block entity and unbreakable bits
*>                    of BSH-FLAGS (30 part 3 sections 5.1 and 5.4), and the movement rows of specs/003-vanilla-movement/
*>                    data-model.md section 3 for every state: BSH-SLIP (59 section 4.2), BSH-SPEED (8.3), BSH-JUMP (8.4),
*>                    BSH-BOUNCE (8.2, 10.1), BSH-CLIMB and BSH-FACING (7.3), BSH-INSIDE (10.2, 10.4), BSH-STEP (10.3), BSH-FALL
*>                    (12.4), the other bits of BSH-FLAGS and BSH-CTX 5 to 7 (10.6). The tags it names are those of the open set.
*>   BLOCKS-PUSH-OF   the push reaction of a block row (moved unchanged from core/src/block-props.cob).
*>   BSH-COLL-AT USING state id, block y (BINARY-LONG), BSX-CONTEXT (CTBSCTX.cpy), shape id out (BINARY-LONG): the collision shape of
*>                    the cell for the entity of the context (59 section 10.6): the id of BSH-COLL-ID for the context kinds 0 and 1
*>                    of BSH-CTX, the answer of BSH-SCAFFOLD-COLL for the kinds 2 to 4 (51 section 3.8.5), the powder snow rule for kind 5,
*>                    and for the kinds 6 and 7 the answer without a moving block record: a moving piston is empty and a shulker
*>                    box the full cube (51 sections 3.8.9 and 3.8.8).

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
 01 WS-REGISTRY            PIC X(48) VALUE "block".
 01 WS-TAG                 PIC X(112).
 01 WS-HAS                 BINARY-LONG.
 01 WS-HITS                BINARY-LONG.
 01 WS-SLIP                BINARY-LONG.
 01 WS-SPEED               BINARY-LONG.
 01 WS-JUMP                BINARY-LONG.
 01 WS-CLIMB               BINARY-LONG.
 01 WS-INSIDE              BINARY-LONG.
 01 WS-STEP                BINARY-LONG.
 01 WS-FALL                BINARY-LONG.
 01 WS-CTX                 BINARY-LONG.
 01 WS-SUFFOCATE           BINARY-LONG.
 01 WS-ICE                 BINARY-LONG.
 01 WS-PROPS-USED          BINARY-LONG.
 01 WS-SFLAGS              BINARY-LONG.
 01 WS-COLOURS.
    05 FILLER              PIC X(60) VALUE "|white|orange|magenta|light_blue|yellow|lime|pink|gray|".
    05 FILLER              PIC X(60) VALUE "|light_gray|cyan|purple|blue|brown|green|red|black|".
 01 WS-COLOUR              PIC X(24).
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
*>       The movement table by block (data-model section 3): friction (59 section 4.2), speed and jump factors (8.3, 8.4),
*>       restitution (8.2, 10.1), inside and step-on effects (10.2 to 10.4), landing rule (12.4) and the context kind (10.6).
         MOVE 0 TO WS-BOUNCE WS-SLIP WS-SPEED WS-JUMP WS-INSIDE WS-STEP WS-FALL WS-CTX WS-CLIMB WS-PROPS-USED
         EVALUATE WS-BARE
             WHEN "ice"
             WHEN "packed_ice"
             WHEN "frosted_ice"
                 MOVE 980 TO WS-SLIP
             WHEN "blue_ice"
                 MOVE 989 TO WS-SLIP
             WHEN "slime_block"
                 MOVE 800 TO WS-SLIP
                 MOVE 1000 TO WS-BOUNCE
                 MOVE 1 TO WS-STEP
                 MOVE 3 TO WS-FALL
             WHEN "shelf_mushroom"
                 MOVE 750 TO WS-BOUNCE
                 MOVE 1 TO WS-FALL
             WHEN "soul_sand"
                 MOVE 400 TO WS-SPEED
             WHEN "honey_block"
                 MOVE 400 TO WS-SPEED
                 MOVE 500 TO WS-JUMP
                 MOVE 4 TO WS-INSIDE
                 MOVE 2 TO WS-FALL
             WHEN "hay_block"
                 MOVE 2 TO WS-FALL
             WHEN "cobweb"
                 MOVE 1 TO WS-INSIDE
             WHEN "sweet_berry_bush"
                 MOVE 2 TO WS-INSIDE
             WHEN "powder_snow"
                 MOVE 3 TO WS-INSIDE
                 MOVE 4 TO WS-FALL
                 MOVE 5 TO WS-CTX
             WHEN "moving_piston"
                 MOVE 6 TO WS-CTX
             WHEN "bubble_column"
             WHEN "pointed_dripstone"
             WHEN "potent_sulfur"
                 MOVE 1 TO WS-PROPS-USED
         END-EVALUATE
*>       The 16 dyed beds (59 section 10.1; the straw bed has neither): the key is a dye colour and "_bed".
         IF WS-LENGTH > 4
             IF WS-BARE(WS-LENGTH - 3:4) = "_bed"
                 MOVE SPACES TO WS-COLOUR
                 STRING "|" WS-BARE(1:WS-LENGTH - 4) "|" DELIMITED BY SIZE INTO WS-COLOUR
                 MOVE 0 TO WS-HITS
                 INSPECT WS-COLOURS TALLYING WS-HITS FOR ALL WS-COLOUR(1:WS-LENGTH - 2)
                 IF WS-HITS > 0
                     MOVE 750 TO WS-BOUNCE
                     MOVE 1 TO WS-FALL
                 END-IF
             END-IF
         END-IF
         IF CT-BR-CLASS = "ShulkerBoxBlock"
             MOVE 7 TO WS-CTX
         END-IF
*>       Climbing (59 section 7.3): the climbable tag, of which scaffolding is kind 2 and the ladder kind 3; a trapdoor is kind 4
*>       in its open states. The ladder and the trapdoor keep their facing.
         MOVE "minecraft:climbable" TO WS-TAG
         CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-ID WS-HAS
         IF WS-HAS = 1
             MOVE 1 TO WS-CLIMB
             IF CT-BR-CLASS = "ScaffoldingBlock"
                 MOVE 2 TO WS-CLIMB
             END-IF
         END-IF
         IF WS-BARE = "ladder"
             MOVE 3 TO WS-CLIMB
             MOVE 1 TO WS-PROPS-USED
         END-IF
         IF CT-BR-CLASS = "TrapDoorBlock"
             MOVE 4 TO WS-CLIMB
             MOVE 1 TO WS-PROPS-USED
         END-IF
*>       The bits of BSH-FLAGS by block: suppresses bounce (59 section 8.2, tag suppresses_bounce), resets a fall in the clip
*>       (12.3, tag fall_damage_resetting), fence, wall or fence gate (30 part 8 section 14.1.3); suffocating needs the tag
*>       causes_suffocation and a full cube (24 part 1 section 12), and ice is never a solid face for a flow (29a section 1.4).
         MOVE 0 TO WS-SFLAGS WS-SUFFOCATE WS-ICE
         MOVE "minecraft:suppresses_bounce" TO WS-TAG
         CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-ID WS-HAS
         IF WS-HAS = 1
             ADD BSH-FLAG-NO-BOUNCE TO WS-SFLAGS
         END-IF
         MOVE "minecraft:fall_damage_resetting" TO WS-TAG
         CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-ID WS-HAS
         IF WS-HAS = 1
             ADD BSH-FLAG-CLIP-RESET TO WS-SFLAGS
         END-IF
         MOVE "minecraft:fences" TO WS-TAG
         CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-ID WS-HAS
         IF WS-HAS = 0
             MOVE "minecraft:walls" TO WS-TAG
             CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-ID WS-HAS
         END-IF
         IF WS-HAS = 1 OR CT-BR-CLASS = "FenceGateBlock"
             ADD BSH-FLAG-FENCE TO WS-SFLAGS
         END-IF
         MOVE "minecraft:causes_suffocation" TO WS-TAG
         CALL "CONTENT-TAG-HAS" USING WS-REGISTRY WS-TAG WS-ID WS-HAS
         MOVE 0 TO WS-HITS
         INSPECT CT-BR-FLAGS TALLYING WS-HITS FOR ALL "suffocating:never"
         IF WS-HAS = 1 AND WS-HITS = 0
             MOVE 1 TO WS-SUFFOCATE
         END-IF
         IF CT-BR-CLASS = "IceBlock"
             MOVE 1 TO WS-ICE
         END-IF
         IF WS-PROPS-USED = 1 AND WS-LIQUID = 0 AND WS-WET = 0
             CALL "BSH-PROPS-SPLIT" USING CT-BR-PROPS
         END-IF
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
*>       The blocks whose own speed factor counts whatever it is (59 section 8.3).
         IF WS-BARE = "water" OR WS-BARE = "bubble_column"
             ADD BSH-FLAG-WATER-BLOCK TO WS-FLAGS
         END-IF
         PERFORM VARYING WS-IDX FROM 0 BY 1 UNTIL WS-IDX >= WS-STATES
             COMPUTE WS-S = WS-FIRST + WS-IDX + 1
             MOVE WS-BOUNCE TO BSH-BOUNCE(WS-S)
             MOVE WS-PUSH TO BSH-PUSH(WS-S)
             MOVE WS-SLIP TO BSH-SLIP(WS-S)
             MOVE WS-SPEED TO BSH-SPEED(WS-S)
             MOVE WS-JUMP TO BSH-JUMP(WS-S)
             MOVE WS-INSIDE TO BSH-INSIDE(WS-S)
             MOVE WS-STEP TO BSH-STEP(WS-S)
             MOVE WS-FALL TO BSH-FALL(WS-S)
             MOVE WS-CLIMB TO BSH-CLIMB(WS-S)
             IF WS-CTX > 0
                 MOVE WS-CTX TO BSH-CTX(WS-S)
             END-IF
             COMPUTE BSH-FLAGS(WS-S) = WS-FLAGS + WS-SFLAGS
*>           By state: a full cube suffocates when the block does and is solid for a flow unless it is ice; an empty collision
*>           shape is geyser-passable (31 part 8 section 9.5: air, the water block, an empty collision shape).
             IF BSH-COLL(WS-S) = 1
                 IF WS-SUFFOCATE = 1
                     ADD BSH-FLAG-SUFFOCATE TO BSH-FLAGS(WS-S)
                 END-IF
                 IF WS-ICE = 0
                     ADD BSH-FLAG-FLOW-SOLID TO BSH-FLAGS(WS-S)
                 END-IF
             END-IF
             IF BSH-N(BSH-COLL(WS-S) + 1) = 0
                 ADD BSH-FLAG-GEYSER-PASS TO BSH-FLAGS(WS-S)
             END-IF
             IF WS-PROPS-USED = 1
                 CALL "BSH-PROPS-PICK" USING WS-IDX
                 EVALUATE WS-BARE
                     WHEN "bubble_column"
*>                       59 section 10.2: the drag property is the column that pulls down.
                         MOVE "drag" TO WS-NAME
                         CALL "BSH-PROP-VALUE" USING WS-NAME WS-VALUE
                         MOVE 5 TO BSH-INSIDE(WS-S)
                         IF WS-VALUE = "true"
                             MOVE 6 TO BSH-INSIDE(WS-S)
                         END-IF
                     WHEN "pointed_dripstone"
*>                       59 section 12.4: the upward tip.
                         MOVE "thickness" TO WS-NAME
                         CALL "BSH-PROP-VALUE" USING WS-NAME WS-VALUE
                         IF WS-VALUE = "tip"
                             MOVE "vertical_direction" TO WS-NAME
                             CALL "BSH-PROP-VALUE" USING WS-NAME WS-VALUE
                             IF WS-VALUE = "up"
                                 MOVE 5 TO BSH-FALL(WS-S)
                             END-IF
                         END-IF
                     WHEN "potent_sulfur"
*>                       31 part 8 section 9.6: the erupting and the continuous state launch.
                         MOVE "potent_sulfur_state" TO WS-NAME
                         CALL "BSH-PROP-VALUE" USING WS-NAME WS-VALUE
                         IF WS-VALUE = "erupting" OR WS-VALUE = "continuous"
                             ADD BSH-FLAG-GEYSER TO BSH-FLAGS(WS-S)
                         END-IF
                     WHEN OTHER
*>                       The ladder and the trapdoor (59 section 7.3): the facing, and a trapdoor climbs only while open.
                         MOVE "facing" TO WS-NAME
                         CALL "BSH-PROP-VALUE" USING WS-NAME WS-VALUE
                         EVALUATE WS-VALUE
                             WHEN "north"
                                 MOVE 1 TO BSH-FACING(WS-S)
                             WHEN "south"
                                 MOVE 2 TO BSH-FACING(WS-S)
                             WHEN "west"
                                 MOVE 3 TO BSH-FACING(WS-S)
                             WHEN "east"
                                 MOVE 4 TO BSH-FACING(WS-S)
                         END-EVALUATE
                         IF WS-CLIMB = 4
                             MOVE "open" TO WS-NAME
                             CALL "BSH-PROP-VALUE" USING WS-NAME WS-VALUE
                             IF WS-VALUE NOT = "true"
                                 MOVE 0 TO BSH-CLIMB(WS-S)
                             END-IF
                         END-IF
                 END-EVALUATE
             END-IF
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
 01 WS-FALL                BINARY-DOUBLE.
 01 WS-BOTTOM              BINARY-DOUBLE.
 01 WS-TOP                 BINARY-DOUBLE.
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
     EVALUATE WS-KIND
         WHEN 2 THRU 4
             CALL "BSH-SCAFFOLD-COLL" USING L-STATE L-CELL-Y BSX-FEET-Y BSX-DESCENDING L-SHAPE
         WHEN 5
*>           Powder snow (59 section 10.6): a fall distance above 2.5 gives the box 0.9 high; else leather boots with the feet
*>           above the cell's top (y > cell y + 1 - 1.0E-5) and no shift give the full cube; else nothing. The floats are
*>           compared as integers (nanoblocks, millionths of a block).
             MOVE 0 TO L-SHAPE
             COMPUTE WS-FALL ROUNDED = BSX-FALL-DISTANCE * 1000000
             COMPUTE WS-BOTTOM ROUNDED = BSX-FEET-Y * 1000000000
             COMPUTE WS-TOP ROUNDED = (L-CELL-Y + 1) * 1000000000 - 9999.999747378752
             IF WS-FALL > 2500000
                 INITIALIZE BSC-SHAPE
                 MOVE 1 TO BSC-N
                 MOVE 16000 TO BSC-V(1, 4) BSC-V(1, 6)
                 MOVE 14400 TO BSC-V(1, 5)
                 CALL "BSH-INTERN" USING L-SHAPE
             ELSE
                 IF BSX-SNOW-WALKER = 1 AND WS-BOTTOM > WS-TOP AND BSX-DESCENDING = 0
                     MOVE 1 TO L-SHAPE
                 END-IF
             END-IF
         WHEN 6
*>           A moving piston without a moving block record is empty (51 section 3.8.9).
             MOVE 0 TO L-SHAPE
         WHEN 7
*>           A shulker box without a moving block record is the full cube (51 section 3.8.8).
             MOVE 1 TO L-SHAPE
         WHEN OTHER
             CALL "BSH-COLL-ID" USING L-STATE L-SHAPE
     END-EVALUATE
     GOBACK.
 END PROGRAM BSH-COLL-AT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BSH-FALL-ON.
*> The landing rule of 59 section 12.4 for the block state landed on (contracts/block-movement.md section 3): the fall
*> distance is multiplied by L-FACTOR, L-ADDED is added, and the damage call takes L-MULTIPLIER. L-KIND: 0 no damage call,
*> 1 fall damage, 2 stalagmite damage. L-SHIFT 1: the entity holds shift (the slime row).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-RULE                BINARY-LONG.
 LINKAGE SECTION.
 01 L-STATE                BINARY-LONG.
 01 L-SHIFT                BINARY-LONG.
 01 L-FACTOR               FLOAT-LONG.
 01 L-ADDED                FLOAT-LONG.
 01 L-MULTIPLIER           FLOAT-LONG.
 01 L-KIND                 BINARY-LONG.
 PROCEDURE DIVISION USING L-STATE L-SHIFT L-FACTOR L-ADDED L-MULTIPLIER L-KIND.
     MOVE 1 TO L-FACTOR L-MULTIPLIER L-KIND
     MOVE 0 TO L-ADDED WS-RULE
     IF L-STATE > 0 AND L-STATE < BSH-MAX-STATES AND BSH-READY = 1
         MOVE BSH-FALL(L-STATE + 1) TO WS-RULE
     END-IF
     EVALUATE WS-RULE
         WHEN 1
             MOVE 0.5 TO L-FACTOR
         WHEN 2
             MOVE 0.2 TO L-MULTIPLIER
         WHEN 3
             IF L-SHIFT = 1
                 MOVE 0 TO L-KIND
             ELSE
                 MOVE 0 TO L-MULTIPLIER
             END-IF
         WHEN 4
             MOVE 0 TO L-KIND
         WHEN 5
             MOVE 2.5 TO L-ADDED
             MOVE 2 TO L-MULTIPLIER
             MOVE 2 TO L-KIND
     END-EVALUATE
     GOBACK.
 END PROGRAM BSH-FALL-ON.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PLAYER-POSE-BOX.
*> USING pose (BINARY-LONG, Pose enum id of docs/protocol/53 section 1), half width, height, eye height out (FLOAT-LONG): the box
*> of the open content set's Player for the pose (contracts/block-movement.md section 3). The standard set's rows are the table of
*> 53 section 2.1 (an unlisted pose has the standing entry); the cobolcraft set's player (cobolcraft:operator) uses the standard
*> player box in gameplay (docs/design/standin-content.md section 3), so both sets have the same rows.
 DATA DIVISION.
 LINKAGE SECTION.
 01 L-POSE                 BINARY-LONG.
 01 L-HALF                 FLOAT-LONG.
 01 L-HEIGHT               FLOAT-LONG.
 01 L-EYE                  FLOAT-LONG.
 PROCEDURE DIVISION USING L-POSE L-HALF L-HEIGHT L-EYE.
     MOVE 0.3 TO L-HALF
     MOVE 1.8 TO L-HEIGHT
     MOVE 1.62 TO L-EYE
     EVALUATE L-POSE
         WHEN 5
             MOVE 1.5 TO L-HEIGHT
             MOVE 1.27 TO L-EYE
         WHEN 1
         WHEN 3
         WHEN 4
             MOVE 0.6 TO L-HEIGHT
             MOVE 0.4 TO L-EYE
         WHEN 2
             MOVE 0.1 TO L-HALF
             MOVE 0.2 TO L-HEIGHT
             MOVE 0.2 TO L-EYE
         WHEN 7
             MOVE 0.1 TO L-HALF
             MOVE 0.2 TO L-HEIGHT
     END-EVALUATE
     GOBACK.
 END PROGRAM PLAYER-POSE-BOX.
