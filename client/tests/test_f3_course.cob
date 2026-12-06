*> Test of the shared course helpers of the movement tests (client/tests/CLMOVE.cpy; specs/003-vanilla-movement plan
*> "Infrastructure setup"): TEST-COURSE-STRIP lays a strip of one named state over a range of replica cells at a height, and
*> TEST-COURSE-AT puts the Player at a position standing on it. The world is that of TEST-PLAY (cobolcraft set, floor up to y 9);
*> glowtube lit=false is state 14 (docs/design/standin-content.md section 2.2).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-COURSE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CONTENT.
 COPY TESTLIB.
 01 WS-SERVER               BINARY-LONG.
 01 WS-KEY                  PIC X(40).
 01 WS-PROPS                PIC X(80).
 01 WS-X1                   BINARY-LONG.
 01 WS-X2                   BINARY-LONG.
 01 WS-Z1                   BINARY-LONG.
 01 WS-Z2                   BINARY-LONG.
 01 WS-Y                    BINARY-LONG.
 01 WS-X                    BINARY-LONG.
 01 WS-Z                    BINARY-LONG.
 01 WS-STATE                BINARY-LONG.
 01 WS-SKY                  BINARY-LONG.
 01 WS-BLOCK                BINARY-LONG.
 01 WS-COUNT                BINARY-LONG.
 01 WS-PX                   FLOAT-LONG.
 01 WS-PY                   FLOAT-LONG.
 01 WS-PZ                   FLOAT-LONG.
 01 WS-TICKS                BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
*>   TEST-PLAY opens no content set: the test opens the cobolcraft set, as a session of that world type has it.
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-COBOLCRAFT TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 0 TO ST-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE "cobolcraft:glowtube" TO WS-KEY
     MOVE "lit=false" TO WS-PROPS
     MOVE 2 TO WS-X1
     MOVE 5 TO WS-X2
     MOVE -1 TO WS-Z1
     MOVE 1 TO WS-Z2
     MOVE 10 TO WS-Y
     CALL "TEST-COURSE-STRIP" USING CLIENT-STATE WS-KEY WS-PROPS WS-X1 WS-X2 WS-Z1 WS-Z2 WS-Y
     MOVE 0 TO WS-COUNT
     PERFORM VARYING WS-X FROM 2 BY 1 UNTIL WS-X > 5
         PERFORM VARYING WS-Z FROM -1 BY 1 UNTIL WS-Z > 1
             MOVE 10 TO WS-Y
             CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLOCK
             IF WS-STATE = 14
                 ADD 1 TO WS-COUNT
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE "course: the strip x 2 to 5, z -1 to 1 at y 10 holds the named state in its 12 cells" TO TL-CASE
     MOVE 12 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO WS-COUNT
     PERFORM VARYING WS-X FROM 1 BY 1 UNTIL WS-X > 6
         PERFORM VARYING WS-Z FROM -2 BY 1 UNTIL WS-Z > 2
             PERFORM VARYING WS-Y FROM 9 BY 1 UNTIL WS-Y > 11
                 CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLOCK
                 IF WS-STATE = 14
                     ADD 1 TO WS-COUNT
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE "course: no cell around the strip, under it or over it holds the state (12 in the 90 cells)" TO TL-CASE
     MOVE 12 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   The Player, falling somewhere else, is put on the strip and stands there.
     MOVE 20.5 TO PL-X
     MOVE 40 TO PL-Y
     MOVE 0 TO PL-ON-GROUND
     MOVE -1 TO PL-VY
     MOVE 3.5 TO WS-PX
     MOVE 11 TO WS-PY
     MOVE 0.5 TO WS-PZ
     CALL "TEST-COURSE-AT" USING CLIENT-STATE WS-PX WS-PY WS-PZ
     MOVE "course: the Player is at the stated position" TO TL-CASE
     MOVE "3.5000/11.0000/0.5000" TO TL-EXPECTED
     PERFORM ASSERT-POSITION
     MOVE "course: the Player put on the course is on the ground" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 5 TO WS-TICKS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TICKS
     MOVE "course: after 5 ticks the Player still stands on the strip" TO TL-CASE
     MOVE "3.5000/11.0000/0.5000" TO TL-EXPECTED
     PERFORM ASSERT-POSITION
     MOVE "course: after 5 ticks the Player is on the ground" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 ASSERT-POSITION.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     CALL "TEST-POSITION" USING CLIENT-STATE TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-F3-COURSE.
 COPY CLTEST.
 COPY TESTSTATE.
 COPY CLMOVE.
