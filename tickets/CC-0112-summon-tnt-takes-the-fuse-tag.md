---
spile: ticket
id: CC-0112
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

# CC-0112: A summoned TNT takes the fuse of its tag

## Summary
A primed TNT summoned with a fuse in its tag explodes after that many ticks.

## User Stories

### As a Server operator, I want a summoned TNT to take the fuse I give it
- Given the command `summon minecraft:tnt x y z {fuse:20}`, when 20 ticks have passed, then the TNT explodes.

## Functional Requirements
- FR-001: the fuse tag of the summon command's entity data sets the fuse of the primed TNT.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Found while taking the pictures of CC-0102 (2026-12-01, branch 012-lane-particles). Observed in a hosted superflat world: a TNT summoned from the console with `{fuse:20}` was still there 88 frames (at about 58 frames a second) after the command, and nine TNT summoned in one frame with `{fuse:40}` to `{fuse:200}` had all exploded in one picture. A TNT summoned without a tag exploded after its 80 ticks. Which spelling or tag type `SUMMON-LOAD` (`core/src/summon.cob`, `E8-FUSE`) accepts was not traced.
