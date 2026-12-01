*> CC-0091 (operator play-test of 2026-11-30: "the ice surfaces are rendered wrong when next to flowing water"; "the ice bug occurs from the opposite direction"): a
*> row of ice beside two rows of water of one level, for every level 0 to 7 and the falling state (level 8), with the ice on each of the four sides of the water:
*> west (ice x 5, water x 6 and 7, along z 3 to 9), east (ice x 7, water x 6 and 5), north (ice z 5, water z 6 and 7, along x 3 to 9), south (ice z 7, water z 6 and 5).
*> The cases read the mesh in the coordinates across (5 to 6 the ice, 6 to 8 the water) and along. 29a section 10.2: the height of a neighbour that is a solid
*> block is -1.0 and is left out of the corner average (0.0 is the height of a non-solid block without fluid), and ice is solid (24 part 1 section 5.2: a full
*> collision shape), so the water surface of the water cell beside the ice is flat at its own height (amount / 9; 10.3: the top 0.001 lower, the side toward the ice up to
*> the corner heights). The ice is seven full cubes: 30 outside faces (the seven toward the water are drawn: water does not occlude), every vertex on y 5 or y 6.
*> The pack of this test holds no water sprite, so the water takes the missing sprite and goes to the opaque mesh; the ice is the translucent mesh.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0091-ICE-WATER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CELLS.
 COPY CONTENT.
 COPY TESTLIB.
 01 WS-ROW                 BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO-Z              BINARY-LONG VALUE 0.
 01 WS-BIG                 BINARY-LONG VALUE 64.
 01 WS-Z                   BINARY-LONG.
 01 WS-WY                  BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-DIRTY               BINARY-LONG.
 01 WS-KEYSTR              PIC X(112).
 01 WS-ID                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-BLOCK-ROW           PIC X(819).
 01 WS-ICE                 BINARY-LONG.
 01 WS-WATER               BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-AMOUNT              BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-QN                  BINARY-LONG.
 01 WS-OFF                 BINARY-LONG.
 01 WS-WEST                FLOAT-LONG.
 01 WS-EAST                FLOAT-LONG.
 01 WS-D                   PIC 9.
 01 WS-SIDE                BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-AX                  BINARY-LONG.
 01 WS-ACROSS              FLOAT-LONG.
 01 WS-ALONG               FLOAT-LONG.
 01 WS-NAMES               PIC X(20) VALUE "west east northsouth".
 01 WS-NAME-TABLE REDEFINES WS-NAMES.
    05 WS-NAME             PIC X(5) OCCURS 4 TIMES.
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
     CALL "ATLAS-BUILD" USING CLIENT-STATE
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 1 TO CT-OPEN
     MOVE 0 TO ST-READY MB-CREDIT-ON
     CALL "MODELS-BAKE" USING CLIENT-STATE
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE 384 TO PL-HEIGHT
     MOVE -64 TO PL-MIN-Y
     MOVE 1 TO PL-HAS-SKY
     MOVE 1000 TO SK-U
     MOVE 1 TO MB-FAKE
     MOVE 0 TO MB-FAKE-STEP MB-FAKE-NOW
     MOVE 1000000000 TO MB-BUDGET-US
     MOVE "ice" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-ICE WS-STATUS
     MOVE SPACES TO WS-KEYSTR
     MOVE "water" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-WATER WS-STATUS
     PERFORM VARYING WS-SIDE FROM 1 BY 1 UNTIL WS-SIDE > 4
     PERFORM VARYING WS-LEVEL FROM 0 BY 1 UNTIL WS-LEVEL > 8
         CALL "WORLD-CLEAR" USING CLIENT-STATE
         CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-ZERO WS-ZERO-Z WS-ROW
         SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
         MOVE ALL X"FF" TO CE-SKYS
         PERFORM VARYING WS-CELL FROM 1 BY 1 UNTIL WS-CELL > 12288
             MOVE 0 TO CE-STATE(WS-CELL)
         END-PERFORM
         COMPUTE WS-WY = 5 + PL-MIN-Y
         COMPUTE WS-STATE = WS-WATER + WS-LEVEL
         PERFORM VARYING WS-Z FROM 3 BY 1 UNTIL WS-Z > 9
             PERFORM VARYING WS-A FROM 5 BY 1 UNTIL WS-A > 7
                 PERFORM PLACE-CELL
             END-PERFORM
         END-PERFORM
         PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 24
             MOVE 1 TO WR-DIRTY(WS-ROW, WS-S)
         END-PERFORM
         MOVE 0 TO WS-FRAMES
         MOVE 1 TO WS-DIRTY
         PERFORM UNTIL WS-DIRTY = 0 OR WS-FRAMES > 400
             ADD 1 TO WS-FRAMES
             CALL "MESH-DIRTY" USING CLIENT-STATE WS-BIG
             MOVE 0 TO WS-DIRTY
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 24
                 IF WR-DIRTY(WS-ROW, WS-S) = 1
                     MOVE 1 TO WS-DIRTY
                 END-IF
             END-PERFORM
         END-PERFORM
*>       The water of the cell across 6, along 6, in the opaque mesh of section 1: the highest vertex on its edge at the ice (across 6 to 6.002: the top's corners
*>       and the side's toward the ice) and on its edge away from the ice (across 7).
         MOVE 0 TO WS-WEST WS-EAST
         MOVE WR-OP-COUNT(WS-ROW, 1) TO WS-QN
         IF WS-QN > 0
             SET ADDRESS OF B-VERTICES TO WR-OP-ADDR(WS-ROW, 1)
         END-IF
         PERFORM VARYING WS-V FROM 1 BY 1 UNTIL WS-V > WS-QN
             PERFORM MAP-VERTEX
             IF WS-ALONG > 5.99 AND WS-ALONG < 7.01
                 IF WS-ACROSS > 5.99 AND WS-ACROSS < 6.01
                     COMPUTE WS-WEST = FUNCTION MAX(WS-WEST, B-XYZ(WS-V, 2) - 5)
                 END-IF
                 IF WS-ACROSS > 6.99 AND WS-ACROSS < 7.01
                     COMPUTE WS-EAST = FUNCTION MAX(WS-EAST, B-XYZ(WS-V, 2) - 5)
                 END-IF
             END-IF
         END-PERFORM
         MOVE 8 TO WS-AMOUNT
         IF WS-LEVEL > 0 AND WS-LEVEL < 8
             COMPUTE WS-AMOUNT = 8 - WS-LEVEL
         END-IF
         MOVE WS-LEVEL TO WS-D
         MOVE "N" TO TL-MODE
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0091 Given ice " WS-NAME(WS-SIDE) " of water of level " WS-D " When the section is meshed Then the water's edge at the ice "
             & "is at its own height amount / 9 (thousandths)" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE TL-EXPECTED-N ROUNDED = WS-AMOUNT * 1000 / 9
         COMPUTE TL-OBSERVED-N ROUNDED = WS-WEST * 1000
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0091 Given ice " WS-NAME(WS-SIDE) " of water of level " WS-D " When the section is meshed Then the water's edge away from "
             & "the ice is at the same height (the surface is flat; the top is 0.001 lower)" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE TL-EXPECTED-N ROUNDED = WS-AMOUNT * 1000 / 9 - 1
         COMPUTE TL-OBSERVED-N ROUNDED = WS-EAST * 1000
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>       The ice, the translucent mesh: 30 faces, and no vertex off the planes y 5 and y 6.
         MOVE WR-TR-COUNT(WS-ROW, 1) TO WS-QN
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0091 Given ice " WS-NAME(WS-SIDE) " of water of level " WS-D " When the section is meshed Then the seven ice cubes draw "
             & "their 30 outside faces (180 vertices)" DELIMITED BY SIZE INTO TL-CASE
         MOVE 180 TO TL-EXPECTED-N
         MOVE WS-QN TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE 0 TO WS-OFF
         IF WS-QN > 0
             SET ADDRESS OF B-VERTICES TO WR-TR-ADDR(WS-ROW, 1)
         END-IF
         PERFORM VARYING WS-V FROM 1 BY 1 UNTIL WS-V > WS-QN
             IF B-XYZ(WS-V, 2) NOT = 5 AND B-XYZ(WS-V, 2) NOT = 6
                 ADD 1 TO WS-OFF
             END-IF
             PERFORM MAP-VERTEX
             IF WS-ACROSS NOT = 5 AND WS-ACROSS NOT = 6
                 ADD 1 TO WS-OFF
             END-IF
         END-PERFORM
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0091 Given ice " WS-NAME(WS-SIDE) " of water of level " WS-D " When the section is meshed Then every ice vertex is a "
             & "corner of its cube (none off across 5 and 6, y 5 and 6)" DELIMITED BY SIZE INTO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-OFF TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
     END-PERFORM
     MOVE 0 TO CT-OPEN
     STOP RUN.

*> The cell across WS-A (5 the ice, 6 and 7 the water), along WS-Z, of the side WS-SIDE.
 PLACE-CELL.
     MOVE WS-A TO WS-AX
     IF WS-SIDE = 2 OR WS-SIDE = 4
         COMPUTE WS-AX = 12 - WS-A
     END-IF
     MOVE WS-STATE TO WS-CELL
     IF WS-A = 5
         MOVE WS-ICE TO WS-CELL
     END-IF
     IF WS-SIDE < 3
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-AX WS-WY WS-Z WS-CELL
     ELSE
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-Z WS-WY WS-AX WS-CELL
     END-IF.

*> The vertex WS-V in the coordinates across and along of the side WS-SIDE.
 MAP-VERTEX.
     IF WS-SIDE < 3
         MOVE B-XYZ(WS-V, 1) TO WS-ACROSS
         MOVE B-XYZ(WS-V, 3) TO WS-ALONG
     ELSE
         MOVE B-XYZ(WS-V, 3) TO WS-ACROSS
         MOVE B-XYZ(WS-V, 1) TO WS-ALONG
     END-IF
     IF WS-SIDE = 2 OR WS-SIDE = 4
         COMPUTE WS-ACROSS = 13 - WS-ACROSS
     END-IF.
 END PROGRAM ACC-CC0091-ICE-WATER.
