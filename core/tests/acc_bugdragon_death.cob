*> Acceptance test of CC-0157, second story, the server's part (docs/protocol/21 section 6.4: metadata 16 = the current phase id (VarInt), health in slot 9; 6.4.4 the
*> death sequence): what a viewer of the ender dragon is sent from its pairing to its removal. The pairing sends the phase with the health; the killing blow sends the
*> health 1 and the phase 9 (dying); the first death tick sends the health 0 and the global Level Event 1028 once; every death tick moves the dragon up by 0.1; XP orbs
*> appear from tick 155; tick 200 removes the dragon. The packets are read from the viewer's connection and decoded.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-BUGDRAGON-DEATH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY DRAGSTATE.
 COPY RULES.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==PK-==.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PACKET-ID           BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DRAGON              BINARY-LONG.
 01 WS-CROW                BINARY-LONG.
 01 WS-YES                 BINARY-LONG VALUE 1.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-PART                BINARY-LONG VALUE 1.
 01 WS-AMOUNT              FLOAT-LONG.
 01 WS-CAUSE               BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-PHASE               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-EVENT               BINARY-LONG.
 01 WS-EX                  BINARY-LONG.
 01 WS-EY                  BINARY-LONG.
 01 WS-EZ                  BINARY-LONG.
 01 WS-EDATA               BINARY-LONG.
 01 WS-GLOBAL              BINARY-LONG.
*> What the last scan found: Set Entity Data entries of the dragon (16: how many and the last value; 9: how many and the last value in thousandths), global Level Events
*> 1028, Remove Entities packets that name the dragon, other packets that start with the dragon's id (its moves), Add Entity packets.
 01 WS-N16                 BINARY-LONG.
 01 WS-V16                 BINARY-LONG.
 01 WS-N9                  BINARY-LONG.
 01 WS-V9                  BINARY-LONG.
 01 WS-N1028               BINARY-LONG.
 01 WS-NGONE               BINARY-LONG.
 01 WS-NADD                BINARY-LONG.
 01 WS-T1028               BINARY-LONG.
 01 WS-TGONE               BINARY-LONG.
 01 WS-T16                 BINARY-LONG.
 01 WS-T9                  BINARY-LONG.
 01 WS-Y0                  FLOAT-LONG.
 01 WS-ORB-KEY             PIC X(112) VALUE "minecraft:experience_orb".
 01 WS-ORB-TYPE            BINARY-LONG.
 01 WS-ORBS                BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "MS-TEST-OPEN" USING WS-PLAYER
     CALL "THROWN-TYPE" USING WS-ORB-KEY WS-ORB-TYPE
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-INIT" USING PK-BUFFER WS-CAPACITY
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE "N" TO TL-MODE
     MOVE PL-X(WS-PLAYER) TO WS-X
     MOVE PL-Y(WS-PLAYER) TO WS-Y
     MOVE PL-Z(WS-PLAYER) TO WS-Z
     CALL "DRAGON-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-ROW
     MOVE EN-ID(WS-ROW) TO WS-DRAGON
     MOVE SPACE TO VW-SEEN(WS-PLAYER)(WS-ROW:1)
     PERFORM SCAN
*>   Pairing: Add Entity, the health and the phase (0, the holding pattern, the phase a spawned dragon starts in).
     CALL "ENTITY-VIEW-UPDATE" USING WS-PLAYER WS-ROW
     PERFORM SCAN
     MOVE "acceptance CC-0157 story 2: Given a player in view of the dragon, When the dragon is paired, Then Add Entity is sent" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-NADD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: and Set Entity Data with the health 200 (entry 9, in thousandths)" TO TL-CASE
     MOVE 1200000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N9 * 1000000 + WS-V9
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: and Set Entity Data with the phase (entry 16, VarInt) once, the phase 0" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N16 * 100 + WS-V16
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A phase change is sent; the same phase again is not.
     MOVE 4 TO WS-PHASE
     CALL "DRAGON-SET-PHASE" USING WS-ROW WS-PHASE
     PERFORM SCAN
     MOVE "acceptance CC-0157 story 2: When the phase changes to 4, Then the viewer is sent entry 16 = 4 once" TO TL-CASE
     MOVE 104 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N16 * 100 + WS-V16
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "DRAGON-SET-PHASE" USING WS-ROW WS-PHASE
     PERFORM SCAN
     MOVE "acceptance CC-0157 story 2: the same phase set again sends nothing" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-N16 TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Another entity has no dragon phase: nothing is sent for its row.
     MOVE 5 TO WS-Y
     CALL "CRYSTAL-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-YES WS-CROW
     PERFORM SCAN
     CALL "DRAGON-PHASE-SEND" USING WS-CROW
     CALL "DRAGON-PHASE-PAIR" USING WS-PLAYER WS-CROW
     PERFORM SCAN
     MOVE "acceptance CC-0157 story 2: an end crystal's row sends no phase" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-N16 TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The killing blow while flying: health 1 and the dying phase.
     MOVE 0 TO WS-PHASE
     CALL "DRAGON-SET-PHASE" USING WS-ROW WS-PHASE
     PERFORM SCAN
     MOVE 5 TO DG-HP
     MOVE 20 TO WS-AMOUNT
     MOVE CAUSE-PLAYER TO WS-CAUSE
     CALL "DRAGON-HURT-PART" USING WS-ROW WS-PART WS-AMOUNT WS-CAUSE WS-PLAYER WS-OK
     PERFORM SCAN
     MOVE "acceptance CC-0157 story 2: Given a flying dragon, When it takes the killing blow, Then the viewer is sent the health 1" TO TL-CASE
     MOVE 1001000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N9 * 1000000 + WS-V9
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: and the dying phase, entry 16 = 9, once" TO TL-CASE
     MOVE 109 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N16 * 100 + WS-V16
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The death sequence (6.4.4): health 0; 200 ticks.
     MOVE 0 TO DG-HP DG-DEATH-T DG-FIGHT
     MOVE EN-Y(WS-ROW) TO WS-Y0
     MOVE 0 TO WS-T1028 WS-TGONE WS-T16 WS-T9
     CALL "DRAGON-STEP" USING WS-ROW
     PERFORM SCAN
     ADD WS-N1028 TO WS-T1028
     ADD WS-NGONE TO WS-TGONE
     ADD WS-N16 TO WS-T16
     ADD WS-N9 TO WS-T9
     MOVE "acceptance CC-0157 story 2: Given a dragon of health 0, When the first death tick runs, Then the viewer is sent the health 0" TO TL-CASE
     MOVE 1000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-N9 * 1000000 + WS-V9
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: and the global Level Event 1028 (the death sound) once" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-N1028 TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: and the dragon rose by 0.1 (in thousandths)" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (EN-Y(WS-ROW) - WS-Y0) * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM VARYING WS-I FROM 2 BY 1 UNTIL WS-I > 199
         CALL "DRAGON-STEP" USING WS-ROW
         PERFORM SCAN
         ADD WS-N1028 TO WS-T1028
         ADD WS-NGONE TO WS-TGONE
         ADD WS-N16 TO WS-T16
         ADD WS-N9 TO WS-T9
     END-PERFORM
     MOVE "acceptance CC-0157 story 2: after 199 death ticks the dragon rose by 19.9 (in tenths) and is still there" TO TL-CASE
     MOVE 199 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (EN-Y(WS-ROW) - WS-Y0) * 10
     IF DG-ENT NOT = WS-DRAGON
         MOVE -1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: the death event was sent once and the dragon not removed in the 199 ticks" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-T1028 * 100 + WS-TGONE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: the health 0 was sent once and no phase after the dying one" TO TL-CASE
     MOVE 100 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-T9 * 100 + WS-T16
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-ORBS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-TYPE(WS-I) = WS-ORB-TYPE
             ADD 1 TO WS-ORBS
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0157 story 2: XP orbs were made in the death ticks 155 to 195" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ORBS > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "DRAGON-STEP" USING WS-ROW
     PERFORM SCAN
     MOVE "acceptance CC-0157 story 2: When death tick 200 runs, Then the viewer is sent Remove Entities with the dragon" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-NGONE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0157 story 2: and the server has no dragon" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE DG-ENT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 2 TO WS-PHASE
     CALL "DRAGON-SET-PHASE" USING WS-ROW WS-PHASE
     PERFORM SCAN
     MOVE "acceptance CC-0157 story 2: with no dragon a phase change sends nothing" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-N16 TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
*> Reads every packet the viewer was sent since the last scan.
 SCAN.
     MOVE 0 TO WS-N16 WS-V16 WS-N9 WS-V9 WS-N1028 WS-NGONE WS-NADD
     CALL "PB-RESET" USING PB-BUFFER
     CALL "TEST-DRAIN" USING PL-CONN(WS-PLAYER) PB-BUFFER WS-CLOSE
     MOVE 0 TO WS-OUTCOME
     PERFORM UNTIL WS-OUTCOME NOT = 0
         CALL "TEST-NEXT-PACKET" USING PB-BUFFER PK-BUFFER WS-THRESHOLD WS-PACKET-ID WS-OUTCOME
         IF WS-OUTCOME = 0
             EVALUATE WS-PACKET-ID
                 WHEN 1
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-ID
                     IF WS-ID = WS-DRAGON
                         ADD 1 TO WS-NADD
                     END-IF
                 WHEN 101
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-ID
                     MOVE 0 TO PK-MD-INDEX
                     PERFORM UNTIL PK-MD-INDEX = PK-MD-END OR PK-ERROR NOT = 0 OR WS-ID NOT = WS-DRAGON
                         CALL "PB-GET-ENTITY-METADATA" USING PK-BUFFER PK-METADATA-ENTRY
                         IF PK-MD-INDEX = 16 AND PK-MD-SERIALIZER = PK-MDS-INT
                             ADD 1 TO WS-N16
                             MOVE PK-MD-INT TO WS-V16
                         END-IF
                         IF PK-MD-INDEX = 9 AND PK-MD-SERIALIZER = PK-MDS-FLOAT
                             ADD 1 TO WS-N9
                             COMPUTE WS-V9 ROUNDED = PK-MD-FLOAT * 1000
                         END-IF
                     END-PERFORM
                 WHEN 47
                     CALL "PB-GET-LEVEL-EVENT" USING PK-BUFFER WS-EVENT WS-EX WS-EY WS-EZ WS-EDATA WS-GLOBAL
                     IF WS-EVENT = 1028 AND WS-GLOBAL = 1
                         ADD 1 TO WS-N1028
                     END-IF
                 WHEN 78
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-COUNT
                     PERFORM WS-COUNT TIMES
                         CALL "PB-GET-VARINT" USING PK-BUFFER WS-ID
                         IF WS-ID = WS-DRAGON
                             ADD 1 TO WS-NGONE
                         END-IF
                     END-PERFORM
             END-EVALUATE
         END-IF
     END-PERFORM.
 END PROGRAM ACC-BUGDRAGON-DEATH.
 COPY CORETEST.
 COPY MOBSPTEST.
