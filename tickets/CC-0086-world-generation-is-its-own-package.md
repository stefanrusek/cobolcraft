---
spile: ticket
id: CC-0086
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-29
relations:
  depends_on: [CC-0083]
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0086: World generation is its own package

## Summary
World generation is pulled into its own package or module. Further modules follow where the seam report (CC-0083) shows a clear separation. Operator decision of 2026-11-29 (D9), a follow-up after the test re-leveling.

## User Stories

### As a Contributor, I want world generation in its own package
- Given the world generation programs
- When I build and test them
- Then they form their own package
- And a change outside it does not select the world generation tests

### As a Contributor, I want more modules where the seams are clear
- Given the seam report
- When it shows a group of programs with a clear separation
- Then that group can become its own module

## Functional Requirements
- FR-001: World generation is pulled into its own package or module. This is done first.
- FR-002: Further modules are made where the seam report shows a clear separation.

## Open questions
- The package layout, name and the programs it contains are not decided.
- Which seams count as "clear" is not decided.
- Which seams, besides world generation, become modules is not decided.
