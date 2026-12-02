---
spile: ticket
id: CC-0092
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-30
relations:
  depends_on: []
  relates_to: [CC-0081, CC-0093]
  supersedes: []
implementation:
  branch: 011-build-speed
  pr: https://github.com/stefanrusek/cobolcraft/pull/13
---

# CC-0092: Core test helpers are compiled once per build tree

## Summary
The core test helpers (the 55 programs of core/tests/CORETEST.cpy) are translated and compiled once per build tree into
one object that every core test program links, as tools/testlib's testassert.o is, instead of being copied as source
into each of the core's test programs. The generated C of a typical core test program shrinks from about 41,000 lines
to a few hundred or thousand, so building the core tests from scratch costs much less.

## User Stories

### As a Contributor, I want the core tests to build without recompiling the shared helpers in every program
- Given a build tree without core test programs, When the core tests are built, Then the helpers are compiled once into
  build/core/tests/coretest.o and each test program compiles only its own source and links that object.
- Given a test program that interposes a library program (core/tests/NOSPAWN.cpy, JIGSEAM.cpy), When it runs, Then the
  library and the helpers reach the test's definition, as before.
- Given a coverage build, When the gate checks coverage, Then the lines attributed to production sources and the 100
  percent check are the same as before.

## Functional Requirements
- FR-001: tools/package.mk compiles each TEST_HELPERS source of a package once per build tree and links the object into
  every test program and generated contract test of the package.
- FR-002: The helper programs stay in CORETEST.cpy; a test program's own COPY CORETEST. adds nothing to it.
- FR-003: Lint checks the helpers once (core/tests/coretest.cob), not inside each test program.
