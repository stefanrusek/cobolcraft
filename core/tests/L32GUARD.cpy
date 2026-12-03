*> Procedure of the light guard tests (data in L32GUARDWS.cpy; CC-0068): the world is open, GD-DIM, GD-LAMP (a state that emits 15), GD-SOLID (an opaque full block),
*> GD-WORLD and GD-EXPECT are set. The chunks x -3 to 2, z -2 to 2 are loaded, x -2 to 1, z -1 to 1 lit by their first use (WORLD-CHUNK). GD-TOP is the highest
*> non-air cell of the columns x -3 to 2, z 6 to 10; GD-SEAM the first Y above GD-TOP + 3 that is the top row of a section; GD-ROOF = GD-SEAM + 2. Every change goes through
*> LIGHT-SET-BLOCK. Fingerprint 1: after generation lighting. Then set: a lamp at (-1, top + 2, 8) beside the chunk border, a lamp at (0, seam, 8) under the section border,
*> a roof of solids x -3 to 2, z 6 to 10 at the roof Y (across the chunk border, its shadow across the section border), solids at (-1, seam + 1, 8) and (0, seam, 9):
*> fingerprint 2. Then: the first lamp removed, the roof cells of x below 0 removed, a lamp set at (-2, top + 1, 7): fingerprint 3. Then everything removed: fingerprint 4,
*> which equals fingerprint 1.
 GUARD-RUN.
     MOVE "N" TO TL-MODE
     PERFORM VARYING GD-I FROM 0 BY 1 UNTIL GD-I > 255
         DIVIDE GD-I BY 16 GIVING GD-V REMAINDER GD-J
         COMPUTE GD-NIB(GD-I + 1) = GD-V + GD-J
     END-PERFORM
     PERFORM VARYING GD-CZ FROM -2 BY 1 UNTIL GD-CZ > 2
         PERFORM VARYING GD-CX FROM -3 BY 1 UNTIL GD-CX > 2
             CALL "WORLD-CHUNK-LOAD" USING GD-DIM GD-CX GD-CZ GD-ROW
         END-PERFORM
     END-PERFORM
     PERFORM VARYING GD-CZ FROM -1 BY 1 UNTIL GD-CZ > 1
         PERFORM VARYING GD-CX FROM -2 BY 1 UNTIL GD-CX > 1
             CALL "WORLD-CHUNK" USING GD-DIM GD-CX GD-CZ GD-ROW
         END-PERFORM
     END-PERFORM
     MOVE 0 TO GD-TOP
     MOVE 0 TO GD-CZ
     PERFORM VARYING GD-X FROM -3 BY 1 UNTIL GD-X > 2
         MOVE -1 TO GD-CX
         COMPUTE GD-LX = GD-X + 16
         IF GD-X >= 0
             MOVE 0 TO GD-CX
             MOVE GD-X TO GD-LX
         END-IF
         CALL "WORLD-FIND" USING GD-DIM GD-CX GD-CZ GD-ROW
         SET ADDRESS OF CE-CHUNK TO CK-ADDR(GD-ROW)
         PERFORM VARYING GD-Z FROM 6 BY 1 UNTIL GD-Z > 10
             PERFORM VARYING GD-Y FROM 0 BY 1 UNTIL GD-Y >= DM-HEIGHT(GD-DIM)
                 COMPUTE GD-CELL = GD-Y * 256 + GD-Z * 16 + GD-LX + 1
                 IF CE-STATE(GD-CELL) NOT = 0 AND GD-Y > GD-TOP
                     MOVE GD-Y TO GD-TOP
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     COMPUTE GD-SEAM = GD-TOP + 4
     PERFORM UNTIL FUNCTION MOD(GD-SEAM, 16) = 15
         ADD 1 TO GD-SEAM
     END-PERFORM
     COMPUTE GD-ROOF = GD-SEAM + 2
     ADD DM-MIN-Y(GD-DIM) TO GD-TOP GD-SEAM GD-ROOF
     PERFORM TAKE-FINGERPRINT
*>   the sets
     MOVE GD-LAMP TO GD-STATE
     MOVE -1 TO GD-X
     COMPUTE GD-Y = GD-TOP + 2
     MOVE 8 TO GD-Z
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-STATE
     MOVE 0 TO GD-X
     MOVE GD-SEAM TO GD-Y
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-STATE
     MOVE GD-SOLID TO GD-STATE
     MOVE GD-ROOF TO GD-Y
     PERFORM VARYING GD-X FROM -3 BY 1 UNTIL GD-X > 2
         PERFORM VARYING GD-Z FROM 6 BY 1 UNTIL GD-Z > 10
             CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-STATE
         END-PERFORM
     END-PERFORM
     MOVE -1 TO GD-X
     COMPUTE GD-Y = GD-SEAM + 1
     MOVE 8 TO GD-Z
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-STATE
     MOVE 0 TO GD-X
     MOVE GD-SEAM TO GD-Y
     MOVE 9 TO GD-Z
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-STATE
     PERFORM TAKE-FINGERPRINT
*>   part removed, one lamp more
     MOVE -1 TO GD-X
     COMPUTE GD-Y = GD-TOP + 2
     MOVE 8 TO GD-Z
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-AIR
     MOVE GD-ROOF TO GD-Y
     PERFORM VARYING GD-X FROM -3 BY 1 UNTIL GD-X > -1
         PERFORM VARYING GD-Z FROM 6 BY 1 UNTIL GD-Z > 10
             CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-AIR
         END-PERFORM
     END-PERFORM
     MOVE -2 TO GD-X
     COMPUTE GD-Y = GD-TOP + 1
     MOVE 7 TO GD-Z
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-LAMP
     PERFORM TAKE-FINGERPRINT
*>   everything removed
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-AIR
     MOVE 0 TO GD-X
     MOVE GD-SEAM TO GD-Y
     MOVE 8 TO GD-Z
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-AIR
     MOVE 9 TO GD-Z
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-AIR
     MOVE -1 TO GD-X
     COMPUTE GD-Y = GD-SEAM + 1
     MOVE 8 TO GD-Z
     CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-AIR
     MOVE GD-ROOF TO GD-Y
     PERFORM VARYING GD-X FROM 0 BY 1 UNTIL GD-X > 2
         PERFORM VARYING GD-Z FROM 6 BY 1 UNTIL GD-Z > 10
             CALL "LIGHT-SET-BLOCK" USING GD-DIM GD-X GD-Y GD-Z GD-AIR
         END-PERFORM
     END-PERFORM
     PERFORM TAKE-FINGERPRINT
     PERFORM VARYING GD-I FROM 1 BY 1 UNTIL GD-I > 3
         EVALUATE GD-I
             WHEN 1
                 MOVE "after generation lighting" TO GD-NAME
             WHEN 2
                 MOVE "after the sets" TO GD-NAME
             WHEN 3
                 MOVE "after the partial removal" TO GD-NAME
         END-EVALUATE
         MOVE SPACES TO TL-CASE
         STRING "test light 32 guard " DELIMITED BY SIZE GD-WORLD DELIMITED BY SPACE " world: sum of all light nibbles " DELIMITED BY SIZE
             GD-NAME DELIMITED BY SIZE INTO TL-CASE
         MOVE GD-E-SUM(GD-I) TO TL-EXPECTED-N
         MOVE GD-R-SUM(GD-I) TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE SPACES TO TL-CASE
         STRING "test light 32 guard " DELIMITED BY SIZE GD-WORLD DELIMITED BY SPACE " world: hash of all light bytes " DELIMITED BY SIZE
             GD-NAME DELIMITED BY SIZE INTO TL-CASE
         MOVE GD-E-HASH(GD-I) TO TL-EXPECTED-N
         MOVE GD-R-HASH(GD-I) TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
     MOVE SPACES TO TL-CASE
     STRING "test light 32 guard " DELIMITED BY SIZE GD-WORLD DELIMITED BY SPACE
         " world: after everything is removed the sum is that of generation lighting" DELIMITED BY SIZE INTO TL-CASE
     MOVE GD-R-SUM(1) TO TL-EXPECTED-N
     MOVE GD-R-SUM(4) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO TL-CASE
     STRING "test light 32 guard " DELIMITED BY SIZE GD-WORLD DELIMITED BY SPACE
         " world: after everything is removed the hash is that of generation lighting" DELIMITED BY SIZE INTO TL-CASE
     MOVE GD-R-HASH(1) TO TL-EXPECTED-N
     MOVE GD-R-HASH(4) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     .

 TAKE-FINGERPRINT.
     MOVE 0 TO GD-SUM GD-HASH
     PERFORM VARYING GD-CZ FROM -1 BY 1 UNTIL GD-CZ > 1
         PERFORM VARYING GD-CX FROM -2 BY 1 UNTIL GD-CX > 1
             CALL "WORLD-FIND" USING GD-DIM GD-CX GD-CZ GD-ROW
             SET ADDRESS OF CE-CHUNK TO CK-ADDR(GD-ROW)
             PERFORM VARYING GD-J FROM 1 BY 1 UNTIL GD-J > 53248
                 MOVE CE-SKY(GD-J) TO GD-V
                 ADD GD-NIB(GD-V + 1) TO GD-SUM
                 COMPUTE GD-HASH = FUNCTION MOD(GD-HASH * 31 + GD-V, 1000000007)
             END-PERFORM
             PERFORM VARYING GD-J FROM 1 BY 1 UNTIL GD-J > 53248
                 MOVE CE-BLOCK-LIGHT(GD-J) TO GD-V
                 ADD GD-NIB(GD-V + 1) TO GD-SUM
                 COMPUTE GD-HASH = FUNCTION MOD(GD-HASH * 31 + GD-V, 1000000007)
             END-PERFORM
         END-PERFORM
     END-PERFORM
     ADD 1 TO GD-STEP
     MOVE GD-SUM TO GD-R-SUM(GD-STEP)
     MOVE GD-HASH TO GD-R-HASH(GD-STEP)
     .
