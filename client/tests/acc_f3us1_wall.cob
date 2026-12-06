*> Acceptance test of feature 003, user story 1, edge case "runs into a wall": the speed into the wall is lost and the speed along
*> it kept (docs/protocol/59 section 8.1 step 11, 8.2), and the position clamp of section 2.2 step 31 (+-2.9999999E7 on x and z).
*> The Player faces yaw -45 (forward is +x and +z) and walks into a wall in the plane z 3: along the wall the steady speed is
*> 0.2158591 x cos 45 = 0.15264 a tick.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-WALL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE 2 TO WS-BLOCK
     PERFORM VARYING WS-BX FROM -2 BY 1 UNTIL WS-BX > 30
         MOVE 3 TO WS-BZ
         MOVE 10 TO WS-BY
         CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BLOCK
         MOVE 11 TO WS-BY
         CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BLOCK
     END-PERFORM
     MOVE -45 TO PL-YAW
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 60 TO WS-N
     PERFORM RUN-TICKS
     MOVE "edge case wall: Given a wall, When the Player runs into it at an angle, Then it stops at the wall (z 2.7)" TO TL-CASE
     MOVE 2.7 TO WS-WANT
     COMPUTE WS-GOT = PL-Z
     PERFORM NEAR
     PERFORM ONE-TICK
     MOVE "edge case wall: Then the speed into the wall is lost (z displacement 0)" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE "edge case wall: Then the speed along the wall is kept (x displacement 0.15264)" TO TL-CASE
     MOVE 0.15264 TO WS-WANT
     COMPUTE WS-GOT = PL-X - WS-PREV-X
     PERFORM NEAR5
     MOVE "edge case wall: Then no speed into the wall is stored (vz 0.0692965 x 0, the tick adds and the wall takes it)" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = PL-VZ
     PERFORM NEAR
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE 1 TO WS-N
     PERFORM RUN-TICKS
     MOVE 30000005 TO PL-X
     PERFORM ONE-TICK
     MOVE "edge case wall: 59 2.2 step 31: a position past the border value is clamped to x 29999999" TO TL-CASE
     MOVE 29999999 TO WS-WANT
     COMPUTE WS-GOT = PL-X
     PERFORM NEAR5
     MOVE -30000005 TO PL-Z
     PERFORM ONE-TICK
     MOVE "edge case wall: 59 2.2 step 31: z -30000005 is clamped to -29999999" TO TL-CASE
     MOVE -29999999 TO WS-WANT
     COMPUTE WS-GOT = PL-Z
     PERFORM NEAR5
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-WALL.
 COPY CLTEST.
