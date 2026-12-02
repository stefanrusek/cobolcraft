*> Acceptance test of feature 003, user story 1, scenario 7: the forward push of the sprint jump (docs/protocol/59 section 6.2 and
*> the worked sprint jump of section 7.2: tick 1 displaces 0.4806168, total 3.6291704). The sprint is started with the keys the
*> client has today (Left Control + W); its key rules are slice 3.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-SPRINT-JUMP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 1 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-LEFT-CONTROL TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 45 TO WS-N
     PERFORM RUN-TICKS
     MOVE 0 TO WS-TOTAL
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-7: Given a steady sprint, When the Player jumps, Then the jump pushes it forward by 0.2" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.4806168 0.2878968 0.2874661 0.2870742 0.2867175 0.2863929 0.2860976 0.2858288 0.2855842 0.2853616 0.2851591 0.2849748" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-7: Then the sprint jump covers 3.6291704 blocks" TO TL-CASE
     MOVE 3.6291704 TO WS-WANT
     COMPUTE WS-GOT = WS-TOTAL
     PERFORM NEAR5
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-SPRINT-JUMP.
 COPY CLTEST.
