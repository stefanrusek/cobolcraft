---
spile: ticket
id: CC-0071
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: [CC-0070, CC-0066]
  relates_to: []
  supersedes: []
implementation:
  branch: 006-lane-vibrant
  pr:
---

# CC-0071: Vibrant lighting mode

## Summary
The vibrant lighting mode is an advanced rendering mode in the spirit of Minecraft's Vibrant Visuals. It is built from the model's recollection of what Vibrant Visuals looks like, not from a clean-room document.

## User Stories

### As a Player, I want an impressive rendering mode
- Given the vibrant mode, when I look at the world by day, then it shows the effects chosen for the first version (see Open Questions).
- Given the vibrant mode, when I switch back to vanilla or beta, then the world is drawn as those modes draw it.

## Functional Requirements
- FR-001 (operator, 2026-11-28): "Vibrant is based on your recollection of what Minecraft vibrant visuals is like. For a start of an impressive rendering mode."
- FR-002: the effects of the first version are those the operator chooses. Operator, 2026-11-29, to the plan "sun shadows, then bloom on emissive blocks, then volumetric light and water reflections": "that seems fine". The effects are built in that order.
- FR-003: the mode is built on the several-pass renderer of CC-0070.
- FR-004: the look is reviewed by the operator from the screenshots of CC-0066; no headless check confirms it.

## Open Questions
- Answered 2026-11-29 (FR-002): which effects make the first version, and in which order: sun shadows, bloom on emissive blocks, volumetric light, water reflections.
- No frame-rate target is agreed (CC-0054 on branch 004-perf-frame is a draft; constitution 2.7).

## Notes
> [!NOTE]
> No document under `docs/` describes this mode. The renderer today has one forward pass and no offscreen targets (see CC-0070).

> [!NOTE]
> 2026-11-29, first effect (FR-002): the shadows of the sun and the moon, on branch `006-lane-vibrant` (base `006-lane-multipass` bd192649).
> - What is built: in the vibrant mode the frame has a shadow pass (the opaque section meshes and the entity mesh around the eye, drawn from the light into the 2048 x 2048 shadow target of CC-0070), the main pass and the final pass (the copy to the window). The beta and vanilla modes name no pass. The light matrix is computed in the client (`client/src/shadow.cob`): an orthographic projection along the direction of the sun (the moon while the sun is below the horizon), centred on the eye and snapped to whole texels of the map. The world shaders split the sky light of a lit vertex into an ambient part and a direct part; the direct part is multiplied by the cosine term and the shadow test (16 texel reads, a 3 x 3 texel box filter that moves smoothly; depth bias constant + per slope). Block light is not shadowed. A vertex without sky light is drawn exactly as in the vanilla mode. The vibrant mode now uses the vanilla light map (before: the foundation's grey map).
> - Design values chosen for the first version (not from a document; all in `client/copy/CLVIBRANT.cpy`): shadow map half extent 64 blocks (one texel = 1/16 block with 2048 texels), depth range 256 blocks each way; depth bias 0.75 texel + 1.75 texel x slope, slope at most 6; shadow fade-out from 0.85 of the half extent; direct light fades in between elevation sines 0.05 and 0.25; moon strength 0.3 of the sun's; ambient part 0.64 x (0.86, 0.93, 1.00); direct part 0.52 x (1.00, 0.86, 0.63) for the sun and 0.52 x (0.80, 0.88, 1.00) for the moon; direct term min(1, cosine x 2.5); sky access from sky light 0 to 15 (linear); the direct strength is multiplied by 1 - the rain level.
> - Tests: `client/tests/test_shadow.cob` (matrix, snapping, sun direction, section and entity draws, parameter block) and `client/tests/acc_cc0071_shadows.cob` (real window and MoltenVK; a pillar on a platform seen from above). Measured by the acceptance test: shadowed ground / lit ground 0.61 in the morning (west of the pillar) and 0.61 in the afternoon (east of it) in vibrant with the first values, 1.00 in vanilla; at noon both sides 1.00; a closed room lit by a glowtube alone: the vibrant picture equals the vanilla picture byte for byte.
> - Pictures (vanilla left, vibrant right, half size): `/Users/stefanrusek/Code/gatefast-logs/lighting/vibrant/p3/{shelter-morning,shelter-noon,shelter-afternoon,shelter-night,step-morning,step-afternoon,terrain-morning,terrain-afternoon,glow-night}.png`; full size per mode in the folder of the same name.
> - Seen in the pictures: the shelter and the step cast shadows to the west in the morning and to the east in the afternoon; the cow's shadow is a thin streak at tick 11000; shadow edges are soft over about 3 texels; no shadow acne and no detached shadow were seen at the contact of the shelter wall with the ground (a full-size crop was looked at). Faces turned away from the sun are darker than in vanilla (they get the ambient part only: 0.64 against vanilla's side shade 0.6 to 0.8, with a blue tint). At night (tick 18000, moon overhead) the vibrant picture is close to vanilla's; the glowstone's light is the same in both.
> - Known limits: an entity outside the camera's view casts no shadow (the entity mesh holds only the figures in view); sections cast shadows from outside the view. Beyond 64 blocks from the eye nothing is shadowed (the direct light is applied unshadowed there). Translucent meshes (water, glass) cast no shadow. Clouds cast no shadow. The hand is shaded with the shadow at its view position. The UI is still drawn in the main pass: the final pass has no glint pipeline (the glint of item icons), so moving the UI there needs a shim change before a post effect (bloom) is added.
> - Only the operator can check: the look in a real window; shimmer of shadow edges while the camera moves or the sun moves (the unit test shows that the map moves in whole texels; no picture pair shows motion); the tone against the operator's idea of the mode.
> - Frame cost, measured 2026-11-29 with `CC_GPU_STATS=1` in light-shots runs at the camera 0.5,97.62,1.5,0,14 (debug build, one run each draws beta, vanilla and vibrant in turn; logs `gatefast-logs/lighting/vibrant/frame-{a,n}.log`): tick 6000, load averages 46.60 52.49 50.54: vanilla GPU 4.89 ms/frame, 1277 draws, 3174702 vertices, render-list phase 5.19 ms, record 0.31 ms; vibrant GPU 7.57 ms/frame, 2367 draws, 6508500 vertices, render-list phase 7.24 ms, record 0.43 ms. Tick 18000, load averages 89.75 70.06 58.65: vanilla GPU 8.05 ms/frame, 1341 draws, render-list phase 5.65 ms, record 0.35 ms; vibrant GPU 7.98 ms/frame, 2416 draws, render-list phase 8.44 ms, record 0.53 ms. 60.0 fps in every mode in both runs.
> - Other modes before and after (pictures of those runs against `gatefast-logs/lighting/multipass/shots/base0/sums.txt`): tick 6000 vanilla is byte-equal (315f11ad); tick 6000 beta has the sum of the baseline's `day-ent/beta.png` (ec87a84e), not of `day/beta.png`; at tick 18000 beta and vanilla both differ from the baseline (66b39b6d, 21069dc6). The runs were made at load averages 47 to 90 with fewer draws than the baseline run (1277 against 1412); the cause of the differences is not established.
> - Proof runs: `make gate-shim` passed 1930 failed 0, 0 uncovered lines; lint of client (936 files) and shim (66 files) 0 failed.

> [!NOTE]
> 2026-11-29, second stage on `006-lane-vibrant` (commits bf7d7f5b, b7ff1249): the HDR picture, tone mapping, bloom, the UI in the final pass.
> - What is built: the shim has `CC_PASS_HDR` (the main pass on an `R16G16B16A16_SFLOAT` target; fatal at start when the device cannot draw into, blend into and linearly sample it), `cc_vk_bloom` (four float targets, each half the one before: down with the threshold taken off, then up and added), `cc_vk_fullscreen(CC_SOURCE_HDR)` (the tone curve) and `CC_PIPE_GLINT` in the final pass (`shim-abi.md` section 9). In the vibrant mode the world and the first-person hand are drawn into the HDR target, then the bloom chain runs, then the final pass draws the tone-mapped picture and the UI over it. The hand stays in the HDR pass: it needs the depth target (its depth clear), takes the world's light and the tone curve, and is bloomed only where it exceeds the threshold. The beta and vanilla modes keep the main pass and name no pass.
> - Shading changes of the vibrant mode: the ambient part depends on the face normal (the sky's part on a face that looks up, the light from below on one that looks down, the mix between); a lit face whose own block light is above 13 of 15 is drawn brighter (the mesher gives a light source's faces its emission level as block light; no per-block table). A face next to a level 15 source can carry level 14 and is then brightened like a level 14 source.
> - Design values chosen for the first version (not from a document; all in `client/copy/CLVIBRANT.cpy`), changed or added in this stage: ambient part 0.70 x (0.80, 0.90, 1.00) (was 0.64 x (0.86, 0.93, 1.00)); light from below 0.55 x (1.00, 0.92, 0.80); direct part 0.85 x (1.00, 0.90, 0.70) for the sun and 0.85 x (0.80, 0.88, 1.00) for the moon (was 0.52); exposure 1; tone curve: a colour whose largest channel x is above the knee 0.75 is scaled so that x becomes 0.75 + 0.25 x (1 - exp(-(x - 0.75) / 0.25)) (the hue is kept); bloom threshold 0.9 per channel, at most 16 above it, strength 0.12 at full daylight and 0.60 with no daylight; emission from block light 13 of 15, gain 1, power 1; four bloom levels and four linear taps per step (in the shim). The other values of the first stage are unchanged.
> - Tests: `shim/tests/test_cc_vk_hdr.c` (real GPU: the glint draw in the final pass; the colour (2, 0.5, 0.25) of the HDR target is read back as F93E1F, with exposure 0.5 as D0341A; a pixel beside a quad of value 8 is brighter than 24 of 255 with the bloom chain and black without it; the UI pixel is the same with and without the chain; after a resize), `test_cc_vk_bloom_order.c` (fatal outside an HDR frame), `client/tests/test_shadow.cob` (the parameters), `client/tests/acc_cc0071_shadows.cob` (a lit glowtube in a closed hall at night: the wall beside it is at least 8 % brighter in vibrant than in vanilla, four blocks away within 6 %). Red runs: `p4/v2-red1.log` (the shim test against an export of bd192649: does not compile), `p4/v2-red2.log` (client, 6 failed). Green: `p4/v2-green6-shim.log` passed 34 failed 0, `p4/v2-green6.log` passed 97 failed 0; `make gate-shim` on bf7d7f5b: passed 1943 failed 0, 0 uncovered lines (`p4/v2-gate-shim1.log`).
> - Measured by the acceptance test before the last change of values (bloom strength 0.10, gain 1.5, the hall by day): the wall beside the glowtube 1.045 of vanilla's, four blocks away 1.000; sunlit ground at noon 1.236 of vanilla's; the pillar's shadow 0.447 of the lit ground. The ratios with the present values were not read (the test passes; its `compare.txt` was not rewritten).
> - Proof of the first stage (run that ended 19:14): `make cover-changed SINCE=origin/006-lane-multipass JOBS=3` passed 92296 failed 0, 0 uncovered changed lines; the six convergence programs passed 21 failed 1 (`acc_bugmesh_faces`, "joined 0", after a rerun; load averages 60 to 88).
> - The other modes against the base (an export of `006-lane-multipass` bd192649 and the head, alternating, twice each, no entities; `p4/ident/sums.txt`): tick 6000 vanilla is byte-equal in all four runs (315f11ad); tick 6000 beta has ec87a84e in three runs and 21f42c6f in one head run (105 pixels in the box 257,84 to 289,93 of 1708 x 960, largest difference 4 of 255; both sums also occur in the base's own baseline pictures). Tick 18000: the two base runs differ from each other in 459 (vanilla) and 420 (beta) pixels inside the box 215,56 to 298,97 (largest difference 32); the two head runs are byte-equal to each other; head against base run 1: 1 pixel differs by 1 of 255 in vanilla, 11 pixels by 1 of 255 in beta. What moves inside the box of the base runs and why those single pixels differ is not established.
> - Pictures (vanilla left, vibrant right): `/Users/stefanrusek/Code/gatefast-logs/lighting/vibrant/p4/b/{shelter-morning,shelter-noon,shelter-afternoon,shelter-sunset,shelter-night,lit-dusk,lit-night,lit-noon,terrain-afternoon}.png`. Looked at: shelter-noon (sunlit stone is brighter than vanilla's and cream-coloured, the shelter's shade is blue-grey, the sky is slightly darker than vanilla's, the stone's texture has less contrast in the sun); lit-night (glowstone, sea lantern and lava are brighter and have a soft halo, the lava is redder than vanilla's, the two torches show almost no glow); shelter-sunset at tick 12500 (close to vanilla's picture: no warm light and no long shadows). The other six were made and not looked at.
> - Not done: shadows of entities outside the view; shadows beyond 64 blocks; the sun and moon discs do not bloom (their colour does not exceed the threshold); no picture with trees; the shimmer check (a picture pair with the camera moved shifts every edge by parallax, so it cannot separate the shadow's movement; the unit test shows whole-texel snapping); volumetric light and water reflections (FR-002).
> - Only the operator can check: the look and the motion in a real window (shimmer, bloom flicker while moving), the UI over the bloomed picture in play, the tone against the operator's idea of the mode.

