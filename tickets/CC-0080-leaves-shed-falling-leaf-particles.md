---
spile: ticket
id: CC-0080
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-30
relations:
  depends_on: []
  relates_to: [CC-0067, CC-0071]
  supersedes: []
implementation:
  branch: 006-lane-leaves
  pr:
---

# CC-0080: Leaves shed falling leaf particles

## Summary
Leaves blocks near the player shed leaf particles that fall, drift and spin, take the colour of the foliage they come from, are lit by the place they are in and vanish when they land or after their lifetime, in every lighting mode.

## User Stories

### As a Player, I want leaves to fall from trees
- Given I stand near trees whose leaves have a free cell below, when the game runs, then leaf particles appear under those leaves and fall.
- Given a falling leaf, when it reaches the ground or its lifetime ends, then it disappears.
- Given oak, birch, jungle, acacia, dark oak or mangrove leaves, when a leaf falls from them, then it has the colour the leaves block has at that place.
- Given a leaf falling in a dark place, when I look at it, then it is as dark as that place.
- Given leaves whose block below has a full top face, or spruce leaves, when the game runs, then no leaf falls from them.

### As a Pack creator, I want my leaf sprites used
- Given an active resource pack that defines the leaf particle sprites, when a leaf falls, then it shows a sprite of that pack.

## Functional Requirements
- FR-001 (operator, 2026-11-30), after seeing pictures of the vibrant lighting mode: "Everything looks good. However, falling leaf particles were added, and they add a lot of life to vibrant visuals."
- FR-002: the client samples block cells around the player once per client tick while the game is not paused, before the particle engine tick: 667 cells at radius 16 and 667 at radius 32, each coordinate the player's block coordinate plus the difference of two uniform integers below the radius (`docs/protocol/42-particles-6-emitters-blocks.md` sections 1.1 and 1.2).
- FR-003: a sampled leaves block that sheds leaves draws one uniform float; when the float is below the block's chance and the up face of the collision shape of the block below is not full, one leaf particle appears at (x + uniform, y - 0.05, z + uniform) with no velocity (`42-particles-4-block-item-dust-ambient.md` section 8.4; `42-particles-6-emitters-blocks.md` sections 2.1 and 3.4).
- FR-004: chance and particle per block: oak, birch, jungle, acacia, dark oak and mangrove leaves 0.01 `tinted_leaves`; cherry leaves 0.1 `cherry_leaves`; pale oak leaves 0.02 `pale_oak_leaves`; red, orange and yellow poplar leaves 0.01 with the poplar particle of their colour; azalea and flowering azalea leaves 0.01 `tinted_leaves` with the fixed colour 0xFF70922D; spruce leaves and every other leaves block shed nothing (`42-particles-4` section 8.4).
- FR-005: the particle is the falling particle of `42-particles-1-shared-model-engine.md` section 8.4 with the numbers of `42-particles-4` section 8.2 (gravity scale, wind, swirl or flow away, size scale, fall speed): lifetime 300 ticks, gravity, wind, spin, movement with block collision (`42-particles-1` section 4.4), removal on the ground, on a blocked horizontal velocity after the first tick, and at the end of the lifetime.
- FR-006: the sprite is one of the sprites the active resource pack defines for the particle type, picked uniformly (`42-particles-4` section 8.2; `42-particles-1` section 6); the quad is turned by the particle's roll (`42-particles-1` section 4.3).
- FR-007: a `tinted_leaves` particle is coloured with the red, green and blue of its colour option; for the tinted leaves blocks the option is the in-world colour of tint source 0 of the leaves block at its position, white without a tint source (`42-particles-4` sections 8.2 and 8.3; `43-tint-sources.md`).
- FR-008: the particle's light is the default particle light of `42-particles-1` section 4.3 through the path the other particles use in each lighting mode (CC-0067 FR-006, CC-0069).
- FR-009: the behaviour is the same in every lighting mode.

## Open Questions

## Notes
> [!NOTE]
> Survey (2026-11-30, branch 006-lane-leaves on origin/006-lighting 80229540). The docs describe the behaviour: the animate tick sampler (`42-particles-6` sections 1.1, 1.2), the leaves rules (`42-particles-6` section 3.4; `42-particles-4` sections 8.1 to 8.4; `29b-falling-growth-fire-3` section 5), the falling particle (`42-particles-1` section 8.4), movement and collision (`42-particles-1` section 4.4), quad, roll and light (`42-particles-1` section 4.3), the tint (`42-particles-4` section 8.3, `43-tint-sources.md`), the sprite counts (`42-particles-1` section 2: 12 for cherry, pale oak and tinted, 4 for each poplar). The client held the documented pieces as library programs that nothing called (`PFALL-NEW`, `PFALL-TICK` in `client/src/particles-42-1.cob`; `P4-LEAF-*` in `client/src/particles-42-4-c.cob`; `P6-C-FALLING-LEAVES` in `client/src/particles-42-6-c.cob`). The live client (`client/src/particles-live.cob`) had seven provider classes wired, none of them the leaves, no animate tick sampler, an empty collider list for every particle and no roll in `PARTICLES-MESH`.
