*> Contract test, player motion packets, core side (specs/003-vanilla-movement/contracts/player-motion-wire.md section 4): the
*> core's builders equal the fixtures of contract/fixtures/wire, and the section 2 fixtures decode (PLAY-DECODE) to their stated
*> values. Rows already covered by WIREPLAY.cpy, WIREMOVE.cpy, WIREHUNGER.cpy, contract/cases/wire-core.tsv and
*> acc_f3us1_attributes are not repeated.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOTION-WIRE-CORE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY PROTO.
 COPY PLAYPKT.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-PATH                PIC X(256).
 01 WS-ID                  BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG.
 01 WS-VY                  FLOAT-LONG.
 01 WS-VZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT.
 01 WS-PITCH               FLOAT-SHORT.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-POWER               FLOAT-LONG.
 01 WS-NUM                 FLOAT-LONG.
 01 WS-DEN                 FLOAT-LONG.
 01 WS-COUNT               BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
*> The kind of an explosion that destroys blocks (EXPLODE-BUILD).
 01 WS-KIND                BINARY-LONG VALUE 0.
 01 WS-PACKET-ID           BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY

*>   Section 1: Player Position, re-sent for an unconfirmed teleport (59 section 13.2).
     MOVE 3 TO WS-ID
     MOVE 10.5 TO WS-X
     MOVE 64 TO WS-Y
     MOVE 20.5 TO WS-Z
     MOVE 0 TO WS-VX WS-VY WS-VZ WS-PITCH WS-FLAGS
     MOVE 90 TO WS-YAW
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PLAYER-POSITION-BUILD" USING WS-ID WS-X WS-Y WS-Z WS-VX WS-VY WS-VZ WS-YAW WS-PITCH WS-FLAGS PB-BUFFER
     MOVE "contract motion wire: Player Position re-sent for an unconfirmed teleport equals its fixture" TO TL-CASE
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-teleport.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT

*>   Section 1: Player Position, the lift by a growing block (59 section 13.6).
     MOVE 2 TO WS-ID
     MOVE 0 TO WS-X WS-Z WS-YAW
     MOVE 0.0625 TO WS-Y
     MOVE 511 TO WS-FLAGS
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PLAYER-POSITION-BUILD" USING WS-ID WS-X WS-Y WS-Z WS-VX WS-VY WS-VZ WS-YAW WS-PITCH WS-FLAGS PB-BUFFER
     MOVE "contract motion wire: Player Position of the lift by a growing block equals its fixture" TO TL-CASE
     MOVE "contract/fixtures/wire/play-s2c-49-player-position-lift.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT

*>   Section 1: Set Entity Motion to the player about itself (59 section 13.5, the worked mob hit).
     MOVE 1 TO WS-ID
     MOVE -0.2184 TO WS-VX
     MOVE 0.275184 TO WS-VY
     MOVE 0 TO WS-VZ
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PLAYER-VELOCITY-BUILD" USING WS-ID WS-VX WS-VY WS-VZ PB-BUFFER
     MOVE "contract motion wire: Set Entity Motion with the server velocity equals its fixture" TO TL-CASE
     MOVE "contract/fixtures/wire/play-s2c-67-set-entity-motion-player.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT

*>   Section 1: Explode with the knockback (59 section 13.5, the worked explosion).
     MOVE 0 TO WS-X WS-Y WS-Z
     MOVE 4 TO WS-POWER
*>   The nearest doubles of the decimal values: the quotient of two exact doubles (a MOVE of the literal is one unit in the
*>   last place off).
     MOVE 463435 TO WS-NUM
     MOVE 1000000 TO WS-DEN
     COMPUTE WS-VX = WS-NUM / WS-DEN
     MOVE 1876912 TO WS-NUM
     MOVE 10000000 TO WS-DEN
     COMPUTE WS-VY = WS-NUM / WS-DEN
     MOVE 0 TO WS-VZ
     CALL "PB-RESET" USING PB-BUFFER
     CALL "EXPLODE-BUILD" USING WS-X WS-Y WS-Z WS-POWER WS-COUNT WS-ONE WS-VX WS-VY WS-VZ WS-KIND PB-BUFFER
     MOVE "contract motion wire: Explode with a knockback equals its fixture" TO TL-CASE
     MOVE "contract/fixtures/wire/play-s2c-24-explode-knockback.hex" TO WS-PATH
     CALL "TEST-SAME-AS-FIXTURE" USING PB-BUFFER WS-PATH TESTLIB-ASSERT

*>   Section 2: Player Input, Move Player with the horizontal collision flag.
     MOVE "contract/fixtures/wire/play-c2s-2b-player-input-shift.hex" TO WS-PATH
     PERFORM DECODE-FIXTURE
     MOVE "contract motion wire: Player Input with shift decodes to the flags 0x20" TO TL-CASE
     MOVE 32 TO TL-EXPECTED-N
     MOVE PSB-FLAGS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract/fixtures/wire/play-c2s-2b-player-input-none.hex" TO WS-PATH
     PERFORM DECODE-FIXTURE
     MOVE "contract motion wire: Player Input with no key decodes to the flags 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PSB-FLAGS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract/fixtures/wire/play-c2s-1e-move-player-pos-collision.hex" TO WS-PATH
     PERFORM DECODE-FIXTURE
     MOVE "contract motion wire: Move Player Pos with a collision decodes to the packet id 30" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     MOVE WS-PACKET-ID TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion wire: Move Player Pos with a collision decodes to x 5.25" TO TL-CASE
     MOVE 525 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PSB-X * 100
     PERFORM ASSERT-N
     MOVE "contract motion wire: Move Player Pos with a collision decodes to y 54.5" TO TL-CASE
     MOVE 5450 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PSB-Y * 100
     PERFORM ASSERT-N
     MOVE "contract motion wire: Move Player Pos with a collision decodes to the flags 0x02" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE PSB-FLAGS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract/fixtures/wire/play-c2s-1f-move-player-pos-rot-collision.hex" TO WS-PATH
     PERFORM DECODE-FIXTURE
     MOVE "contract motion wire: Move Player Pos Rot with a collision decodes to z 8.5" TO TL-CASE
     MOVE 850 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PSB-Z * 100
     PERFORM ASSERT-N
     MOVE "contract motion wire: Move Player Pos Rot with a collision decodes to yaw 45" TO TL-CASE
     MOVE 45 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PSB-YAW
     PERFORM ASSERT-N
     MOVE "contract motion wire: Move Player Pos Rot with a collision decodes to the flags 0x02" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE PSB-FLAGS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract/fixtures/wire/play-c2s-20-move-player-rot-collision.hex" TO WS-PATH
     PERFORM DECODE-FIXTURE
     MOVE "contract motion wire: Move Player Rot with a collision decodes to pitch 30" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PSB-PITCH
     PERFORM ASSERT-N
     MOVE "contract motion wire: Move Player Rot on the ground with a collision decodes to the flags 0x03" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE PSB-FLAGS TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 DECODE-FIXTURE.
     CALL "TEST-LOAD-HEX" USING WS-PATH PB-BUFFER
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PLAY-DECODE" USING WS-PACKET-ID PB-BUFFER PLAY-SERVERBOUND WS-OUTCOME.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM CONTRACT-MOTION-WIRE-CORE.
 COPY CORETEST.
