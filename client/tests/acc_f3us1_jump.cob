*> Acceptance test of feature 003, user story 1, scenario 5: the rise of docs/protocol/59 section 7.2 "Worked: jumps" (peak 1.2522033
*> on tick 6, landing on tick 12) and the repeated jump with the delay of section 6.1 (jump held: tick 13 jumps again).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-JUMP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-5: Given level ground, When jump is held, Then the Player rises to 1.2522033, lands on tick 12 and jumps again on tick 13" TO WS-NAME
     MOVE 4 TO WS-KIND
     MOVE "0.42 0.7532 1.001336 1.1661093 1.2491871 1.2522033 1.1767593 1.0244241 0.7967356 0.4952009 0.1212968 0 0.42" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-JUMP.
 COPY CLTEST.
