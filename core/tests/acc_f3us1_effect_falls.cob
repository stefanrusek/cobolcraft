*> Acceptance test, US1-19 (specs/003-vanilla-movement/spec.md US1 scenario 19; tasks T210): the fall damage of a player under
*> Jump Boost (the safe fall distance attribute, docs/protocol/59 sections 11.2 and 12.4), under Slow Falling and under Levitation
*> (59 section 12.2: the server fall distance is 0 before every move, so a landing counts only the last move), and after each
*> effect ends. Alice (survival, health 30) falls in the column (20, y, 20) onto stone in the cell (20, 100, 20), as in
*> acc_f3us1_fall_damage: an upward packet to y 111 resets the distance, then packets to y 106, to y 101 + WS-LAST and to y 101
*> with the ground flag. Without an effect the distance at the landing is 10 and the damage floor(10.000001 - 3) = 7.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-EFFECT-FALLS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY PLMOTION.
 COPY CTBSHAPE.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG VALUE 20.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG VALUE 20.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-TAG                 PIC X(112).
 01 WS-STATE               BINARY-LONG.
 01 WS-MOVE                BINARY-LONG VALUE 30.
 01 WS-FX                  FLOAT-LONG VALUE 20.5.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG VALUE 20.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-LAST                FLOAT-LONG VALUE 0.5.
 01 WS-EFFECT              BINARY-LONG.
 01 WS-AMP                 BINARY-LONG.
 01 WS-DUR                 BINARY-LONG VALUE 6000.
 01 WS-EFLAGS              BINARY-LONG VALUE 6.
 01 WS-TEXT                PIC X(4096).
 01 WS-ONE                 BINARY-LONG VALUE 1.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     CALL "TEST-STANDARD-TABLES"
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "ladder" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE "stone" TO WS-KEY
     MOVE 99 TO WS-CY
     PERFORM PLACE-AT
     MOVE 100 TO WS-CY
     PERFORM PLACE-AT
     MOVE "air" TO WS-KEY
     PERFORM VARYING WS-CY FROM 101 BY 1 UNTIL WS-CY > 112
         PERFORM PLACE-AT
     END-PERFORM

     MOVE "acceptance US1-19 given no effect when the player falls 10 blocks then the damage is floor(10.000001 - 3) = 7" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     PERFORM FALL-CASE
     MOVE 7 TO WS-EFFECT
     MOVE 1 TO WS-AMP
     CALL "EFFECT-ADD" USING WS-ROW WS-EFFECT WS-AMP WS-DUR WS-EFLAGS
     MOVE "acceptance US1-19 given Jump Boost II when the player falls 10 blocks then the safe fall distance is 5: damage 5 (59 11.2, 12.4)" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     PERFORM FALL-CASE
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE 0 TO WS-AMP
     CALL "EFFECT-ADD" USING WS-ROW WS-EFFECT WS-AMP WS-DUR WS-EFLAGS
     MOVE "acceptance US1-19 given Jump Boost I when the player falls 10 blocks then the damage is 6" TO TL-CASE
     MOVE 6 TO TL-EXPECTED-N
     PERFORM FALL-CASE
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE "acceptance US1-19 given Jump Boost ended when the player falls 10 blocks then the damage is 7 again" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     PERFORM FALL-CASE

     MOVE 27 TO WS-EFFECT
     CALL "EFFECT-ADD" USING WS-ROW WS-EFFECT WS-AMP WS-DUR WS-EFLAGS
     MOVE "acceptance US1-19 given Slow Falling when the player lands after 10 blocks then only the last move of 0.5 counts: no damage (59 12.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM FALL-CASE
     MOVE 4.5 TO WS-LAST
     MOVE "acceptance US1-19 given Slow Falling when the last move is 4.5 blocks then the damage is floor(4.500001 - 3) = 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM FALL-CASE
     MOVE 0.5 TO WS-LAST
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE "acceptance US1-19 given Slow Falling ended when the player falls 10 blocks then the damage is 7 again" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     PERFORM FALL-CASE

     MOVE 24 TO WS-EFFECT
     CALL "EFFECT-ADD" USING WS-ROW WS-EFFECT WS-AMP WS-DUR WS-EFLAGS
     MOVE "acceptance US1-19 given Levitation when the player lands after 10 blocks then only the last move counts: no damage (59 12.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM FALL-CASE
     MOVE "acceptance US1-19 given Levitation when a packet moves the player down then the distance before it was 0" TO TL-CASE
     MOVE 0 TO WS-FLAGS
     MOVE 111 TO WS-FY
     PERFORM SEND-TICK
     MOVE 108 TO WS-FY
     PERFORM SEND-TICK
     MOVE 106 TO WS-FY
     PERFORM SEND-MOVE
     MOVE 2000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-FALL-DISTANCE(WS-ROW) * 1000
     PERFORM ASSERT-N
     CALL "EFFECT-REMOVE" USING WS-ROW WS-EFFECT
     MOVE "acceptance US1-19 given Levitation ended when the player falls 10 blocks then the damage is 7 again" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     PERFORM FALL-CASE
     STOP RUN.

 FALL-CASE.
     MOVE 30 TO PL-HEALTH(WS-ROW)
     MOVE 0 TO PL-HURT-COOLDOWN(WS-ROW)
     MOVE 0 TO WS-FLAGS
     MOVE 110 TO WS-FY
     PERFORM SEND-TICK
     MOVE 111 TO WS-FY
     PERFORM SEND-TICK
     MOVE 106 TO WS-FY
     PERFORM SEND-TICK
     COMPUTE WS-FY = 101 + WS-LAST
     PERFORM SEND-TICK
     MOVE 101 TO WS-FY
     MOVE 1 TO WS-FLAGS
     PERFORM SEND-MOVE
     COMPUTE TL-OBSERVED-N ROUNDED = 30 - PL-HEALTH(WS-ROW)
     PERFORM ASSERT-N
     CALL "TEST-DRAIN-HEALTH" USING WS-ALICE WS-TEXT.

*> One Move Player packet and the server tick that follows it (a client sends one a tick): the resets of 59 section 12.2 at the
*> player's position are the server's own movement tick's (59 section 12.1).
 SEND-TICK.
     PERFORM SEND-MOVE
     CALL "TEST-TICKS" USING WS-ONE.

 SEND-MOVE.
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS.

 PLACE-AT.
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STATE.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-F3US1-EFFECT-FALLS.

 COPY CORETEST.
 COPY TESTSTATE.
