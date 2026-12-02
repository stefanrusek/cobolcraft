*> Acceptance test of feature 003, user story 1, scenario 2: the release glide of docs/protocol/59 section 7.2 ("Release from
*> steady": seven shrinking displacements, then 0; total 0.2558461 blocks).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-STOP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 45 TO WS-N
     PERFORM RUN-TICKS
     MOVE 0 TO WS-TOTAL
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-2: Given a steady walk, When forward is released, Then the Player glides to a stop" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.1178591 0.0643511 0.0351357 0.0191841 0.0104745 0.0057191 0.0031226 0 0" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-2: Then the glide totals 0.2558461 blocks" TO TL-CASE
     MOVE 0.2558461 TO WS-WANT
     COMPUTE WS-GOT = WS-TOTAL
     PERFORM NEAR5
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-STOP.
 COPY CLTEST.
