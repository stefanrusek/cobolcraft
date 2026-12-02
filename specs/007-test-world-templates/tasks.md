# Tasks: Test world templates (CC-0080)

Spec: [spec.md](spec.md). Plan: [plan.md](plan.md). Test infrastructure only: no production source changes.

## Phase 1: the mechanism (US1, US2, US4)

- [x] T001 [US1] `tools/testlib/worldtpl.sh` with `fetch` and `store` per plan D2 (portable macOS/Linux).
- [x] T002 [US1] `core/tests/WORLDTPL.cpy` (plan D3) and the template path in `TEST-OPEN-WORLD-IN`
  (`core/tests/CORETEST.cpy`) per plan D1, with the fallback of FR-011 and the conditions of FR-008 and FR-010.
- [x] T003 [US2] `Makefile`: clear `$(COVBUILD)/world-templates` in `coverage` and `GATE_RULE` (plan D5).
- [x] T004 [US4] Audit (plan D4, FR-002, FR-009): globals set before a templated open → key; seam programs and
  programs whose subject is world creation → `MOVE 1 TO WT-FRESH`. List every program changed and why in this file.
- [x] T005 [US1] `tools/runtests.py`: portable sandbox copy and the module text; the harness contract delta section
  (plan D6, FR-014).
- [x] T006 Verify in the Linux container per plan Verification (all but `make gate-core`), record results here.
  Coverage build, JOBS=4, generated packs in /tmp/cc-test/generated. The helper displays `WORLD-TEMPLATE <hit|stored|miss-unstored|fallback> <n>s`
  for a templated open (runtests hides it; run a program from the repo root to see it). Key digest of the standard seed-"1" world: 056fda36...
  - (a) empty store, `test_game_event` (runtests, includes the library rebuild): passed 40, 4 m 24 s in all; generated, stored a 100 KB template.
  - (b) again, run from the repo root: `WORLD-TEMPLATE hit 4s`, 40/40 PASS, 38.7 s in all (was about 240 s).
  - (c) `acc_f2us12_redstone_note` and `acc_f2us12_redstone_openers` (same key, no WT-FRESH) started together on an empty store, in two
    working directories: the first `stored 231s` (235 s in all, 6 cases pass), the second waited on the lock and `hit 235s` (295 s in all, 28 cases
    pass); one template, world generated once.
  - (d) `touch build/coverage/core/libcore.dylib`, `test_game_event`: `stored 230s`, 40 PASS (new key, now 4 entries in the store). The cheap
    superflat probe did the same in 4 s.
  - (e) `CC_WORLD_TEMPLATES=0` (probe with a template present): no WORLD-TEMPLATE line, store unchanged.
  - (f) probe with `WT-FRESH` 1: no line, store unchanged. The probe (a superflat world, seed "7": first run `stored 4s`, second `hit 3s`) was a
    throwaway `core/tests/test_wt_probe.cob`, deleted.
  - (g) `make -n coverage` and `make -n gate-core` show `rm -rf .../build/coverage/world-templates` before runtests. `make -n gate` and
    `make -n gate-server` stop on missing non-coverage build artifacts (a dry run builds nothing), unrelated to this change; `gate` reaches the
    clearing through `$(MAKE) coverage`.
  - runtests with `--jobs 4` (sandboxes, `cp -R` on Linux): `--only test_wt_probe --only acc_f2us12_redstone_note` passed 7; `tools/tests/test_runtests.py`
    46 OK; `make -C core lint` passes.

### T004 result (audit of 2026-11-28)

Scope: 963 files call `TEST-OPEN-WORLD`, `TEST-OPEN-WORLD-IN`, `PT-OPEN` or `PT-OPEN-IN` (all under `core/tests`; no `client/tests`, `server/tests` or
`tests/` program uses them; `tests/convergence/convharness.cob` is T007). Method: every EXTERNAL item of `core/copy`, `content/copy`, `contract/copy` set
(MOVE/SET/COMPUTE/ADD) or reached through a setter CALL before the first helper call of each program, then the reads traced in `core/src`.

**Globals that must be in the key** (beyond `CORE-SETTINGS`; all `BINARY-LONG`):

| Global | Copybook | Set before the open by | Read during open / spawn generation |
|---|---|---|---|
| `GQ-SP-PIN` | `GENQUEUE.cpy` (`GEN-SPAWN`) | helper itself (0 becomes 1); `acc_spawn_origin_standard` moves 2 first | `SPAWN-ORIGIN-OF-WORLD` (`worldsim-33c.cob`), reached from `WORLDSIM-INITIAL-SPAWN` |
| `ND-PLACEHOLDER` | `NETHERDIM.cpy` | `PT-OPEN-IN` (1); `test_mob_18_6_nether_roof` (1) before `TEST-OPEN-WORLD` | Nether terrain seam (`nether-dim.cob`); not read by the overworld spawn area, kept in the key as the plan requires |
| `GQ-WORKERS` | `GENQUEUE.cpy` (`GEN-WORKERS`) | no helper user sets it before the open (set by `GEN-WORKERS-CONFIG`, always after: `acc_crashlight`, the `test_struct_*_real` and `test_feat_fam_real` programs, `acc_gen_struct_worker`, `test_fluid_defer`) | `WORLDSIM-NEW-WORLD-SPAWN` (async search or not) and `GEN-SPAWN-OPEN` (load path) |
| `FS-PENDING` (with `FS-LOADED`, `FS-LAYER-*`, `FS-BIOME`, `FS-LAKES`, `FS-FEATURES`, `FS-OVR-*` of `FLATSET.cpy`) | `FLATSET.cpy` | `FLAT-PRESET-SET` (a call, no helper user calls it before the open); eight programs move 0 to `FS-PENDING` before the open (`acc_bugslimes_*`, `acc_bugtrade_village`, `acc_bugvillage_spawns`, `acc_bugflatspawn_night`, `acc_bugflatvillage_locate`, `test_flat_column`) | `FLAT-SETTINGS-OPEN` (superflat only) |

Everything else the scan found before an open is state the test builds for its cases, not read by `CORE-WORLD-OPEN` (entities `EN-*`, players `PL-*`, `CW-TIME`,
`CW-TICKS`, `WD-*`, `GE-*`, `BR-N-*`, `CB-*`, `MN-*`, `SBD-*`, `NH-COL`), or is overwritten by the open (`FI-GATE`: `WORLD-GEN-DATA-OPEN` sets 1; `test_feat_veg`
moves 1 before the open, the same value). No program calls a setter that changes generation (`FLAT-PRESET-SET`, `GEN-WORKERS-CONFIG`, `STRUCT-GATE-ON`, `TAG-PUT`) before its
first helper call. Required key content in practice: `GQ-SP-PIN` and `ND-PLACEHOLDER` (as bytes), plus `GQ-WORKERS` and the `FS-*` record for safety (cheap, constant in every
program today). The key also needs the data directory (`CS-GENERATED-DIR`, a field of `CORE-SETTINGS`) and the generated packs digest (plan D2).

**Programs changed** (`COPY WORLDTPL.` in WORKING-STORAGE of the main program, `MOVE 1 TO WT-FRESH` as its first statement; all 182 syntax-checked with `cobc -fsyntax-only`):

- 178 programs that `COPY NOSPAWN.` (they interpose `WORLDSIM-NEW-WORLD-SPAWN`; 7 of them, `test_struct_36_10_alias`, `test_struct_36_3_12`, `test_struct_36_3_14`,
  `test_struct_36_3_8`, `test_struct_36_3_9`, `test_struct_jigsaw`, `test_struct_portal`, also `COPY JIGSEAM.` and interpose `JIG-SURFACE`, `JIG-BIOME-OK`, `STRUCT-PORTAL-BIOME`).
  Reason: with the stand-in the open generates no spawn area and does the generator setup itself; a template made by a program with the real spawn search (same key) would
  hold a spawn area, and one made by a NOSPAWN program would hold none, so the two kinds must never share a template. These opens are cheap (no chunk generated), so
  opting out costs no gate time. Alternative the orchestrator may prefer: put a NOSPAWN marker into the key instead (needs a seam the helper can see before the open).
- `acc_spawn_origin_standard`: subject is the spawn search (`GQ-SP-PIN` = 2, origin chunk).
- `acc_us12_worldsim_spawn`: subject is `WORLDSIM-NEW-WORLD-SPAWN` / `WORLDSIM-INITIAL-SPAWN` on a newly opened world.
- `test_cmd_locate_lazy`: subject is the generator state of a freshly created world before any chunk was made (`GQ-SETUP-DONE`, `CL-COUNT`, `SD-POSS-DONE`), then a reopen.
- `acc_crashlight`: starts generation workers after the open and measures which chunks of the created spawn area are loaded (`WS-MAX-CX`, `COUNT-LOADED`); a loaded world has
  none of them loaded.

**Decisions and open points** (not changed, listed for the template-on suite run):

- The helper's created flag is a local, so no helper user can see it; programs that test it call `CORE-WORLD-OPEN` directly and are unchanged.
- `test_end_fight_io` (fight record of a new End; a template already holds the saved default file), `test_gen_queue`, `test_chunk_feed`, `test_debug_no_ticks`
  (`GQ-COUNT`/`GQ-GENERATED` after the open; cobolcraft or fixture worlds, relative deltas) and the persistence programs that look at files in the world folder
  after the open (`test_cmd_autosave`, `test_persistence_split`, `test_persistence_edges`, `acc_vanfmt_save`) were read and judged unaffected, but a failure in the
  template-on run should be checked against these first. If one fails, opt it out the same way.
- Direct `CORE-WORLD-OPEN` callers are untouched by design (FR-001).

## Phase 2: convergence host (US5)

- [ ] DEFERRED: T007 [US5] `CV-HOST-OPEN` per plan D7, or a report of why it is deferred.
  - Deferred, no code change (plan D7 stop rule). `CV-HOST-OPEN` is one `CALL "SP-OPEN"` (client/src/sp-host.cob); create and open-existing are the
    same `CORE-WORLD-OPEN` call inside it, after SP-OPEN has built the settings itself. A template lookup there is not a small change:
    1. `SP-OPEN` does `MOVE SPACES TO CS-SEED-TEXT` and fills it only from the create-world screen's seed edit (`SM-EDIT-SEED`, screen
       `SCR-CREATE-WORLD`). A harness world therefore always has a random seed, and a template is only valid for a fixed seed (FR-002).
       The only ways to fix one are to fake the create-world screen state from the harness (changes SP-OPEN's other behaviour: superflat
       preset, `SP-OPENED-FROM`) or to change production `SP-OPEN`; D7 allows neither.
    2. The key must be built from the settings SP-OPEN will use (host name, mode, `CS-NEW-WORLD-NAME`, `CS-GAME-DIR` = build/<test>/<client>,
       generated dir, world type), which only SP-OPEN computes; duplicating that code in the harness would drift from it, and the per-test
       game dir and world name would make every key distinct unless blanked from the key, so a hit would also carry another test's level name.
    3. A hit changes timing: `WS-CREATED` 0 skips the 500 ms `PL-CLOSE-DELAY` and the `CORE-SAVE` of a new world, and frame-counted
       convergence tests (CV-UNTIL-PLAY limits, weather and mob timing) would see a different join; each would need a check.
    Suggested for step 2: give SP-OPEN's caller a seed input (a harness-set `SP-SEED-PIN` read where `CS-SEED-TEXT` is blanked) and move the
    template lookup into SP-OPEN's test seam, then verify the convergence package. Not run: nothing was built or changed.

## Phase 3: terminal verification

- [x] T008 `make gate-core` in the Linux container with templates: passes in one go, 0 uncovered (SC-003 for core);
  core test time recorded.
  - Run of 2026-11-28 (JOBS=4, coverage build, store cleared by the gate): 5280 s wall (build included), 41292 cases passed, 11 failed in
    two programs; 2095 core programs, 18108 s of test time in all (84 programs of 60 s or more: 10692 s); 66 templates generated (5.3 MB).
  - `test_struct_36_1_11` (2 cases, Locate from (0, 0)): passes with `CC_WORLD_TEMPLATES=0`, fails on a template. Its locate model near the
    spawn chunk sees the spawn area that a created world holds in memory. Opted out (`WT-FRESH`); then 13 passed, 0 failed.
  - `test_q44_44_3_7` (9 cases, raids.dat read back on reopen): fails the same way with `CC_WORLD_TEMPLATES=0`, so not caused by templates;
    a failure of this Linux container (not seen in the operator's Mac runs). Left as is; T009 on the Mac is the check.
  - `tools/coverage.py --build build/coverage core` on the run's data: 704 objects, 0 uncovered lines.
    CORRECTION (2026-11-29): this result is void. In this container `gcov` was GNU gcov, which cannot read the clang-built coverage
    files, and Linux clang records the generated C file, not the COBOL lines, so the check saw no production line at all. SC-003 for core
    is not shown here; the Mac gate is the check.
  - Not comparable one to one with the Mac baseline (25331 s of core test time, M4 Pro under a second gate): about 29 % less here. The 66
    distinct keys are the limit now: each first open per key still generates (about 230 s in the coverage build). Fewer keys is step 2
    (seed audit and consolidation).
- [ ] T009 Full `make gate` on the operator's Mac; wall and per-phase times into CC-0080 (SC-003, SC-004). Operator.
  - Two runs at dca3e611 on the M4 Pro (14 cores), JOBS=7 (half the cores, by the operator's choice), other agents' gates sharing the cores:
    run 1 (load 44-69): lint 142 s, build 2 s, coverage 7323 s (12 failed, 144610 passed), tools 380 s; run 2 (load 13-22): lint 72 s, build
    1 s, coverage 4736 s (9 failed, 144613 passed), tools 337 s, about 86 min in all. Per-test times add up to 28802 s over 2958 programs (about
    4100 s ideal at JOBS=7, about 2060 s at JOBS=14); slowest single program 557 s (`test_cmd_locate_gen`). Not yet a lone run at the full core count.
  - Run 2 failures: 8 load flakes that pass alone (`acc_bugmesh_distance`, `acc_bugmesh_faces`: the CC-0048 DM-MIN-Y flake; `acc_f2us12_dimensions`,
    `acc_f2us2_world_type`), and `acc_bugslimes_day` ("at least 80 percent of the slimes stand in a slime chunk"), failing on the Mac on a template
    and passing with `CC_WORLD_TEMPLATES=0`. In the Linux container the test is random either way (run directly, six runs): fresh 30/40, 36/42,
    30/33; template 38/44, 38/41, 31/39, so it falls under the 80 percent line with and without templates. A borderline random test, not a
    template defect; needs its own ticket (more ticks or a justified threshold). `test_q44_44_3_7` passes on the Mac (21.6 s).
  - The template report of run 2 is lost (the log was rewritten by later single reruns); the store holds 133 templates from that run.

- [x] T010 Per-program world template log, for the Mac measurement run (test infrastructure only).
  - `worldtpl.sh store` copies the key input to `<key>.tplkey` beside the entry (seed text readable with `strings`); new subcommand `show` prints the
    helper's line `WORLD-TEMPLATE <outcome> <n>s <key>` (key `-` if none) and `TEST-OPEN-WORLD-IN` calls it instead of DISPLAY.
  - `tools/runtests.py` writes `<build>/world-template-log.txt` (`<test source> <outcome> <seconds> <key>`, sorted, rewritten each run);
    `tools/worldtpl_report.py [build]` prints per key the generating program, hits, users' test time and seed text. Unit tests in `test_runtests.py`.
  - Checked in the Linux container (two programs on one key: one `stored 220`, one `hit 223`); `make -C core lint`, `make -C tools lint` pass.
