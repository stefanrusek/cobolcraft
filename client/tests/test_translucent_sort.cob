*> TRANSLUCENT-SORT (client/src/translucent-sort.cob; CC-0091) on a mesh made by hand: 300 quads in a row along x, two to a block (so every centre is
*> shared by two quads), each vertex carrying its quad's number after the position. Whatever way the program takes (few quads out of place, or the whole mesh in
*> the opposite order), the result is the same rule: the farthest centre first, quads of one centre in the order they had, every quad moved whole.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-TRANSLUCENT-SORT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY TESTLIB.
 01 WS-ROW                 BINARY-LONG VALUE 1.
 01 WS-S                   BINARY-LONG VALUE 1.
 01 WS-EX                  FLOAT-LONG.
 01 WS-EY                  FLOAT-LONG VALUE 0.5.
 01 WS-EZ                  FLOAT-LONG VALUE 0.
 01 WS-CHANGED             BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-HALF                BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-TORN                BINARY-LONG.
 01 WS-SEEN                BINARY-LONG.
 01 WS-D0                  FLOAT-LONG.
 01 WS-D1                  FLOAT-LONG.
 01 WS-K0                  BINARY-DOUBLE.
 01 WS-K1                  BINARY-DOUBLE.
 01 WS-N3                  PIC 999.
 01 WS-N3B                 PIC 999.
 01 WS-N3C                 PIC 999.
 01 WS-N3D                 PIC 999.
 01 WS-N3E                 PIC 999.
 01 WS-N1                  PIC 9.
 01 WS-MARKS.
    05 WS-MARK             PIC 9 OCCURS 300 TIMES.
 01 WS-MESH.
    05 WS-QUAD OCCURS 300 TIMES.
       10 WS-QV OCCURS 6 TIMES.
          15 WS-X          FLOAT-SHORT.
          15 WS-Y          FLOAT-SHORT.
          15 WS-Z          FLOAT-SHORT.
          15 WS-ID         BINARY-LONG.
          15 FILLER        PIC X(28).
 PROCEDURE DIVISION.
     MOVE LOW-VALUES TO WS-MESH
     PERFORM VARYING WS-Q FROM 1 BY 1 UNTIL WS-Q > 300
         COMPUTE WS-HALF = (WS-Q - 1) / 2
         PERFORM VARYING WS-V FROM 1 BY 1 UNTIL WS-V > 6
             MOVE WS-HALF TO WS-X(WS-Q, WS-V)
             MOVE WS-Q TO WS-ID(WS-Q, WS-V)
         END-PERFORM
         COMPUTE WS-X(WS-Q, 3) = WS-HALF + 1
         MOVE 1 TO WS-Y(WS-Q, 3)
     END-PERFORM
     MOVE 1800 TO WR-TR-COUNT(1, 1)
     SET WR-TR-ADDR(1, 1) TO ADDRESS OF WS-MESH

     MOVE -10 TO WS-EX
     CALL "TRANSLUCENT-SORT" USING CLIENT-STATE WS-ROW WS-S WS-EX WS-EY WS-EZ WS-CHANGED
     MOVE "test translucent sort: 300 quads meshed nearest first come out farthest first, equal centres in their order, whole (changed, bad pairs, torn quads, quads seen, first, last)" TO TL-CASE
     MOVE "1 000 000 300 299 002" TO TL-EXPECTED
     PERFORM SHOW-ORDER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TRANSLUCENT-SORT" USING CLIENT-STATE WS-ROW WS-S WS-EX WS-EY WS-EZ WS-CHANGED
     MOVE "test translucent sort: sorted again for the same eye nothing moves (changed, bad pairs, torn quads, quads seen, first, last)" TO TL-CASE
     MOVE "0 000 000 300 299 002" TO TL-EXPECTED
     PERFORM SHOW-ORDER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE 310 TO WS-EX
     CALL "TRANSLUCENT-SORT" USING CLIENT-STATE WS-ROW WS-S WS-EX WS-EY WS-EZ WS-CHANGED
     MOVE "test translucent sort: for an eye on the other side the order is the opposite one (changed, bad pairs, torn quads, quads seen, first, last)" TO TL-CASE
     MOVE "1 000 000 300 001 300" TO TL-EXPECTED
     PERFORM SHOW-ORDER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   One quad out of place: the quad at place 150 (number 150, centre 74.5) is put at x 200 (centre 200.5), nearer to the eye at 310 than every other.
     PERFORM VARYING WS-V FROM 1 BY 1 UNTIL WS-V > 6
         MOVE 200 TO WS-X(150, WS-V)
     END-PERFORM
     MOVE 201 TO WS-X(150, 3)
     CALL "TRANSLUCENT-SORT" USING CLIENT-STATE WS-ROW WS-S WS-EX WS-EY WS-EZ WS-CHANGED
     MOVE "test translucent sort: one quad moved 126 blocks toward the eye is put in its place, the last (changed, bad pairs, torn quads, quads seen, first, last)" TO TL-CASE
     MOVE "1 000 000 300 001 150" TO TL-EXPECTED
     PERFORM SHOW-ORDER
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   No quads: nothing to do.
     MOVE 0 TO WR-TR-COUNT(1, 1)
     MOVE 9 TO WS-CHANGED
     CALL "TRANSLUCENT-SORT" USING CLIENT-STATE WS-ROW WS-S WS-EX WS-EY WS-EZ WS-CHANGED
     MOVE "test translucent sort: a mesh without quads is left as it is (changed)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-CHANGED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The order of the mesh for the eye WS-EX: neighbouring pairs where the first is nearer than the second, or as far with the larger number (bad pairs); quads
*> whose six vertices do not carry one number (torn); different numbers seen; the numbers of the first and the last quad.
 SHOW-ORDER.
     MOVE 0 TO WS-BAD WS-TORN WS-SEEN
     MOVE ALL "0" TO WS-MARKS
     PERFORM VARYING WS-Q FROM 1 BY 1 UNTIL WS-Q > 300
         PERFORM VARYING WS-V FROM 2 BY 1 UNTIL WS-V > 6
             IF WS-ID(WS-Q, WS-V) NOT = WS-ID(WS-Q, 1)
                 ADD 1 TO WS-TORN
                 EXIT PERFORM
             END-IF
         END-PERFORM
         MOVE WS-ID(WS-Q, 1) TO WS-V
         IF WS-V >= 1 AND WS-V <= 300
             IF WS-MARK(WS-V) = 0
                 ADD 1 TO WS-SEEN
             END-IF
             MOVE 1 TO WS-MARK(WS-V)
         END-IF
         IF WS-Q < 300
             COMPUTE WS-D0 = (WS-X(WS-Q, 1) + WS-X(WS-Q, 3)) / 2 - WS-EX
             COMPUTE WS-D1 = (WS-X(WS-Q + 1, 1) + WS-X(WS-Q + 1, 3)) / 2 - WS-EX
             COMPUTE WS-K0 = WS-D0 * WS-D0 * 256
             COMPUTE WS-K1 = WS-D1 * WS-D1 * 256
             IF WS-K0 < WS-K1 OR (WS-K0 = WS-K1 AND WS-ID(WS-Q, 1) > WS-ID(WS-Q + 1, 1))
                 ADD 1 TO WS-BAD
             END-IF
         END-IF
     END-PERFORM
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-BAD TO WS-N3
     MOVE WS-TORN TO WS-N3B
     MOVE WS-SEEN TO WS-N3C
     MOVE WS-CHANGED TO WS-N1
     MOVE WS-ID(1, 1) TO WS-N3D
     MOVE WS-ID(300, 1) TO WS-N3E
     STRING WS-N1 " " WS-N3 " " WS-N3B " " WS-N3C " " WS-N3D " " WS-N3E DELIMITED BY SIZE INTO TL-OBSERVED.
 END PROGRAM TEST-TRANSLUCENT-SORT.
