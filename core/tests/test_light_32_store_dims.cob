*> Test of the storage step when one batch of block changes falls in two dimensions (core/src/light-32g.cob L32-STORE-TOUCHED; core/src/light-wire.cob LIGHT-BATCH-*; CC-0068):
*> the engine serves one dimension at a time (L32-DIM-SWITCH runs the queued work of the dimension it leaves), so the sections that run changed are noted while another
*> dimension is served; the notes are kept until their dimension is served again, and the light arrays of both chunks then equal a full write of the sections without a
*> layer (docs/protocol/32-light-engine.md 6.7). Cobolcraft world with the extra dimension: a light at (8, 100, 8) of the Subroutine and a solid block at (8, 150, 8)
*> of the main dimension, both taken away in one batch.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-STORE-DIMS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 COPY CELLS.
 COPY DIMENSIONS.
 01 WS-MAIN                BINARY-LONG VALUE 1.
 01 WS-SUB                 BINARY-LONG VALUE 2.
 01 WS-X                   BINARY-LONG VALUE 8.
 01 WS-Z                   BINARY-LONG VALUE 8.
 01 WS-Y-MAIN              BINARY-LONG VALUE 150.
 01 WS-Y-SUB               BINARY-LONG VALUE 100.
 01 WS-C0                  BINARY-LONG VALUE 0.
 01 WS-C1                  BINARY-LONG VALUE 0.
 01 WS-I                   BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LAMP                BINARY-LONG.
 01 WS-AIR-MAIN            BINARY-LONG.
 01 WS-AIR-SUB             BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-DIFF                BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-LEVEL-R REDEFINES WS-LEVEL.
    05 WS-LEVEL-B          PIC X.
    05 FILLER              PIC X(3).
 01 WS-ROWS.
    05 WS-R                BINARY-LONG OCCURS 2 TIMES.
 01 WS-SNAP-SKY            PIC X(53248).
 01 WS-SNAP-BLOCK          PIC X(53248).
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 1 TO CS-EXTRA-DIMENSIONS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 2
         CALL "WORLD-CHUNK-LOAD" USING WS-D WS-C0 WS-C1 WS-R(WS-D)
         IF CK-LIT(WS-R(WS-D)) = 0
             CALL "L32-LIGHT-ROW" USING WS-R(WS-D)
         END-IF
     END-PERFORM
     MOVE 0 TO WS-LAMP
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CB-STATE-COUNT OR WS-LAMP > 0
         IF CB-S-LIGHT(WS-I) > 0
             COMPUTE WS-LAMP = WS-I - 1
         END-IF
     END-PERFORM
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-R(1))
     COMPUTE WS-CELL = (WS-Y-MAIN - DM-MIN-Y(WS-MAIN)) * 256 + 8 * 16 + 8 + 1
     MOVE CE-STATE(WS-CELL) TO WS-AIR-MAIN
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-R(2))
     COMPUTE WS-CELL = (WS-Y-SUB - DM-MIN-Y(WS-SUB)) * 256 + 8 * 16 + 8 + 1
     MOVE CE-STATE(WS-CELL) TO WS-AIR-SUB

*>   Each change on its own first: the light is in the Subroutine's block light, the block's shadow in the main dimension's sky light.
     CALL "WORLD-SET-BLOCK" USING WS-SUB WS-X WS-Y-SUB WS-Z WS-LAMP
     MOVE CR-GREYSTONE TO WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-MAIN WS-X WS-Y-MAIN WS-Z WS-STATE
     MOVE "N" TO TL-MODE
     MOVE "light 32§5.1 the light placed in the Subroutine gives its cell the block's emission" TO TL-CASE
     MOVE CB-S-LIGHT(WS-LAMP + 1) TO TL-EXPECTED-N
     PERFORM READ-SUB-BLOCK
     MOVE WS-LEVEL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "light 32§5.2 the cell under the solid block of the main dimension has sky light 14" TO TL-CASE
     MOVE 14 TO TL-EXPECTED-N
     PERFORM READ-MAIN-SKY
     MOVE WS-LEVEL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Both taken away in one batch, the Subroutine first: the engine leaves the Subroutine for the main dimension with the Subroutine's change queued.
     CALL "LIGHT-BATCH-BEGIN"
     CALL "WORLD-SET-BLOCK" USING WS-SUB WS-X WS-Y-SUB WS-Z WS-AIR-SUB
     CALL "WORLD-SET-BLOCK" USING WS-MAIN WS-X WS-Y-MAIN WS-Z WS-AIR-MAIN
     CALL "LIGHT-BATCH-END"
     MOVE "light 32§6.7 after the batch the Subroutine cell that held the light has block light 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM READ-SUB-BLOCK
     MOVE WS-LEVEL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "light 32§6.7 after the batch the main dimension cell under the removed block has sky light 15" TO TL-CASE
     MOVE 15 TO TL-EXPECTED-N
     PERFORM READ-MAIN-SKY
     MOVE WS-LEVEL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-DIFF
     PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 2
         CALL "L32-DIM-SWITCH" USING WS-D
         SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-R(WS-D))
         MOVE CE-SKYS TO WS-SNAP-SKY
         MOVE CE-BLOCK-LIGHTS TO WS-SNAP-BLOCK
         CALL "L32-STORE-LIGHT" USING WS-R(WS-D)
         IF CE-SKYS NOT = WS-SNAP-SKY
             ADD 1 TO WS-DIFF
         END-IF
         IF CE-BLOCK-LIGHTS NOT = WS-SNAP-BLOCK
             ADD 1 TO WS-DIFF
         END-IF
     END-PERFORM
     MOVE "light 32§6.7 after the batch the light arrays of both chunks equal a full write of the sections without a layer" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-DIFF TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 READ-SUB-BLOCK.
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-R(2))
     COMPUTE WS-CELL = WS-Y-SUB - DM-MIN-Y(WS-SUB)
     DIVIDE WS-CELL BY 16 GIVING WS-I REMAINDER WS-STATE
     COMPUTE WS-BYTE = (WS-I + 1) * 2048 + WS-STATE * 128 + 8 * 8 + 4 + 1
     MOVE 0 TO WS-LEVEL
     MOVE CE-BLOCK-LIGHTS(WS-BYTE:1) TO WS-LEVEL-B
     COMPUTE WS-LEVEL = FUNCTION MOD(WS-LEVEL, 16).

 READ-MAIN-SKY.
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-R(1))
     COMPUTE WS-CELL = WS-Y-MAIN - 1 - DM-MIN-Y(WS-MAIN)
     DIVIDE WS-CELL BY 16 GIVING WS-I REMAINDER WS-STATE
     COMPUTE WS-BYTE = (WS-I + 1) * 2048 + WS-STATE * 128 + 8 * 8 + 4 + 1
     MOVE 0 TO WS-LEVEL
     MOVE CE-SKYS(WS-BYTE:1) TO WS-LEVEL-B
     COMPUTE WS-LEVEL = FUNCTION MOD(WS-LEVEL, 16).
 END PROGRAM TEST-LIGHT-32-STORE-DIMS.

 COPY CORETEST.
