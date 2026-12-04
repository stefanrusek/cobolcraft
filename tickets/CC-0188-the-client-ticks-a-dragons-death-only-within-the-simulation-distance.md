---
spile: ticket
id: CC-0188
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0157]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0188: The client ticks a dragon's death only within the simulation distance

## Summary
The client counts a dying ender dragon's death ticks, and makes the explosion_emitter particles of the death ticks 180 to 200, only while the dragon is within the server's simulation distance of the player; a dragon with the no-AI flag makes no death phase particles.

## User Stories

### As a Player, I want a far dragon's death to wait
- Given a dragon dies further from me than the server's simulation distance
- When client ticks pass
- Then its death time does not rise and its rays do not grow until it is within that distance

## Functional Requirements
- FR-001: the client keeps the simulation distance the server announces and counts the death time of a dying dragon only when the distance in chunks (the larger of the two axis differences) between the dragon's chunk and the player's chunk is at most that distance (docs/protocol/42-particles-7-emitters-entities-events-commands.md section 6.29a, site C).
- FR-002: a dragon with the no-AI flag runs no phase client tick (section 6.29a, site B).

## Notes
> [!NOTE]
> Recorded on 2026-12-04 from the work on CC-0157 (branch 025-lane-dragon): the client counts the death time of every dying dragon and does not hold the simulation distance or the no-AI flag. Section 13 item 13 of the same document lists where the client's simulation distance comes from as not read.
