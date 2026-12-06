---
spile: ticket
id: CC-0205
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0173]
  supersedes: []
implementation:
  branch: 029-lane-arrival
  pr:
---

# CC-0205: The arrival chunk of a teleport comes first

## Summary
After a teleport or a change of dimension in a single-player world (by command, end portal, end gateway, nether
portal, respawn), the chunk under the arrival point and its eight neighbours are generated or read from the save,
sent, meshed and drawn before any other chunk. Requests for chunks around the place the player left are dropped. The
rest of the view fills afterwards as before. This is the teleport story of CC-0173.

## User Stories

### As a Player, I want the place I teleport to to appear before anything else, so that I can tell the teleport worked

- Given a single-player world whose view is still filling
- When I teleport to a place whose chunks were never generated
- Then the first chunk generated, the first chunk sent and the first chunk meshed after the teleport is the chunk
  under the arrival point, and the next eight are its neighbours

### As a Player, I want a place I have been to before to appear from the save at once, so that a return is quick

- Given a single-player world and a chunk at the arrival point that is in the save and not loaded
- When I teleport there
- Then the chunk is read from the save inside the teleport and sent in the next tick, and no worker generates it

### As a Player, I want to stand in the End soon after I enter it, so that the dimension change does not look stuck

- Given a single-player world
- When I enter the End, or teleport within it by more than one chunk
- Then the server sends the arrival chunk first and the rest of the view over the following ticks, and it keeps
  ticking while the view fills

## Functional Requirements
- A teleport is a change of dimension, or a move of the view centre by more than one chunk in one tick
  (`CHUNKS-INITIAL-BATCH`, `CHUNKS-FOLLOW`). Both call `CHUNK-FEED-ARRIVE`.
- `GEN-QUEUE-PURGE` drops every queued request, the stepped job and every busy worker whose chunk is outside the view
  square plus one ring of every fed player. It does nothing while the spawn area is being prepared. A move of two
  chunks keeps the requests that are still in the view.
- `CHUNK-FEED-ARRIVE` queues the first `CF-LOOKS` unsent and unloaded chunks of the new view, nearest first, and runs
  the generation queue once inside the teleport, so the workers start on the arrival chunk and its ring in the same
  tick.
- A queued chunk that the save holds (`PERSIST-CHUNK-SAVED`, `REGION-HAS`) is read from the save by the queue
  (`GEN-QUEUE-SAVED`, `WORLD-CHUNK-LOAD-SAVED`), `GQ-SAVED-BUDGET` a tick, and never given to a generation worker. An
  entry of the save that cannot be read is generated.
- While a queued or running request is within one chunk of a fed player's centre (`GQ-ARRIVAL`,
  `GEN-QUEUE-ARRIVAL`), the generation pool is `GQ-LOAD-WORKERS` workers instead of the standing pool; it returns to
  the standing pool when the arrival square is done.
- The End is fed by the chunk feed and the generation queue like the Overworld and the Nether, instead of being made
  whole inside the dimension change. An End chunk is sent when its eight neighbours are loaded, as in the Nether.
- The client's mesh queue (`MESH-DIRTY`) takes never meshed sections nearest to the player first; it is unchanged, and
  `client/tests/test_arrival_mesh.cob` holds that order.
- `CF-SENDS`, `CF-BUDGET-US`, `CF-LOOKS`, `CL-MESH-BUDGET-US` and `CL-MESH-CREDIT-US` are unchanged.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-03 in the release build of 019-integration: "teleporting into new chunks take so
> long that you think it didn't work". And on 2026-12-03, night: "Since there is a bit of teleporting going on quick
> generating or loading the target chunk would make the game feel more responsive."

### Measured
Release build, default (child-process) host, scripted runs in a window, render distance 12, one run of each case. The
teleport command ran at frame 2400 (41 s after the start), while the view of the place before was still filling. Times
are seconds after the command. The machine has 14 processors and was shared with other builds and test runs; the load
average (1 minute) of each run is in the table. Before is 019-integration at c11d1881; after is this branch at
3c9fcc80. Traces and the analysis script are in `/Users/stefanrusek/Code/gatefast-logs/arrival/`.

| Case | Build | Load | Arrival chunk given to a worker | generated or loaded | sent | held by the client | first mesh | drawn | 3 x 3 meshed |
|---|---|---|---|---|---|---|---|---|---|
| Overworld, `tp` to 3000 150 3000, never generated | before | 17 to 28 | 0.813 | 2.214 | 2.214 | 2.239 | 2.243 | 2.272 | 4.345 |
| | after | 9 to 10 | 0.012 | 1.564 | 1.578 | 1.603 | 1.617 | 1.643 | 2.490 |
| Same place, second visit (2 of the 9 chunks in the save) | before | 15 to 28 | 0.521 | 2.028 | 2.028 | 2.058 | 2.060 | 2.096 | 4.250 |
| | after | 10 to 13 | 0.032 | 1.664 | 1.664 | 1.685 | 1.728 | 1.754 | 1.886 |
| A chunk of the save in that ring (186,187) | before | 15 to 28 | 0.945 | 2.544 | 2.545 | 2.572 | 2.577 | | |
| | after | 10 to 13 | none | 0.028 | 0.427 | 0.541 | 0.559 | | |
| Enter the End at 0 80 0 | before | 18 to 23 | none | 0.080 | not traced | 17.735 | 18.969 | 19.011 | 18.979 |
| | after | 13 to 21 | none | not traced | 0.455 | 0.468 | 0.469 | 0.483 | 1.898 |
| Enter the End at 1500 80 0 | before | 38 to 54 | none | 0.068 | not traced | 49.371 | 51.062 | 51.123 | 51.073 |
| | after | 11 to 21 | none | 0.067 | 0.423 | 0.434 | 0.435 | 0.450 | 1.290 |
| Enter the Nether at 0 80 0 | before | 27 to 28 | none | 0.135 | 1.736 | 1.764 | 1.766 | 1.778 | 3.548 |
| | after | 11 to 12 | 0.012 | 0.192 | 0.753 | 0.772 | 0.773 | 0.786 | 1.790 |

Frames and server ticks a second, from the command to 10 s after it (the 10 s before the command in brackets):

| Case | Build | Frames | Ticks | Longest tick after the command |
|---|---|---|---|---|
| Overworld, never generated | before | 58.8 (57.9) | 17.6 (18.8) | 62 ms |
| | after | 59.0 (57.8) | 18.2 (17.8) | 47 ms |
| Overworld, second visit | before | 58.6 (59.3) | 18.3 (18.2) | 82 ms |
| | after | 58.8 (59.7) | 16.9 (10.4) | 74 ms |
| Enter the End at 0 80 0 | before | 59.1 (59.8), later one gap of 1278 ms | no tick for 17.7 s (19.6) | |
| | after | 57.9 (59.0), longest gap 124 ms | 13.5 (17.8) | 367 ms |
| Enter the End at 1500 80 0 | before | 59.6 (58.5), later one gap of 1755 ms | no tick for 49 s (17.8) | |
| | after | 59.3 (59.8) | 12.7 (16.3) | 354 ms |
| Enter the Nether | before | 58.0 (59.5) | 17.3 (17.6) | 260 ms |
| | after | 58.3 (59.9) | 18.6 (19.1) | 202 ms |

What held the arrival chunk back before, in the order of the trace:
- The old view was written and released (`CHUNKS-UNLOAD`) before the feed looked at the new centre: the first request
  for a chunk of the arrival came 0.597 s after the command. After: 0.007 s.
- The four workers were busy with requests around the old position: the arrival chunk was given to a worker at
  0.813 s. After: 0.012 s, with its ring on the other workers in the same tick.
- A chunk of the save was generated by a worker first and replaced by the save's copy afterwards.
- The End's whole view (625 chunks at render distance 12) was generated and sent inside the dimension change.
- The generation of one Overworld chunk by a worker took 1.3 to 1.6 s at these loads, before and after. It is the
  larger part of what remains and is left as it is (CC-0173).
- End chunks are generated inside the server's tick by the stepped job, not by the workers. While the End view filled
  after the entry the server ran 13.5 and 12.7 ticks a second over the first 10 s (17.8 and 16.3 before the command),
  with a longest tick of 367 ms; before, it ran no tick until the whole view was made.
- The old view is still written and released inside the teleport, after the arrival is queued: the client received
  the Player Position of the Overworld teleport 0.619 s after the command before and 0.797 s after it now (CC-0206).
- The order of the feed, the pick order of the queue and the client's mesh order were arrival-first before; from a
  chunk held by the client to its first mesh took 3 to 43 ms, and a frame followed within 35 ms.

The larger pool was measured apart from the rest (same cases, this branch at a8e11029 without it, load 13 to 22): the
3 x 3 of the Overworld teleport was meshed by 3.745 s with four workers and by 2.490 s with eight; ticks 17.0 a second
with four, 18.2 with eight; frames 58.7 and 59.0.

Not measured: more than one run of a case; an idle machine; a teleport by end gateway, nether portal or respawn in the
release build (they go through the same two calls; the tests cover the command and the dimension switch).

### Tests
- `core/tests/test_arrival_first.cob`: 12 cases at first, on 019-integration at c11d1881 passed 4 failed 8; 21 cases
  now, passed 21 failed 0.
- `core/tests/test_arrival_end.cob`: 8 cases at first, on c11d1881 passed 1 failed 7; 10 cases now, passed 10
  failed 0.
- `client/tests/test_arrival_mesh.cob`: passed 3 failed 0 at its first run; the client's order was arrival-first
  before this ticket.
- Pictures of scripted runs of this branch: `/Users/stefanrusek/Code/gatefast-logs/arrival/shots/`
  `fixed-end-entry-0.75s-after.png` (the End, 45 frames after the command) and `fixed-overworld-tp-4.0s-after.png`
  (the Overworld teleport, 240 frames after the command).
