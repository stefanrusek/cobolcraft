*> Implementation test of the edges of a saved ender dragon coming back (CC-0224). Behaviour from docs/protocol:
*>   1 38 section 9.1 item 7 (findOrCreateDragon): a fight with no dragon UUID adopts the living dragon of its level on that tick: the dragon is the fight's, and its UUID is
*>     stored as the fight's dragon_uuid (45-9 section 3.1); no second dragon is made.
*>   2 45-9 section 2.1 (the DragonPhase row) and section 4 item 4: a saved DragonPhase outside 0 to 10 (99, -1) loads HOLDING_PATTERN (id 0, table 2.2); one inside the range
*>     (3, Landing) is that phase. The compound is an entity compound of 07 section 9.3, read by ENTITY-NBT-ONE.
*>   3 45-9 section 2.4: a dragon whose UUID is not the fight's runs without the fight; the core runs one dragon (DG-STATE), so a second saved dragon loaded while one exists
*>     is a row of its own, and the core's dragon (its network id and health) is unchanged.
*>   4 07 section 9.3 ("an entity ... that cannot be made is not created", core/src/entity-data.cob ENTITY-NBT-ONE): DRAGON-LOAD with the projectile table full (PJ-MAX rows,
*>     PROJSTATE.cpy) makes no row and leaves the core without a dragon.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-DRAGON-LOAD-EDGES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY PROJSTATE.
 COPY DRAGSTATE.
 COPY FIGHTRT.
 COPY ENDFIGHT.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-GET                 BINARY-LONG VALUE 3.
 01 WS-SET                 BINARY-LONG VALUE 4.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ROW2                BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-PASS                BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-SIT                 FLOAT-SHORT VALUE 0.
 01 WS-HEALTH              FLOAT-SHORT VALUE 0.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO2               BINARY-LONG VALUE 0.
 01 WS-ZERO3               BINARY-LONG VALUE 0.
 01 WS-ZERO4               BINARY-LONG VALUE 0.
 01 WS-UUID-INTS.
    05 WS-UUID-INT         BINARY-LONG OCCURS 4 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-DRAGONS             BINARY-LONG.
 01 WS-DG-ENT              BINARY-LONG.
 01 WS-DG-HP               FLOAT-LONG.
 01 WS-FILLED.
    05 WS-FILL             BINARY-LONG OCCURS 128 TIMES.
*> the compound of READ-DRAGON: Pos (WS-FX, WS-FY, WS-FZ), Health when WS-WITH-HEALTH 1, DragonPhase WS-PHASE when WS-WITH-PHASE 1
 01 WS-WITH-HEALTH         BINARY-LONG.
 01 WS-WITH-PHASE          BINARY-LONG.
 01 WS-PHASE               BINARY-LONG.
 01 WS-ID                  PIC X(22) VALUE "minecraft:ender_dragon".
 01 WS-ID-LENGTH           BINARY-LONG VALUE 22.
 01 WS-K-ID                PIC X(2) VALUE "id".
 01 WS-K-ID-LENGTH         BINARY-LONG VALUE 2.
 01 WS-K-HEALTH            PIC X(6) VALUE "Health".
 01 WS-K-HEALTH-LENGTH     BINARY-LONG VALUE 6.
 01 WS-K-PHASE             PIC X(11) VALUE "DragonPhase".
 01 WS-K-PHASE-LENGTH      BINARY-LONG VALUE 11.
 01 WS-K-POS               PIC X(3) VALUE "Pos".
 01 WS-K-POS-LENGTH        BINARY-LONG VALUE 3.
 01 WS-T-DOUBLE            BINARY-LONG VALUE 6.
 01 WS-THREE               BINARY-LONG VALUE 3.
 01 WS-ELEMENT             BINARY-LONG VALUE -1.
 PROCEDURE DIVISION.
     CALL "MS-TEST-OPEN" USING WS-PLAYER
     MOVE "N" TO TL-MODE
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY

*>   1 A fight with no dragon UUID, no pending scan, not killed, a player near (0, 128, 0) on its bar and a living dragon of the level that is not the fight's.
     MOVE WS-DIM TO FR-DIM
     MOVE 0 TO PL-X(WS-PLAYER) PL-Z(WS-PLAYER)
     MOVE 100 TO PL-Y(WS-PLAYER)
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     MOVE 0 TO EF-HAS-UUID EF-SCAN EF-KILLED EF-STAGE
     MOVE 0 TO EF-UUID(1) EF-UUID(2) EF-UUID(3) EF-UUID(4)
     CALL "END-FIGHT-IO" USING WS-SET END-FIGHT
     MOVE 0.5 TO WS-FX WS-FZ
     MOVE 128 TO WS-FY
     CALL "DRAGON-SPAWN" USING WS-DIM WS-FX WS-FY WS-FZ WS-ROW
     MOVE 0 TO DG-FIGHT FR-HAS-DRAGON
     MOVE 1 TO FR-BAR-N
     MOVE PL-UUID(WS-PLAYER) TO FR-BAR-PLAYER(1)
     MOVE 1 TO FR-TICKS
     CALL "FIGHT-TICK"
     CALL "END-FIGHT-IO" USING WS-GET END-FIGHT
     MOVE "dragon load edges: a fight without a dragon UUID adopts the living dragon (it is the fight's; 38 9.1 item 7)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE DG-FIGHT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "ENTITY-UUID-INTS" USING EN-UUID(WS-ROW) WS-UUID-INTS
     MOVE "dragon load edges: the adopted dragon's UUID is the fight's dragon_uuid (45-9 3.1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF EF-HAS-UUID = 1 AND EF-UUID(1) = WS-UUID-INT(1) AND EF-UUID(2) = WS-UUID-INT(2) AND EF-UUID(3) = WS-UUID-INT(3) AND EF-UUID(4) = WS-UUID-INT(4)
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM COUNT-DRAGONS
     MOVE "dragon load edges: adopting makes no second dragon (one ender dragon row)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-DRAGONS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   the fight stops here: no bar members, so later rows are not adopted by a tick
     MOVE 0 TO FR-BAR-N FR-DIM
     CALL "ENTITY-REMOVE" USING WS-ROW
     MOVE 0 TO DG-ENT DG-FIGHT

*>   2 DragonPhase outside 0 to 10 loads HOLDING_PATTERN (0); one inside is that phase.
     MOVE 0 TO WS-WITH-HEALTH
     MOVE 1 TO WS-WITH-PHASE
     MOVE 99 TO WS-PHASE
     PERFORM READ-DRAGON
     MOVE "dragon load edges: a saved dragon with DragonPhase 99 is the core's dragon" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         IF DG-ENT = EN-ID(WS-ROW)
             MOVE 1 TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "dragon load edges: DragonPhase 99 loads HOLDING_PATTERN, id 0 (45-9 2.1, 2.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE DG-PHASE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM DROP-DRAGON
     MOVE -1 TO WS-PHASE
     PERFORM READ-DRAGON
     MOVE "dragon load edges: DragonPhase -1 loads HOLDING_PATTERN, id 0 (45-9 2.1)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE DG-PHASE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM DROP-DRAGON
     MOVE 3 TO WS-PHASE
     PERFORM READ-DRAGON
     MOVE "dragon load edges: DragonPhase 3 loads Landing, id 3 (45-9 2.1, 2.2)" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE DG-PHASE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   3 A second saved dragon while the core has one: a row of its own; the core's dragon keeps its id and health.
     MOVE DG-ENT TO WS-DG-ENT
     MOVE DG-HP TO WS-DG-HP
     MOVE WS-ROW TO WS-ROW2
     MOVE 1 TO WS-WITH-HEALTH
     MOVE 50 TO WS-HEALTH
     MOVE 0 TO WS-WITH-PHASE
     ADD 4 TO WS-FX
     PERFORM READ-DRAGON
     MOVE "dragon load edges: a second saved dragon loads as a row of its own" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0 AND WS-ROW NOT = WS-ROW2
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "dragon load edges: the core's dragon is still the first one (45-9 2.4: the second runs without the fight)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF DG-ENT = WS-DG-ENT AND DG-HP = WS-DG-HP AND DG-ENT NOT = EN-ID(WS-ROW)
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "ENTITY-REMOVE" USING WS-ROW
     MOVE WS-ROW2 TO WS-ROW
     PERFORM DROP-DRAGON

*>   4 The projectile table is full: DRAGON-LOAD makes no row and the core has no dragon.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PJ-MAX
         MOVE 0 TO WS-FILL(WS-I)
         IF PJ-ENT(WS-I) = 0
             MOVE 1 TO WS-FILL(WS-I)
             MOVE 999999 TO PJ-ENT(WS-I)
         END-IF
     END-PERFORM
     MOVE 7 TO WS-ROW
     CALL "DRAGON-LOAD" USING WS-DIM WS-FX WS-FY WS-FZ WS-YAW WS-ZERO WS-HEALTH WS-ZERO2 WS-ZERO3 WS-ZERO4 WS-SIT WS-ROW
     MOVE "dragon load edges: a dragon that cannot be made (projectile table full) gives no row (07 9.3)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-ROW TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "DRAGON-ROW" USING WS-ROW
     MOVE "dragon load edges: the core has no dragon after it" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-ROW TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PJ-MAX
         IF WS-FILL(WS-I) = 1
             MOVE 0 TO PJ-ENT(WS-I)
         END-IF
     END-PERFORM
     STOP RUN.

*> An ender dragon compound (07 section 9.3: id, Pos, then Health and DragonPhase as set) read by ENTITY-NBT-ONE into WS-ROW (0: none).
 READ-DRAGON.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "NBT-WRITE-STRING" USING PB-BUFFER WS-K-ID WS-K-ID-LENGTH WS-ID WS-ID-LENGTH
     IF WS-WITH-HEALTH = 1
         CALL "NBT-WRITE-FLOAT" USING PB-BUFFER WS-K-HEALTH WS-K-HEALTH-LENGTH WS-HEALTH
     END-IF
     IF WS-WITH-PHASE = 1
         CALL "NBT-WRITE-INT" USING PB-BUFFER WS-K-PHASE WS-K-PHASE-LENGTH WS-PHASE
     END-IF
     CALL "NBT-WRITE-LIST-BEGIN" USING PB-BUFFER WS-K-POS WS-K-POS-LENGTH WS-T-DOUBLE WS-THREE
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WS-K-POS WS-ELEMENT WS-FX
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WS-K-POS WS-ELEMENT WS-FY
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WS-K-POS WS-ELEMENT WS-FZ
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     MOVE 0 TO PB-POS
     MOVE 0 TO WS-ROW
     CALL "ENTITY-NBT-ONE" USING WS-DIM PB-BUFFER WS-ROW WS-PASS.

*> Removes row WS-ROW (when there is one) and leaves the core without a dragon.
 DROP-DRAGON.
     IF WS-ROW > 0
         CALL "ENTITY-REMOVE" USING WS-ROW
     END-IF
     MOVE 0 TO DG-ENT DG-FIGHT.

*> WS-DRAGONS: the used rows of the ender dragon's type (the type of the core's dragon row WS-ROW).
 COUNT-DRAGONS.
     MOVE 0 TO WS-DRAGONS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-TYPE(WS-I) = EN-TYPE(WS-ROW)
             ADD 1 TO WS-DRAGONS
         END-IF
     END-PERFORM.
 END PROGRAM TEST-DRAGON-LOAD-EDGES.
 COPY CORETEST.
 COPY MOBSPTEST.
