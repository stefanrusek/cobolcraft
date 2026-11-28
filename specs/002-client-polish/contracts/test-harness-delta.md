# Contract: build and test commands, additions (`tools` <-> every package, and <-> Contributor)

**Status**: frozen at plan time; amends `specs/001-cobolcraft-complete/contracts/test-harness.md`.

| Command | Addition |
|---|---|
| `make` / `make build` | also builds `build/bin/cobolcraft-extract` and the libraries of `formats`, `content`, `extract`. `PKGS` becomes `shim formats proto content extract core server client`; `DEPS_` and `TARGETS_` per plan "Project structure". |
| `make gate-<pkg>` | exists for `formats`, `content` and `extract` too (same recipe as every package: lint, dependencies' libs, build, instrumented tests, coverage of the package's production sources). |
| `make gate-tables` | `python3 tools/gen/gen_tables.py --check`: regenerate the registry copybooks into a scratch directory, fail on any byte difference with `content/copy/gen/`, and fail when a generated count differs from the count the documents state (data-model §2). Part of `make gate-tools` and `make gate-contract`. |
| `make gate-contract` | also compiles the new contract copybooks (`CONTENT.cpy`, `FORMATS.cpy`) in the probe program and parses every new wire fixture. |
| `make gate` | lint + build + coverage + `gate-tools` as today; coverage excludes `content/copy/gen/` (generated, constitution 4.2) and nothing else new. |
| `tools/runtests.py` | `PACKAGES` and `DEPENDENCIES` gain the new packages in dependency order; tests named `acc_`, `contract_`, `test_` as today. |
| Test inputs | `tmp/minecraft-26.3-client.jar` and `tmp/Faithful 32x - 26.3.zip` (git-ignored, the operator's inputs). A test that needs one and does not find it FAILS with the path in its message; no test skips (constitution 4.1). `COBOLCRAFT_INPUTS` may point at another folder holding both files. |
| `make bootstrap` | also creates `build/generated-test/`, the scratch space of tests that run the extraction tool. No new prerequisite is installed or checked. |

## World templates of the test runner (CC-0074, `specs/007-test-world-templates`)

Test infrastructure only (constitution 4.2); no production code.

- **Store**: `<build>/world-templates/`, one per build root, shared by every test program of that build including those in
  the parallel runner's sandboxes (`COBOLCRAFT_BUILD` is absolute). An entry `<key>/` is a saved world folder, visible only when
  complete (written as `<key>.tmp.<pid>`, renamed in one step). `tools/testlib/worldtpl.sh` (`fetch`, `store`; POSIX sh, macOS and Linux)
  does the file work.
- **Key**: SHA-256 over the bytes of the `CORE-SETTINGS` record passed to the open, `GQ-SP-PIN` (after the helper's 0 to 1 default),
  `GQ-WORKERS`, `ND-PLACEHOLDER` and the `FLAT-SETTINGS` record, the size and modification time of the build's package libraries
  (core, content, formats, proto, shim), and the digest of the generated packs' `manifest.txt`.
- **Use**: `TEST-OPEN-WORLD-IN` (and so `TEST-OPEN-WORLD`, `PT-OPEN`, `PT-OPEN-IN`) opens a copy of the template through
  `CORE-WORLD-OPEN`'s existing-world path (created flag 0) on a hit; on a miss it creates the world as before, runs `CORE-SAVE` and
  stores the saved folder. Programs that call `CORE-WORLD-OPEN` directly are unchanged. Two programs that need the same missing key:
  one generates, the other waits on `<key>.lock` (a symbolic link to the generator's pid; a dead generator's lock is taken over; wait
  limit `CC_WORLD_TEMPLATE_WAIT`, 900 s) and copies. Every failure of the store falls back to creating the world; it never fails a test.
- **Gates**: `make gate`, `make coverage` and `make gate-<package>` remove the store before the first test program. `make test`,
  `runtests.py` run directly (`--only`), `make cover-changed` and `make contract-*` keep it.
- **Opt-out**: a test program does `COPY WORLDTPL.` (`core/tests/WORLDTPL.cpy`) and `MOVE 1 TO WT-FRESH` before it opens. A world
  with a random seed (empty seed text) never uses a template. `CC_WORLD_TEMPLATES=0` switches templates off (no use, no save) for a run.
- **Runner**: the sandbox copy uses `cp -cR` on macOS and `cp -R` elsewhere.
