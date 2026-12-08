*> Acceptance test, CC-0223 (docs/protocol/21 section 6.3, 17 section 4 explosion damage): the explosion of an end crystal that a player's arrow destroys hurts every mob in its reach.
*> The crystal's hurt names the shooter by his player row; the explosion's source is a tracker row (an entity the blast leaves out), so the player row must not stand for one: a mob
*> whose tracker row has the number of the shooter's player row was left unhurt. Stefan joins, a pig is spawned, Bob joins (player row 2, the pig tracker row 2 when the rows are
*> given in order), and Bob's arrow destroys a crystal beside the pig.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0223-CRYSTAL-BLAST.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY PROJSTATE.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG.
 01 WS-BOB                 BINARY-LONG.
 01 WS-BOB-CONN            BINARY-LONG.
 01 WS-FLOOR               BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-BLOCK-KEY           PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-BEDROCK             BINARY-LONG.
 01 WS-CRYSTAL             BINARY-LONG.
 01 WS-CRYSTAL-ID          BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-PIG                 BINARY-LONG.
 01 WS-PIG-ID              BINARY-LONG.
 01 WS-PIG-HEALTH          BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-SHOW                BINARY-LONG VALUE 1.
 01 WS-TICKS               BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-BZ                  BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "RT-OPEN" USING WS-PLAYER WS-CONN WS-FLOOR WS-CX WS-CZ
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE "N" TO TL-MODE
     MOVE "bedrock" TO WS-BLOCK-KEY
     CALL "BLOCKS-STATE-OF" USING WS-BLOCK-KEY WS-PAIRS WS-BEDROCK
*>   The pig two blocks to the side of the crystal's place (+x 2, +z 3 from Stefan), then Bob.
     MOVE "pig" TO WS-KEY
     MOVE 2 TO WS-DX
     MOVE 3 TO WS-DZ
     CALL "RT-SPAWN-MOB" USING WS-PLAYER WS-KEY WS-DX WS-DZ WS-PIG
     MOVE EN-ID(WS-PIG) TO WS-PIG-ID
     MOVE EN-HEALTH(WS-PIG) TO WS-PIG-HEALTH
     CALL "RT-JOIN-BOB" USING WS-PLAYER WS-BOB WS-BOB-CONN
     MOVE "acceptance CC-0223 Given the pig's tracker row has the number of Bob's player row" TO TL-CASE
     MOVE WS-BOB TO TL-EXPECTED-N
     MOVE WS-PIG TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Bob, creative, stands where Stefan stood, facing +z; the crystal three blocks ahead on bedrock.
     MOVE 1 TO PL-MODE(WS-BOB)
     MOVE PL-X(WS-PLAYER) TO PL-X(WS-BOB)
     MOVE PL-Y(WS-PLAYER) TO PL-Y(WS-BOB)
     MOVE PL-Z(WS-PLAYER) TO PL-Z(WS-BOB)
     MOVE 0 TO PL-YAW(WS-BOB) PL-PITCH(WS-BOB)
     COMPUTE PL-X(WS-PLAYER) = PL-X(WS-PLAYER) - 3
     COMPUTE WS-BZ = WS-CZ + 3
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-FLOOR WS-BZ WS-BEDROCK
     COMPUTE WS-X = WS-CX + 0.5
     COMPUTE WS-Y = WS-FLOOR + 1
     COMPUTE WS-Z = WS-CZ + 3.5
     CALL "CRYSTAL-SPAWN" USING WS-DIM WS-X WS-Y WS-Z WS-SHOW WS-CRYSTAL
     MOVE EN-ID(WS-CRYSTAL) TO WS-CRYSTAL-ID
*>   A bow drawn 20 ticks and released.
     CALL "RT-CLEAR-SLOTS" USING WS-BOB
     MOVE "bow" TO WS-KEY
     CALL "RT-GIVE1" USING WS-BOB WS-KEY WS-ONE
     CALL "TEST-USE-ITEM" USING WS-BOB-CONN
     MOVE 20 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "RT-RELEASE" USING WS-BOB-CONN
     MOVE 3 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "PJ-FIND" USING WS-CRYSTAL-ID WS-SLOT
     MOVE "acceptance CC-0223 When Bob's arrow hits the crystal Then it is destroyed" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SLOT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0223 Then its explosion (power 6, two blocks from the pig) hurts the pig: it lost health or died" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF EN-USED(WS-PIG) = 0 OR EN-ID(WS-PIG) NOT = WS-PIG-ID
         MOVE 1 TO TL-OBSERVED-N
     ELSE
         IF EN-HEALTH(WS-PIG) < WS-PIG-HEALTH
             MOVE 1 TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-CC0223-CRYSTAL-BLAST.
 COPY CORETEST.
 COPY RANGEDTEST.
