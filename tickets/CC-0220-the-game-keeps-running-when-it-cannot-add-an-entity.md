---
spile: ticket
id: CC-0220
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-07
relations:
  depends_on: []
  relates_to: [CC-0219]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0220: The game keeps running when it cannot add an entity

## Summary
When the entity table has no free row, an attempt to add an entity (a mob, a ground item, a projectile, an orb...) does
not end the process: the game behaves in a defined way instead (the entity is not made, and every caller copes with
that). The same question holds for the chunk cache, which ends the process when 4096 chunks are loaded.

## User Stories

### As a Player, I want the game to keep running when the world is crowded
- Given an entity table with every row in use, when something in the game would add an entity, then the process keeps
  running and the entity is not made (or what the documented rule says happens instead).

### As a Server operator, I want a crowded world not to stop the server
- Given a server whose chunk cache is full, when a player moves into new chunks, then the server keeps running.

## Functional Requirements
- The behaviour when an entity cannot be added is decided and documented (docs/protocol and docs/design are silent
  today, except docs/design/world-types.md for worldgen requests: "a nearly full entity table makes none").
- Every spawner handles a refused row: ENTITY-ALLOC has 17 calling programs and about 145 call sites of the spawners
  (MOB-SPAWN 62, THROWN-SPAWN 28, PROJ-SPAWN 16, ...).
- The chunk cache's limit (WORLD-CACHE-ROW-NEW, 4096 chunks) gets a decided behaviour of the same kind.

## Notes
> [!NOTE]
> Today `ENTITY-ALLOC` (core/src/entities.cob) calls `cc_fatal` ("FATAL entity table: 1024 entities") when all 1024
> rows are in use, and `WORLD-CACHE-ROW-NEW` (core/src/world.cob) calls it when 4096 chunks are loaded. The operator
> decided on 2026-12-07 to keep the FATAL for now (CC-0219 bounds the table by letting entities leave with their chunk).
