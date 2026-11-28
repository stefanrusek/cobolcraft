---
spile: ticket
id: CC-0073
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: []
  relates_to: [CC-0026, CC-0054, CC-0066]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0073: Joining a single-player world has no stalled frame while the client builds its block shape tables

## Summary
When single-player runs the world in a child process, the client builds its block shape tables without holding up a frame, so the second around the join is no slower than with the in-process host (CC-0026 FR-002: process mode is no noticeable change).

## User Stories

### As a Player, I want the world to appear without a hitch
- Given single-player with the world in a child process (the default)
- When the client joins and the first world frame is drawn
- Then no frame around the join waits for the block shape tables to be built
- And the slowest second around the join is no slower than with `CC_SP_PROCESS=0` on the same machine

## Functional Requirements
- FR-001: the block shape tables of the client process are built before the first world frame without one long frame (while the loading screen shows, or spread over frames).
- FR-002: the measurement of CC-0026 (slowest of the 3 seconds around the join, both modes, vsync) is repeated on the M1 MacBook Air and on the Mac mini and recorded here.
- FR-003 (operator, 2026-11-28): vanilla Minecraft shows a loading screen before the title screen, which is a good place to put this loading; part of that screen is likely to be built during the lighting work (CC-0066 to CC-0072).

## Notes
> [!NOTE]
> Current behaviour (004-perf-frame, release build, measured 2026-11-27 and 2026-11-28). M1 MacBook Air, vsync, slowest of the 3 seconds around the join: child process 17.9 / 11.7 / 9.8 fps, in process 41.3 / 41.3 / 39.4 fps. Mac mini (M4 Pro): child process 12.3 / 19.5 / 29.2, in process 12.3 / 4.8 / 5.4. Cause, from a 1 ms `sample` of the client's main thread over the join on the mini: 510 samples in `DIMFX-PORTAL-INSIDE` > `STATE-TABLES-ENSURE` > `STATE-TABLES-BUILD` (`client/src/state-tables.cob:116`), 416 of them in `BSH-BUILD` (`content/src/block-shapes.cob:709`), called from the first client tick in play (`client/src/loop.cob:283`); in the statistics second of the join the clienttick phase was 25.90 ms a frame (second run 16.31). The tables are built once per process: with the in-process host the core builds them in `CORE-WORLD-OPEN` (`core/src/block-props.cob:761`) before the first frame; with the child process the client builds them itself in one frame. The client's content set is known only at Finish Configuration (`WT16-FINISH` resets `ST-READY`), so moving the build there keeps the same long frame at the same moment. Logs: `/Users/stefanrusek/Code/gatefast-logs/perfround/t3/`.
