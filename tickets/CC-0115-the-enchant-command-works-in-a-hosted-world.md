---
spile: ticket
id: CC-0115
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0101]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0115: The enchant command works in a hosted world

## Summary
In a world hosted by the client, the enchant command enchants the held item up to the enchantment's maximum level.

## User Stories

### As a Player, I want to enchant my held sword with the enchant command
- Given I hold an iron sword in a hosted world of the standard content set, when the console runs `enchant Alice minecraft:sharpness 5`, then the sword holds Sharpness V and my hits show the enchanted hit particles.

## Functional Requirements
- FR-001: the enchant command reads the maximum level of the enchantment from the enchantment registry of the open world (5 for `minecraft:sharpness`).

## Open Questions
- None open.

## Notes
> [!NOTE]
> Found while building CC-0101 (2026-12-01, branch 012-lane-particles). In a superflat world hosted by the client with the generated standard set (`CC_GENERATED_DIR`), `CORE-CONSOLE` with `enchant Alice minecraft:sharpness 5` while Alice held an iron_sword answered "5 is higher than the maximum level of 0 supported by that enchantment", and the next hit took 6 health from a cow. The core test `core/tests/test_cmd_enchant.cob` passes with the registry rows of `core/tests/fixtures/wire-registry`. The cause was not looked for. Because of this the magic critical hit of CC-0101 has no acceptance test through a hosted world and no picture.
