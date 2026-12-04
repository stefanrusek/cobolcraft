---
spile: ticket
id: CC-0196
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0195]
  supersedes: []
implementation:
  branch: 027-lane-crystal
  pr:
---

# CC-0196: A crystal placed by a player has no base slab

## Summary
An end crystal that a player places with the end crystal item is drawn without the base slab, and every other end
crystal (the tower crystals of the dragon fight, a summoned crystal with the default data) with it, as
docs/protocol/34-entity-models-7 sections 7.2 and 7.3 and docs/protocol/21 Appendix A (entry 9 DATA_SHOW_BOTTOM,
BOOLEAN, default true) give it.

## User Stories

### As a Player, I want a crystal I place on obsidian to float without a base, so that it looks as the game shows placed crystals

- Given I hold an end crystal item and look at an obsidian block with air above it
- When I place the crystal
- Then the crystal is drawn as the glass cubes only, with no base slab

### As a Player, I want the tower crystals to keep their base, so that they look as the game shows them

- Given an end crystal on top of an obsidian tower in the End
- When I look at it
- Then the base slab is drawn under the glass cubes

## Functional Requirements
- The server sends Set Entity Data entry 9 (BOOLEAN) with the value false after Add Entity to every viewer of an end
  crystal whose show-bottom flag is off; a crystal whose flag is on (the default) is sent no entry 9.
- The client keeps entry 9 of an `end_crystal` (true until told) and draws the base slab only while it is true.

## Notes
> [!NOTE]
> Found on 2026-12-03 while working on CC-0195: the core kept the flag (off for a crystal placed by a player and for
> `ShowBottom:0b` of a summon) but sent no entity data for a crystal, and the client drew the base slab for every
> crystal.
