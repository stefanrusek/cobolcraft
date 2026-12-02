*> Acceptance test of CC-0117, core side (docs/protocol/18 section 1.4 mob flags and living flags, 18 RangedBowAttackGoal, 20 section 5 the bow goal,
*> 54 section 2.3, 58 section 2.1): a spawned skeleton holds a bow and its viewers are sent Set Equipment with it; while the bow goal runs (a target and
*> a bow in the hand) the aggressive bit (4) of the mob flags (Set Entity Data index 15) is set; the living flags (index 8) say "using an item" (1) from
*> the tick the skeleton starts to draw until the tick it shoots, 20 ticks later; the next draw starts when the attack interval (40 on Normal) has run
*> down; a player who starts to track the skeleton is sent the bow and both flags; a skeleton that loses its target clears both. Ticks are counted
*> from the tick the skeleton took its target.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0117-BOW-FLAGS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CONTENT.
 COPY BRWORLD.
 COPY XORO.
 COPY TESTLIB.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-CONN                BINARY-LONG.
 01 WS-CONN2               BINARY-LONG.
 01 WS-NAME2               PIC X(16) VALUE "Brenda".
 01 WS-NAME2-LENGTH        BINARY-LONG VALUE 6.
 01 WS-DIM                 BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-KEY                 PIC X(112).
 01 WS-TYPE                BINARY-LONG.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-ITEM                BINARY-LONG.
 01 WS-ITEM-ROW            PIC X(270).
 01 WS-STATUS              BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-SEED                BINARY-DOUBLE UNSIGNED.
 01 WS-ARROW-TYPE          BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-NONE                BINARY-LONG VALUE -1.
 01 WS-NONE-2              BINARY-LONG VALUE -1.
 01 WS-T                   BINARY-LONG.
 01 WS-T0                  BINARY-LONG.
 01 WS-REL                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-LOG                 PIC X(400).
 01 WS-E                   PIC -(8)9.
 01 WS-FX                  BINARY-LONG.
 01 WS-FY                  BINARY-LONG.
 01 WS-FZ                  BINARY-LONG.
 01 WS-SIZE                BINARY-LONG VALUE 24.
 01 WS-KIND                BINARY-LONG VALUE 1.
 PROCEDURE DIVISION.
     CALL "MS-TEST-OPEN" USING WS-PLAYER
     MOVE PL-CONN(WS-PLAYER) TO WS-CONN
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE 18000 TO CW-TIME
     CALL "ARROW-TYPE" USING WS-ARROW-TYPE
     MOVE "minecraft:skeleton" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE "minecraft:bow" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-ITEM WS-ITEM-ROW WS-STATUS
     COMPUTE WS-X = PL-X(WS-PLAYER) + 6
     MOVE PL-Y(WS-PLAYER) TO WS-Y
     MOVE PL-Z(WS-PLAYER) TO WS-Z
*>   A stone floor under the player and the skeleton, the space over it empty.
     COMPUTE WS-FX = FUNCTION INTEGER(PL-X(WS-PLAYER)) - 8
     COMPUTE WS-FY = FUNCTION INTEGER(PL-Y(WS-PLAYER)) - 1
     COMPUTE WS-FZ = FUNCTION INTEGER(PL-Z(WS-PLAYER)) - 12
     CALL "MS-TEST-FLOOR" USING WS-DIM WS-FX WS-FZ WS-SIZE WS-FY WS-KIND
     MOVE SPACES TO WS-LOG
     CALL "ARMS-EVENTS" USING WS-CONN WS-NONE WS-NONE-2 WS-ARROW-TYPE WS-LOG
*>   A skeleton without armour (the armour roll of the seed is looked for), a creative player for now: no target.
     MOVE 1 TO PL-MODE(WS-PLAYER)
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 50 OR WS-ROW > 0
         MOVE WS-I TO WS-SEED
         CALL "XORO-SEED" USING WS-SEED XR-STATE
         CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-X WS-Y WS-Z WS-YAW WS-ROW
         CALL "STDMOB-FINALIZE" USING XR-STATE WS-ROW
         IF EN-EQUIP(WS-ROW) > 0 OR EN-LEFTY(WS-ROW) = 1
             CALL "ENTITY-REMOVE" USING WS-ROW
             MOVE 0 TO WS-ROW
         END-IF
     END-PERFORM
     MOVE EN-ID(WS-ROW) TO WS-ID
     CALL "TEST-TICKS" USING WS-ONE
     MOVE SPACES TO WS-LOG
     CALL "ARMS-EVENTS" USING WS-CONN WS-ID WS-NONE WS-ARROW-TYPE WS-LOG
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0117-1 Given a skeleton spawns near a player, When the player's packets are read, Then Set Equipment gives its main hand (slot 0) the bow and no flag is sent" TO TL-CASE
     MOVE WS-ITEM TO WS-E
     MOVE SPACES TO TL-EXPECTED
     STRING "E0=" FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-EXPECTED
     MOVE WS-LOG TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The player is in survival: the skeleton takes it as its target and the bow goal runs.
     MOVE 0 TO PL-MODE(WS-PLAYER)
     MOVE SPACES TO WS-LOG
     MOVE -1 TO WS-T0
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 140 OR (WS-T0 >= 0 AND WS-T - WS-T0 > 85)
         CALL "TEST-TICKS" USING WS-ONE
         IF WS-T0 < 0 AND EN-TARGET(WS-ROW) > 0
             MOVE WS-T TO WS-T0
         END-IF
         COMPUTE WS-REL = WS-T - WS-T0
         MOVE 20 TO PL-HEALTH(WS-PLAYER)
         CALL "ARMS-EVENTS" USING WS-CONN WS-ID WS-REL WS-ARROW-TYPE WS-LOG
     END-PERFORM
     MOVE "acceptance CC-0117-2 Given the skeleton takes a target, When 85 ticks run, Then it is aggressive at once, draws for 20 ticks, shoots, and draws again 40 ticks after the shot" TO TL-CASE
     MOVE "0A1 0L1 20arrow 20L0 60L1 80arrow 80L0" TO TL-EXPECTED
     MOVE WS-LOG TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   40 more ticks: the third draw started at 120. A second player joins and starts to track the skeleton.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 40
         CALL "TEST-TICKS" USING WS-ONE
         MOVE 20 TO PL-HEALTH(WS-PLAYER)
     END-PERFORM
     CALL "TEST-JOIN-UNDRAINED" USING WS-NAME2 WS-NAME2-LENGTH WS-CONN2
     MOVE 1 TO PL-MODE(CN-PLAYER(WS-CONN2))
     CALL "TEST-TICKS" USING WS-ONE
     MOVE SPACES TO WS-LOG
     CALL "ARMS-EVENTS" USING WS-CONN2 WS-ID WS-NONE WS-ARROW-TYPE WS-LOG
     MOVE "acceptance CC-0117-3 Given the skeleton is drawing its bow, When another player starts to track it, Then that player is sent the bow, the aggressive bit and the using flag" TO TL-CASE
     MOVE SPACES TO TL-EXPECTED
     STRING "E0=" FUNCTION TRIM(WS-E) " A1 L1" DELIMITED BY SIZE INTO TL-EXPECTED
     MOVE WS-LOG TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The target becomes creative: the goal stops.
     MOVE SPACES TO WS-LOG
     CALL "ARMS-EVENTS" USING WS-CONN WS-ID WS-NONE WS-ARROW-TYPE WS-LOG
     MOVE 1 TO PL-MODE(WS-PLAYER)
     MOVE 3 TO WS-I
     CALL "TEST-TICKS" USING WS-I
     MOVE SPACES TO WS-LOG
     CALL "ARMS-EVENTS" USING WS-CONN WS-ID WS-NONE WS-ARROW-TYPE WS-LOG
     MOVE "acceptance CC-0117-4 Given the skeleton is drawing, When its target is no longer a survival player, Then it stops using the bow and is no longer aggressive" TO TL-CASE
     MOVE "L0 A0" TO TL-EXPECTED
     MOVE WS-LOG TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-CC0117-BOW-FLAGS.
 COPY CORETEST.
 COPY MOBSPTEST.
 COPY ARMSTEST.
