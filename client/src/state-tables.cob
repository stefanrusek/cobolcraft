*> The per-state tables of the mesher (plan R-M: built once at load): for state id s, row s + 1,
*> ST-OPAQUE (1 = the state occludes the faces of its neighbours) and ST-BLOCK (its block id, so a
*> non-opaque block can hide its own faces against the same block, as lucite does). With a content
*> set open (CT-OPEN) they come from it through CONTENT-BLOCK-OF-STATE, one row per state of the
*> set (ST-COUNT = CT-STATE-COUNT, at most CL-MAX-STATES); with none they come from the stand-in
*> table CL-BS of CLCONST.cpy (ST-COUNT = CL-STAND-STATES). The rule on a content row: a block is
*> opaque unless its flags say noOcclusion, noCollision, air, liquid or replaceable, or its class
*> is open (fences, walls, doors, panes and the
*> like) or a see-through material (glass, ice, leaves): the client holds no shape for a state, so this is the class-level approximation of the
*> occlusion shape (24 part 1 section 5.2: canOcclude and a full block shape). A state that passes the class rule occludes by its outline shape (51; the
*> face classes of state-faces.cob: ST-SHAPED, ST-OWN, ST-NB, ST-COVER): a neighbour hides a face only when its face covers the whole face (a slab hides the
*> side of a full block not at all, the full block hides the whole side of the slab); it is opaque (ST-OPAQUE) only when its outline is the full cube (a double slab is). A state at or above
*> ST-COUNT is not opaque and has block 0. STATE-TABLES-ENSURE builds them when they are not.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. STATE-TABLES-ENSURE.
*> USING CLIENT-STATE: STATE-TABLES-BUILD unless the tables are built (ST-READY).
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     IF ST-READY = 0
         CALL "STATE-TABLES-BUILD" USING CLIENT-STATE
     END-IF
     GOBACK.
 END PROGRAM STATE-TABLES-ENSURE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. STATE-WL-VALUE.
*> USING state code (BINARY-LONG), waterlogged out (PIC 9): 1 when the state's property waterlogged is "true", else 0 (CONTENT-STATE-PROPS of the state).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-STATUS              BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-PROPS.
    05 WS-P-COUNT          BINARY-LONG.
    05 WS-P-ENTRY OCCURS 16 TIMES.
       10 WS-P-NAME        PIC X(24).
       10 WS-P-VALUE       PIC X(32).
 LINKAGE SECTION.
 01 L-CODE                 BINARY-LONG.
 01 L-WET                  PIC 9.
 PROCEDURE DIVISION USING L-CODE L-WET.
     MOVE 0 TO L-WET
     CALL "CONTENT-STATE-PROPS" USING L-CODE WS-PROPS WS-STATUS
     PERFORM VARYING WS-P FROM 1 BY 1 UNTIL WS-P > WS-P-COUNT
         IF WS-P-NAME(WS-P) = "waterlogged" AND WS-P-VALUE(WS-P) = "true"
             MOVE 1 TO L-WET
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM STATE-WL-VALUE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. STATE-TABLES-BUILD.
*> USING CLIENT-STATE: fills ST-OPAQUE and ST-BLOCK for every state of the set (or the stand-in
*> table) and clears the rows above; ST-READY becomes 1.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CONTENT.
 COPY CTBSHAPE.
 COPY CLFACES.
 01 WS-S                   BINARY-LONG.
 01 WS-LIMIT               BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-CODE                BINARY-LONG.
 01 WS-OPAQUE              PIC 9.
 01 WS-ROW                 PIC X(819).
 01 WS-FLUID               PIC 9.
 01 WS-HITS                BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-OPP                 BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-LAST-BLOCK          BINARY-LONG.
 01 WS-WL-STRIDE           BINARY-LONG.
 01 WS-WL-FIRST            PIC 9.
 01 WS-FIRST-CODE          BINARY-LONG.
 01 WS-CODE2               BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-FLIP                BINARY-LONG.
 01 WS-WET                 PIC 9.
 01 WS-Q                   BINARY-LONG.
 01 WS-PAR                 BINARY-LONG.
 01 WS-Q2                  BINARY-LONG.
 01 WS-M-OPAQUE            PIC 9.
 01 WS-M-HONEY             PIC 9.
 01 WS-M-OVL               PIC 9.
 01 WS-M-LEAF              PIC 9.
 01 WS-M-FORCE-ON          BINARY-LONG.
 01 WS-M-FORCE-OFF         BINARY-LONG.
 01 WS-M-DYNAMIC           BINARY-LONG.
 01 WS-SOLID               BINARY-LONG.
 01 WS-FLOW-REGISTRY       PIC X(48) VALUE "block".
 01 WS-FLOW-TAG            PIC X(112) VALUE "minecraft:blocks_fluid_flow".
 01 WS-FLOW-ROW            BINARY-LONG.
 01 WS-M-FLOWSTOP          BINARY-LONG.
 01 WS-FLOWSTOP            BINARY-LONG.
 01 WS-M-WL                PIC 9.
 01 WS-M-FLUID             PIC 9.
 01 WS-M-BASE              BINARY-LONG.
 01 WS-M-KIND              BINARY-LONG.
 01 WS-M-KEY               PIC X(48).
 01 WS-M-SHADE             PIC 9.
 01 WS-M-NUMBER            PIC X(41).
 01 WS-LIGHT               BINARY-LONG.
 01 WS-P-STATUS            BINARY-LONG.
 01 WS-HALF-HITS           BINARY-LONG.
 01 WS-PROPS.
    05 WS-P-COUNT          BINARY-LONG.
    05 WS-P-ENTRY OCCURS 16 TIMES.
       10 WS-P-NAME        PIC X(24).
       10 WS-P-VALUE       PIC X(32).
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO BL-READY
     MOVE 0 TO SB-READY
     CALL "STATE-LIMIT" USING WS-LIMIT
     MOVE FUNCTION MIN(WS-LIMIT, CL-MAX-STATES) TO ST-COUNT
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > CL-MAX-STATES
         MOVE 0 TO ST-OPAQUE(WS-S) ST-BLOCK(WS-S) ST-FLUID(WS-S) ST-LEVEL(WS-S) ST-OVERLAY(WS-S) ST-SOLID(WS-S) ST-SHAPED(WS-S) ST-LIKE(WS-S) ST-LEAF(WS-S) ST-EMIT(WS-S) ST-DARK(WS-S) ST-FLOWSTOP(WS-S)
     END-PERFORM
*>   A state that does not occlude: its faces need the whole neighbour face to hide them (class 1) and hide nothing (class 2).
     PERFORM VARYING WS-AT FROM 1 BY 1 UNTIL WS-AT > 393222
         MOVE 1 TO ST-OWN(WS-AT)
         MOVE 2 TO ST-NB(WS-AT)
     END-PERFORM
     CALL "STATE-FACES-INIT"
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 2048
         MOVE SPACES TO ST-BLOCK-NAME(WS-S)
     END-PERFORM
     IF CT-OPEN = 1 AND CT-STATE-COUNT > 0
*>       The collision and outline shape of every state (51 block shapes): the content library's tables, built once per set type.
         CALL "BSH-BUILD"
         MOVE -1 TO WS-LAST-BLOCK
*>       The block tag blocks_fluid_flow of the set (29a section 9), when it holds one (row 0: none).
         CALL "TAG-FIND" USING WS-FLOW-REGISTRY WS-FLOW-TAG WS-FLOW-ROW
         PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > ST-COUNT
             COMPUTE WS-CODE = WS-S - 1
             CALL "CONTENT-BLOCK-OF-STATE" USING WS-CODE WS-BLOCK WS-INDEX WS-ROW WS-STATUS
             MOVE WS-BLOCK TO ST-BLOCK(WS-S)
*>           Everything the rules read is in the block's row, which is the same for every state of a block: the rules are applied once to a block (a standard table has 30 000 states
*>           of about 1 100 blocks, and the strings of the row were searched for 35 words a state).
             IF WS-BLOCK NOT = WS-LAST-BLOCK
                 MOVE WS-BLOCK TO WS-LAST-BLOCK
                 MOVE 0 TO WS-WL-STRIDE
                 CALL "STATE-ROW-OPAQUE" USING WS-ROW WS-M-OPAQUE
                 CALL "CONTENT-TAG-HAS" USING WS-FLOW-REGISTRY WS-FLOW-TAG WS-BLOCK WS-M-FLOWSTOP
                 MOVE WS-ROW TO CT-BLOCK-ROW
                 MOVE 0 TO WS-HITS
                 INSPECT CT-BR-CLASS TALLYING WS-HITS FOR ALL "HoneyBlock"
                 MOVE 0 TO WS-M-HONEY
                 IF WS-HITS > 0
                     MOVE 1 TO WS-M-HONEY
                 END-IF
                 CALL "STATE-FLUID-OF" USING WS-ROW WS-M-FLUID
                 MOVE 0 TO WS-HITS
                 INSPECT CT-BR-PROPS TALLYING WS-HITS FOR ALL "waterlogged"
                 MOVE 0 TO WS-M-WL
                 IF WS-HITS > 0
                     MOVE 1 TO WS-M-WL
                 END-IF
                 MOVE 0 TO WS-HITS
                 INSPECT CT-BR-CLASS TALLYING WS-HITS FOR ALL "Transparent" ALL "IceBlock" ALL "SlimeBlock" ALL "HoneyBlock"
                     ALL "Leaves" ALL "StainedGlass" ALL "TintedGlass"
                 MOVE 0 TO WS-M-OVL
                 IF WS-HITS > 0
                     MOVE 1 TO WS-M-OVL
                 END-IF
*>               The builder flags that decide isSolid before the shape does (24 part 1 section 5.2, the first matching row wins): forceSolidOn, forceSolidOff, dynamicShape.
                 MOVE 0 TO WS-M-FORCE-ON WS-M-FORCE-OFF WS-M-DYNAMIC
                 INSPECT CT-BR-FLAGS TALLYING WS-M-FORCE-ON FOR ALL "forceSolidOn" WS-M-FORCE-OFF FOR ALL "forceSolidOff"
                     WS-M-DYNAMIC FOR ALL "dynamicShape"
                 MOVE 0 TO WS-HITS
                 INSPECT CT-BR-CLASS TALLYING WS-HITS FOR ALL "Leaves"
                 MOVE 0 TO WS-M-LEAF
                 IF WS-HITS > 0
                     MOVE 1 TO WS-M-LEAF
                 END-IF
*>               The light the block gives off (12 section 1.4; the light column of 24 part 1, read by the rules the core reads it by): a number, and
*>               for some blocks a rule on the state's properties (WS-M-KIND above 0).
                 MOVE SPACES TO WS-M-NUMBER
                 UNSTRING CT-BR-LIGHT DELIMITED BY SPACE INTO WS-M-NUMBER
                 MOVE 0 TO WS-M-BASE
                 IF WS-M-NUMBER NOT = SPACES AND FUNCTION TEST-NUMVAL(WS-M-NUMBER) = 0
                     COMPUTE WS-M-BASE = FUNCTION NUMVAL(WS-M-NUMBER)
                 END-IF
                 CALL "BLOCKS-LIGHT-KIND" USING CT-BR-LIGHT WS-M-BASE WS-M-KIND
                 MOVE SPACES TO WS-M-KEY
                 MOVE FUNCTION TRIM(CT-BR-KEY) TO WS-M-KEY
*>               The shade brightness (12 section 1.7): 0 by the collision shape, 1 always 1.0 (the transparent classes, the light block, the barrier,
*>               the structure void), 2 always 0.2 (mud, soul sand).
                 MOVE 0 TO WS-HITS
                 INSPECT CT-BR-CLASS TALLYING WS-HITS FOR ALL "Transparent" ALL "StainedGlassBlock" ALL "TintedGlassBlock"
                     ALL "LightBlock" ALL "BarrierBlock" ALL "StructureVoidBlock"
                 MOVE 0 TO WS-HALF-HITS
                 INSPECT CT-BR-CLASS TALLYING WS-HALF-HITS FOR ALL "HalfTransparent"
                 SUBTRACT WS-HALF-HITS FROM WS-HITS
                 MOVE 0 TO WS-M-SHADE
                 IF WS-HITS > 0
                     MOVE 1 TO WS-M-SHADE
                 END-IF
                 MOVE 0 TO WS-HITS
                 INSPECT CT-BR-CLASS TALLYING WS-HITS FOR ALL "MudBlock" ALL "SoulSandBlock"
                 IF WS-HITS > 0
                     MOVE 2 TO WS-M-SHADE
                 END-IF
             END-IF
             MOVE WS-M-BASE TO WS-LIGHT
             IF WS-M-KIND > 0
                 CALL "CONTENT-STATE-PROPS" USING WS-CODE WS-PROPS WS-P-STATUS
                 CALL "BLOCKS-STATE-LIGHT" USING WS-M-KIND WS-M-BASE WS-M-KEY WS-PROPS WS-LIGHT
             END-IF
             MOVE WS-LIGHT TO ST-EMIT(WS-S)
             IF WS-M-SHADE = 2
                 MOVE 1 TO ST-DARK(WS-S)
             END-IF
             IF WS-M-SHADE = 0 AND BSH-READY = 1 AND BSH-COLL(WS-S) = 1
                 MOVE 1 TO ST-DARK(WS-S)
             END-IF
             MOVE WS-M-OPAQUE TO WS-OPAQUE
*>           A state that occludes by its shape (the class rule below: not an open or see-through class; slabs, stairs, carpets, snow layers and trapdoors are in) hides what its faces cover
*>           (the face classes); it is opaque, hiding every face and the light, only when its outline shape is the full cube (id 1).
             IF WS-OPAQUE = 1 AND BSH-READY = 1 AND BSH-OUT(WS-S) NOT = 0
                 MOVE 1 TO ST-SHAPED(WS-S)
                 MOVE BSH-OUT(WS-S) TO WS-SHAPE
                 CALL "STATE-FACES-SHAPE" USING WS-SHAPE
                 PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 6
                     COMPUTE WS-OPP = WS-D + 1 - 2 * FUNCTION MOD(WS-D + 1, 2)
                     COMPUTE WS-AT = WS-CODE * 6 + WS-D
                     MOVE SF-OWN(WS-SHAPE + 1, WS-D) TO ST-OWN(WS-AT)
                     MOVE SF-NB(WS-SHAPE + 1, WS-OPP) TO ST-NB(WS-AT)
                 END-PERFORM
             END-IF
*>           A state that does not occlude but fills the cube (glass, ice, leaves) hides its faces against the same block.
             IF WS-OPAQUE = 0 AND BSH-READY = 1 AND BSH-OUT(WS-S) = 1
                 MOVE 1 TO ST-LIKE(WS-S)
             END-IF
*>           A leaves block hides a face only against another leaves block and only with the cutoutLeaves option off (LeavesBlock.skipRendering, 24 part 1
*>           section 9.1; the mesher reads CL-LEAVES-CULL): ST-LEAF replaces ST-LIKE for it, so the Fancy default draws every leaf face.
             IF WS-M-LEAF = 1
                 MOVE 0 TO ST-LIKE(WS-S)
                 MOVE 1 TO ST-LEAF(WS-S)
             END-IF
*>           HalfTransparentBlock.skipRendering hides a face against the same block whatever the outline (honey's is smaller than the cube).
             IF WS-OPAQUE = 0 AND BSH-READY = 1 AND WS-M-HONEY = 1
                 MOVE 1 TO ST-LIKE(WS-S)
             END-IF
             IF WS-OPAQUE = 1 AND BSH-READY = 1 AND BSH-OUT(WS-S) NOT = 1
                 MOVE 0 TO WS-OPAQUE
             END-IF
             MOVE WS-OPAQUE TO ST-OPAQUE(WS-S)
             MOVE WS-M-FLUID TO WS-FLUID
*>           A waterlogged state (a block with the property, set true) holds water and keeps its model (4).
*>           The property waterlogged is a boolean ("true" first): its value in the states of a block alternates in runs of the stride of the property, found once a block as the
*>           first state at which it differs from that of the block's first state.
             IF WS-FLUID = 0 AND WS-M-WL = 1
                 IF WS-WL-STRIDE = 0
                     COMPUTE WS-FIRST-CODE = WS-CODE - WS-INDEX
                     CALL "STATE-WL-VALUE" USING WS-FIRST-CODE WS-WL-FIRST
                     MOVE 4097 TO WS-FLIP
                     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 4096 OR WS-FLIP < 4097
                         COMPUTE WS-CODE2 = WS-FIRST-CODE + WS-J
                         CALL "STATE-WL-VALUE" USING WS-CODE2 WS-WET
                         IF WS-WET NOT = WS-WL-FIRST
                             MOVE WS-J TO WS-FLIP
                         END-IF
                     END-PERFORM
                     MOVE WS-FLIP TO WS-WL-STRIDE
                 END-IF
                 DIVIDE WS-INDEX BY WS-WL-STRIDE GIVING WS-Q
                 DIVIDE WS-Q BY 2 GIVING WS-Q2 REMAINDER WS-PAR
                 MOVE WS-WL-FIRST TO WS-WET
                 IF WS-PAR = 1
                     COMPUTE WS-WET = 1 - WS-WL-FIRST
                 END-IF
                 IF WS-WET = 1
                     MOVE 4 TO WS-FLUID
                 END-IF
             END-IF
             MOVE WS-FLUID TO ST-FLUID(WS-S)
*>           isSolid (24 part 1 section 5.2), from the block's flags and the state's collision shape.
             MOVE BSH-COLL(WS-S) TO WS-SHAPE
             CALL "STATE-SOLID-OF" USING WS-M-FORCE-ON WS-M-FORCE-OFF WS-M-DYNAMIC WS-SHAPE WS-SOLID
             MOVE WS-SOLID TO ST-SOLID(WS-S)
*>           What stops the flow vector beside a fluid (29a section 1.4): the tag's answer, isSolid in a set without the tag.
             CALL "STATE-FLOWSTOP-OF" USING WS-FLOW-ROW WS-M-FLOWSTOP WS-SOLID WS-FLOWSTOP
             MOVE WS-FLOWSTOP TO ST-FLOWSTOP(WS-S)
*>           The classes that take the overlay sprite of the water beside them (29a 10.3).
             IF WS-M-OVL = 1
                 MOVE 1 TO ST-OVERLAY(WS-S)
             END-IF
             IF WS-FLUID > 0 AND WS-FLUID < 3
                 MOVE WS-INDEX TO ST-LEVEL(WS-S)
             END-IF
*>           The block's name as the table holds it, without a namespace (the tint sources key on it).
             IF WS-BLOCK >= 0 AND WS-BLOCK < 2048 AND WS-STATUS = CT-OK
                 IF ST-BLOCK-NAME(WS-BLOCK + 1) = SPACES
                     MOVE WS-ROW TO CT-BLOCK-ROW
                     MOVE CT-BR-KEY TO ST-BLOCK-NAME(WS-BLOCK + 1)
                 END-IF
             END-IF
         END-PERFORM
     ELSE
*>       The stand-in table: the block id is the hex digit of its row (0 to 9, A, B); every state but 0 is a full cube.
         MOVE 0 TO BSH-READY BSH-TYPE
         PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > ST-COUNT
             COMPUTE WS-CODE = FUNCTION ORD(CL-BS-BLOCK(WS-S)) - 1
             COMPUTE ST-BLOCK(WS-S) = WS-CODE - 48
             IF WS-CODE >= 65
                 COMPUTE ST-BLOCK(WS-S) = WS-CODE - 55
             END-IF
             MOVE CL-BS-OPAQUE(WS-S) TO ST-OPAQUE(WS-S) ST-SHAPED(WS-S) ST-DARK(WS-S) ST-SOLID(WS-S) ST-FLOWSTOP(WS-S)
             COMPUTE ST-LIKE(WS-S) = 1 - CL-BS-OPAQUE(WS-S)
*>           The light a stand-in state gives off (standin-content section 1.1: the lit glowtube 15, the goto_pad 6, every other state 0).
             EVALUATE CL-BS-TEXT(WS-S)
                 WHEN "glowtube lit=true"
                     MOVE 15 TO ST-EMIT(WS-S)
                 WHEN "goto_pad"
                     MOVE 6 TO ST-EMIT(WS-S)
             END-EVALUATE
*>           An opaque stand-in state is a whole face for its neighbours.
             IF CL-BS-OPAQUE(WS-S) = 1
                 PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 6
                     COMPUTE WS-AT = (WS-S - 1) * 6 + WS-D
                     MOVE 1 TO ST-NB(WS-AT)
                 END-PERFORM
             END-IF
         END-PERFORM
     END-IF
     CALL "STATE-FACES-MATRIX" USING CLIENT-STATE
     MOVE 1 TO ST-READY
     GOBACK.
 END PROGRAM STATE-TABLES-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. STATE-FLUID-OF.
*> USING block row (PIC X(819), CT-BLOCK-ROW), fluid out (PIC 9): the fluid the block's states hold (29a section 1.2): 1 water
*> and 2 lava (the liquid blocks, whose state index is the level; they have no model), 3 water for a block that is always wet and
*> has a model of its own without collision (kelp, seagrass, the bubble column), else 0; STATE-TABLES-BUILD sets 4 for a
*> waterlogged state (water, a model and its collision).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-KEY                 PIC X(35).
 LINKAGE SECTION.
 01 L-ROW                  PIC X(819).
 01 L-FLUID                PIC 9.
 PROCEDURE DIVISION USING L-ROW L-FLUID.
     MOVE L-ROW TO CT-BLOCK-ROW
     MOVE CT-BR-KEY TO WS-KEY
     MOVE 0 TO L-FLUID
     EVALUATE WS-KEY
         WHEN "water"
             MOVE 1 TO L-FLUID
         WHEN "lava"
             MOVE 2 TO L-FLUID
         WHEN "kelp"
         WHEN "kelp_plant"
         WHEN "seagrass"
         WHEN "tall_seagrass"
         WHEN "bubble_column"
             MOVE 3 TO L-FLUID
     END-EVALUATE
     GOBACK.
 END PROGRAM STATE-FLUID-OF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. STATE-ROW-OPAQUE.
*> USING block row (PIC X(819), CT-BLOCK-ROW), opaque out (PIC 9): the rule of the header.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-HITS                BINARY-LONG.
 01 WS-TRAP                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  PIC X(819).
 01 L-OPAQUE               PIC 9.
 PROCEDURE DIVISION USING L-ROW L-OPAQUE.
     MOVE L-ROW TO CT-BLOCK-ROW
     MOVE 0 TO WS-HITS
     INSPECT CT-BR-FLAGS TALLYING WS-HITS FOR ALL "noOcclusion" ALL "noCollision" ALL "air"
         ALL "liquid" ALL "replaceable"
     INSPECT CT-BR-CLASS TALLYING WS-HITS FOR ALL "Fence" ALL "Wall"
         ALL "Door" ALL "Pane" ALL "Bars" ALL "Chest" ALL "Bed"
         ALL "Anvil" ALL "Cauldron" ALL "Hopper" ALL "Ladder" ALL "Rail" ALL "Button" ALL "Lever"
         ALL "Torch" ALL "Sign" ALL "Banner" ALL "Skull" ALL "Flower" ALL "Sapling" ALL "Cake"
         ALL "Lantern" ALL "Campfire" ALL "Liquid" ALL "Air" ALL "Transparent" ALL "Glass"
         ALL "IceBlock" ALL "Leaves"
*>   A trapdoor (class TrapDoorBlock) is no door: it occludes by its shape, as slabs, stairs, carpets and snow layers do.
     MOVE 0 TO WS-TRAP
     INSPECT CT-BR-CLASS TALLYING WS-TRAP FOR ALL "TrapDoor"
*>   HalfTransparentBlock (blue ice, ice, slime, honey, stained glass) is no TransparentBlock: it occludes unless its flags say noOcclusion.
     INSPECT CT-BR-CLASS TALLYING WS-TRAP FOR ALL "HalfTransparent"
     SUBTRACT WS-TRAP FROM WS-HITS
     MOVE 1 TO L-OPAQUE
     IF WS-HITS > 0
         MOVE 0 TO L-OPAQUE
     END-IF
     GOBACK.
 END PROGRAM STATE-ROW-OPAQUE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. STATE-SOLID-OF.
*> USING the counts of the words forceSolidOn, forceSolidOff and dynamicShape in the block's flags, the collision shape id of the state (CTBSHAPE.cpy), solid out
*> (BINARY-LONG): isSolid of 24 part 1 section 5.2, the first matching row: forced on 1; forced off 0; a dynamic shape (no shape cache) 0; an empty collision shape 0;
*> the mean of the three edges of the shape's bounding box at least 35/48 of a block 1; the box a block high or more 1; else 0. The boxes are in thousandths of a
*> pixel (16000 a block), so the mean is at least 35/48 when the three edges sum to 35000.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-B                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-LOW                 BINARY-LONG OCCURS 3 TIMES.
 01 WS-HIGH                BINARY-LONG OCCURS 3 TIMES.
 LINKAGE SECTION.
 01 L-ON                   BINARY-LONG.
 01 L-OFF                  BINARY-LONG.
 01 L-DYNAMIC              BINARY-LONG.
 01 L-SHAPE                BINARY-LONG.
 01 L-SOLID                BINARY-LONG.
 PROCEDURE DIVISION USING L-ON L-OFF L-DYNAMIC L-SHAPE L-SOLID.
     MOVE 0 TO L-SOLID
     IF L-ON > 0
         MOVE 1 TO L-SOLID
         GOBACK
     END-IF
     IF L-OFF > 0 OR L-DYNAMIC > 0 OR L-SHAPE = 0
         GOBACK
     END-IF
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
         MOVE BSH-V(L-SHAPE + 1, 1, WS-K) TO WS-LOW(WS-K)
         MOVE BSH-V(L-SHAPE + 1, 1, WS-K + 3) TO WS-HIGH(WS-K)
     END-PERFORM
     PERFORM VARYING WS-B FROM 2 BY 1 UNTIL WS-B > BSH-N(L-SHAPE + 1)
         PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
             MOVE FUNCTION MIN(WS-LOW(WS-K), BSH-V(L-SHAPE + 1, WS-B, WS-K)) TO WS-LOW(WS-K)
             MOVE FUNCTION MAX(WS-HIGH(WS-K), BSH-V(L-SHAPE + 1, WS-B, WS-K + 3)) TO WS-HIGH(WS-K)
         END-PERFORM
     END-PERFORM
     IF WS-HIGH(1) - WS-LOW(1) + WS-HIGH(2) - WS-LOW(2) + WS-HIGH(3) - WS-LOW(3) >= 35000 OR WS-HIGH(2) - WS-LOW(2) >= 16000
         MOVE 1 TO L-SOLID
     END-IF
     GOBACK.
 END PROGRAM STATE-SOLID-OF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. STATE-FLOWSTOP-OF.
*> USING the row of the block tag blocks_fluid_flow in the set (0 when the set holds no such tag), the block is a member of it, isSolid of the state, stop out
*> (BINARY-LONG): 1 when the state stops the flow vector of a fluid beside it (29a section 1.4 step 1.3: the block at the neighbour is in the block tag
*> blocks_fluid_flow, section 9: #blocks_motion and #all_signs). A set without the tag (a test set, the stand-in set) answers isSolid of the state: an
*> approximation of the tag, named here.
 DATA DIVISION.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-MEMBER               BINARY-LONG.
 01 L-SOLID                BINARY-LONG.
 01 L-STOP                 BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-MEMBER L-SOLID L-STOP.
     MOVE L-SOLID TO L-STOP
     IF L-ROW > 0
         MOVE L-MEMBER TO L-STOP
     END-IF
     GOBACK.
 END PROGRAM STATE-FLOWSTOP-OF.
