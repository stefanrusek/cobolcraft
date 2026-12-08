---
spile: ticket
id: CC-0224
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-08
relations:
  depends_on: []
  relates_to: [CC-0219, CC-0223]
  supersedes: []
implementation:
  branch: 042-lane-dragonfix
  pr:
---

# CC-0224: The End keeps one dragon across reloads

## Summary

The dragon fight records its dragon by UUID (`dragon_uuid` of `ender_dragon_fight.dat`, docs/protocol/45-entity-nbt-9
section 3.1) and the saved dragon comes back with its chunk as the dragon of the fight (45-9 sections 2 and 2.4), so
leaving the End and coming back, or saving and opening the world again, never adds a second dragon while one exists,
and the one boss bar tracks the dragon that is there (38 section 9.1 item 7, 21 section 6.4.5).

## User Stories

### As a Player, I want one dragon in the End however often I reload

- Given the End with its dragon
- When I leave the End and come back, or the world is saved and opened again (twice or more)
- Then exactly one ender dragon exists, it is the fight's dragon, and the boss bar shows its health

## Functional Requirements

- FR-001: createNewDragon and an adopted dragon (the state scan, findOrCreateDragon) store the dragon's UUID as
  `dragon_uuid`; a discarded one clears it.
- FR-002: A fight with a `dragon_uuid` makes no dragon before 1200 ticks unseen (38 9.1 item 7), also on the first
  tick after the world was opened.
- FR-003: A saved `ender_dragon` compound loads as the core's dragon (its Health, DragonPhase, DragonDeathTime and
  sitting_damage_received; the writer saves those keys), and the dragon becomes the fight's when its UUID is the
  fight's `dragon_uuid` (45-9 section 2.4).
- FR-004: An acceptance test (real End, leave and re-enter twice, save and reopen twice) fails on the code before the
  fix.

## Notes

> [!NOTE]
> Operator, on the release build of 041-integration (8428c79d): "each reload spawns a new dragon"; screenshots with
> 2, then 3 dragons, one boss bar, crystals beaming at several. Cause: the fight kept no dragon UUID (`FR-HAS-DRAGON`,
> not saved, was its only memory of a dragon), so after a world open `FIGHT-TICK` (core/src/fight-44.cob) made a new
> dragon on its first tick; and the entity loader (`ENTITY-NBT-ONE`, core/src/entity-data.cob) made the saved dragon a
> plain mob row (MOB-SPAWN), not the core's dragon, so it was never found by `DRAGON-ROW` (network id) and never
> linked. CC-0219 (entities come back with their chunk, with a new network id) made the same happen on leaving and
> re-entering the End. Red run of `acc_cc0224_dragon_reload`: no fight dragon after a re-entry, two ender dragons
> after each save and reopen.

Other links held by network id, checked: riders and vehicles are saved nested (Passengers) and re-linked by the loader;
a leash is the mob's own `EN-LEASH-KNOT`; the arrow owner (`EN-TARGET-ID`) and `DG-CRYSTAL` are network ids of
entities that do not outlive a chunk unload in a useful way (the dragon rescans its crystal). `FR-RC` (the respawn
crystals) is held by network id while the docs store `respawn_crystals` by UUID: left as CC-0225.

> [!WARNING]
> Open (042-lane-dragonfix, needs an operator decision): with dragon_uuid recorded, `acc_cc0180_end_reload`'s last
> part fails (2 cases: "the fight ... has made one dragon" expected 1 observed 0, and the portal case after it). That
> part fakes a world "saved by the earlier version" from the current run's state, which now carries the killed
> dragon's dragon_uuid; with a UUID the fight waits 1200 ticks unseen before it makes a dragon (38 9.1 item 7; 45-9
> 3.3 step 2 keeps the UUID when the scan finds no dragon), so no dragon after 40 ticks. A one-line Given
> (`MOVE 0 TO EF-HAS-UUID`: the earlier version wrote no dragon_uuid) would keep its expected values; it was not made,
> because existing tests are not to be changed without approval.
