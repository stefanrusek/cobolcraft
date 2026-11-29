---
spile: ticket
id: CC-0070
type: feature
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: [CC-0066]
  relates_to: [CC-0033]
  supersedes: []
implementation:
  branch: 006-lane-multipass
  pr:
---

# CC-0070: Renderer with several passes

## Summary
The renderer can draw into offscreen targets and run more than one pass per frame, so that a shadow pass and post-processing can be built on it. This ticket changes nothing a Player sees.

## User Stories

### As a Contributor, I want to render a frame in several passes
- Given a frame, when the client asks for it, then it can draw the world's meshes into a depth-only target from another view before the main pass.
- Given the main pass drew into an offscreen colour target, when the frame ends, then a fullscreen pass copies or processes it into the window.
- Given a world shader, when it runs, then it can sample more textures than the atlas and read parameters from a uniform buffer.

### As a Player, I want the game to look as before
- Given the beta or vanilla mode, when the several-pass renderer draws, then the screenshots of CC-0066 are unchanged.
- Given I take a screenshot, when it is saved, then it shows the final picture.

## Functional Requirements
- FR-001: offscreen colour and depth targets that can be sampled, one set per frame in flight.
- FR-002: shim ABI entry points to begin and end a pass and to draw mesh slots with another matrix; `contracts/shim-abi.md` describes them.
- FR-003: a depth-only pipeline and a fullscreen pipeline; pipelines exist per pass.
- FR-004: uniform buffers and further descriptor bindings for the world shaders.
- FR-005: a normal in the terrain and entity vertex.
- FR-006: the screenshot reads the final target.
- FR-007: no visible change: the comparison screenshots of CC-0066 are equal before and after.

## Notes
> [!NOTE]
> Current state (survey of 2026-11-28). One render pass with one subpass: swapchain colour and a D32 depth image shared by the frames in flight, depth not stored, no MSAA (`shim/src/cc_vk.c:352-406`, 386). `cc_vk_frame_begin` (1074) begins the pass, `record_submit` (1180) ends it; the ABI has no pass concept. Seven fixed pipelines on the one render pass and one vertex layout (`create_pipelines` 655-673, `contract/include/ccshim.h:57-63`); `cc_vk_draw` (1128) rejects other ids. One combined image sampler (511-523), push constants full at 128 bytes, no uniform buffers. The swapchain takes the surface's first format (354). `capture_frame` (1234) copies the swapchain image. CC-0033 asks for a depth-only pipeline; it is not built.

> [!NOTE]
> Implementation (2026-11-29, branch `006-lane-multipass`). Logs: `/Users/stefanrusek/Code/gatefast-logs/lighting/multipass/`.
> - FR-001: each frame in flight has a colour target (the surface's format) and a `D32_SFLOAT` depth target of the window's extent and a `D32_SFLOAT` shadow target of 2048 x 2048; all are stored and can be sampled once their pass has ended. `cc_vk_init` is fatal when the device cannot sample either format. The two shadow targets are allocated whether or not a shadow pass is drawn.
> - FR-002: `cc_vk_pass_begin`, `cc_vk_pass_end`, `cc_vk_fullscreen` (`contracts/shim-abi.md` section 9, `CCSHIM.cpy`). Passes: shadow, main, final, in that order. The shadow pass draws the mesh slots with `cc_vk_draw` and the matrix of its own view. A frame that names no pass is drawn into the main pass and copied to the window by `cc_vk_frame_end`; `client/src/submit.cob` is unchanged.
> - FR-003: pipelines exist per pass: `CC_PIPE_DEPTH` (shadow pass), the seven earlier pipelines (main pass), `CC_PIPE_UI` and the fullscreen pipeline (final pass).
> - FR-004: the world shaders' set 1 holds the light map, the parameter block (a uniform buffer, since CC-0066) and now the frame's shadow target (binding 2). Float 1 of the parameter block chooses a diagnostic view that shows the face normal or the shadow target.
> - FR-005: the vertex record is unchanged (44 bytes, no mesher change). The world fragment shader computes the face normal in view space from the screen-space derivatives of the view position. No normal is stored per vertex; a normal that differs from the face's geometric normal cannot be expressed this way. Mesher cost, same code as before: `test_perf_mesh` in the debug build, one run at load average 55 (`m1-perf.log`): terrain section 7480 microseconds per mesh in vanilla mode and 4739 in beta mode.
> - FR-006: the screenshot copies the swapchain image after the final pass (`test_cc_vk_passes`: it holds a user-interface draw made in the final pass over the main colour target).
> - FR-007: comparison pictures at 1708 x 960 before (ce6c2a1f) and after, scene of the vanilla lane (`--camera 0.5,97.62,1.5,0,14`, saved world of `perfround/ka-server-saves`), beta, vanilla and vibrant, day (6000) and night (18000), without and with `--light-shots-entities`: 11 of 12 files are byte-equal (`shots/base0/sums.txt`, `shots/after1/sums.txt`). The twelfth, day with entities in beta, differs; so do two base-revision runs from each other with entities (vanilla: 315f11ad in `base0`, 641fefcd in `ent-base`), and inside `base0` that picture differs from the one without entities in 105 pixels of a 33 x 10 box. The six pictures without entities are byte-equal.
> - Found on the way: on MoltenVK a draw after `cc_vk_clear_depth` that used the texture of the draw before the clear without binding it again was not drawn; `cc_vk_clear_depth` now makes the next draw bind its pipeline and texture again.
> - Frame, `CC_GPU_STATS=1`, the day run of the pictures, window 1708 x 960, FIFO present, other processes running on the machine; medians of the last third of the one-second lines, runs alternated base, new, base, new: frames per second 60.0, 59.9, 59.9, 58.9; GPU ms per frame 3.83, 4.44, 3.48, 4.81; CPU ms per frame in `record` 0.34, 0.33, 0.33, 0.47 and in `submit` 2.27, 1.60, 3.09, 1.27; draws per frame 1366, 1334, 1340, 1689 (the scene's draw count differs between runs). `tests/convergence/acc_perfframe_bench.cob` does not include the window submit and so does not see this change.
> - Proof: `make gate-contract` exit 0; lint of client, shim and tools exit 0; client suite passed 92250 failed 0 (`m1-client-suite.log`, with the real-input files); the six convergence programs of the vanilla lane passed 22 failed 0, no RERUN (`m1-convergence.log`). `make cover-changed SINCE=origin/006-lighting` selects the shim only (no client source changed): passed 1930 failed 0, "coverage: 14 objects, 0 uncovered changed lines" (`m1-cover.log`); `make gate-shim` again on the final tree passed 1930 failed 0, 0 uncovered lines (`m1-gate-shim2.log`).
> - Not verifiable headless, left to the operator: presentation to a real window as a Player sees it (the checks above read the swapchain image back). Not measured: GPU time at other window sizes, memory use.

