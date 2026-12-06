*> The arrival-first rule on the client (CC-0205; client/src/mesher.cob MESH-DIRTY): after a teleport the chunks of the new view arrive in any order (the ones a
*> generation worker finished first), and the mesh queue takes the chunk under the player first, then the eight chunks of its ring, then the rest, whatever the order
*> in which the replica got them. 25 rows (the 5 x 5 chunks around chunk (100, 0)), each with one section of terrain that was never meshed, created farthest
*> ring first; the player stands in chunk (100, 0); every frame meshes one section (the clock is injected: MB-FAKE, 4000 us a section, budget 1000 us).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ARRIVAL-MESH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CELLS.
 COPY TESTLIB.
 01 WS-ROWS.
    05 WS-ROW              BINARY-LONG OCCURS 25 TIMES.
 01 WS-N                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-RW                  BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-BIG                 BINARY-LONG VALUE 64.
 01 WS-FRAME               BINARY-LONG.
 01 WS-CENTRE              BINARY-LONG.
 01 WS-INNER               BINARY-LONG.
 01 WS-OUTER               BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "PACK-STACK-INIT" USING CLIENT-STATE
     CALL "ATLAS-BUILD" USING CLIENT-STATE
     CALL "MODELS-BAKE" USING CLIENT-STATE
     MOVE 384 TO PL-HEIGHT
     MOVE 1000 TO SK-U
*>   The rows, ring 2 first, then ring 1, the arrival chunk last (the order a view arrives in when the far chunks were finished first).
     MOVE 0 TO WS-N
     PERFORM VARYING WS-R FROM 2 BY -1 UNTIL WS-R < 0
         PERFORM VARYING WS-DZ FROM -2 BY 1 UNTIL WS-DZ > 2
             PERFORM VARYING WS-DX FROM -2 BY 1 UNTIL WS-DX > 2
                 IF FUNCTION MAX(FUNCTION ABS(WS-DX), FUNCTION ABS(WS-DZ)) = WS-R
                     ADD 1 TO WS-N
                     COMPUTE WS-CX = 100 + WS-DX
                     MOVE WS-DZ TO WS-CZ
                     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW(WS-N)
                     MOVE WS-ROW(WS-N) TO WS-RW
                     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-RW)
                     MOVE ALL X"FF" TO CE-SKYS
                     PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 15
                         PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
                             COMPUTE WS-H = 6 + FUNCTION MOD(WS-X * 7 + WS-Z * 13 + WS-N, 5)
                             PERFORM VARYING WS-Y FROM 0 BY 1 UNTIL WS-Y >= WS-H
                                 COMPUTE WS-CELL = WS-Y * 256 + WS-Z * 16 + WS-X + 1
                                 MOVE 2 TO CE-STATE(WS-CELL)
                             END-PERFORM
                         END-PERFORM
                     END-PERFORM
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   Only the terrain section of each row waits, never meshed.
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 25
         MOVE WS-ROW(WS-N) TO WS-RW
         PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > CL-MAX-SECTIONS
             MOVE 0 TO WR-DIRTY(WS-RW, WS-R)
         END-PERFORM
         MOVE 1 TO WR-DIRTY(WS-RW, 1)
         MOVE 0 TO WR-MESHED(WS-RW, 1)
         MOVE 0 TO WR-KIND(WS-RW, 1)
     END-PERFORM
     MOVE 1 TO MB-FAKE
     MOVE 1000 TO MB-BUDGET-US
     MOVE 4000 TO MB-FAKE-STEP
*>   The teleport: the player is in chunk (100, 0), at section 1.
     MOVE 1608.5 TO PL-X
     MOVE 8.5 TO PL-Z
     MOVE 8 TO PL-Y
     MOVE 0 TO PL-MIN-Y
     MOVE 0 TO MB-FAKE-NOW
     CALL "MESH-DIRTY" USING CLIENT-STATE WS-BIG
     PERFORM COUNT-MESHED
     MOVE "arrival mesh: the first frame after the teleport meshes the arrival chunk and no other (centre 1, ring 0, beyond 0)" TO TL-CASE
     COMPUTE TL-OBSERVED-N = WS-CENTRE * 100 + WS-INNER * 10 + WS-OUTER
     MOVE 100 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM VARYING WS-FRAME FROM 1 BY 1 UNTIL WS-FRAME > 8
         MOVE 0 TO MB-FAKE-NOW
         CALL "MESH-DIRTY" USING CLIENT-STATE WS-BIG
     END-PERFORM
     PERFORM COUNT-MESHED
     MOVE "arrival mesh: the next eight frames mesh the eight chunks of the ring and none beyond (ring 8, beyond 0)" TO TL-CASE
     COMPUTE TL-OBSERVED-N = WS-INNER * 100 + WS-OUTER
     MOVE 800 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM VARYING WS-FRAME FROM 1 BY 1 UNTIL WS-FRAME > 16
         MOVE 0 TO MB-FAKE-NOW
         CALL "MESH-DIRTY" USING CLIENT-STATE WS-BIG
     END-PERFORM
     PERFORM COUNT-MESHED
     MOVE "arrival mesh: the rest of the view follows (beyond the ring 16)" TO TL-CASE
     MOVE WS-OUTER TO TL-OBSERVED-N
     MOVE 16 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     GOBACK.

 COUNT-MESHED.
     MOVE 0 TO WS-CENTRE WS-INNER WS-OUTER
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 25
         MOVE WS-ROW(WS-N) TO WS-RW
         IF WR-DIRTY(WS-RW, 1) = 0
             EVALUATE TRUE
                 WHEN WS-N = 25
                     ADD 1 TO WS-CENTRE
                 WHEN WS-N > 16
                     ADD 1 TO WS-INNER
                 WHEN OTHER
                     ADD 1 TO WS-OUTER
             END-EVALUATE
         END-IF
     END-PERFORM.
 END PROGRAM TEST-ARRIVAL-MESH.
 COPY CLTEST.
