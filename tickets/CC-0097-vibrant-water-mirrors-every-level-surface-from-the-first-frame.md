---
spile: ticket
id: CC-0097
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

# CC-0097: Vibrant water shows the mirrored world on every level water surface in view, from the first frame

## Summary
In the vibrant lighting mode every level water surface the player can see shows the mirrored world, whatever its height, and it does so from the first frame in which the water is in view.

## User Stories

### As a Player, I want every lake and pond in view to mirror the world
- Given the vibrant lighting mode and level water at two or more heights in view
- When the player looks at them
- Then each surface shows the mirrored world above it
- And water hidden behind terrain does not decide which surface is mirrored

### As a Player, I want the reflection to be there as soon as I see the water
- Given the vibrant lighting mode and no water in view
- When water comes into view
- Then the first frame that shows the water shows the mirrored world on it

## Functional Requirements
- FR-001: the choice of what the mirror pass serves counts only water the player can see.
- FR-002: level water at a height other than the first plane's shows the mirrored world as well.
- FR-003: the first vibrant frame with water in view has a mirror pass.

## Notes
> [!NOTE]
> Current behaviour, 006-lane-vibrant 0db4d521 (2026-12-01): the mirror pass mirrors the world at one level plane. The plane is voted per translucent section in view by a weight (quads x h / d ** 3; water above the eye has no vote; up to eight heights, a ninth can take the weakest's place); the vote has no occlusion test, so hidden water votes. Water at any other height than the chosen plane's keeps the screen-space reflection (the ray through the scene copy, `VB-WATER-REACH` 48). The plane comes from the votes of the vibrant frame before, so the first vibrant frame after water comes into view has no mirror pass and shows the screen-space reflection. Sources: the thirteenth-stage note of CC-0071, `/Users/stefanrusek/Code/cobolcraft/scratchpad/handoffs/vibrant-13.md`, pictures `/Users/stefanrusek/Code/gatefast-logs/lighting/vibrant/p15/sheet-planar.png`.
