---
spile: ticket
id: CC-0229
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-09
relations:
  depends_on: []
  relates_to: [CC-0226]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0229: Beds explode outside the overworld, and a broken bed is no longer a spawn point

## Summary

Using a bed where beds do not work (the End, the Nether) makes it explode and does not set the respawn point, as
docs/protocol/33 section 5.2 describes. A respawn whose bed is gone is unusable: the player is told
`block.minecraft.spawn.not_valid` ("You have no home bed or charged respawn anchor, or it was obstructed") and goes to
the world spawn (33 respawn flow, 17 section 4.10). Today a bed in the End sets the spawn point and does not explode,
and the spawn point stays at a bed after the bed is broken.

## User Stories

### As a Player, I want a bed in the End to explode

- Given I am in the End with a bed placed
- When I use the bed
- Then it explodes as the docs describe and my respawn point does not change

### As a Player, I want a broken bed to stop being my spawn

- Given my respawn point is set by a bed
- When the bed is broken and I die
- Then I am told I have no home bed and I respawn at the world spawn

## Functional Requirements

- FR-001: Bed use follows 33 section 5.2 in order, including the explosion where beds do not work.
- FR-002: The bed explosion is a real explosion (blocks, entities, end crystals per CC-0226).
- FR-003: Respawn checks the bed per 17 section 4.10 and falls back to the world spawn with the message.
- FR-004: Acceptance tests for both stories fail on the code before the fix.

## Notes

> [!NOTE]
> Operator, on the 041-integration build (eb7c2476), 2026-12-09: beds "don't explode in the end and set your spawn
> point instead, and the spawn point remains set even after the bed has been broken". CC-0226 already records that bed
> and respawn anchor explosions do not exist in the core.
