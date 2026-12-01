*> The core test helpers as one object (CC-0092; test infrastructure, excluded from coverage). tools/package.mk compiles this
*> once per build tree into <build>/core/tests/coretest.o (TEST_HELPERS in core/Makefile) and links it into every core test
*> program, as tools/testlib's testassert.o. The helpers themselves stay in CORETEST.cpy, inside >>IF CORETEST-OBJECT
*> IS DEFINED: a test program's own COPY CORETEST. adds nothing, so the 55 helper programs are translated and compiled
*> here only, not again in each test program.
 >>DEFINE CORETEST-OBJECT AS 1
 COPY CORETEST.
