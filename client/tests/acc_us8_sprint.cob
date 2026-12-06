*> Acceptance test of US8-2, the client half (client-surface section 3 "Run (sprint)"; docs/protocol/59 section 5 for the rules,
*> sections 4.1 and 7.2 for the speeds: ground acceleration 0.098 walking and 0.1274 sprinting, 0.546 kept a tick;
*> docs/protocol/09-cobolcraft-profile.md section 3.3 Player Command 0x2A actions 1 START_SPRINTING and 2 STOP_SPRINTING, entity id
*> the player's own, data 0): holding Left Control while moving forward sends start sprinting and moves at the sprint speed;
*> stopping forward movement sends stop sprinting; releasing Left Control does not end the sprint (59 section 5.3 lists no such
*> stop). Left Control while walking back sends nothing. Expected positions: the sum of the ticks of 59 section 7.2 from z 0.5.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-US8-SPRINT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-TEXT                PIC X(1024).
 01 WS-CTRL                BINARY-LONG VALUE CC-KEY-LEFT-CONTROL.
 01 WS-W                   BINARY-LONG VALUE CC-KEY-W.
 01 WS-S                   BINARY-LONG VALUE CC-KEY-S.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-FOUR                BINARY-LONG VALUE 4.
 PROCEDURE DIVISION.
*>   Survival on the flat floor at (0.5, 10, 0.5) facing +Z; the player's entity id is 1.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO PL-ENTITY-ID
     CALL "TEST-STEP" USING CLIENT-STATE
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD

*>   Two ticks standing, Left Control down (one tick, standing), then W held for five ticks.
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TWO
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-CTRL WS-DOWN
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-W WS-DOWN
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FOUR
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     CALL "TEST-POSITION" USING CLIENT-STATE WS-TEXT
     MOVE "acceptance US8-2 client half: given Left Control held when W is held for five ticks "
         & "then Player Command start sprinting (entity 1) is sent once and the Player runs 1.082 "
         & "blocks (0.1274, 0.1970, 0.2349, 0.2557, 0.2670)" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "2a010100 0.5000/10.0000/1.5820" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-W WS-UP
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     CALL "TEST-POSITION" USING CLIENT-STATE WS-TEXT
     MOVE "acceptance US8-2 client half: when forward movement stops (W released, Left Control "
         & "still held) then Player Command stop sprinting is sent and the Player glides 0.1458"
         TO TL-CASE
     MOVE "2a010200 0.5000/10.0000/1.7278" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   W again (running one tick), then Left Control released: two more ticks running.
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-W WS-DOWN
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-CTRL WS-UP
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     CALL "TEST-POSITION" USING CLIENT-STATE WS-TEXT
     MOVE "acceptance US8-2 client half: when W is held again then start sprinting is sent; when "
         & "Left Control is released then nothing is sent and the Player runs on (59 section 5.3: "
         & "0.2070 + 0.2404 + 0.2587)" TO TL-CASE
     MOVE "2a010100 0.5000/10.0000/2.4338" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-W WS-UP
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     CALL "TEST-POSITION" USING CLIENT-STATE WS-TEXT
     MOVE "acceptance US8-2 client half: when W is released then stop sprinting is sent" TO TL-CASE
     MOVE "2a010200 0.5000/10.0000/2.5751" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-CTRL WS-DOWN
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-S WS-DOWN
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-S WS-UP
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-CTRL WS-UP
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     CALL "TEST-POSITION" USING CLIENT-STATE WS-TEXT
     MOVE "US8-2 client half: given Left Control held when the Player walks back (S) then nothing "
         & "is sent and they walk at the walking acceleration 0.098 (z 2.3593 after the glide)" TO TL-CASE
     MOVE "0.5000/10.0000/2.3593" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-US8-SPRINT.
 COPY CLTEST.
