---
spile: ticket
id: CC-0151
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0151: A moving piston entry of a chunk with an invalid property carries the block's default state

## Summary
A chunk's block entity entry of a moving piston names the carried block by a `blockState` compound (name and
`properties`; docs/protocol/30-redstone-3-pistons.md section 7.6). docs/protocol/07 section 7.3 gives the block's default
state for a compound with invalid properties. The client reads the entry in `MB-CHUNK`
(`client/src/moving-blocks-client.cob`): a `properties` compound that holds an entry that is not a string gives the default
state of the block, whatever its other entries say.

## User Stories

### As a Player, I want a moving block from a chunk with damaged data to look and collide as the default block, so that the client and the server agree.
- Given a chunk whose moving piston entry has `properties` with one string entry and one entry of another tag type
- When the client reads the chunk
- Then the record carries the default state of the named block

## Functional Requirements
- FR-1: `MB-CHUNK` takes the default state of the block when any entry of `properties` is not a string, or names a property
  or a value the block does not have (07 section 7.3).
- FR-2: A test in `client/tests` reads an entry that mixes a string entry and a non-string entry and asserts the default
  state.

## Notes
> [!NOTE]
> Current behaviour (sweep of specs/003-vanilla-movement, 2026-12-02): `MB-CHUNK` skips a non-string entry of
> `properties` (`NBT-READ-SKIP`) and still applies the string entries, so a compound that mixes both gives a state that is
> not the default one. A compound with only a non-string entry gives the default state
> (`client/tests/test_f3_slice9_cover.cob`, case group I).

## Source
Found by the cover tests of specs/003-vanilla-movement task T284.
