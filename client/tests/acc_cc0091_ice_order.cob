*> CC-0091, the order of the translucent quads inside a section (operator: "the ice surfaces are rendered wrong when next to flowing water"; "the ice bug
*> occurs from the opposite direction"). The translucent mesh of a section is drawn without depth write, so where two of its quads overlap on the screen the one
*> drawn later is painted over the other: RENDER-LIST-BUILD puts the quads back to front for the eye (squared distance from the eye to the quad's centre, the
*> farthest first; a rendering technique chosen for the first version: docs/protocol states no rule for this order).
*> The scene: a trough of water sources along x (z 6, x 3 to 9, row y 5) between two rows of ice (z 5 and z 7), in section 1 of chunk (0, 0): 60 ice faces and 39
*> water faces (7 tops and their 7 copies for the inside, 7 bottoms, 14 one-sided sides with the overlay sprite toward the ice, 2 end sides and their 2 copies),
*> all translucent (the pack mini-water over mini-ice gives the water its sprites). It is seen from the south, the north, the west, the east and from above
*> (--camera: CL-CAM-*). Then the rules of when a section is sorted again: not while the eye stands, not before it has moved a block, after a new mesh, the
*> nearest section first within the frame's budget of quads, and a far section (a single ice block 108 blocks away in chunk (-6, 0)) only after a move in
*> proportion to its distance.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0091-ICE-ORDER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CELLS.
 COPY CONTENT.
 COPY TESTLIB.
 01 WS-ROW                 BINARY-LONG.
 01 WS-FAR-ROW             BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO-Z              BINARY-LONG VALUE 0.
 01 WS-FAR-CX              BINARY-LONG VALUE -6.
 01 WS-BIG                 BINARY-LONG VALUE 64.
 01 WS-X                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-WY                  BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-KEYSTR              PIC X(112).
 01 WS-ID                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-BLOCK-ROW           PIC X(819).
 01 WS-ICE                 BINARY-LONG.
 01 WS-WATER               BINARY-LONG.
 01 WS-VIEW                BINARY-LONG.
 01 WS-NAMES               PIC X(25) VALUE "southnorthwest east above".
 01 WS-NAME-TABLE REDEFINES WS-NAMES.
    05 WS-NAME             PIC X(5) OCCURS 5 TIMES.
*> The mesh under the cases: a row, the section's slot, the eye relative to the section's lowest corner.
 01 WS-T-ROW               BINARY-LONG.
 01 WS-T-SLOT              BINARY-LONG.
 01 WS-LX                  FLOAT-LONG.
 01 WS-LY                  FLOAT-LONG.
 01 WS-LZ                  FLOAT-LONG.
 01 WS-QN                  BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-UPL                 BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-PREV                FLOAT-LONG.
 01 WS-CX                  FLOAT-LONG.
 01 WS-CY                  FLOAT-LONG.
 01 WS-CZ                  FLOAT-LONG.
 01 WS-SUM                 FLOAT-LONG.
 01 WS-SUM0                FLOAT-LONG.
*> A quad looked for by its centre: the first and the last place in the mesh of a quad with that centre (0 none).
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-FIRST               BINARY-LONG.
 01 WS-LAST                BINARY-LONG.
 01 WS-NEAR-AT             BINARY-LONG.
 01 WS-N3                  PIC 9(3).
 01 WS-N3B                 PIC 9(3).
 01 WS-N6                  PIC 9(6).
 01 B-VERTICES BASED.
    05 B-VERTEX OCCURS 150000 TIMES.
       10 B-XYZ            FLOAT-SHORT OCCURS 3 TIMES.
       10 B-REST           FLOAT-SHORT OCCURS 8 TIMES.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "PACK-STACK-INIT" USING CLIENT-STATE
     ADD 1 TO PK-COUNT
     INITIALIZE PK-PACK(PK-COUNT)
     MOVE 1 TO PK-KIND(PK-COUNT)
     MOVE 3 TO PK-LEVEL(PK-COUNT)
     MOVE "generated/vanilla" TO PK-ID(PK-COUNT)
     MOVE 17 TO PK-ID-LENGTH(PK-COUNT)
     MOVE "client/tests/fixtures/mini-ice" TO PK-ROOT(PK-COUNT)
     MOVE 30 TO PK-ROOT-LENGTH(PK-COUNT)
     CALL "PACK-STACK-OPEN" USING CLIENT-STATE
     CALL "PACK-SOURCE-FILES" USING CLIENT-STATE PK-COUNT
     ADD 1 TO PK-COUNT
     INITIALIZE PK-PACK(PK-COUNT)
     MOVE 1 TO PK-KIND(PK-COUNT)
     MOVE 3 TO PK-LEVEL(PK-COUNT)
     MOVE "file/mini-water" TO PK-ID(PK-COUNT)
     MOVE 15 TO PK-ID-LENGTH(PK-COUNT)
     MOVE "client/tests/fixtures/mini-water" TO PK-ROOT(PK-COUNT)
     MOVE 32 TO PK-ROOT-LENGTH(PK-COUNT)
     CALL "PACK-STACK-OPEN" USING CLIENT-STATE
     CALL "PACK-SOURCE-FILES" USING CLIENT-STATE PK-COUNT
     CALL "ATLAS-BUILD" USING CLIENT-STATE
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 0 TO ST-READY MB-CREDIT-ON
     CALL "MODELS-BAKE" USING CLIENT-STATE
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE 384 TO PL-HEIGHT
     MOVE -64 TO PL-MIN-Y
     MOVE 0 TO PL-HAS-SKY
     MOVE 1000 TO SK-U
     MOVE 1 TO MB-FAKE
     MOVE 0 TO MB-FAKE-STEP MB-FAKE-NOW
     MOVE 1000000000 TO MB-BUDGET-US
     MOVE 800 TO IN-WIN-W
     MOVE 600 TO IN-WIN-H
     MOVE SCR-WORLD TO SM-SCREEN
     MOVE 6.5 TO PL-X PL-Z
     MOVE -58 TO PL-Y
     MOVE "ice" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-ICE WS-STATUS
     MOVE SPACES TO WS-KEYSTR
     MOVE "water" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-WATER WS-STATUS
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-ZERO WS-ZERO-Z WS-ROW
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
     MOVE ALL X"FF" TO CE-SKYS
     PERFORM VARYING WS-CELL FROM 1 BY 1 UNTIL WS-CELL > 12288
         MOVE 0 TO CE-STATE(WS-CELL)
     END-PERFORM
     COMPUTE WS-WY = 5 + PL-MIN-Y
     PERFORM VARYING WS-X FROM 3 BY 1 UNTIL WS-X > 9
         MOVE 5 TO WS-Z
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-WY WS-Z WS-ICE
         MOVE 6 TO WS-Z
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-WY WS-Z WS-WATER
         MOVE 7 TO WS-Z
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-WY WS-Z WS-ICE
     END-PERFORM
     MOVE WS-ROW TO WS-T-ROW
     PERFORM MESH-ROW
     COMPUTE WS-T-SLOT = MESH-SLOT-BASE + (WS-ROW - 1) * CL-MAX-SECTIONS * 2 + 1
     MOVE 0 TO WS-LX WS-LY WS-LZ
     PERFORM READ-ORDER
     MOVE WS-SUM TO WS-SUM0
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0091 Given a trough of water between two rows of ice When the section is meshed Then its translucent mesh holds the 60 ice faces and the 39 water faces (594 vertices)" TO TL-CASE
     MOVE 594 TO TL-EXPECTED-N
     MOVE WR-TR-COUNT(WS-ROW, 1) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   From each of the four sides and from above.
     MOVE 1 TO CL-CAM-SET
     PERFORM VARYING WS-VIEW FROM 1 BY 1 UNTIL WS-VIEW > 5
         EVALUATE WS-VIEW
             WHEN 1
                 MOVE 6.5 TO CL-CAM-X
                 MOVE -55 TO CL-CAM-Y
                 MOVE 14.5 TO CL-CAM-Z
                 MOVE 180 TO CL-CAM-YAW
                 MOVE 25 TO CL-CAM-PITCH
             WHEN 2
                 MOVE -2.5 TO CL-CAM-Z
                 MOVE 0 TO CL-CAM-YAW
             WHEN 3
                 MOVE -4.5 TO CL-CAM-X
                 MOVE 6.5 TO CL-CAM-Z
                 MOVE -90 TO CL-CAM-YAW
             WHEN 4
                 MOVE 17.5 TO CL-CAM-X
                 MOVE 90 TO CL-CAM-YAW
             WHEN OTHER
                 MOVE 6.5 TO CL-CAM-X
                 MOVE -48 TO CL-CAM-Y
                 MOVE 0 TO CL-CAM-YAW
                 MOVE 90 TO CL-CAM-PITCH
         END-EVALUATE
         CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
         PERFORM LOCAL-EYE
         PERFORM READ-ORDER
         PERFORM COUNT-UPLOADS
         MOVE "N" TO TL-MODE
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0091 Given the trough seen from " WS-NAME(WS-VIEW) " When the frame is built Then no quad of the section is drawn "
             & "before one farther from the eye (pairs out of order)" DELIMITED BY SIZE INTO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-BAD TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>       The face nearest this eye (an ice face of the bank on its side; from above an ice top) and one behind it (the water's top in the trough, at 8 / 9 less 0.001).
         MOVE 5.5 TO WS-FY
         EVALUATE WS-VIEW
             WHEN 1
                 MOVE 6.5 TO WS-FX
                 MOVE 8 TO WS-FZ
             WHEN 2
                 MOVE 6.5 TO WS-FX
                 MOVE 5 TO WS-FZ
             WHEN 3
                 MOVE 3 TO WS-FX
                 MOVE 5.5 TO WS-FZ
             WHEN 4
                 MOVE 10 TO WS-FX
                 MOVE 5.5 TO WS-FZ
             WHEN OTHER
                 MOVE 6.5 TO WS-FX
                 MOVE 6 TO WS-FY
                 MOVE 5.5 TO WS-FZ
         END-EVALUATE
         PERFORM FIND-QUAD
         MOVE WS-FIRST TO WS-NEAR-AT
         MOVE 6.5 TO WS-FX WS-FZ
*>       (From the west and the east the water cell next to the far end: the end cells' outer corners are lower, beside the air.)
         IF WS-VIEW = 3
             MOVE 8.5 TO WS-FX
         END-IF
         IF WS-VIEW = 4
             MOVE 4.5 TO WS-FX
         END-IF
         COMPUTE WS-FY = 5 + 8 / 9 - 0.001
         PERFORM FIND-QUAD
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0091 Given the trough seen from " WS-NAME(WS-VIEW) " When the frame is built Then the ice face nearest the eye is drawn "
             & "after the water's top behind it (1; both found)" DELIMITED BY SIZE INTO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         IF WS-NEAR-AT > WS-LAST AND WS-LAST > 0
             MOVE 1 TO TL-OBSERVED-N
         END-IF
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE "T" TO TL-MODE
         MOVE SPACES TO TL-CASE TL-EXPECTED TL-OBSERVED
         STRING "acceptance CC-0091 Given the trough seen from " WS-NAME(WS-VIEW) " When the frame is built Then the mesh holds the same quads "
             & "(vertices, sum of their coordinates) and is uploaded once" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE WS-N6 ROUNDED = WS-SUM0
         STRING "594 " WS-N6 " uploads 1" DELIMITED BY SIZE INTO TL-EXPECTED
         MOVE WR-TR-COUNT(WS-ROW, 1) TO WS-N3
         COMPUTE WS-N6 ROUNDED = WS-SUM
         MOVE WS-UPL TO WS-N3B
         STRING WS-N3 " " WS-N6 " uploads " WS-N3B(3:1) DELIMITED BY SIZE INTO TL-OBSERVED
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM

*>   The eye stands: nothing is sorted and nothing uploaded.
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     PERFORM COUNT-UPLOADS
     MOVE "acceptance CC-0091 Given a sorted section When the next frame has the same eye Then no section is sorted and the mesh is not uploaded (sections, uploads)" TO TL-CASE
     MOVE "sorted 000 uploads 000" TO TL-EXPECTED
     PERFORM SHOW-SORTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Less than a block from the eye of the last sort: nothing; a block or more: sorted again.
     MOVE 7.4 TO CL-CAM-X
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     PERFORM COUNT-UPLOADS
     MOVE "acceptance CC-0091 Given a sorted section When the eye has moved 0.9 blocks Then it is not sorted again" TO TL-CASE
     MOVE "sorted 000 uploads 000" TO TL-EXPECTED
     PERFORM SHOW-SORTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 6.5 TO CL-CAM-X
     MOVE -44.5 TO CL-CAM-Z
     MOVE -40 TO CL-CAM-Y
     MOVE 0 TO CL-CAM-YAW
     MOVE 20 TO CL-CAM-PITCH
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     PERFORM COUNT-UPLOADS
     PERFORM LOCAL-EYE
     PERFORM READ-ORDER
     MOVE "acceptance CC-0091 Given a sorted section When the eye has moved a block or more Then it is sorted again for the new eye and uploaded (sections, uploads, pairs out of order)" TO TL-CASE
     MOVE "sorted 001 uploads 001 bad 000" TO TL-EXPECTED
     PERFORM SHOW-SORTED
     MOVE WS-BAD TO WS-N3
     STRING TL-OBSERVED(1:22) " bad " WS-N3 DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A new mesh is in the mesher's order: it is sorted in the frame that uploads it, and uploaded once.
     PERFORM MESH-ROW
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0091 Given a section meshed again When the mesher has run Then the section is marked as not sorted" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WR-TR-SORTED(WS-ROW, 1) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     PERFORM COUNT-UPLOADS
     PERFORM READ-ORDER
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0091 Given a section meshed again When the next frame is built Then it is sorted before its one upload (sections, uploads, pairs out of order)" TO TL-CASE
     MOVE "sorted 001 uploads 001 bad 000" TO TL-EXPECTED
     PERFORM SHOW-SORTED
     MOVE WS-BAD TO WS-N3
     STRING TL-OBSERVED(1:22) " bad " WS-N3 DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A far section: one ice block in chunk (-6, 0) at (-88, row y 5, 6), on the line of an eye at (20.5, -58.5, 6.5) that looks west; the trough is 11 blocks from
*>   that eye, the far section's centre 108.5.
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-FAR-CX WS-ZERO-Z WS-FAR-ROW
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-FAR-ROW)
     MOVE ALL X"FF" TO CE-SKYS
     PERFORM VARYING WS-CELL FROM 1 BY 1 UNTIL WS-CELL > 12288
         MOVE 0 TO CE-STATE(WS-CELL)
     END-PERFORM
     MOVE -88 TO WS-X
     MOVE 6 TO WS-Z
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-X WS-WY WS-Z WS-ICE
     MOVE WS-FAR-ROW TO WS-T-ROW
     PERFORM MESH-ROW
     MOVE 20.5 TO CL-CAM-X
     MOVE -58.5 TO CL-CAM-Y
     MOVE 6.5 TO CL-CAM-Z
     MOVE 90 TO CL-CAM-YAW
     MOVE 0 TO CL-CAM-PITCH
     MOVE 1 TO TS-BUDGET
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0091 Given two sections to sort and a budget of 1 quad When the frame is built Then only the nearest is sorted (sections, quads, near sorted, far sorted)" TO TL-CASE
     MOVE "001 099 1 0" TO TL-EXPECTED
     PERFORM SHOW-BUDGET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0091 Given the far section left over When the next frame is built Then it is sorted (sections, quads, near sorted, far sorted)" TO TL-CASE
     MOVE "001 006 1 1" TO TL-EXPECTED
     PERFORM SHOW-BUDGET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE CL-TSORT-QUADS TO TS-BUDGET
     MOVE 22.5 TO CL-CAM-X
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0091 Given a section 108.5 blocks away (a move of 108.5 / 16 = 6.8 blocks sorts it) When the eye has moved 2 blocks Then only the near section is sorted again" TO TL-CASE
     MOVE "001 099 1 1" TO TL-EXPECTED
     PERFORM SHOW-BUDGET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 28.5 TO CL-CAM-X
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     COMPUTE WS-T-SLOT = MESH-SLOT-BASE + (WS-FAR-ROW - 1) * CL-MAX-SECTIONS * 2 + 1
     PERFORM COUNT-UPLOADS
     MOVE "acceptance CC-0091 Given that section When the eye has moved 8 blocks along its line Then both are sorted again; the far one, its order unchanged, is not uploaded (sections, quads, far uploads)" TO TL-CASE
     MOVE "002 105 000" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE TS-SECTIONS TO WS-N3
     MOVE TS-QUADS TO WS-N3B
     STRING WS-N3 " " WS-N3B DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE WS-UPL TO WS-N3B
     STRING TL-OBSERVED(1:7) " " WS-N3B DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO TS-BUDGET
     MOVE 40.5 TO CL-CAM-X
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0091 Given a budget of no quads When the eye has moved 12 blocks Then nothing is sorted (sections, quads, near sorted, far sorted)" TO TL-CASE
     MOVE "000 000 1 1" TO TL-EXPECTED
     PERFORM SHOW-BUDGET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The sections a frame may sort (TS-SECTION-BUDGET; CL-INIT gives CL-TSORT-SECTIONS).
     MOVE "acceptance CC-0091 Given a started client When a frame sorts Then it may sort CL-TSORT-SECTIONS (8) sections (budget, constant)" TO TL-CASE
     MOVE "008 008" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE TS-SECTION-BUDGET TO WS-N3
     MOVE CL-TSORT-SECTIONS TO WS-N3B
     STRING WS-N3 " " WS-N3B DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE CL-TSORT-QUADS TO TS-BUDGET
     MOVE 1 TO TS-SECTION-BUDGET
     MOVE 0 TO WR-TR-SORTED(WS-ROW, 1) WR-TR-SORTED(WS-FAR-ROW, 1)
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0091 Given two sections to sort and a budget of 1 section When the frame is built Then only the nearest is sorted (sections, quads, near sorted, far sorted)" TO TL-CASE
     MOVE "001 099 1 0" TO TL-EXPECTED
     PERFORM SHOW-BUDGET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0091 Given the far section left over by the section budget When the next frame is built Then it is sorted (sections, quads, near sorted, far sorted)" TO TL-CASE
     MOVE "001 006 1 1" TO TL-EXPECTED
     PERFORM SHOW-BUDGET
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO CT-OPEN
     STOP RUN.

*> Every section of the row WS-T-ROW is meshed again.
 MESH-ROW.
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 24
         MOVE 1 TO WR-DIRTY(WS-T-ROW, WS-S)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 400 OR WR-DIRTY(WS-T-ROW, 1) = 0
         CALL "MESH-DIRTY" USING CLIENT-STATE WS-BIG
     END-PERFORM.

*> The camera relative to the lowest corner of section 1 of chunk (0, 0).
 LOCAL-EYE.
     MOVE CL-CAM-X TO WS-LX
     COMPUTE WS-LY = CL-CAM-Y - PL-MIN-Y
     MOVE CL-CAM-Z TO WS-LZ.

*> The translucent mesh of section 1 of the trough's row in the order it is drawn: the pairs of neighbours of which the second is farther from the eye than the first
*> (by more than 0.01 squared blocks: the sort's key is in 256ths), and the sum of every vertex coordinate.
 READ-ORDER.
     MOVE 0 TO WS-BAD WS-SUM
     COMPUTE WS-QN = WR-TR-COUNT(WS-ROW, 1) / 6
     SET ADDRESS OF B-VERTICES TO WR-TR-ADDR(WS-ROW, 1)
     PERFORM VARYING WS-Q FROM 1 BY 1 UNTIL WS-Q > WS-QN
         PERFORM QUAD-CENTRE
         COMPUTE WS-D = (WS-CX - WS-LX) ** 2 + (WS-CY - WS-LY) ** 2 + (WS-CZ - WS-LZ) ** 2
         IF WS-Q > 1 AND WS-D > WS-PREV + 0.01
             ADD 1 TO WS-BAD
         END-IF
         MOVE WS-D TO WS-PREV
         PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 5
             COMPUTE WS-SUM = WS-SUM + B-XYZ(WS-V + WS-I, 1) + B-XYZ(WS-V + WS-I, 2) + B-XYZ(WS-V + WS-I, 3)
         END-PERFORM
     END-PERFORM.

*> The centre of the quad WS-Q: the middle of its diagonal (the first and the third of its six vertices are opposite corners).
 QUAD-CENTRE.
     COMPUTE WS-V = (WS-Q - 1) * 6 + 1
     COMPUTE WS-CX = (B-XYZ(WS-V, 1) + B-XYZ(WS-V + 2, 1)) / 2
     COMPUTE WS-CY = (B-XYZ(WS-V, 2) + B-XYZ(WS-V + 2, 2)) / 2
     COMPUTE WS-CZ = (B-XYZ(WS-V, 3) + B-XYZ(WS-V + 2, 3)) / 2.

 FIND-QUAD.
     MOVE 0 TO WS-FIRST WS-LAST
     PERFORM VARYING WS-Q FROM 1 BY 1 UNTIL WS-Q > WS-QN
         PERFORM QUAD-CENTRE
         IF FUNCTION ABS(WS-CX - WS-FX) < 0.01 AND FUNCTION ABS(WS-CY - WS-FY) < 0.01 AND FUNCTION ABS(WS-CZ - WS-FZ) < 0.01
             IF WS-FIRST = 0
                 MOVE WS-Q TO WS-FIRST
             END-IF
             MOVE WS-Q TO WS-LAST
         END-IF
     END-PERFORM.

*> The uploads of the slot WS-T-SLOT in the frame's list.
 COUNT-UPLOADS.
     MOVE 0 TO WS-UPL
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-UPLOAD-COUNT
         IF RL-U-SLOT(WS-I) = WS-T-SLOT
             ADD 1 TO WS-UPL
         END-IF
     END-PERFORM.

 SHOW-SORTED.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     MOVE TS-SECTIONS TO WS-N3
     MOVE WS-UPL TO WS-N3B
     STRING "sorted " WS-N3 " uploads " WS-N3B DELIMITED BY SIZE INTO TL-OBSERVED.

 SHOW-BUDGET.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     MOVE TS-SECTIONS TO WS-N3
     MOVE TS-QUADS TO WS-N3B
     STRING WS-N3 " " WS-N3B " " WR-TR-SORTED(WS-ROW, 1) " " WR-TR-SORTED(WS-FAR-ROW, 1) DELIMITED BY SIZE INTO TL-OBSERVED.
 END PROGRAM ACC-CC0091-ICE-ORDER.
