*> Acceptance test of CC-0105 (docs/protocol/44-8 sections 15.7, 15.11.1, 15.11.2, 15.11.5 and 15.11.7): the client keeps a body yaw per living entity of a
*> standard world and draws the model at it. Add Entity's head yaw is the head and the body yaw; Rotate Head turns the head only; a standing mob's body follows
*> its head after the head was still for more than 10 ticks, over 10 ticks; a moving mob's body is its entity yaw; a player's body turns three tenths of the
*> way a tick and stays within 50 degrees of the yaw. What a frame draws is read the way the frame builds its meshes: SMOOTH-ENTITIES 1 puts the drawn state of
*> the partial tick into the row (the models read EN-YAW as the body), SMOOTH-ENTITIES 0 puts the tick's own back. The expected values are worked from the
*> documents: the idealised client example of 15.11.5 (cow), cases 1 and 2 of 15.11.2, steps 1 to 4 of 15.7 (player).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0105-BODY-YAW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY PROTO.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-KEY                 PIC X(112).
 01 WS-TYPE                BINARY-LONG.
 01 WS-ROW-AREA            PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-UUID                PIC X(16) VALUE LOW-VALUES.
 01 WS-ID                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-X                   FLOAT-LONG VALUE 0.5.
 01 WS-Y                   FLOAT-LONG VALUE 10.
 01 WS-Z                   FLOAT-LONG.
 01 WS-V0                  FLOAT-LONG VALUE 0.
 01 WS-V1                  FLOAT-LONG VALUE 0.
 01 WS-V2                  FLOAT-LONG VALUE 0.
 01 WS-A0                  FLOAT-SHORT VALUE 0.
 01 WS-AYAW                FLOAT-SHORT.
 01 WS-AHEAD               FLOAT-SHORT.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-SIX                 BINARY-LONG VALUE 6.
 01 WS-DX                  BINARY-LONG.
 01 WS-PACKET              BINARY-LONG.
 01 WS-MODE                BINARY-LONG.
 01 WS-BODY                FLOAT-LONG.
 01 WS-HEAD                FLOAT-LONG.
 01 WS-TICK-YAW            FLOAT-LONG.
 01 WS-SCALE               BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-E                   PIC -(6)9.
 01 WS-BODIES              PIC X(200).
 01 WS-HEADS               PIC X(200).
 01 WS-BP                  BINARY-LONG.
 01 WS-HP                  BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE 1 TO CL-INTERP
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     MOVE "T" TO TL-MODE

*>   15.11.5: Add Entity with yaw 45 and head yaw 90.
     MOVE "cow" TO WS-KEY
     MOVE 302 TO WS-ID
     MOVE 11.5 TO WS-Z
     MOVE 45 TO WS-AYAW
     MOVE 90 TO WS-AHEAD
     PERFORM ADD-ENTITY
     MOVE 10 TO WS-SCALE
     PERFORM START-LISTS
     MOVE 1 TO CL-PARTIAL
     PERFORM NOTE-DRAWN
     MOVE 0.5 TO CL-PARTIAL
     PERFORM NOTE-DRAWN
     MOVE "acceptance CC-0105-1 Given Add Entity of a cow with yaw 45 and head yaw 90, When it is drawn at partial 1 and 0.5, Then its body is at 90 (the head yaw, 15.11.5; body in 1/10 degree per frame)" TO TL-CASE
     MOVE "900 900" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.11.5, the idealised client example: a standing cow, every yaw 0, one Rotate Head of 90 degrees.
     MOVE 300 TO WS-ID
     MOVE 5.5 TO WS-Z
     MOVE 0 TO WS-AYAW WS-AHEAD
     PERFORM ADD-ENTITY
     MOVE 90 TO WS-AHEAD
     PERFORM ROTATE-HEAD
     PERFORM START-LISTS
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 3
         PERFORM TICK-AND-NOTE
     END-PERFORM
     MOVE "acceptance CC-0105-2 Given a standing cow and Rotate Head 90, When 3 ticks are drawn, Then the head is at 30, 60, 90 (1/10 degree per tick)" TO TL-CASE
     MOVE "300 600 900" TO TL-EXPECTED
     MOVE WS-HEADS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0105-2 Given that Rotate Head, When the 3 ticks are drawn, Then the body stays at 0 and is dragged to 15, 75 from the head (15.11.2 case 2; 1/10 degree per tick)" TO TL-CASE
     MOVE "0 0 150" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM START-LISTS
     PERFORM VARYING WS-T FROM 4 BY 1 UNTIL WS-T > 13
         PERFORM TICK-AND-NOTE
     END-PERFORM
     MOVE "acceptance CC-0105-1 Given the head is still, When the next 10 ticks are drawn, Then the body stays at 15 (the counter runs 1 to 10; 1/10 degree per tick)" TO TL-CASE
     MOVE "150 150 150 150 150 150 150 150 150 150" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM START-LISTS
     PERFORM TICK-AND-NOTE
     PERFORM TICK-AND-NOTE
     MOVE 100 TO WS-SCALE
     MOVE 0.5 TO CL-PARTIAL
     PERFORM NOTE-DRAWN
     MOVE 10 TO WS-SCALE
     MOVE "acceptance CC-0105-1 Given the counter is 11 and 12, When the ticks are drawn, Then the body is at 22.5 and 30, and half way between at partial 0.5 (rotLerp, 15.11.7: 26.25 in 1/100 degree)" TO TL-CASE
     MOVE "225 300 2625" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM START-LISTS
     PERFORM VARYING WS-T FROM 16 BY 1 UNTIL WS-T > 24
         PERFORM TICK-AND-NOTE
     END-PERFORM
     MOVE "acceptance CC-0105-1 Given the counter runs 13 to 21, When the ticks are drawn, Then the body reaches the head at 90 and stays (1/10 degree per tick)" TO TL-CASE
     MOVE "375 450 525 600 675 750 825 900 900" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0105-1 Given the body followed the head, When the tick's own state is back, Then the entity yaw of the cow is still 0 (15.11.2: the rule never writes yRot)" TO TL-CASE
     MOVE "0" TO TL-EXPECTED
     COMPUTE WS-E ROUNDED = WS-TICK-YAW * 10
     MOVE FUNCTION TRIM(WS-E) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.11.2 case 1: a cow that moves 0.1 block a tick and turns to yaw 90 over the 3 ticks of one Move Entity Pos Rot; no Rotate Head.
     MOVE 301 TO WS-ID
     MOVE 8.5 TO WS-Z
     MOVE 0 TO WS-AYAW WS-AHEAD
     PERFORM ADD-ENTITY
     MOVE 1229 TO WS-DX
     MOVE 90 TO WS-AYAW
     PERFORM MOVE-POS-ROT
     PERFORM START-LISTS
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 3
         PERFORM TICK-AND-NOTE
     END-PERFORM
     MOVE "acceptance CC-0105-2 Given a cow that walks and turns to yaw 90 in 3 ticks, When the ticks are drawn, Then its body is the yaw of the tick: 30, 60, 90 (1/10 degree per tick)" TO TL-CASE
     MOVE "300 600 900" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0105-2 Given no Rotate Head came, When the ticks are drawn, Then its head is kept within 75 of the body: 0, 0, 15 (1/10 degree per tick)" TO TL-CASE
     MOVE "0 0 150" TO TL-EXPECTED
     MOVE WS-HEADS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   15.7 steps 1 to 4: another player turns to yaw 90 on the spot (2 steps: 45, 90), walks 0.5 block a tick towards -x (the way yaw 90 faces) for 2 ticks,
*>   stands a tick, then swings (15.9: the animation value is 0 on the first tick of a swing and 1/6 on the second).
     MOVE "player" TO WS-KEY
     MOVE 303 TO WS-ID
     MOVE 14.5 TO WS-Z
     MOVE 0 TO WS-AYAW WS-AHEAD
     PERFORM ADD-ENTITY
     MOVE 90 TO WS-AYAW
     PERFORM MOVE-ROT
     MOVE 100 TO WS-SCALE
     PERFORM START-LISTS
     PERFORM TICK-AND-NOTE
     PERFORM TICK-AND-NOTE
     MOVE "acceptance CC-0105-3 Given another player who turns to yaw 90 on the spot, When the 2 ticks are drawn, Then the body stays within 50 of the yaw: 0, 40 (1/100 degree per tick)" TO TL-CASE
     MOVE "0 4000" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE -4096 TO WS-DX
     PERFORM MOVE-POS-ROT
     PERFORM START-LISTS
     PERFORM TICK-AND-NOTE
     PERFORM TICK-AND-NOTE
     PERFORM TICK-AND-NOTE
     MOVE "acceptance CC-0105-3 Given they walk the way they face, When the ticks are drawn, Then the body turns 0.3 of the way to 90 a tick, and stops with them: 55, 65.5, 65.5 (1/100 degree per tick)" TO TL-CASE
     MOVE "5500 6550 6550" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM SWING
     PERFORM START-LISTS
     PERFORM TICK-AND-NOTE
     PERFORM TICK-AND-NOTE
     MOVE "acceptance CC-0105-3 Given they swing, When the swing value is above 0 (its second tick), Then the body turns 0.3 of the way to the yaw: 65.5, 72.85 (1/100 degree per tick)" TO TL-CASE
     MOVE "6550 7285" TO TL-EXPECTED
     MOVE WS-BODIES TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 ADD-ENTITY.
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-PUT-UUID" USING PB-BUFFER WS-UUID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-TYPE
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-X
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-Y
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER WS-Z
     CALL "PB-PUT-LPVEC3" USING PB-BUFFER WS-V0 WS-V1 WS-V2
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-AYAW
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-AHEAD
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ZERO
     MOVE 1 TO WS-PACKET
     PERFORM FEED-PACKET
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ID WS-ROW.

 ROTATE-HEAD.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-AHEAD
     MOVE 85 TO WS-PACKET
     PERFORM FEED-PACKET.

 MOVE-POS-ROT.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ONE
     CALL "PB-PUT-SHORT" USING PB-BUFFER WS-DX
     CALL "PB-PUT-SHORT" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-SHORT" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-AYAW
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     MOVE 55 TO WS-PACKET
     PERFORM FEED-PACKET.

 MOVE-ROT.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ONE
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-AYAW
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     MOVE 57 TO WS-PACKET
     PERFORM FEED-PACKET.

 SWING.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ZERO
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ONE
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-SIX
     MOVE 123 TO WS-PACKET
     PERFORM FEED-PACKET.

 FEED-PACKET.
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-PACKET.

 START-LISTS.
     MOVE SPACES TO WS-BODIES WS-HEADS
     MOVE 1 TO WS-BP WS-HP.

*> One client tick, then what a frame at the end of that tick draws.
 TICK-AND-NOTE.
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     MOVE 1 TO CL-PARTIAL
     PERFORM NOTE-DRAWN.

*> The drawn body yaw and head yaw of row WS-ROW at CL-PARTIAL join the lists, multiplied by WS-SCALE and rounded; WS-TICK-YAW is the row's yaw once the
*> tick's own state is back.
 NOTE-DRAWN.
     MOVE 1 TO WS-MODE
     CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-MODE
     MOVE EN-YAW(WS-ROW) TO WS-BODY
     MOVE EN-HEAD-YAW(WS-ROW) TO WS-HEAD
     MOVE 0 TO WS-MODE
     CALL "SMOOTH-ENTITIES" USING CLIENT-STATE WS-MODE
     MOVE EN-YAW(WS-ROW) TO WS-TICK-YAW
     COMPUTE WS-E ROUNDED = WS-BODY * WS-SCALE
     IF WS-BP > 1
         ADD 1 TO WS-BP
     END-IF
     STRING FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO WS-BODIES WITH POINTER WS-BP
     COMPUTE WS-E ROUNDED = WS-HEAD * WS-SCALE
     IF WS-HP > 1
         ADD 1 TO WS-HP
     END-IF
     STRING FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO WS-HEADS WITH POINTER WS-HP.
 END PROGRAM ACC-CC0105-BODY-YAW.
 COPY CLTEST.
