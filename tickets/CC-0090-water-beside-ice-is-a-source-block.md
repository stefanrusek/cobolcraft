---
spile: ticket
id: CC-0090
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-30
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0090: Generated water beside ice sheets is a source block

## Summary
In a standard world the water cells next to a frozen-ocean ice sheet are flowing water (lower levels) where they should be source blocks, as vanilla generates them.

## User Stories

### As a Player, I want the water beside ice to be still, full source blocks
- Given a standard world generated with a frozen ocean
- When the player looks at the boundary between an ice sheet and open water
- Then the water cells there are source blocks at the same height as the open water further out

## Functional Requirements
- FR-001: worldgen places source blocks, not flowing levels, beside ice (read the rule from the docs; a clean-room round if the docs lack it).
- FR-002: a test over a generated frozen-ocean area checks the water states beside ice.

## Notes
> [!NOTE]
> Operator play-test, 2026-11-30, release build of 006-lane-vibrant bd57cb1c with leaves and optpage (contains 006-lighting 80229540), standard world: "2 bugs, one is worldgen that should have been fixed a long time ago, but seems not to have. The water next to ice sheets is always flowing instead of being a source. The other bug is that the ice surfaces are rendered wrong when next to flowing water." Evidence: /Users/stefanrusek/Code/gatefast-logs/lighting/playtest/rec-1452.mov and rec-1452-sheet1.png to sheet3.png. Reported by fabolcraft; block states were not checked, and no earlier ticket on this was found in tickets/ (searched 2026-11-30): confirm before fixing, and if an older ticket exists this is a regression with relates_to.
