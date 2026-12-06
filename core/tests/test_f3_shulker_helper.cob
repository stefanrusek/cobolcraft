*> Implementation test (feature 003, T013): the shared test helper TEST-SHULKER-OPEN of core/tests/COREMOVE.cpy. It places a shulker box of a stated facing in an opened standard world (its block
*> entity comes with the block), opens it through a joined Player's Use Item On (docs/protocol/31-block-entities-1-shared-model-and-containers.md section 8: the open count goes to 1) and closes
*> it again through Container Close on request (the open count goes back to 0).
*> Needs the generated packs (CC_GENERATED_DIR): without them the test fails, it does not skip.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SHULKER-HELPER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY BESTATE.
 01 WS-SKIP                BINARY-LONG.
 01 WS-WORLD-FOLDER        PIC X(64) VALUE "build/f3-shulker-helper-world".
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-K                   PIC X(48).
 01 WS-PR                  PIC X(160).
 01 WS-ST                  BINARY-LONG.
 01 WS-GOT                 BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 3.
 01 WS-BUDGET              BINARY-LONG VALUE 512.
 01 WS-RESULT              BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-FACING              BINARY-LONG.
 01 WS-ACTION              BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-BE                  BINARY-LONG.
 01 WS-BE-TYPE             BINARY-LONG.
 01 WS-BE-COUNT            BINARY-LONG.
 01 WS-WANT                BINARY-LONG.
 01 WS-CASE                PIC X(240).
 01 WS-OBS                 PIC X(120).
 01 WS-EXP                 PIC X(120).
 01 WS-N1                  PIC -(5)9.
 01 WS-N2                  PIC -(5)9.
 01 WS-N3                  PIC -(5)9.
 01 WS-N4                  PIC -(5)9.
 COPY WORLDTPL.
 PROCEDURE DIVISION.
     MOVE 1 TO WT-FRESH
     CALL "PT-OPEN-IN" USING WS-SKIP WS-WORLD-FOLDER
     MOVE "N" TO TL-MODE
     MOVE "test f3 shulker helper: the generated packs are there and the standard world is open" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SKIP TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-SKIP = 1
         MOVE 1 TO RETURN-CODE
         STOP RUN
     END-IF
     MOVE DIM-STANDARD-OVERWORLD TO WS-DIM
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE 1 TO PL-MODE(WS-ROW)
     PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 8
         PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 8
             MOVE 100 TO WS-Y
             MOVE "stone" TO WS-K
             PERFORM PUT-DEF
             PERFORM VARYING WS-Y FROM 101 BY 1 UNTIL WS-Y > 106
                 MOVE "air" TO WS-K
                 PERFORM PUT-DEF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE 4.5 TO PL-X(WS-ROW)
     MOVE 101.0 TO PL-Y(WS-ROW)
     MOVE 4.5 TO PL-Z(WS-ROW)
     MOVE 10 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS

*>   A. a box facing up at (4, 101, 2): placed with its block entity (type 24, 31 section 3.1) and opened once
     MOVE 4 TO WS-BX MOVE 101 TO WS-BY MOVE 2 TO WS-BZ
     MOVE 1 TO WS-FACING MOVE 1 TO WS-ACTION MOVE 1 TO WS-WANT
     MOVE "facing=up" TO WS-PR
     MOVE "test f3 shulker helper: a box facing up is placed with its block entity and opened, open count 1" TO WS-CASE
     PERFORM RUN-AND-CHECK
*>   B. closed again on request
     MOVE 0 TO WS-ACTION MOVE 0 TO WS-WANT
     MOVE "test f3 shulker helper: the box facing up is closed again on request, open count 0" TO WS-CASE
     PERFORM RUN-AND-CHECK
*>   C. a box facing east at (2, 101, 4)
     MOVE 2 TO WS-BX MOVE 101 TO WS-BY MOVE 4 TO WS-BZ
     MOVE 5 TO WS-FACING MOVE 1 TO WS-ACTION MOVE 1 TO WS-WANT
     MOVE "facing=east" TO WS-PR
     MOVE "test f3 shulker helper: a box facing east is placed with its block entity and opened, open count 1" TO WS-CASE
     PERFORM RUN-AND-CHECK
     MOVE 0 TO WS-ACTION MOVE 0 TO WS-WANT
     MOVE "test f3 shulker helper: the box facing east is closed again on request, open count 0" TO WS-CASE
     PERFORM RUN-AND-CHECK
*>   D. the box of A, still there, is opened a second time
     MOVE 4 TO WS-BX MOVE 101 TO WS-BY MOVE 2 TO WS-BZ
     MOVE 1 TO WS-FACING MOVE 1 TO WS-ACTION MOVE 1 TO WS-WANT
     MOVE "facing=up" TO WS-PR
     MOVE "test f3 shulker helper: a box that is already there is opened again, open count 1" TO WS-CASE
     PERFORM RUN-AND-CHECK
     STOP RUN.

 RUN-AND-CHECK.
*>   the helper with WS-ACTION on the box of WS-FACING at (WS-BX, WS-BY, WS-BZ): its answer, the state of the cell, the entity's type and its open count
     MOVE -9 TO WS-COUNT
     CALL "TEST-SHULKER-OPEN" USING WS-ALICE WS-DIM WS-BX WS-BY WS-BZ WS-FACING WS-ACTION WS-COUNT
     MOVE "shulker_box" TO WS-K
     CALL "PT-STATE" USING WS-K WS-PR WS-ST
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-BX WS-BY WS-BZ WS-GOT
     CALL "BE-FIND" USING WS-DIM WS-BX WS-BY WS-BZ WS-BE
     MOVE -1 TO WS-BE-TYPE WS-BE-COUNT
     IF WS-BE > 0
         MOVE BE-TYPE(WS-BE) TO WS-BE-TYPE
         MOVE BE-OPEN-COUNT(WS-BE) TO WS-BE-COUNT
     END-IF
     MOVE WS-COUNT TO WS-N1 MOVE WS-GOT TO WS-N2 MOVE WS-BE-TYPE TO WS-N3 MOVE WS-BE-COUNT TO WS-N4
     MOVE SPACES TO WS-OBS
     STRING "answer" WS-N1 " state" WS-N2 " entity type" WS-N3 " open count" WS-N4 DELIMITED BY SIZE INTO WS-OBS
     MOVE WS-WANT TO WS-N1 MOVE WS-ST TO WS-N2 MOVE 24 TO WS-N3 MOVE WS-WANT TO WS-N4
     MOVE SPACES TO WS-EXP
     STRING "answer" WS-N1 " state" WS-N2 " entity type" WS-N3 " open count" WS-N4 DELIMITED BY SIZE INTO WS-EXP
     MOVE "T" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-EXP TO TL-EXPECTED
     MOVE WS-OBS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 PUT-DEF.
     MOVE SPACES TO WS-PR
     CALL "PT-STATE" USING WS-K WS-PR WS-ST
     CALL "LEVEL-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-ST WS-FLAGS WS-BUDGET WS-RESULT.
 END PROGRAM TEST-F3-SHULKER-HELPER.

 COPY NOSPAWN.
 COPY CORETEST.
 COPY PORTALTEST.

 COPY COREMOVE.
