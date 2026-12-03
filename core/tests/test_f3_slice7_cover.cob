*> Implementation test of the changed lines of slice 7 of feature 003 in core/src/player-attributes.cob and core/src/effects.cob
*> that the slice's tests do not run (003 T214): the value of an attribute with a modifier of the operation "add multiplied
*> base" (docs/protocol/59-player-movement-simulation.md section 11.3); an Update Mob Effect that is not the one of the adding
*> carries no blend flag 0x08, also for an instance whose own flags hold that bit (59 section 11.5).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE7-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY PROTO.
 COPY PBATTR.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-VALUE               FLOAT-LONG.
 01 WS-EFFECT              BINARY-LONG VALUE 7.
 01 WS-AMP                 BINARY-LONG VALUE 0.
 01 WS-DUR                 BINARY-LONG VALUE 100.
 01 WS-EFLAGS              BINARY-LONG VALUE 14.
 01 WS-UPDATE              BINARY-LONG VALUE 1.
 01 WS-PACKET              BINARY-LONG VALUE 135.
 01 WS-FOUND               BINARY-LONG.
 01 WS-GOT-ID              BINARY-LONG.
 01 WS-GOT-ENTITY          BINARY-LONG.
 01 WS-GOT-EFFECT          BINARY-LONG.
 01 WS-GOT-AMP             BINARY-LONG.
 01 WS-GOT-DUR             BINARY-LONG.
 01 WS-GOT-FLAGS           BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-IDS                 PIC X(1024).
 PROCEDURE DIVISION.
*>   59 section 11.3: base 0.1, an add of 0.0405, an add multiplied base of 0.5, an add multiplied total of 0.2:
*>   (0.1405 + 0.1405 x 0.5) x 1.2 = 0.2529.
     MOVE 1 TO PB-AT-COUNT
     MOVE 25 TO PB-AT-ATTRIBUTE(1)
     MOVE 0.1 TO PB-AT-BASE(1)
     MOVE 3 TO PB-AT-MOD-COUNT(1)
     MOVE 0.0405 TO PB-AT-MOD-AMOUNT(1, 1)
     MOVE 0 TO PB-AT-MOD-OPERATION(1, 1)
     MOVE 0.5 TO PB-AT-MOD-AMOUNT(1, 2)
     MOVE 1 TO PB-AT-MOD-OPERATION(1, 2)
     MOVE 0.2 TO PB-AT-MOD-AMOUNT(1, 3)
     MOVE 2 TO PB-AT-MOD-OPERATION(1, 3)
     CALL "PLAYER-ATTR-VALUE" USING PB-ATTRIBUTES WS-ONE WS-VALUE
     MOVE "f3 slice7 cover: base 0.1 with add 0.0405, add multiplied base 0.5, add multiplied total 0.2 is 0.2529 (59 11.3)" TO TL-CASE
     MOVE 2529000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-VALUE * 10000000
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
*>   An instance whose flags hold the bits 0x02, 0x04 and 0x08: the Update Mob Effect of its adding carries the blend flag.
     CALL "EFFECT-ADD" USING WS-ROW WS-EFFECT WS-AMP WS-DUR WS-EFLAGS
     PERFORM READ-EFFECT
     MOVE "f3 slice7 cover: the Update Mob Effect of the adding carries the blend flag (0x06 + 0x08; 59 11.5)" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 1000000 + 7 * 10000 + 14
     PERFORM EFFECT-IS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
*>   A later update of the same instance: the blend flag is clear.
     CALL "EFFECT-SEND" USING WS-ROW WS-UPDATE WS-EFFECT
     PERFORM READ-EFFECT
     MOVE "f3 slice7 cover: a later Update Mob Effect of that instance carries no blend flag (0x06; 59 11.5)" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 1000000 + 7 * 10000 + 6
     PERFORM EFFECT-IS
     STOP RUN.

*> The first Update Mob Effect waiting on the connection.
 READ-EFFECT.
     MOVE 0 TO WS-GOT-EFFECT WS-GOT-AMP WS-GOT-DUR WS-GOT-FLAGS
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-PACKET PB-BUFFER WS-FOUND
     IF WS-FOUND = 1
         MOVE 0 TO PB-POS
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT-ID
         CALL "PB-GET-UPDATE-MOB-EFFECT" USING PB-BUFFER WS-GOT-ENTITY WS-GOT-EFFECT WS-GOT-AMP WS-GOT-DUR WS-GOT-FLAGS
     END-IF.

*> found x 1000000 + effect x 10000 + amplifier x 100 + flags.
 EFFECT-IS.
     COMPUTE TL-OBSERVED-N = WS-FOUND * 1000000 + WS-GOT-EFFECT * 10000 + WS-GOT-AMP * 100 + WS-GOT-FLAGS
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-F3-SLICE7-COVER.

 COPY CORETEST.
