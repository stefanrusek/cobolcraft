*> The client test helpers as one object (CC-0092 pattern; test infrastructure, excluded from coverage). tools/package.mk compiles
*> this once per build tree into <build>/client/tests/cltest.o (TEST_HELPERS in client/Makefile) and links it into every client
*> test program, as tools/testlib's testassert.o. The helpers themselves stay in CLTEST.cpy, inside >>IF CLTEST-OBJECT
*> IS DEFINED: a test program's own COPY CLTEST. adds nothing, so the 61 helper programs are translated and compiled here
*> only, not again in each test program.
 >>DEFINE CLTEST-OBJECT AS 1
 COPY CLTEST.
