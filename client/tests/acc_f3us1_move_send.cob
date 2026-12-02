*> Acceptance test of feature 003, user story 1 (specs/003-vanilla-movement/spec.md; contracts/player-motion-wire.md section 2,
*> row Move Player): the client picks the Move Player variant by docs/protocol/05c ("LocalPlayer.sendChanges") against the values
*> it last sent: a position when the squared distance from the last sent position is above 4.0E-8 or on the twentieth call
*> without one, a rotation on a difference, Status Only on a changed flag; a move far from the origin is sent (research R2, gap K10).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-MOVE-SEND.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-INDEX               BINARY-LONG VALUE 1.
 01 WS-FOUND               BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-PATH                PIC X(256).
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "NET-BUFFERS-INIT" USING CLIENT-STATE WS-CONN
     MOVE PH-PLAY TO CN-PHASE(WS-CONN)
     MOVE 5.2501 TO PL-X
     MOVE 5.25 TO PL-SENT-X
     MOVE 54 TO PL-Y PL-SENT-Y
     MOVE 8.5 TO PL-Z PL-SENT-Z
     MOVE 1 TO PL-ON-GROUND PL-SENT-FLAGS
     MOVE 0 TO PL-SENT-TICKS
     PERFORM SEND-ONE
     MOVE "acceptance US1 move send: Given a position 0.0001 from the last sent one, When the tick sends, Then nothing is sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "acceptance US1 move send: Then the reminder counter is 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-SENT-TICKS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 5.25 TO PL-X
     MOVE 5.2497 TO PL-SENT-X
     PERFORM SEND-ONE
     MOVE "acceptance US1 move send: Given a position 0.0003 from the last sent one, Then Move Player Pos is sent (play-c2s-1e-move-player-pos.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-1e-move-player-pos.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE "acceptance US1 move send: Then the sent position zeroes the reminder counter" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PL-SENT-TICKS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO WS-COUNT
     PERFORM 19 TIMES
         PERFORM SEND-ONE
         ADD WS-FOUND TO WS-COUNT
     END-PERFORM
     MOVE "acceptance US1 move send: Given a Player at rest, When nineteen ticks send, Then nothing is sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM SEND-ONE
     MOVE "acceptance US1 move send: Then the twentieth call sends Move Player Pos (play-c2s-1e-move-player-pos.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-1e-move-player-pos.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
*>   Far from the origin (research R2, gap K10): 0.0005 at coordinate 10000.5.
     MOVE 10000.5 TO PL-SENT-X
     MOVE 10000.5005 TO PL-X
     PERFORM SEND-ONE
     MOVE 0 TO WS-ID
     IF WS-FOUND = 1
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
     END-IF
     MOVE "acceptance US1 move send: Given x 10000.5 last sent, When the Player moves 0.0005, Then Move Player Pos (30) is sent" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     MOVE WS-ID TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 5.25 TO PL-X PL-SENT-X
     MOVE 45 TO PL-YAW
     MOVE 30 TO PL-PITCH
     PERFORM SEND-ONE
     MOVE "acceptance US1 move send: Given a rotation that differs, Then Move Player Rot is sent (play-c2s-20-move-player-rot.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-20-move-player-rot.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 5.2497 TO PL-SENT-X
     MOVE 0 TO PL-SENT-YAW
     PERFORM SEND-ONE
     MOVE "acceptance US1 move send: Given position and rotation due, Then Move Player Pos Rot is sent (play-c2s-1f-move-player-pos-rot.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-1f-move-player-pos-rot.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 1 TO PL-HCOLL
     PERFORM SEND-ONE
     MOVE "acceptance US1 move send: Given only the horizontal-collision flag changed, Then Status Only is sent (play-c2s-21-move-player-status-only.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-21-move-player-status-only.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     PERFORM SEND-ONE
     MOVE "acceptance US1 move send: Given nothing changed, Then nothing is sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 SEND-ONE.
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     CALL "CLP-MOVE-SEND" USING CLIENT-STATE WS-CONN
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-F3US1-MOVE-SEND.
 COPY CLTEST.
