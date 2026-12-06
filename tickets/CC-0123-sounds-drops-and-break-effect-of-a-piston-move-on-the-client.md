---
spile: ticket
id: CC-0123
type: feature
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

# CC-0123: Sounds, item drops and the break effect of a piston move on the client

## Summary
docs/protocol/30-redstone-3-pistons.md section 10.1: the client runs a piston's Block Event on its own copy of the world
"with item drops and the break effect played client side", and "the sounds play locally (volume, pitch as 3.2)".
specs/003-vanilla-movement tasks T274 to T278 built the client's move (`client/src/moving-blocks-client.cob`:
`MB-PISTON-EVENT`, `MB-MOVE-BLOCKS`): the cells and the moving block records. A destroyed block becomes air without a
break effect (level event 2001) or a drop, no `block.piston.extend` or `block.piston.contract` sound is played, and the
shape updates of the vacated cells (section 6 step 9) and of a placed block (7.2 `updateFromNeighbourShapes`, the
waterlogged rule) are not run on the replica: the server's block updates bring those cells.

## Wanted
The sounds of section 3.2, the break effect of section 6 step 5 on the client, and the local shape updates, with client
tests.

## Source
Recorded while implementing specs/003-vanilla-movement tasks T274 to T278 (deferred work, constitution Development Workflow).
