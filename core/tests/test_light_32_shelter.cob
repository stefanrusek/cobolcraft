*> Test of sky light under a roof beside open sky on the cobolcraft world (CC-0068 FR-006; docs/protocol/32-light-engine.md 5.2 and 5.4 example 5): a shelter built with
*> WORLD-SET-BLOCK above the terrain, a floor at Y 150 (x 6 to 10, z 2 to 12), walls at x 6 and x 10 and a back wall at z 12 (Y 151 and 152) and a roof at Y 153 (x 6 to 10,
*> z 4 to 12), open toward z 3. The cell in front of the opening (8, 151, 3) has the sky above it and is a source cell (15); the first cell under the roof (8, 151, 4) is beside
*> a source cell at the same Y (14) and the next one inward (8, 151, 5) is one step further (13). The levels are read with LIGHT-RAW.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-SHELTER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-RAW                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-D                   PIC 99.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE CR-GREYSTONE TO WS-STATE
     PERFORM VARYING WS-Z FROM 2 BY 1 UNTIL WS-Z > 12
         PERFORM VARYING WS-X FROM 6 BY 1 UNTIL WS-X > 10
             MOVE 150 TO WS-Y
             CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
             IF WS-Z >= 4
                 MOVE 153 TO WS-Y
                 CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
                 IF WS-X = 6 OR WS-X = 10 OR WS-Z = 12
                     MOVE 151 TO WS-Y
                     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
                     MOVE 152 TO WS-Y
                     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
                 END-IF
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE 8 TO WS-X
     MOVE 151 TO WS-Y
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-AT
     PERFORM VARYING WS-I FROM 3 BY 1 UNTIL WS-I > 5
         MOVE WS-I TO WS-Z
         CALL "LIGHT-RAW" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
         MOVE WS-SKY TO WS-D
         MOVE WS-D TO TL-OBSERVED(WS-AT:2)
         ADD 3 TO WS-AT
     END-PERFORM
     MOVE "acceptance US12 FR-006 32§5.2 a shelter open on one side: sky light 15 in front, 14 and 13 under the roof" TO TL-CASE
     MOVE "15 14 13" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-LIGHT-32-SHELTER.

 COPY CORETEST.
