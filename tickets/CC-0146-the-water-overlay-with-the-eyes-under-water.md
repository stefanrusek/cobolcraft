---
spile: ticket
id: CC-0146
type: feature
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0145, CC-0025]
  supersedes: []
implementation:
  branch: 018-lane-underwater
  pr:
---

# CC-0146: The water overlay with the eyes under water

## Summary
With the local player's eyes in water, in first person and not as a spectator, a full-screen quad of
`textures/misc/underwater.png` is laid over the finished world and hand, before the GUI
(docs/protocol/57-client-closures-1-rendering-and-animation.md sections 1.5 and 1.6a), in the beta, vanilla and vibrant
lighting modes.

## User Stories

### As a Player, I want the water overlay over my view when my eyes are under water, so that the view under water looks as in the reference client

- Given my eyes are in water in first person and I am not a spectator, When the frame is drawn, Then one quad (x, y from -1
  to 1 at z = -0.5 of the hand pass) of `textures/misc/underwater.png` is drawn with alpha 25 / 255 and
  red = green = blue = floor(b0 x 255) / 255, b0 the brightness of 57-1 section 1.6a for the raw brightness of the eye's cell
  and the dimension type's `ambient_light`.
- Given my yaw and pitch, When the frame is drawn, Then the texture repeats 4 times across the quad and is scrolled by
  u = -yaw / 64, v = pitch / 64 (57-1 section 1.7 examples 5 and 6).
- Given the camera is in third person, or I am a spectator, or I sleep, or my eyes are out of water, When the frame is
  drawn, Then no water overlay is drawn.
- Given the pack stack has no `textures/misc/underwater.png`, When the frame is drawn, Then no water overlay is drawn.

## Functional Requirements
- FR-001: `WATER-OVERLAY-MESH` (`client/src/water-overlay.cob`) builds the quad of 57-1 section 1.6a; `RENDER-LIST-BUILD`
  lists it in the hand pass with the UI pipeline (texel x colour, alpha blended, no depth test, no fog).
- FR-002: `WATER-OVERLAY-TEXTURE-BUILD` loads the image from the pack stack into its own texture, id 7 (`CC_TEX_SCREEN`,
  shim-abi section 9: repeat wrapping, nearest, no mip chain).
- FR-003: the dimension type's `ambient_light` (04 section dimension_type; 12 section 3.1) is read by `REGISTRY-READ`
  (`RG-DIM-AMBIENT`; the vanilla entries sent without data: overworld 0, nether 0.1, end 0.25) and kept for the dimension
  (`PL-AMBIENT`).
- FR-004: `client/tests/acc_cc0146_water_overlay.cob` (the real client, the eye put under water by play, the three lighting
  modes) and `client/tests/test_water_overlay.cob`.

## Notes
- Order against the fire overlay (57-1 section 1.5: water, then fire): the beta and the vanilla mode list the water overlay
  before the flames. The vibrant mode draws the water overlay as the first draw of its final pass, over the tone-mapped
  picture, so there it is drawn after the flames.
- The raw brightness of the eye's cell is `LEVEL-RAW-BRIGHTNESS` (32 section 1.2; 33 sections 3.5 and 3.6), which includes
  the rain and thunder layers of 33 section 3.6. 57-1 Open question 13 states that the effect of the weather layers on the
  sky darkening was not traced for the overlay; no value was added for it here.
- 57-1 Open question 12 (`CameraRenderState.isFirstPerson` not traced): the client tests the camera option (`CL-CAMERA` 0).
- The hand pass projection of this client scales its 70 degrees by the fluid field-of-view effect while the eyes are in a
  fluid (`HAND-PROJECT`, 12 section 6.9); the quad is drawn with that projection and covers the screen.
- The overlay adds one draw record per frame while it is shown, and one upload record per frame while it is shown and on the
  first frame after (the freed mesh); both are listed after the section meshes (`CL-DRAW-RESERVE`, `CL-UPLOAD-RESERVE` are
  not changed here).
- The built-in pack has no `textures/misc/underwater.png`: with the built-in pack alone no overlay is drawn.

## Source
Recorded while investigating CC-0145 (play-test of the local merge bc36b61e, 2026-12-02).
