*> Acceptance test of feature 003, user story 1: the sprint (docs/protocol/59 section 5: the start with the sprint key and the worked
*> displacements of section 5.3, the sprint going on after the sprint key is released, the second forward press inside the window of
*> 7 ticks of section 5.2, the stop without a forward impulse) and scenario 7, the forward push of the sprint jump (59 section 6.2 and
*> the worked sprint jump of section 7.2: tick 1 displaces 0.4806168, total 3.6291704).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-SPRINT-JUMP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
*>   Sprint key held, then forward (59 section 5.3 worked: the travel of the tick of the start uses 0.13).
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-1: Given the sprint key held, When forward is pressed, Then the tick of the start moves 0.1274" TO TL-CASE
     MOVE 0.1274 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
     MOVE "acceptance US1-1: When the sprint key is released with forward held, Then the sprint goes on (59 section 5.3)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 43 TO WS-N
     PERFORM RUN-TICKS
     PERFORM ONE-TICK
     MOVE "acceptance US1-1: Then the sprint settles at 0.2806168 blocks a tick (5.61 blocks a second)" TO TL-CASE
     MOVE 0.2806168 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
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
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-UP
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE "acceptance US1-1: When forward is released, Then the sprint ends (59 section 5.3: no forward impulse)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   A steady walk, then the sprint key (59 section 5.3 worked).
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 60 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-LEFT-CONTROL TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-1: Given a steady walk, When the sprint key is pressed, Then the speed builds up" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2452591 0.2613115 0.2700761" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
*>   The second forward press (59 section 5.2 and the worked double tap of 5.3: pressed on tick 10, again on tick 16 with the
*>   counter at 1: the sprint starts; again on tick 17 with the counter at 0: the window only starts again).
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     MOVE "acceptance US1-1: Given one press of forward, Then the Player does not sprint" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 4 TO WS-N
     PERFORM RUN-TICKS
     PERFORM KEY-DOWN
     MOVE "acceptance US1-1: When forward is pressed again 6 ticks after the first press, Then the sprint starts" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM KEY-UP
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     MOVE 5 TO WS-N
     PERFORM RUN-TICKS
     PERFORM KEY-DOWN
     MOVE "acceptance US1-1: When forward is pressed again 7 ticks after the first press, Then the sprint does not start" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM KEY-UP
     PERFORM KEY-DOWN
     MOVE "acceptance US1-1: Then that press started the window again: a press 2 ticks later starts the sprint" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SPRINTING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 KEY-DOWN.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 KEY-UP.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-SPRINT-JUMP.
 COPY CLTEST.
