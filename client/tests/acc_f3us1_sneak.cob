*> Acceptance test of feature 003, user story 1, scenario 8 (specs/003-vanilla-movement/spec.md): sneaking. The sneaking speed of
*> docs/protocol/59-player-movement-simulation.md section 3.2 comes with the crouching flag of the previous tick's shift (59 section
*> 2.3, its worked table: shift pressed on tick T while walking steadily); a sneaking Player does not walk off an edge (59 section
*> 8.1 step 4; 53 section 5); a swimming Player is not crouching (59 section 2.2 step 11).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-SNEAK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 01 WS-SHIFT                BINARY-LONG VALUE 1.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-8: Given a steady walk, When shift is pressed on tick T, Then the slow-down starts on tick T + 1" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2158591 0.1472591 0.1098035 0.0893527" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-8: Then the sneaking walk settles at 0.0647577 a tick" TO WS-NAME
     MOVE "0.0647577" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-8: When shift is released, Then that tick is still slow (0.0294) and the next accelerates by 0.098" TO WS-NAME
     MOVE "0.0647577 0.1333577" TO WS-LIST
     PERFORM RUN-LIST
*>   The edge: the floor cells z 3 to 5 are taken away (a drop of one block); the sneaking Player walks toward them.
     PERFORM START-PLAY
     MOVE 0 TO WS-BLOCK
     MOVE 3 TO WS-Z0
     MOVE 5 TO WS-Z1
     PERFORM LAY-STRIP
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     PERFORM ONE-TICK
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 120 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-8: Given an edge ahead, When the sneaking Player walks on, Then they stop with the box still over the floor (z 3.0 to 3.35, y 10, on ground)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-Z > 3.0 AND PL-Z < 3.35 AND PL-Y = 10 AND PL-ON-GROUND = 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
*>   The crouching flag (59 section 2.2 step 11): not while swimming.
     PERFORM START-PLAY
     MOVE 1 TO PL-SWIMMING PL-IN-WATER
     CALL "PHYS-POSE" USING CLIENT-STATE WS-SHIFT
     MOVE "acceptance US1-8: Given a swimming Player in water, When shift is held, Then the crouching flag stays 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SNEAK-FLAG TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO PL-SWIMMING PL-IN-WATER
     CALL "PHYS-POSE" USING CLIENT-STATE WS-SHIFT
     MOVE "acceptance US1-8: Given a Player on land, When shift is held, Then the crouching flag is 1 for the next tick" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SNEAK-FLAG TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-SNEAK.
 COPY CLTEST.
