---
spile: ticket
id: CC-0162
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0125]
  supersedes: []
implementation:
  branch: 019-integration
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

> [!NOTE]
> Cause (read in the source, 2026-12-03): the frame clock of the test is simulated, the core's chunk rates are not. The
> chunk feed stops a tick's sends on process CPU time (`core/src/chunk-feed.cob`, `clock()`, `CF-BUDGET-US` 6000,
> `CF-SENDS` 8, at least one chunk a tick), and the generation queue stops on the real clock (`core/src/gen-queue.cob`,
> `FUNCTION CURRENT-DATE`, `GQ-MS-HUNDREDTHS` 1). After the respawn the feed sends the whole view again
> (`CHUNK-FEED-RESET`), one to eight chunks a tick as the build's speed allows. Which of the two budgets binds in each
> build was not measured.
>
> Change (branch `019-integration`): the fixed 60 ticks before `WORLD-CLEAR` are replaced by a wait for 200 chunk rows
> in use (600 ticks at most); one case is added (no frame of that wait lists more uploads than the list holds); no
> expected value changed. Measured, the program run alone: plain build 10 passed, instrumented build 10 passed. With
> the guard as it was before CC-0125 (`CL-UPLOAD-RESERVE` 7 and the row test `- 32`, not committed): plain and
> instrumented both end with `render-list.cob:419: subscript of 'RL-U-SLOT' out of bounds: 4097` (7 passed, 1 failed).
> Logs: `gatefast-logs/integ019/r2/death-*.log`. With only the row test put back to `- 32` and the reserve left at 23
> the table is not overrun by this test's frames (arithmetic: the 84th row ends at 4052); that was not run.

## Source
Found by the gate run on the first integration branch (`019-integration`), handoff `scratchpad/handoffs/integ019-1.md`.
