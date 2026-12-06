*> Paragraphs of the tick-by-tick acceptance tests of feature 003, user story 1 (test infrastructure; data in F3TICKWS.cpy). COPY
*> it as the last paragraphs of the test program. The world is TEST-PLAY's: a floor of state 2 up to y 10, the player at
*> (0.5, 10, 0.5) facing +z. State 3 is the tests' second floor block; a test makes one of them ice with BSH-SLIP (thousandths).
*>   START-PLAY   TEST-PLAY and two ticks without a key (the second lands: on ground, supporting block).
*>   ONE-TICK     one client tick: the key event WS-FIRST-KEY / WS-FIRST-KIND with it when WS-FIRST-KIND is not 0 (then cleared).
*>   RUN-TICKS    WS-N ticks. RUN-LIST: one tick per value of WS-LIST ("-" without a check), the value of kind WS-KIND compared
*>                to 7 decimals (1 z displacement, 2 PL-VZ, 3 y displacement, 4 height over y 10, 5 x displacement).
*>   LAY-STRIP    state WS-BLOCK in the floor cells x -1 to 1, y 9, z WS-Z0 to WS-Z1.
 START-PLAY.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS
     MOVE 0 TO WS-TOTAL.

 ONE-TICK.
     MOVE PL-X TO WS-PREV-X
     MOVE PL-Y TO WS-PREV-Y
     MOVE PL-Z TO WS-PREV-Z
     IF WS-FIRST-KIND NOT = 0
         CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-FIRST-KEY WS-FIRST-KIND
         MOVE 0 TO WS-FIRST-KIND
     ELSE
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     END-IF
     COMPUTE WS-TOTAL = WS-TOTAL + PL-Z - WS-PREV-Z.

 RUN-TICKS.
     PERFORM WS-N TIMES
         PERFORM ONE-TICK
     END-PERFORM.

 RUN-LIST.
     MOVE 1 TO WS-PTR
     MOVE 0 TO WS-TICK
     PERFORM UNTIL WS-PTR > FUNCTION LENGTH(FUNCTION TRIM(WS-LIST))
         MOVE SPACES TO WS-TOKEN
         UNSTRING WS-LIST DELIMITED BY ALL SPACE INTO WS-TOKEN WITH POINTER WS-PTR
         PERFORM ONE-TICK
         ADD 1 TO WS-TICK
         MOVE WS-TICK TO WS-TICK-ED
         IF WS-TOKEN NOT = "-"
             COMPUTE WS-WANT = FUNCTION NUMVAL(WS-TOKEN)
             MOVE SPACES TO TL-CASE
             EVALUATE WS-KIND
                 WHEN 1
                     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
                     STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": z displacement" DELIMITED BY SIZE INTO TL-CASE
                 WHEN 2
                     MOVE PL-VZ TO WS-GOT
                     STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": stored vz" DELIMITED BY SIZE INTO TL-CASE
                 WHEN 3
                     COMPUTE WS-GOT = PL-Y - WS-PREV-Y
                     STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": y displacement" DELIMITED BY SIZE INTO TL-CASE
                 WHEN 4
                     COMPUTE WS-GOT = PL-Y - 10
                     STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": height" DELIMITED BY SIZE INTO TL-CASE
                 WHEN OTHER
                     COMPUTE WS-GOT = PL-X - WS-PREV-X
                     STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": x displacement" DELIMITED BY SIZE INTO TL-CASE
             END-EVALUATE
             PERFORM NEAR
         END-IF
     END-PERFORM.

 LAY-STRIP.
     MOVE 9 TO WS-BY
     PERFORM VARYING WS-BX FROM -1 BY 1 UNTIL WS-BX > 1
         PERFORM VARYING WS-BZ FROM WS-Z0 BY 1 UNTIL WS-BZ > WS-Z1
             CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BLOCK
         END-PERFORM
     END-PERFORM.

 NEAR.
     COMPUTE TL-EXPECTED-N ROUNDED = WS-WANT * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GOT * 10000000
     IF FUNCTION ABS(TL-EXPECTED-N - TL-OBSERVED-N) <= 1
         MOVE TL-EXPECTED-N TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N.

*> A total of displacements the document prints rounded, and a value derived here from printed ones: 5 decimals.
 NEAR5.
     COMPUTE TL-EXPECTED-N ROUNDED = WS-WANT * 100000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GOT * 100000
     PERFORM ASSERT-N.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
