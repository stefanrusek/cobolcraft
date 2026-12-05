*> The block shape tables (docs/protocol/51-block-shapes.md), built by BSH-BUILD (content/src/block-shapes.cob) from the open
*> content set and read by the client (physics, targeting) and the core (movement checks). EXTERNAL, so every program that
*> COPYs this book shares the one record.
*>   BSH-READY      1 once BSH-BUILD has run with a set open; 0 otherwise (then every state is a full cube, 0 the void).
*>   BSH-TYPE       the set type (CT-SET-TYPE + 1) the tables were built for, 0 when none: BSH-BUILD skips a set it has built.
*>   BSH-COLL, BSH-OUT   the collision shape id and the outline (targeting) shape id of block state s, at index s + 1.
*>   BSH-CLIMB      1 for a state of the tag minecraft:climbable (ladder, vines, scaffolding; 24 part 1 section 12): the climbing rules of 13 section 1.3.
*>   BSH-SLIP       the block friction of state s in thousandths when it is not the default 0.6 (ice, packed ice, frosted ice 980, blue ice 989, slime 800; 18 section 3.2), else 0.
*>   BSH-OFS        the model offset kind of state s (51 section 1.4): 0 none, 1 XZ, 2 XYZ (vertical limit 0.2), 3 XZ with limit 0.125 (pointed dripstone, sulfur spike), 4 XYZ with vertical limit 0.1 (small dripleaf); read by BSH-MODEL-OFFSET.
*>   BSH-SOFS       1 for a state whose SHAPES are moved by its offset (51 section 1.4, R4: the flower family, bamboo stalk, bamboo sapling, pointed dripstone, sulfur spike, mangrove propagule); the other offset blocks move only their model. BSH-OFFSET (the shape offset) is the offset of kind BSH-OFS for these states and 0 for the rest.
*>   BSH-INT        the interaction shape id of state s (51 section 1.8.1: cauldrons, composter, hopper, scaffolding; 0 = the default, the empty shape): it only refines the face of a targeting hit (1.8.3 item 3).
*>   BSH-OCC        the occlusion shape id of state s (51 section 1.8.1 item 2: empty for a block that cannot occlude), BSH-DAMP its light dampening (0 to 15) and BSH-LFLG its light flags (the sum of 1 canOcclude, 2 useShapeForLightOcclusion, 4 propagatesSkylightDown).
*>   BSH-CTX        1 for a state whose outline depends on the player's hand (the light block, 51 section 1.5): its tabled outline is empty and the client targets it as a full cube while the held item is a light item.
*> The movement tables (specs/003-vanilla-movement/contracts/block-movement.md section 1), filled by BSH-MOVE-BUILD
*> (content/src/block-movement.cob), each at index s + 1:
*>   BSH-CTX values 5 to 7: 5 powder snow, 6 moving piston, 7 shulker box (their collision shape depends on the entity or
*>                  on a moving block record; BSH-COLL-AT answers it; 59 section 10.6).
*>   BSH-CLIMB values 2 to 4: 2 scaffolding (no sneak hold), 3 ladder, 4 open trapdoor (climbs only over a ladder of the
*>                  same facing; 59 section 7.3). 1 stays every other state of the climbable tag.
*>   BSH-SPEED      the block speed factor in thousandths, 0 for 1000 (59 section 8.3).
*>   BSH-JUMP       the block jump factor in thousandths, 0 for 1000 (59 section 8.4).
*>   BSH-BOUNCE     the restitution in thousandths (59 section 8.2).
*>   BSH-FACING     the facing of a ladder or trapdoor: 0 none, 1 north, 2 south, 3 west, 4 east.
*>   BSH-INSIDE     the inside effect (59 section 10.2): 0 none, 1 cobweb, 2 berry bush, 3 powder snow, 4 honey,
*>                  5 bubble column up, 6 bubble column down.
*>   BSH-STEP       the step-on effect: 0 none, 1 slime step slow-down (59 section 10.3).
*>   BSH-FALL       the landing rule (59 section 12.4): 0 default, 1 half distance (dyed bed, shelf mushroom),
*>                  2 multiplier 0.2 (hay, honey), 3 slime, 4 powder snow, 5 upward dripstone tip.
*>   BSH-FLUID      0 none, 1 water, 2 lava (the state's own fluid or the water of a waterlogged state; 29a section 1.2).
*>   BSH-LEVEL      the liquid block's level 0 to 15 (0 the source, 1 to 7 amount 8 - level, 8 and over falling; 29a section 1.2);
*>                  0 for a waterlogged or always wet state (a source) and without a fluid.
*>   BSH-FLAGS      the sum of: 1 suppresses bounce, 2 suffocating, 4 solid for fluid flow, 8 resets a fall in the clip of
*>                  59 section 12.3, 16 fence, wall or fence gate (supporting block), 32 erupting or continuous geyser,
*>                  64 geyser-passable, 128 has a block entity, 256 unbreakable (destroy speed -1), 512 the block water or
*>                  bubble_column (its own speed factor counts, 59 section 8.3).
*>   BSH-PUSH       the push reaction (30 part 3 section 5.4): 0 PUSH_PULL, 1 PUSH, 2 POPPED, 3 IMMOVEABLE.
*>   BSH-SHAPE      shape id i at index i + 1: BSH-N boxes, each (x1, y1, z1, x2, y2, z2) in thousandths of a pixel (1/16 block,
*>                  so 16000 is one block); shape id 0 is empty and 1 is the full cube. Equal shapes share an id.
*>   BSC-SHAPE      the candidate shape the builder assembles (same layout as one BSH-SHAPE).
*>   BSH-HASH       the open-addressing table that finds an equal shape (shape id + 1, 0 = free slot).
 78 BSH-MAX-SHAPES        VALUE 2000.
 78 BSH-MAX-BOXES         VALUE 16.
 78 BSH-MAX-STATES        VALUE 40000.
 78 BSH-HASH-SIZE         VALUE 8191.
 78 BSH-FLAG-NO-BOUNCE    VALUE 1.
 78 BSH-FLAG-SUFFOCATE    VALUE 2.
 78 BSH-FLAG-FLOW-SOLID   VALUE 4.
 78 BSH-FLAG-CLIP-RESET   VALUE 8.
 78 BSH-FLAG-FENCE        VALUE 16.
 78 BSH-FLAG-GEYSER       VALUE 32.
 78 BSH-FLAG-GEYSER-PASS  VALUE 64.
 78 BSH-FLAG-ENTITY       VALUE 128.
 78 BSH-FLAG-UNBREAKABLE  VALUE 256.
 78 BSH-FLAG-WATER-BLOCK  VALUE 512.
 01 BSH-STORE EXTERNAL.
    05 BSH-READY          BINARY-LONG.
    05 BSH-COUNT          BINARY-LONG.
    05 BSH-TYPE           BINARY-LONG.
    05 BSH-COLL           BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-OUT            BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-CLIMB          BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-SLIP           BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-OFS            BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-CTX            BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-SOFS           BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-INT            BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-OCC            BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-DAMP           BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-LFLG           BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-SPEED          BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-JUMP           BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-BOUNCE         BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-FACING         BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-INSIDE         BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-STEP           BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-FALL           BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-FLUID          BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-LEVEL          BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-FLAGS          BINARY-SHORT UNSIGNED OCCURS 40000 TIMES.
    05 BSH-PUSH           BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 BSH-SHAPE OCCURS 2000 TIMES.
       10 BSH-N           BINARY-LONG.
       10 BSH-BOX OCCURS 16 TIMES.
          15 BSH-V        BINARY-LONG OCCURS 6 TIMES.
    05 BSH-HASH           BINARY-LONG OCCURS 8191 TIMES.
 01 BSH-CAND EXTERNAL.
    05 BSC-SHAPE.
       10 BSC-N           BINARY-LONG.
       10 BSC-BOX OCCURS 16 TIMES.
          15 BSC-V        BINARY-LONG OCCURS 6 TIMES.
