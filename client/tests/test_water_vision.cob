*> Implementation test of the local player's water vision (client/src/water-vision.cob; docs/protocol/12-client-rendering.md
*> section 3.3b): the counter of 0 to 600 that WATER-VISION-TICK moves once per client tick by the eye flag of the tick (plus 1
*> with the eyes in water, plus 10 for a spectator, minus 10 with the eyes out), the value WATER-VISION reads from it (0 with the
*> eyes out, 0.6 x a + 0.39999998 x b, 1 from 600), and its restart at 0 for a new player entity (DIMENSION-ENTER: Login, Respawn).
*> The expected values are the worked values of section 3.3b.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-WATER-VISION.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-V                   FLOAT-LONG.
 01 WS-E                   PIC 9.9999.
 01 WS-T                   PIC ZZ9.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-DONE                BINARY-LONG.
 01 WS-ROWS.
    05 FILLER              PIC X(10) VALUE "0010.0060".
    05 FILLER              PIC X(10) VALUE "0100.0600".
    05 FILLER              PIC X(10) VALUE "0410.2460".
    05 FILLER              PIC X(10) VALUE "0420.2520".
    05 FILLER              PIC X(10) VALUE "0500.3000".
    05 FILLER              PIC X(10) VALUE "1000.6000".
    05 FILLER              PIC X(10) VALUE "1500.6400".
    05 FILLER              PIC X(10) VALUE "2000.6800".
    05 FILLER              PIC X(10) VALUE "3500.8000".
    05 FILLER              PIC X(10) VALUE "5990.9992".
    05 FILLER              PIC X(10) VALUE "6001.0000".
    05 FILLER              PIC X(10) VALUE "7001.0000".
 01 FILLER REDEFINES WS-ROWS.
    05 WS-ROW OCCURS 12 TIMES.
       10 WS-ROW-TICKS     PIC 9(3).
       10 WS-ROW-VALUE     PIC X(6).
       10 FILLER           PIC X.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 0 TO PL-EYES-WATER
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: a new player has water vision 0" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.0000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "WATER-VISION-TICK" USING CLIENT-STATE
     CALL "WATER-VISION-TICK" USING CLIENT-STATE
     MOVE 1 TO PL-EYES-WATER
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: ticks with the eyes out of water and the counter at 0 change nothing (the value read with the eyes in water is still 0)" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.0000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The worked values: ticks with the eyes in water, from 0, not a spectator.
     MOVE 0 TO WS-DONE
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
         PERFORM UNTIL WS-DONE >= WS-ROW-TICKS(WS-I)
             CALL "WATER-VISION-TICK" USING CLIENT-STATE
             ADD 1 TO WS-DONE
         END-PERFORM
         CALL "WATER-VISION" USING CLIENT-STATE WS-V
         MOVE WS-ROW-TICKS(WS-I) TO WS-T
         MOVE SPACES TO TL-CASE
         STRING "water vision: after " WS-T " ticks with the eyes in water the value is " WS-ROW-VALUE(WS-I) DELIMITED BY SIZE INTO TL-CASE
         PERFORM VALUE-TEXT
         MOVE WS-ROW-VALUE(WS-I) TO TL-EXPECTED
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM

*>   Leaving the water at counter 600: the value read is 0 at once, the counter drains 10 a tick.
     MOVE 0 TO PL-EYES-WATER
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: with the eyes out of water the value read is 0 at once, whatever the counter holds" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.0000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 25 TIMES
         CALL "WATER-VISION-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE 1 TO PL-EYES-WATER
     CALL "WATER-VISION-TICK" USING CLIENT-STATE
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: 25 ticks out from counter 600 leave 350; the first tick back in water reads the value of counter 351, 0.8008" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.8008" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-EYES-WATER
     PERFORM 60 TIMES
         CALL "WATER-VISION-TICK" USING CLIENT-STATE
     END-PERFORM
     MOVE 1 TO PL-EYES-WATER
     CALL "WATER-VISION-TICK" USING CLIENT-STATE
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: after 60 ticks out the counter is 0 (never below); the first tick back in water reads the value of counter 1, 0.0060" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.0060" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A spectator's counter moves 10 a tick (from 0: one tick out takes the counter 1 of above to 0): 0.6 after 10 ticks, 1 after 60.
     MOVE 0 TO PL-EYES-WATER
     CALL "WATER-VISION-TICK" USING CLIENT-STATE
     MOVE 1 TO PL-EYES-WATER
     MOVE 3 TO PL-MODE
     PERFORM 10 TIMES
         CALL "WATER-VISION-TICK" USING CLIENT-STATE
     END-PERFORM
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: a spectator has 0.6000 after 10 ticks with the eyes in water" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.6000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 10 TIMES
         CALL "WATER-VISION-TICK" USING CLIENT-STATE
     END-PERFORM
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: a spectator has 0.6800 after 20 ticks" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.6800" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 45 TIMES
         CALL "WATER-VISION-TICK" USING CLIENT-STATE
     END-PERFORM
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: a spectator has 1.0000 after 60 ticks and more (the counter stops at 600)" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "1.0000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-EYES-WATER
     CALL "WATER-VISION-TICK" USING CLIENT-STATE
     MOVE 1 TO PL-EYES-WATER
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: one tick out from the stopped counter leaves 590 (0.9920): it never passed 600" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.9920" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A new player entity (Login, Respawn) starts at 0.
     CALL "DIMENSION-ENTER" USING CLIENT-STATE
     MOVE 1 TO PL-EYES-WATER
     CALL "WATER-VISION" USING CLIENT-STATE WS-V
     MOVE "water vision: entering a dimension (Login, Respawn: a new player entity) restarts the counter at 0" TO TL-CASE
     PERFORM VALUE-TEXT
     MOVE "0.0000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 VALUE-TEXT.
     COMPUTE WS-E ROUNDED = WS-V
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-E TO TL-OBSERVED
     MOVE "T" TO TL-MODE.
 END PROGRAM TEST-WATER-VISION.
 COPY CLTEST.
