---
spile: ticket
id: CC-0068
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: []
  relates_to: [CC-0007]
  supersedes: []
implementation:
  branch: 006-lane-lightengine
  pr:
---

# CC-0068: The light engine of doc 32 serves the world

## Summary
The light the server computes follows `docs/protocol/32-light-engine.md` for every caller: sky light spreads sideways and both kinds of light respect the face shapes of blocks such as slabs and stairs. The column stand-in and the client's sky stopgap are removed.

## User Stories

### As a Player, I want places under overhangs and beside openings lit by the sky
- Given a cell below an overhang next to open sky, when the chunk is lit, then its sky light is the level the spreading rules of §5.2 give, not 0.
- Given a slab or a stair, when light meets it, then it passes or is stopped by the face shapes as §2.1 describes.
- Given I place or break a block, when the light changes, then the changed sections reach the client with the levels of the doc-32 engine.

### As a Contributor, I want one light engine
- Given any program that reads light (mobs, growth, redstone, portals), when it asks for a level, then the answer comes from the doc-32 engine, and `core/src/light.cob` and `core/src/light-spread.cob` are gone.
- Given the client receives chunk light, when it meshes, then it uses the stored levels and `client/src/sky-stopgap.cob` is gone.

## Functional Requirements
- FR-001: block light per §5.1 and sky light per §5.2 and §5.3 with occlusion per §2 and the overrides of §7, over all loaded chunks and all sections of a dimension, for every block state.
- FR-002: the validation cases of §10 and the worked examples of §5.4 hold.
- FR-003: every caller of the stand-in is served by the engine; the stand-in programs are removed.
- FR-004: the client sky stopgap is removed and the client applies light as §8.2 describes.
- FR-005: chunk and Light Update packets carry the engine's levels.
- FR-006 (operator, 2026-11-28): under a roof, the open cells one step inside from open sky have sky light 14: 15 outside, minus 1 for each step inward.

## Operator statements (2026-11-28)
- "Two adjacent spots can never differ by more than 1 light level." A property test on real worlds follows once the engine is connected: over lit chunks (a generated cobolcraft region, a standard region and the roofed shelter of FR-006), for every pair of face-adjacent cells, the difference of sky light and of block light. Which pairs the rule covers, from `docs/protocol/32-light-engine.md`: sections 5.1 and 5.4 give a cell the level of a lit neighbour less max(1, opacity), so the rule holds for face-adjacent cells of opacity 0 or 1 with no occluding face shape between them (section 2.1) whose sections both store a layer; sky cells at or above a column's lowest source are 15 (5.2). Section 6.7 reads a sky cell of a section without a layer, below the column's top section, as the bottom row of the next stored section above it, and block light of a section without a layer as 0; for such a sky section beside a section that stores a layer the doc states no bound on the difference. `core/tests/test_light_32_adjacent.cob` (2026-11-28) compares every face-adjacent pair of air cells in x and z -8 to 23, Y 45 to 160 of the cobolcraft world with the shelter of FR-006 and a lit glowtube in it: 318140 pairs, 17208 with sky light below 15, 12494 with block light, none differs by more than 1. A standard region is not yet tested.
- On cost: "Unless a block state changes, it doesn't change. Changes propagate out until the lit level of block under consideration is already the same or higher than its previous calculated value." The work of a block change is to be bounded by the cells whose level changes; a chunk lit once is not lit again unless a block state in reach changes.

## Notes
> [!NOTE]
> Measured on 2026-11-28 (`core/tests/test_light_32_shelter.cob`, cobolcraft world, shelter built with `WORLD-SET-BLOCK`, levels read with `LIGHT-RAW`, stand-in deciding light): sky light of the cells (8, 151, 3), (8, 151, 4), (8, 151, 5) is 15, 0, 0. FR-006 asks 15, 14, 13.

> [!NOTE]
> Current state (survey of 2026-11-28, and CC-0007 "State at the end of the polish run"). `core/src/light.cob` serves every caller: `LIGHT-SKY` (769) works column by column without sideways spreading; `LIGHT-ADD` (83), `LIGHT-REMOVE` (216), `LIGHT-FRESH` (341), `LIGHT-BLOCK-CHANGED` (584), `LIGHT-UPDATE-BUILD` (1138). `core/src/light-spread.cob` approximates sideways sky light for mob and growth rules only. The doc-32 engine is `core/src/light-32.cob` to `light-32e.cob` with `core/copy/L32.cpy`: a fixed window of 4 by 4 chunks, 4 sections, 64 block-state ids, not connected; only `L32-EFFECTIVE-SKY`, `L32-PATH-COST` and `L32-BLOCK-RULES` are called. T0697 (`specs/002-client-polish/tasks/core/phase-42c.md:61`) is ticked with the note NOT DONE: the callers use the chunk cache of `CELLS.cpy`. T19506 (`tasks/lanes/p46c.md:11`): the block is the engine itself. Branch `002-lane-p46d`: fd9fde0d (engine with a persistent 6 by 6 window over the chunk cache, not connected), 27049faa (locate and bit tables), 1a9f576d (the finding that it stays unconnected). Cut task lines: T33604 (bugblack: no sideways sky spreading, no face-shape occlusion of the sky column), T62504 (bugstairlight: stairs and slabs leak block light, sky 0 under a slab or overhang, soul sand dampening unknown). `client/src/sky-stopgap.cob` is marked "REMOVE WHEN CC-0007 LANDS" and is called from `mesher.cob:880-883`, `mesher-fluid` and `world-replica.cob:490`.

> [!NOTE]
> The second SDD run kept this out of scope (FR-043 of `specs/002-client-polish/spec.md`, plan decision D-light). The operator named lighting the biggest visible issue on 2026-11-28.

> [!NOTE]
> State of 2026-11-28 on `006-lane-lightengine` (engine connected, stand-in deleted). `docs/design/standin-content.md` section 5.2 still states the stand-in light policy (sky 15 at and above the column top, else 0); the wire fixtures `contract/fixtures/wire/play-s2c-31-light-update.hex` and `play-s2c-2e-level-chunk-with-light-spawn.hex` cited it. Both fixtures now hold sky light 14 in the lucite cell (8, 58, 8) under the marker glowtube (one nibble each, `f0` to `fe`; `docs/protocol/32-light-engine.md` section 5.2) and name doc 32 in their headers; no other byte changed.

> [!NOTE]
> Faults found and fixed on 2026-11-28. (1) The class overrides of 32 section 7 were matched by the content row's own class name, so two-cell plants, the pitcher crop, the firefly bush, copper grates and stained glass had dampening 1; `docs/protocol/24` parts 3, 5, 6 and 8 give 0. (2) A state the core's block table holds after the content set's had no engine state. (3) `LIGHT-SET-BLOCK` sent a Light Update holding zeros for a neighbour chunk left unlit when the engine started again after a change of the block table. Red runs: `test_light_32_registry` (`expected=0 0 0 0 0 0 0 0 0 0 observed=0 1 0 0 0 0 0 0 0 0`; `expected=9 1 0 0 0 0 0 0 0 0 observed=0 0 0 0 0 0 0 0 0 0`), `acc_us12_worldsim_play` (nine Light Updates observed where one for chunk (0, 0) is expected).

> [!NOTE]
> Doc gap (2026-11-28): `docs/protocol/32-light-engine.md` section 8.3 names the stages `INITIALIZE_LIGHT` and `LIGHT` and does not say which neighbour chunks, at which status, the `LIGHT` stage requires before it runs. The stand-in loaded the eight neighbours of every chunk it lit; the engine lights a chunk without loading any. `core/tests/test_world.cob` ("generating its 8 neighbours", expected `1 9 ...`, observed `1 1 ...`) and `core/tests/test_blocks.cob` ("chunk (3, 0) was not loaded and unlit") assert that loading; `test_ground_item_physics` and `test_itemphys_41_3` use a chunk that was loaded only by it. The four programs fail on this branch. `acc_us12_worldsim_ice` depended on the same loading through the order of the random draws shared by the ticking chunks; it now loads the 25 chunks its player has in view (33 section 2.2) and passes with its expectation unchanged.
