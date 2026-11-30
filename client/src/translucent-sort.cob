*> The order of the translucent quads inside a section (CC-0091). The translucent mesh of a section is drawn with alpha blending and without depth write
*> (shim-abi section 9), so where two of its quads overlap on the screen the one drawn later is painted over the other, whichever is nearer: in the mesher's
*> order (cell by cell) a face of ice was painted over by the water behind it in one cell and not in the next, a wedge per block. docs/protocol states no rule for
*> the order of the translucent quads inside a section (12, 29a, 08 and 24 part 1 hold none); the choice of this first version is the usual one for blended
*> geometry: back to front by the squared distance from the eye to the quad's centre. Two quads that cut through each other, or a large quad beside small
*> ones, can still be in the wrong order: a centre is one point of a quad.
*> TRANSLUCENT-SORT USING CLIENT-STATE, row, section, eye x, y, z (FLOAT-LONG, relative to the section's lowest corner, as the mesh's positions are), changed out
*> (BINARY-LONG): puts the quads (six vertices of 44 bytes each; the first and the third are opposite corners, so their middle is the centre) of the section's
*> translucent mesh in that order, the farthest first, in place, and tells whether any quad moved (1) or the order already was that (0). The key is the squared
*> distance in 256ths of a squared block, as an integer. The order is found in one of two ways with one result (both stable: quads of one key keep their order):
*> first by insertion, which costs little when few quads are out of place (a section sorted before, the eye a little farther on; a mesh of a few quads);
*> when that has moved more than CL-TSORT-SHIFTS places per quad (a new mesh in the mesher's order, an eye on the other side), a radix sort by the bytes of
*> the key starts again from the mesh's order (one pass per byte of the range of the keys: its cost grows with the number of quads only).
*> RENDER-LIST-BUILD decides when a section is sorted (render-list.cob).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TRANSLUCENT-SORT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-K                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-J1                  BINARY-LONG.
 01 WS-SHIFTS              BINARY-LONG.
 01 WS-LIMIT               BINARY-LONG.
 01 WS-RADIX               BINARY-LONG.
 01 WS-K-0                 BINARY-LONG VALUE 0.
 01 WS-K-1                 BINARY-LONG VALUE 1.
 01 WS-K-2                 BINARY-LONG VALUE 2.
 01 WS-EX2                 FLOAT-LONG.
 01 WS-EY2                 FLOAT-LONG.
 01 WS-EZ2                 FLOAT-LONG.
*> The keys in the order found so far (insertion).
 01 WS-SORTED-KEYS.
    05 WS-SK               BINARY-LONG OCCURS 24576 TIMES.
 01 WS-N                   BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-BYTES               BINARY-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-KEYS.
    05 WS-KEY              BINARY-LONG OCCURS 24576 TIMES.
 01 WS-ORDER.
    05 WS-A                BINARY-LONG OCCURS 24576 TIMES.
 01 WS-SCRATCH.
    05 WS-SQ               PIC X(264) OCCURS 24576 TIMES.
*> The mesh as quads (147456 vertices at most: the mesher's translucent list).
 01 B-QUADS BASED.
    05 B-QUAD OCCURS 24576 TIMES.
       10 B-QV OCCURS 6 TIMES.
          15 B-QX          FLOAT-SHORT.
          15 B-QY          FLOAT-SHORT.
          15 B-QZ          FLOAT-SHORT.
          15 FILLER        PIC X(32).
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-S                    BINARY-LONG.
 01 L-EX                   FLOAT-LONG.
 01 L-EY                   FLOAT-LONG.
 01 L-EZ                   FLOAT-LONG.
 01 L-CHANGED              BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-S L-EX L-EY L-EZ L-CHANGED.
     MOVE 0 TO L-CHANGED
     COMPUTE WS-N = WR-TR-COUNT(L-ROW, L-S) / 6
     SET ADDRESS OF B-QUADS TO WR-TR-ADDR(L-ROW, L-S)
*>   The keys: the squared distance from the eye to the middle of the first and the third vertex (their sum less twice the eye is twice the offset, so its
*>   square times 64 is the square of the offset times 256).
     COMPUTE WS-EX2 = L-EX * 2
     COMPUTE WS-EY2 = L-EY * 2
     COMPUTE WS-EZ2 = L-EZ * 2
     PERFORM VARYING WS-Q FROM WS-K-1 BY 1 UNTIL WS-Q > WS-N
         COMPUTE WS-DX = B-QX(WS-Q, 1) + B-QX(WS-Q, 3) - WS-EX2
         COMPUTE WS-DY = B-QY(WS-Q, 1) + B-QY(WS-Q, 3) - WS-EY2
         COMPUTE WS-DZ = B-QZ(WS-Q, 1) + B-QZ(WS-Q, 3) - WS-EZ2
         COMPUTE WS-T = (WS-DX * WS-DX + WS-DY * WS-DY + WS-DZ * WS-DZ) * 64
         MOVE WS-T TO WS-KEY(WS-Q)
         MOVE WS-T TO WS-SK(WS-Q)
         MOVE WS-Q TO WS-A(WS-Q)
     END-PERFORM
*>   By insertion: each quad in turn goes up past the nearer ones before it. WS-A(place) is the quad that comes to that place.
     COMPUTE WS-LIMIT = WS-N * CL-TSORT-SHIFTS
     MOVE WS-K-0 TO WS-SHIFTS
     MOVE WS-K-0 TO WS-RADIX
     PERFORM VARYING WS-I FROM WS-K-2 BY 1 UNTIL WS-I > WS-N
         MOVE WS-SK(WS-I) TO WS-K
         MOVE WS-I TO WS-J1
         MOVE WS-I TO WS-J
         SUBTRACT 1 FROM WS-J
         PERFORM UNTIL WS-J < 1
             IF WS-SK(WS-J) >= WS-K
                 EXIT PERFORM
             END-IF
             MOVE WS-SK(WS-J) TO WS-SK(WS-J1)
             MOVE WS-A(WS-J) TO WS-A(WS-J1)
             MOVE WS-J TO WS-J1
             SUBTRACT 1 FROM WS-J
             ADD 1 TO WS-SHIFTS
         END-PERFORM
         IF WS-J1 NOT = WS-I
             MOVE WS-K TO WS-SK(WS-J1)
             MOVE WS-I TO WS-A(WS-J1)
         END-IF
         IF WS-SHIFTS > WS-LIMIT
             MOVE WS-K-1 TO WS-RADIX
             EXIT PERFORM
         END-IF
     END-PERFORM
     IF WS-RADIX = 1
         CALL "TRANSLUCENT-RADIX" USING WS-N WS-KEYS WS-ORDER
     END-IF
*>   The first quad that is not in its place; with none the mesh is left as it is.
     MOVE 1 TO WS-I
     PERFORM UNTIL WS-I > WS-N
         IF WS-A(WS-I) NOT = WS-I
             MOVE 1 TO L-CHANGED
             EXIT PERFORM
         END-IF
         ADD 1 TO WS-I
     END-PERFORM
     IF L-CHANGED = 1
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
             MOVE B-QUAD(WS-A(WS-I)) TO WS-SQ(WS-I)
         END-PERFORM
         COMPUTE WS-BYTES = WS-N * 264
         MOVE WS-SCRATCH(1:WS-BYTES) TO B-QUADS(1:WS-BYTES)
     END-IF
     GOBACK.
 END PROGRAM TRANSLUCENT-SORT.

*> TRANSLUCENT-RADIX USING the number of quads, their keys (by quad), the order out (the quad of each place): the quads by key, the largest first, quads of one
*> key in the mesh's order. A radix sort by each byte of (largest key - key), the lowest byte first; one pass per byte of the range of the keys.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TRANSLUCENT-RADIX.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-Q                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-POS                 BINARY-LONG.
 01 WS-BYTES               BINARY-LONG.
 01 WS-MIN                 BINARY-LONG.
 01 WS-MAX                 BINARY-LONG.
 01 WS-RANGE               BINARY-DOUBLE.
 01 WS-DIV                 BINARY-DOUBLE.
 01 WS-DIGITS.
    05 WS-DIGIT            BINARY-LONG OCCURS 24576 TIMES.
 01 WS-NEXT-ORDER.
    05 WS-B                BINARY-LONG OCCURS 24576 TIMES.
 01 WS-COUNTS.
    05 WS-CNT              BINARY-LONG OCCURS 256 TIMES.
 LINKAGE SECTION.
 01 L-N                    BINARY-LONG.
 01 L-KEYS.
    05 L-KEY               BINARY-LONG OCCURS 24576 TIMES.
 01 L-ORDER.
    05 L-A                 BINARY-LONG OCCURS 24576 TIMES.
 PROCEDURE DIVISION USING L-N L-KEYS L-ORDER.
     MOVE 2147483647 TO WS-MIN
     MOVE 0 TO WS-MAX
     PERFORM VARYING WS-Q FROM 1 BY 1 UNTIL WS-Q > L-N
         MOVE L-KEY(WS-Q) TO WS-T
         MOVE WS-Q TO L-A(WS-Q)
         IF WS-T < WS-MIN
             MOVE WS-T TO WS-MIN
         END-IF
         IF WS-T > WS-MAX
             MOVE WS-T TO WS-MAX
         END-IF
     END-PERFORM
     COMPUTE WS-RANGE = WS-MAX - WS-MIN
     MOVE 1 TO WS-DIV
     PERFORM UNTIL WS-DIV > WS-RANGE
         MOVE LOW-VALUES TO WS-COUNTS
         PERFORM VARYING WS-Q FROM 1 BY 1 UNTIL WS-Q > L-N
             COMPUTE WS-T = (WS-MAX - L-KEY(WS-Q)) / WS-DIV
             DIVIDE WS-T BY 256 GIVING WS-POS REMAINDER WS-D
             MOVE WS-D TO WS-DIGIT(WS-Q)
             ADD 1 TO WS-CNT(WS-D + 1)
         END-PERFORM
         MOVE 0 TO WS-POS
         PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 256
             MOVE WS-CNT(WS-D) TO WS-T
             MOVE WS-POS TO WS-CNT(WS-D)
             ADD WS-T TO WS-POS
         END-PERFORM
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > L-N
             MOVE L-A(WS-I) TO WS-Q
             COMPUTE WS-D = WS-DIGIT(WS-Q) + 1
             ADD 1 TO WS-CNT(WS-D)
             MOVE WS-CNT(WS-D) TO WS-POS
             MOVE WS-Q TO WS-B(WS-POS)
         END-PERFORM
         COMPUTE WS-BYTES = L-N * 4
         MOVE WS-NEXT-ORDER(1:WS-BYTES) TO L-ORDER(1:WS-BYTES)
         MULTIPLY 256 BY WS-DIV
     END-PERFORM
     GOBACK.
 END PROGRAM TRANSLUCENT-RADIX.
