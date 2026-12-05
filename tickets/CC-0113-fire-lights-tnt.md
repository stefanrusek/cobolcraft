---
spile: ticket
id: CC-0113
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0102]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0113: Fire lights TNT

## Summary
A TNT block that fire burns away becomes a primed TNT.

## User Stories

### As a Player, I want fire to light TNT
- Given a TNT block beside a fire, when the fire burns the block, then the TNT is primed.

## Functional Requirements
- FR-001: a TNT block removed by fire is primed as the block rules of TNT describe.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Found while surveying CC-0102 (2026-12-01, branch 012-lane-particles, bee8b779). The header of `core/src/mob-21-8.cob` (line 9) lists the lighting of TNT by fire as open; flint and steel, a fire charge, redstone power, a dispenser and another explosion do light it (`TNT-IGNITE-BY`, `RL-TNT-HOOK`, `TNT-DISPENSE`, `TNT-WAS-EXPLODED`).
