---
spile: ticket
id: CC-0187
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

# CC-0187: The dying dragon dissolves

## Summary
While the ender dragon dies its body dissolves over the 200 ticks of the death, as the documents give the first pass of its renderer.

## User Stories

### As a Player, I want the dying dragon to dissolve
- Given the dragon is dying
- When its death time rises
- Then more and more of its body is not drawn, following the pattern of the dissolve mask, until nothing of it but the eyes is left at the end

## Functional Requirements
- FR-001: with a death time above 0 the model is drawn with the dissolve pass of docs/protocol/34-entity-models-7-nether-end-bosses.md section 8.5 pass 1: vertex alpha 1 - deathTime / 200, the mask `textures/entity/enderdragon/dragon_exploding.png` sampled at the same texture coordinates, a fragment discarded when the vertex alpha is below the mask's alpha, otherwise drawn opaque; no red overlay.
- FR-002: the eyes pass is drawn while dying as before.

## Notes
> [!NOTE]
> Recorded on 2026-12-04 from the work on CC-0157 (branch 025-lane-dragon): a dying dragon is drawn with the same pass as a living one until the server removes it.
