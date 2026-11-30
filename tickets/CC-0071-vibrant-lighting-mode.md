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

