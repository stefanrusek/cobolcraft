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
The more expensive a test is to run, the more important it needs to be. World-opening tests (tier 3 cheap-world and tier 4 expensive end-to-end) that are redundant are deleted by four fixed rules, with no operator review of each test. Tests of world generation move down to the generator-only fixture of CC-0081. Lines that tiers 1 to 3 no longer cover after the purge get unit tests, and this work drives the coverage baseline of CC-0081 to empty, so the file is removed and the 100 % rule is fully met. It also deletes, moves down, or gives a real reason to every program that carries a standard header line. The purge runs in two rounds. Operator decisions of 2026-11-29 (D4) and 2026-11-30. Tiers are those of CC-0081 (four tiers).

## User Stories

### As a Contributor, I want redundant world-opening tests deleted by rule
- Given a world-opening test
- When one of the four rules below applies to it
- Then I delete it, or rewrite it as a unit test where the rule says so
- And I do not ask the operator to review that test

### As a Contributor, I want world generation tests on the fixture
- Given a test whose subject is world generation (terrain, structures or biomes for a seed)
- When the purge reaches it
- Then I rewrite it on the generator-only fixture of CC-0081, as a tier 1 unit test
- And if it generates many chunks I cut the chunk count, or justify tier 4 in its header line

### As a Contributor, I want a log of what the purge deleted
- Given the purge commit or commits
- When I read the commit message
- Then it lists every deleted test with the rule applied
- And the list is a log, not a request for review

### As a Contributor, I want coverage to stay complete after the purge
- Given the lines that only a deleted test covered
- When the purge is done
- Then unit tests cover those lines, unless a tier 2 or tier 3 test covers them
- And each covered line's entry is removed from the baseline, until the baseline is empty and the file is removed
- And the 100 % line rule holds on tier 1, tier 2 and tier 3 runs with no baseline

### As a Contributor, I want no program left with a standard header line
- Given a program that carries a standard header line
- When the purge reaches it
- Then I delete the test, move it to a cheaper tier, or replace the line with a real reason

## Functional Requirements
- FR-001: Delete a world-opening test when rule 1 applies: it is covered elsewhere. Its case names cite a requirement (a doc section or a spec ID) that a unit test or a tier 2 test also asserts.
- FR-002: Delete a world-opening test when rule 2 applies: it is a duplicate. Another test opens the same world settings and asserts the same thing. The faster one is kept.
- FR-003: Rule 3, wrong level: when every assertion of a world-opening test reads internal tables of a single program, rewrite it as a unit test of that program. Delete it instead if a unit test already covers it.
- FR-004: Rule 4, strict: delete every test whose verdict depends on random outcomes meeting a threshold. There is no flakiness measurement, and an undocumented threshold does not save the test. If the behaviour matters, it gets a deterministic test (fixed inputs, exact expected result) at the cheapest tier. Otherwise nothing replaces it. Examples: `acc_bugslimes_day`, `acc_bugslimes_cycle`.
- FR-005: Always keep these tier 4 tests: the spawn search itself, save-and-reopen tests that need a standard spawn area, and convergence with the client (the last still subject to rules 1, 2 and 4). A test whose subject is world generation (terrain, structures or biomes for a seed) is not on this list. It moves down to the fixture under rule 3 (wrong level): rewrite it on the generator-only fixture of CC-0081.
- FR-005a: A tier 1 or tier 3 test that generates many chunks is subject to the 30 s time budget (CC-0081 FR-008). Cut its chunk count, or justify tier 4 in its header line.
- FR-006: Convergence tests are subject to rules 1, 2 and 4 only.
- FR-007: The purge commit or commits list every deleted test with the rule applied. This is a log, not a review.
- FR-008: Lines left uncovered by tiers 1 to 3 after the purge get unit tests (backfill). A line covered only by a tier 2 test needs no unit test. The backfill removes entries from the coverage baseline of CC-0081 and ends when the baseline is empty and its file is removed.
- FR-011: Every program with a standard header line is deleted, moved down, or given a real reason, so none remains.
- FR-009: Moving small-area behaviour tests to tier 2 is CC-0085, not this ticket.
- FR-010: The purge runs in two rounds. Round 1, now, applies rules 1, 2 and 4 and the rewrite on the fixture, with rule 1 citing unit tests only. Round 2 applies the move-to-tier-2 rule when tier 2 exists (CC-0084, CC-0085).

## Notes
- Operator on rule 4: "They test something that is inherently random or flaky and don't justify their existence or maintenance."
- Measured 2026-11-28: 961 world-opening core programs took 15,676 s in a Linux container run. The other 1,133 took 2,845 s.
