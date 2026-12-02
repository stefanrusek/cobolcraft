---
spile: ticket
id: CC-0088
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-29
relations:
  depends_on: [CC-0084]
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0088: The remaining /test subcommands

## Summary
CC-0084 builds `test run` for block-based tests. This ticket adds the other subcommands of the `/test` command from doc 55 section 4. Operator decision of 2026-11-29 (D9), a follow-up after the test re-leveling.

## User Stories

### As a Contributor, I want the rest of `/test`
- Given a server with tier 2 running
- When I use a `/test` subcommand other than `run`
- Then it behaves as doc 55 section 4 describes

## Functional Requirements
- FR-001: These subcommands of doc 55 §4.1 are implemented: `runmultiple`, `runthese`, `runclosest`, `runthat`, `runfailed`, `verify`, `locate`, `resetclosest`, `resetthese`, `resetthat`, `clearthat`, `clearthese`, `clearall`, `stop`, `pos`, `create`.
- FR-002: The IDE-only subcommands `export`, `exportclosest`, `exportthese` and `exportthat` are listed in doc 55 §4.1 and are not decided here (see Open questions).

## Open questions
- Whether the IDE-only `export` subcommands are built is not decided. Doc 55 says they exist only when `IS_RUNNING_IN_IDE`. CC-0084 makes structure block save write a file, which may cover the need.
- The order of the subcommands is not decided.
