*> The end crystal's entity data (CC-0196; docs/protocol/21 Appendix A: end_crystal entry 9 DATA_SHOW_BOTTOM BOOLEAN; 34-7 section 7.2: showsBottom is true by default; 25 part 6
*> section 8.3 and 34-7 section 7.3: a crystal placed with the item has it false): a viewer of a crystal whose show-bottom flag is off is sent Set Entity Data (0x65) with entry 9
*> false after Add Entity (ENTITY-EXTRA-NEEDED / ENTITY-EXTRA-DATA); a crystal with the flag on (a tower crystal) is sent no entity data.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-CRYSTAL-DATA.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY PROJSTATE.
 COPY PROTO REPLACING LEADING ==PB-== BY ==MQ-==.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-TOWER               BINARY-LONG.
 01 WS-NEEDED              BINARY-LONG.
 01 WS-NO                  BINARY-LONG VALUE 0.
 01 WS-YES                 BINARY-LONG VALUE 1.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-IDS                 PIC X(1024).
 01 WS-TALLY               BINARY-LONG.
 01 WS-PK                  BINARY-LONG.
 01 WS-EID                 BINARY-LONG.
 01 WS-ENTRIES             BINARY-LONG.
 01 WS-MDI                 BINARY-LONG.
 01 WS-MDS                 BINARY-LONG.
 01 WS-MDV                 BINARY-LONG.
 01 WS-DONE                BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "MS-TEST-OPEN" USING WS-PLAYER
     MOVE "N" TO TL-MODE
     CALL "PB-INIT" USING MQ-BUFFER WS-CAPACITY
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE 0 TO WS-CONN
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CORE-MAX-CONNS
         IF CN-PLAYER(WS-I) = WS-PLAYER
             MOVE WS-I TO WS-CONN
         END-IF
     END-PERFORM
     CALL "TEST-TICKS" USING WS-TWO
     CALL "TEST-DRAIN-IDS" USING WS-CONN WS-IDS
*>   A crystal with the base (the tower crystals of the dragon fight are spawned with the flag on): no entity data.
     COMPUTE WS-X = PL-X(WS-PLAYER) + 4.5
     COMPUTE WS-Y = PL-Y(WS-PLAYER) + 2
     COMPUTE WS-Z = PL-Z(WS-PLAYER) + 0.5
     CALL "CRYSTAL-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-YES WS-TOWER
     CALL "ENTITY-EXTRA-NEEDED" USING WS-TOWER WS-NEEDED
     MOVE "implementation CC-0196 34-7 7.2 a crystal with show bottom on needs no entity data" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-NEEDED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING WS-TWO
     CALL "TEST-DRAIN-IDS" USING WS-CONN WS-IDS
     MOVE 0 TO WS-TALLY
     INSPECT WS-IDS TALLYING WS-TALLY FOR ALL "101"
     MOVE "acceptance CC-0196 Given a crystal with the base When a player comes to view it Then no Set Entity Data is sent" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-TALLY TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A crystal without the base (EndCrystalItem.useOn, ShowBottom:0b): entry 9 BOOLEAN false.
     COMPUTE WS-X = PL-X(WS-PLAYER) - 4.5
     CALL "CRYSTAL-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-NO WS-ROW
     CALL "ENTITY-EXTRA-NEEDED" USING WS-ROW WS-NEEDED
     MOVE "implementation CC-0196 21 App A a crystal with show bottom off needs entity data" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-NEEDED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PB-RESET" USING MQ-BUFFER
     CALL "ENTITY-EXTRA-DATA" USING WS-ROW MQ-BUFFER
     MOVE -1 TO WS-PK WS-EID WS-MDI WS-MDS WS-MDV
     MOVE 0 TO WS-ENTRIES WS-DONE
     MOVE 0 TO MQ-POS
     IF MQ-LENGTH > 0
         CALL "PB-GET-VARINT" USING MQ-BUFFER WS-PK
         CALL "PB-GET-VARINT" USING MQ-BUFFER WS-EID
         PERFORM UNTIL WS-DONE = 1
             INITIALIZE MQ-METADATA-ENTRY-X
             CALL "PB-GET-METADATA-ENTRY-X" USING MQ-BUFFER MQ-METADATA-ENTRY-X
             IF MQ-MX-INDEX = MQ-MD-END OR MQ-ERROR = 1
                 MOVE 1 TO WS-DONE
             ELSE
                 ADD 1 TO WS-ENTRIES
                 MOVE MQ-MX-INDEX TO WS-MDI
                 MOVE MQ-MX-SERIALIZER TO WS-MDS
                 MOVE MQ-MX-INT TO WS-MDV
             END-IF
         END-PERFORM
     END-IF
     MOVE "implementation CC-0196 the packet is Set Entity Data (0x65)" TO TL-CASE
     MOVE 101 TO TL-EXPECTED-N
     MOVE WS-PK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "implementation CC-0196 of the crystal's entity id" TO TL-CASE
     MOVE EN-ID(WS-ROW) TO TL-EXPECTED-N
     MOVE WS-EID TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "implementation CC-0196 with one entry" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-ENTRIES TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "implementation CC-0196 21 App A the entry is index 9" TO TL-CASE
     MOVE 9 TO TL-EXPECTED-N
     MOVE WS-MDI TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "implementation CC-0196 21 App A its serializer is BOOLEAN" TO TL-CASE
     MOVE MQ-MDS-BOOLEAN TO TL-EXPECTED-N
     MOVE WS-MDS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "implementation CC-0196 its value is false" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-MDV TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS" USING WS-TWO
     CALL "TEST-DRAIN-IDS" USING WS-CONN WS-IDS
     MOVE 0 TO WS-TALLY
     INSPECT WS-IDS TALLYING WS-TALLY FOR ALL "101"
     MOVE "acceptance CC-0196 Given a crystal without the base When a player comes to view it Then one Set Entity Data is sent" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-TALLY TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-CRYSTAL-DATA.
 COPY CORETEST.
 COPY MOBSPTEST.
