*> Acceptance test of feature 003, user story 1, scenario 6: momentum kept in the air and the air control of docs/protocol/59
*> section 7.2 ("Worked: air control and free fall"). The Player is put 20 blocks over the floor.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-AIR-STEER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE 30 TO PL-Y
     MOVE 0 TO PL-VY PL-ON-GROUND
     MOVE 0.25 TO PL-VZ
     MOVE "acceptance US1-6: Given the Player in the air with speed 0.25 and no key, Then the momentum is kept (only the drag 0.91 acts)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.25 0.2275 0.2070250 0.1883928" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 30 TO PL-Y
     MOVE 0 TO PL-VY PL-VZ
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-6: Given the Player in the air at horizontal rest, When forward is held, Then the air control adds 0.0196 a tick" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0196000 0.0374360 0.0536668 0.0684368" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-AIR-STEER.
 COPY CLTEST.
