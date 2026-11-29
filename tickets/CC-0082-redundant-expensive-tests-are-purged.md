---
spile: ticket
id: CC-0082
type: feature
status: ready
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-29
relations:
  depends_on: [CC-0081]
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0082: Redundant expensive tests are purged by fixed rules and unit tests carry the coverage

## Summary
The more expensive a test is to run, the more important it needs to be. Tier 3 tests (world-opening and convergence tests) that are redundant are deleted by four fixed rules, with no operator review of each test. Lines that tier 1 no longer covers after the purge get unit tests. Operator decision of 2026-11-29 (D4).

## User Stories

### As a Contributor, I want redundant world-opening tests deleted by rule
- Given a world-opening test
- When one of the four rules below applies to it
- Then I delete it, or rewrite it as a unit test where the rule says so
- And I do not ask the operator to review that test

### As a Contributor, I want a log of what the purge deleted
- Given the purge commit or commits
- When I read the commit message
- Then it lists every deleted test with the rule applied
- And the list is a log, not a request for review

### As a Contributor, I want coverage to stay complete after the purge
- Given the lines that only a deleted test covered
- When the purge is done
- Then unit tests cover those lines
- And the 100 % line rule holds on tier 1 and tier 2 runs

## Functional Requirements
- FR-001: Delete a world-opening test when rule 1 applies: it is covered elsewhere. Its case names cite a requirement (a doc section or a spec ID) that a unit test or a tier 2 test also asserts.
- FR-002: Delete a world-opening test when rule 2 applies: it is a duplicate. Another test opens the same world settings and asserts the same thing. The faster one is kept.
- FR-003: Rule 3, wrong level: when every assertion of a world-opening test reads internal tables of a single program, rewrite it as a unit test of that program. Delete it instead if a unit test already covers it.
- FR-004: Delete a world-opening test when rule 4 applies: it is unstable for no reason. It is statistical, its threshold is not justified by a doc, and it fails at random. Examples: `acc_bugslimes_day`, `acc_bugslimes_cycle`.
- FR-005: Always keep a test whose subject is world generation itself (terrain, structures or biomes for a seed). Always keep a save-reopen-compare test.
- FR-006: Convergence tests are subject to rules 1, 2 and 4 only.
- FR-007: The purge commit or commits list every deleted test with the rule applied. This is a log, not a review.
- FR-008: Lines left uncovered by tier 1 after the purge get unit tests (backfill).
- FR-009: Moving small-area behaviour tests to tier 2 is CC-0085, not this ticket.

## Open questions
- Rule 1 names tier 2 tests, which do not exist until CC-0084 is done. Before that, rule 1 can cite unit tests only. Whether the purge waits for tier 2 or runs in two rounds is not decided.
- The keep rule (FR-005) says world generation tests stay, but tier 3 does not count for coverage. Whether the world generation lines are then covered by unit tests of the generator programs is not decided. The backfill (FR-008) says lines uncovered by tier 1 get unit tests, which would cover them.
- FR-008 says "uncovered by tier 1". Coverage also counts tier 2 (CC-0081). Whether a line covered only by a tier 2 test needs a unit test is not decided.
- Rule 4 depends on whether a threshold is "justified by a doc". Who decides that when a doc is silent is not stated. By the rule, an unjustified threshold means delete.

## Notes
- Measured 2026-11-28: 961 world-opening core programs took 15,676 s in a Linux container run. The other 1,133 took 2,845 s.
