---
spile: ticket
id: CC-0225
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-08
relations:
  depends_on: []
  relates_to: [CC-0219, CC-0223, CC-0224]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0225: Saved entities come back as what they were

## Summary

Every entity the core saves with its chunk comes back as the same kind of entity when the chunk loads again
(docs/protocol/45-entity-nbt-1 to 9, 18 section 6.11.3), and the dragon fight's respawn crystals are kept by UUID
(`respawn_crystals`, 45-9 section 3.1), so a reload in the middle of a respawn sequence goes on with the same crystals.

## User Stories

### As a Player, I want what I left in a chunk to be there when I come back

- Given an armor stand, a minecart, a stuck arrow or trident, a primed TNT or another non-mob entity in a chunk
- When the chunk leaves the entity table and loads again, or the world is saved and opened again
- Then the entity is there as the same kind of entity, with the keys the core models, not as a plain mob row

### As a Player, I want a dragon respawn to survive a reload

- Given a respawn sequence running (four crystals on the exit portal)
- When the world is saved and opened again
- Then the sequence goes on with those crystals (resolved by UUID), or aborts only when none of them is there

## Functional Requirements

- FR-001: The entity loader (`ENTITY-NBT-ONE`) creates each entity family the core has a spawn program for through
  that program (as /summon does, `SUMMON-SPAWN`), not `MOB-SPAWN`.
- FR-002: The fight writes `respawn_crystals` from its running crystals and resolves them by UUID after a load.
- FR-003: A second saved ender dragon (a world that a broken version saved with several) is kept or removed by a rule
  the docs give; today it stays a plain mob row with no AI.

## Notes

> [!NOTE]
> Found while fixing CC-0223 and CC-0224 (lane 042-lane-dragonfix): `ENTITY-NBT-ONE` (core/src/entity-data.cob)
> creates frames, paintings, boats, ground items, mobs, and now end crystals and the ender dragon; every other type of a
> vanilla content set goes to `MOB-SPAWN` as a plain row of that type. `FR-RC` (fight-44.cob) holds the respawn
> crystals by network id and `EF-CRYSTAL` is never filled. Also not modelled: an end crystal's `beam_target`, and the
> fight's arena chunk ticket (the dragon's chunk can leave the table while a player is in the End).
