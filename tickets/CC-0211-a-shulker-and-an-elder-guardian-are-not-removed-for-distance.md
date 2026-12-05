---
spile: ticket
id: CC-0211
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0207, CC-0209]
  supersedes: []
implementation:
  branch: 030-lane-structhealth
  pr:
---

# CC-0211: A shulker and an elder guardian are not removed for distance

## Summary
A shulker is never removed for its distance from players, and an elder guardian is persistent from the moment it is
made, so the shulkers of an end city are there when a Player reaches the city and when they come back to it, and a
monument keeps its elder guardians (docs/protocol/18-mob-framework.md sections 6.11 and 6.11.2, corrected in the
clean-room round of 2026-12-04; docs/protocol/36-structures-8-nether-and-end.md section 9.4;
docs/protocol/44-residual-mob-questions-2-spawning-structures.md sections 10.8 and 10.12).

## User Stories

### As a Player, I want an end city to have its shulkers when I get there, so that the city is guarded the way I expect

- Given an end city whose chunks are generated while I am more than 128 blocks from it, at view distance 8
- When I walk to the city
- Then every shulker its `Sentry` markers made is there, with health 30

- Given an end city whose shulkers were made
- When I go 1000 blocks away and come back
- Then the same shulkers are there and no further one was made

### As a Player, I want an ocean monument to keep its elder guardians, so that the monument is still defended when I return

- Given an ocean monument whose elder guardians were made
- When I go 1000 blocks away and come back
- Then the elder guardians are there

## Functional Requirements
- A shulker is never removed by the instant or the random distance removal: 18 section 6.11.2, the row of
  `copper_golem`, `iron_golem`, `shulker`, `snow_golem` ("always false: never removed by distance").
- An elder guardian and a copper golem are persistent when they are made; a compound read afterwards sets the flag
  from its `PersistenceRequired` key, false when the key is absent (18 section 6.11, the persistence bullet; 6.11.2,
  the `elder_guardian` row). The elder guardian a monument asks for at generation is persistent (44-2 sections 10.8
  and 10.12; 18 section 6.11.4 example e).
- A mob the docs say is removed by distance is still removed: a guardian, and a drowned that is not persistent (18
  section 6.11.2, the last row).

## Notes
> [!NOTE]
> Observed before the fix on 2026-12-04 (core/tests/test_struct_mob_stay.cob and core/tests/test_mob_18_6_11.cob at
> fe2901ea, seed 424242, real generation): the 10 shulkers of the end city at [384, ~, 1056], made while the player
> walked to it at view distance 8, were 0 when the player stood at the city's first chunk; an elder guardian of the
> monument at [3712, ~, 4912] was out of the entity table after the player went 1000 blocks away for 20 ticks; a
> shulker and an elder guardian made 200 blocks from the player were removed by their first despawn tick.
>
> The operator's report is in CC-0207: at an end city they found in play, "no shulkers".

- The clean-room round (reader and three reviews; the last verdict CLEAN) is commit fe2901ea. It corrected
  36-8 section 9.4, 44-2 sections 10.8 and 10.9 and 18 section 6.11, which had said that the ordinary distance rule
  applies to the shulker and that no persistence is set for the elder guardian.
- Run on 2026-12-04 at 1692572e (core/tests/test_struct_mob_stay.cob by hand, seed 424242): the city at
  [384, ~, 1056] walked to at view distance 8 from 14 chunks west of its first chunk: 4 shulkers were seen with the
  player 10 chunks west and 10 with the player 9 chunks west, made 139 to 154 blocks from the player; all 10 were
  there with health 30 at every step and when the player stood at the city's first chunk; after the player went
  1000 blocks away and came back the same 10 were there and no further one had been made. The elder guardian of
  the monument at [3712, ~, 4912] was there after the player went 1000 blocks away for 20 ticks.
- A shulker now stays in the entity table for as long as the game runs, wherever the players are: an entity does
  not leave the table with its chunk (18 section 6.11.3 is not built).
- Not part of this ticket (18 sections 6.11.1 to 6.11.3 state them; the code is unchanged): the despawn check
  running only for mobs in chunks within the view distance of a player; a mob leaving the level with its chunk; the
  conditional rows of 6.11.2 (cat and ocelot after 2400 ticks, chicken jockey, fish and axolotl from a bucket,
  zombie villager with stored experience, patrolling raiders, nautilus, sulfur cube); the passenger or leashed rule.
