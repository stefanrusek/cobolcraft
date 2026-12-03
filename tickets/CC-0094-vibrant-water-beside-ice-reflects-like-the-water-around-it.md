---
spile: ticket
id: CC-0094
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

# CC-0094: Vibrant water beside ice, glass, leaves and open edges reflects like the water around it

## Summary
In the vibrant lighting mode a water cell beside ice, glass, leaves or an open edge shows the same reflection as the level water around it, without a visible patch.

## User Stories

### As a Player, I want the water beside ice to reflect like the rest of the lake
- Given the vibrant lighting mode and a still water surface that borders ice, glass, leaves or an open edge
- When the player looks across the water
- Then the cells at the border show the same reflection as the cells beside them
- And no patch with a different reflection is visible at the border

## Functional Requirements
- FR-001: a reflecting water face at the level of the mirror's plane whose top is sloped takes a reflection that matches the level faces beside it.
- FR-002: a picture test over still water beside ice compares the border cells with the cells beside them.

## Notes
> [!NOTE]
> Current behaviour, 006-lane-vibrant 0db4d521 (2026-12-01): water cells beside ice, glass, leaves or open edges have sloped tops. A reflecting face takes the planar mirror's colour only when it looks up and lies within 0.02 blocks of the plane (`shim/shaders/world_hdr.frag`); the sloped tops fail this level test and take the screen-space reflection (the ray through the scene copy), which differs from the mirror's picture beside it. Evidence: `/Users/stefanrusek/Code/gatefast-logs/lighting/vibrant/p15/after/ice-6000/vibrant.png`, x 834 to 843, y 434 to 467. See the thirteenth-stage note of CC-0071.
