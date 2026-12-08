---
spile: ticket
id: CC-0223
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-08
relations:
  depends_on: []
  relates_to: [CC-0221, CC-0219, CC-0224]
  supersedes: []
implementation:
  branch: 042-lane-dragonfix
  pr:
---

# CC-0223: An end crystal destroyed by an arrow leaves no ghost

## Summary

An end crystal that an arrow destroys is gone from the world: no crystal entity stays where it stood, so nothing
there beams at or heals the dragon. The End's tower crystals are end crystals of the core every time they exist:
when the End is generated (once, through the worldgen entity channel, after the chunk's stored entities came back)
and when their chunk comes back from its entities storage (docs/protocol/45-entity-nbt-8 `end_crystal`, 45-9
section 4.2, 35-7 the spike's crystal, 18 section 6.11.3).

## User Stories

### As a Player, I want a crystal I shoot to be gone for good

- Given the End of a world that was saved and opened again, with its tower crystals
- When I shoot a tower crystal with an arrow and it explodes
- Then no crystal is left where it stood, and the dragon is not healed by a crystal at that place

### As a Player, I want the towers to keep one crystal each

- Given the End, left and entered again, or saved and opened again
- When the tower chunks load
- Then each tower holds one end crystal, never a second one beside it

## Functional Requirements

- FR-001: A saved `end_crystal` compound loads as an end crystal of the core (CRYSTAL-SPAWN), with its
  `ShowBottom` and rotation; the writer saves `ShowBottom`.
- FR-002: The End's generator asks for its tower crystals through the worldgen entity channel (GENT-ADD), so the
  chunk load makes them after the chunk's stored entities came back, and not where a crystal already stands.
- FR-003: An acceptance test (real End, real bow and arrow, a save and reopen) fails on the code before the fix.

## Notes

> [!NOTE]
> Operator, on the release build of 041-integration (8428c79d): "shooting a crystal leaves a ghost that continues
> to heal the dragon, punching does not. punching the ghost deletes it." Cause (not in the arrow path of CC-0221):
> the entity loader (`ENTITY-NBT-ONE`, core/src/entity-data.cob) made every saved `end_crystal` a plain mob row
> (MOB-SPAWN), not an end crystal, and an End chunk that was not changed is generated again on its next load, where
> `END-CRYSTAL-SPAWN` (core/src/end-dim.cob) spawned a new crystal at the same place. After a reload each tower held
> an end crystal and a plain row of type end_crystal at the same position. The arrow hits the end crystal (the only
> kind `CRYSTAL-ON-PATH` sees), which explodes; the plain row stays, the client draws it and beams from it, and a
> punch kills it as a mob. A first punch that the client aims at the plain row deletes it without an explosion.
> Red run of `acc_cc0224_dragon_reload`: 7 plain rows and 7 doubles after the first re-entry, 3 crystal entities
> left at the shot crystal's place.

The arrow and trident paths of CC-0221 pass the right crystal row to CRYSTAL-HURT (the same call as a melee hit).
The "explosion credit index" bug was in CRYSTAL-HURT itself, shared by every path: it passed the attacker's player
row to EXPLODE-RUN as the explosion's source tracker row, so the blast left out whatever entity had that row number
(and named it as the killer). The source is now 0 (attribution stays a gap); `acc_cc0223_crystal_blast` was red on
it (the pig beside the crystal kept its health).
