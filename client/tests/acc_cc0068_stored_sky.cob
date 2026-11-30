*> Acceptance test of CC-0068 FR-004 (the client meshes and answers with the sky light the packets stored; docs/protocol/32 section 8.2: the light of a chunk
*> comes from the packet, the client assumes none): a chunk row of a dimension with sky light whose light arrays are all 0, as a packet without sky arrays
*> leaves them. The block mesher of both lighting modes, the fluid mesher (MF-AT) and WORLD-CELL (what entities read) give the stored level: 0 where 0 is
*> stored, also above the highest block of a column, and a stored level as it is.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0068-STORED-SKY.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CELLS.
 COPY TESTLIB.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO2               BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-KIND                BINARY-LONG VALUE 0.
 01 WS-LX                  BINARY-LONG VALUE 1.
 01 WS-LY                  BINARY-LONG VALUE 10.
 01 WS-LZ                  BINARY-LONG VALUE 1.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-LEVEL-E             PIC 99.
 01 WS-ROW2                BINARY-LONG.
 01 WS-ROW3                BINARY-LONG.
 01 WS-MINUS1              BINARY-LONG VALUE -1.
 01 WS-S                   BINARY-LONG.
 01 WS-FLAGS               PIC X(12).
 01 WS-D1                  PIC 9.
 01 WS-ONE-CX              BINARY-LONG VALUE 1.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-LIGHT               BINARY-LONG.
 01 WS-FOUR                BINARY-LONG VALUE 4.
 01 WS-HEIGHT              BINARY-LONG VALUE 256.
 01 WS-STONE               BINARY-LONG VALUE 2.
 01 WS-WATER               BINARY-LONG VALUE 310.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-NUM                 PIC +999.
 01 WS-DARK                PIC X(1024).
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE 0 TO CL-LIGHT-MODE
     CALL "PACK-STACK-INIT" USING CLIENT-STATE
     CALL "ATLAS-BUILD" USING CLIENT-STATE
     CALL "MODELS-BAKE" USING CLIENT-STATE
     MOVE 256 TO PL-HEIGHT
     MOVE 1000 TO SK-U
     MOVE 1 TO PL-HAS-SKY
     CALL "WORLD-ROW-NEW" USING CLIENT-STATE WS-ZERO WS-ZERO2 WS-ROW
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
*>   Stone (greystone, state 02) columns y 0 to 9 at (1, 1) and (5, 5); a one-cell cave at (5, 4, 5). Water (state 310) y 4 to 9 over stone at (9, 9).
     PERFORM VARYING WS-LY FROM 0 BY 1 UNTIL WS-LY > 9
         COMPUTE CE-STATE(WS-LY * 256 + 1 * 16 + 1 + 1) = 2
         COMPUTE CE-STATE(WS-LY * 256 + 5 * 16 + 5 + 1) = 2
     END-PERFORM
     MOVE 0 TO CE-STATE(4 * 256 + 5 * 16 + 5 + 1)
     MOVE 0 TO ST-OPAQUE(WS-WATER + 1)
     PERFORM VARYING WS-LY FROM 0 BY 1 UNTIL WS-LY > 3
         COMPUTE CE-STATE(WS-LY * 256 + 9 * 16 + 9 + 1) = 2
     END-PERFORM
     PERFORM VARYING WS-LY FROM 4 BY 1 UNTIL WS-LY > 9
         COMPUTE CE-STATE(WS-LY * 256 + 9 * 16 + 9 + 1) = 310
     END-PERFORM
     MOVE 10 TO WS-LY
     MOVE 1 TO WR-DIRTY(WS-ROW, 1)
     CALL "MESH-DIRTY" USING CLIENT-STATE WS-ONE

     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0068 FR-004 Given a stone column under open sky in a chunk whose stored sky light is 0 When it is meshed "
         & "Then the top face and the face into a covered cave cell are both at the 0.10 floor" TO TL-CASE
     MOVE "0.10 0.10" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     CALL "TEST-FACE" USING CLIENT-STATE WS-ROW "01.5 10.0 01.5 0" TL-OBSERVED
     CALL "TEST-FACE" USING CLIENT-STATE WS-ROW "05.5 04.0 05.5 0" TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TEST-LIGHT" USING CLIENT-STATE WS-ROW "0 01 10 01 07"
     MOVE 1 TO WR-DIRTY(WS-ROW, 1)
     CALL "MESH-DIRTY" USING CLIENT-STATE WS-ONE
     MOVE "acceptance CC-0068 FR-004 Given sky light 7 stored above one column and 0 above another When meshed "
         & "Then the first top face has 7 / 15 and the second stays at the 0.10 floor" TO TL-CASE
     MOVE "0.47 0.10" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     CALL "TEST-FACE" USING CLIENT-STATE WS-ROW "01.5 10.0 01.5 0" TL-OBSERVED
     CALL "TEST-FACE" USING CLIENT-STATE WS-ROW "05.5 10.0 05.5 0" TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The vanilla mode (corner light, mesher-smooth.cob): a stored 0 under open sky draws as the same face of a dimension without sky light does.
     MOVE LOW-VALUES TO CE-SKYS
     MOVE 1 TO CL-LIGHT-MODE
     MOVE 0 TO PL-HAS-SKY
     MOVE 1 TO WR-DIRTY(WS-ROW, 1)
     CALL "MESH-DIRTY" USING CLIENT-STATE WS-ONE
     MOVE SPACES TO WS-DARK
     CALL "TEST-FACE" USING CLIENT-STATE WS-ROW "01.5 10.0 01.5 0" WS-DARK
     MOVE 1 TO PL-HAS-SKY
     MOVE 1 TO WR-DIRTY(WS-ROW, 1)
     CALL "MESH-DIRTY" USING CLIENT-STATE WS-ONE
     MOVE "acceptance CC-0068 FR-004 Given the vanilla lighting mode and stored sky light 0 When the top face under open sky is meshed "
         & "Then it is as bright as the same face in a dimension without sky light" TO TL-CASE
     MOVE WS-DARK TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     CALL "TEST-FACE" USING CLIENT-STATE WS-ROW "01.5 10.0 01.5 0" TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO CL-LIGHT-MODE

*>   The fluid mesher reads its cells through MF-AT: the water's top cell and the cell above the water.
     MOVE 9 TO WS-BX WS-BZ
     MOVE 9 TO WS-BY
     CALL "MF-AT" USING CLIENT-STATE WS-ROW WS-HEIGHT WS-BX WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE WS-SKY TO WS-LEVEL-E
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-LEVEL-E TO TL-OBSERVED
     MOVE 12 TO WS-BY
     CALL "MF-AT" USING CLIENT-STATE WS-ROW WS-HEIGHT WS-BX WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE WS-SKY TO WS-LEVEL-E
     STRING FUNCTION TRIM(TL-OBSERVED) " " WS-LEVEL-E DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "acceptance CC-0068 FR-004 Given water in a column and stored sky light 0 When the fluid mesher reads the top water cell "
         & "and the cell above the water Then their sky light is 0 and 0" TO TL-CASE
     MOVE "00 00" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Entities and the rest read WORLD-CELL.
     MOVE 1 TO WS-BX
     MOVE 12 TO WS-BY
     MOVE 1 TO WS-BZ
     CALL "WORLD-CELL" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE WS-SKY TO WS-LEVEL-E
     MOVE "acceptance CC-0068 FR-004 Given a cell above the highest block with stored sky light 0 When WORLD-CELL is asked "
         & "Then its sky light is 0" TO TL-CASE
     MOVE "00" TO TL-EXPECTED
     MOVE WS-LEVEL-E TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-LIGHT" USING CLIENT-STATE WS-ROW "0 01 12 01 07"
     CALL "WORLD-CELL" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE WS-SKY TO WS-LEVEL-E
     MOVE "acceptance CC-0068 FR-004 Given sky light 7 stored in that cell When WORLD-CELL is asked Then it is 7" TO TL-CASE
     MOVE "07" TO TL-EXPECTED
     MOVE WS-LEVEL-E TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-CC0068-STORED-SKY.


 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-PUT.
*> USING the chunk cells, spec "xx yy zz ss": sets the cell's state, its sky light to 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-CELL                BINARY-LONG.
 01 WS-CHUNK               USAGE POINTER.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-KIND                BINARY-LONG VALUE 0.
 01 WS-LEVEL               BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY CELLS REPLACING ==BASED== BY == ==.
 01 L-SPEC.
    05 L-X                 PIC 99.
    05 FILLER              PIC X.
    05 L-Y                 PIC 99.
    05 FILLER              PIC X.
    05 L-Z                 PIC 99.
    05 FILLER              PIC X.
    05 L-STATE             PIC 99.
 PROCEDURE DIVISION USING CE-CHUNK L-SPEC.
     COMPUTE WS-CELL = L-Y * 256 + L-Z * 16 + L-X + 1
     MOVE L-STATE TO CE-STATE(WS-CELL)
     SET WS-CHUNK TO ADDRESS OF CE-CHUNK
     MOVE L-Y TO WS-Y
     MOVE L-X TO WS-X
     MOVE L-Z TO WS-Z
     CALL "LIGHT-SET" USING WS-CHUNK WS-KIND WS-Y WS-X WS-Z WS-LEVEL
     GOBACK.
 END PROGRAM TEST-PUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT.
*> USING CLIENT-STATE, row, spec "k xx yy zz ll": sets the light (k 0 sky, 1 block) of the cell
*> (x, y, z, offsets from the dimension's bottom, in the chunk's first 16 columns) to ll.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-K                   BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-L                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-SPEC                 PIC X(13).
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-SPEC.
     MOVE FUNCTION NUMVAL(L-SPEC(1:1)) TO WS-K
     MOVE FUNCTION NUMVAL(L-SPEC(3:2)) TO WS-X
     MOVE FUNCTION NUMVAL(L-SPEC(6:2)) TO WS-Y
     MOVE FUNCTION NUMVAL(L-SPEC(9:2)) TO WS-Z
     MOVE FUNCTION NUMVAL(L-SPEC(12:2)) TO WS-L
     CALL "LIGHT-SET" USING WR-ADDR(L-ROW) WS-K WS-Y WS-X WS-Z WS-L
     GOBACK.
 END PROGRAM TEST-LIGHT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-FACE.
*> USING CLIENT-STATE, row, spec "xx.x yy.y zz.z t" (centre, translucent flag), text (appended): the
*> brightness of the face with that centre in section 1's opaque (0) or translucent (1) mesh, or
*> "none".
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   FLOAT-SHORT.
 01 WS-Y                   FLOAT-SHORT.
 01 WS-Z                   FLOAT-SHORT.
 01 WS-FOUND               BINARY-LONG.
 01 WS-B                   FLOAT-SHORT.
 01 WS-U                   FLOAT-SHORT.
 01 WS-V                   FLOAT-SHORT.
 01 WS-SKY                 FLOAT-SHORT.
 01 WS-R                   FLOAT-SHORT.
 01 WS-G                   FLOAT-SHORT.
 01 WS-BLUE                FLOAT-SHORT.
 01 WS-E                   PIC 9.99.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-SPEC.
    05 L-X                 PIC X(4).
    05 FILLER              PIC X.
    05 L-Y                 PIC X(4).
    05 FILLER              PIC X.
    05 L-Z                 PIC X(4).
    05 FILLER              PIC X.
    05 L-TRANSLUCENT       PIC 9.
 01 L-TEXT                 PIC X(1024).
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-SPEC L-TEXT.
     COMPUTE WS-X = FUNCTION NUMVAL(L-X)
     COMPUTE WS-Y = FUNCTION NUMVAL(L-Y)
     COMPUTE WS-Z = FUNCTION NUMVAL(L-Z)
     IF L-TRANSLUCENT = 0
         CALL "TEST-MESH-VERTEX" USING WR-OP-ADDR(L-ROW, 1) WR-OP-COUNT(L-ROW, 1) WS-X WS-Y WS-Z
             WS-FOUND WS-B WS-U WS-V WS-SKY WS-R WS-G WS-BLUE
     ELSE
         CALL "TEST-MESH-VERTEX" USING WR-TR-ADDR(L-ROW, 1) WR-TR-COUNT(L-ROW, 1) WS-X WS-Y WS-Z
             WS-FOUND WS-B WS-U WS-V WS-SKY WS-R WS-G WS-BLUE
     END-IF
*>   The drawn brightness: the shader's max(brightness, sky x daylight) at this state's daylight.
     CALL "TEST-DRAWN" USING CLIENT-STATE WS-B WS-SKY
     COMPUTE WS-E ROUNDED = WS-B
     IF WS-FOUND = 1
         STRING FUNCTION TRIM(L-TEXT) " " WS-E DELIMITED BY SIZE INTO L-TEXT
     ELSE
         STRING FUNCTION TRIM(L-TEXT) " none" DELIMITED BY SIZE INTO L-TEXT
     END-IF
     MOVE FUNCTION TRIM(L-TEXT) TO L-TEXT
     GOBACK.
 END PROGRAM TEST-FACE.
 COPY CLTEST.
