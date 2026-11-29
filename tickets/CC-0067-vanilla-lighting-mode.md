---
spile: ticket
id: CC-0067
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: [CC-0066]
  relates_to: [CC-0007]
  supersedes: []
implementation:
  branch: 006-lane-lightvanilla
  pr:
---

# CC-0067: Vanilla lighting mode

## Summary
In the vanilla lighting mode the world is lit as `docs/protocol/12-client-rendering.md` §1 describes: directional face brightness, smooth lighting with ambient occlusion, the emission floor, and the 16 by 16 light map with its curve, tint, day timeline inputs and brightness option. Entities, block entities, the hand and particles are lit through the same light map. This covers the lighting stories of CC-0007.

## User Stories

### As a Player, I want block faces lit as in the rendering reference
- Given the vanilla mode, when I look at terrain, then each face has the directional brightness of §1.1, with the nether table in a nether-type dimension and no shading for quads with `shade:false`.
- Given the vanilla mode and smooth lighting on, when I look at a corner or an edge between blocks, then the vertices are lit and darkened by the algorithm of §1.3 to §1.5 and §1.7.
- Given smooth lighting is off or a block is excluded by §1.2, when it is drawn, then it uses the flat path of §1.6.
- Given a block that emits light, when it is drawn, then its block light is at least its emission (§1.4).

### As a Player, I want light levels to turn into colours as in the rendering reference
- Given block light and sky light at a place, when it is drawn, then its colour comes from the light map of §1.8.
- Given the day passes, when night falls, then sky-lit places take the sky light factor and colour of the day timeline (§1.8b, §3.2).
- Given the brightness option, when I change it, then dark places are lifted as step 8 and 9 of §1.8 describe.
- Given the Night Vision or the Darkness effect, when it is active, then the light map follows §1.8b.

### As a Player, I want everything in the world lit the same way
- Given an entity, a block entity, a particle or my hand, when it is drawn, then it takes its light coordinates through the light map (§1.9, §6.9-6.10, 42-particles, 52-1, 34-9).

## Functional Requirements
- FR-001: face brightness per §1.1, including the `cardinal_light` nether table and `shade:false`.
- FR-002: smooth lighting and ambient occlusion per §1.2 to §1.5 and §1.7, including the `ambientocclusion` model key and the `ao` option; the worked examples of §9 hold.
- FR-003: the emission floor of §1.4 with a per-state emission table on the client.
- FR-004: the light map of §1.8 with every input of §1.8b (block factor and flicker, block light tint, sky factor and colour, ambient colour per dimension, night vision, darkness, boss darkening, brightness option); the worked values of §9 V6 hold.
- FR-005: the `gamma` option is read, shown on the options screen and applied.
- FR-006: entities, ground items, block entities, signs, paintings, the hand and particles are lit through the light map with their documented light coordinates; emissive layers and emissive particles stay at full light.
- FR-007: the look of the result is reviewed by the operator from the screenshots of CC-0066.
- FR-008 (operator, 2026-11-28, from the foundation screenshot of the test scene): where the ground steps up against a block wall, the ground blocks are shaded on the side close to the wall.

## Notes
> [!NOTE]
> Current state (survey of 2026-11-28). Terrain is flat per face with factors down 0.5, up 1.0, north/south 0.8, east/west 0.6 and a 0.1 floor on block light only (`client/src/mesher.cob:287-295`, 372-377); no nether table, no `shade:false` (`BM-SHADE`, `client/copy/CLSTATE.cpy:1397`), no emission table (T42004). Daylight is the stand-in `SK-U`, 1000 by day and 200 at night (`client/src/sky.cob:88-183`), passed by `cc_vk_daylight` (`client/src/submit.cob:108-110`). Entities use `max(sky × daylight, block)/15` with a 0.1 floor (`client/src/entities-render.cob:12-28`), paintings likewise (`entities-painting.cob:99`), the hand uses the two-light formula times the light at the eye (`hand.cob:294-422`, 1067-1071; T32907), particles are full bright (`particles-live.cob:19`, 362). `L32-BRIGHTNESS-CURVE` (`core/src/light-32.cob:312`) holds the curve of §1.8.

> [!NOTE]
> Open in the docs: the light map sampler filtering is inferred as bilinear (§1.8); the UiLightmap values (§10 question 11); the weather `sky_light_color` blend (§3.5 question 3). CC-0007 stays as it is; its sky, fog and cloud stories are not part of this ticket.

> [!NOTE]
> State on 006-lane-lightvanilla (2026-11-28). Done for terrain: smooth lighting and ambient occlusion of block quads (`client/src/mesher-smooth.cob`), the per-state emission and shade tables (`ST-EMIT`, `ST-DARK`, stand-in states included), the light map of §1.8 with the overworld day timeline and the `gamma` option read into `CL-GAMMA` (`client/src/lightmap.cob`). Added on 2026-11-28 (third session): the nether face table by the dimension type's `cardinal_light` (`RG-DIM-CARDINAL`, `PL-CARDINAL`; block faces and fluid faces, in the vanilla and vibrant modes), the `ao` option (`CL-AO`; off, every block takes the flat path and keeps the emission floor), the `ambientocclusion` model key (`MR-NOAO`, `BM-NOAO`: the state's first model). The options screen lists every option of the option table, `gamma` and `ao` among them, as `<name>: <value>` buttons (`client/src/screens/options.cob`); a click on `gamma` adds 0.1 and is applied at once (`acc_f2us16_options_screen`). Not done at that time: FR-006; in FR-001 `shade:false`; in FR-004 the nether and end inputs, flicker, night vision, darkness and boss darkening (see the notes of the fourth and fifth session below).

> [!NOTE]
> Gaps in `docs/protocol/12-client-rendering.md` found while implementing, and what the code does in each:
> - §1.4 and §1.6 do not say which block state's emission is the floor when the light of the cell P+F is read for a face of the block at P. The code: on the flat path the emission of the block being drawn is the least block light of its faces; a cell sampled by the smooth path takes the emission of the state in that cell.
> - §1.4 names `emissiveRendering` states (full bright) but no document lists which states have it. The code treats no state as such.
> - §1.7 says `TransparentBlock` and its subclasses have shade 1.0 and names three subclasses "among them"; the full set of subclasses is not listed. The code takes shade 1.0 for a block whose class name in the block registry (24 part 1) contains `Transparent` but not `HalfTransparent`, or is `StainedGlassBlock`, `TintedGlassBlock`, `LightBlock`, `BarrierBlock` or `StructureVoidBlock`; 0.2 for `MudBlock` and `SoulSandBlock`; every other block by its collision shape (0.2 for a full block).
> - §1.8b gives the sky factor and the sky light colour by the day timeline; how rain and thunder change them (§3.5) is not given as numbers for the light map. The code ignores the weather in the light map.
> - §1.1 says a model element with `shade: false` uses the factor 1.0 (marked inferred) and cites 08 §5.4; 08 §5.4 says the `shade` boolean is not read in this version and names `shade_direction_override` in its place. The code reads `shade_direction_override` only and does nothing for `shade`.
> - 08 §5.1 gives `ambientocclusion` a default "if absent everywhere in the chain" and does not say which model decides when several models of a parent chain name it. The code takes the nearest model of the chain that names it.
> - 29a §10.4 gives a fluid cell one light for all its faces (the larger, per channel, of the light of the cell and of the cell above) and names no ambient occlusion for fluids; it cites "12 §4" for the face factors, which are in 12 §1.1. The code keeps one light per fluid cell in every mode; with the nether table the top and the bottom take 0.9 and a side takes up × its own factor (0.72 and 0.54).
> - 13 §7 puts Brightness (`gamma`) and Smooth Lighting (`ao`) on the Video Settings screen, with the caption values `Moody`, `Default`, `Bright` for `gamma`. The client has one options screen for all options (builtin-ui-art 6.2), which shows the stored value.

> [!NOTE]
> Measured on 2026-11-28 at commit ab37f6bb, both modes in one run of `test_perf_mesh` on a loaded machine (load averages 20.34 24.03 28.45): `MESH-SECTION` of the terrain section (1945 quads) 8,745 µs in the vanilla mode and 5,086 µs in the beta mode; of the solid section 9,204 µs and 5,551 µs. With `ao:false` the vanilla picture of the step scene at tick 6000 is pixel for pixel the beta picture of that scene (`step-vanilla-day-ao-off.png` against `step-beta-day.png` in `gatefast-logs/lighting/vanilla/`).

> [!NOTE]
> FR-006, state of 2026-11-28 (fourth session). Every world mesh but the UI is drawn by a pipeline with the world vertex shader, which reads lit vertices (`shim/src/cc_vk.c` `create_pipelines`: opaque, translucent, their cull variants, crumbling and glint use `world.vert`; only `CC_PIPE_UI` uses `ui.vert`): the entity mesh (opaque), the ground item mesh (translucent), the hand, the arm and the particles. The inventory preview and the item icons are drawn by the UI pipeline and are not changed.
> - In the vanilla and vibrant modes the 21 places that compute the scalar light of a figure call `LIGHT-MARK` (`client/src/lit.cob`) after it; the vertices written with the mark become lit vertices (brightness block × 16 + 256 × sky × 16, sky term −(1 + shade + 256 × 255), shade = the face factor or the two-light value the program already computed) at `LIT-FLUSH` (entity and ground item meshes) and `LIT-FLUSH-HAND` (hand and arm), called from `RENDER-LIST-BUILD`. In the beta mode `LIGHT-MARK` returns at once and every value is as before. Full bright layers (brightness 1: eyes layers, a bright held item) are not marked and stay full bright. A thrown item with the full bright flag and a glow squid take block light 15 with the sky light of their cell (34-1 Open question 6; 34-8).
> - Particles (`PARTICLES-MESH`): in the vanilla and vibrant modes a particle of the wired classes heart, crit, poof and spit, cloud and smoke is a lit vertex of the default light of 42-1 §4.3 (the cell of its position, block light raised to that cell's emission, shade 1); the huge explosion and the sweep attack stay full bright (42-2 §3.4, 42-5). Beta mode: full bright as before.
> - Tests: `test_lit` (4 cases), `acc_cc0067_entity_light` (8 cases: operator entity, item on the ground, block in the hand, in the vanilla, vibrant and beta modes), `acc_cc0067_particle_light` (4 cases). Ten older test programs that assert the scalar brightness now set the beta mode first (a client starts in the vanilla mode).
> - Not done or not checked: the cell each program reads is the one it read before (the cell of the entity's position for thrown items, orbs and ground items), where 34-1 §6 names the cell of the light-probe (eye) position; block light 15 for an entity on fire (34-1 §6) is not applied; a program that marks again for a part of a figure (a carried block, a held item) leaves the part's light in force for the vertices the figure writes after it; sign text, the end portal faces, the weather quads, the glint meshes and the beam are written without a mark and are drawn as before; block entity models were not looked at one by one in a picture.
> - Gaps in the docs: 34-1 Open question 6 (overrides of `getLightProbePosition` in subclasses were not enumerated); 52-1 Open question 2 (which getter supplies a block entity's packed brightness); no document lists the states with emissive rendering (42-1 §4.3 gives such a cell full bright; the code treats no state as such).

> [!NOTE]
> State of 2026-11-28 (fifth session), after the merge of `origin/006-lighting` 11b507a0.
> - FR-004, added in `client/src/lightmap.cob`: the nether inputs (ambient colour #302821, sky light factor 0) and the end inputs (ambient colour #3f473f, sky light colour #ac60cd, the sky light factor is the end flash intensity of 38 §11, a third of it while a boss bar with the world fog flag is shown), taken from the dimension state `DIMFX-ENV` already keeps by the dimension's name; the flicker (`CL-FLICKER`, `LIGHTMAP-TICK` once a client tick, `FUNCTION RANDOM`; held at 0 while light shots are made); the Night Vision factor of mob effect 15 (`LIGHTMAP-NIGHT-VISION`) with the colour #999999; the boss bar darkening (`HX-BB-DARK`, lerped from the tick before by `CL-PARTIAL`). `SUBMIT-FRAME` makes the map again when one of them changes. Tests: `test_lightmap` (23 cases; the expected values are computed from the nine steps of 12 §1.8 outside the program).
> - FR-004, not done: the Darkness effect (steps 6 and 9), the water vision of Conduit Power as the night vision factor, the dimension type's `attributes` and `timelines` of Registry Data as the source of the inputs.
> - Gaps in the docs for those: 12 §1.8b names "the player's Darkness effect blend factor" and 12 §3.3 "the effect's smoothed 0..1 intensity"; no document gives how it is computed. 12 §1.8b and §3.3 name the player's "water vision" value; no document gives how it is computed. 04 §7 item 7 lists the per-attribute value codecs of `EnvironmentAttributeMap` and which attributes are syncable as not expanded, so the wire form of `visual/ambient_light_color`, `visual/sky_light_factor`, `visual/sky_light_color` and `visual/block_light_tint` in a dimension type is not given; the client goes by the dimension name (`minecraft:the_nether`, `minecraft:the_end`), every other dimension takes the overworld inputs.
> - Light Update: in a hosted superflat world of the standard content set, the Light Update the server sends after `setblock … minecraft:glowstone` reaches the client; the replica then holds block light 14 beside and above the glowstone and 13 two cells away, and the ground beside it is meshed again with block light of 12 or more, also after the world is saved, left and opened again (`acc_cc0067_light_update`, 10 cases, all passed on the first run). In the saved terrain world used for the pictures the vertices of the section mesh around a placed glowstone held block light 160 to 224 (a temporary dump, removed), and the night picture with two glowstones is 2.4 to 4.8 times as bright (mean green of 100 pixel wide patches, vanilla mode; 3.0 to 5.8 in the beta mode) as the same picture without them on the ground within the light's reach and equal in the top rows (`glowstone-vanilla-night.png` against `noglowstone-vanilla-night.png` in `gatefast-logs/lighting/vanilla/`). Changed: `WORLD-LIGHT-UPDATE` now marks the sections of all eight chunks around the changed chunk for meshing (before: the four face neighbours; smooth lighting reads the cells diagonal to a vertex, 12 §1.3); red case in `test_world_replica` (expected=110 observed=000).
> - Pictures of entities: `LIGHT-SHOTS-STILL` removes the entity and the ground item draws from the pictures per lighting mode (CC-0066 FR-006), which is why earlier pictures showed no summoned animal. `--light-shots-entities` (`CL-CMP-ENTITIES`) keeps both meshes (`test_light_shots_entities`, 4 cases). Pictures in `gatefast-logs/lighting/vanilla/`: `entities-{beta,vanilla,vibrant}-{day,night}.png` (a cow and a dropped diamond in the open, a pig and a dropped diamond under a stone roof, tick 6000 and 18000, each summoned with `NoAI`). In the vanilla pictures the cow and the diamond in the open have the brightness and, at night, the blue cast of the ground around them; the pig and the diamond under the roof are darker than those in the open, by day and at night. In the beta night picture the pig under the roof is not darker than the cow in the open. The inside of the shelter is black by day in every mode: the server's stand-in gives its cells sky light 0 (no sideways spreading, `core/src/light.cob`).
> - FR-006, not done: the light probe cell (34-1 Open question 6: the cell of the eye position; the client has no eye height per entity type, every program reads the cell of the entity's feet); block light 15 for an entity on fire (34-1 §6). A program that marks again for a part of a figure reads the same cell as the figure (the cell of the entity's feet: `item-held.cob`, `entities-carry.cob`, `entities-render.cob`), so the light in force after the part equals the figure's; no case with a different output was found, and no red case was written.
> - Mesher cost, measured at 1b437e50, both modes in the same run, load averages 26.49 29.28 28.34, two rounds, `MESH-SECTION` in µs (terrain section / solid section). Debug build: vanilla 8,262 / 8,873 and 9,422 / 9,611; beta 5,109 / 6,200 and 5,285 / 6,048. Release build (`make build RELEASE=1`, the test built with `RELEASE=1 python3 tools/runtests.py --build build/release --only test_perf_mesh client`): vanilla 1,442 / 1,238 and 1,794 / 1,266; beta 1,209 / 1,152 and 1,149 / 989. Sample profile of the debug build in the vanilla mode, top of stack: `MESH-SMOOTH` 2657, `MESH-SECTION` 2191, `MESH-CELL` 872, memmove 512, `MESH-HIDDEN` 339, `cob_check_linkage_size` 137. No change was made to the mesher in this session.
