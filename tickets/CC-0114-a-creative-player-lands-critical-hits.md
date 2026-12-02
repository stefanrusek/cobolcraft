---
spile: ticket
id: CC-0114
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

# CC-0114: A creative player lands critical hits

## Summary
A player in creative mode who is falling and not flying lands a critical hit like a survival player.

## User Stories

### As a Player, I want my falling hit to be critical in creative mode
- Given I am in creative mode, not flying, and falling after a jump, when my charged hit lands on a mob, then it is a critical hit: the damage is 1.5 times the base and the critical hit particles appear.

## Functional Requirements
- FR-001: the critical hit condition is that of `docs/protocol/17-tools-weapons-and-combat.md` section 4.2 (fall distance above 0, not on the ground, not climbing, not in water, no Blindness, not a passenger, not sprinting, a living target); the game mode is not part of it.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Found while building CC-0101 (2026-12-01, branch 012-lane-particles). `core/src/movement.cob` sets `PL-FALL-START` to the player's y on every move while `PL-MODE` is 1 (creative), and `COMBAT-ATTACK` (`core/src/combat.cob`) takes a fall only when `PL-FALL-START` is above `PL-Y`. Observed in `client/tests/acc_cc0100_attack_particles.cob` before the player was put in survival: a creative player's hit while falling after a jump took 6 health from a cow with an iron sword (not 9) and sent no Animate packet.
