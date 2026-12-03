---
spile: ticket
id: CC-0146
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0145, CC-0025]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0146: The water overlay with the eyes under water

## Summary
docs/protocol/57-client-closures-1-rendering-and-animation.md sections 1.5 (order 2) and 1.6 describe the water overlay of
the first-person view: with the eyes in water, in first person and not as a spectator, a full-screen quad of
`textures/misc/underwater.png` is drawn in the hand pass, before the fire overlay. The client draws the fire overlay
(`client/src/fire-overlay.cob`); it does not draw the water overlay.

## User Stories

### As a Player, I want the water overlay over my view when my eyes are under water, so that the view under water looks as in the reference client

- Given my eyes are in water in first person and I am not a spectator, When the frame is drawn, Then a full-screen quad
  (x, y from -1 to 1 at z = -0.5 of the hand pass) of `textures/misc/underwater.png` is drawn with alpha 0.1 and
  r = g = b = the light-map brightness of the light at the eye's block, the texture repeated 4 times in each direction and
  scrolled by u = -yaw / 64, v = pitch / 64.
- Given I am also on fire, When the frame is drawn, Then the fire overlay is drawn over the water overlay.
- Given the camera is in third person or I am a spectator, When the frame is drawn, Then no water overlay is drawn.

## Functional Requirements
- FR-001: the overlay of 57-1 section 1.6 in the hand pass, in the beta, vanilla and vibrant lighting modes.
- FR-002: the texture comes from the pack stack (`assets/minecraft/textures/misc/underwater.png`).
- FR-003: an acceptance test through the real client with the eye put under water by play.

## Notes
- 57-1 section 1.6 states that the conversion of the four colour floats to an int (`ARGB.colorFromFloat`) was not read.

## Source
Recorded while investigating CC-0145 (play-test of the local merge bc36b61e, 2026-12-02).
