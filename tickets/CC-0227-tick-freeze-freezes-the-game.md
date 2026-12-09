---
spile: ticket
id: CC-0227
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-09
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0227: /tick freeze freezes the game

## Summary

`/tick freeze` stops the world's game ticks as docs/protocol/16 (the `tick` command, 393 onwards) describes, until
`/tick unfreeze`. Today the command answers "The game is frozen" but the game keeps running.

## User Stories

### As a Player, I want /tick freeze to stop the world

- Given a world with mobs moving
- When I run `/tick freeze`
- Then the reply is "The game is frozen" and mobs, the dragon, projectiles and other ticking things stop until
  `/tick unfreeze`

## Functional Requirements

- FR-001: `/tick freeze` stops world ticking per docs/protocol/16 and the docs it points to; `/tick unfreeze` resumes it.
- FR-002: An acceptance test shows an entity that moves before the freeze does not move after it.

## Notes

> [!NOTE]
> Operator, on the 041-integration build (eb7c2476), 2026-12-09, in the End: "the freeze didn't freeze". The server
> log shows `[BackTickMC: The game is frozen]`, so the command ran and answered, but the game went on.

Possibly linked to CC-0228 (the repeated "went to minecraft:the_end" lines began right after the freeze).
