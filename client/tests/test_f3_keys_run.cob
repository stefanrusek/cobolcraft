*> Test of the key sequence driver of the movement tests (TEST-KEYS-RUN in client/tests/CLMOVE.cpy; specs/003-vanilla-movement
*> plan "Infrastructure setup"): a table of (tick, key code, down or up) rows is played through TEST-KEY-TICK and TEST-TICKS, one
*> client tick per step, and the Player's position after every tick comes back in a table. The world is that of TEST-PLAY
*> (the Player at (0.5, 10, 0.5) facing +Z). The cases assert what the driver does, not a movement value.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-KEYS-RUN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-SERVER               BINARY-LONG.
 01 WS-KEYS.
    05 WS-KEY-COUNT         BINARY-LONG.
    05 WS-KEY-ROW OCCURS 64 TIMES.
       10 WS-K-TICK         BINARY-LONG.
       10 WS-K-KEY          BINARY-LONG.
       10 WS-K-KIND         BINARY-LONG.
 01 WS-TICKS                BINARY-LONG.
 01 WS-TRACK.
    05 WS-TRACK-COUNT       BINARY-LONG.
    05 WS-TRACK-ROW OCCURS 400 TIMES.
       10 WS-T-X            FLOAT-LONG.
       10 WS-T-Y            FLOAT-LONG.
       10 WS-T-Z            FLOAT-LONG.
 01 WS-I                    BINARY-LONG.
 01 WS-OK                   BINARY-LONG.
 01 WS-START-X              FLOAT-LONG.
 01 WS-START-Z              FLOAT-LONG.
 01 WS-DIFF                 FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE PL-X TO WS-START-X
     MOVE PL-Z TO WS-START-Z
*>   W goes down in tick 3 and up in tick 6; 10 ticks are played.
     MOVE 2 TO WS-KEY-COUNT
     MOVE 3 TO WS-K-TICK(1)
     MOVE CC-KEY-W TO WS-K-KEY(1)
     MOVE CC-EV-KEY-DOWN TO WS-K-KIND(1)
     MOVE 6 TO WS-K-TICK(2)
     MOVE CC-KEY-W TO WS-K-KEY(2)
     MOVE CC-EV-KEY-UP TO WS-K-KIND(2)
     MOVE 10 TO WS-TICKS
     MOVE 0 TO WS-TRACK-COUNT
     CALL "TEST-KEYS-RUN" USING CLIENT-STATE WS-KEYS WS-TICKS WS-TRACK
     MOVE "keys run: 10 ticks give 10 positions" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     MOVE WS-TRACK-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO WS-OK
     IF WS-TRACK-COUNT = 10
         COMPUTE WS-DIFF = FUNCTION ABS(WS-T-Z(1) - WS-START-Z) + FUNCTION ABS(WS-T-Z(2) - WS-START-Z)
             + FUNCTION ABS(WS-T-X(2) - WS-START-X)
         IF WS-DIFF < 0.000001
             MOVE 1 TO WS-OK
         END-IF
     END-IF
     MOVE "keys run: before the first row's tick the Player has not moved (ticks 1 and 2)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-OK TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO WS-OK
     IF WS-TRACK-COUNT = 10
         IF WS-T-Z(3) - WS-START-Z > 0.000001 AND WS-T-Z(4) - WS-T-Z(3) > 0.000001 AND WS-T-Z(5) - WS-T-Z(4) > 0.000001
             MOVE 1 TO WS-OK
         END-IF
     END-IF
     MOVE "keys run: the key acts in the tick of its row and while it is held (z grows in ticks 3, 4 and 5)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-OK TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO WS-OK
     IF WS-TRACK-COUNT = 10
         COMPUTE WS-DIFF = FUNCTION ABS(WS-T-X(10) - PL-X) + FUNCTION ABS(WS-T-Y(10) - PL-Y) + FUNCTION ABS(WS-T-Z(10) - PL-Z)
         IF WS-DIFF < 0.000001
             MOVE 1 TO WS-OK
         END-IF
     END-IF
     MOVE "keys run: the last position of the table is where the Player is" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-OK TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "keys run: the key released by a row is up afterwards" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE IN-KEY-DOWN(CC-KEY-W + 1) TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   Two rows of one tick both act in that tick: W and D down in tick 1, 2 ticks.
     MOVE PL-X TO WS-START-X
     MOVE PL-Z TO WS-START-Z
     MOVE 2 TO WS-KEY-COUNT
     MOVE 1 TO WS-K-TICK(1) WS-K-TICK(2)
     MOVE CC-KEY-W TO WS-K-KEY(1)
     MOVE CC-KEY-D TO WS-K-KEY(2)
     MOVE CC-EV-KEY-DOWN TO WS-K-KIND(1) WS-K-KIND(2)
     MOVE 2 TO WS-TICKS
     MOVE 0 TO WS-TRACK-COUNT
     CALL "TEST-KEYS-RUN" USING CLIENT-STATE WS-KEYS WS-TICKS WS-TRACK
     MOVE 0 TO WS-OK
     IF WS-TRACK-COUNT = 2
         IF FUNCTION ABS(WS-T-X(1) - WS-START-X) > 0.000001 AND FUNCTION ABS(WS-T-Z(1) - WS-START-Z) > 0.000001
             MOVE 1 TO WS-OK
         END-IF
     END-IF
     MOVE "keys run: two rows of one tick both act in that tick (x and z change in tick 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-OK TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-F3-KEYS-RUN.
 COPY CLTEST.
 COPY TESTSTATE.
 COPY CLMOVE.
