---
spile: ticket
id: CC-0186
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0157]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0186: The dragon's death rays are blended additively

## Summary
The rays of the ender dragon's death add their light to what is behind them, as the documents give the pipeline of the rays.

## User Stories

### As a Player, I want the death rays to glow
- Given the dragon is dying
- When I look at its rays
- Then each ray brightens what is behind it, strongest at the dragon and fading to nothing at the ray's end

## Functional Requirements
- FR-001: the rays are drawn with the pipeline of docs/protocol/34-entity-models-7-nether-end-bosses.md section 8.6 (`RenderTypes.dragonRays()`): position and colour only, depth tested and written, blend (source alpha, one).
- FR-002: every fragment of a ray is blended, also those whose alpha is below 0.1.

## Notes
> [!NOTE]
> Recorded on 2026-12-04 from the work on CC-0157 (branch 025-lane-dragon): the rays are in the mesh of the coloured beams (RL-EB) and are drawn with the translucent pipeline (source alpha, one minus source alpha), whose fragment shader discards fragments of alpha below 0.1. The shim has no pipeline with the blend (source alpha, one).
