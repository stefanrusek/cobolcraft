---
spile: ticket
id: CC-0084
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

# CC-0084: In-game tests run from test blocks on one server and one superflat world

## Summary
Tier 2 tests (tier 2 of the four tiers in CC-0081) start one dedicated server on a new superflat world and drive it through its console. A test is a `test_instance` JSON file and a structure template `.nbt` file, both committed to the repo. A test runs with `/execute positioned <x> <y> <z> run test run <id>`. This ticket is the first version: block-based tests only. Operator decision of 2026-11-29 (D5). Reference: `docs/protocol/55-game-test-framework.md` (§4, §5, §6) and `docs/protocol/31-block-entities-6-command-structure-jigsaw-test.md` §9.

## User Stories

### As a Contributor, I want many tests to run in one server process
- Given the tier 2 harness
- When it runs
- Then it starts the dedicated server on a new superflat world and drives it through the console
- And each test runs by `/execute positioned <x> <y> <z> run test run <id>`
- And results appear on the console

### As a Contributor, I want to build a test area in a world and commit it
- Given an area built in a world
- When I save it with a structure block
- Then the structure file is written to disk and committed as a `.nbt` template next to a `test_instance` JSON file

### As a Contributor, I want to check a template as text
- Given a `.nbt` template
- When I run the printing tool on it
- Then it prints the template as text so I can check a change

### As a Contributor, I want the server to exit cleanly
- Given a tier 2 run
- When the tests finish
- Then the server exits cleanly and coverage data is written

## Functional Requirements
- FR-001: The harness starts the dedicated server on a new superflat world and drives it through its console. One server process runs many tests.
- FR-002: A test is a `test_instance` JSON file plus a structure template `.nbt` file. Both are committed to the repo.
- FR-003: Structure block save writes the file. Today it does not (be-31-6.cob, "save without writing the file"). This is in scope.
- FR-004: `/test` implements `test run` for block-based tests, from doc 55. Today `/test` has only a help entry (`core/src/cmd-tree-std.cob`, `BR-DOC-FILL`) and no runner. Results go to the console.
- FR-005: Tests run with `/execute positioned <x> <y> <z> run test run <id>`.
- FR-006: Test blocks log to the console. The modes start, log, fail and accept exist in be-31-6.cob.
- FR-007: A tool prints a `.nbt` template as text.
- FR-008: The server exits cleanly so coverage data is written.
- FR-009: A dev-only `/player` command is added when a test needs a player. It is modelled on the public command documentation of the Carpet mod. It makes a fake server-side player that can spawn, use, attack, look and move.
- FR-010: A dev-only console channel that prints internal values is allowed only where the game itself cannot show the result. Commands, test blocks and chat or console come first.
- FR-011: The other `/test` subcommands are not part of this ticket (CC-0088).

## Open questions
- Tests share one world, so per-world state can make them interfere: mob cap, weather and time. Doc 55 batches and environments handle time and weather. Mob-cap tests may need their own batch or stay in tier 4. This is a known risk, not a decision.
- FR-009 is conditional ("when a test needs a player"). No test in this ticket is known to need one, so it is not decided whether `/player` is built in this ticket.
- The format of the console channel of FR-010 and how it is gated as dev-only are not decided.
- Where the test files live in the repo is not decided.

## Notes
- Test block behaviour: `docs/protocol/31-block-entities-6-command-structure-jigsaw-test.md` §9. `trigger()` for the log, fail and accept modes is called by the runner (doc 55 §6).
