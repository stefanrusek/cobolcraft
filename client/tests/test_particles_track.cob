*> Implementation test of the tracking emitters (CC-0101; docs/protocol/42-particles-1 sections 5.5 and 5.7, 17 section 4.2a "Client handling",
*> 05a 0x02 Animate). A started client in play over loopback on the flat floor of TEST-PLAY; the Animate packets are built here with the proto
*> encoders. An emitter makes sixteen attempts when it is created and at each of its next two ticks; an attempt is kept when its three draws,
*> each mapped to [-1, 1], lie inside the unit sphere (chance pi / 6 = 0.5236): 48 attempts give 25.1 particles on average with a standard
*> deviation of 3.46, so the total is asserted between 8 and 43 (the mean plus and minus five standard deviations). The entity is a loose item
*> at (0.5, 12, 3.5) with the box the replica gives it (width w, height h; both 0 with the registry of TEST-PLAY, so its particles start at its
*> position): a particle starts within w / 4 of its x and z and between y + h / 4 and y + 3 h / 4. The client's own player has the box 0.6 x 1.8.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-PARTICLES-TRACK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLPCL.
 COPY CLPSTORE.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-ITEM-ID             BINARY-LONG VALUE 7.
 01 WS-OTHER-ID            BINARY-LONG VALUE 99.
 01 WS-X                   FLOAT-LONG VALUE 0.5.
 01 WS-Y                   FLOAT-LONG VALUE 12.
 01 WS-Z                   FLOAT-LONG VALUE 3.5.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-ITEM                BINARY-LONG VALUE 1.
 01 WS-ROW                 BINARY-LONG.
 01 WS-BOX-HALF            FLOAT-LONG.
 01 WS-BOX-HEIGHT          FLOAT-LONG.
 01 WS-ACTION              BINARY-LONG.
 01 WS-CUT                 BINARY-LONG.
 01 WS-STEPS               BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-OUT                 BINARY-LONG.
 01 WS-FIRST               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-CX                  FLOAT-LONG.
 01 WS-CZ                  FLOAT-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-LOW                 FLOAT-LONG.
 01 WS-HIGH                FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "PARTICLE-ATLAS-BUILD" USING CLIENT-STATE
     CALL "TEST-STEP" USING CLIENT-STATE
     CALL "TEST-ADD-ITEM" USING CLIENT-STATE WS-CONN WS-ITEM-ID WS-X WS-Y WS-Z WS-ONE WS-ITEM
     CALL "ENTITY-FIND" USING CLIENT-STATE WS-ITEM-ID WS-ROW
     MOVE EN-BOX-HALF(WS-ROW) TO WS-BOX-HALF
     MOVE EN-BOX-HEIGHT(WS-ROW) TO WS-BOX-HEIGHT
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE "N" TO TL-MODE
     PERFORM SET-ITEM-BOX

*>   Action 1: an emitter of crit (13) on the entity; its first batch at once.
     MOVE 1 TO WS-ACTION
     MOVE 0 TO WS-CUT
     CALL "TEST-ANIMATE-PKT" USING CLIENT-STATE WS-CONN WS-ITEM-ID WS-ACTION WS-CUT
     MOVE 13 TO WS-TYPE
     PERFORM COUNT-TYPE
     MOVE WS-N TO WS-FIRST
     MOVE "test particles track: Animate action 1 makes one emitter and at once 1 to 16 crit particles, all inside the entity's box" TO TL-CASE
     MOVE 110 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N >= 1 AND WS-N <= 16
         COMPUTE TL-OBSERVED-N = 100 + PT-COUNT * 10 + WS-OUT
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-STEPS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-TYPE
     MOVE "test particles track: after one tick the emitter is still there and has made no fewer particles" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     MOVE PT-COUNT TO TL-OBSERVED-N
     IF WS-N >= WS-FIRST
         ADD 10 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-TYPE
     MOVE WS-N TO WS-FIRST
     MOVE "test particles track: after two ticks the emitter is gone; 8 to 43 crit particles of 48 attempts, all inside the box" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N >= 8 AND WS-N <= 43
         COMPUTE TL-OBSERVED-N = 100 + PT-COUNT * 10 + WS-OUT
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-TYPE
     MOVE "test particles track: a third tick makes no further crit particle" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N <= WS-FIRST
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Action 2: enchanted_hit (25).
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 2 TO WS-ACTION
     CALL "TEST-ANIMATE-PKT" USING CLIENT-STATE WS-CONN WS-ITEM-ID WS-ACTION WS-CUT
     MOVE 2 TO WS-STEPS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     MOVE 25 TO WS-TYPE
     PERFORM COUNT-TYPE
     MOVE "test particles track: Animate action 2 makes 8 to 43 enchanted_hit particles inside the box over three batches" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N >= 8 AND WS-N <= 43
         COMPUTE TL-OBSERVED-N = 100 + PT-COUNT * 10 + WS-OUT
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 13 TO WS-TYPE
     PERFORM COUNT-TYPE
     MOVE "test particles track: action 2 makes no crit particle" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-N TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   What does nothing: another action, an entity the client does not have, a packet that ends after the entity id.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE 0 TO WS-ACTION
     CALL "TEST-ANIMATE-PKT" USING CLIENT-STATE WS-CONN WS-ITEM-ID WS-ACTION WS-CUT
     MOVE 3 TO WS-ACTION
     CALL "TEST-ANIMATE-PKT" USING CLIENT-STATE WS-CONN WS-ITEM-ID WS-ACTION WS-CUT
     MOVE 1 TO WS-ACTION
     CALL "TEST-ANIMATE-PKT" USING CLIENT-STATE WS-CONN WS-OTHER-ID WS-ACTION WS-CUT
     MOVE 1 TO WS-CUT
     CALL "TEST-ANIMATE-PKT" USING CLIENT-STATE WS-CONN WS-ITEM-ID WS-ACTION WS-CUT
     MOVE 0 TO WS-CUT
     MOVE "test particles track: actions 0 and 3, an unknown entity and a short packet make no emitter and no particle" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = PT-COUNT * 10000 + PQ-LIVE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The client's own player (width 0.6, height 1.8).
     MOVE 1 TO WS-ACTION
     CALL "TEST-ANIMATE-PKT" USING CLIENT-STATE WS-CONN PL-ENTITY-ID WS-ACTION WS-CUT
     MOVE PL-X TO WS-CX
     MOVE PL-Z TO WS-CZ
     MOVE 0.1501 TO WS-HALF
     COMPUTE WS-LOW = PL-Y + 0.4499
     COMPUTE WS-HIGH = PL-Y + 1.3501
     MOVE 13 TO WS-TYPE
     PERFORM COUNT-TYPE
     MOVE "test particles track: Animate action 1 with my own id makes 1 to 16 crit particles inside my own box" TO TL-CASE
     MOVE 110 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N >= 1 AND WS-N <= 16
         COMPUTE TL-OBSERVED-N = 100 + PT-COUNT * 10 + WS-OUT
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   An emitter outlives its entity at the place last seen; clearing the particles ends the emitters.
     CALL "PARTICLES-CLEAR" USING CLIENT-STATE
     MOVE "test particles track: clearing the particles leaves no emitter" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PT-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM SET-ITEM-BOX
     CALL "TEST-ANIMATE-PKT" USING CLIENT-STATE WS-CONN WS-ITEM-ID WS-ACTION WS-CUT
     CALL "TEST-REMOVE-ENTITY" USING CLIENT-STATE WS-CONN WS-ITEM-ID
     MOVE 2 TO WS-STEPS
     CALL "TEST-TICKS" USING CLIENT-STATE WS-STEPS
     PERFORM COUNT-TYPE
     MOVE "test particles track: an emitter whose entity was removed makes its three batches where the entity was last seen" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-N >= 8 AND WS-N <= 43
         COMPUTE TL-OBSERVED-N = 100 + PT-COUNT * 10 + WS-OUT
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SET-ITEM-BOX.
     MOVE 0.5 TO WS-CX
     MOVE 3.5 TO WS-CZ
     COMPUTE WS-HALF = WS-BOX-HALF / 2 + 0.0001
     COMPUTE WS-LOW = 12 + WS-BOX-HEIGHT / 4 - 0.0001
     COMPUTE WS-HIGH = 12 + WS-BOX-HEIGHT * 3 / 4 + 0.0001.

 COUNT-TYPE.
*>   WS-N: the particles of type WS-TYPE in the store; WS-OUT: 1 when one of the newest of them (age 0 or 1, whose previous position is where it
*>   started) started outside the box.
     MOVE 0 TO WS-N WS-OUT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PQ-MAX
         IF PQ-USED(WS-I) = 1 AND PQ-TYPE(WS-I) = WS-TYPE
             ADD 1 TO WS-N
             MOVE PQ-DATA(WS-I)(1:240) TO PCL
             IF PC-AGE <= 1 AND (FUNCTION ABS(PC-XO - WS-CX) > WS-HALF OR FUNCTION ABS(PC-ZO - WS-CZ) > WS-HALF
                     OR PC-YO < WS-LOW OR PC-YO > WS-HIGH)
                 MOVE 1 TO WS-OUT
             END-IF
         END-IF
     END-PERFORM.
 END PROGRAM TEST-PARTICLES-TRACK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ANIMATE-PKT.
*> USING CLIENT-STATE, connection, entity id, action, cut (1: the packet ends after the entity id): hands PROTO-PACKET an Animate (0x02).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 16.
 01 WS-PACKET              BINARY-LONG VALUE 2.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-CONN                 BINARY-LONG.
 01 L-ID                   BINARY-LONG.
 01 L-ACTION               BINARY-LONG.
 01 L-CUT                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-CONN L-ID L-ACTION L-CUT.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     IF L-CUT = 0
         CALL "PB-PUT-UBYTE" USING PB-BUFFER L-ACTION
     END-IF
     MOVE 0 TO PB-POS
     CALL "PROTO-PACKET" USING CLIENT-STATE L-CONN PB-BUFFER WS-PACKET
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM TEST-ANIMATE-PKT.
 COPY CLTEST.
