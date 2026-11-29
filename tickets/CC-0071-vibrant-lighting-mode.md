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
