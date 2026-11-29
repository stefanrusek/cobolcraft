*> The bridge between the chunk cache (CELLS.cpy, CORESTATE.cpy CK-*) and the light engine of docs/protocol/32-light-engine.md (core/src/light-32*.cob; CC-0068): an engine column is
*> the cache row of a chunk and the working layer of a light section is that section of the row's 2048-byte light arrays, so the engine reads the chunk's cells and writes its levels in
*> place. L32-LIGHT-ROW gives a cached chunk its column and its light (8.3), L32-BLOCK-CHANGED feeds a block change (8.1), L32-STORE-LIGHT writes the levels of the sections the engine
*> stores no layer for (6.7), L32-BORDER-OFFER lets the lit chunks beside a new column offer their light across the border.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-ROW-ADDR.
*> USING row (BINARY-LONG) of a cached chunk, address (out, POINTER): where the row's chunk bytes are (CK-ADDR).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-ADDR                 USAGE POINTER.
 PROCEDURE DIVISION USING L-ROW L-ADDR.
     SET L-ADDR TO CK-ADDR(L-ROW)
     GOBACK.
 END PROGRAM L32-ROW-ADDR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-STORE-COLUMN.
*> USING row (BINARY-LONG) of a cached chunk that has an engine column and whose engine run is finished, all (BINARY-LONG): the light sections the engine stores no layer for get, in the
*> row's light arrays, the level a read gives (6.7): all 15 for sky light when the section is not below the column's top, else the bottom Y row of the next stored section repeated 16 times;
*> all 0 for block light and for a dimension without a sky engine. The stored sections need nothing: the row's arrays are the engine's working layers. With all = 1 every section without a
*> layer is written (a new column). With all = 0 only what the runs since the last call changed (EN-SP-S): a block light section that lost its layer; a sky light section without a
*> layer when it, the stored section its levels come from, or a section between the two changed (a section above all stored ones: when any section above it changed). The notes of the
*> column's sections are cleared.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CELLS.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 01 WS-COL                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-SID                 BINARY-LONG.
 01 WS-SY                  BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-SRC                 BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-ROWY                BINARY-LONG.
 01 WS-OFF                 BINARY-LONG.
 01 WS-FROM                BINARY-LONG.
 01 WS-PEND                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-ALL                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-ALL.
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(L-ROW)
     MOVE L-ROW TO WS-COL
     MOVE L-ALL TO WS-PEND
     PERFORM VARYING WS-I FROM 25 BY -1 UNTIL WS-I < 0
         COMPUTE WS-SID = (WS-COL - 1) * 26 + WS-I + 1
         IF WS-I < EL-NL
             COMPUTE WS-SY = EL-LOWL + WS-I
             COMPUTE WS-AT = WS-I * 2048 + 1
             IF LY-WP(1, WS-SID) = 0 AND (L-ALL = 1 OR EL-SP-S(1, WS-SID) = 1)
                 MOVE LOW-VALUES TO CE-BLOCK-LIGHTS(WS-AT:2048)
             END-IF
             IF EL-SP-S(2, WS-SID) = 1
                 MOVE 1 TO WS-PEND
             END-IF
             IF LY-WP(2, WS-SID) = 0 AND WS-PEND = 1
                 MOVE LOW-VALUES TO CE-SKYS(WS-AT:2048)
                 IF EL-SKY-ON = 1
                     MOVE 0 TO WS-FOUND
                     IF LY-TOPSET(2, WS-COL) = 1
                         COMPUTE WS-S = WS-SY + 1
                         PERFORM UNTIL WS-S >= LY-TOP(2, WS-COL) OR WS-FOUND = 1
                             COMPUTE WS-SRC = (WS-COL - 1) * 26 + WS-S - EL-LOWL + 1
                             IF LY-WP(2, WS-SRC) = 1
                                 MOVE 1 TO WS-FOUND
                             ELSE
                                 ADD 1 TO WS-S
                             END-IF
                         END-PERFORM
                     END-IF
                     IF WS-FOUND = 1
                         COMPUTE WS-FROM = (WS-S - EL-LOWL) * 2048 + 1
                         PERFORM VARYING WS-ROWY FROM 0 BY 1 UNTIL WS-ROWY > 15
                             COMPUTE WS-OFF = WS-AT + WS-ROWY * 128
                             MOVE CE-SKYS(WS-FROM:128) TO CE-SKYS(WS-OFF:128)
                         END-PERFORM
                     ELSE
                         MOVE ALL X"FF" TO CE-SKYS(WS-AT:2048)
                     END-IF
                 END-IF
             END-IF
             IF LY-WP(2, WS-SID) = 1 AND L-ALL = 0
                 MOVE EL-SP-S(2, WS-SID) TO WS-PEND
             END-IF
         END-IF
         MOVE 0 TO EL-SP-S(1, WS-SID) EL-SP-S(2, WS-SID)
     END-PERFORM
     GOBACK.
 END PROGRAM L32-STORE-COLUMN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-STORE-LIGHT.
*> USING row (BINARY-LONG) of a cached chunk that has an engine column and whose engine run is finished: every light section the engine stores no layer for gets its levels in the row's
*> light arrays (L32-STORE-COLUMN, all).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "L32-STORE-COLUMN" USING L-ROW WS-ONE
     GOBACK.
 END PROGRAM L32-STORE-LIGHT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-STORE-TOUCHED.
*> No parameters, after a run of the engine: each column that holds a section the runs changed (EN-SP-COL, noted by L32-STORAGE-FINISH) gets the levels of its changed sections
*> without a layer (L32-STORE-COLUMN, not all) when the engine holds it in the dimension it serves; a column of another dimension stays noted until its dimension is served; the notes
*> of a column the engine no longer holds are dropped. The work follows the sections changed, not the chunks loaded.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 01 WS-I                   BINARY-LONG.
 01 WS-COL                 BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-SID                 BINARY-LONG.
 01 WS-KEPT                BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 PROCEDURE DIVISION.
     MOVE 0 TO WS-KEPT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EL-SP-N
         MOVE EL-SP-COL(WS-I) TO WS-COL
         EVALUATE TRUE
             WHEN EL-OWN-U(WS-COL) = 1 AND EL-OWN-D(WS-COL) = EL-DIM
                 MOVE 0 TO EL-SP-C(WS-COL)
                 CALL "L32-STORE-COLUMN" USING WS-COL WS-ZERO
             WHEN EL-OWN-U(WS-COL) = 1
                 ADD 1 TO WS-KEPT
                 MOVE WS-COL TO EL-SP-COL(WS-KEPT)
             WHEN OTHER
                 MOVE 0 TO EL-SP-C(WS-COL)
                 PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 26
                     COMPUTE WS-SID = (WS-COL - 1) * 26 + WS-S
                     MOVE 0 TO EL-SP-S(1, WS-SID) EL-SP-S(2, WS-SID)
                 END-PERFORM
         END-EVALUATE
     END-PERFORM
     MOVE WS-KEPT TO EL-SP-N
     GOBACK.
 END PROGRAM L32-STORE-TOUCHED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-BORDER-OFFER.
*> USING row (BINARY-LONG) of a cached chunk whose column is new and past initializeLight (8.3): each of the four chunks beside it that is lit (light correct) was lit while this
*> chunk read as unloaded (bedrock, 2.2), so its light stopped at the border. For every cell of the neighbour's face toward this chunk that holds a level above 1, in both layers, an
*> increase toward this chunk is queued (increaseOnlyOneDirection, the entry with which a cell offers its light again in 5.1 propagateDecrease step 3); the next run spreads it.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 01 WS-SIDES.
    05 FILLER              PIC X(16) VALUE "+0-1+3+0+1+2-1+0".
    05 FILLER              PIC X(16) VALUE "+5+1+0+4".
 01 WS-SIDE-T REDEFINES WS-SIDES.
    05 WS-SIDE             OCCURS 4 TIMES.
       10 WS-SDX           PIC S9 SIGN LEADING SEPARATE.
       10 WS-SDZ           PIC S9 SIGN LEADING SEPARATE.
       10 WS-SDIR          PIC S9 SIGN LEADING SEPARATE.
 01 WS-S                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-NK                  BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-LY                  BINARY-LONG.
 01 WS-LX                  BINARY-LONG.
 01 WS-LZ                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-COL                 BINARY-LONG.
 01 WS-SID                 BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-ODD                 BINARY-LONG.
 01 WS-HIGH                BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-DIR                 BINARY-LONG.
 01 WS-ENTRY               BINARY-LONG.
 01 WS-KIND                BINARY-LONG VALUE 5.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE 1 TO WS-NK
     IF EL-SKY-ON = 1
         MOVE 2 TO WS-NK
     END-IF
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 4
         COMPUTE WS-CX = CK-X(L-ROW) + WS-SDX(WS-S)
         COMPUTE WS-CZ = CK-Z(L-ROW) + WS-SDZ(WS-S)
         MOVE WS-SDIR(WS-S) TO WS-DIR
         CALL "L32-COLUMN" USING WS-CX WS-CZ WS-COL
         IF WS-COL > 0
             IF EL-LIGHT-CORRECT(WS-COL) = 1
                 PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > WS-NK
                     PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I >= EL-NL
                         COMPUTE WS-SID = (WS-COL - 1) * 26 + WS-I + 1
                         IF LY-WP(WS-K, WS-SID) = 1
                             SET ADDRESS OF LW-LAYER TO LY-WA(WS-K, WS-SID)
                             PERFORM VARYING WS-LY FROM 0 BY 1 UNTIL WS-LY > 15
                                 PERFORM VARYING WS-T FROM 0 BY 1 UNTIL WS-T > 15
                                     EVALUATE WS-DIR
                                         WHEN 2
                                             MOVE WS-T TO WS-LX
                                             MOVE 0 TO WS-LZ
                                         WHEN 3
                                             MOVE WS-T TO WS-LX
                                             MOVE 15 TO WS-LZ
                                         WHEN 4
                                             MOVE 0 TO WS-LX
                                             MOVE WS-T TO WS-LZ
                                         WHEN OTHER
                                             MOVE 15 TO WS-LX
                                             MOVE WS-T TO WS-LZ
                                     END-EVALUATE
                                     COMPUTE WS-INDEX = WS-LY * 256 + WS-LZ * 16 + WS-LX
                                     DIVIDE WS-INDEX BY 2 GIVING WS-BYTE REMAINDER WS-ODD
                                     DIVIDE LW-B(WS-BYTE + 1) BY 16 GIVING WS-HIGH REMAINDER WS-LEVEL
                                     IF WS-ODD = 1
                                         MOVE WS-HIGH TO WS-LEVEL
                                     END-IF
                                     IF WS-LEVEL > 1
                                         COMPUTE WS-X = WS-CX * 16 + WS-LX
                                         COMPUTE WS-Y = (EL-LOWL + WS-I) * 16 + WS-LY
                                         COMPUTE WS-Z = WS-CZ * 16 + WS-LZ
                                         CALL "L32-ENTRY" USING WS-KIND WS-LEVEL WS-ZERO WS-DIR WS-ENTRY
                                         CALL "L32-PUSH-INC" USING WS-K WS-X WS-Y WS-Z WS-ENTRY
                                     END-IF
                                 END-PERFORM
                             END-PERFORM
                         END-IF
                     END-PERFORM
                 END-PERFORM
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM L32-BORDER-OFFER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-DIM-SWITCH.
*> USING dimension row: the started engine serves that dimension from now on. The columns of every dimension stay (a column is a cache row and names its dimension, EN-OWN-D); what
*> belongs to one dimension at a time is the geometry (L32-SET-DIMENSION), whether there is a sky engine, and the lowest light section of each storage (6.8), which is kept
*> per dimension row in WN-D. Nothing happens when the engine already serves the dimension; otherwise the work queued for the dimension served so far is run first (L32-RUN-BOTH).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY DIMENSIONS.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 COPY L32WIN.
 01 WS-NS                  BINARY-LONG.
 01 WS-MIN                 BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM.
     IF EL-DIM NOT = L-DIM
         CALL "L32-RUN-BOTH" USING WS-A
         PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 2
             MOVE LY-LOWEST(WS-K) TO WN-D-LOWEST(EL-DIM, WS-K)
             MOVE LY-VLOWEST(WS-K) TO WN-D-VLOWEST(EL-DIM, WS-K)
             MOVE WN-D-LOWEST(L-DIM, WS-K) TO LY-LOWEST(WS-K)
             MOVE WN-D-VLOWEST(L-DIM, WS-K) TO LY-VLOWEST(WS-K)
         END-PERFORM
         MOVE DM-SKYLIGHT(L-DIM) TO EL-SKY-ON
         COMPUTE WS-NS = DM-HEIGHT(L-DIM) / 16
         COMPUTE WS-MIN = DM-MIN-Y(L-DIM) / 16
         CALL "L32-SET-DIMENSION" USING WS-NS WS-MIN
         MOVE L-DIM TO EL-DIM
     END-IF
     GOBACK.
 END PROGRAM L32-DIM-SWITCH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-LIGHT-ROW.
*> USING row (BINARY-LONG) of a cached chunk: lights the chunk. The engine is started when it is not or when the content set changed (L32-DIM-RESET, L32-LOAD-REGISTRY; every column is
*> dropped and every lit row is made dark and unlit, CK-LIT 0, so that it is lit again on its next use) and serves the chunk's dimension (L32-DIM-SWITCH; the columns of the other dimensions stay), the chunk gets its engine column (L32-CLAIM-CHUNK: the column is the cache row
*> and stays until the row is released) and, when the column is new, it is made available to the engine (L32-AVAIL-CHUNK) and gets its light
*> (L32-INIT-LIGHT, the light of the lit chunks beside it L32-BORDER-OFFER, L32-LIGHT-STAGE, 8.3) with the queued work run; the levels are then in the row's light arrays (L32-STORE-LIGHT for the sections of a new column without a layer, L32-STORE-TOUCHED for the sections the run changed elsewhere) and the chunk is lit (CK-LIT 1).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CBLOCKS.
 COPY CELLS.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 COPY L32WIN.
 01 WS-DIM                 BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-NS                  BINARY-LONG.
 01 WS-MIN                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-NEW                 BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-NONE                BINARY-LONG VALUE 2147483647.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE CK-DIM(L-ROW) TO WS-DIM
     IF WN-VALID = 0 OR WN-EPOCH NOT = CB-EPOCH
         MOVE DM-SKYLIGHT(WS-DIM) TO WS-SKY
         COMPUTE WS-NS = DM-HEIGHT(WS-DIM) / 16
         COMPUTE WS-MIN = DM-MIN-Y(WS-DIM) / 16
         CALL "L32-DIM-RESET" USING WS-SKY WS-NS WS-MIN
         CALL "L32-LOAD-REGISTRY"
         MOVE WS-DIM TO EL-DIM
         PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 5
             MOVE 0 TO WN-D-LOWEST(WS-D, 1) WN-D-VLOWEST(WS-D, 1) WN-D-VLOWEST(WS-D, 2)
             MOVE WS-NONE TO WN-D-LOWEST(WS-D, 2)
         END-PERFORM
*>       no column is left: every row that was lit is dark and unlit again, and gets its light on its next use (WORLD-CHUNK)
         PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > CK-COUNT
             IF CK-USED(WS-D) = 1 AND CK-LIT(WS-D) = 1
                 SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-D)
                 MOVE LOW-VALUES TO CE-SKYS CE-BLOCK-LIGHTS
                 MOVE 0 TO CK-LIT(WS-D)
             END-IF
         END-PERFORM
         MOVE LOW-VALUES TO EL-SP-AREA
         MOVE 1 TO WN-VALID
         MOVE CB-EPOCH TO WN-EPOCH
     END-IF
     CALL "L32-DIM-SWITCH" USING WS-DIM
     MOVE CK-X(L-ROW) TO WS-CX
     MOVE CK-Z(L-ROW) TO WS-CZ
     CALL "L32-CLAIM-CHUNK" USING WS-CX WS-CZ WS-NEW
     IF WS-NEW = 1
         CALL "L32-AVAIL-CHUNK" USING WS-CX WS-CZ WS-ONE
         CALL "L32-INIT-LIGHT" USING WS-CX WS-CZ WS-ZERO
         CALL "L32-SERVER-RUN" USING WS-A WS-B
         CALL "L32-BORDER-OFFER" USING L-ROW
         CALL "L32-LIGHT-STAGE" USING WS-CX WS-CZ WS-ZERO
         CALL "L32-SERVER-RUN" USING WS-A WS-B
     END-IF
     IF WS-NEW = 1
         CALL "L32-STORE-LIGHT" USING L-ROW
     END-IF
     CALL "L32-STORE-TOUCHED"
     MOVE 1 TO CK-LIT(L-ROW)
     GOBACK.
 END PROGRAM L32-LIGHT-ROW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-BLOCK-NOTED.
*> USING row (BINARY-LONG) of the chunk in which a block changed, world x, cell y (world y minus the dimension's lowest Y), world z, the registry state the cell held before, and
*> noted (out): when the chunk has an engine column, the engine serves its dimension (L32-DIM-SWITCH) and the change goes through L32-SET-BLOCK (8.1) as a change from the old state
*> to the one the cell holds now: the section status and the sky sources follow and the checks are queued (noted 1); nothing is run. A chunk without a column (not lit by the
*> engine) is left alone (noted 0).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CELLS.
 COPY CBLOCKS.
 COPY DIMENSIONS.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 COPY L32WIN.
 01 WS-COL                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-LX                  BINARY-LONG.
 01 WS-LZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-WORLD-Y             BINARY-LONG.
 01 WS-MODE                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-X-R REDEFINES L-X.
    05 L-XB                BINARY-CHAR UNSIGNED.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-Z-R REDEFINES L-Z.
    05 L-ZB                BINARY-CHAR UNSIGNED.
 01 L-OLD                  BINARY-LONG.
 01 L-NOTED                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-OLD L-NOTED.
     MOVE 0 TO WS-COL L-NOTED
     IF WN-VALID = 1 AND WN-EPOCH NOT = CB-EPOCH
*>       the content set changed: the engine starts again and lights this chunk from its blocks, the changed cell among them (L32-LIGHT-ROW)
         CALL "L32-LIGHT-ROW" USING L-ROW
         GOBACK
     END-IF
     IF WN-VALID = 1
         IF EL-OWN-U(L-ROW) = 1 AND EL-OWN-D(L-ROW) = CK-DIM(L-ROW)
             MOVE CK-DIM(L-ROW) TO WS-DIM
             CALL "L32-DIM-SWITCH" USING WS-DIM
             CALL "L32-COLUMN" USING CK-X(L-ROW) CK-Z(L-ROW) WS-COL
         END-IF
     END-IF
     IF WS-COL > 0
         MOVE 1 TO L-NOTED
         SET ADDRESS OF CE-CHUNK TO CK-ADDR(L-ROW)
         MOVE EL-TL16(L-XB + 1) TO WS-LX
         MOVE EL-TL16(L-ZB + 1) TO WS-LZ
         COMPUTE WS-CELL = L-Y * 256 + WS-LZ * 16 + WS-LX + 1
         MOVE CE-STATE(WS-CELL) TO WS-STATE
         MOVE L-OLD TO CE-STATE(WS-CELL)
         CALL "L32-ENGINE-STATE" USING WS-STATE WS-ID
         COMPUTE WS-WORLD-Y = L-Y + DM-MIN-Y(CK-DIM(L-ROW))
         CALL "L32-SET-BLOCK" USING WS-MODE L-X WS-WORLD-Y L-Z WS-ID
         MOVE WS-STATE TO CE-STATE(WS-CELL)
     END-IF
     GOBACK.
 END PROGRAM L32-BLOCK-NOTED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-ROW-STORE.
*> USING row (BINARY-LONG) of a cached chunk, after a run of the engine: when the chunk has an engine column, the engine serves its dimension (L32-DIM-SWITCH) and the chunk
*> and the sections the run changed get their levels where they store no layer (L32-STORE-TOUCHED).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 COPY L32WIN.
 01 WS-DIM                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     IF WN-VALID = 1
         IF EL-OWN-U(L-ROW) = 1 AND EL-OWN-D(L-ROW) = CK-DIM(L-ROW)
             MOVE CK-DIM(L-ROW) TO WS-DIM
             CALL "L32-DIM-SWITCH" USING WS-DIM
             CALL "L32-STORE-TOUCHED"
         END-IF
     END-IF
     GOBACK.
 END PROGRAM L32-ROW-STORE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-BLOCK-CHANGED.
*> USING row (BINARY-LONG) of the chunk in which a block changed, world x, cell y (world y minus the dimension's lowest Y), world z and the registry state the cell held before:
*> the change is queued (L32-BLOCK-NOTED) and, when the chunk has an engine column, the queued work runs (L32-RUN-BOTH) and the levels of the sections without a layer follow
*> (L32-STORE-TOUCHED).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-NOTED               BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-OLD                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-OLD.
     CALL "L32-BLOCK-NOTED" USING L-ROW L-X L-Y L-Z L-OLD WS-NOTED
     IF WS-NOTED = 1
         CALL "L32-RUN-BOTH" USING WS-A
         CALL "L32-STORE-TOUCHED"
     END-IF
     GOBACK.
 END PROGRAM L32-BLOCK-CHANGED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-ROW-RELEASED.
*> USING row (BINARY-LONG) of a cached chunk that the cache is about to free (WORLD-CHUNK-RELEASE): when the engine holds a column for the row, the chunk leaves the light
*> (updateChunkStatus, 8.3: retainData false, light disabled, null data queued for every light section, every block section reported empty, so the sections of the chunks
*> around it lose its neighbour counts), the queued work runs, the chunks around it get the levels of the sections that now store no layer (L32-STORE-TOUCHED) and the column is
*> forgotten (L32-DROP-COLUMN), so that no engine pointer stays in the freed bytes. The engine serves the column's dimension for this (L32-DIM-SWITCH). When the engine is not started
*> (WN-VALID 0) the column is only forgotten.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 COPY L32WIN.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-A                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE L-ROW TO WS-ROW
     IF EL-OWN-U(WS-ROW) = 1
         IF WN-VALID = 1
             MOVE EL-OWN-D(WS-ROW) TO WS-DIM
             CALL "L32-DIM-SWITCH" USING WS-DIM
             MOVE EL-OWN-X(WS-ROW) TO WS-CX
             MOVE EL-OWN-Z(WS-ROW) TO WS-CZ
             CALL "L32-RETAIN-BOTH" USING WS-CX WS-CZ WS-ZERO
             CALL "L32-FORGET-CHUNK" USING WS-CX WS-CZ
             CALL "L32-RUN-BOTH" USING WS-A
             CALL "L32-STORE-TOUCHED"
         END-IF
         CALL "L32-DROP-COLUMN" USING WS-ROW
     END-IF
     GOBACK.
 END PROGRAM L32-ROW-RELEASED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-CACHE-RESET.
*> No parameters: the chunk cache is being emptied (WORLD-RESET): the engine forgets every column (L32-DROP-COLUMN) and is started again by the next L32-LIGHT-ROW (WN-VALID 0).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32 REPLACING LEADING ==EN-== BY ==EL-==.
 COPY L32WIN.
 01 WS-ROW                 BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > EL-MAXCOL
         IF EL-OWN-U(WS-ROW) = 1
             CALL "L32-DROP-COLUMN" USING WS-ROW
         END-IF
     END-PERFORM
     MOVE 0 TO WN-VALID
     GOBACK.
 END PROGRAM L32-CACHE-RESET.
