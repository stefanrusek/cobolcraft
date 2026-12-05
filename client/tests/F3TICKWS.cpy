*> Data of the tick-by-tick acceptance tests of feature 003, user story 1 (test infrastructure; paragraphs in F3TICK.cpy).
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY CTBSHAPE.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-KEY                 BINARY-LONG.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-N                   BINARY-LONG.
 01 WS-FIRST-KEY           BINARY-LONG VALUE 0.
 01 WS-FIRST-KIND          BINARY-LONG VALUE 0.
 01 WS-LIST                PIC X(700).
 01 WS-KIND                BINARY-LONG.
 01 WS-NAME                PIC X(150).
 01 WS-TOKEN               PIC X(16).
 01 WS-PTR                 BINARY-LONG.
 01 WS-TICK                BINARY-LONG.
 01 WS-TICK-ED             PIC ZZ9.
 01 WS-WANT                FLOAT-LONG.
 01 WS-GOT                 FLOAT-LONG.
 01 WS-PREV-X              FLOAT-LONG.
 01 WS-PREV-Y              FLOAT-LONG.
 01 WS-PREV-Z              FLOAT-LONG.
 01 WS-TOTAL               FLOAT-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-Z1                  BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
