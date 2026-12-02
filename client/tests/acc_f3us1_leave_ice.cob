*> Acceptance test of feature 003, user story 1, edge case "ice back onto ordinary ground": the rise and settling of the crossing
*> table of docs/protocol/59 section 7.2 ("Back onto ordinary ground": ice for z < 1, ordinary ground after, the steady ice speed at
*> z 0.5 before tick 1; tick 4 displaces 0.2833711). The steady ice speed is walked up on a floor that is all ice (state 2); the
*> strip of ordinary ground (state 3) is then laid and the Player put at z 0.5.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-LEAVE-ICE.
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
     MOVE 3 TO WS-BLOCK
     MOVE 1 TO WS-Z0
     MOVE 12 TO WS-Z1
     PERFORM LAY-STRIP
     MOVE 0.5 TO PL-Z
     MOVE "edge case leaving ice: Given the steady ice speed, When the Player comes onto ordinary ground, Then the speed rises to 0.2833711 and settles" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2078617 0.2078617 0.2078617 0.2833711 0.2527206 0.2359855 0.2268481 0.2218591 0.2191351 0.2176478" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 0 TO BSH-SLIP(3)
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-LEAVE-ICE.
 COPY CLTEST.
