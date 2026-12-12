# CobolCraft by the numbers

Every number on this page was measured on 2026-12-06 at commit `b9df9d4f` (the head of `main` after pull request
#18), with the command shown next to it. Run the commands from the repository root with `bash` to reproduce them.
Lines are physical lines as `wc -l` counts them, comments and blank lines included; where a "code lines" figure is
given, it leaves out blank lines and full-line `*>` comments.

## Definitions

- **Production packages** are the seven COBOL packages: `formats`, `proto`, `content`, `extract`, `core`, `server`
  and `client`. `shim` is the C layer and is counted separately.
- **Production COBOL** is every tracked `.cob` file under `<package>/src/` of those seven packages.
- **Production copybooks** are every tracked `.cpy` file under `<package>/copy/` and `contract/copy/`.
- **Test COBOL** is every tracked `.cob` and `.cpy` file under `<package>/tests/` (the seven packages plus `shim` and
  `tools`), `tests/convergence/` and `tools/testlib/`.
- **Generated COBOL** is every tracked `.cob` or `.cpy` file whose first five lines contain "do not edit" (any case).
  These are tables written by a script from the reference documents. They are taken out of the three groups above
  and counted on their own. Files that say "generated" without "do not edit" are not counted as generated.

Set-up for the commands below:

```bash
git ls-files '*.cob' '*.cpy' | while read f; do head -5 "$f" | grep -qi "do not edit" && echo "$f"; done > /tmp/gen.txt
lines(){ xargs cat | wc -l; }
code(){ xargs cat | grep -v '^[[:space:]]*$' | grep -v '^[[:space:]]*\*>' | wc -l; }
P='formats proto content extract core server client'
prodsrc(){ for p in $P; do git ls-files "$p/src/"; done | grep '\.cob$' | grep -vxFf /tmp/gen.txt; }
prodcpy(){ { for p in $P; do git ls-files "$p/copy/"; done; git ls-files contract/copy/; } | grep '\.cpy$' | grep -vxFf /tmp/gen.txt; }
tst(){ { for p in $P shim tools; do git ls-files "$p/tests/"; done; git ls-files tests/convergence/ tools/testlib/; } \
       | grep '\.\(cob\|cpy\)$' | sort -u | grep -vxFf /tmp/gen.txt; }
```

## COBOL

| What | Files | Lines | Code lines | Command |
|---|---:|---:|---:|---|
| Production COBOL | 1,139 | 541,885 | 495,064 | `prodsrc \| wc -l`, `prodsrc \| lines`, `prodsrc \| code` |
| Production copybooks | 338 | 31,507 | 28,407 | `prodcpy \| wc -l`, `prodcpy \| lines`, `prodcpy \| code` |
| Test COBOL | 3,220 | 1,406,128 | 1,357,279 | `tst \| wc -l`, `tst \| lines`, `tst \| code` |
| Generated COBOL | 12 | 38,605 | | `wc -l < /tmp/gen.txt`, `cat /tmp/gen.txt \| lines` |
| All tracked `.cob` and `.cpy` | 4,728 | 2,019,496 | | `git ls-files '*.cob' '*.cpy' \| lines` |

The groups add up to 4,709 files. The other 19 files (1,371 lines) are throwaway probes: `spike_*` programs under
`specs/*/spikes/` and one file under `tools/probe/`.

Of the 38,605 generated lines, 20,208 are one test copybook (`client/tests/BUGDRAGON.cpy`). The other 11 files are
production tables: `content/copy/gen/*.cpy` (7 files, written by `tools/gen/gen_tables.py` from the tables in
`docs/protocol/`), `core/copy/TRADES.cpy`, `core/copy/MOBSPAWN.cpy`, `core/copy/BRDOC.cpy` and
`content/src/builtin-registry-text.cob`. List them with `cat /tmp/gen.txt | xargs wc -l`.

Production programs: the production COBOL holds 11,851 `PROGRAM-ID` paragraphs.

```bash
prodsrc | xargs grep -h -i -c '^[[:space:]]*PROGRAM-ID\.' | paste -sd+ - | bc
```

### Per package

Production is `src/*.cob` plus `copy/*.cpy`; tests are `tests/*.cob` and `tests/*.cpy`; generated files are left out of
both.

| Package | Production lines | Test lines |
|---|---:|---:|
| `formats` | 3,568 | 3,791 |
| `proto` | 11,080 | 15,573 |
| `content` | 21,616 | 37,028 |
| `extract` | 2,320 | 3,341 |
| `core` | 389,212 | 713,703 |
| `server` | 1,521 | 3,934 |
| `client` | 142,739 | 605,481 |
| `contract/copy` (shared copybooks) | 1,336 | |

```bash
for p in $P; do
  a=$( { git ls-files "$p/src/" | grep '\.cob$'; git ls-files "$p/copy/" | grep '\.cpy$'; } | grep -vxFf /tmp/gen.txt | lines)
  t=$(git ls-files "$p/tests/" | grep '\.\(cob\|cpy\)$' | grep -vxFf /tmp/gen.txt | lines)
  echo "$p $a $t"
done
git ls-files contract/copy/ | grep '\.cpy$' | lines
```

## C, shaders and Python

| What | Files | Lines | Command |
|---|---:|---:|---|
| C layer (`shim/src/*.c`, `*.h`) | 16 | 4,843 | `git ls-files shim/src/ \| grep '\.[ch]$' \| lines` |
| of which `cc_vk.c` (Vulkan) | 1 | 1,932 | `wc -l shim/src/cc_vk.c` |
| of which `cc_fpfast.c` (arithmetic overlay) | 1 | 1,354 | `wc -l shim/src/cc_fpfast.c` |
| C layer tests (`shim/tests/`) | 49 | 7,358 | `git ls-files shim/tests/ \| grep '\.[ch]$' \| lines` |
| Shared C header (`contract/include/`) | | 408 | `git ls-files contract/include/ \| grep '\.h$' \| lines` |
| Shaders (`shim/shaders/`) | 10 | 568 | `git ls-files shim/shaders/ \| lines` |
| Python (build, test and generator tools) | 313 | 45,707 | `git ls-files '*.py' \| lines` |

Other C in the repository: 485 lines, all of it spikes, the contract probe and test-library or lint fixtures
(`git ls-files '*.c' '*.h' | grep -v '^shim/\|^contract/include/' | xargs wc -l`).

## Reference documents and specs

| What | Files | Lines | Words | Command |
|---|---:|---:|---:|---|
| `docs/protocol/` (clean-room reference) | 172 | 133,790 | 2,416,571 | `git ls-files 'docs/protocol/*.md' \| lines`; `... \| xargs cat \| wc -w` |
| `docs/design/` (CobolCraft's own design) | 9 | 7,803 | 121,236 | the same for `docs/design/*.md` |
| `specs/` (spec-driven features) | 371 | 18,809 | | `git ls-files 'specs/*.md' \| lines` |

`specs/` holds five features (`ls -d specs/*/`). Their task lists hold 6,972 ticked tasks and 279 open ones
(`git grep -h '^- \[[Xx]\]' -- 'specs/*.md' | wc -l`; the same with `'^- \[ \]'`).

Commit subjects that name a clean-room round: 58 (`git log --oneline | grep -ci 'clean-room'`). Commits with the
subject prefix `docs(protocol)`: 88 (`git log --oneline | grep -c 'docs(protocol)'`).

## Tests

| What | Count | Command |
|---|---:|---|
| Test programs | 3,175 | `git ls-files \| grep -E '/tests/(acc\|contract\|test\|e2e)_[^/]*\.(cob\|c)$\|^tests/convergence/(acc\|contract\|test\|e2e)_[^/]*\.cob$' \| wc -l` |
| of which acceptance (`acc_`) | 618 | the same with `acc` only |
| of which contract (`contract_`) | 42 | the same with `contract` only |
| of which implementation (`test_`) | 2,515 | the same with `test` only |
| Convergence (cross-package) acceptance tests | 62 | `git ls-files tests/convergence/ \| grep -c '/acc_.*\.cob$'` |
| Wire fixtures (captured packet bytes) | 233 | `git ls-files 'contract/fixtures/wire/*.hex' \| wc -l` |

Test cases are counted by running the tests (`make test` prints `passed N failed M`); this page did not run them.
The recorded counts are:

- **Full gate for v0.2.2** (release notes of v0.2.2, 2026-11-28, at `f83d85d3`): every package plus the convergence
  tests with coverage, 144,622 passed, 0 failed, 0 uncovered lines.
- **Integration of pull request #17** (its description, measured at `3aacb86a` on 2026-12-05): proto 1,787 passed,
  core 42,375, server 167, client 94,469, convergence 572 passed and 1 failed (`acc_f2us1_real_data`, which needs
  generated packs that were absent on that machine); `make cover-changed` over the changed packages 148,142 passed,
  0 failed, 0 uncovered changed lines.

## Tickets

| What | Count | Command |
|---|---:|---|
| Ticket files | 177 | `git ls-files 'tickets/CC-*.md' \| wc -l` |
| Last allocated id | CC-0218 | `grep '^counter' tickets/README.md` |
| Bugs / features | 99 / 78 | `grep -h '^type:' tickets/CC-*.md \| sort \| uniq -c` |
| Status | 96 draft, 4 ready, 3 implementing, 52 unverified, 22 closed | `grep -h '^status:' tickets/CC-*.md \| sort \| uniq -c` |

"Unverified" means implemented and tested, waiting for the operator to confirm it in play.

## History

| What | Value | Command |
|---|---|---|
| First commit | 2026-11-04 23:22 -0500 | `git log --reverse --format='%ad' --date=iso \| head -1` |
| Last commit (this page's base) | 2026-12-06 07:52 -0500 | `git log -1 --format='%ad' --date=iso` |
| Days with at least one commit | 30 | `git log --format='%ad' --date=short \| sort -u \| wc -l` |
| Commits | 3,443 (2,863 not merges) | `git rev-list --count HEAD`; `git rev-list --count --no-merges HEAD` |
| Commits with a `Co-Authored-By: Claude` trailer | 2,993 | `git log --format=%B \| grep -c '^Co-Authored-By: Claude'` |
| by model named in the trailer | Sonnet 5.5: 2,421, Fable 5.2: 443, Opus 5.5: 129 | `git log --format=%B \| grep '^Co-Authored-By: Claude' \| sed 's/<.*//' \| sort \| uniq -c` |
| Pull requests merged | 17 | `gh pr list --state merged --limit 100 \| wc -l` |
| Releases | v0.2.0 (2026-11-24), v0.2.1 (2026-11-26), v0.2.2 (2026-11-28) | `gh release list` |
