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

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-KEYS-RUN.
*> USING CLIENT-STATE, key rows (a count, BINARY-LONG, then up to 64 rows of tick, key code, CC-EV-KEY-DOWN or CC-EV-KEY-UP, each
*> BINARY-LONG; ticks count from 1), ticks to play (BINARY-LONG, at most 400), track out (a count, BINARY-LONG, then 400 rows of
*> x, y, z, FLOAT-LONG): plays the ticks one client tick at a time, a tick with one row through TEST-KEY-TICK, a tick without
*> a row through TEST-TICKS, a tick with several rows (at most 8) as one step with all their events, and writes the Player's
*> position after every tick. More than 400 ticks or more than 8 rows of one tick print a FAIL line and play nothing more.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-EVENTS.
    05 WS-EVENT OCCURS 8 TIMES.
       10 WS-KIND          BINARY-LONG.
       10 WS-A             BINARY-LONG.
       10 FILLER           PIC X(16).
 01 WS-EVENT-COUNT         BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-MS                  BINARY-LONG VALUE 50.
 01 WS-TICK                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-KEY                 BINARY-LONG.
 01 WS-DOWN-UP             BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-KEYS.
    05 L-KEY-COUNT         BINARY-LONG.
    05 L-KEY-ROW OCCURS 64 TIMES.
       10 L-K-TICK         BINARY-LONG.
       10 L-K-KEY          BINARY-LONG.
       10 L-K-KIND         BINARY-LONG.
 01 L-TICKS                BINARY-LONG.
 01 L-TRACK.
    05 L-TRACK-COUNT       BINARY-LONG.
    05 L-TRACK-ROW OCCURS 400 TIMES.
       10 L-T-X            FLOAT-LONG.
       10 L-T-Y            FLOAT-LONG.
       10 L-T-Z            FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-KEYS L-TICKS L-TRACK.
     MOVE 0 TO L-TRACK-COUNT
     IF L-TICKS > 400
         DISPLAY "TEST keys run FAIL expected=at most 400 ticks observed=more"
         GOBACK
     END-IF
     PERFORM VARYING WS-TICK FROM 1 BY 1 UNTIL WS-TICK > L-TICKS
         INITIALIZE WS-EVENTS
         MOVE 0 TO WS-EVENT-COUNT
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > L-KEY-COUNT
             IF L-K-TICK(WS-I) = WS-TICK
                 IF WS-EVENT-COUNT >= 8
                     DISPLAY "TEST keys run FAIL expected=at most 8 rows of one tick observed=more"
                     GOBACK
                 END-IF
                 ADD 1 TO WS-EVENT-COUNT
                 MOVE L-K-KIND(WS-I) TO WS-KIND(WS-EVENT-COUNT)
                 MOVE L-K-KEY(WS-I) TO WS-A(WS-EVENT-COUNT)
             END-IF
         END-PERFORM
         EVALUATE WS-EVENT-COUNT
             WHEN 0
                 CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
             WHEN 1
                 MOVE WS-A(1) TO WS-KEY
                 MOVE WS-KIND(1) TO WS-DOWN-UP
                 CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN-UP
             WHEN OTHER
                 CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-EVENTS WS-EVENT-COUNT WS-MS
         END-EVALUATE
         ADD 1 TO L-TRACK-COUNT
         MOVE PL-X TO L-T-X(L-TRACK-COUNT)
         MOVE PL-Y TO L-T-Y(L-TRACK-COUNT)
         MOVE PL-Z TO L-T-Z(L-TRACK-COUNT)
     END-PERFORM
     GOBACK.
 END PROGRAM TEST-KEYS-RUN.
