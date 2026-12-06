---
spile: ticket
id: CC-0207
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0044, CC-0208]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0207: An end city has its shulkers and the end ship its dragon head

## Summary
A Player who reaches an end city finds shulkers where the city's templates mark a sentry, and sees the dragon head on
the bow of the end ship, as the docs describe for the End city (docs/protocol/36-structures-8-nether-and-end.md
sections 9.4 and 11.1).

## User Stories

### As a Player, I want shulkers in an end city, so that the city is guarded the way I expect

- Given an end city generated in the outer End
- When I walk through its towers, bridges and ship
- Then a shulker sits at each place the city's templates mark with a `Sentry` marker (36-8 section 9.4; the ship has
  three, 36-8 section 11.1)

### As a Player, I want to see the dragon head on the end ship, so that the ship looks the way I expect

- Given an end city with a ship
- When I look at the bow of the ship
- Then the dragon head is drawn there

## Functional Requirements
- A `Sentry` marker makes a shulker at the centre of the marker cell: docs/protocol/36-structures-8-nether-and-end.md
  section 9.4. The same row says the shulker is made with no persistence flag and that its ordinary despawn rule
  applies (`Mob.removeWhenFarAway` is true and `Shulker` does not override it; 18 section 6).
- A living entity whose saved compound has no `Health` key has its maximum health at the moment of loading:
  docs/protocol/45-entity-nbt-2-living-entity-mob-animal.md section 2.1 (the `Health` row). The shulker's maximum
  health is 30: docs/protocol/21-mobs-aquatic-nether-end-bosses-and-entities.md section 6.2.
- The ship template holds one dragon wall head: docs/protocol/36-structures-8-nether-and-end.md section 11.1 ("The ship
  also holds one brewing stand and one dragon wall head").
- Doc gap: no document gives how a placed skull or head block is drawn. `DragonHeadModel` and the floor and wall
  transformation steps of `SkullBlockRenderer` are listed as not read
  (docs/protocol/34-entity-models-2-humanoids-zombies-skeletons-piglins.md section 1.6.1 table row "dragon: not in
  scope" and its open item 2; docs/protocol/34-entity-models-7-nether-end-bosses.md section 10 closing note and
  section 13 open item 7); docs/protocol/52-block-entity-models-1-chests-shulkers-beds.md lists `skull` among the block entity
  renderers "not described here".

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-04, playing from the release build of the 019-integration worktree, at an end
> city they found in play: "found an end city. bugs to report not fix, no shulkers, no dragon head on boat, item frame
> doesn't render, and I can't pop the eltyra out of it , and the item frame doesn't break when the block its attached
> to breaks. might be worth researching the item frame thing". The item frame parts are CC-0208. Where in the city
> the operator looked for shulkers, and how long after the city was generated, was not recorded.

Read in the code on 2026-12-04 at 64d4ca68 (nothing was built or run for this ticket):

- The placement asks for the shulkers. `ENDCITY-MARKER` (core/src/struct-endcity-place.cob:222-267) handles the
  `Sentry` prefix with `GENT-ADD-MOB` for `minecraft:shulker` at the marker cell's centre with the persistence flag 0
  (lines 247-251). It is called for the data markers of a template piece (core/src/struct-tpl-piece.cob:177).
  `END-DIM-CHUNK` (core/src/end-dim.cob:119-131) runs `END-GEN-STRUCTURES`, then `NETHER-BE-PUBLISH`
  (core/src/nether-struct.cob:314-340), which publishes the requests; `WORLD-CHUNK-LOAD` applies them with
  `GENT-APPLY` (core/src/world.cob:177; core/src/gen-ent.cob:236-333), which makes each one with `ENTITY-NBT-ONE`.
- The compound of such a request holds `id` and `PersistenceRequired` only (core/src/gen-ent.cob:77-79). In
  `ENTITY-NBT-ONE` the health read from the compound starts at 0 (core/src/entity-data.cob:561), is set only by a
  `Health` key (606-607), and is written to the new mob unconditionally (745: `COMPUTE EN-HEALTH(WS-ROW) ROUNDED =
  WS-HEALTH`). No other program of core/src/entity-*.cob or gen-ent.cob sets `EN-HEALTH` afterwards. The tick of a
  standard mob treats a row with `EN-HEALTH` 0 as dying and removes it after `SM-DEATH-TICKS` (20) ticks
  (core/src/stdmobs.cob:1163-1168, core/copy/STDMOBS.cpy:311).
- `MS6-DESPAWN-TICK` (core/src/mob-18-6.cob:1561-1657) makes every standard mob row with `SM-KIND` above 0 removable
  for distance and exempts the warden only (1606-1609, 1635-1637); a row without `EN-PERSISTENT` is removed beyond
  the category's despawn distance or by the random draw beyond 32 blocks (`MS6-DESPAWN`, 1517-1558). This follows
  the 36-8 section 9.4 statement above.
- The shulker exists in the core (core/src/mob-21-shulker.cob: armour, arrow immunity, peek; core/src/mob-21-shoot.cob
  `SHULKER-ATTACK`; bullets in core/src/mob-21-proj.cob; its header lists the attach face, the stay check and the
  teleport as not done) and in the client (model row `shulker`, client/copy/CLMODELS.cpy:778; renderer row
  client/src/entmodel-34-1-index.cob:225).
- No test asserts the health of a mob made through `GENT-ADD-MOB` (core/tests/test_gen_ent.cob,
  core/tests/test_struct_36_8_mobs.cob assert that it exists, where it stands, and its persistence).
- The dragon head: no program of the End city placement names the head; it is a block of the ship template, placed
  with the template's other blocks. `dragon_head` and `dragon_wall_head` are in the generated block table
  (content/copy/gen/blocks.cpy). The client bakes a block state from its block state file and adds a code-built model
  for the chest family only (`LAZY-STATE-BAKE`, client/src/models-lazy.cob:127-144). `EMD-SKULL`, `EMD-SKULL-MESH` and
  `EMD-SKULL-ANIM` (client/src/entmodel-34-2.cob:397-525) hold the skull table and meshes of 34-2 section 1.6.1 (the
  dragon row has no mesh) and no program of client/src calls them. The head items drawn by
  client/src/item-special.cob are skeleton, wither skeleton, creeper, zombie and player; CC-0044 lists the piglin
  and dragon head item models as open.

Inferred from the reading, not observed in a run:

- A shulker made by a `Sentry` marker starts with health 0 and is removed by the death path 20 ticks after its chunk
  is ready. The same would hold for every mob made through `GENT-ADD-MOB` (the witch of a swamp hut, the mobs of
  the mansion markers, the guardians of a monument, the drowned of a ruin).
- A shulker that survived that would still be removed for distance, as 36-8 section 9.4 says. Whether that statement
  of the doc is right is a question for a clean-room round.
- The dragon wall head is in the world as a block and is not drawn, because the client has no draw path for a
  placed skull or head block. Whether the block is in the world was not checked in a run.

What a fix would have to touch:

- core/src/entity-data.cob `ENTITY-NBT-ONE`: the health of a mob whose compound has no `Health` key (45-2 section
  2.1), with a core test for a mob made through `GENT-ADD-MOB`.
- A clean-room round on the shulker's far-away rule (36-8 section 9.4 against the `Shulker` class chain), then
  core/src/mob-18-6.cob `MS6-DESPAWN-TICK` if the doc changes.
- A clean-room round on the skull block entity renderer (`SkullBlockRenderer` floor and wall steps, `DragonHeadModel`,
  the dragon head's animation ticker of 31-3 section 4.4), then a client draw path for placed skull and head blocks.
