---
spile: ticket
id: CC-0209
type: bug
status: closed
owner: stefanrusek
resolution: done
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

### As a Player, I want the mobs of a structure to be made once, so that a structure does not fill up with copies

- Given an end city whose shulkers were made
- When I go far enough for its chunks to be released, the shulkers still being there, and come back
- Then no further shulker is made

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
- The mobs a structure asks for are made once for a chunk (docs/protocol/36-structures-8-nether-and-end.md section
  9.4: the marker makes the shulker when the piece is placed). A chunk whose requests made an entity is stored when
  it is released and read back from its region file, not generated again (`GENT-APPLY` sets `CK-CHANGED`;
  `CHUNKS-UNLOAD` stores a changed chunk and generates an unchanged one again).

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

> [!NOTE]
> Observed with the health corrected and before a chunk's structure mobs were made once (31b783a2, seed 424242, the
> end city at [384, ~, 1056], view distance 5): the city's 10 shulkers were 18 after the player went 112 blocks
> away and came back. The chunks of the city were released and generated again, and `GENT-APPLY` made a shulker
> for every request with no entity within 0.25 blocks across and 1 block up or down of its place; 8 of the 10
> shulkers had moved down from the place they were made at (made at y 94, 98, 102 and 106, found at y 89).

- The registry of structure spawn overrides (core/copy/STRUCTOVR.cpy, docs/protocol/44-residual-mob-questions-2
  section 8) is memory of the game process and gets a chunk's boxes when the chunk is generated. A chunk read back
  from its region file in a later session registers no box. This held for a chunk a player had changed; it now
  holds for a chunk whose requests made an entity as well.
- Measured on 2026-12-04 with the fix (core/tests/test_struct_mob_alive.cob run by hand with
  `CC_STRUCT_MOB_MEASURE=1`, seed 424242; `MS6-DESPAWN-TICK` is unchanged):
  - The player arrives at the first chunk of the city at [384, ~, 1056] (view distance 5): 10 shulkers made, 3 to 39
    blocks from the player, all 10 there with health 30 sixty ticks after the nearest was first seen.
  - The player 2 blocks from a shulker for 1500 ticks: that shulker is there, health 30; 10 shulkers before, 10 after.
  - The player 60 blocks from that shulker, its chunk loaded: the shulker was removed after 802 ticks; 3 of the
    other 9 were removed in the same wait.
  - The player 1000 blocks away: the 6 shulkers left were removed in the next tick; 20 ticks after the player came
    back the city had 0.
  - The city at [1312, ~, 672] walked to at view distance 8, from 9 chunks west of its first chunk, a chunk at a
    time: its 3 shulkers were made while the player stood 9 chunks west, 140 to 145 blocks from them, and were
    removed one tick later; the city had 0 when the player stood at its first chunk.
- Run on 2026-12-04 at the fix (core/tests/test_struct_mob_alive.cob, seed 424242, real generation): the persistent
  drowned of the ocean ruin at [4192, ~, 3968] was first seen with health 20 and an elder guardian of the monument at
  [3712, ~, 4912] with health 80, each the same entity 60 ticks later with the health a summoned mob of its type
  has. Not run: the mobs of a woodland mansion.
- The second finding of CC-0207, the distance despawn of a shulker made by a `Sentry` marker
  (docs/protocol/36-structures-8-nether-and-end.md section 9.4; `MS6-DESPAWN-TICK`), is not part of this ticket and
  is not changed by it.
