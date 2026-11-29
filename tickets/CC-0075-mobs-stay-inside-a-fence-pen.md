---
spile: ticket
id: CC-0075
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-29
relations:
  depends_on: []
  relates_to: [CC-0068]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0075: Mobs stay inside a pen of fences

## Summary
An animal that walks against a fence does not get onto it. A fence's collision is 1.5 blocks high, and a mob's step up when its move is blocked does not lift it onto a collision that high, so animals in a closed pen of fences stay in the pen.

## User Stories

### As a Player, I want the animals I fence in to stay in the pen
- Given a standard world with a closed pen of fence posts on a flat floor and a pig and a cow inside it
- When the animals wander for 500 ticks
- Then both animals are still inside the pen and neither has stood on top of a fence post

## Functional Requirements
- FR-001: a mob whose horizontal move is blocked by a fence (collision top 1.5 blocks above the floor it stands on) does not end the tick on top of that fence.
- FR-002: a mob still steps up onto a collision that its step height allows.
- FR-003: a test puts a pig and a cow in a closed pen of fence posts in a standard world, runs 500 ticks and fails when either animal is outside the pen or was at any tick on top of a post.

## Notes
> [!NOTE]
> Found on 2026-11-29 during CC-0068 (shelter pictures; the summons carried no NoAI). A scratch probe in the core (standard world, fence posts at y 205, state 8666, chunks loaded first; the probe was deleted afterwards) showed: `ENTITY-BOX-HITS-Y` sees the post with its top at y 206.5, and both animals left the pen by stepping onto a post: the pig was at y 206.50 at tick 75, the cow at y 206.42 at tick 250; then they strolled and fell off the floor's edge (the pig was below the floor by tick 500 in a first probe). `MOB-PHYSICS` (`core/src/mobs.cob`, step 3) retries a blocked move 1 block higher (`MOB-STEP-UP`). `core/src/mobs.cob` is unchanged on the CC-0068 branch against `origin/006-lighting`. Nothing was changed for this in CC-0068; the shelter scene was retaken without posts and with NoAI.
