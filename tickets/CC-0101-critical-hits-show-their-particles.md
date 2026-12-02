---
spile: ticket
id: CC-0101
type: feature
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0114, CC-0115, CC-0089, CC-0099, CC-0100, CC-0102]
  supersedes: []
implementation:
  branch: 012-lane-particles
  pr:
---

# CC-0101: Critical hits show their particles

## Summary
When a player lands a critical hit, crit particles burst from the target over three ticks; a hit with a weapon whose enchantments add damage shows enchanted hit particles the same way, in every lighting mode.

## User Stories

### As a Player, I want to see a critical hit
- Given I am falling with a charged weapon, when my hit hurts a mob, then crit particles burst from the mob at once and in the next two ticks.
- Given a weapon whose enchantments add damage against the target, when my hit hurts it, then enchanted hit particles burst from it the same way.
- Given a critical hit with such a weapon, when it lands, then both kinds of particles appear.
- Given another player near me lands a critical hit, when I see that player, then I see the particles on the target.
- Given any of the three lighting modes, when the particles appear, then they are drawn as in the others.

## Functional Requirements
- FR-001 (operator, 2026-12-01): "we need a few particals implemented (fire flies, attacks, crticial attacks and explosions (creepers, tnt and end crystals))".
- FR-002: after a hit that hurt, the core sends Animate (0x02) with the target's entity id and action 1 when the hit was critical, then with action 2 when the scaled enchantment part E is above 0, each to the players who track the attacker and to the attacker (`docs/protocol/17-tools-weapons-and-combat.md` section 4.2a; `docs/protocol/05a-play-clientbound-00-71.md` 0x02).
- FR-003: on Animate action 1 the client makes a tracking emitter of `crit` on the entity, on action 2 one of `enchanted_hit`; an unknown entity id and any other action do nothing (17 section 4.2a; `docs/protocol/42-particles-7-emitters-entities-events-commands.md` row 6.45).
- FR-004: a tracking emitter has lifetime 3: at creation and at each of its next two ticks it makes 16 attempts, each a point (ex, ey, ez) of three draws 2 f - 1, skipped when its squared length is above 1, else one particle at (x + width x ex / 4, y + height x (0.5 + ey / 4), z + width x ez / 4) with velocity (ex, ey + 0.2, ez) through the normal particle entry (`docs/protocol/42-particles-1-shared-model-engine.md` sections 5.5 and 5.7).
- FR-005: the behaviour is the same in every lighting mode.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Survey of 2026-12-01 (branch 012-lane-particles, 42d31d70), read from the code: the core computes the critical hit (`COMBAT-ATTACK` in `core/src/combat.cob`) and sends no Animate packet; the client has no reader for packet 0x02 (`client/src/proto-packet.cob`); `crit` and `enchanted_hit` are wired in `PARTICLE-CLASS`; the tracking emitter exists as library programs (`PENG-EMITTER-NEW`, `PENG-EMITTER-TICK` in `client/src/particles-42-1.cob`). The server side of the two effects was added to the docs in 189228d4 (17 section 4.2a).
>
> Built 2026-12-01 (branch 012-lane-particles): `ATTACK-ANIMATE` (`core/src/attack-fx.cob`), called by `COMBAT-ATTACK`; `ANIMATE-READ`, `TRACK-EMITTER-NEW`, `TRACK-EMITTERS-TICK` (`client/src/particles-track.cob`), the emitters in `PT-STORE` (`client/copy/CLPSTORE.cpy`, 64 at most), ticked by `PARTICLES-TICK` before the add queue is drained. Tests: `core/tests/test_attack_fx.cob`, `client/tests/test_particles_track.cob`, `client/tests/acc_cc0100_attack_particles.cob`. A mob that lost no health and is still there gets no effect. The acceptance test puts the player in survival for the critical hit (CC-0114). The magic critical hit has no acceptance test through a hosted world (CC-0115): the core test holds the Animate with action 2 and the client test the `enchanted_hit` emitter. Animate action 0 (wake up) is not read.
>
> Proof 2026-12-02: `make cover-changed SINCE=bee8b779 JOBS=3`: passed 133773 failed 0; coverage 1004 objects, 0 uncovered changed lines.
