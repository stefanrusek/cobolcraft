---
spile: ticket
id: CC-0074
type: feature
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: []
  relates_to: [CC-0068, CC-0002]
  supersedes: []
implementation:
  branch: 006-lane-intfast
  pr:
---

# CC-0074: Integer expressions in the arithmetic overlay

## Summary
The arithmetic overlay of the shim (`shim/src/cc_fpfast.c`, build switch `FPFAST` in `tools/package.mk`) computes an expression whose operands are all binary integers in 64-bit integer arithmetic and stores the result directly into a binary target, with the results libcob gives. The operator asked for this on 2026-11-28 ("Extend").

## User Stories

### As a Contributor, I want integer expressions computed in machine integers
- Given a `COMPUTE`, `ADD ... GIVING`, `SUBTRACT ... GIVING`, `MULTIPLY ... GIVING` or `DIVIDE ... GIVING` whose operands are binary integers and whose target is a binary integer field, when the program is built with `FPFAST=1`, then the statement runs without libcob's multi-precision decimal and the target holds the value libcob alone stores.
- Given a condition with integer arithmetic in it (`IF X * 2 > Y`), when it is evaluated with `FPFAST=1`, then its outcome is the one libcob alone gives.
- Given an integer expression whose intermediate does not fit 64 bits, a division by zero, a result that does not fit the target, a `ROUNDED` quotient or a target that is not a binary integer, when the statement runs with `FPFAST=1`, then libcob computes or stores it and the target, the size error condition and the return value are libcob's.
- Given the same COBOL sources built with `FPFAST=0` and with `FPFAST=1`, when the integer cases of the shim's tests run, then every case passes in both builds.

## Functional Requirements
- FR-001: with `FPFAST=1` the generated C's calls of `cob_decimal_set_llint` and `cob_decimal_set_ullint` reach the overlay, like the names already taken over.
- FR-002: addition, subtraction, multiplication and comparison of two integer decimals (scale 0, one limb) are done in integer arithmetic while the result has at most 64 bits of magnitude; any other operand or result is libcob's.
- FR-003: a quotient of two integers keeps the value libcob's decimal has for the rest of the expression (`COMPUTE Z = X / 4 * 4` is not `(X div 4) * 4`); stored into a binary integer field without `ROUNDED` it is the quotient cut toward zero.
- FR-004: a store into a binary field of 1, 2, 4 or 8 bytes without decimals follows libcob's rules for that field (sign, byte order, the digits of a `PIC` binary item with the `opt` argument); a result that does not fit is stored by libcob.
- FR-005: a division by zero is libcob's (it raises the size error).
- FR-006: the shim's tests compare the overlay's stored bytes, return value and exception code with libcob's own for the same operands across edge values and target types, and a COBOL test holds the integer cases with and without `FPFAST`.
- FR-007: `cc_fpfast.c` holds no game or protocol logic (constitution Principle I).

## Notes
> [!NOTE]
> State before this ticket (measured 2026-11-28 with the project's flags): cobc 3.2 compiles `COMPUTE Z = X * 16 + Y` on `BINARY-LONG` fields to `cob_decimal_set_llint`, `cob_decimal_mul`, `cob_decimal_set_llint`, `cob_decimal_add`, `cob_decimal_get_field`, and `DIVIDE X BY 16 GIVING Z` to `cob_decimal_set_llint`, `cob_decimal_div`, `cob_decimal_get_field`. The overlay passes an expression with no float operand to libcob's multi-precision decimal. `ADD X TO Z` is native (`cob_add_s32`).

> [!NOTE]
> Lane lightengine measured (commit 6214ff9b on `006-lane-lightengine`): rewriting ten helpers from COMPUTE, DIVIDE and MOD to tables and ADD/SUBTRACT took four block changes from about 94,000 µs to about 49,000 µs.

> [!NOTE]
> What is taken over (branch `006-lane-intfast`). `FPFAST=1` now also renames `cob_decimal_set_llint`, `cob_decimal_set_ullint`, `cob_div_quotient` and `cob_div_remainder`. Done in integers: the load of a binary integer (item or field of up to 8 bytes); `+`, `-`, `*` and comparisons of integer decimals while the result has at most 64 bits of magnitude; a quotient of two integers below 2^63 stored into a binary integer field without `ROUNDED`; the store into a binary field of 1, 2, 4 or 8 bytes without decimals when the value fits; `DIVIDE ... GIVING ... REMAINDER` of integers into binary integer fields without `ROUNDED`. Left to libcob, with the decimal libcob itself would hold: a quotient used in further arithmetic or a comparison (`X / 4 * 4`), `ROUNDED` of a quotient, a result that does not fit its target (wrap, digit cut, size error), display, packed and decimal-scaled targets, a division by zero, an intermediate past 64 bits, `**`, and `MOVE` (`cob_move` uses no decimal: 9.2 ns before and 9.0 ns after for `MOVE 5 TO Z` in the release micro-bench).

> [!NOTE]
> Measurements of 2026-11-28 on the development machine, base `origin/006-lighting` (01ffd176) against d8bfe283, each pair run back to back. Micro-bench (a COBOL loop of 2,000,000 statements, ns per iteration, least of 3 runs, load average 12.8; columns: libcob alone, base overlay, new overlay), debug build (`-debug`, shim C without `-O`) then release build (`-O2`):
> - `COMPUTE Z = X * 16 + Y`: 23.5 / 32.8 / 24.2; release 23.5 / 28.1 / 6.9
> - `DIVIDE X BY 16 GIVING Z`: 50.0 / 60.7 / 26.2; release 50.5 / 51.8 / 5.7
> - `COMPUTE SQ = (X + Y) * (X - Y)`: 31.3 / 45.5 / 42.4; release 31.5 / 36.4 / 14.5
> - `IF X * 2 > Y`: 13.2 / 19.6 / 15.5; release 10.5 / 13.2 / 5.2
> - `DIVIDE X BY Y GIVING Q REMAINDER R`: 100.7 / 101.8 / 35.7; release 103.0 / 98.8 / 14.2
> - `COMPUTE Z = X / 4 * 4` (libcob's path): 60.6 / 69.8 / 90.8; release 59.5 / 60.4 / 62.7
> - `COMPUTE E(J) = E(K) * 2 + 1`: 27.4 / 43.6 / 37.9; release 27.3 / 32.0 / 11.7
> - `COMPUTE SQ = SQ * 31 + UC` wrapping past 64 bits (libcob's path): 36.5 / 51.1 / 57.4; release 37.3 / 42.2 / 48.2
> - `COMPUTE Z = FUNCTION MOD(X, 16)`: 113.2 / 53.1 / 52.0; release 117.7 / 29.9 / 17.6
> - `COMPUTE F = F * 0.5 + X` (float): 373.0 / 57.7 / 61.2; release 381.6 / 9.8 / 9.3
> The checksum of the results is the same in all six programs.

> [!NOTE]
> Game benches of the same day, base then new, two rounds each (load average of each run in brackets).
> - `client/tests/test_perf_mesh`, terrain section, µs per mesh: debug 7517 [13.0], 7783 [16.9] against 7004 [16.8], 7782 [17.8]; release 3954 [17.1], 4418 [23.5] against 2707 [21.3], 3379 [23.8]. Solid section: debug 8492, 9110 against 8405, 9106; release 4366, 4839 against 3525, 3746.
> - `tests/convergence/acc_perfframe_bench` (view 3, 24 mobs, 100 frames), mesher total µs over 1176 sections: debug 3042591 [12.8], 3101913 [16.7] against 3236258 [16.5], 3192961 [17.1]; release 1781166 [17.1], 1735905 [23.8] against 1380592 [21.0], 1361242 [23.5]. Mean step µs: debug 9560, 10346 against 9913, 10667; release 6595, 6153 against 5910, 5408.
> - `core/tests/test_light_fresh_digest`, user CPU seconds: debug 3.01, 3.03 against 2.76, 2.78; release 2.23, 2.47 against 1.94, 1.93. `core/tests/test_noise_caves`: debug 0.71, 0.70 against 0.70, 0.69; release 0.34, 0.39 against 0.34, 0.36.
> - The core has no world generation perf test with a fixed workload. `core/tests/test_bench_village` with `CC_VB_WORLD=standard` warms up against a tick limit and made 55 and 42 chunks in two runs of the same seed (user CPU 136 s and 239 s on the base, 276 s and 215 s on the branch), so it measures nothing here. Its superflat run: tick mean 11696 µs [9.6] on the base, 11004 µs [6.9] on the branch.
> - The DIGEST line of `acc_perfframe_bench` differs between two runs of the base itself (opaque 2415245042450052507 and 1788724442913986721), so it does not compare the two builds on this branch.

> [!NOTE]
> Gate of 2026-11-28 on a027135e (`make gate JOBS=6`, default `FPFAST=1`). Lint and build passed. The instrumented test run ended `passed 144595 failed 52`, exit 2, in a worktree without the folder `tmp/`: 21 test programs were run again alone (`RERUN`), 20 of them failed again and `core/tests/acc_us5_pickup` passed alone (the output of its failing parallel run is not in the log). With `tmp/minecraft-26.3-client.jar` and `tmp/Faithful 32x - 26.3.zip` present, the same 21 programs run alone in the same coverage build (`tools/runtests.py --coverage --jobs 1 --only ...`) ended `passed 274 failed 0`. The two gate steps the failed run did not reach were then run on the same build: `tools/coverage.py` over the eight packages reported `1117 objects, 0 uncovered lines`, and `make -C tools tests` exited 0.

> [!NOTE]
> Operator decision of 2026-11-28: "Yes optimize the shims". Changed in `tools/package.mk`: the C of the shim is compiled at `-O2` in the debug build as in the release build (the COBOL stays `-debug`), and at `-O0` in the coverage build (`COVERAGE=1`), set by `COPT`. A stamp file `<build>/<package>/copt<level>.stamp` is a prerequisite of every C object and C test program, so a build folder whose C was compiled at another level compiles it again (14 objects of the shim in the existing debug build, no COBOL object). `tools/tests/test_gate_rules.py` holds four cases for the levels of the three builds and the recompile (three of them failed on the rules before the change).

> [!NOTE]
> Coverage build at `-O2`, tried in a separate build folder on 2026-11-28 against a fresh `-O0` one: the shim's tests ended `passed 1908 failed 0` and `tools/coverage.py` reported `14 objects, 0 uncovered lines` in both. gcov named 2556 executable lines of the 14 sources at `-O0` and 2746 at `-O2`. In `cc_fpfast.c` five lines counted at `-O0` have no count at `-O2` (443 `return;`, 921, 933 and 972 `goto done;`, 1208 `return;`), 82 lines have a count only at `-O2` (declarations and closing braces), and 19 lines have another count (line 79 `return v;`: 402342 and 804684). The coverage build stays at `-O0`.

> [!NOTE]
> Measurements of 2026-11-28 with the shim's C at `-O0` and at `-O2`, COBOL `-debug` in both, the two run in turn. Micro-bench as above (ns per iteration, least of 6 runs in two sessions, load average 22.3 to 23.2 and 15.0 to 15.2; columns: `-O0`, `-O2`):
> - `COMPUTE Z = X * 16 + Y`: 24.7 / 12.5
> - `DIVIDE X BY 16 GIVING Z`: 28.2 / 9.8
> - `COMPUTE SQ = (X + Y) * (X - Y)`: 44.6 / 17.3
> - `IF X * 2 > Y`: 16.8 / 10.7
> - `DIVIDE X BY Y GIVING Q REMAINDER R`: 34.8 / 17.7
> - `COMPUTE Z = X / 4 * 4` (libcob's path): 101.2 / 73.8
> - `COMPUTE E(J) = E(K) * 2 + 1`: 37.6 / 15.7
> - `MOVE 5 TO Z`: 12.8 / 10.9
> - `COMPUTE F = F * 0.5 + X` (float): 60.1 / 14.7
> - `COMPUTE SQ = SQ * 31 + UC` wrapping past 64 bits (libcob's path): 60.5 / 52.6
> - `COMPUTE Z = FUNCTION MOD(X, 16)`: 53.3 / 20.6
> - `MOVE X TO Q`, `MOVE X TO SQ`: 14.2 / 13.1
> - the empty loop: 5.6 / 5.8
> The checksum of the results is the same in both programs.
> `client/tests/test_perf_mesh` of the debug build, the same test program with the `-O0` and the `-O2` shim library, three rounds in turn (load average 16.4 to 16.7), µs per mesh: terrain section 7637, 7846, 7662 against 6945, 6702, 6130; solid section 8931, 8894, 8844 against 7374, 7615, 7100. Its frame with 64 dirty sections: 8784, 14488, 14477 against 11708, 13851, 11539.

> [!NOTE]
> Test runs of 2026-11-28 with the change. `make gate-shim` (coverage build, C at `-O0`): `passed 1908 failed 0`, `14 objects, 0 uncovered lines`, exit 0. The shim's tests in the debug build (C at `-O2`, the three fpfast test programs among them): `passed 1908 failed 0`. Core and client in the debug build (`tools/runtests.py --jobs 6 core client`): `passed 125467 failed 42`; the 27 programs with a failing case were run again alone and failed again. `/tmp/cc-test/generated/vanilla-data/pack.mcmeta`, the generated content those programs read when `CC_GENERATED_DIR` is not set, was missing; three of them run with the `-O0` shim library ended with the same exit status. With `CC_GENERATED_DIR` set to a generated folder the same 27 programs run alone ended `passed 1017 failed 0`. The tools' implementation tests: 253 tests, OK.

