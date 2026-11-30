---
spile: ticket
id: CC-0089
type: feature
status: unverified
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

# CC-0089: Leaves shed falling leaf particles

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
- None open.

## Notes
> [!NOTE]
> Survey (2026-11-30, branch 006-lane-leaves on origin/006-lighting 80229540). The docs describe the behaviour: the animate tick sampler (`42-particles-6` sections 1.1, 1.2), the leaves rules (`42-particles-6` section 3.4; `42-particles-4` sections 8.1 to 8.4; `29b-falling-growth-fire-3` section 5), the falling particle (`42-particles-1` section 8.4), movement and collision (`42-particles-1` section 4.4), quad, roll and light (`42-particles-1` section 4.3), the tint (`42-particles-4` section 8.3, `43-tint-sources.md`), the sprite counts (`42-particles-1` section 2: 12 for cherry, pale oak and tinted, 4 for each poplar). The client held the documented pieces as library programs that nothing called (`PFALL-NEW`, `PFALL-TICK` in `client/src/particles-42-1.cob`; `P4-LEAF-*` in `client/src/particles-42-4-c.cob`; `P6-C-FALLING-LEAVES` in `client/src/particles-42-6-c.cob`). The live client (`client/src/particles-live.cob`) had seven provider classes wired, none of them the leaves, no animate tick sampler, an empty collider list for every particle and no roll in `PARTICLES-MESH`.

> [!NOTE]
> State of the implementation (2026-11-30, branch 006-lane-leaves). `client/src/particles-leaves.cob`: `ANIMATE-TICK` (the sampler of FR-002; called by `CL-STEP` in `client/src/loop.cob` before `PARTICLES-TICK` while the player is loaded and the game is not paused), `LEAVES-ANIMATE` (FR-003, FR-004, FR-007), `LEAF-BELOW-FULL`, `PARTICLE-COLLIDERS` (the block collision scan of `42-particles-1` section 4.4 against the replica), `PARTICLE-TINT-LAST`. `client/src/particles-live.cob`: provider class 8 for the particle types 41 to 46 (`PARTICLE-CLASS`, `PARTICLE-SPAWN`, `PARTICLES-TICK` with the record of `CLPCLX.cpy` kept in `PQ-EXTRA`), the roll in `PARTICLES-MESH`, the colour option of a `tinted_leaves` Level Particles packet in `PARTICLES-READ`. The sprites come through `PARTICLE-ATLAS-BUILD` from the particle definitions of the active pack stack. The light is the lit vertex of the particle's cell that `PARTICLES-MESH` gives every particle but the explosion and the sweep attack, in the three lighting modes.
> Not done, as facts: the dripping water of leaves in rain (`42-particles-6` section 3.4; its particle class is not wired in the live client); the other block, fluid, marker and ambient steps of the animate tick (`42-particles-6` section 1.2); the up face below counts as full when its face shape (`BSH-FACE`) is the one of the full cube; the collision scan does not ask the moving piston or the lid of a shulker box; the leaf particles are drawn in the one translucent particle draw like the other particles (the `OPAQUE` layer of `42-particles-4` section 2 is not a separate draw); the cell pick of the sampler draws from the C library's `arc4random_uniform`; the particle store holds 2048 particles (`CLPSTORE.cpy`).

> [!NOTE]
> Tests (2026-11-30). `client/tests/acc_cc0089_falling_leaves.cob`, 35 cases against the generated vanilla pack and the standard content set: observed in one run 207 oak leaves in 20000 block steps (bound 130 to 270 from the chance 0.01), 1130 cherry petals in 200 animate ticks under a plane of cherry leaves three above the player (bound 893 to 1217 from 667 x (13/256 + 29/1024) x 0.1 a tick), none over stone, over leaves or from spruce, leaves over a bottom slab, over water and over short grass; position y - 0.05 inside the block's column; the path and roll of a tinted leaf over 300 ticks equal to the values integrated from `42-particles-1` section 8.4 within 1e-9, alive after 300 ticks and removed by the next; landing on stone (after 22 ticks from 1.5 above), on a bottom slab and on a fence post, falling through water; colour 77AB2F for oak leaves in the plains climate (the value of `43-tint-sources.md` section 5), 80A755 for birch, 70922D for azalea, white for cherry; lit vertex 12400 for sky 3 and block 7 in the three modes; the quad's side twice the quad size and a roll of 90 degrees. First run of the first 29 cases before the code: compile failure (`l1-red1.log`); the six cases added after the code passed at once. `client/tests/test_light_shots_particles.cob` (red `l1-red2.log`, green `l1-green3.log`). `test_particles_live` and `test_particles_atlas` now expect 20 wired types.

> [!NOTE]
> Measurements (2026-11-30, debug build, CPU microseconds of the C library `clock()`, a temporary probe program not in the repository; logs `l1-probe-debug.log`, `l1-probe-release.log`, `l1-probe4.log` in `gatefast-logs/lighting/leaves/`). Scene: stone ground, 64 oak canopies of 5 x 5 x 3 (4800 leaves blocks) within 32 blocks of the player, 600 ticks measured after 600 ticks of run-in. Before the change: no animate tick; particle tick and particle mesh 0 to 1 per call with no particle alive. First version (load averages 4.11 3.61 5.47): 26 leaf particles alive on average (39 at most), animate tick 1978 per call, particle tick 623, particle mesh 106; the release build of that version 2125, 642 and 109 with 23 alive. Final version, two runs at load averages 29.81 and 30.61: 23 and 22 alive, animate tick 1572 and 1142, particle tick 851 and 536, particle mesh 144 and 93. The final version was not measured on an idle machine.

> [!NOTE]
> Pictures (2026-11-30, `gatefast-logs/lighting/leaves/`, made with `--light-shots <folder> --light-shots-time 6000 --light-shots-particles` in the saved world of `gatefast-logs/perfround/ka-server-saves`, three trees of 2 or 3 logs and 3 x 3 leaves set with `setblock`, the leaves 5 blocks above the player; the count is the line `light-shots: particles alive` of the run, logs `l1-shot-cherry.log`, `l1-shot-oak.log`). `cherry-beta-day.png` 16 petals alive, `cherry-vanilla-day.png` 18, `cherry-vibrant-day.png` 11: in the vanilla picture about a dozen pink petals are seen under and beside the three canopies. `oak-beta-day.png` 1 leaf alive, `oak-vanilla-day.png` 1, `oak-vibrant-day.png` 3: in the vibrant picture two dark green leaves are seen below the canopies; in the vanilla picture no leaf is clearly seen. The `--light-shots-particles` option is new: without it the pictures leave the particles out (CC-0066 FR-006).

> [!NOTE]
> Proof (2026-11-30, logs in `gatefast-logs/lighting/leaves/`). On 04624048, `make cover-changed SINCE=origin/006-lighting JOBS=4` (`l1-cover.log`): client suite passed 92299 failed 0, "coverage: 298 objects, 1 uncovered changed lines" (`client/src/particles-leaves.cob` line 222, the return of `LEAF-BELOW-FULL` for the collision shape id 0), exit 2. One case was added to `client/tests/acc_cc0089_falling_leaves.cob`: oak leaves over tall grass, then over cave air (both collision shape id 0), 5000 block steps each, 15 to 85 leaves each (`42-particles-6` section 3.4: the leaf appears when the block below has no full top face). With that case and the sources of 67e98743 (`l2-cover.log`): client suite passed 92300 failed 0, no RERUN, "coverage: 298 objects, 0 uncovered changed lines", exit 0; line 222 ran 95 times. Client lint (`l2-lint-client.log`): 937 files, 0 failed. `make -C tests/convergence lint` (`l2-lint-convergence.log`): 57 files, 0 failed. The six convergence programs acc_bugmesh_distance, acc_bugmesh_faces, acc_bugstairlight_stairs, acc_perfframe_bench, acc_signtext_render, acc_sky_single_player on 04624048 (`l1-convergence.log`): passed 22 failed 0; they were not run again after the test case was added (no production source changed).

> [!NOTE]
> Picture of a generated forest (2026-11-30, `gatefast-logs/lighting/leaves/oak-forest-vanilla-day.png`, log `l3-shot-oak-forest.log`): a copy of a saved standard world with a generated oak forest, the player moved with `tp` to -333.5 69 -400.5 in a first run and the pictures taken in a second run from the saved position, `--camera -333.5,70.62,-400.5,-90,0 --light-shots <folder> --light-shots-time 6000 --light-shots-particles`; the region files hold 681 oak leaves blocks in the chunk of the camera's view (-21, -25) and 559, 398 and 364 in three chunks beside it. The run printed 1 particle alive at the beta picture, 9 at the vanilla picture, 20 at the vibrant picture. In the vanilla picture one dark green leaf, tilted, is seen against the sky under the canopy left of the picture's middle; the other 8 are not made out against the leaves and the ground.

> [!NOTE]
> Renumbering (2026-11-30). This ticket was renumbered from CC-0080 to CC-0089, because CC-0080 to CC-0088 were allocated on another branch.
