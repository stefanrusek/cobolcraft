---
spile: ticket
id: CC-0228
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-09
relations:
  depends_on: []
  relates_to: [CC-0227]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0228: One teleport into the End moves the player there once

## Summary

A player who goes to the End once changes dimension once: one dimension change, one console line. Today, after one
teleport, the console showed "BackTickMC went to minecraft:the_end" 24 times.

## User Stories

### As a Server operator, I want one console line per dimension change

- Given a player in the overworld
- When they go to the End once and then stay there
- Then the console shows "went to minecraft:the_end" once, and the player is not sent into the End again

## Functional Requirements

- FR-001: Find what repeats the dimension change (or only its console line) and stop it.
- FR-002: An acceptance test: one trip to the End, then many ticks, gives exactly one change and one console line.

## Notes

> [!NOTE]
> Operator, on the 041-integration build (eb7c2476), 2026-12-09: "I only teleported once." Log order: joined; went to
> minecraft:the_end; `/tp` to 0.5 80 0.5; creative; gave bow, arrows, white wool; `/tick freeze` ("The game is
> frozen"); then 23 more "BackTickMC went to minecraft:the_end" lines in a row with nothing between them. Whether the
> player was really sent again (Respawn packets) or only the line repeats is not known. It started right after the
> freeze (CC-0227).
