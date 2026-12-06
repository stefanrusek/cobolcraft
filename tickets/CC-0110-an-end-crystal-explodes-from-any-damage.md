---
spile: ticket
id: CC-0110
type: bug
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

# CC-0110: An end crystal explodes from any damage

## Summary
An end crystal explodes when anything damages it: another explosion, an arrow or another projectile, as well as a player's hit.

## User Stories

### As a Player, I want an end crystal to explode when it is damaged
- Given an end crystal within the blast of an explosion, when the explosion happens, then the crystal explodes.
- Given an end crystal, when an arrow hits it, then the crystal explodes.

## Functional Requirements
- FR-001: every damage an end crystal takes, other than from the dragon and while it is not invulnerable, makes it explode as a player's hit does.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Found while surveying CC-0102 (2026-12-01, branch 012-lane-particles, bee8b779). The only caller of `CRYSTAL-HURT` (`core/src/crystal-44.cob`) is `DECOR-ATTACK` (`core/src/decor-44c.cob` line 266), reached from a player's Attack packet through `HEALTH-ATTACK` (`core/src/health.cob`). `EXPLODE-RUN` (`core/src/explode.cob`) and the projectile hits do not call it. The header of `core/src/crystal-44.cob` lists the attacker attribution of the explosion as not done.
