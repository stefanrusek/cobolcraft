---
spile: ticket
id: CC-0096
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0071]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0096: Vibrant shows no lit line on a wall where a shadow edge meets the wall's front edge

## Summary
In the vibrant lighting mode a wall face that lies in another wall's shadow is shadowed up to its front edge, also when the shadow's edge lies exactly on that front edge.

## User Stories

### As a Player, I want a shadowed wall to be shadowed over its whole face
- Given the vibrant lighting mode and a wall whose inner face lies in the shadow of an opposite wall, with the shadow's edge on the face's front edge
- When the player looks at the face
- Then the face is shadowed up to its front edge
- And no line of direct light is visible along that edge

## Functional Requirements
- FR-001: the shadow filter gives no lit share to a face's first texel when the shadow's edge coincides with the face's front edge.
- FR-002: `acc_cc0071_shadows` (or a test beside it) has a case with the shelter scene at tick 12500 that compares the brightness at the front edge with the face beside it.

## Notes
> [!NOTE]
> Current behaviour, 006-lane-vibrant 0db4d521 (2026-12-01): in the shelter scene at tick 12500 the east wall's inner face shows a line of direct light along its front edge, 2 to 4 pixels wide (brightness sums 215 against 155 beside it; `/Users/stefanrusek/Code/gatefast-logs/lighting/vibrant/p10/final/shelter-12500/vibrant.png`, crop `line-crop.png`). Cause verified by experiment in the tenth stage of CC-0071, not fixed: with the west wall one block longer towards the camera the line is gone (`p12/line/a-12500` against `p12/line/b-12500` in the same folder: at row 500 the columns 350 to 351 sum 215 in a and 162 in b). The line is there only while the west wall's shadow edge lies on the east wall's front edge; the 2 x 2 texel filter's lit half falls on the first texel of the face (one texel is 0.0625 block, 4 pixels there).
