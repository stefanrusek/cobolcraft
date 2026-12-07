---
spile: ticket
id: CC-0219
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-07
relations:
  depends_on: []
  relates_to: [CC-0209, CC-0210, CC-0211, CC-0220, CC-0222]
  supersedes: []
implementation:
  branch: 038-lane-entfull
  pr:
---

# CC-0219: Entities leave the entity table with their chunk, so play near a village keeps the game running

## Summary
The entities of a chunk that leaves every player's view are written to the chunk's `entities/` storage and taken out of
the entity table; they come back, with their saved state, when the chunk is loaded again (docs/protocol 18 section
6.11.3). The entity table therefore holds the entities near the players, not every entity the world ever made, and
flying round a village in creative mode, leaving and coming back never fills it.

## User Stories

### As a Player, I want to explore near a village without the game ending

- Given a standard world at view distance 8 with the player in creative mode near a village, when the player flies
  round, leaves and comes back for as long as they like, then the single-player process keeps running.
- Given animals the generation of a chunk made (they are never removed by distance, 18 section 6.11.2), when the
  player goes so far that the chunk leaves the view, then they are no longer in the entity table, and when the player
  comes back they are there again with their saved state.
- Given a chunk that is left and loaded again many times, when its entities come back, then each comes back once (no
  copies).

### As a Player, I want my saved world to open however much of it I have explored

- Given a world whose `entities/` storage holds more entities than the entity table has rows, when it is opened and
  the player joins, then the game keeps running and the entities near the player are there.

## Functional Requirements
- When a chunk leaves the view of every player in its dimension, every entity saved at that chunk (ENTITY-SAVED-HERE:
  no player, no passenger, no vehicle kept in a player's file), with its passengers, is written to the chunk's
  `entities/` payload and its row is freed (18 section 6.11.3).
- When a chunk is loaded, the entities its `entities/` payload holds enter the world, once, each with a new network id
  and its UUID (operator decision of 2026-12-07, as the game does).
- A world opens without loading its stored entities; they enter with their chunks (operator decision of 2026-12-07).
- A save writes the payload of every chunk whose entities are in the table, and keeps the payload of every chunk whose
  entities are stored.

## Notes
> [!NOTE]
> Before the fix: the operator played the v0.3.0 release (main b9df9d4f) in single player, `/tp` 10000.5 80 0.5,
> creative mode, a village in a birch forest/plains area. The single-player server died twice a few minutes apart
> (about 13:46, and 13:51 after rejoining the same spot) with
> `FATAL entity table: 1024 entities` / `ERROR connection: the single-player process ended`.
> `core/src/entities.cob` ENTITY-ALLOC calls `cc_fatal` when all 1024 rows are in use. Chunks are released when they
> leave the view (CHUNKS-UNLOAD), but their entities are not: every entity the world ever made stays in the table
> (18 sections 6.11.1 and 6.11.3 are recorded as not built in scratchpad/handoffs/structhealth-2.md), and
> WORLD-LOAD reads every `entities/` payload of the world when it opens (PERSIST-ENTITIES-LOAD).

- Measured (lane entfull, `core/tests/test_entfull_village.cob` with `CC_EF_MEASURE=1`; standard world seed 12345,
  view distance 8, the host's worker pool, real CORE-TICK path paced at 50 ms, the village `locate` names from
  10000 0: [9840, ~, 1120]): standing in the village 2400 ticks, 156 rows (280 chunks loaded); after three laps of a
  96-block square, 1000 blocks away and back, 270 rows at tick 6181 (1289 chunks visited): chicken 56, sheep 50, pig
  43, cow 21, bat 18, skeleton 14, horse 11, bee 8, item 8, donkey 7, glow squid 5, ... villager 1, iron golem 1. The
  growth is the animals of each newly generated chunk (never removed by distance), at about 0.2 rows per chunk
  visited; nothing in the village itself grew without bound in that run. The operator's run explored more chunks,
  and a rejoin loads every stored entity at once.
- The failure mode (a full table ends the process) is a separate question: docs/protocol and docs/design say nothing
  about a game that cannot add an entity, except docs/design/world-types.md (worldgen requests: "a nearly full entity
  table makes none").
- Operator decisions of 2026-12-07: build 18 section 6.11.3 (entities leave and return with their chunk; no bulk load at
  open); a reloaded entity gets a new network id and keeps its UUID; a full entity table stays FATAL for now (CC-0220);
  the side finding about iron golems is CC-0222.
