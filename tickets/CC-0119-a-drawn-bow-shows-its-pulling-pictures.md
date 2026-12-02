---
spile: ticket
id: CC-0119
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0117]
  supersedes: []
implementation:
  branch: 
  pr:
---

# CC-0119: A drawn bow shows its pulling pictures

## Summary
A bow that is being drawn, in the hand of a mob, of another player or of the local player, is drawn with the pulling model of the ticks it has been used for.

## User Stories

### As a Player, I want to see how far a bow is drawn
- Given an entity that uses a bow
- When the bow is drawn
- Then it shows `bow_pulling_0` for 0 to 12 ticks used, `bow_pulling_1` for 13 to 17 and `bow_pulling_2` from 18 on

## Functional Requirements
- FR-001: the client resolves the bow's item definition (docs/protocol/58-in-use-item-models-and-arm-poses.md section 4: `using_item`, then the range dispatch on `use_duration` with the thresholds 0.65 and 0.9 at scale 0.05) to one of the four models from the viewer's count of ticks used (58 sections 2.3 and 3.3).
- FR-002: the count of a remote entity starts when the living flags say it uses an item (58 section 2.3); the client keeps a count for the bow as it does for the goat horn.

## Notes
> [!NOTE]
> Deferred from CC-0117 on 2026-12-02. The client gives an item an in-use model only when its definition is a `using_item` condition with a plain `on_true` model (client/src/item-in-use.cob: the goat horn); the bow's `on_true` is a range dispatch, so a used bow is drawn as `item/bow`. The client keeps no use count for a bow (client/src/entity-use.cob counts for the goat horn only).
