*> Helper of the light engine tests (test_light_32_*, test_light_covb): COPY it after the test program. The engine's columns are rows of the chunk cache, so a test of the
*> engine alone makes real cache rows (WORLD-CACHE-ROW-NEW, no world is opened and nothing is generated: the chunks are all air until the test writes cells).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-L32-INIT.
*> USING sky engine present: L32-INIT, then an empty chunk cache with the sixteen chunks -1 to 2 of dimension row 1 as rows (z + 1) * 4 + x + 2, each with its engine column.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-X                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-NEW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-SKY                  BINARY-LONG.
 PROCEDURE DIVISION USING L-SKY.
     CALL "L32-INIT" USING L-SKY
     CALL "WORLD-RESET"
     MOVE 0 TO CK-COUNT
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > CORE-MAX-CHUNKS
         MOVE 0 TO CK-BUCKET(WS-ROW)
     END-PERFORM
     PERFORM VARYING WS-Z FROM -1 BY 1 UNTIL WS-Z > 2
         PERFORM VARYING WS-X FROM -1 BY 1 UNTIL WS-X > 2
             CALL "WORLD-CACHE-ROW-NEW" USING WS-DIM WS-X WS-Z WS-ROW
             CALL "L32-CLAIM-CHUNK" USING WS-X WS-Z WS-NEW
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM TEST-L32-INIT.
