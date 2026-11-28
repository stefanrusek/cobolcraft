---
spile: ticket
id: CC-0026
type: feature
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-23
relations:
  depends_on: []
  relates_to: [CC-0001, CC-0002]
  supersedes: []
implementation:
  branch: 004-perf-frame
  pr: https://github.com/stefanrusek/cobolcraft/pull/8
---

# CC-0026: The single-player world runs in a second process

## Summary

The client spawns cobolcraft-server --hosted as a child process and joins it over loopback, so the core ticks run on
another processor core while the client renders. This is the default; CC_SP_PROCESS=0 selects the in-process host (FR-003).

## User Stories

### As a Player, I want the window to keep its frame rate while the world is busy

- Given a single-player world in process mode, when the core is busy, then the client's frame loop is not held up by
  core ticks.
- Given process mode, when I quit, the child saves and ends; when the client is killed, the child saves and ends; when
  no server program exists, the client falls back to the in-process host without a fatal error.

### As a Player, I want Open to Others and pause to work in process mode

- Given a world in process mode, when I pause, then the child's clock stops; when I open the world to others, then a
  guest joins.

### As a Player, I want single-player to feel the same whichever way the world is hosted

- Given the same world opened once in the in-process host and once in process mode, when I create or open it, play,
  pause, open it to others, save and quit, then I notice no difference: the same screens in the same order, no extra
  window, terminal line or system prompt, the same world content and saved files, and no added wait or input delay that
  I can notice.

## Functional Requirements

- FR-001: The design of docs/design/singleplayer-process.md holds: spawn glue in the shim (cc_wk_proc_*), server
  --hosted with a handshake and control channel on its pipes, client SPP-* programs.

- FR-002 (operator, 2026-11-26): process mode is no noticeable change for the Player. Checked by the same acceptance
  scenarios run in both modes with the same expected results, by measured numbers set side by side for both modes (time
  from choosing the world to the first world frame, frame statistics while chunks load and once settled, time to quit),
  and by the operator playing it. A difference that a Player can notice is a defect of this ticket.

- FR-003 (operator, 2026-11-28): the child process mode is the default for single-player worlds. `CC_SP_PROCESS=0`
  selects the in-process host; unset or `1` selects the child process. When the server program cannot be found or
  started the world runs in the in-process host.

## State at the end of the polish run (2026-11-23)

- Built on branch 002-lane-spproc (tip ef9798f3, five commits, none on origin; lane ids T60200-T60399): 9b08072b the
  design note and the call inventory; 0289bb95 spawn glue, the hosted server role, client SPP-*, convergence test;
  7ecff061 and 28b02dff control, failure and unit tests, a hosted tick cap and a process-mode frame bench
  (tests/convergence/bench_spproc_frame.cob); ef9798f3 lane file. An uncommitted edit of client/tests/test_sp_proc.cob
  is in /Users/stefanrusek/Code/cobolcraft-spproc.
- Left: merge, re-gate (shim, contract and ABI gates apply), read the frame bench numbers and have the operator decide
  whether process mode should become the default; nothing here changes the default.

## 2026-11-26

- Taken up on the operator's word while measuring CC-0054: the core tick is 2.9 to 5.3 ms of the client's frame on an M1
  Air once settled and 6.4 to 12.8 ms while chunks load (CC-0054 notes). Branch 002-lane-spproc is merged into
  004-perf-frame for this; the default stays the in-process host until the operator decides.
- Merged 002-lane-spproc into 004-perf-frame (one conflict, client/src/sp-host.cob). Adapted to main: the stop command is
  no command of a hosted world, so `@stop-requested` is removed and acc_spproc_control SPC-6 expects the world to run on;
  the pause screens of main (book, command block, form) pause the child too.
- Gates on 004-perf-frame (debug, JOBS=6, FPFAST=1): the lane's tests pass (83 cases). `make gate`, first run: 143242
  passed, 41 failed, the real jar and Faithful zip missing from the worktree (tmp/). Second run with tmp/ linked: 143439
  passed, 1 failed, acc_f2us2_world_type (in-process host; the crash of CC-0048, `DM-MIN-Y` subscript 0 in the mob tick),
  which passes 3 of 3 alone in the plain debug build and 1 of 4 in the instrumented one. Coverage: 0 uncovered lines of
  1105 objects; lint and the tools tests pass.
- bench_spproc_frame (debug build, village, view 4, 300 frames), client CPU per frame in microseconds: in process mean
  14922, median 14025, p99 20442; child process mean 5726, median 5348, p99 6690.

## Measurements 2026-11-26: both modes side by side (FR-002)

- Build: release (`make build RELEASE=1 JOBS=6`), commit b47e077d, branch 004-perf-frame. Machine: Mac mini, Apple M4 Pro, 48 GB,
  macOS 26.5, window on a 60 Hz display. The machine was not idle: load average before the runs 5.2 to 7.3 (statistics runs) and 8.3 to
  10.0 (quit runs); other programs of the desktop were using processor time.
- Server program in process mode: `build/release/bin/cobolcraft-server --hosted`, seen in `ps` as the client's child
  (`CC_SERVER_BIN` unset: the directory of the running executable, `cc_wk_self_dir`).
- Method: the standard world of `gatefast-logs/perfround/ka-server-saves` copied into a fresh game directory for every run, opened
  with `--world world`, no camera option (the spawn view; the settled screenshots of both modes show the same view), view distance of the
  defaults, `CC_GPU_STATS=1`, every output line stamped with the time. Three runs per mode and present mode, modes alternating, 200 s
  each, then the window's close button pressed through System Events. Times count from the start of the client process. The first world
  frame is bracketed by two statistics lines one second apart (the last with one draw a frame and the first with more); a finer value
  needs a line printed at the first world frame, which does not exist. "Settled" starts after the last second with more than 9 mesh
  uploads a frame (7 a frame is the floor). Values are the three runs in order. Scripts and logs: `gatefast-logs/perfround/t2/`
  (`run.sh`, `an.py`, `tab.py`).

| | in process, vsync | child process, vsync | in process, immediate | child process, immediate |
|---|---|---|---|---|
| first statistics line (first second of frames ends), s | 7.08 / 7.56 / 7.45 | 4.99 / 5.02 / 4.96 | 7.46 / 7.42 / 7.59 | 4.94 / 5.04 / 5.03 |
| console line "Perf joined", s | 19.71 / 20.00 / 19.82 | 21.28 / 21.46 / 20.75 | 19.95 / 19.16 / 20.11 | 20.58 / 21.02 / 21.27 |
| first world frame between, s | 19.18-20.48 / 19.77-20.82 / 19.61-20.73 | 21.28-22.29 / 21.46-22.46 / 20.75-21.76 | 19.51-20.64 / 19.63-20.65 / 19.66-20.82 | 20.58-21.59 / 21.13-22.15 / 21.27-22.28 |
| fps of the three seconds around the join, slowest | 12.3 / 4.8 / 5.4 | 12.3 / 19.5 / 29.2 | 15.0 / 24.4 / 14.7 | 49.4 / 14.0 / 20.4 |
| load-in, first world frame to settled, s | 114.9 / 117.5 / 113.6 | 115.1 / 112.1 / 113.3 | 106.4 / 109.7 / 107.3 | 101.7 / 104.8 / 104.9 |
| load-in fps after the join, minimum | 30.6 / 27.3 / 30.0 | 52.9 / 49.5 / 51.3 | 27.9 / 37.9 / 28.4 | 57.8 / 60.4 / 60.7 |
| load-in fps after the join, median | 54.0 / 54.1 / 54.0 | 59.9 / 60.0 / 60.0 | 68.7 / 74.6 / 75.7 | 98.6 / 94.6 / 97.7 |
| load-in seconds below 50 fps | 28 / 25 / 33 | 0 / 1 / 0 | 7 / 6 / 5 | 0 / 0 / 0 |
| load-in client ms a frame (app), median | 13.83 / 13.42 / 14.53 | 10.27 / 10.12 / 9.99 | 13.76 / 12.33 / 12.11 | 8.88 / 9.60 / 9.03 |
| load-in phases, median ms a frame: coretick | 3.33 / 3.33 / 3.95 | none | 3.20 / 2.67 / 2.29 | none |
| load-in phases: world / rlist / net | 6.46 2.41 0.51 / 6.49 2.17 0.50 / 6.51 2.65 0.52 | 6.41 2.45 0.48 / 6.38 2.20 0.49 / 6.40 2.14 0.47 | 6.45 2.63 0.47 / 6.33 2.29 0.38 / 6.34 2.45 0.40 | 6.07 1.91 0.29 / 6.10 2.45 0.31 / 6.10 2.01 0.30 |
| settled fps, minimum | 59.0 / 59.0 / 58.0 | 58.9 / 59.0 / 58.9 | 99.1 / 104.6 / 103.7 | 108.2 / 107.5 / 109.8 |
| settled fps, median | 60.0 / 60.0 / 60.0 | 60.0 / 60.0 / 60.0 | 119.5 / 119.5 / 119.0 | 119.5 / 119.7 / 119.5 |
| settled client ms a frame (app), median | 5.46 / 4.77 / 5.75 | 3.93 / 3.44 / 3.76 | 4.67 / 4.00 / 3.87 | 3.11 / 3.43 / 3.17 |
| settled phases, median ms a frame: coretick | 1.62 / 1.42 / 2.00 | none | 1.06 / 0.77 / 0.65 | none |
| settled phases: rlist / submit / ui / world | 2.53 0.53 0.17 0.15 / 2.25 0.50 0.17 0.15 / 2.62 0.52 0.17 0.15 | 2.73 0.54 0.17 0.15 / 2.29 0.51 0.17 0.16 / 2.52 0.52 0.17 0.16 | 2.71 0.34 0.16 0.13 / 2.41 0.33 0.16 0.13 / 2.40 0.34 0.16 0.13 | 2.29 0.33 0.17 0.13 / 2.57 0.35 0.16 0.13 / 2.32 0.33 0.17 0.13 |
| settled GPU ms a frame, median | 5.34 / 5.01 / 4.77 | 5.94 / 5.03 / 4.67 | 3.30 / 3.44 / 3.48 | 3.46 / 3.39 / 3.56 |
| resident memory settled, MB: client | 1652 / 1667 / 1658 | 1446 / 1439 / 1450 | 1637 / 1632 / 1636 | 1416 / 1417 / 1416 |
| resident memory: server child | none | 239 / 239 / 238 | none | 235 / 240 / 236 |
| resident memory: 4 generation workers | 191 / 185 / 186 | 179 / 179 / 184 | 191 / 188 / 186 | 180 / 178 / 186 |
| resident memory: all processes | 1843 / 1853 / 1844 | 1863 / 1857 / 1871 | 1828 / 1820 / 1822 | 1832 / 1834 / 1838 |
| CPU settled (`top`, 1 s sample), %: client | 24.2 / 22.9 / 24.9 | 18.5 / 17.4 / 18.4 | 40.8 / 36.5 / 35.8 | 31.4 / 32.8 / 32.2 |
| CPU settled: server child (workers 0.0 in every run) | none | 5.2 / 5.9 / 6.6 | none | 6.3 / 6.1 / 4.5 |
| close button pressed to all processes gone, ms | 2228 / 2171 / 2076 | 2068 / 2062 / 2064 | 2144 / 2241 / 2133 | 2066 / 2065 / 2034 |

- Quit, exact (vsync, `--screenshot-after-frames 8400 --screenshot-then-exit`, the same `CL-QUIT` path as the close button; from the
  "screenshot: Saved" line to the client, the child and the workers gone): in process 2052 / 2046 / 2056 ms, child process 2068 / 2046 /
  2031 ms. Frame 8400 was reached 160.4 / 158.6 / 160.1 s after the start in process and 145.8 / 146.2 / 146.1 s with the child process.
- Quit while the world still loads (one run each, the same option at an early frame; time of the screenshot after the start, then quit
  to all gone): frame 2: in process 6.9 s, 66 ms; child process 4.0 s, 1990 ms. Frame 30: 6.7 s, 55 ms; 4.4 s, 1618 ms. Frame 200:
  9.7 s, 47 ms; 7.5 s, 54 ms. Frame 600: 16.6 s, 108 ms; 14.1 s, 54 ms.
- Screens: both modes show the same "Loading terrain..." screen with the bar and the grid from their first frame and the same world
  view once settled. At frame 2 the bar is at about 6 % in process and empty with the child process (frame 2 comes 2.9 s sooner there);
  at frame 200 and 600 the bar is further along in process (the frames come later).
- Terminal: both modes print "language: 2 lang files, no problem" and "Perf joined". Only the child process mode prints 30 lines
  `ERROR registry: minecraft:<registry>: an entry does not decode, or has no Data` at the join (6.6 s after the start) and, at quit,
  "Stopping: saving world and disconnecting players", "Perf left" and "Stopped". In process prints none of these when the window
  closes.
- The 30 registry lines: `REGISTRY-PACKET-BUILD` (core/src/registries.cob) sends a standard world's entries with Data present, and
  writes network NBT only for `minecraft:worldgen/biome` and `minecraft:dimension_type`; the Data of the other 30 synchronised
  registries is the JSON text of the vanilla-data pack. A raw client with an empty Select Known Packs reply against the release
  dedicated server on the same world received the same bytes (`t2/regprobe.py`, `t2/ded/probe.txt`: 30 registries whose first entry
  starts with `{` or `[`). The client's content set (`CONTENT-CLIENT-REGISTRY-ADD`, called by `WT16-ADD` on a network game connection
  only) rejects each such packet and prints the line; a memory connection never calls it, which is why in process is silent. No client
  program reads those 30 registries from the content set. `REGISTRY-READ` (the client's own reader, both modes) reads
  `minecraft:painting_variant` as NBT from the same packet, so by the code it gets no painting sizes from a standard world in either mode (read in the code, not observed in a run). No code
  was changed for this.

## Measurements 2026-11-27: both modes side by side on the M1 MacBook Air (FR-002)
Apple M1, 8 GB, macOS 26.5, release build of 7b89d74d, the operator's save "New World" (fresh copy per run, player at 9.92 67 72.91), view distance 8, three runs per cell, modes alternating, load average 1.6 to 5.0 before the runs. Definitions as in the section above. Logs on the Air: `/Users/stefanrusek/cc-bench-004/` (`table.md` has every row).

| (three runs each) | in process, vsync | child process, vsync | in process, immediate | child process, immediate |
|---|---|---|---|---|
| first statistics second, s | 10.18 / 10.60 / 10.41 | 6.54 / 6.68 / 6.84 | 10.51 / 10.66 / 10.54 | 6.83 / 6.87 / 6.76 |
| "joined" line, s | 25.1 / 25.4 / 25.3 | 25.9 / 25.8 / 25.9 | 28.5 / 28.7 / 28.2 | 30.1 / 30.0 / 30.4 |
| slowest of the 3 seconds around join, fps | 41.3 / 41.3 / 39.4 | 17.9 / 11.7 / 9.8 | 205 / 220 / 242 | 131 / 88 / 196 |
| load-in duration, s | 101.7 / 99.7 / 100.7 | 94.1 / 93.2 / 96.1 | 92.5 / 95.0 / 98.0 | 91.9 / 92.9 / 96.1 |
| load-in fps, minimum | 15.3 / 21.4 / 19.8 | 47.5 / 45.0 / 46.0 | 25.9 / 19.9 / 21.8 | 59.8 / 56.6 / 61.0 |
| load-in fps, median | 44.2 / 46.0 / 45.9 | 57.6 / 57.0 / 57.0 | 54.7 / 52.2 / 50.9 | 81.0 / 74.4 / 77.1 |
| load-in seconds below 50 fps | 79 / 67 / 70 | 2 / 1 / 2 | 24 / 31 / 44 | 0 / 0 / 0 |
| load-in app ms/frame, median | 20.50 / 19.59 / 19.05 | 12.82 / 12.93 / 12.85 | 17.45 / 18.20 / 18.82 | 11.68 / 12.83 / 12.09 |
| settled fps, minimum | 54.1 / 54.1 / 54.1 | 59.0 / 56.1 / 51.1 | 123.5 / 94.6 / 116.7 | 104.9 / 119.7 / 104.6 |
| settled fps, median | 60.0 / 60.0 / 60.0 | 60.0 / 60.0 / 60.0 | 135.5 / 124.2 / 136.4 | 155.6 / 145.2 / 144.4 |
| settled app ms/frame | 10.23 / 9.89 / 9.69 | 6.52 / 6.15 / 6.15 | 6.02 / 6.80 / 6.04 | 4.88 / 5.55 / 5.57 |
| settled coretick ms/frame | 3.30 / 3.19 / 2.93 | none | 1.24 / 1.48 / 1.34 | none |
| settled GPU ms/frame | 7.27 / 7.50 / 7.66 | 7.65 / 7.40 / 7.38 | 4.32 / 4.46 / 4.42 | 4.55 / 4.46 / 4.50 |
| memory by top, client | 1513M / 1524M / 1506M | 1258M / 1302M / 1281M | 1467M / 1477M / 1489M | 1269M / 1240M / 1275M |
| memory by top, server child | none | 230M / 230M / 232M | none | 230M / 229M / 231M |
| CPU % settled, client | 45.7 / 46.2 / 45.7 | 30.7 / 33.4 / 32.6 | 73.1 / 71.5 / 72.9 | 72.2 / 72.7 / 71.6 |
| CPU % settled, server child | none | 11.4 / 10.6 / 12.7 | none | 11.8 / 13.3 / 12.9 |
| quit after full load, ms | 465 / 498 / 575 | 489 / 527 / 468 | 562 / 547 / 532 | 569 / 574 / 527 |

Quit at frame 2 (vsync, one run per mode, repeated once): in process 382 and 380 ms, child process 3974 and 3989 ms. Terminal: the child process mode prints the 30 registry lines of CC-0056 at join and "Stopping: saving world and disconnecting players", "Stefan left", "Stopped" at quit; in one early-quit run it printed 249 further lines `ERROR registry: loot_table <name>: loot_table: the value must be an object`. The child is not registered as an application (`lsappinfo`), so it has no Dock icon. The macOS firewall is off on that machine, so no firewall prompt could be observed.

## 2026-11-28: early quit, quit lines, the join second, the default (FR-002, FR-003)

Mac mini (M4 Pro), release build, the standard world of `gatefast-logs/perfround/ka-server-saves` copied fresh per run, vsync. Quit
times count from the "screenshot: Saved" line of `--screenshot-after-frames <n> --screenshot-then-exit` to the client, the server
child and the generation workers all gone. Scripts and logs: `gatefast-logs/perfround/t3/` (`eq.sh`). No measurement on the M1 Air.

- **Early quit (7d8167dc).** Cause: `SPP-STOP` sent `@stop` and waited for the child, which is in `CORE-WORLD-OPEN` (the content
  load; sampled: JSON and registry reading) until its `@ready` line and reads no control line before. Change: `SPP-START` records
  whether the folder had a `level.dat` (`SP-CHILD-OWES`); `SPP-STOP` frees at once a child that has not said `@ready` and was
  started on an existing world (no player has joined, nothing to save). The child of a new world is still waited for (it owes
  the save that creates the world). Tests: acc_spproc_failure SPF-9 to SPF-11 (SPF-9 before the change: the quit took 3242 ms,
  the child was ready after 3299 ms, debug build).
  Quit at frame 2, before (be11d4d1): child process 2490 ms (load average 6.9) and 2234 ms (a sampler attached, load 8.2); in
  process 258 ms (load 7.8). After (9a787b8f, load 9.1 to 11.0, three runs, modes alternating): child process 166 / 118 / 67 ms, in
  process 157 / 259 / 258 ms. Quit at frame 30, after: child process 56 / 92 / 64 ms, in process 193 / 123 / 142 ms.
- **Terminal lines at quit (9a787b8f).** Cause: `SV-STOP` printed "Stopping: saving world and disconnecting players" and "Stopped"
  in the single-player role too, and drained the console after the host's connection was released ("<name> left"); the in-process
  host drains its console before the host's memory connection ends and prints none of the three. Change: in the role `SV-STOP`
  prints no stop lines, flushes the other connections, drains the console, then flushes the host's connection (`SV-HOST-SLOT`,
  the first accepted). The dedicated server is unchanged. Test: test_sv_hosted_control (before: lines "Stopping: saving world and
  disconnecting players | Alice left | Stopped"). Release run to frame 2400 and quit, lines other than statistics and the
  registry lines of CC-0056, both modes: "language: 2 lang files, no problem", "Perf joined", "screenshot: Saved ...".
- **The join second in the child process mode (not changed).** Statistics second of the "joined" line, child process: 20.0 fps,
  25 frames, phases a frame clienttick 25.90 ms, net 4.97 ms, world 3.25 ms (a second run: 26.5 fps, 41 frames, clienttick
  16.31 ms); in process: 18.4 fps, 19 frames, coretick 19.11 ms, clienttick 4.08 ms, net 8.75 ms, world 5.22 ms. A sample of the
  client's main thread over the join (`sample`, 1 ms, 7 s; addresses resolved against the symbol table of the release binary):
  510 samples in `DIMFX-PORTAL-INSIDE` > `STATE-TABLES-ENSURE` > `STATE-TABLES-BUILD`, 416 of them in `BSH-BUILD` (the block shape
  tables of the content library, built once per process and set type); `NET-PUMP` 442 samples in the 7 s (307 in
  `REPLICA-CHUNK-LOAD`), spread over the frames. In process the core builds the shape tables in `CORE-WORLD-OPEN` (`BLOCKS-OPEN`)
  before the first frame, in the same process, so the client's first tick in play finds them built; with the child process
  the client builds them itself in its first tick in play, one frame of about half a second on this machine. `WT16-FINISH`
  resets `ST-READY` at Finish Configuration, the earliest point at which the client's set is known.
- **The default (f9fc7fc1, FR-003).** `SP-DEFAULTS` sets `SP-PROCESS-PREF` 1 unless `CC_SP_PROCESS=0`. Without a server program
  the client prints "single-player: no server program found, the world runs in this process" (before: "ERROR single-player:
  cannot start the server program, the world runs in this process", which a program that is found and cannot be started
  still prints) and plays in the in-process host. The test runner sets `CC_SP_PROCESS=0` for every test program and the
  convergence harness sets the field to 0; the acc_spproc tests and bench_spproc_frame set it to 1. `make` and
  `make build RELEASE=1` put `cobolcraft` and `cobolcraft-server` in one `bin` directory, where `SPP-FIND` looks; the repository
  has no packaging rule and no app bundle; the archive of v0.2.1 holds the three programs in one folder.
  Release runs with no variable set (load average 14.5 to 25.6, another session's tests running): the client's child is
  `cobolcraft-server --hosted` with four workers; quit at frame 2: 128 / 126 / 145 ms against 143 / 242 / 149 ms with
  `CC_SP_PROCESS=0`; one run to frame 2400 each: no variable: frame 2400 after 45.5 s, after the join 59.75 fps median, 25.4
  minimum, 10.43 ms client time a frame median, no coretick phase; `CC_SP_PROCESS=0`: 53.3 s, 51.85 fps median, 1.1 minimum,
  14.62 ms, coretick phase present. With `CC_SERVER_BIN` pointing at no file: the line above, then play in process.
- Tests (debug, FPFAST=1, JOBS=6, `CC_GENERATED_DIR` at the generated folder of the home directory because
  `/tmp/cc-test/generated` had lost its files): client package and convergence 91950 passed, 1 failed
  (acc_f2us1_real_data: "packs check status 0001 for build/extract-real/generated"). Coverage of the production lines changed
  since be11d4d1 (lane tests and the tests of the changed modules, instrumented): 0 uncovered.
- Terminal gate 2026-11-28 after the merge of origin/main (cae49f75; merge d1f10700), debug, FPFAST=1, JOBS=6, scoped by the
  operator to what the branch changes (shim, client, server, contract/include, tools/runtests.py, tests/convergence): lint 0 failed;
  `make gate-shim` 1749 passed, 0 failed, 0 uncovered lines of 14 objects; `make gate-contract` passes (probe 106 passed, 0 failed);
  the tools tests pass; the instrumented tests of shim, client, server and convergence: 93866 passed, 0 failed (the runner ran
  acc_f2us12_dimensions and acc_f2us2_world_type a second time alone, as it does after a failing case in the parallel pass);
  coverage of the production lines changed since origin/main: 0 uncovered of 308 objects. core, content, formats, proto and
  extract were not rerun: the branch changes no source of theirs. A first run of the same test step, while another session's gate
  ran 14 jobs on the machine (load average 26 to 37), had 93856 passed, 10 failed, all in acc_f2us12_dimensions (its wait for the
  join ran out; 5, 10 and 9 failing cases in three runs alone under that load) and one crash of CC-0048 in acc_bugmesh_distance
  that passed when run again. `CC_GENERATED_DIR` and `COBOLCRAFT_GENERATED` named the generated folder of the home directory;
  acc_spproc_failure SPF-1 to SPF-11 all ran and passed. Logs: `gatefast-logs/perfround/final/`.
