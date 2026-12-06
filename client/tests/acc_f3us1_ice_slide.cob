*> Acceptance test of feature 003, user story 1, scenario 4: the slide after release on ice of docs/protocol/59 section 7.2
*> ("Release while walking steadily on ice": 37 ticks, total 1.6884693 blocks). The whole floor is ice (friction 0.98).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-ICE-SLIDE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE 980 TO BSH-SLIP(3)
     MOVE -15.5 TO PL-Z
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 150 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-4: Given ice, When forward is held long, Then the steady speed is 0.2078617 a tick" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2078617" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 0 TO WS-TOTAL
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-4: When forward is released on ice, Then the Player slides on" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.1853711 0.1653140 0.1474270 0.1314754 0.1172498 0.1045633 0.0932496 0.0831600 0.0741621 0.0661378 0.0589817 0.0525998 - - - - - - - "
         & "- - - - - - - - - - - - - - - 0.0037769 0.0033682 0.0030038 0 0" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-4: Then the slide totals 1.6884693 blocks in 37 ticks" TO TL-CASE
     MOVE 1.6884693 TO WS-WANT
     COMPUTE WS-GOT = WS-TOTAL
     PERFORM NEAR5
     MOVE 0 TO BSH-SLIP(3)
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-ICE-SLIDE.
 COPY CLTEST.
