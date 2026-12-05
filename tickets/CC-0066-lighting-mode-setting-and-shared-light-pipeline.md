---
spile: ticket
id: CC-0066
type: feature
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: []
  relates_to: [CC-0007]
  supersedes: []
implementation:
  branch: 006-lane-lightfound
  pr:
---

# CC-0066: Lighting mode setting and shared light pipeline

## Summary
The client gets a lighting mode with three values, beta, vanilla and vibrant, chosen in the video options and switched while a world is open. The parts the three modes share are built here: terrain vertices carry a block light and sky light pair with shade and occlusion, the shaders get a light map texture and room for more parameters, and a screenshot comparison facility renders one fixed scene once per mode.

## User Stories

### As a Player, I want to choose how the world is lit
- Given the video options, when I open them, then a lighting mode option shows one of beta, vanilla and vibrant.
- Given a world is open, when I change the lighting mode, then the world is drawn in the new mode without leaving the world, and the old meshes keep drawing until their sections are meshed again.
- Given I changed the lighting mode, when I start the game again, then the mode I chose is still set.

### As a Contributor, I want one picture per lighting mode of a fixed scene
- Given a fixed world, camera position and time of day, when the comparison facility runs, then it writes one screenshot per lighting mode.
- Given two runs of the same build, when their screenshots of one mode are compared, then they are equal, so that a changed picture shows a changed render.

## Functional Requirements
- FR-001 (operator, 2026-11-28): there are three lighting modes: beta, vanilla and vibrant.
- FR-002 (operator, 2026-11-28): screenshots per mode are how the operator reviews the modes while away from the computer.
- FR-003: the lighting mode is an option of options.txt, shown on the options screen, applied at once and saved; a change marks every loaded section for meshing as the cutoutLeaves option does.
- FR-004: a terrain vertex carries block light, sky light, the face shade and the occlusion value separately; the brightness is computed from them by the mode's shader path and no longer pre-multiplied by the mesher.
- FR-005: the shim gives the world shaders a light map texture (16 by 16, `docs/protocol/12-client-rendering.md` §1.8) besides the atlas, and a way to pass more parameters than the present push-constant block holds.
- FR-006: the comparison facility takes a world, a camera, a time of day and an output folder, and writes one screenshot per mode; what only a GPU run can confirm is left to the operator's review of those pictures.

## Notes
> [!NOTE]
> Current state (survey of 2026-11-28, branch 004-perf-frame be11d4d1). The mesher computes one brightness per face (`client/src/mesher.cob` header 1-18, factors `WS-FACTORS` 287-295, tables `WS-LB`/`WS-LS` 372-377). The vertex is 44 bytes: x y z u v brightness alpha sky r g b (shim-abi §9, `contract/include/ccshim.h:85-98`). `shim/shaders/world.vert` draws `max(in_brightness, in_sky * push.daylight)`. The descriptor set layout is one combined image sampler (`shim/src/cc_vk.c:511-523`); the push-constant block is 32 floats, 128 bytes, all used (`cc_vk.c:520`, 1146-1152); there are no uniform buffers. Options live in `client/copy/CLOPTS.cpy` and `client/src/options.cob`; `OPTIONS-APPLY` (613-693) applies cutoutLeaves through `WORLD-DIRTY-ALL` (`client/src/world-replica.cob:497-516`). `gamma` and `ao` are stored and read by no program. Screenshots: `--screenshot-after-frames`, `--screenshot-then-exit`, `--camera`, `--world`, `CC_COMMANDS_AT_FRAME` (`client/src/args.cob`). No golden-image comparison exists; shim pixel tests read back through `shim/tests/vk_readback.h`.

> [!NOTE]
> State of the implementation (2026-11-28, branch 006-lane-lightfound). The option is `lightingMode` (`beta`, `vanilla`, `vibrant`; default `vanilla`), row 161 of `client/copy/CLOPTS.cpy`, state `CL-LIGHT-MODE`. The vertex stays 44 bytes: a negative sky float marks a lit vertex, brightness = block + 256 x sky (0 to 240 each), sky = -(1 + shade + 256 x occlusion) (0 to 255 each); only block and fluid meshes are lit vertices, occlusion is always 255. The shim has `cc_vk_lightmap` (16 x 16, linear) and `cc_vk_params` (64 floats, float 0 the mode) (shim-abi section 9). The comparison facility is `client/src/light-shots.cob`: `--light-shots <folder>`, `--light-shots-time <ticks>` (default 6000), with `--world`, `--camera`, `--screenshot-then-exit`; it writes `beta.png`, `vanilla.png`, `vibrant.png`. Held still for equal pictures: time of day, day count, game time (cloud scroll), rain and thunder, animated sprites; drawn: terrain, sun, moon, stars, clouds only. `client/tests/acc_cc0066_light_shots.cob` compares two runs byte for byte.

> [!NOTE]
> Where the modes differ with the foundation alone (2026-11-28). Beta draws max(shade x L, 0.1); vanilla and vibrant draw shade x max(L, 0.1) through the light map, with L = max(block / 15, sky / 15 x daylight). They differ where shade x L < 0.1: beta is 0.1 there, the other two between 0.1 x shade and 0.1 (bottom faces, shade 0.5: down to 0.05; shade 0.6: 0.06; shade 0.8: 0.08; top faces not at all). Vanilla and vibrant are the same path. The shade is stored in 255ths, so 0.5 is 128 / 255 in every mode. Measured on the test scene (1708 x 960): beta against vanilla 40 pixels differ, each by 1 of 255 in a channel, by day and by night; vanilla against vibrant 0 pixels.

> [!NOTE]
> Operator's request after play-testing (2026-11-30): "also move the render settings to the first page". Before: the options screen (`client/src/screens/options.cob`) showed the 161 rows of `client/copy/CLOPTS.cpy` in the table's order, 7 to a page on 23 pages, so `lightingMode` (row 161) was the last button of page 23; the rendering rows of 13 section 7 (`graphicsPreset`, `preferredGraphicsBackend`, `renderDistance`, `simulationDistance`, `entityDistanceScaling`, `maxFps`, `enableVsync`) were page 1 already. After (branch 006-lane-optpage): `lightingMode` is the first button of page 1 (`OT-SCREEN-FIRST`), and every other row follows in the table's order one place later, so page 1 is `lightingMode` and rows 1 to 6, `enableVsync` (row 7) is the first button of page 2, and page 23 ends with `forceUnicodeFont` (row 160). The page count (23), the 7 rows to a page, the table and the order of the lines of options.txt are unchanged. 13 section 7.6 gives the vanilla layout (an Options screen that leads to Video Settings and other sub-screens); this screen is the one paged list it was before.

> [!NOTE]
> Default (2026-12-04, CC-0216, the operator's decision): the default of `lightingMode` is `vibrant`. The `default vanilla` of the note of 2026-11-28 above is the state of that date.
