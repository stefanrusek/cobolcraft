---
spile: ticket
id: CC-0160
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0131, CC-0132, CC-0134]
  supersedes: []
implementation:
  branch: 019-integration
  pr:
---

# CC-0160: Every line of the boat riding code is run by a test

## Summary
The boat work of branch `015-lane-boats` (CC-0131 riding, the dismount location of docs/protocol/44-8 section 16.10,
CC-0134 entity colliders) leaves 85 production lines that no test program runs. The constitution (4.2) asks for every
production line to be run by a test. The lines are in `client/src/riding.cob` (79), `core/src/boat-dismount.cob` (3),
`content/src/motion-entities.cob` (2) and `client/src/entities-replica.cob` (1).

## User Stories

### As a Contributor, I want every line of the boat riding code run by a test, so that the gate of a branch that holds the boats passes its coverage step.
- Given the tree of branch `019-integration`
- When `make cover-changed SINCE=origin/main` runs
- Then it lists no line of `client/src/riding.cob`, `core/src/boat-dismount.cob`, `content/src/motion-entities.cob` or
  `client/src/entities-replica.cob` as never executed

## Functional Requirements
- FR-1: Tests in `client/tests` run the lines of `client/src/riding.cob` listed under Notes, each from a documented
  input of docs/protocol/44-8 section 16 (the boat under water, in flowing water, on land and in the air; the paddle
  counters; the yaw clamp at -105 degrees; the sprint flag of the sent input; Move Vehicle for a vehicle that is not ridden).
- FR-2: Tests run `core/src/boat-dismount.cob` lines 149, 150 and 272, `content/src/motion-entities.cob` lines 40 and 110
  and `client/src/entities-replica.cob` line 551.
- FR-3: A line that no documented input reaches is removed, with the reason recorded in the program header.
- FR-4: Tests in `content/tests` run every line of `content/src/motion-entities.cob`, so that `make gate-content` lists
  no line of it.

## Notes
> [!NOTE]
> Current behaviour (branch `019-integration` at 1c4d340b, 2026-12-03, `make cover-changed SINCE=origin/main JOBS=3`,
> log `gatefast-logs/integ019/p1/cover.log`): passed 145528, failed 3, 85 uncovered changed lines.
> `client/src/riding.cob`: 57, 184, 190, 261, 264, 270 to 272, 275 to 277, 326, 347 to 363, 369 to 390, 394 to 396, 399,
> 422 to 428, 430, 431, 440, 442, 443, 472, 486, 497, 546, 624, 667, 755 to 759, 794 (among them the whole of
> `RIDE-LEVEL-ABOVE`). `core/src/boat-dismount.cob`: 149, 150, 272. `content/src/motion-entities.cob`: 40, 110.
> `client/src/entities-replica.cob`: 551. `git blame` gives every one of these lines to a commit of `015-lane-boats`
> (690233b2, 421b31b1, 7fb8f94e, df175dd0).

> [!NOTE]
> `make gate-content` on `019-integration` at 82e71ada (log `gatefast-logs/integ019/p2/gate-content.log`): passed 7430,
> failed 0, 41 uncovered lines, all in `content/src/motion-entities.cob` (the content package's own tests do not call
> it; the client and core tests run all of it but lines 40 and 110). `make gate-client` at the same head: 201 uncovered
> lines, the 80 client lines above and 121 lines of `sp-proc.cob`, `sp-host.cob`, `screens/connecting.cob` and
> `screenshot.cob` that `make gate-client` also lists on origin/main (72ccdb8e).

> [!NOTE]
> `make gate-core` at 82e71ada (log `gatefast-logs/integ019/p2/gate-core.log`): passed 41934, failed 0; of this
> ticket's files it lists `core/src/boat-dismount.cob` lines 149, 150, 240 and 272 (line 240 is run only by tests
> outside the core package).

> [!NOTE]
> Tests added on `019-integration` (2026-12-03): `client/tests/test_cc0160_ride_cover.cob` (db76a55d; 31 cases, the 79
> lines of `riding.cob` and `entities-replica.cob` line 551), `core/tests/test_cc0160_boat_cover.cob` (73b91693; 6 cases,
> `boat-dismount.cob` lines 149, 150, 240, 272), `content/tests/test_cc0160_entity_colliders.cob` (fcf1dc6b; 64 cases,
> the 41 lines of `motion-entities.cob` in the content package, lines 40 and 110 among them). No production line was
> removed and none was left for want of a documented behaviour. Measured at 90e4e76a: `make cover-changed
> SINCE=origin/main JOBS=3` (log `gatefast-logs/integ019/r2/close/cover.log`): passed 145700, failed 1
> (`test_render_list_digest`), 0 uncovered changed lines.

## Source
Found by the gate run on the first integration branch (`019-integration`), handoff `scratchpad/handoffs/integ019-1.md`.
