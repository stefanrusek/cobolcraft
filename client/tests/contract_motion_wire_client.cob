*> Contract test of the player motion wire seam, client side (specs/003-vanilla-movement/contracts/player-motion-wire.md section 2).
*> Row Move Player 0x1E to 0x21 (docs/protocol/05c 0x1E to 0x21, MoveFlags): the flags 0x01 on ground and 0x02 horizontal
*> collision of each variant equal the fixtures; in play a Player at rest sends a position on the twentieth tick without one.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOTION-WIRE-CLIENT.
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
 01 WS-PATH                PIC X(256).
 01 WS-SERVER              BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-TEXT                PIC X(1024).
 01 WS-ALL                 PIC X(1024).
 01 WS-PTR                 BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-FOUR                BINARY-LONG VALUE 4.
 01 WS-KEY                 BINARY-LONG.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-UP                  BINARY-LONG VALUE CC-EV-KEY-UP.
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "NET-BUFFERS-INIT" USING CLIENT-STATE WS-CONN
     MOVE PH-PLAY TO CN-PHASE(WS-CONN)
     MOVE 5.25 TO PL-X PL-SENT-X
     MOVE 54.5 TO PL-Y
     MOVE 54 TO PL-SENT-Y
     MOVE 8.5 TO PL-Z PL-SENT-Z
     MOVE 0 TO PL-ON-GROUND PL-SENT-FLAGS PL-SENT-TICKS
     MOVE 1 TO PL-HCOLL
     PERFORM SEND-ONE
     MOVE "contract motion wire client: Move Player Pos in the air against a wall has flags 0x02 (play-c2s-1e-move-player-pos-collision.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-1e-move-player-pos-collision.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 54 TO PL-SENT-Y
     MOVE 45 TO PL-YAW
     MOVE 30 TO PL-PITCH
     PERFORM SEND-ONE
     MOVE "contract motion wire client: Move Player Pos Rot in the air against a wall (play-c2s-1f-move-player-pos-rot-collision.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-1f-move-player-pos-rot-collision.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 0 TO PL-SENT-YAW
     MOVE 1 TO PL-ON-GROUND
     PERFORM SEND-ONE
     MOVE "contract motion wire client: Move Player Rot on the ground against a wall has flags 0x03 (play-c2s-20-move-player-rot-collision.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-20-move-player-rot-collision.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
     MOVE 1 TO PL-SENT-FLAGS
     PERFORM SEND-ONE
     MOVE "contract motion wire client: Status Only on a changed flag (play-c2s-21-move-player-status-only.hex)" TO TL-CASE
     MOVE "contract/fixtures/wire/play-c2s-21-move-player-status-only.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT
*>   In play: once a tick, the position again on the twentieth call without one, before Client Tick End.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FOUR
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE 0 TO PL-SENT-TICKS
     MOVE SPACES TO WS-ALL
     MOVE 1 TO WS-PTR
     PERFORM 19 TIMES
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
         STRING FUNCTION TRIM(WS-TEXT) " " DELIMITED BY SIZE INTO WS-ALL WITH POINTER WS-PTR
     END-PERFORM
     MOVE "contract motion wire client: a Player at rest sends only Client Tick End for nineteen ticks" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d 0d" TO TL-EXPECTED
     MOVE WS-ALL TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: the twentieth tick sends Move Player Pos before Client Tick End" TO TL-CASE
     MOVE "1e 0d" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Row Player Input 0x2B (53 section 10.1; 05c 0x2B): the shift bit on change, before the position of the same tick.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FOUR
     MOVE CC-KEY-W TO WS-KEY
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     CALL "TEST-TICKS" USING CLIENT-STATE WS-FOUR
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: shift pressed while walking: Player Input before Move Player Pos and Client Tick End" TO TL-CASE
     MOVE "2b 1e 0d" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     CALL "TEST-SERVER-READ" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: shift still held: no Player Input" TO TL-CASE
     MOVE "1e 0d" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-UP
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: shift released: Player Input with no flag (play-c2s-2b-player-input-none.hex: 2b 00)" TO TL-CASE
     MOVE "2b00" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     CALL "TEST-SERVER-READ-HEX" USING WS-SERVER WS-TEXT WS-THRESHOLD
     MOVE "contract motion wire client: shift pressed: Player Input with the shift flag (play-c2s-2b-player-input-shift.hex: 2b 20)" TO TL-CASE
     MOVE "2b20" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SEND-ONE.
     CALL "TEST-CLEAR-SENT" USING CLIENT-STATE WS-CONN
     CALL "CLP-MOVE-SEND" USING CLIENT-STATE WS-CONN
     CALL "TEST-SENT" USING CLIENT-STATE WS-CONN WS-INDEX PB-BUFFER WS-FOUND.
 END PROGRAM CONTRACT-MOTION-WIRE-CLIENT.
 COPY CLTEST.
