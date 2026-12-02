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
*>   The view bob (53 section 15.2; gap K11): its target is the smaller of 0.1 and the horizontal velocity the tick before left. On ice
*>   (slipperiness 0.98) the slide of 59 section 7.2 leaves 0.0932496 after its sixth tick, so the seventh tick eases the bob from
*>   0.1 to 0.1 + (0.0932496 - 0.1) x 0.4 = 0.0972998.
     PERFORM START-PLAY
     MOVE 980 TO BSH-SLIP(3)
     MOVE -15.5 TO PL-Z
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 150 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE 7 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-1: Given a slide on ice, Then the view bob follows the real horizontal speed: 0.0972998 on the seventh tick" TO TL-CASE
     MOVE 0.0972998 TO WS-WANT
     MOVE PL-BOB TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO BSH-SLIP(3)
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-WALK.
 COPY CLTEST.
