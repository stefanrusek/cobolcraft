---
spile: ticket
id: CC-0100
type: feature
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0089, CC-0099, CC-0101, CC-0102]
  supersedes: []
implementation:
  branch: 012-lane-particles
  pr:
---

# CC-0100: Attacks show their particles

## Summary
When a player's melee hit damages a living target the player sees the hit: dark hearts fly from the target when it lost more than 2 health, and a sweep attack with a sword shows the sweep arc in front of the attacker, in every lighting mode.

## User Stories

### As a Player, I want to see my hit land
- Given a mob in front of me and a sword in my hand, when my charged hit takes more than 2 health from it, then damage indicator particles appear at half its height.
- Given I stand on the ground with a charged sword, when my hit sweeps, then one sweep attack particle appears one block in front of me at half my height.
- Given a hit that takes 2 health or less, when it lands, then no damage indicator appears.
- Given a hit that does not hurt the target, when it lands, then no particle appears.
- Given any of the three lighting modes, when the particles appear, then they are drawn as in the others.

## Functional Requirements
- FR-001 (operator, 2026-12-01): "we need a few particals implemented (fire flies, attacks, crticial attacks and explosions (creepers, tnt and end crystals))".
- FR-002: after a hit that hurt and when the lost health is above 2.0, the core sends `damage_indicator` with count (int)(lost x 0.5) at the target's x, y + half its height, z, spread 0.1, 0, 0.1, speed 0.2, no flags (`docs/protocol/17-tools-weapons-and-combat.md` section 4.2a (f); `docs/protocol/42-particles-7-emitters-entities-events-commands.md` section 1.4).
- FR-003: a sweep attack sends one `sweep_attack` emission with count 0 and speed 0, no flags, at (P.x + a, P.y + half P's height, P.z + b) with spread (a, 0, b), a = -sin(r), b = cos(r), r = yaw in degrees x 0.017453292 (17 section 4.2a (b)).
- FR-004: the client draws both from the Level Particles packet through the particle path it has (`docs/protocol/42-particles-2-effects-fire-smoke-magic.md`).
- FR-005: the behaviour is the same in every lighting mode.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Survey of 2026-12-01 (branch 012-lane-particles, 42d31d70), read from the code: the core sends `damage_indicator` (`PARTICLE-DAMAGE-INDICATOR` in `core/src/particles-send.cob`, called through `PARTICLE-HIT-PLAYER` and `PARTICLE-HIT-MOB`); `COMBAT-SWEEP` (`core/src/combat.cob`) hurts the victims and sends no `sweep_attack`; the client has `damage_indicator` and `sweep_attack` wired in `PARTICLE-CLASS` (`client/src/particles-live.cob`). The attack sounds of 17 section 4.2a are not part of this ticket.
>
> Built 2026-12-01 (branch 012-lane-particles): `ATTACK-SWEEP-PARTICLE` (`core/src/attack-fx.cob`), called by `COMBAT-ATTACK` after `COMBAT-SWEEP`. Tests: `core/tests/test_attack_fx.cob`, `client/tests/acc_cc0100_attack_particles.cob`. Three expected packet id runs of `core/tests/acc_us14_attack_wire.cob` gained the Level Particles packet (48) of the sweep. Differences from 17 section 4.2a: the damage indicator is sent inside the hurt, before the sweep particle (the section orders the sweep first); the attack sounds are not sent.
>
> Proof 2026-12-02: `make cover-changed SINCE=bee8b779 JOBS=3`: passed 133773 failed 0; coverage 1004 objects, 0 uncovered changed lines.
