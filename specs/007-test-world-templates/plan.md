# Implementation Plan: Test world templates

**Branch**: `claude/gate-performance-optimization-6gg3ms` | **Date**: 2026-11-28 | **Spec**: [spec.md](spec.md) | **Ticket**: CC-0074

## Summary

The test helper `TEST-OPEN-WORLD-IN` (`core/tests/CORETEST.cpy`) looks a template up in `<build>/world-templates/`
before it creates a world, and saves one after it created a world. File work (key digest, lock, copy, atomic publish,
stale lock) is done by one POSIX shell script, `tools/testlib/worldtpl.sh`, which the helper runs through `SYSTEM`
(the helper already runs `rm -rf` that way). The Makefile's gate targets clear the store. All of it is test
infrastructure (constitution 4.2); no production source changes.

## Technical Context

- COBOL (GnuCOBOL 3.2, free format, the conventions of the `cobolcraft-cobol` skill), POSIX `sh`, Python 3 (runner).
- Target: the operator's macOS (Apple clang, BSD userland). Must also run in the Linux container used for measuring
  (GNU userland). Every shell command used MUST exist with the same meaning on both: no `cp -c`, no `stat -f`/`-c`
  without a fallback, no `sha256sum`-only (use `shasum -a 256`, fall back to `sha256sum`, then `cksum`).
- Build root: `COBOLCRAFT_BUILD` (absolute; set by `tools/runtests.py` for every test program). The store is
  `$COBOLCRAFT_BUILD/world-templates/`; sandboxes reach it through that absolute path, so it is shared (FR-006).
- `CORE-SETTINGS` is 3829 bytes (`contract/copy/COREAPI.cpy`), with binary fields: it is written to a file as bytes,
  never put on a command line.

## Design

### D1. The helper (`TEST-OPEN-WORLD-IN`, `core/tests/CORETEST.cpy`)

1. Decide whether templates apply: not when the environment variable `CC_WORLD_TEMPLATES` is `0` (FR-010); not when
   `CS-SEED-TEXT` is spaces (FR-008); not when the opt-out flag is set (D3); not when `COBOLCRAFT_BUILD` is empty.
   If they do not apply: today's code path exactly (`rm -rf`, `CORE-WORLD-OPEN`).
2. Write the key input file `<folder>.tplkey` (next to the test's world folder, so sandboxes never share it): the
   3829 bytes of `CORE-SETTINGS`, then the generation-affecting globals as bytes (D4), through the shim's file
   writing (`cc_fs`, `contract/copy/CCSHIM.cpy`) or COBOL sequential output; whichever the code already uses in tests.
3. `sh tools/testlib/worldtpl.sh fetch <keyfile> <folder>`; its exit status says:
   - 0 hit: `<folder>` now holds a copy of the template. Call `CORE-WORLD-OPEN` (load path, created = 0).
   - 10 miss, caller holds the key's lock: `rm -rf <folder>`, `CORE-WORLD-OPEN` (creates), `CORE-SAVE`, then
     `sh tools/testlib/worldtpl.sh store <keyfile> <folder>` (publishes and releases the lock).
   - any other status: fallback (FR-011): today's code path; no store.
   The script path is relative to the working directory, which is the repository root or a sandbox copy of it (both
   hold `tools/`).
4. `GQ-SP-PIN` defaulting (today's code) happens before the key file is written, so the key holds the value used.

### D2. `tools/testlib/worldtpl.sh`

- `key`: `shasum -a 256` (fallbacks above) over: the key file's bytes; the line `lib <size> <mtime>` of
  `$COBOLCRAFT_BUILD/core/libcore.dylib` (or `libcore.a` if no dylib), read with a portable `ls -ln`/`find -newer`
  free method (e.g. `wc -c` for size and `ls -l -T`/`ls -l --time-style` behind a uname test, or `python3 -c
  'os.stat'` if simpler and portable); and the digest of `<generated dir>/manifest.txt` where the generated dir is
  `CC_GENERATED_DIR` or `/tmp/cc-test/generated` (the helper may instead pass it as a third argument from
  `CS-GENERATED-DIR`; prefer that). Missing manifest: the token `nomanifest`.
- `fetch <keyfile> <folder>`: store `S=$COBOLCRAFT_BUILD/world-templates`, entry `S/<key>`. If `S/<key>/` exists
  (complete): `rm -rf <folder>; cp -R S/<key> <folder>`; exit 0 (copy failure: exit 2). Else try `mkdir S/<key>.lock`
  (atomic); on success write `$PPID` (the test program's pid) into `S/<key>.lock/pid`; exit 10. On failure (another
  holder): poll once a second until `S/<key>/` appears (then copy, exit 0), or the holder's pid is gone (`kill -0`
  fails; then remove the lock and retry the `mkdir`), or 900 s pass (exit 3 = fallback).
- `store <keyfile> <folder>`: `cp -R <folder> S/<key>.tmp.$$` then `mv S/<key>.tmp.$$ S/<key>` (atomic publish,
  FR-005), then `rm -rf S/<key>.lock`. Any failure: remove the tmp copy and the lock, exit non-zero (the helper
  ignores it).
- Nothing else writes the store; `S` is created with `mkdir -p` by `fetch`.

### D3. Opt-out (FR-009)

A copybook `core/tests/WORLDTPL.cpy` with one EXTERNAL record, `WORLDTPL-OPTIONS` / `WT-FRESH BINARY-LONG`.
A test program that must see a freshly created world copies it and does `MOVE 1 TO WT-FRESH` before it opens. The
helper copies the same record and reads it. The marker is that source line.

### D4. Key globals (FR-002)

At least `GQ-SP-PIN` (`GENQUEUE.cpy`) and `ND-PLACEHOLDER` (`core/copy/NETHERDIM.cpy`). Task T004 finds every other
EXTERNAL item that a real-data test sets before opening and that `CORE-WORLD-OPEN` or spawn-area generation reads,
and every test program that interposes a library program name (a test seam such as `core/tests/JIGSEAM.cpy`) before
opening: a global goes into the key; a seam's test program opts out.

### D5. Gates (FR-007)

`Makefile`: the `coverage` target and `GATE_RULE` add `rm -rf $(COVBUILD)/world-templates` next to the existing
`.gcda` clearing. `cover-changed`, `test`, `contract-*` do not clear.

### D6. Runner

`tools/runtests.py`: module text describes the store, the key, the gate clearing, `WT-FRESH` and
`CC_WORLD_TEMPLATES` (FR-014); the sandbox copy uses `cp -cR` on Darwin and `cp -R` elsewhere (needed to run the
suite in the Linux container; macOS behaviour unchanged). The harness contract delta
(`specs/002-client-polish/contracts/test-harness-delta.md`) gets a section with the same rules.

### D7. Convergence host (FR-012, P3)

`CV-HOST-OPEN` (`tests/convergence/convharness.cob`) applies D1 to the single-player world it creates: before
`SP-OPEN` creates a standard world in `<game dir>/saves/<folder>`, look up the template with the key built from
`SP-SETTINGS`; on a hit place the copy there and open it through the host's open-existing path; on a miss let the
host create it, then `CORE-SAVE` and `store`. If the host's create and open-existing paths make this more than a small
change, stop and report instead (it may be deferred to step 2).

## Constitution Check

- 4.2 coverage: the mechanism is test infrastructure and excluded. World generation stays covered because the gate
  clears the store (D5) and the first program per key generates in the instrumented run.
- Principle II (clean room): no jar reading; the generated packs are read only as the tests already do.
- No production code, no contract artifact (`contract/`) changes.

## Verification

- In the Linux container (`build/local.mk` port, generated packs in `/tmp/cc-test/generated`): two `PT-OPEN`
  programs back to back from an empty store (SC-001, US1); the same two started together (SC-002, lock); a rerun after
  touching `libcore.dylib` (US3); `CC_WORLD_TEMPLATES=0` and `WT-FRESH` (US4); then `make gate-core` with templates
  (SC-003 for core).
- On the operator's Mac: the full `make gate` once, wall time and per-phase times recorded in CC-0074 (SC-003, SC-004).
