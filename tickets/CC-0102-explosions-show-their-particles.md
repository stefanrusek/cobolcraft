---
spile: ticket
id: CC-0102
type: feature
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0089, CC-0099, CC-0100, CC-0101]
  supersedes: []
implementation:
  branch: 012-lane-particles
  pr:
---

# CC-0102: Explosions show their particles

## Summary
When a creeper, a primed TNT or an end crystal explodes, the player sees the explosion: the large puffs of a big explosion or the single puff of a small one at its centre, and the poof and smoke that fly out of the place of the destroyed blocks, in every lighting mode.

## User Stories

### As a Player, I want to see an explosion
- Given a creeper beside me in survival, when its fuse ends, then explosion puffs appear where it stood.
- Given a TNT block that was lit, when its fuse ends, then explosion puffs appear where it was.
- Given an end crystal, when I hit it, then explosion puffs appear where it was.
- Given an explosion that destroys blocks, when it happens, then poof and smoke appear around its centre in the next moment.
- Given an explosion that keeps the blocks or has a radius below 2, when it happens, then one puff appears at its centre.
- Given the Particles option is Decreased or Minimal, when an explosion happens, then the puffs of the explosion appear and the poof and smoke of the blocks do not.
- Given any of the three lighting modes, when an explosion happens, then the puffs are drawn at full brightness.

## Functional Requirements
- FR-001 (operator, 2026-12-01): "we need a few particals implemented (fire flies, attacks, crticial attacks and explosions (creepers, tnt and end crystals))".
- FR-002: the Explode packet of the core carries `explosion` when the radius is below 2 or the explosion keeps the blocks, else `explosion_emitter`, and the default block particle list: `poof` with scaling 0.5, speed 1.0, weight 1 and `smoke` with scaling 1.0, speed 1.0, weight 1 (`docs/protocol/42-particles-7-emitters-entities-events-commands.md` sections 3.1 and 3.3; wire form `docs/protocol/05a-play-clientbound-00-71.md` 0x24 with `WeightedExplosionParticle`).
- FR-003: on an Explode packet the client adds the packet's particle once at the centre with velocity (1, 0, 0) through the normal particle entry, and records centre, radius, block count and the weighted list unless the list is empty (`42-particles-7` section 3.2 steps 2 and 3; `42-particles-1-shared-model-engine.md` section 7.1).
- FR-004: `explosion_emitter` is the seed particle of `docs/protocol/42-particles-2-effects-fire-smoke-magic.md` section 3.12: not drawn, lifetime 8, six `explosion` particles per tick at (d1 - d2) x 4 per axis with scale age / 8, 48 in all. `explosion` is the particle of the same section (lifetime 6 to 9, quad size 2 x (1 - scale / 2), 16 sprites by age, full bright).
- FR-005: once per client tick the recorded explosions make min(W, 512) block particles, W the sum of their block counts, each from an explosion picked in proportion to its block count: a direction, a distance cbrt(r) x radius, nothing when the block at the point is not air, the speed factor (0.5 / (d / R + 0.1)) x r x r' + 0.3, one entry of the weighted list, position centre + (point - centre) x scaling, velocity direction x factor x speed, through the normal particle entry; then the records are cleared. When the Particles option is not All the records are cleared without particles (`42-particles-7` section 3.2).
- FR-006: the behaviour is the same in every lighting mode.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Built 2026-12-01 (branch 012-lane-particles, 42d31d70). Core: `EXPLODE-BUILD` (`core/src/explode.cob`) sends `explosion` (30) when the radius is below 2 or the blocks are kept, else `explosion_emitter` (29), with the list poof (scaling 0.5, speed 1.0, weight 1) and smoke (scaling 1.0, speed 1.0, weight 1); a wind charge burst sends `gust_emitter_small` below radius 2, else `gust_emitter_large`, and an empty list. Client: `EXPLODE-PARTICLES-READ`, `PARTICLE-ADD`, `EXPLOSION-TICK` (`client/src/particles-explode.cob`), the tracker's record `PX-STORE` (`client/copy/CLPSTORE.cpy`: 64 explosions between two ticks, the first 8 entries of a list); the seed is class 9 in the engine's NO_RENDER group. `CC_ATTACK_AT_FRAME` (`STARTUP-ATTACK`, `client/src/screenshot.cob`) gives a screenshot run one attack click. Tests: `core/tests/test_explode_particles.cob`, `client/tests/acc_cc0102_explosion_particles.cob`, `client/tests/test_explosion_tracker.cob`, `client/tests/test_startup_attack.cob`, `client/tests/test_args.cob`.
>
> Not done: the explosion sound of the packet is read and not played; the options of a list entry's particle are read and not kept; the gust emitter particles of a wind charge burst have no class in `PARTICLE-CLASS` and are not drawn. Findings: CC-0110, CC-0111, CC-0112, CC-0113.
>
> Proof 2026-12-02: `make cover-changed SINCE=bee8b779 JOBS=3`: passed 133773 failed 0; coverage 1004 objects, 0 uncovered changed lines.
