*> Implementation test of CC-0180 (core/src/fight-44.cob FIGHT-RESET; docs/protocol/45-entity-nbt-9 section 3.2: the fight is built on every load of the End level, its counters are not
*> saved): the running state of the dragon fight belongs to the open world. A standard world's fight has a player on its bar and a dragon; a world without the End is then opened in the
*> same run: the fight has no dimension there, no bar member, no known dragon, and its ticks do nothing. Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-FIGHT-RESET.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY NETHERDIM.
 COPY DRAGSTATE.
 COPY FIGHTRT.
 01 WS-SKIP                BINARY-LONG.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-FX                  FLOAT-LONG VALUE 24.5.
 01 WS-FY                  FLOAT-LONG VALUE 100.
 01 WS-FZ                  FLOAT-LONG VALUE 0.5.
 01 WS-FIVE                BINARY-LONG VALUE 5.
 01 WS-FORTY               BINARY-LONG VALUE 40.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     CALL "PT-OPEN" USING WS-SKIP
     IF WS-SKIP = 1
         MOVE "CC-0180 fight reset: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE 0 TO ND-PLACEHOLDER
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE DIM-STANDARD-END TO WS-DIM
     CALL "DIM-SWITCH" USING WS-ROW WS-DIM WS-FX WS-FY WS-FZ
     CALL "TEST-TICKS" USING WS-FIVE
     MOVE "CC-0180 fight reset: a standard world's fight runs in the End (row 5) with one bar member and a known dragon" TO TL-CASE
     MOVE 5111 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF DG-ENT > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     COMPUTE TL-OBSERVED-N = TL-OBSERVED-N + FR-DIM * 1000 + FR-BAR-N * 100 + FR-HAS-DRAGON * 10
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Another world, without the End, in the same run.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE "1" TO CS-SEED-TEXT
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "FIGHT-DIM" USING WS-DIM
     MOVE "CC-0180 fight reset: in a world without the End opened afterwards the fight has no dimension" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-DIM TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "CC-0180 fight reset: and no bar member, no known dragon, no dragon entity id, no tick counted" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = FR-BAR-N * 1000 + FR-HAS-DRAGON * 100 + FR-BAR * 10 + FR-TICKS
     IF DG-ENT > 0
         ADD 10000 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     CALL "TEST-TICKS" USING WS-FORTY
     MOVE "CC-0180 fight reset: and 40 ticks with a player there count no fight tick" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE FR-TICKS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-FIGHT-RESET.

 COPY CORETEST.
 COPY PORTALTEST.
