*> Smooth lighting and ambient occlusion of one block quad (CC-0067; docs/protocol/12-client-rendering.md sections 1.3 to 1.5 and 1.7):
*> MESH-SMOOTH gives each of the quad's four corners its light (block and sky, 0 to 240, blended from the cells around the corner) and
*> its occlusion (the mean shade of those cells), as the two floats of a lit vertex (shim-abi section 9: brightness = block + 256 x sky,
*> sky = -(1 + shade + 256 x occlusion)).
*>
*> The samples of a face F of the cell P (step 3), B = P + F for a cubic face and P otherwise: 1 to 4 the edge cells B + c0 to B + c3,
*> 5 to 8 the diagonal cells D02, D03, D12, D13, 9 to 12 the cells B + c + F behind the edge cells (only whether they let light through),
*> 13 the cell P + F, 14 the cell P (not cubic only). A diagonal whose two cells behind are opaque copies its edge cell c0 or c1. The four
*> groups (step 4) hold two edge cells, one diagonal and the centre: g0 (c3, c0, D03), g1 (c2, c0, D02), g2 (c2, c1, D12), g3 (c3, c1, D13).
*> The shade of a cell is 0.2 (ST-DARK) or 1.0, so the mean shade of a group is 1 - 0.2 x its dark cells: the occlusion byte 255, 204,
*> 153, 102 or 51. The light of a group is smoothBlend of 1.5: with the centre's sky or block level above 2 a member without any light
*> takes the centre's, a member without sky light the centre's sky light; each level is then four times the sum of the four levels.
*> A cell's light is the stored one with its block level raised to the state's emission (1.4, ST-EMIT); an opaque cell is read as
*> holding no light but its emission (the light data hold none for it); a cell outside the loaded rows or
*> above the world is void under full sky light, one below the world void and dark (as MESH-CELL).
*>
*> A group belongs to the corner of the face toward its two edge directions (step 7 and 1.3c say the same by vertex number). A quad whose
*> corners all lie on corners of the block face takes the group values as they are; any other quad (step 6, table 1.3b: the weights are
*> the products of the corner's distances from the opposite sides) blends the four groups by the place of each corner in the face.
*> The quad is cut along the diagonal of the reference's vertices 0 and 2 (1.3c): L-ALT 1 says that the quad's first corner is not on it.
*>
*> Cost: the faces of a section read the same cells many times over, so a cell is read once per meshing of a section and kept (WS-PAD:
*> the section with two cells around it, each entry stamped with the number of the meshing, L-GEN, that read it). The statements of the
*> path every quad takes are kept to the forms this build compiles to machine arithmetic: items of one type moved to each other, ADD
*> and SUBTRACT of plain items, table reads with plain WORKING-STORAGE subscripts (a LINKAGE item or a table element as a subscript, an
*> ADD of a table element, a literal moved to a binary item and a move between items of different types each call the run-time library).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MESH-SMOOTH.
*> USING CLIENT-STATE, the nine rows around the cell's row (index (dz + 1) x 3 + dx + 2, the row itself 5; 0 = not loaded) followed by
*> the number of this meshing of the section (a new one for every MESH-SECTION call: the cells kept from another are not used), height,
*> x, y, z of the cell in its row, the face direction (DIR-DOWN to DIR-EAST), cubic (1 = faceCubic), the baked model row, the quad,
*> out: brightness and sky float of the four corners, L-ALT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CELLS.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CARD-FOR            BINARY-LONG VALUE -1.         *> the face table WS-SKYTERM holds (L-CARD)
 01 K-0                    BINARY-LONG VALUE 0.
 01 K-1                    BINARY-LONG VALUE 1.
 01 K-5                    BINARY-LONG VALUE 5.
 01 K-15                   BINARY-LONG VALUE 15.
 01 K-13                   BINARY-LONG VALUE 13.
 01 K-14                   BINARY-LONG VALUE 14.
 01 WS-DIRS.
    05 FILLER PIC X(3) VALUE "101".
    05 FILLER PIC X(3) VALUE "121".
    05 FILLER PIC X(3) VALUE "110".
    05 FILLER PIC X(3) VALUE "112".
    05 FILLER PIC X(3) VALUE "011".
    05 FILLER PIC X(3) VALUE "211".
 01 FILLER REDEFINES WS-DIRS.
    05 WS-DIR OCCURS 6 TIMES.
       10 WS-DV            PIC 9 OCCURS 3 TIMES.
*> The edge directions c0 to c3 of each face (step 3).
 01 WS-EDGES               PIC X(24) VALUE "563465342165561221341234".
 01 FILLER REDEFINES WS-EDGES.
    05 FILLER OCCURS 6 TIMES.
       10 WS-EDGE          PIC 9 OCCURS 4 TIMES.
*> The edge cells and the diagonal of each group, and its two edge directions as indexes of c.
 01 WS-MEMBERS             PIC X(12) VALUE "416315327428".
 01 FILLER REDEFINES WS-MEMBERS.
    05 FILLER OCCURS 4 TIMES.
       10 WS-MEMBER        PIC 9 OCCURS 3 TIMES.
 01 WS-GROUP-DIRS          PIC X(8) VALUE "41313242".
 01 FILLER REDEFINES WS-GROUP-DIRS.
    05 FILLER OCCURS 4 TIMES.
       10 WS-GROUP-C       PIC 9 OCCURS 2 TIMES.
*> The groups of the reference's vertices 0 and 2 (step 7).
 01 WS-DIAGONALS           PIC X(24) VALUE "101010100101101001010101".
 01 FILLER REDEFINES WS-DIAGONALS.
    05 FILLER OCCURS 6 TIMES.
       10 WS-ON-DIAGONAL   PIC 9 OCCURS 4 TIMES.
*> The face brightness of 1.1 in 255ths.
 01 WS-SHADES.
    05 FILLER BINARY-LONG VALUE 128.
    05 FILLER BINARY-LONG VALUE 255.
    05 FILLER BINARY-LONG VALUE 204.
    05 FILLER BINARY-LONG VALUE 204.
    05 FILLER BINARY-LONG VALUE 153.
    05 FILLER BINARY-LONG VALUE 153.
 01 FILLER REDEFINES WS-SHADES.
    05 WS-SHADE255         BINARY-LONG OCCURS 6 TIMES.
 01 WS-TABLES.
    05 WS-FACE OCCURS 6 TIMES.
       10 WS-BASE OCCURS 2 TIMES.                  *> 1 cubic, 2 not
          15 WS-SAMPLE OCCURS 14 TIMES.
             20 WS-OFF     BINARY-LONG OCCURS 3 TIMES.
             20 WS-LIN     BINARY-LONG.            *> the same offset in WS-PAD
       10 WS-GROUP-OF      BINARY-LONG OCCURS 8 TIMES.   *> corner key 1 + (x high) + 2 (y high) + 4 (z high)
       10 WS-PLANE         BINARY-LONG OCCURS 3 TIMES.   *> 1 = the axis lies in the face
       10 WS-A1            BINARY-LONG.                  *> the two axes in the face
       10 WS-A2            BINARY-LONG.
       10 WS-CG            BINARY-LONG OCCURS 9 TIMES.   *> the group of a corner by its end on the axes A1 and A2 (0 low, 1 high, 2 between): 3 x end 1 + end 2 + 1; 0 = not a corner of the face
       10 WS-ALT-OF        BINARY-LONG OCCURS 4 TIMES.   *> L-ALT by the group of the quad's first corner
       10 WS-GROUP-SIDE OCCURS 4 TIMES.
          15 WS-GS-AXIS    BINARY-LONG OCCURS 2 TIMES.
          15 WS-GS-HIGH    BINARY-LONG OCCURS 2 TIMES.
       10 WS-SKYTERM       FLOAT-SHORT OCCURS 5 TIMES.   *> dark cells of the group + 1
    05 WS-MB OCCURS 4 TIMES.
       10 WS-MBR           BINARY-LONG OCCURS 3 TIMES.   *> WS-MEMBER as binary
    05 WS-ENDS             BINARY-LONG OCCURS 18 TIMES.  *> sixteenths + 2: 0 low end, 1 high end, 2 between or not on a sixteenth
    05 WS-E3               BINARY-LONG OCCURS 3 TIMES.
    05 WS-S61              BINARY-LONG OCCURS 61 TIMES.
    05 WS-BRIGHT           FLOAT-SHORT OCCURS 3721 TIMES.   *> sky sum x 61 + block sum + 1
    05 WS-OCC255           BINARY-LONG OCCURS 5 TIMES.
    05 WS-Y256             BINARY-LONG OCCURS 400 TIMES.
    05 WS-Y128             BINARY-LONG OCCURS 400 TIMES.
    05 WS-YPAD             BINARY-LONG OCCURS 400 TIMES.
    05 WS-Z16              BINARY-LONG OCCURS 16 TIMES.
    05 WS-Z8               BINARY-LONG OCCURS 16 TIMES.
    05 WS-ZPAD             BINARY-LONG OCCURS 16 TIMES.
    05 WS-XH               BINARY-LONG OCCURS 16 TIMES.
    05 WS-XO               BINARY-LONG OCCURS 16 TIMES.
    05 WS-LOW              BINARY-LONG OCCURS 256 TIMES.
    05 WS-HIGH             BINARY-LONG OCCURS 256 TIMES.
*> The cells read in this meshing of the section: the section with two cells around it, 20 x 20 x 20; entry
*> (y in the section + 2) x 400 + (z + 2) x 20 + x + 2 + 1.
 01 WS-PAD.
    05 WS-P OCCURS 8000 TIMES.
       10 WS-P-STAMP       BINARY-LONG.
       10 WS-P-CELL.
          15 WS-P-SKY      BINARY-LONG.
          15 WS-P-BLOCK    BINARY-LONG.
          15 WS-P-OPAQUE   BINARY-LONG.
          15 WS-P-SHADED   BINARY-LONG.
 01 WS-CELLS.
    05 WS-CELL OCCURS 14 TIMES.
       10 WS-C-SKY         BINARY-LONG.
       10 WS-C-BLOCK       BINARY-LONG.
       10 WS-C-OPAQUE      BINARY-LONG.
       10 WS-C-SHADED      BINARY-LONG.
 01 WS-GROUPS.
    05 WS-GROUP OCCURS 4 TIMES.
       10 WS-G-DARK        BINARY-LONG.
       10 WS-G-BLOCK       BINARY-LONG.
       10 WS-G-SKY         BINARY-LONG.
       10 WS-G-BR          FLOAT-SHORT.
       10 WS-G-ST          FLOAT-SHORT.
*> One corner of the baked quad (BM-FCORNER).
 01 WS-FC.
    05 WS-IP               BINARY-LONG OCCURS 3 TIMES.
    05 FILLER              FLOAT-SHORT OCCURS 2 TIMES.
 01 WS-F                   BINARY-LONG.
 01 WS-U                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-G                   BINARY-LONG.
 01 WS-M                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-D1                  BINARY-LONG.
 01 WS-D2                  BINARY-LONG.
 01 WS-MATCH               BINARY-LONG.
 01 WS-BIT                 BINARY-LONG.
 01 WS-REM                 BINARY-LONG.
 01 WS-PX                  BINARY-LONG.
 01 WS-PY                  BINARY-LONG.
 01 WS-PZ                  BINARY-LONG.
 01 WS-BM                  BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-HEIGHT              BINARY-LONG.
 01 WS-GEN                 BINARY-LONG.
 01 WS-PBASE               BINARY-LONG.
 01 WS-PI                  BINARY-LONG.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-RI                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-HALF                BINARY-LONG.
 01 WS-ODD                 BINARY-LONG.
 01 WS-NIB                 BINARY-LONG.
 01 WS-STATE16             BINARY-SHORT UNSIGNED.
 01 WS-SKY8                BINARY-CHAR UNSIGNED.
 01 WS-BLOCK8              BINARY-CHAR UNSIGNED.
 01 WS-EMIT8               BINARY-CHAR UNSIGNED.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-CENTRE              BINARY-LONG.
 01 WS-OPQ                 BINARY-LONG.
 01 WS-DRK                 BINARY-LONG.
 01 WS-C-DARK              BINARY-LONG.
 01 WS-C-B                 BINARY-LONG.
 01 WS-C-S                 BINARY-LONG.
 01 WS-DARK                BINARY-LONG.
 01 WS-SUM-B               BINARY-LONG.
 01 WS-SUM-S               BINARY-LONG.
 01 WS-KEY                 BINARY-LONG.
 01 WS-PARTIAL             BINARY-LONG.
 01 WS-AX1                 BINARY-LONG.
 01 WS-AX2                 BINARY-LONG.
 01 WS-E1                  BINARY-LONG.
 01 WS-E2                  BINARY-LONG.
 01 WS-CORNER-GROUP        BINARY-LONG OCCURS 4 TIMES.
 01 WS-P3                  FLOAT-LONG OCCURS 3 TIMES.
 01 WS-W                   FLOAT-LONG.
 01 WS-T                   FLOAT-LONG.
 01 WS-FO                  FLOAT-LONG.
 01 WS-FB                  FLOAT-LONG.
 01 WS-FS                  FLOAT-LONG.
 01 WS-VO                  BINARY-LONG.
 01 WS-VB                  BINARY-LONG.
 01 WS-VS                  BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROWS9.
    05 L-R9                BINARY-LONG OCCURS 9 TIMES.
    05 L-GEN               BINARY-LONG.
    05 L-CARD              BINARY-LONG.                  *> the face table (12 section 1.1): 0 default, 1 nether (down and up 0.9: 230 of 255)
 01 L-HEIGHT               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-F                    BINARY-LONG.
 01 L-CUBIC                BINARY-LONG.
 01 L-BM                   BINARY-LONG.
 01 L-Q                    BINARY-LONG.
 01 L-OUT.
    05 L-VERTEX OCCURS 4 TIMES.
       10 L-BRIGHT         FLOAT-SHORT.
       10 L-SKYTERM        FLOAT-SHORT.
    05 L-ALT               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROWS9 L-HEIGHT L-X L-Y L-Z L-F L-CUBIC L-BM L-Q L-OUT.
*>   The tables (once): decimal arithmetic is the cost of meshing, a table read is not.
     IF WS-READY = 0
         PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F > 6
             PERFORM VARYING WS-U FROM 1 BY 1 UNTIL WS-U > 2
                 PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
*>                   The base cell relative to P, then the samples.
                     COMPUTE WS-K = (WS-DV(WS-F, WS-A) - 1) * (2 - WS-U)
                     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
                         COMPUTE WS-OFF(WS-F, WS-U, WS-I, WS-A) = WS-K + WS-DV(WS-EDGE(WS-F, WS-I), WS-A) - 1
                         COMPUTE WS-OFF(WS-F, WS-U, WS-I + 8, WS-A) = WS-OFF(WS-F, WS-U, WS-I, WS-A) + WS-DV(WS-F, WS-A) - 1
                     END-PERFORM
                     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
                         COMPUTE WS-D1 = WS-EDGE(WS-F, FUNCTION INTEGER((WS-I + 1) / 2))
                         COMPUTE WS-D2 = WS-EDGE(WS-F, 4 - FUNCTION MOD(WS-I, 2))
                         COMPUTE WS-OFF(WS-F, WS-U, WS-I + 4, WS-A) = WS-K + WS-DV(WS-D1, WS-A) + WS-DV(WS-D2, WS-A) - 2
                     END-PERFORM
                     COMPUTE WS-OFF(WS-F, WS-U, 13, WS-A) = WS-DV(WS-F, WS-A) - 1
                     MOVE 0 TO WS-OFF(WS-F, WS-U, 14, WS-A)
                 END-PERFORM
                 PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 14
                     COMPUTE WS-LIN(WS-F, WS-U, WS-I) = WS-OFF(WS-F, WS-U, WS-I, 2) * 400 + WS-OFF(WS-F, WS-U, WS-I, 3) * 20
                         + WS-OFF(WS-F, WS-U, WS-I, 1)
                 END-PERFORM
             END-PERFORM
             MOVE 0 TO WS-A1(WS-F)
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                 MOVE 1 TO WS-PLANE(WS-F, WS-A)
                 IF WS-DV(WS-F, WS-A) NOT = 1
                     MOVE 0 TO WS-PLANE(WS-F, WS-A)
                 END-IF
                 IF WS-PLANE(WS-F, WS-A) = 1 AND WS-A1(WS-F) > 0
                     MOVE WS-A TO WS-A2(WS-F)
                 END-IF
                 IF WS-PLANE(WS-F, WS-A) = 1 AND WS-A1(WS-F) = 0
                     MOVE WS-A TO WS-A1(WS-F)
                 END-IF
             END-PERFORM
*>           The side of the face each group lies at: the axis of each of its two edge directions and whether it points up that axis.
             PERFORM VARYING WS-G FROM 1 BY 1 UNTIL WS-G > 4
                 PERFORM VARYING WS-M FROM 1 BY 1 UNTIL WS-M > 2
                     MOVE WS-EDGE(WS-F, WS-GROUP-C(WS-G, WS-M)) TO WS-D1
                     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                         IF WS-DV(WS-D1, WS-A) NOT = 1
                             MOVE WS-A TO WS-GS-AXIS(WS-F, WS-G, WS-M)
                             COMPUTE WS-GS-HIGH(WS-F, WS-G, WS-M) = WS-DV(WS-D1, WS-A) / 2
                         END-IF
                     END-PERFORM
                 END-PERFORM
                 COMPUTE WS-ALT-OF(WS-F, WS-G) = 1 - WS-ON-DIAGONAL(WS-F, WS-G)
             END-PERFORM
*>           The group of a corner of the face, by which end of each axis the corner is at.
             PERFORM VARYING WS-KEY FROM 1 BY 1 UNTIL WS-KEY > 8
                 MOVE 1 TO WS-GROUP-OF(WS-F, WS-KEY)
                 PERFORM VARYING WS-G FROM 1 BY 1 UNTIL WS-G > 4
                     MOVE 1 TO WS-MATCH
                     PERFORM VARYING WS-M FROM 1 BY 1 UNTIL WS-M > 2
                         COMPUTE WS-BIT = FUNCTION MOD(FUNCTION INTEGER((WS-KEY - 1) / 2 ** (WS-GS-AXIS(WS-F, WS-G, WS-M) - 1)), 2)
                         IF WS-BIT NOT = WS-GS-HIGH(WS-F, WS-G, WS-M)
                             MOVE 0 TO WS-MATCH
                         END-IF
                     END-PERFORM
                     IF WS-MATCH = 1
                         MOVE WS-G TO WS-GROUP-OF(WS-F, WS-KEY)
                     END-IF
                 END-PERFORM
             END-PERFORM
             PERFORM VARYING WS-E1 FROM 0 BY 1 UNTIL WS-E1 > 2
                 PERFORM VARYING WS-E2 FROM 0 BY 1 UNTIL WS-E2 > 2
                     MOVE 0 TO WS-V
                     IF WS-E1 < 2 AND WS-E2 < 2
                         COMPUTE WS-KEY = 1 + WS-E1 * 2 ** (WS-A1(WS-F) - 1) + WS-E2 * 2 ** (WS-A2(WS-F) - 1)
                         MOVE WS-GROUP-OF(WS-F, WS-KEY) TO WS-V
                     END-IF
                     MOVE WS-V TO WS-CG(WS-F, WS-E1 * 3 + WS-E2 + 1)
                 END-PERFORM
             END-PERFORM
             PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 4
                 COMPUTE WS-OCC255(WS-I + 1) = 255 - 51 * WS-I
             END-PERFORM
         END-PERFORM
         PERFORM VARYING WS-G FROM 1 BY 1 UNTIL WS-G > 4
             PERFORM VARYING WS-M FROM 1 BY 1 UNTIL WS-M > 3
                 MOVE WS-MEMBER(WS-G, WS-M) TO WS-MBR(WS-G, WS-M)
             END-PERFORM
         END-PERFORM
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 18
             MOVE 2 TO WS-ENDS(WS-I)
         END-PERFORM
         MOVE 0 TO WS-ENDS(2)
         MOVE 1 TO WS-ENDS(18)
         PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 2
             COMPUTE WS-E3(WS-I + 1) = WS-I * 3
         END-PERFORM
         PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 60
             COMPUTE WS-S61(WS-I + 1) = WS-I * 61
             PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 60
                 COMPUTE WS-BRIGHT(WS-I * 61 + WS-K + 1) = 4 * WS-K + 1024 * WS-I
             END-PERFORM
         END-PERFORM
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 399
             COMPUTE WS-Y256(WS-K + 1) = WS-K * 256
             COMPUTE WS-Y128(WS-K + 1) = WS-K * 128
             COMPUTE WS-YPAD(WS-K + 1) = (FUNCTION MOD(WS-K, 16) + 2) * 400 + 1
         END-PERFORM
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 15
             COMPUTE WS-Z16(WS-K + 1) = WS-K * 16
             COMPUTE WS-Z8(WS-K + 1) = WS-K * 8
             COMPUTE WS-ZPAD(WS-K + 1) = (WS-K + 2) * 20 + 2
             DIVIDE WS-K BY 2 GIVING WS-HALF REMAINDER WS-ODD
             MOVE WS-HALF TO WS-XH(WS-K + 1)
             MOVE WS-ODD TO WS-XO(WS-K + 1)
         END-PERFORM
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 255
             DIVIDE WS-K BY 16 GIVING WS-NIB REMAINDER WS-REM
             MOVE WS-NIB TO WS-HIGH(WS-K + 1)
             MOVE WS-REM TO WS-LOW(WS-K + 1)
         END-PERFORM
         MOVE 1 TO WS-READY
     END-IF
*>   The sky terms of the face table in use.
     IF L-CARD NOT = WS-CARD-FOR
         MOVE 128 TO WS-SHADE255(1)
         MOVE 255 TO WS-SHADE255(2)
         IF L-CARD = 1
             MOVE 230 TO WS-SHADE255(1) WS-SHADE255(2)
         END-IF
         PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F > 6
             PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 4
                 COMPUTE WS-SKYTERM(WS-F, WS-I + 1) = 0 - 1 - WS-SHADE255(WS-F) - 256 * WS-OCC255(WS-I + 1)
             END-PERFORM
         END-PERFORM
         MOVE L-CARD TO WS-CARD-FOR
     END-IF

*>   The samples: each cell from WS-PAD, read from the world the first time this meshing asks for it.
     MOVE L-F TO WS-F
     MOVE L-X TO WS-PX
     MOVE L-Y TO WS-PY
     MOVE L-Z TO WS-PZ
     MOVE L-BM TO WS-BM
     MOVE L-Q TO WS-Q
     MOVE L-HEIGHT TO WS-HEIGHT
     MOVE L-GEN TO WS-GEN
     MOVE K-1 TO WS-U
     MOVE K-13 TO WS-N
     IF L-CUBIC = 0
         ADD 1 TO WS-U
         ADD 1 TO WS-N
     END-IF
     MOVE WS-YPAD(WS-PY + 1) TO WS-PBASE
     MOVE WS-ZPAD(WS-PZ + 1) TO WS-K
     ADD WS-K TO WS-PBASE
     ADD WS-PX TO WS-PBASE
     PERFORM VARYING WS-I FROM K-1 BY 1 UNTIL WS-I > WS-N
         MOVE WS-LIN(WS-F, WS-U, WS-I) TO WS-PI
         ADD WS-PBASE TO WS-PI
         IF WS-P-STAMP(WS-PI) NOT = WS-GEN
             MOVE WS-OFF(WS-F, WS-U, WS-I, 1) TO WS-NX
             ADD WS-PX TO WS-NX
             MOVE WS-OFF(WS-F, WS-U, WS-I, 2) TO WS-NY
             ADD WS-PY TO WS-NY
             MOVE WS-OFF(WS-F, WS-U, WS-I, 3) TO WS-NZ
             ADD WS-PZ TO WS-NZ
             MOVE K-5 TO WS-RI
             IF WS-NX < 0
                 SUBTRACT 1 FROM WS-RI
                 ADD 16 TO WS-NX
             END-IF
             IF WS-NX > 15
                 ADD 1 TO WS-RI
                 SUBTRACT 16 FROM WS-NX
             END-IF
             IF WS-NZ < 0
                 SUBTRACT 3 FROM WS-RI
                 ADD 16 TO WS-NZ
             END-IF
             IF WS-NZ > 15
                 ADD 3 TO WS-RI
                 SUBTRACT 16 FROM WS-NZ
             END-IF
             MOVE L-R9(WS-RI) TO WS-ROW
             MOVE K-0 TO WS-BLOCK
             MOVE K-0 TO WS-OPQ
             MOVE K-0 TO WS-DRK
             MOVE K-15 TO WS-SKY
             IF WS-NY < 0
                 MOVE K-0 TO WS-SKY
             END-IF
             IF WS-NY >= 0 AND WS-NY < WS-HEIGHT AND WS-ROW > 0
                 SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
                 MOVE WS-Y256(WS-NY + 1) TO WS-K
                 MOVE WS-Z16(WS-NZ + 1) TO WS-V
                 ADD WS-V TO WS-K
                 ADD WS-NX TO WS-K
                 MOVE CE-STATE(WS-K + 1) TO WS-STATE16
*>               An opaque cell holds no light but what it gives off; air gives off none.
                 IF WS-STATE16 > 0
                     IF ST-OPAQUE(WS-STATE16 + 1) = 1
                         MOVE K-1 TO WS-OPQ
                     END-IF
                     IF ST-DARK(WS-STATE16 + 1) = 1
                         MOVE K-1 TO WS-DRK
                     END-IF
                     MOVE ST-EMIT(WS-STATE16 + 1) TO WS-EMIT8
                     IF WS-EMIT8 > 0
                         MOVE WS-EMIT8 TO WS-BLOCK
                     END-IF
                 END-IF
                 IF WS-OPQ = 0
                     MOVE WS-Y128(WS-NY + 1) TO WS-HALF
                     MOVE WS-Z8(WS-NZ + 1) TO WS-V
                     ADD WS-V TO WS-HALF
                     MOVE WS-XH(WS-NX + 1) TO WS-V
                     ADD WS-V TO WS-HALF
                     ADD CE-LIGHT-BYTES TO WS-HALF
                     MOVE CE-SKY(WS-HALF + 1) TO WS-SKY8
                     MOVE CE-BLOCK-LIGHT(WS-HALF + 1) TO WS-BLOCK8
                     MOVE WS-XO(WS-NX + 1) TO WS-ODD
                     IF WS-ODD = 0
                         MOVE WS-LOW(WS-SKY8 + 1) TO WS-SKY
                         MOVE WS-LOW(WS-BLOCK8 + 1) TO WS-REM
                     ELSE
                         MOVE WS-HIGH(WS-SKY8 + 1) TO WS-SKY
                         MOVE WS-HIGH(WS-BLOCK8 + 1) TO WS-REM
                     END-IF
                     IF WS-REM > WS-BLOCK
                         MOVE WS-REM TO WS-BLOCK
                     END-IF
*>                   CC-0007 stopgap (sky-stopgap.cob): the sky light assumed where the core sent none. Remove with it.
                     IF WS-SKY = 0
                         CALL "SKY-STOPGAP-LIGHT" USING CLIENT-STATE WS-ROW WS-NX WS-NY WS-NZ WS-SKY
                     END-IF
                 ELSE
                     MOVE K-0 TO WS-SKY
                 END-IF
             END-IF
             MOVE WS-GEN TO WS-P-STAMP(WS-PI)
             MOVE WS-SKY TO WS-P-SKY(WS-PI)
             MOVE WS-BLOCK TO WS-P-BLOCK(WS-PI)
             MOVE WS-OPQ TO WS-P-OPAQUE(WS-PI)
             MOVE WS-DRK TO WS-P-SHADED(WS-PI)
         END-IF
         MOVE WS-P-CELL(WS-PI) TO WS-CELL(WS-I)
     END-PERFORM
*>   A diagonal behind two opaque cells copies its edge cell.
     IF WS-C-OPAQUE(9) = 1
         IF WS-C-OPAQUE(11) = 1
             MOVE WS-CELL(1) TO WS-CELL(5)
         END-IF
         IF WS-C-OPAQUE(12) = 1
             MOVE WS-CELL(1) TO WS-CELL(6)
         END-IF
     END-IF
     IF WS-C-OPAQUE(10) = 1
         IF WS-C-OPAQUE(11) = 1
             MOVE WS-CELL(2) TO WS-CELL(7)
         END-IF
         IF WS-C-OPAQUE(12) = 1
             MOVE WS-CELL(2) TO WS-CELL(8)
         END-IF
     END-IF
*>   The centre: its light is that of P + F when the face is cubic or that cell is not solid, else that of P; its shade that of P + F
*>   when cubic, else that of P.
     MOVE K-13 TO WS-CENTRE
     MOVE WS-C-SHADED(13) TO WS-C-DARK
     IF L-CUBIC = 0
         MOVE WS-C-SHADED(14) TO WS-C-DARK
         IF WS-C-OPAQUE(13) = 1
             MOVE K-14 TO WS-CENTRE
         END-IF
     END-IF
     MOVE WS-C-BLOCK(WS-CENTRE) TO WS-C-B
     MOVE WS-C-SKY(WS-CENTRE) TO WS-C-S
*>   With the centre's sky or block level above 2, an edge or diagonal cell without sky light takes the centre's, and the centre's block
*>   light too when it has none (1.5 step 1).
     IF WS-C-S > 2 OR WS-C-B > 2
         PERFORM VARYING WS-I FROM K-1 BY 1 UNTIL WS-I > 8
             IF WS-C-SKY(WS-I) = 0
                 MOVE WS-C-S TO WS-C-SKY(WS-I)
                 IF WS-C-BLOCK(WS-I) = 0
                     MOVE WS-C-B TO WS-C-BLOCK(WS-I)
                 END-IF
             END-IF
         END-PERFORM
     END-IF
     PERFORM VARYING WS-G FROM K-1 BY 1 UNTIL WS-G > 4
         MOVE WS-C-DARK TO WS-DARK
         MOVE WS-C-B TO WS-SUM-B
         MOVE WS-C-S TO WS-SUM-S
         PERFORM VARYING WS-M FROM K-1 BY 1 UNTIL WS-M > 3
             MOVE WS-MBR(WS-G, WS-M) TO WS-I
             MOVE WS-C-SHADED(WS-I) TO WS-V
             ADD WS-V TO WS-DARK
             MOVE WS-C-BLOCK(WS-I) TO WS-V
             ADD WS-V TO WS-SUM-B
             MOVE WS-C-SKY(WS-I) TO WS-V
             ADD WS-V TO WS-SUM-S
         END-PERFORM
         MOVE WS-DARK TO WS-G-DARK(WS-G)
         MOVE WS-SUM-B TO WS-G-BLOCK(WS-G)
         MOVE WS-SUM-S TO WS-G-SKY(WS-G)
         MOVE WS-S61(WS-SUM-S + 1) TO WS-K
         ADD WS-SUM-B TO WS-K
         MOVE WS-BRIGHT(WS-K + 1) TO WS-G-BR(WS-G)
         MOVE WS-SKYTERM(WS-F, WS-DARK + 1) TO WS-G-ST(WS-G)
     END-PERFORM
*>   The corners: on a corner of the block face each takes its group.
     MOVE K-0 TO WS-PARTIAL
     MOVE WS-A1(WS-F) TO WS-AX1
     MOVE WS-A2(WS-F) TO WS-AX2
     PERFORM VARYING WS-I FROM K-1 BY 1 UNTIL WS-I > 4
         MOVE BM-FCORNER(WS-BM, WS-Q, WS-I) TO WS-FC
         MOVE WS-IP(WS-AX1) TO WS-V
         MOVE WS-ENDS(WS-V + 2) TO WS-E1
         MOVE WS-IP(WS-AX2) TO WS-V
         MOVE WS-ENDS(WS-V + 2) TO WS-E2
         MOVE WS-E3(WS-E1 + 1) TO WS-KEY
         ADD WS-E2 TO WS-KEY
         MOVE WS-CG(WS-F, WS-KEY + 1) TO WS-G
         IF WS-G = 0
             MOVE K-1 TO WS-PARTIAL
         ELSE
             MOVE WS-G-BR(WS-G) TO L-BRIGHT(WS-I)
             MOVE WS-G-ST(WS-G) TO L-SKYTERM(WS-I)
         END-IF
         MOVE WS-G TO WS-CORNER-GROUP(WS-I)
     END-PERFORM
     IF WS-PARTIAL = 0
         MOVE WS-CORNER-GROUP(1) TO WS-G
         MOVE WS-ALT-OF(WS-F, WS-G) TO L-ALT
         GOBACK
     END-IF
*>   Any other quad: each corner blends the four groups by its place in the face (step 6).
     MOVE K-0 TO L-ALT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         COMPUTE WS-P3(1) = FUNCTION MAX(0, FUNCTION MIN(1, BM-X(WS-BM, WS-Q, WS-I)))
         COMPUTE WS-P3(2) = FUNCTION MAX(0, FUNCTION MIN(1, BM-Y(WS-BM, WS-Q, WS-I)))
         COMPUTE WS-P3(3) = FUNCTION MAX(0, FUNCTION MIN(1, BM-Z(WS-BM, WS-Q, WS-I)))
         MOVE 0 TO WS-FO WS-FB WS-FS
         PERFORM VARYING WS-G FROM 1 BY 1 UNTIL WS-G > 4
             MOVE 1 TO WS-W
             PERFORM VARYING WS-M FROM 1 BY 1 UNTIL WS-M > 2
                 MOVE WS-GS-AXIS(WS-F, WS-G, WS-M) TO WS-A
                 MOVE WS-P3(WS-A) TO WS-T
                 IF WS-GS-HIGH(WS-F, WS-G, WS-M) = 0
                     COMPUTE WS-T = 1 - WS-T
                 END-IF
                 COMPUTE WS-W = WS-W * WS-T
             END-PERFORM
             MOVE WS-G-DARK(WS-G) TO WS-DARK
             COMPUTE WS-FO = WS-FO + WS-W * WS-OCC255(WS-DARK + 1)
             COMPUTE WS-FB = WS-FB + WS-W * WS-G-BLOCK(WS-G) * 4
             COMPUTE WS-FS = WS-FS + WS-W * WS-G-SKY(WS-G) * 4
         END-PERFORM
         COMPUTE WS-VO = FUNCTION MIN(WS-FO + 0.001, 255)
         COMPUTE WS-VB = FUNCTION MIN(WS-FB + 0.001, 240)
         COMPUTE WS-VS = FUNCTION MIN(WS-FS + 0.001, 240)
         COMPUTE L-BRIGHT(WS-I) = WS-VB + 256 * WS-VS
         COMPUTE L-SKYTERM(WS-I) = 0 - 1 - WS-SHADE255(WS-F) - 256 * WS-VO
     END-PERFORM
     GOBACK.
 END PROGRAM MESH-SMOOTH.
