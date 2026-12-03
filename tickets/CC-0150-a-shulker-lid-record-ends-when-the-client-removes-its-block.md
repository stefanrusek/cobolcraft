---
spile: ticket
id: CC-0150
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

# CC-0150: A shulker lid record ends when the client itself removes the box's block

## Summary
The client keeps a moving-block record for an opening or closing shulker box lid (`client/src/moving-blocks-client.cob`,
docs/protocol/31 part 1 section 13). When the client's own handling of a piston Block Event writes another state into the
cell of such a box (docs/protocol/30-redstone-3-pistons.md section 3.2 and section 6), the lid record of that cell ends with
the block, as it does when a server Block Update replaces the box.

## User Stories

### As a Player, I want a shulker box that a piston event removes to stop pushing me, so that nothing invisible moves me.
- Given a shulker box with an opening lid in the cell a piston's head or moved block enters
- When the client handles the piston's Block Event and writes that cell
- Then no lid record is left for the cell, and later ticks push nobody from it

## Functional Requirements
- FR-1: Every write of a world cell by `MB-PISTON-EVENT` and the programs it calls ends a lid record of that cell
  (the same rule `MB-UPDATE` applies to a server Block Update).
- FR-2: A test in `client/tests` shows the record gone after the event and no push by `MB-TICK` afterwards.

## Notes
> [!NOTE]
> Current behaviour (sweep of specs/003-vanilla-movement, 2026-12-02): the client's own writes in
> `client/src/moving-blocks-client.cob` (`WORLD-BLOCK-SET` in the piston event handling) do not call `MB-UPDATE`. A
> temporary test case showed the record still present over an air cell after the event
> (`found 1 kind 2 ... status 1 count 1 progress 0.0`); `MB-TICK` goes on ticking it and calls `MOTION-SHULKER` for it.
> The replica state that reaches the case differs from the server's world (30 part 3 section 10.1).

## Source
Found by the cover tests of specs/003-vanilla-movement task T284 (`client/tests/test_f3_slice9_cover.cob`, case group H).
