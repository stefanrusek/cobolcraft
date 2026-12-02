*> Shared helpers of the movement tests of feature 003 (test infrastructure). COPY it after CLTEST and TESTSTATE
*> (tools/testlib), whose programs it calls.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-COURSE-STRIP.
*> USING CLIENT-STATE, block key (PIC X(40)), property text (PIC X(80), as TEST-STATE-OF takes it), x from, x to, z from, z to,
*> y (BINARY-LONG block coordinates, both ends included): every replica cell of the range at that height takes the named state.
*> An unknown key or property fails loudly in TEST-STATE-OF and lays nothing.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-STATE               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-KEY                  PIC X(40).
 01 L-PROPS                PIC X(80).
 01 L-X1                   BINARY-LONG.
 01 L-X2                   BINARY-LONG.
 01 L-Z1                   BINARY-LONG.
 01 L-Z2                   BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-KEY L-PROPS L-X1 L-X2 L-Z1 L-Z2 L-Y.
     CALL "TEST-STATE-OF" USING L-KEY L-PROPS WS-STATE
     IF WS-STATE < 0
         GOBACK
     END-IF
     PERFORM VARYING WS-X FROM L-X1 BY 1 UNTIL WS-X > L-X2
         PERFORM VARYING WS-Z FROM L-Z1 BY 1 UNTIL WS-Z > L-Z2
             CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X L-Y WS-Z WS-STATE
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM TEST-COURSE-STRIP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-COURSE-AT.
*> USING CLIENT-STATE, x, y, z (FLOAT-LONG, the feet position): the Player is there, at rest and on the ground; the values last
*> sent to the server are the same position, so the placement itself sends no movement.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z.
     MOVE L-X TO PL-X PL-SENT-X
     MOVE L-Y TO PL-Y PL-SENT-Y
     MOVE L-Z TO PL-Z PL-SENT-Z
     MOVE 0 TO PL-VX PL-VY PL-VZ
     MOVE 1 TO PL-ON-GROUND
     GOBACK.
 END PROGRAM TEST-COURSE-AT.
