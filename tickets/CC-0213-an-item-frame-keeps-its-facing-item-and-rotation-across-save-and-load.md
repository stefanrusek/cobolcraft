---
spile: ticket
id: CC-0213
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0208]
  supersedes: []
implementation:
  branch: 031-lane-itemframe
  pr:
---

# CC-0213: An item frame keeps its facing, item and rotation across save and load

## Summary
An item frame or glow item frame that is saved and loaded again has the facing, the item, the item's rotation and
the Fixed and Invisible flags it had, with the save keys of
docs/protocol/45-entity-nbt-9-bosses-and-decorations.md section 7, and the client is sent the same entity data
after the reload.

## User Stories

### As a Player, I want an item frame to be as I left it when I open my world again, so that what I put in it is kept

- Given item frames on several facings, each with an item turned some steps
- When the world is saved and opened again
- Then each frame has the facing, the item with its components and the rotation it had
- And the client is sent the same direction, item and rotation for each frame as before the save

### As a Player, I want the end ship's elytra to be in its frame after a reload, so that I can still take it

- Given an end ship whose item frame holds an elytra
- When the world is saved and opened again
- Then the frame holds the elytra and faces as it did

## Functional Requirements
- Save keys: 45-9 section 7.1 (`block_pos`, `Item`, `ItemRotation`, `ItemDropChance`, `Facing`, `Invisible`,
  `Fixed`), read order and effects 7.2, the direction ids of 6.1, the load order of 6.3.

## Notes
> [!NOTE]
> Read in the code for CC-0208 on 2026-12-04: the save writer writes no `Facing`, `Item` or `ItemRotation` for a
> frame, and the reader ignores `ItemRotation`, `Fixed` and `Invisible`, so a frame that is saved and loaded again
> comes back empty and facing south. The operator's report that led to the reading: "item frame doesn't render, and I
> can't pop the eltyra out of it , and the item frame doesn't break when the block its attached to breaks."
