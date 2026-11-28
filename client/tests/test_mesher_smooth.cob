*> Implementation test of the smooth lighting of the vanilla lighting mode (CC-0067 FR-002, FR-003, FR-008; mesher-smooth.cob; 12 sections
*> 1.2 to 1.7 and the worked examples V2 to V5 of section 9): a stone floor (cells y 0 to 4) of one row under full sky light, the stone
*> itself without light, meshed in the vanilla mode. A vertex is read as block light and sky light (0 to 240), shade and occlusion (0 to
*> 255) of the lit vertex (shim-abi section 9). The beta mode keeps one light for the face and no occlusion.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MESHER-SMOOTH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CELLS.
 COPY CONTENT.
 COPY TESTLIB.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-ZERO-Z              BINARY-LONG VALUE 0.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-L                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-POPPY               BINARY-LONG.
 01 WS-GLOW                BINARY-LONG.
 01 WS-TORCH               BINARY-LONG.
 01 WS-KEYSTR              PIC X(112).
 01 WS-ID                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-BLOCK-ROW           PIC X(819).
 01 WS-FX                  FLOAT-SHORT.
 01 WS-FY                  FLOAT-SHORT.
 01 WS-FZ                  FLOAT-SHORT.
 01 WS-CX                  FLOAT-SHORT.
 01 WS-CY                  FLOAT-SHORT.
 01 WS-CZ                  FLOAT-SHORT.
 01 WS-OUT.
    05 WS-FOUND            BINARY-LONG.
    05 WS-BLOCK            BINARY-LONG.
    05 WS-SKY              BINARY-LONG.
    05 WS-SHADE            BINARY-LONG.
    05 WS-OCC              BINARY-LONG.
 01 WS-RANGE.
    05 WS-R-COUNT          BINARY-LONG.
    05 WS-R-MIN-OCC        BINARY-LONG.
    05 WS-R-MAX-OCC        BINARY-LONG.
    05 WS-R-MIN-SKY        BINARY-LONG.
 01 WS-N                   PIC 999.
 01 WS-I                   BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "PACK-STACK-INIT" USING CLIENT-STATE
     ADD 1 TO PK-COUNT
     INITIALIZE PK-PACK(PK-COUNT)
     MOVE 1 TO PK-KIND(PK-COUNT)
     MOVE 3 TO PK-LEVEL(PK-COUNT)
     MOVE "generated/vanilla" TO PK-ID(PK-COUNT)
     MOVE 17 TO PK-ID-LENGTH(PK-COUNT)
     MOVE "client/tests/fixtures/mini-vanilla" TO PK-ROOT(PK-COUNT)
     MOVE 34 TO PK-ROOT-LENGTH(PK-COUNT)
     CALL "PACK-STACK-OPEN" USING CLIENT-STATE
     CALL "PACK-SOURCE-FILES" USING CLIENT-STATE PK-COUNT
     CALL "ATLAS-BUILD" USING CLIENT-STATE
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 0 TO ST-READY
     CALL "MODELS-BAKE" USING CLIENT-STATE
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE 256 TO PL-HEIGHT
     MOVE 0 TO PL-MIN-Y PL-HAS-SKY
     MOVE 1000 TO SK-U
     MOVE "stone" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-STONE WS-STATUS
     MOVE "poppy" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-POPPY WS-STATUS
     MOVE "glowstone" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-GLOW WS-STATUS
     MOVE "torch" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-TORCH WS-STATUS

*>   The per-state tables of the smooth lighting (12 sections 1.4 and 1.7).
     MOVE "smooth tables: emission of stone, torch, glowstone, poppy; dark (shade 0.2) of stone, torch, glowstone, poppy, air" TO TL-CASE
     MOVE "000 014 015 000 1 0 1 0 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE ST-EMIT(WS-STONE + 1) TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE ST-EMIT(WS-TORCH + 1) TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE ST-EMIT(WS-GLOW + 1) TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE ST-EMIT(WS-POPPY + 1) TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     STRING ST-DARK(WS-STONE + 1) " " ST-DARK(WS-TORCH + 1) " " ST-DARK(WS-GLOW + 1) " " ST-DARK(WS-POPPY + 1) " " ST-DARK(1)
         DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The world: the floor, then the scenes on it.
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-ZERO WS-ZERO-Z WS-ROW
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
     MOVE ALL X"FF" TO CE-SKYS
     PERFORM VARYING WS-Y FROM 0 BY 1 UNTIL WS-Y > 4
         PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 15
             PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
                 MOVE WS-STONE TO WS-STATE
                 PERFORM PUT-CELL
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE WS-STONE TO WS-STATE
*>   V3 and FR-008: a wall block east of the ground block (5, 4, 5).
     MOVE 6 TO WS-X
     MOVE 5 TO WS-Y WS-Z
     PERFORM PUT-CELL
*>   V4: the ground block (10, 4, 10) in an inner corner, the walls east and south two blocks high, the cell between them (11, 5, 11) air.
     MOVE 11 TO WS-X
     MOVE 10 TO WS-Z
     PERFORM PUT-CELL
     MOVE 6 TO WS-Y
     PERFORM PUT-CELL
     MOVE 10 TO WS-X
     MOVE 11 TO WS-Z
     PERFORM PUT-CELL
     MOVE 5 TO WS-Y
     PERFORM PUT-CELL
*>   The same corner with walls one block high at the ground block (10, 4, 2): the diagonal cell is sampled.
     MOVE 11 TO WS-X
     MOVE 2 TO WS-Z
     PERFORM PUT-CELL
     MOVE 10 TO WS-X
     MOVE 3 TO WS-Z
     PERFORM PUT-CELL
*>   V5: east of the ground block (2, 4, 10) an air cell with block light 8 and no sky light.
     MOVE 3 TO WS-X
     MOVE 5 TO WS-Y
     MOVE 10 TO WS-Z
     MOVE 0 TO WS-K WS-L
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
     MOVE 1 TO WS-K
     MOVE 8 TO WS-L
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
*>   No repair: above the ground block (2, 4, 13) sky light 2, east of that an air cell without any light.
     MOVE 13 TO WS-Z
     MOVE 0 TO WS-K WS-L
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
     MOVE 2 TO WS-X WS-L
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
*>   FR-003: glowstone in the floor at (13, 4, 13), a wall block east of the cell above it; a poppy at (13, 5, 2).
     MOVE WS-GLOW TO WS-STATE
     MOVE 13 TO WS-X WS-Z
     MOVE 4 TO WS-Y
     PERFORM PUT-CELL
     MOVE WS-STONE TO WS-STATE
     MOVE 14 TO WS-X
     MOVE 5 TO WS-Y
     PERFORM PUT-CELL
     MOVE WS-POPPY TO WS-STATE
     MOVE 13 TO WS-X
     MOVE 2 TO WS-Z
     PERFORM PUT-CELL

     MOVE 1 TO CL-LIGHT-MODE
     CALL "MESH-SECTION" USING CLIENT-STATE WS-ROW WS-ONE

     MOVE "smooth V2: open flat ground, top face of (7, 4, 7): the corner (7, 5, 7) has block 0, sky 240, shade 255, occlusion 255"
         TO TL-CASE
     MOVE 7 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 7 TO WS-FZ
     MOVE 7.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 7.5 TO WS-CZ
     MOVE "1 000 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V2: the opposite corner (8, 5, 8) of that face likewise"
         TO TL-CASE
     MOVE 8 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 8 TO WS-FZ
     MOVE 7.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 7.5 TO WS-CZ
     MOVE "1 000 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V3 FR-008: ground beside a wall, top face of (5, 4, 5): the east corner (6, 5, 5) has occlusion 204 (0.8), sky 240 (V5 repair)"
         TO TL-CASE
     MOVE 6 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 5 TO WS-FZ
     MOVE 5.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 5.5 TO WS-CZ
     MOVE "1 000 240 255 204" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V3 FR-008: the other east corner (6, 5, 6) of that face has occlusion 204"
         TO TL-CASE
     MOVE 6 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 6 TO WS-FZ
     MOVE 5.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 5.5 TO WS-CZ
     MOVE "1 000 240 255 204" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V3 FR-008: the west corners (5, 5, 5) and (5, 5, 6) of that face, away from the wall, have occlusion 255: first"
         TO TL-CASE
     MOVE 5 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 5 TO WS-FZ
     MOVE 5.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 5.5 TO WS-CZ
     MOVE "1 000 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V3 FR-008: second"
         TO TL-CASE
     MOVE 5 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 6 TO WS-FZ
     MOVE 5.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 5.5 TO WS-CZ
     MOVE "1 000 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V4: inner corner under two-high walls, corner (11, 5, 11) of the top face of (10, 4, 10): the diagonal copies the edge, occlusion 102"
         TO TL-CASE
     MOVE 11 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 11 TO WS-FZ
     MOVE 10.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 10.5 TO WS-CZ
     MOVE "1 000 240 255 102" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V4: one-high walls, corner (11, 5, 3) of the top face of (10, 4, 2): the diagonal is sampled, occlusion 153"
         TO TL-CASE
     MOVE 11 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 3 TO WS-FZ
     MOVE 10.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 2.5 TO WS-CZ
     MOVE "1 000 240 255 153" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V5: an edge cell with block 8 and sky 0 takes the centre's sky: corner (3, 5, 10) of the top face of (2, 4, 10) has block 32, sky 240"
         TO TL-CASE
     MOVE 3 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 10 TO WS-FZ
     MOVE 2.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 10.5 TO WS-CZ
     MOVE "1 032 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V5: the face above which that cell is the centre keeps its sky 0 in the sum: corner (3, 5, 10) of the top face of (3, 4, 10) has sky 180"
         TO TL-CASE
     MOVE 3 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 10 TO WS-FZ
     MOVE 3.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 10.5 TO WS-CZ
     MOVE "1 032 180 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth V5: no repair when the centre has sky 2: corner (3, 5, 14) of the top face of (2, 4, 13) has sky 4 x (15 + 0 + 15 + 2) = 128"
         TO TL-CASE
     MOVE 3 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 14 TO WS-FZ
     MOVE 2.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 13.5 TO WS-CZ
     MOVE "1 000 128 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth FR-003: glowstone takes the flat path with its emission as the floor: corner (14, 5, 13) of its top face beside a wall has block 240, occlusion 255"
         TO TL-CASE
     MOVE 14 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 13 TO WS-FZ
     MOVE 13.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 13.5 TO WS-CZ
     MOVE "1 240 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth FR-003: a sampled cell has its emission as the floor: the west face of the wall (14, 5, 13), corner (14, 5, 13) beside the glowstone: block 4 x 15, occlusion 153"
         TO TL-CASE
     MOVE 14 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 13 TO WS-FZ
     MOVE 14 TO WS-CX
     MOVE 5.5 TO WS-CY
     MOVE 13.5 TO WS-CZ
     MOVE "1 060 240 153 153" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth 1.1: the west face is shaded 0.6 (153), its upper corner (14, 6, 14) in the open has occlusion 255"
         TO TL-CASE
     MOVE 14 TO WS-FX
     MOVE 6 TO WS-FY
     MOVE 14 TO WS-FZ
     MOVE 14 TO WS-CX
     MOVE 5.5 TO WS-CY
     MOVE 13.5 TO WS-CZ
     MOVE "1 000 240 153 255" TO TL-EXPECTED
     PERFORM READ-VERTEX

     MOVE "smooth partial faces: a poppy on the floor has 24 vertices, occlusion 153 at the floor (two dark cells of four) to 255 at the top, sky 240" TO TL-CASE
     MOVE 13 TO WS-FX
     MOVE 2 TO WS-FZ
     CALL "AO-RANGE" USING WR-OP-ADDR(WS-ROW, 1) WR-OP-COUNT(WS-ROW, 1) WS-FX WS-FZ WS-RANGE
     MOVE "024 153 255 240" TO TL-EXPECTED
     PERFORM SHOW-RANGE

*>   A wall east of the poppy: the groups toward it hold one dark cell more (102 at the floor, 204 at the top), the vertex weights blend them
*>   with the groups away from it (the poppy's quads end 0.8 sixteenths from the sides of the cell).
     MOVE WS-STONE TO WS-STATE
     MOVE 14 TO WS-X
     MOVE 5 TO WS-Y
     MOVE 2 TO WS-Z
     PERFORM PUT-CELL
     CALL "MESH-SECTION" USING CLIENT-STATE WS-ROW WS-ONE
     CALL "AO-RANGE" USING WR-OP-ADDR(WS-ROW, 1) WR-OP-COUNT(WS-ROW, 1) WS-FX WS-FZ WS-RANGE
     MOVE "smooth partial faces: a poppy beside a wall: its vertices are weighted between the open groups and the groups at the wall (0.95 x 102 + 0.05 x 153 = 104 at the floor beside the wall; 255 on the quads that face along the wall)"
         TO TL-CASE
     MOVE "024 104 255 240" TO TL-EXPECTED
     PERFORM SHOW-RANGE

*>   The beta mode: one light for the face, no occlusion.
     MOVE 0 TO CL-LIGHT-MODE
     CALL "MESH-SECTION" USING CLIENT-STATE WS-ROW WS-ONE
     MOVE "smooth beta mode: the east corner (6, 5, 5) of the top face beside the wall keeps occlusion 255"
         TO TL-CASE
     MOVE 6 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 5 TO WS-FZ
     MOVE 5.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 5.5 TO WS-CZ
     MOVE "1 000 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth beta mode: the top face of (2, 4, 10) beside the air cell with block light 8 has one light, that of the cell above it"
         TO TL-CASE
     MOVE 3 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 10 TO WS-FZ
     MOVE 2.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 10.5 TO WS-CZ
     MOVE "1 000 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     MOVE "smooth beta mode: glowstone has no emission floor: its top face has the stored block light 0"
         TO TL-CASE
     MOVE 14 TO WS-FX
     MOVE 5 TO WS-FY
     MOVE 13 TO WS-FZ
     MOVE 13.5 TO WS-CX
     MOVE 5 TO WS-CY
     MOVE 13.5 TO WS-CZ
     MOVE "1 000 240 255 255" TO TL-EXPECTED
     PERFORM READ-VERTEX
     STOP RUN.

 PUT-CELL.
*>   The state of a cell; an opaque block holds no light.
     COMPUTE WS-CELL = WS-Y * 256 + WS-Z * 16 + WS-X + 1
     MOVE WS-STATE TO CE-STATE(WS-CELL)
     IF WS-STATE NOT = WS-POPPY
         MOVE 0 TO WS-K WS-L
         CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
     END-IF.

 READ-VERTEX.
     CALL "AO-VERTEX" USING WR-OP-ADDR(WS-ROW, 1) WR-OP-COUNT(WS-ROW, 1) WS-FX WS-FY WS-FZ WS-CX WS-CY WS-CZ WS-OUT
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE WS-FOUND TO WS-N
     STRING WS-N(3:1) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE WS-BLOCK TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE WS-SKY TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE WS-SHADE TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE WS-OCC TO WS-N
     STRING WS-N DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 SHOW-RANGE.
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE WS-R-COUNT TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE WS-R-MIN-OCC TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE WS-R-MAX-OCC TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE WS-R-MIN-SKY TO WS-N
     STRING WS-N DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-MESHER-SMOOTH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. AO-DECODE.
*> USING a vertex (44 bytes), block out, sky out, shade out, occlusion out: the fields of a lit vertex (shim-abi section 9).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-PACKED              BINARY-LONG.
 LINKAGE SECTION.
 01 L-V.
    05 L-F                 FLOAT-SHORT OCCURS 11 TIMES.
 01 L-BLOCK                BINARY-LONG.
 01 L-SKY                  BINARY-LONG.
 01 L-SHADE                BINARY-LONG.
 01 L-OCC                  BINARY-LONG.
 PROCEDURE DIVISION USING L-V L-BLOCK L-SKY L-SHADE L-OCC.
     COMPUTE WS-PACKED = L-F(6)
     DIVIDE WS-PACKED BY 256 GIVING L-SKY REMAINDER L-BLOCK
     COMPUTE WS-PACKED = 0 - L-F(8) - 1
     DIVIDE WS-PACKED BY 256 GIVING L-OCC REMAINDER L-SHADE
     GOBACK.
 END PROGRAM AO-DECODE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. AO-VERTEX.
*> USING mesh address, vertex count, x, y, z of the vertex, x, y, z of the quad's centre (FLOAT-SHORT, section-local), out (found,
*> block, sky, shade, occlusion): the vertex at that place of the quad (6 vertices) whose bounds have that centre.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-Q                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-MIN                 FLOAT-SHORT OCCURS 3 TIMES.
 01 WS-MAX                 FLOAT-SHORT OCCURS 3 TIMES.
 01 B-MESH BASED.
    05 B-VERTEX OCCURS 147456 TIMES.
       10 B-F              FLOAT-SHORT OCCURS 11 TIMES.
 LINKAGE SECTION.
 01 L-ADDR                 USAGE POINTER.
 01 L-COUNT                BINARY-LONG.
 01 L-X                    FLOAT-SHORT.
 01 L-Y                    FLOAT-SHORT.
 01 L-Z                    FLOAT-SHORT.
 01 L-CX                   FLOAT-SHORT.
 01 L-CY                   FLOAT-SHORT.
 01 L-CZ                   FLOAT-SHORT.
 01 L-OUT.
    05 L-FOUND             BINARY-LONG.
    05 L-BLOCK             BINARY-LONG.
    05 L-SKY               BINARY-LONG.
    05 L-SHADE             BINARY-LONG.
    05 L-OCC               BINARY-LONG.
 PROCEDURE DIVISION USING L-ADDR L-COUNT L-X L-Y L-Z L-CX L-CY L-CZ L-OUT.
     INITIALIZE L-OUT
     SET ADDRESS OF B-MESH TO L-ADDR
     PERFORM VARYING WS-Q FROM 0 BY 6 UNTIL WS-Q >= L-COUNT OR L-FOUND = 1
         MOVE 0 TO WS-AT
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             MOVE B-F(WS-Q + 1, WS-A) TO WS-MIN(WS-A) WS-MAX(WS-A)
         END-PERFORM
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
             COMPUTE WS-V = WS-Q + WS-I
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                 IF B-F(WS-V, WS-A) < WS-MIN(WS-A)
                     MOVE B-F(WS-V, WS-A) TO WS-MIN(WS-A)
                 END-IF
                 IF B-F(WS-V, WS-A) > WS-MAX(WS-A)
                     MOVE B-F(WS-V, WS-A) TO WS-MAX(WS-A)
                 END-IF
             END-PERFORM
             IF B-F(WS-V, 1) = L-X AND B-F(WS-V, 2) = L-Y AND B-F(WS-V, 3) = L-Z
                 MOVE WS-V TO WS-AT
             END-IF
         END-PERFORM
         IF WS-AT > 0 AND WS-MIN(1) + WS-MAX(1) = L-CX * 2 AND WS-MIN(2) + WS-MAX(2) = L-CY * 2
                 AND WS-MIN(3) + WS-MAX(3) = L-CZ * 2
             MOVE 1 TO L-FOUND
             CALL "AO-DECODE" USING B-VERTEX(WS-AT) L-BLOCK L-SKY L-SHADE L-OCC
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM AO-VERTEX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. AO-RANGE.
*> USING mesh address, vertex count, cell x, cell z (FLOAT-SHORT), out (count, least and greatest occlusion, least sky light): over
*> the vertices strictly inside the column of that cell (a cross model's quads; the faces of full blocks lie on its border).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-V                   BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-SHADE               BINARY-LONG.
 01 WS-OCC                 BINARY-LONG.
 01 B-MESH BASED.
    05 B-VERTEX OCCURS 147456 TIMES.
       10 B-F              FLOAT-SHORT OCCURS 11 TIMES.
 LINKAGE SECTION.
 01 L-ADDR                 USAGE POINTER.
 01 L-COUNT                BINARY-LONG.
 01 L-X                    FLOAT-SHORT.
 01 L-Z                    FLOAT-SHORT.
 01 L-RANGE.
    05 L-N                 BINARY-LONG.
    05 L-MIN-OCC           BINARY-LONG.
    05 L-MAX-OCC           BINARY-LONG.
    05 L-MIN-SKY           BINARY-LONG.
 PROCEDURE DIVISION USING L-ADDR L-COUNT L-X L-Z L-RANGE.
     MOVE 0 TO L-N L-MAX-OCC
     MOVE 999 TO L-MIN-OCC L-MIN-SKY
     SET ADDRESS OF B-MESH TO L-ADDR
     PERFORM VARYING WS-V FROM 1 BY 1 UNTIL WS-V > L-COUNT
         IF B-F(WS-V, 1) > L-X AND B-F(WS-V, 1) < L-X + 1 AND B-F(WS-V, 3) > L-Z AND B-F(WS-V, 3) < L-Z + 1
             ADD 1 TO L-N
             CALL "AO-DECODE" USING B-VERTEX(WS-V) WS-BLOCK WS-SKY WS-SHADE WS-OCC
             MOVE FUNCTION MIN(L-MIN-OCC, WS-OCC) TO L-MIN-OCC
             MOVE FUNCTION MAX(L-MAX-OCC, WS-OCC) TO L-MAX-OCC
             MOVE FUNCTION MIN(L-MIN-SKY, WS-SKY) TO L-MIN-SKY
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM AO-RANGE.
