---
spile: ticket
id: CC-0085
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-29
relations:
  depends_on: [CC-0084, CC-0082]
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0085: Small-area behaviour tests move from world tests to in-game tests

## Summary
Behaviour in a small area that a test-block setup can express (redstone, block updates, mobs in a pen, farms) moves to tier 2 once tier 2 exists. The world version of each moved test is then deleted. Every tier 3 cheap-world program (CC-0081) is a candidate for this move, and the runner or report can list the candidates (CC-0081 FR-007a). Operator decision of 2026-11-29 (D4, move rule).

## User Stories

### As a Contributor, I want small-area behaviour tested in tier 2
- Given a world test (tier 3 or tier 4) of redstone, block updates, mobs in a pen or farms
- When a test-block setup can express it
- Then it is rewritten as a tier 2 test
- And the world version is deleted

## Functional Requirements
- FR-001: A world test of behaviour in a small area that a test-block setup can express moves to tier 2. This covers redstone, block updates, mobs in a pen and farms.
- FR-002: The move happens after tier 2 exists (CC-0084) and after the purge (CC-0082).
- FR-003: After a test moves, its world version is deleted.

## Open questions
- Which tests move is not listed. The rule above says what moves, not which tests.
- Mob-cap, weather and time dependent tests may not fit one shared world (CC-0084 open questions). Whether they stay in tier 3 or tier 4 is not decided.
- Whether the purge commit log (CC-0082) also records the moved tests is not decided.
