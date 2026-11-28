---
spile: ticket
id: CC-0074
type: feature
status: implementing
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
