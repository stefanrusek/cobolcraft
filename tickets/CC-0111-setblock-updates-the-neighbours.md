---
spile: ticket
id: CC-0111
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0102]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0111: The setblock command updates the neighbours

## Summary
A block placed with the setblock command updates its neighbours, so a TNT block beside a redstone block set with the command is lit.

## User Stories

### As a Server operator, I want setblock to update the neighbours of the block it places
- Given a TNT block, when I set a redstone block beside it with setblock, then the TNT is lit.

## Functional Requirements
- FR-001: after a placement without `strict`, setblock updates the neighbours of the position as `docs/protocol/16-commands-catalog.md` section 7.1 describes (the condition is given there as not traced).

## Open Questions
- None open.

## Notes
> [!NOTE]
> Found while testing CC-0102 (2026-12-01, branch 012-lane-particles). `CX-SETBLOCK` (`core/src/cmds-world.cob`) places with `LEVEL-SET-BLOCK` and the flags 2 + 256 and runs no neighbour update afterwards. Observed in a hosted superflat world: `setblock x y z minecraft:tnt` followed by `setblock x y+1 z minecraft:redstone_block` from the console; no Explode packet reached the client within 140 ticks.
