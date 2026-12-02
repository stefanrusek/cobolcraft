*> Acceptance test of feature 003, user story 1, scenario 1 (specs/003-vanilla-movement/spec.md): the speed builds up tick by tick
*> and settles at the walking and sprinting values of docs/protocol/59-player-movement-simulation.md section 7.2 ("Worked: start,
*> stop, sprint on ordinary ground"). The sprint is started with the keys the client has today (Left Control + W).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-WALK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-1: Given level ordinary ground, When forward is held, Then the speed builds up" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0980000 0.1515080 0.1807234 0.1966750 0.2053846 0.2101400 0.2127364 0.2141541" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-1: Then it settles at the walking speed 0.2158591 a tick" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2158591" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-LEFT-CONTROL TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-1: Given sprinting, Then it settles at the sprinting speed 0.2806168 a tick" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2806168" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-WALK.
 COPY CLTEST.
