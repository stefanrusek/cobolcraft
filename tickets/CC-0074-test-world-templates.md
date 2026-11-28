---
spile: ticket
id: CC-0074
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch: claude/gate-performance-optimization-6gg3ms
  pr:
---

# CC-0074: Test programs reuse a world template instead of generating the same world again

## Summary
Most real-data test programs open a new standard world with the same settings, and generating that world is nearly all
of their run time (about 222 of 240 seconds of `test_game_event` in the coverage build). The test helpers that open
these worlds keep a world template per set of world settings: the first test program with those settings generates
the world and saves a copy, and later ones copy it and load it (about 3 seconds). The full gate builds its templates
afresh in every run, so world generation is still exercised and covered there; intermediate runs keep them. This is
step 1 of bringing the full gate from over two hours to about thirty minutes. Specification:
`specs/007-test-world-templates/spec.md`.

## User Stories

### As a Contributor, I want the full gate to finish much sooner
- Given the full gate on the operator's machine
- When it runs with world templates
- Then the real-data test programs that share world settings generate their world once per run instead of once each
- And every test program passes, and coverage is complete, as without templates

### As a Contributor, I want to rerun one real-data test program in seconds
- Given a template for that program's world settings left by an earlier intermediate run
- When I run the program again with nothing that affects world generation changed
- Then it opens its world from the template instead of generating it

## Functional Requirements
- FR-001: The requirements of `specs/007-test-world-templates/spec.md` (FR-001 to FR-014).

## Notes
- Measured 2026-11-28 in a Linux container, coverage build of 004-perf-frame: a fresh standard world for `PT-OPEN`
  (seed "1", view distance 2) takes 222 s, 88 % of it chunk generation of the spawn area
  (`WORLDSIM-NEW-WORLD-SPAWN` → `WORLD-CHUNK-LOAD` → `GEN-STANDARD-INSTALL`); loading the same world after
  `CORE-SAVE` takes 3.2 s. Gate data from the operator's machine (M4 Pro, JOBS=6): 2939 test programs, 31239 s of test
  time, core 25331 s of it; about 130 programs of 60 s or more make 21461 s.
- Step 2, a later ticket: whether the tests with random or other seeds need them (or test chunk generation), and
  whether the tests can share one seed.
