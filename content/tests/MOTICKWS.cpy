*> Data of the tick-by-tick tests of the motion engine (test infrastructure; test_motion_examples_jump, _air and _move). The paragraphs
*> are MOTICK.cpy.
 COPY TESTLIB.
 COPY CONTENT.
 COPY CTMOTION.
 COPY CTMWORLD.
 COPY CTBSHAPE.
 01 WS-KEY                  PIC X(40).
 01 WS-TAG                  PIC X(112).
 01 WS-PROPS                PIC X(80).
 01 WS-STONE                BINARY-LONG.
 01 WS-ICE                  BINARY-LONG.
 01 WS-HONEY                BINARY-LONG.
 01 WS-SOUL                 BINARY-LONG.
 01 WS-SLIME                BINARY-LONG.
 01 WS-FENCE                BINARY-LONG.
 01 WS-WATER                BINARY-LONG.
 01 WS-FLOOR                BINARY-LONG.
 01 WS-CX                   BINARY-LONG.
 01 WS-CY                   BINARY-LONG.
 01 WS-CZ                   BINARY-LONG.
 01 WS-Z0                   BINARY-LONG.
 01 WS-Z1                   BINARY-LONG.
 01 WS-LIST                 PIC X(700).
 01 WS-LIST2                PIC X(700).
 01 WS-KIND1                BINARY-LONG.
 01 WS-KIND2                BINARY-LONG.
 01 WS-KIND                 BINARY-LONG.
 01 WS-NAME                 PIC X(150).
 01 WS-TOKEN                PIC X(16).
 01 WS-TOKEN2               PIC X(16).
 01 WS-PTR                  BINARY-LONG.
 01 WS-PTR2                 BINARY-LONG.
 01 WS-TICK                 BINARY-LONG.
 01 WS-TICK-ED              PIC ZZ9.
 01 WS-N                    BINARY-LONG.
 01 WS-WANT                 FLOAT-LONG.
 01 WS-GOT                  FLOAT-LONG.
 01 WS-PREV-X               FLOAT-LONG.
 01 WS-PREV-Y               FLOAT-LONG.
 01 WS-PREV-Z               FLOAT-LONG.
 01 WS-BASE-Y               FLOAT-LONG.
 01 WS-TOTAL                FLOAT-LONG.
 01 WS-HOLD-FORWARD         FLOAT-LONG VALUE 0.
 01 WS-HOLD-JUMP            BINARY-LONG VALUE 0.
 01 WS-FLUIDS               BINARY-LONG VALUE 0.
 01 WS-BLOCKS               BINARY-LONG VALUE 0.
 01 WS-F                    FLOAT-SHORT.
 01 WS-VECTOR.
    05 WS-V                 FLOAT-LONG OCCURS 3 TIMES.
 01 WS-MKIND                BINARY-LONG VALUE 0.
 01 WS-OX                   BINARY-LONG.
 01 WS-OY                   BINARY-LONG.
 01 WS-OZ                   BINARY-LONG.
 01 WS-WHICH                BINARY-LONG.
