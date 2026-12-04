*> Data of the light guard tests (test_light_32_guard.cob, test_light_32_guard_std.cob; procedure in L32GUARD.cpy): the scene, the fingerprint of the light of the
*> twelve lit chunks (chunk x -2 to 1, z -1 to 1): GD-SUM the sum of all sky and block nibbles, GD-HASH a hash over every light byte in order (h = (h * 31 + byte) mod 1000000007).
 01 GD-DIM                 BINARY-LONG VALUE 1.
 01 GD-LAMP                BINARY-LONG.
 01 GD-SOLID               BINARY-LONG.
 01 GD-AIR                 BINARY-LONG VALUE 0.
 01 GD-STATE               BINARY-LONG.
 01 GD-CX                  BINARY-LONG.
 01 GD-CZ                  BINARY-LONG.
 01 GD-ROW                 BINARY-LONG.
 01 GD-X                   BINARY-LONG.
 01 GD-Y                   BINARY-LONG.
 01 GD-Z                   BINARY-LONG.
 01 GD-LX                  BINARY-LONG.
 01 GD-I                   BINARY-LONG.
 01 GD-J                   BINARY-LONG.
 01 GD-V                   BINARY-LONG.
 01 GD-CELL                BINARY-LONG.
 01 GD-TOP                 BINARY-LONG.
 01 GD-SEAM                BINARY-LONG.
 01 GD-ROOF                BINARY-LONG.
 01 GD-STEP                BINARY-LONG VALUE 0.
 01 GD-SUM                 BINARY-DOUBLE.
 01 GD-HASH                BINARY-DOUBLE.
 01 GD-NIBS.
    05 GD-NIB              BINARY-LONG OCCURS 256 TIMES.
 01 GD-RESULTS.
    05 GD-RESULT           OCCURS 4 TIMES.
       10 GD-R-SUM         BINARY-DOUBLE.
       10 GD-R-HASH        BINARY-DOUBLE.
 01 GD-EXPECTS.
    05 GD-EXPECT           OCCURS 3 TIMES.
       10 GD-E-SUM         BINARY-DOUBLE.
       10 GD-E-HASH        BINARY-DOUBLE.
 01 GD-NAME                PIC X(40).
 01 GD-WORLD               PIC X(12).
