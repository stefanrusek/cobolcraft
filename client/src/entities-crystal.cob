*> The end crystal in the render path (CC-0195, CC-0196; docs/protocol/34-entity-models-7 sections 7.2, 7.3 and 11.6).
*>   ENTITY-CRYSTAL-SEQUENCE  the render pose of EndCrystalRenderer as the operations ENTITY-MODEL-EMIT applies (entities-models.cob)
*>   ENTITY-CRYSTAL-SET       the show-bottom flag of Set Entity Data entry 9 (EN-SB)

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-CRYSTAL-SEQUENCE.
*> USING CLIENT-STATE, replica row of an end crystal, ops out (64 FLOAT-LONG: the count, then four numbers per operation, code and three values; the last listed acts first on a
*> vertex): 34-7 7.3: scale (2, 2, 2) (code 2), translate (0, -0.5, 0) (code 1). The renderer does not use the living-entity sequence: no entity yaw, no flip, no 1.501 translate;
*> the translate acts inside the scaled frame, so the model moves down by 1 block and model +y is world +y (11.6).
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-OPS.
    05 L-OP                FLOAT-LONG OCCURS 64 TIMES.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-OPS.
     MOVE 2 TO L-OP(1)
     MOVE 2 TO L-OP(2) L-OP(3) L-OP(4) L-OP(5)
     MOVE 1 TO L-OP(6)
     MOVE 0 TO L-OP(7) L-OP(9)
     MOVE -0.5 TO L-OP(8)
     GOBACK.
 END PROGRAM ENTITY-CRYSTAL-SEQUENCE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-CRYSTAL-SET.
*> USING CLIENT-STATE, replica row, entry index, serializer, value: Set Entity Data entry 9 (DATA_SHOW_BOTTOM, BOOLEAN 8; docs/protocol/21 Appendix A) of an end crystal is its
*> show-bottom flag EN-SB (34-7 7.2: the base is visible while it is true). Other entries and other entity types leave the row.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-INDEX                BINARY-LONG.
 01 L-SERIAL               BINARY-LONG.
 01 L-INT                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-INDEX L-SERIAL L-INT.
     IF EN-KEY(L-ROW) = "end_crystal" AND L-INDEX = 9 AND L-SERIAL = 8
         MOVE L-INT TO EN-SB(L-ROW)
     END-IF
     GOBACK.
 END PROGRAM ENTITY-CRYSTAL-SET.
