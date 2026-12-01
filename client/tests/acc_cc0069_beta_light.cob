*> Acceptance test of CC-0069, the beta lighting mode (operator, 2026-11-29: "I think the main difference between beta and vanila is the lack of
*> smoothing, each face is lit evenly."; 12 sections 1.6 flat path, 1.8 light map, 1.9 and 6.10 entity light; shim-abi section 9 lit vertex): in the
*> beta mode a face has one light, that of the cell it looks into, and no occlusion, where the vanilla mode gives the corners of the same face different
*> values; the vertices are lit vertices, drawn through the light map; an entity under a roof is a lit vertex of its cell's light; the light map and the
*> shader path are those of the vanilla mode. The scene: the flat floor of TEST-PLAY (top at y 10) with a wall block at (6, 10, 5) east of the ground
*> block (5, 9, 5).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0069-BETA-LIGHT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-PATH                PIC X(256).
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO-Z              BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-L                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG VALUE 2.
 01 WS-CSTATE              BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-CX                  FLOAT-SHORT.
 01 WS-CY                  FLOAT-SHORT.
 01 WS-CZ                  FLOAT-SHORT.
 01 WS-OUT.
    05 WS-FOUND            BINARY-LONG.
    05 WS-DISTINCT         BINARY-LONG.
    05 WS-O-BLOCK          BINARY-LONG.
    05 WS-O-SKY            BINARY-LONG.
    05 WS-O-SHADE          BINARY-LONG.
    05 WS-O-OCC            BINARY-LONG.
 01 WS-N                   PIC 999.
 01 WS-I                   BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-LIT                 BINARY-LONG.
 01 WS-B                   PIC Z(5)9.
 01 WS-E                   PIC Z(5)9.
 01 WS-MODE-F              FLOAT-SHORT.
 01 WS-MAP-BETA            PIC X(1024).
 01 WS-MAP-VANILLA         PIC X(1024).
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "TEST-STEP" USING CLIENT-STATE
     MOVE 6 TO WS-X
     MOVE 10 TO WS-Y
     MOVE 5 TO WS-Z
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     CALL "WORLD-ROW" USING CLIENT-STATE WS-ZERO WS-ZERO-Z WS-ROW
     MOVE 5.5 TO WS-CX WS-CZ
     MOVE 10 TO WS-CY

     MOVE 1 TO CL-LIGHT-MODE CL-AO
     CALL "MESH-SECTION" USING CLIENT-STATE WS-ROW WS-ONE
     MOVE "acceptance CC-0069 given the vanilla mode and ground beside a wall when it is meshed then the top face has more than one light (the scene differs)"
         TO TL-CASE
     CALL "QUAD-LIGHT" USING WR-OP-ADDR(WS-ROW, 1) WR-OP-COUNT(WS-ROW, 1) WS-CX WS-CY WS-CZ WS-OUT
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-FOUND = 1 AND WS-DISTINCT > 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE 0 TO CL-LIGHT-MODE
     CALL "MESH-SECTION" USING CLIENT-STATE WS-ROW WS-ONE
     MOVE "acceptance CC-0069 given the beta mode and ground beside a wall when it is meshed then the six vertices of the top face have one light, no occlusion (found, lights, block, sky, shade, occlusion)"
         TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "1 001 000 240 255 255" TO TL-EXPECTED
     PERFORM SHOW-QUAD

*>   The cell above the ground block gets block light 9 and sky light 4.
     MOVE 5 TO WS-X WS-Z
     MOVE 10 TO WS-Y
     MOVE 1 TO WS-K
     MOVE 9 TO WS-L
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
     MOVE 0 TO WS-K
     MOVE 4 TO WS-L
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
     CALL "MESH-SECTION" USING CLIENT-STATE WS-ROW WS-ONE
     MOVE "acceptance CC-0069 given the beta mode and a face whose cell has block light 9 and sky light 4 when it is meshed then its vertices are lit vertices with those levels: 144, 64"
         TO TL-CASE
     MOVE "1 001 144 064 255 255" TO TL-EXPECTED
     PERFORM SHOW-QUAD

*>   The ao option does not apply: off, the same face.
     MOVE 0 TO CL-AO
     CALL "MESH-SECTION" USING CLIENT-STATE WS-ROW WS-ONE
     MOVE 1 TO CL-AO
     MOVE "acceptance CC-0069 given the beta mode when the ao option is off then the face is the same" TO TL-CASE
     MOVE "1 001 144 064 255 255" TO TL-EXPECTED
     PERFORM SHOW-QUAD

*>   An operator entity at (4.5, 54, 8.5) under a roof block: the cell its light is read from (the cell of its feet, as in the vanilla mode) holds sky
*>   light 3 and block light 7.
     MOVE "contract/fixtures/wire/play-s2c-01-add-entity-operator.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE 4 TO WS-X
     MOVE 8 TO WS-Z
     COMPUTE WS-Y = FUNCTION INTEGER(EN-Y(1)) + 2
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     SUBTRACT 2 FROM WS-Y
     MOVE 0 TO WS-K
     MOVE 3 TO WS-L
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
     MOVE 1 TO WS-K
     MOVE 7 TO WS-L
     CALL "LIGHT-SET" USING WR-ADDR(WS-ROW) WS-K WS-Y WS-X WS-Z WS-L
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-CSTATE WS-SKY WS-BLOCK
     MOVE 1 TO RL-CULL-DISABLE
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0069 given the beta mode and an entity under a roof (sky 3, block 7 in its cell) when it is drawn then every vertex is a lit vertex of that light: brightness 12400 (cell sky, cell block, all lit, brightness)"
         TO TL-CASE
     MOVE "003 007 1 12400" TO TL-EXPECTED
     MOVE 0 TO WS-LIT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-EN-COUNT
         IF RL-EN-SKY(WS-I) < 0
             ADD 1 TO WS-LIT
         END-IF
     END-PERFORM
     MOVE 0 TO WS-B WS-I
     IF RL-EN-COUNT > 0 AND WS-LIT = RL-EN-COUNT
         MOVE 1 TO WS-I
         COMPUTE WS-B ROUNDED = RL-EN-B(1)
     END-IF
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     MOVE WS-SKY TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE WS-BLOCK TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE WS-I TO WS-N
     STRING WS-N(3:1) " " FUNCTION TRIM(WS-B) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The light map and the shader path of the vanilla mode: by night (tick 18000) the map is the tinted one of 12 section 1.8.
     MOVE 18000 TO PL-TIME
     MOVE 1 TO CL-LIGHT-MODE
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP-VANILLA
     MOVE 0 TO CL-LIGHT-MODE
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP-BETA
     MOVE 6000 TO PL-TIME
     MOVE "acceptance CC-0069 given the beta mode when night falls then the light map is that of the vanilla mode and sky 15 is blue (equal, red < blue)"
         TO TL-CASE
     MOVE "1 1" TO TL-EXPECTED
     MOVE "0 0" TO TL-OBSERVED
     IF WS-MAP-BETA = WS-MAP-VANILLA
         MOVE "1" TO TL-OBSERVED(1:1)
     END-IF
     IF WS-MAP-BETA(961:1) < WS-MAP-BETA(963:1)
         MOVE "1" TO TL-OBSERVED(3:1)
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "acceptance CC-0069 the shader path of the beta mode is the light map path (1), of vanilla 1, of vibrant 2" TO TL-CASE
     MOVE "1 1 2" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 2
         MOVE WS-I TO CL-LIGHT-MODE
         MOVE -1 TO WS-MODE-F
         CALL "LIT-SHADER-PATH" USING CLIENT-STATE WS-MODE-F
         MOVE WS-MODE-F TO WS-N
         STRING WS-N(3:1) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     END-PERFORM
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-QUAD.
     CALL "QUAD-LIGHT" USING WR-OP-ADDR(WS-ROW, 1) WR-OP-COUNT(WS-ROW, 1) WS-CX WS-CY WS-CZ WS-OUT
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     MOVE WS-FOUND TO WS-N
     STRING WS-N(3:1) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE WS-DISTINCT TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE WS-O-BLOCK TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE WS-O-SKY TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE WS-O-SHADE TO WS-N
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE WS-O-OCC TO WS-N
     STRING WS-N DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM ACC-CC0069-BETA-LIGHT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. QUAD-LIGHT.
*> USING mesh address, vertex count, x, y, z of a quad's centre (FLOAT-SHORT, section-local), out (found, the number of different lights among its six
*> vertices, then block, sky, shade and occlusion of its first vertex as a lit vertex, shim-abi section 9; all 0 when the vertex is not a lit vertex).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-Q                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-W                   BINARY-LONG.
 01 WS-SAME                BINARY-LONG.
 01 WS-PACKED              BINARY-LONG.
 01 WS-MIN                 FLOAT-SHORT OCCURS 3 TIMES.
 01 WS-MAX                 FLOAT-SHORT OCCURS 3 TIMES.
 01 B-MESH BASED.
    05 B-VERTEX OCCURS 147456 TIMES.
       10 B-F              FLOAT-SHORT OCCURS 11 TIMES.
 LINKAGE SECTION.
 01 L-ADDR                 USAGE POINTER.
 01 L-COUNT                BINARY-LONG.
 01 L-CX                   FLOAT-SHORT.
 01 L-CY                   FLOAT-SHORT.
 01 L-CZ                   FLOAT-SHORT.
 01 L-OUT.
    05 L-FOUND             BINARY-LONG.
    05 L-DISTINCT          BINARY-LONG.
    05 L-BLOCK             BINARY-LONG.
    05 L-SKY               BINARY-LONG.
    05 L-SHADE             BINARY-LONG.
    05 L-OCC               BINARY-LONG.
 PROCEDURE DIVISION USING L-ADDR L-COUNT L-CX L-CY L-CZ L-OUT.
     INITIALIZE L-OUT
     SET ADDRESS OF B-MESH TO L-ADDR
     PERFORM VARYING WS-Q FROM 0 BY 6 UNTIL WS-Q >= L-COUNT OR L-FOUND = 1
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             MOVE B-F(WS-Q + 1, WS-A) TO WS-MIN(WS-A) WS-MAX(WS-A)
         END-PERFORM
         PERFORM VARYING WS-I FROM 2 BY 1 UNTIL WS-I > 6
             COMPUTE WS-V = WS-Q + WS-I
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                 IF B-F(WS-V, WS-A) < WS-MIN(WS-A)
                     MOVE B-F(WS-V, WS-A) TO WS-MIN(WS-A)
                 END-IF
                 IF B-F(WS-V, WS-A) > WS-MAX(WS-A)
                     MOVE B-F(WS-V, WS-A) TO WS-MAX(WS-A)
                 END-IF
             END-PERFORM
         END-PERFORM
         IF WS-MIN(1) + WS-MAX(1) = L-CX * 2 AND WS-MIN(2) + WS-MAX(2) = L-CY * 2 AND WS-MIN(3) + WS-MAX(3) = L-CZ * 2
             MOVE 1 TO L-FOUND
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
                 COMPUTE WS-V = WS-Q + WS-I
                 MOVE 0 TO WS-SAME
                 PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J >= WS-I
                     COMPUTE WS-W = WS-Q + WS-J
                     IF B-F(WS-W, 6) = B-F(WS-V, 6) AND B-F(WS-W, 8) = B-F(WS-V, 8)
                         MOVE 1 TO WS-SAME
                     END-IF
                 END-PERFORM
                 IF WS-SAME = 0
                     ADD 1 TO L-DISTINCT
                 END-IF
             END-PERFORM
             IF B-F(WS-Q + 1, 8) < 0
                 COMPUTE WS-PACKED = B-F(WS-Q + 1, 6)
                 DIVIDE WS-PACKED BY 256 GIVING L-SKY REMAINDER L-BLOCK
                 COMPUTE WS-PACKED = 0 - B-F(WS-Q + 1, 8) - 1
                 DIVIDE WS-PACKED BY 256 GIVING L-OCC REMAINDER L-SHADE
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM QUAD-LIGHT.
 COPY CLTEST.
