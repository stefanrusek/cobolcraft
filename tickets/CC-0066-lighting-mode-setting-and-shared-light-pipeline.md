---
spile: ticket
id: CC-0066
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
