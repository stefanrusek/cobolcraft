*> Acceptance test of CC-0067 FR-006 (12 section 1.9 and 6.10, 34-1 section 6: the light coordinate of an entity is the block and sky light of the cell of
*> its light probe; shim-abi section 9 lit vertex): in the vanilla mode the vertices of an entity figure, of an item on the ground and of the item in the
*> hand are lit vertices with brightness block x 16 + 256 x sky x 16 of their cell, so the world shaders draw them through the light map; in the beta
*> mode likewise (CC-0069).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0067-ENTITY-LIGHT.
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
 01 WS-ID                  BINARY-LONG VALUE 10.
 01 WS-COUNT               BINARY-LONG VALUE 3.
 01 WS-ITEM                BINARY-LONG VALUE 4.
 01 WS-X                   FLOAT-LONG VALUE 2.5.
 01 WS-Y                   FLOAT-LONG VALUE 12.0.
 01 WS-Z                   FLOAT-LONG VALUE 4.5.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-LIT                 BINARY-LONG.
 01 WS-PENDING             BINARY-LONG.
 01 WS-ALL                 PIC 9.
 01 WS-N                   PIC Z(5)9.
 01 WS-B                   PIC Z(5)9.
 01 WS-MODE                BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "TEST-STEP" USING CLIENT-STATE
     MOVE "contract/fixtures/wire/play-s2c-01-add-entity-operator.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     CALL "TEST-ADD-ITEM" USING CLIENT-STATE WS-CONN WS-ID WS-X WS-Y WS-Z WS-COUNT WS-ITEM
     MOVE 1 TO PL-SLOT-COUNT(PL-HELD + 1)
     MOVE 1 TO PL-SLOT-ITEM(PL-HELD + 1)
     MOVE 0 TO CL-SWING-AT
     COMPUTE CL-HAND-ITEM = PL-SLOT-ITEM(PL-HELD + 1) + 1
     MOVE 1 TO CL-HAND-H CL-HAND-OH
     MOVE CL-NOW-MS TO CL-HAND-TICK-MS
     MOVE 1 TO RL-CULL-DISABLE

     PERFORM VARYING WS-MODE FROM 1 BY 1 UNTIL WS-MODE > 2
         MOVE WS-MODE TO CL-LIGHT-MODE
         CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
*>       The operator entity at (4.5, 54, 8.5): its eye (standin 3.1) is in a cell above the floor.
         MOVE 4 TO WS-CX
         COMPUTE WS-CY = FUNCTION INTEGER(EN-Y(1) + 1.6)
         MOVE 8 TO WS-CZ
         CALL "WORLD-CELL" USING CLIENT-STATE WS-CX WS-CY WS-CZ WS-STATE WS-SKY WS-BLOCK
         IF WS-MODE = 1
             MOVE "acceptance CC-0067 FR-006 given the vanilla mode and an operator entity when it is drawn then every vertex is lit with its cell's light"
                 TO TL-CASE
         ELSE
             MOVE "acceptance CC-0067 FR-006 given the vibrant mode and an operator entity when it is drawn then every vertex is lit with its cell's light"
                 TO TL-CASE
         END-IF
         COMPUTE WS-B = WS-BLOCK * 16 + 256 * WS-SKY * 16
         MOVE SPACES TO TL-EXPECTED
         STRING "1 0 " FUNCTION TRIM(WS-B) DELIMITED BY SIZE INTO TL-EXPECTED
         MOVE 0 TO WS-LIT WS-PENDING
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-EN-COUNT
             IF RL-EN-SKY(WS-I) < 0
                 ADD 1 TO WS-LIT
             END-IF
             IF RL-EN-SKY(WS-I) = 0 AND RL-EN-B(WS-I) >= 16
                 ADD 1 TO WS-PENDING
             END-IF
         END-PERFORM
         MOVE 0 TO WS-ALL
         IF RL-EN-COUNT > 0 AND WS-LIT = RL-EN-COUNT
             MOVE 1 TO WS-ALL
         END-IF
         MOVE 0 TO WS-B
         IF RL-EN-COUNT > 0
             COMPUTE WS-B ROUNDED = RL-EN-B(1)
         END-IF
         PERFORM SHOW-RESULT
*>       The item on the ground at (2.5, 12, 4.5).
         MOVE 2 TO WS-CX
         MOVE 12 TO WS-CY
         MOVE 4 TO WS-CZ
         CALL "WORLD-CELL" USING CLIENT-STATE WS-CX WS-CY WS-CZ WS-STATE WS-SKY WS-BLOCK
         IF WS-MODE = 1
             MOVE "acceptance CC-0067 FR-006 given the vanilla mode and an item on the ground when it is drawn then every vertex is lit with its cell's light"
                 TO TL-CASE
         ELSE
             MOVE "acceptance CC-0067 FR-006 given the vibrant mode and an item on the ground when it is drawn then every vertex is lit with its cell's light"
                 TO TL-CASE
         END-IF
         COMPUTE WS-B = WS-BLOCK * 16 + 256 * WS-SKY * 16
         MOVE SPACES TO TL-EXPECTED
         STRING "1 0 " FUNCTION TRIM(WS-B) DELIMITED BY SIZE INTO TL-EXPECTED
         MOVE 0 TO WS-LIT WS-PENDING
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-GI-COUNT
             IF RL-GI-SKY(WS-I) < 0
                 ADD 1 TO WS-LIT
             END-IF
             IF RL-GI-SKY(WS-I) = 0 AND RL-GI-B(WS-I) >= 16
                 ADD 1 TO WS-PENDING
             END-IF
         END-PERFORM
         MOVE 0 TO WS-ALL
         IF RL-GI-COUNT > 0 AND WS-LIT = RL-GI-COUNT
             MOVE 1 TO WS-ALL
         END-IF
         MOVE 0 TO WS-B
         IF RL-GI-COUNT > 0
             COMPUTE WS-B ROUNDED = RL-GI-B(1)
         END-IF
         PERFORM SHOW-RESULT
*>       The block in the hand: the cell of the player's eye (12 section 6.10).
         COMPUTE WS-CX = FUNCTION INTEGER(PL-X)
         COMPUTE WS-CY = FUNCTION INTEGER(PL-Y + 1.62)
         COMPUTE WS-CZ = FUNCTION INTEGER(PL-Z)
         CALL "WORLD-CELL" USING CLIENT-STATE WS-CX WS-CY WS-CZ WS-STATE WS-SKY WS-BLOCK
         IF WS-MODE = 1
             MOVE "acceptance CC-0067 FR-006 given the vanilla mode and a block in the hand when it is drawn then every vertex is lit with the light at the eye"
                 TO TL-CASE
         ELSE
             MOVE "acceptance CC-0067 FR-006 given the vibrant mode and a block in the hand when it is drawn then every vertex is lit with the light at the eye"
                 TO TL-CASE
         END-IF
         COMPUTE WS-B = WS-BLOCK * 16 + 256 * WS-SKY * 16
         MOVE SPACES TO TL-EXPECTED
         STRING "1 0 " FUNCTION TRIM(WS-B) DELIMITED BY SIZE INTO TL-EXPECTED
         MOVE 0 TO WS-LIT WS-PENDING
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-HAND-COUNT
             IF RL-HAND-SKY(WS-I) < 0
                 ADD 1 TO WS-LIT
             END-IF
             IF RL-HAND-SKY(WS-I) = 0 AND RL-HAND-B(WS-I) >= 16
                 ADD 1 TO WS-PENDING
             END-IF
         END-PERFORM
         MOVE 0 TO WS-ALL
         IF RL-HAND-COUNT > 0 AND WS-LIT = RL-HAND-COUNT
             MOVE 1 TO WS-ALL
         END-IF
         MOVE 0 TO WS-B
         IF RL-HAND-COUNT > 0
             COMPUTE WS-B ROUNDED = RL-HAND-B(1)
         END-IF
         PERFORM SHOW-RESULT
     END-PERFORM

*>   The beta mode (CC-0069; operator, 2026-11-29: beta differs from vanilla by the lack of smoothing): every vertex of the three meshes is a lit
*>   vertex as in the vanilla mode. Counted: the vertices that are not.
     MOVE 0 TO CL-LIGHT-MODE
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE 0 TO WS-LIT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-EN-COUNT
         IF RL-EN-SKY(WS-I) >= 0
             ADD 1 TO WS-LIT
         END-IF
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-GI-COUNT
         IF RL-GI-SKY(WS-I) >= 0
             ADD 1 TO WS-LIT
         END-IF
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-HAND-COUNT
         IF RL-HAND-SKY(WS-I) >= 0
             ADD 1 TO WS-LIT
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0069 given the beta mode when the entity, the item and the hand are drawn then no vertex is left that is not a lit vertex"
         TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-LIT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0067 FR-006 given the beta mode then the three meshes have vertices (1 = each has some)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF RL-EN-COUNT > 0 AND RL-GI-COUNT > 0 AND RL-HAND-COUNT > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-RESULT.
     MOVE "T" TO TL-MODE
     MOVE WS-PENDING TO WS-N
     MOVE SPACES TO TL-OBSERVED
     STRING WS-ALL " " FUNCTION TRIM(WS-N) " " FUNCTION TRIM(WS-B) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM ACC-CC0067-ENTITY-LIGHT.
 COPY CLTEST.
