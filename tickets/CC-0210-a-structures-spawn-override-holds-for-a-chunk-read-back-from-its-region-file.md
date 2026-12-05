---
spile: ticket
id: CC-0210
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0209]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0210: A structure's spawn override holds for a chunk read back from its region file

## Summary
The natural spawns inside a structure that has a spawn override (the witch and cat of a swamp hut, the guardians of an
ocean monument, the mobs of a nether fortress, a pillager outpost, an ancient city and the trial chambers:
docs/protocol/44-residual-mob-questions-2-spawning-structures.md section 8) follow the override in a chunk that was
stored and is read back from its region file, in the session that stored it and in a later one, the same as in a
chunk that was just generated.

## User Stories

### As a Player, I want a structure to keep its own mobs after I leave and come back, so that a monument still has guardians and a fortress its blazes

- Given a chunk of a structure with a spawn override that was stored in its region file
- When the game is started again, the chunk is read back and a natural spawn is tried inside the structure's box
- Then the spawn list is the structure's override list (44-2 section 8.1), not the biome's

- Given the same chunk read back in the session that stored it
- When a natural spawn is tried inside the structure's box
- Then the spawn list is the structure's override list

## Functional Requirements
- The lookup of 44-2 section 8.1 gives the same answer for a position whether its chunk was generated in this
  session or read from its region file (docs/protocol/44-residual-mob-questions-2-spawning-structures.md sections
  8.1 to 8.3; docs/protocol/36-structures-1-model-placement-starts.md section 10).
- A chunk whose structure mobs were made is stored when it is released and is not generated again (CC-0209, the
  requirement "The mobs a structure asks for are made once for a chunk"); that requirement stays.

## Notes
> [!NOTE]
> Read in the code at bba8b4c1 (030-lane-structhealth), not seen in a run: the registry of structure spawn overrides
> (core/copy/STRUCTOVR.cpy) is memory of the game process. `SO-REGISTER` has one caller, `GENT-APPLY`
> (core/src/gen-ent.cob), which registers the boxes a generated chunk carries. A chunk read from its region file
> carries no boxes and registers none. Before CC-0209 this held for a chunk a player had changed; since bba8b4c1
> (`GENT-APPLY` sets `CK-CHANGED` on a chunk whose requests made an entity) it holds for a chunk whose structure
> mobs were made as well, so for the chunk of a swamp hut's witch from the first time it is released.

- Callers of the lookup: `SO-LOOKUP` in core/src/mob-18-6.cob and core/src/q44-44-2c.cob.
  core/src/struct-start-spawn.cob (`STRUCT-SPAWN-BUILD`, `STRUCT-SPAWN-QUERY`) answers the override from the stored
  structure starts.
- The coordinating agent's decision on 2026-12-04: the made-once fix of CC-0209 stays and this side effect gets its
  own ticket.
