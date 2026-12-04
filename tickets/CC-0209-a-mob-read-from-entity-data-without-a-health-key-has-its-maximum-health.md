---
spile: ticket
id: CC-0209
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0207]
  supersedes: []
implementation:
  branch: 030-lane-structhealth
  pr:
---

# CC-0209: A mob read from entity data without a Health key has its maximum health

## Summary
A mob that is made from an entity compound with no `Health` key has the maximum health of its type, so the mobs a
structure asks for (the shulkers of an end city, the witch of a swamp hut, the mobs of a woodland mansion, the
guardians of an ocean monument, the drowned of an ocean ruin) are alive in the world a Player walks into
(docs/protocol/45-entity-nbt-2-living-entity-mob-animal.md section 2.1, the `Health` row).

## User Stories

### As a Player, I want the mobs of a structure to be alive, so that the structure is inhabited the way I expect

- Given an end city generated in the outer End
- When its chunks are generated and more than 20 ticks pass
- Then a shulker made by a `Sentry` marker is still there with health 30

- Given a swamp hut generated in the overworld
- When its chunk is generated and more than 20 ticks pass
- Then the hut's witch is still there with health 26

### As a Player, I want a mob loaded with a Health value to keep it, so that a hurt mob is not healed by loading

- Given an entity compound of a mob with a `Health` key
- When the mob is read from it
- Then the mob has that health, 0 included

## Functional Requirements
- A living entity whose compound has no `Health` key has its maximum health at the moment of loading:
  docs/protocol/45-entity-nbt-2-living-entity-mob-animal.md section 2.1 (the `Health` row, default "the entity's
  maximum health at the moment of loading").
- A compound with a `Health` key gives that health (the same row).
- Maximum health: shulker 30 (docs/protocol/21-mobs-aquatic-nether-end-bosses-and-entities.md section 6.2), witch 26
  (docs/protocol/20-mobs-overworld-hostile.md section 11), zombie 20 (20 section 1, the attribute default),
  skeleton 20 (20 section 5).
- The rule holds for every reader of an entity compound: the worldgen entity channel (`GENT-ADD-MOB`, `GENT-APPLY`),
  the entity storage of a chunk, and `/summon` with an NBT argument, the passengers of its `Passengers` list
  included (docs/protocol/45-entity-nbt-1 section 7.3).

## Notes
> [!NOTE]
> Observed before the fix, in a run at 6e70dca0 (core/tests/test_entity_nbt_health.cob and
> core/tests/test_struct_mob_alive.cob, seed 424242, real generation): a shulker, a zombie and a witch read by
> `ENTITY-NBT-ONE` from a compound without `Health` had health 0; a shulker made through `GENT-ADD-MOB` and
> `GENT-APPLY` had health 0 and was out of the entity table 60 ticks later; the witch of the swamp hut that
> `/locate` names and the nearest shulker of the end city that `/locate` names were seen when their chunks were
> generated and were out of the entity table 60 ticks after they were first seen; the skeleton of
> `/summon minecraft:spider ~ ~ ~ {Passengers:[{id:'minecraft:skeleton'}]}` had health 0. The standard mob tick
> removes a row with health 0 after 20 ticks (core/src/stdmobs.cob, `SM-DEATH-TICKS`).
>
> The operator's report is in CC-0207: at an end city they found in play, "no shulkers". On the finding of CC-0207
> the operator said: "yes fix the health bug".

- The second finding of CC-0207, the distance despawn of a shulker made by a `Sentry` marker
  (docs/protocol/36-structures-8-nether-and-end.md section 9.4; `MS6-DESPAWN-TICK`), is not part of this ticket and
  is not changed by it.
