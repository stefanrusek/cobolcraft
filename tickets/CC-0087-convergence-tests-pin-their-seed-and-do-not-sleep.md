---
spile: ticket
id: CC-0087
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-29
relations:
  depends_on: []
  relates_to: [CC-0080]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0087: Convergence tests pin their world seed and do not wait in sleeps

## Summary
Convergence tests use the world seed they set, can use world templates, and do not wait with `sleep 1` between rounds of frames. Operator decision of 2026-11-29 (D9), a follow-up after the test re-leveling.

## User Stories

### As a Contributor, I want a convergence test to get the seed it sets
- Given a convergence test that sets a seed
- When it opens its world
- Then the world uses that seed
- And the world can come from a world template (CC-0080)

### As a Contributor, I want standard-world joins to be stable under load
- Given a convergence test that joins a standard world
- When the machine is under load
- Then the join does not fail on the 8,000-frame limit

## Functional Requirements
- FR-001: A seed set by a convergence test is used. `SP-OPEN` (`client/src/sp-host.cob`, around line 100) blanks `CS-SEED-TEXT`, so every convergence world has a random seed and cannot use world templates.
- FR-002: `acc_bugmesh_distance` and `acc_bugmesh_faces` set a seed that is silently discarded. They get the seed they set.
- FR-003: A standard-world join does not wait mostly in `sleep 1` between rounds of 400 frames. In samples, 63 % of the time is sleep. Joins flake at the 8,000-frame limit under load.

## Open questions
- Whether the fix for FR-003 is a shorter wait, no wait or a different wait is not decided.
- Whether the seed is part of `SP-OPEN` input or a separate setting is not decided.
- How the 8,000-frame limit relates to the new wait is not decided.

## Notes
- Measured 2026-11-28 and 2026-11-29: 63 % of samples of a standard-world join are `sleep 1`.
