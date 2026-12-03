---
spile: ticket
id: CC-0162
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0125]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0162: The death frames test does not depend on how fast the machine is

## Summary
`client/tests/acc_cc0125_death_frames.cob` builds a fixed number of frames after the respawn (400 frames and 60 ticks)
and then needs 85 or more chunk rows still to be freed one frame after `WORLD-CLEAR`. How many rows the replica holds
at that point depends on how many chunks arrived in real time, so the case passes in the plain build and fails in the
instrumented build of the gate.

## User Stories

### As a Contributor, I want the death frames test to reach its starting state on any machine and in any build, so that the gate's result for CC-0125 says something about the render list and nothing about the machine's speed.
- Given the instrumented build of `make gate` or `make cover-changed`
- When `acc_cc0125_death_frames` runs
- Then the case "Given the replica was emptied again and one frame freed rows, 85 or more rows are still to be freed" passes

## Functional Requirements
- FR-1: The test reaches the state its last two parts need (enough chunk rows in use before `WORLD-CLEAR`) by a
  condition on the replica, not by a fixed count of frames.
- FR-2: No expected value of the test changes.

## Notes
> [!NOTE]
> Current behaviour (branch `019-integration`, 2026-12-03, a temporary copy of the test that printed its counters):
> plain build, run alone: 209 of 225 rows in use before `WORLD-CLEAR`, 125 rows still to be freed after one frame, 9
> cases pass. Instrumented build (`build/coverage`), run alone with a load average of 29 from other sessions' test
> runs: 142 rows in use, 58 still to be freed, the case fails. The case failed in every instrumented run of the day:
> `make cover-changed` at 1c4d340b (`gatefast-logs/integ019/p1/cover.log`), `make gate` and `make gate-client` at
> 82e71ada (`gatefast-logs/integ019/p2/`), each time also in the runner's rerun of the program alone. Whether it
> passes instrumented on `014-lane-deathcrash` alone, or on a machine without other load, was not measured.

## Source
Found by the gate run on the first integration branch (`019-integration`), handoff `scratchpad/handoffs/integ019-1.md`.
