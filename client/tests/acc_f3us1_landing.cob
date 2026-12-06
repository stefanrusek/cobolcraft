*> Acceptance test of feature 003, user story 1, edge case "lands without being hurt": the horizontal momentum is kept through the
*> landing and then faded by the ground (docs/protocol/59 section 7.2 "Walking jump", section 8.1). Forward is released on the
*> landing tick's successor: the tick after the landing displaces the landing tick's displacement times the air drag 0.91
*> (0.1865004 x 0.91), the next that times the ground drag 0.546.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-LANDING.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 45 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "edge case landing: Given a walking jump" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2158591" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "edge case landing: Given a walking jump (tick n here is tick n + 1), Then the momentum is kept in the air" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.1374591 0.1446878 0.1512659 0.1572519 0.1626993 0.1676563 0.1721673 0.1762722 0.1800077 0.1834070" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "edge case landing: the landing tick (tick 12)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.1865004" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "edge case landing: Then the Player is on the ground at y 10" TO TL-CASE
     MOVE 10 TO WS-WANT
     COMPUTE WS-GOT = PL-Y
     PERFORM NEAR
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK
     MOVE "edge case landing: Then the tick after the landing keeps the momentum (0.16972)" TO TL-CASE
     MOVE 0.16972 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR5
     PERFORM ONE-TICK
     MOVE "edge case landing: Then the ground fades it (0.09266)" TO TL-CASE
     MOVE 0.09266 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR5
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-LANDING.
 COPY CLTEST.
