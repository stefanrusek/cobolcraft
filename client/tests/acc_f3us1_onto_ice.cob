*> Acceptance test of feature 003, user story 1, scenario 3: the dip and recovery of the crossing table of docs/protocol/59
*> section 7.2 ("From ordinary ground onto ice"): ordinary ground for z < 10, ice (friction 0.98) from z 10, the steady walk at
*> z 9.5 before tick 1. The steady walk is walked up on ordinary ground; the ice strip is then laid and the Player put at z 9.5.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-ONTO-ICE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE -10.5 TO PL-Z
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE 980 TO BSH-SLIP(4)
     MOVE 3 TO WS-BLOCK
     MOVE 10 TO WS-Z0
     MOVE 31 TO WS-Z1
     PERFORM LAY-STRIP
     MOVE 9.5 TO PL-Z
     MOVE "acceptance US1-3: Given a steady walk onto ice, Then three ticks at 0.2158591, a dip to 0.1403497 and the recovery" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2158591 0.2158591 0.2158591 0.1403497 0.1476545 0.1541689 0.1599785 0.1651594 0.1697798 0.1739003 0.1775749 0.1808519 - - - - - - - - - 0.1992677 "
         & "0.2001976 - - - - - - - - - - - - - - - - - - - - - 0.2072446" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-3: Then z after tick 45 is 18.2588996" TO TL-CASE
     MOVE 18.2588996 TO WS-WANT
     COMPUTE WS-GOT = PL-Z
     PERFORM NEAR
     MOVE 0 TO BSH-SLIP(4)
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-ONTO-ICE.
 COPY CLTEST.
