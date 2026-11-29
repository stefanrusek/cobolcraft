---
spile: ticket
id: CC-0070
type: feature
status: implementing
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
