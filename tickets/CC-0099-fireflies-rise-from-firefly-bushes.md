---
spile: ticket
id: CC-0099
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0089, CC-0100, CC-0101, CC-0102]
  supersedes: []
implementation:
  branch: 012-lane-particles
  pr:
---

# CC-0099: Fireflies rise from firefly bushes

## Summary
A firefly bush in the dark gives off fireflies: small lights that fade in, hover with a drift that changes now and then, and fade out again, in every lighting mode.

## User Stories

### As a Player, I want to see fireflies around a firefly bush in the dark
- Given a firefly bush near me at night, when client ticks pass, then fireflies appear within 5 blocks beside the bush and up to 5 blocks above it.
- Given a firefly bush under the open sky at noon in clear weather, when client ticks pass, then no firefly appears.
- Given a firefly bush whose raw brightness is 13 or less by day (shade, rain), when client ticks pass, then fireflies appear.
- Given a firefly bush with block light 14 or more at night, when client ticks pass, then no firefly appears.

### As a Player, I want a firefly to glow and hover
- Given a firefly, when it ticks, then its alpha rises over the first half of its life, stays full, and falls over the last 30 percent.
- Given a firefly, when it is drawn, then it has its own light, whatever the light of the place.
- Given a firefly whose block is not air, when it ticks, then it is removed.
- Given any of the three lighting modes, when a firefly is drawn, then it is drawn as in the others.

## Functional Requirements
- FR-001 (operator, 2026-12-01): "we need a few particals implemented (fire flies, attacks, crticial attacks and explosions (creepers, tnt and end crystals))".
- FR-002: the block step of a firefly bush in the client's animate tick: when the raw brightness of its position is 13 or less and a draw is 0.7 or less, one `firefly` at (x + rd x 10 - 5, y + rd x 5, z + rd x 10 - 5) with no velocity (`docs/protocol/42-particles-6-emitters-blocks.md` sections 1.2 and 3.4; `docs/protocol/29b-falling-growth-fire-4-growing-plants.md`).
- FR-003: the raw brightness is the larger of the block light and the sky light less the sky darkness, 15 outside the world border; the sky darkness is (int)(15 - sky_light_level) (`docs/protocol/32-light-engine.md` section 1.2; `docs/protocol/33-world-simulation.md` sections 3.5 and 3.6).
- FR-004: the firefly particle: lifetime 200 to 300 ticks, scale 1.5, alpha 0 at creation and fade(age / lifetime, 0.3, 0.5) after each tick, light (int)(255 x fade(progress, 0.1, 0.3)) as block light with no sky light, removed when the block at its position is not air, a new velocity with each part in [-0.05, 0.05) on a draw above 0.95 or at age 1 (`docs/protocol/42-particles-4-block-item-dust-ambient.md` section 12).
- FR-005: the behaviour is the same in every lighting mode.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Survey of 2026-12-01 (branch 012-lane-particles, e8f24e1b), read from the code: the library programs `P4-FIREFLY-ARGS`, `P4-FIREFLY-NEW`, `P4-FIREFLY-LIGHT`, `P4-FIREFLY-TICK` (`client/src/particles-42-4-d.cob`) and `P6-C-FIREFLY-BUSH` (`client/src/particles-42-6-c.cob`) exist and are not called by the live client; `PARTICLE-CLASS` (`client/src/particles-live.cob`) has no row for type 126; `ANIMATE-TICK` (`client/src/particles-leaves.cob`) runs the block step of leaves only.
