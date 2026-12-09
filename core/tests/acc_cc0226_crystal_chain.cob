*> Acceptance test, CC-0226 (docs/protocol/21 section 6.3 end crystal damage, 20 section 6.2 explosion entity damage): an explosion hurts every entity whose feet lie within 2 x power
*> of its centre (the source left out, those that ignore explosions left out; the end crystal does not), and an end crystal hurt by any damage is removed; it explodes itself only
*> when the damage is not an explosion, so a crystal destroyed by a blast does not explode in turn (no chain beyond the first blast's reach). A permanently invulnerable crystal ignores it.
*> Stefan (creative) shoots crystal A; crystal B 4 blocks from A goes with it, crystal D 15 from A (11 from B) and crystal C 20 from A stay, and an invulnerable crystal G 4 from A stays.
*> Then a primed TNT (power 4, reach 8) beside crystal E (2 blocks) removes E; crystal F 10 from the TNT (8 from E) stays.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0226-CRYSTAL-CHAIN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY PROJSTATE.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG.
 01 WS-FLOOR               BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-BLOCK-KEY           PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-BEDROCK             BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-SHOW                BINARY-LONG VALUE 1.
 01 WS-TICKS               BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-TNT                 BINARY-LONG.
 01 WS-IDS.
    05 WS-ID               BINARY-LONG OCCURS 7 TIMES.
*>   1 A, 2 B, 3 C, 4 D, 5 G, 6 E, 7 F
 01 WS-OFFSETS.
    05 WS-OFF              BINARY-LONG OCCURS 5 TIMES.
 PROCEDURE DIVISION.
     CALL "RT-OPEN" USING WS-PLAYER WS-CONN WS-FLOOR WS-CX WS-CZ
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE "N" TO TL-MODE
     MOVE "bedrock" TO WS-BLOCK-KEY
     CALL "BLOCKS-STATE-OF" USING WS-BLOCK-KEY WS-PAIRS WS-BEDROCK
*>   Stefan, creative, faces +z; the crystals stand on the line z + 3.5 at x offsets 0 (A), 4 (B), -20 (C), 15 (D) and -4 (G).
     MOVE 1 TO PL-MODE(WS-PLAYER)
     MOVE 0 TO PL-YAW(WS-PLAYER) PL-PITCH(WS-PLAYER)
     MOVE 0 TO WS-OFF(1)
     MOVE 4 TO WS-OFF(2)
     MOVE -20 TO WS-OFF(3)
     MOVE 15 TO WS-OFF(4)
     MOVE -4 TO WS-OFF(5)
     COMPUTE WS-BZ = WS-CZ + 3
     PERFORM VARYING WS-SLOT FROM 1 BY 1 UNTIL WS-SLOT > 5
         COMPUTE WS-BX = WS-CX + WS-OFF(WS-SLOT)
         CALL "WORLD-SET-BLOCK" USING WS-DIM WS-BX WS-FLOOR WS-BZ WS-BEDROCK
         COMPUTE WS-X = WS-BX + 0.5
         COMPUTE WS-Y = WS-FLOOR + 1
         COMPUTE WS-Z = WS-CZ + 3.5
         CALL "CRYSTAL-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-SHOW WS-ROW
         MOVE EN-ID(WS-ROW) TO WS-ID(WS-SLOT)
     END-PERFORM
*>   G is permanently invulnerable (PJ-I2, the respawn pillars' flag).
     CALL "PJ-FIND" USING WS-ID(5) WS-SLOT
     MOVE 1 TO PJ-I2(WS-SLOT)
*>   A bow drawn 20 ticks and released.
     CALL "RT-CLEAR-SLOTS" USING WS-PLAYER
     MOVE "bow" TO WS-KEY
     CALL "RT-GIVE1" USING WS-PLAYER WS-KEY WS-ONE
     CALL "TEST-USE-ITEM" USING WS-CONN
     MOVE 20 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "RT-RELEASE" USING WS-CONN
     MOVE 3 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "PJ-FIND" USING WS-ID(1) WS-SLOT
     MOVE "acceptance CC-0226 When Stefan's arrow hits crystal A Then A is destroyed" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SLOT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PJ-FIND" USING WS-ID(2) WS-SLOT
     MOVE "acceptance CC-0226 Then crystal B, 4 blocks from A (reach 12), is destroyed by A's explosion" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SLOT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PJ-FIND" USING WS-ID(3) WS-SLOT
     MOVE "acceptance CC-0226 Then crystal C, 20 blocks from A, is still there" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SLOT > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PJ-FIND" USING WS-ID(4) WS-SLOT
     MOVE "acceptance CC-0226 Then crystal D, 15 from A and 11 from B, is still there: B did not explode" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SLOT > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PJ-FIND" USING WS-ID(5) WS-SLOT
     MOVE "acceptance CC-0226 Then the invulnerable crystal G, 4 blocks from A, is still there" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SLOT > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The TNT: a bedrock pad at z - 16 around x, the TNT on it at (x + 0.5, z - 15.5), crystal E 2 blocks to +x, crystal F 10 blocks to +x.
     COMPUTE WS-BZ = WS-CZ - 16
     PERFORM VARYING WS-DX FROM -2 BY 1 UNTIL WS-DX > 2
         PERFORM VARYING WS-DZ FROM -2 BY 1 UNTIL WS-DZ > 2
             COMPUTE WS-BX = WS-CX + WS-DX
             COMPUTE WS-ROW = WS-BZ + WS-DZ
             CALL "WORLD-SET-BLOCK" USING WS-DIM WS-BX WS-FLOOR WS-ROW WS-BEDROCK
         END-PERFORM
     END-PERFORM
     COMPUTE WS-Y = WS-FLOOR + 1
     COMPUTE WS-Z = WS-CZ - 15.5
     COMPUTE WS-X = WS-CX + 2.5
     CALL "CRYSTAL-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-SHOW WS-ROW
     MOVE EN-ID(WS-ROW) TO WS-ID(6)
     COMPUTE WS-X = WS-CX + 10.5
     CALL "CRYSTAL-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-SHOW WS-ROW
     MOVE EN-ID(WS-ROW) TO WS-ID(7)
     COMPUTE WS-X = WS-CX + 0.5
     CALL "TNT-PRIME" USING WS-DIM WS-X WS-Y WS-Z WS-TNT
     MOVE 81 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "PJ-FIND" USING WS-ID(6) WS-SLOT
     MOVE "acceptance CC-0226 When a primed TNT explodes 2 blocks from crystal E Then E is destroyed" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SLOT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PJ-FIND" USING WS-ID(7) WS-SLOT
     MOVE "acceptance CC-0226 Then crystal F, 10 from the TNT (reach 8) and 8 from E, is still there" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SLOT > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-CC0226-CRYSTAL-CHAIN.
 COPY CORETEST.
 COPY RANGEDTEST.
