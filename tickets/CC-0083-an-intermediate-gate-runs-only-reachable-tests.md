---
spile: ticket
id: CC-0083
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

# CC-0083: An intermediate gate runs only the tests a change can reach

## Summary
A tool builds the call graph from source and selects the tests that a change can reach. Intermediate gates run the affected tests of every tier. The terminal gate before a merge runs everything. The tool also reports module seams. Operator decision of 2026-11-29 (D6).

## User Stories

### As a Contributor, I want an intermediate gate to run only the tests my change can reach
- Given a change to a program or a copybook
- When I run the intermediate gate
- Then it runs the tests of every tier that can reach the change
- And it does not run the others

### As a Contributor, I want the terminal gate to run everything
- Given a branch ready to merge
- When the terminal gate runs
- Then every test of every tier runs

### As a Contributor, I want a change to a central file to run everything
- Given a change to a file that reaches nearly everything
- When the intermediate gate selects tests
- Then it runs every test, by a "runs everything" rule

### As a Contributor, I want to see where the code could be split into modules
- Given the call graph
- When I run the seam report
- Then it lists program groups that have few inbound entry points

## Functional Requirements
- FR-001: A tool builds the call graph from source. It records which programs each test calls, transitively, and which copybooks each program includes.
- FR-002: A change selects the tests that can reach it through the graph.
- FR-003: Central files that reach nearly everything get a "runs everything" rule. A change to one selects every test.
- FR-004: Intermediate gates run the affected tests of every tier. The terminal gate before a merge runs everything.
- FR-005: The tool reports module seams: program groups with few inbound entry points.

## Open questions
- Which files are central, and the threshold for "reaches nearly everything", are not decided.
- What counts as "few" inbound entry points in the seam report is not decided.
- How the graph handles dynamic calls (a program name held in a variable) is not decided.
- Which gate is "intermediate" and how a run picks affected or everything is not specified beyond the above.

## Notes
- Gate data 2026-11-29: the Mac gate took 86 minutes at JOBS=7 under load, 28,802 s summed over 2,958 programs.
