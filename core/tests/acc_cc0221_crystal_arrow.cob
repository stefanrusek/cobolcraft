*> Acceptance test, CC-0221 (docs/protocol/21 section 6.3, 44 part 8 sections 6.1, 7.3 and 10, 61 section 4.2): a player's arrow or thrown trident destroys an end crystal. The crystal is
*> pickable (61), so the projectile base rule lets an arrow or a trident hit it (44-8 6.1); its hurtServer removes it on the first hit and explodes with power 6.0 (21 6.3). A
*> permanently invulnerable crystal refuses the hit, so the arrow is deflected backwards (44-8 7.3 step 9). The crystal stands like a tower crystal: on bedrock, fire in its cell.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0221-CRYSTAL-ARROW.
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
 01 WS-ARROW-TYPE          BINARY-LONG.
 01 WS-TRIDENT-TYPE        BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-CRYSTAL             BINARY-LONG.
 01 WS-CRYSTAL-ID          BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-SHOW                BINARY-LONG VALUE 1.
 01 WS-TICKS               BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FIRE-CELL           BINARY-LONG.
 01 WS-CASE                PIC X(240).
 01 WS-EXPECT              BINARY-DOUBLE.
 01 WS-OBSERVE             BINARY-DOUBLE.
 PROCEDURE DIVISION.
     CALL "RT-OPEN" USING WS-PLAYER WS-CONN WS-FLOOR WS-CX WS-CZ
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE "arrow" TO WS-KEY
     CALL "RT-ENTITY-ID" USING WS-KEY WS-ARROW-TYPE
     MOVE "trident" TO WS-KEY
     CALL "RT-ENTITY-ID" USING WS-KEY WS-TRIDENT-TYPE
     MOVE "bedrock" TO WS-BLOCK-KEY
     CALL "BLOCKS-STATE-OF" USING WS-BLOCK-KEY WS-PAIRS WS-BEDROCK
*>   A creative player (the blast of power 6 three blocks away would kill a survival one), facing +z, level.
     MOVE 1 TO PL-MODE(WS-PLAYER)
     MOVE 0 TO PL-YAW(WS-PLAYER) PL-PITCH(WS-PLAYER)

*>   A permanently invulnerable crystal: the arrow's hurt fails, the arrow turns back (REVERSE, s = 0.2) and does not hit it again from inside its box.
     PERFORM PLACE-CRYSTAL
     MOVE 1 TO PJ-I2(WS-SLOT)
     PERFORM SHOOT-ARROW
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM FIND-CRYSTAL
     MOVE "acceptance CC-0221 21 6.3 a permanently invulnerable crystal survives the arrow" TO WS-CASE
     MOVE 1 TO WS-EXPECT
     MOVE WS-COUNT TO WS-OBSERVE
     PERFORM CHECK-N
     CALL "RT-COUNT" USING WS-ARROW-TYPE WS-COUNT WS-ROW
     MOVE "acceptance CC-0221 44-8 7.3 step 9 the refused arrow is deflected back towards the shooter (one arrow, flying -z)" TO WS-CASE
     MOVE 1 TO WS-EXPECT
     MOVE 0 TO WS-OBSERVE
     IF WS-COUNT = 1
         IF EN-VZ(WS-ROW) < 0 AND EN-ON-GROUND(WS-ROW) = 0
             MOVE 1 TO WS-OBSERVE
         END-IF
     END-IF
     PERFORM CHECK-N
     CALL "PJ-DROP" USING WS-CRYSTAL
     CALL "RT-CLEAR-TYPE" USING WS-ARROW-TYPE

*>   A player's arrow destroys the crystal with an explosion of power 6.
     PERFORM PLACE-CRYSTAL
     PERFORM SHOOT-ARROW
     MOVE 3 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM FIND-CRYSTAL
     MOVE "acceptance CC-0221 21 6.3 a player's arrow destroys the end crystal it hits" TO WS-CASE
     MOVE 0 TO WS-EXPECT
     MOVE WS-COUNT TO WS-OBSERVE
     PERFORM CHECK-N
     COMPUTE WS-BZ = WS-CZ + 2
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-CX WS-FLOOR WS-BZ WS-STATE
     MOVE "acceptance CC-0221 21 6.3 the crystal explodes (power 6): the stone floor beside its bedrock is blown away" TO WS-CASE
     MOVE 0 TO WS-EXPECT
     MOVE WS-STATE TO WS-OBSERVE
     PERFORM CHECK-N
     CALL "RT-COUNT" USING WS-ARROW-TYPE WS-COUNT WS-ROW
     MOVE "acceptance CC-0221 44-8 7.3 step 8 the arrow (no Piercing) is discarded by the hit" TO WS-CASE
     MOVE 0 TO WS-EXPECT
     MOVE WS-COUNT TO WS-OBSERVE
     PERFORM CHECK-N

*>   A thrown trident destroys a crystal too, and is deflected (not discarded).
     PERFORM PLACE-CRYSTAL
     CALL "RT-CLEAR-SLOTS" USING WS-PLAYER
     MOVE "trident" TO WS-KEY
     CALL "RT-GIVE1" USING WS-PLAYER WS-KEY WS-ONE
     CALL "TEST-USE-ITEM" USING WS-CONN
     MOVE 10 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "RT-RELEASE" USING WS-CONN
     MOVE 3 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM FIND-CRYSTAL
     MOVE "acceptance CC-0221 21 6.3 a thrown trident destroys the end crystal it hits" TO WS-CASE
     MOVE 0 TO WS-EXPECT
     MOVE WS-COUNT TO WS-OBSERVE
     PERFORM CHECK-N
     CALL "RT-COUNT" USING WS-TRIDENT-TYPE WS-COUNT WS-ROW
     MOVE "acceptance CC-0221 44-8 10 the trident is not discarded by the hit: it has dealt its damage" TO WS-CASE
     MOVE 1 TO WS-EXPECT
     MOVE 0 TO WS-OBSERVE
     IF WS-COUNT = 1
         MOVE EN-TR-DEALT(WS-ROW) TO WS-OBSERVE
     END-IF
     PERFORM CHECK-N
     STOP RUN.

*> A crystal three blocks ahead (+z) like a tower's: bedrock under it, fire in its cell; WS-CRYSTAL its row, WS-SLOT its PJ entry.
 PLACE-CRYSTAL.
     COMPUTE WS-BZ = WS-CZ + 3
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-FLOOR WS-BZ WS-BEDROCK
     COMPUTE WS-X = WS-CX + 0.5
     COMPUTE WS-Y = WS-FLOOR + 1
     COMPUTE WS-Z = WS-CZ + 3.5
     CALL "CRYSTAL-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-SHOW WS-CRYSTAL
     MOVE EN-ID(WS-CRYSTAL) TO WS-CRYSTAL-ID
     CALL "PJ-FIND" USING WS-CRYSTAL-ID WS-SLOT
     CALL "CRYSTAL-FIRE" USING WS-CRYSTAL WS-ONE
     COMPUTE WS-BY = WS-FLOOR + 1
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-CX WS-BY WS-BZ WS-FIRE-CELL
     MOVE "acceptance CC-0221 21 6.3 the placed crystal stands in a fire cell on bedrock" TO WS-CASE
     MOVE 1 TO WS-EXPECT
     MOVE 0 TO WS-OBSERVE
     IF WS-SLOT > 0 AND WS-FIRE-CELL > 0
         MOVE 1 TO WS-OBSERVE
     END-IF
     PERFORM CHECK-N.

*> A bow drawn 20 ticks and released: one arrow at full power along +z.
 SHOOT-ARROW.
     CALL "RT-CLEAR-SLOTS" USING WS-PLAYER
     MOVE "bow" TO WS-KEY
     CALL "RT-GIVE1" USING WS-PLAYER WS-KEY WS-ONE
     CALL "RT-CLEAR-TYPE" USING WS-ARROW-TYPE
     CALL "TEST-USE-ITEM" USING WS-CONN
     MOVE 20 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "RT-RELEASE" USING WS-CONN.

*> WS-COUNT 1 while the crystal's PJ entry lives, else 0.
 FIND-CRYSTAL.
     MOVE 0 TO WS-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PJ-MAX
         IF PJ-ENT(WS-I) = WS-CRYSTAL-ID AND PJ-KIND(WS-I) = 16
             MOVE 1 TO WS-COUNT
         END-IF
     END-PERFORM.

 CHECK-N.
     MOVE "N" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-EXPECT TO TL-EXPECTED-N
     MOVE WS-OBSERVE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0221-CRYSTAL-ARROW.
 COPY CORETEST.
 COPY RANGEDTEST.
