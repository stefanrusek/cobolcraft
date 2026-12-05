*> Acceptance test of CC-0118, core side (docs/protocol/18 ZombieAttackGoal and MeleeAttackGoal, 18 section 1.4 mob flags, 54 sections 2.1 and 2.3): a zombie
*> with a target counts raiseArmTicks from 1 on the tick it takes the target and is aggressive (bit 4 of the mob flags, Set Entity Data index 15) from
*> the tick the counter is 5 while its attack timer is below 10; an attack swings the main hand (Swing Animation: hand 0, whack 1, 6 ticks), sets the
*> timer to 20 and so clears the bit until the timer is 9, 11 ticks later; the next attack comes 20 ticks after the first; a zombie that loses its target
*> clears the bit.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0118-ZOMBIE-ARMS.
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
 01 WS-T                   BINARY-LONG.
 01 WS-T0                  BINARY-LONG.
 01 WS-REL                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-LOG                 PIC X(400).
 01 WS-E                   PIC -(8)9.
 01 WS-TA                  BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-EA                  PIC -(8)9.
 01 WS-EB                  PIC -(8)9.
 01 WS-EC                  PIC -(8)9.
 01 WS-ED                  PIC -(8)9.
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
     MOVE "minecraft:zombie" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     COMPUTE WS-X = PL-X(WS-PLAYER) + 6
     MOVE PL-Y(WS-PLAYER) TO WS-Y
     MOVE PL-Z(WS-PLAYER) TO WS-Z
     COMPUTE WS-FX = FUNCTION INTEGER(PL-X(WS-PLAYER)) - 8
     COMPUTE WS-FY = FUNCTION INTEGER(PL-Y(WS-PLAYER)) - 1
     COMPUTE WS-FZ = FUNCTION INTEGER(PL-Z(WS-PLAYER)) - 12
     CALL "MS-TEST-FLOOR" USING WS-DIM WS-FX WS-FZ WS-SIZE WS-FY WS-KIND
*>   An adult zombie with an empty hand (no finalize: no equipment, right-handed), a creative player for now: no target.
     MOVE 1 TO PL-MODE(WS-PLAYER)
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-X WS-Y WS-Z WS-YAW WS-ROW
     MOVE EN-ID(WS-ROW) TO WS-ID
     MOVE 3 TO WS-I
     CALL "TEST-TICKS" USING WS-I
     MOVE SPACES TO WS-LOG
     CALL "ARMS-EVENTS" USING WS-CONN WS-ID WS-NONE WS-ARROW-TYPE WS-LOG
     MOVE "T" TO TL-MODE
     MOVE "acceptance CC-0118-1 Given a zombie without a target, When ticks run, Then no flag and no swing is sent" TO TL-CASE
     MOVE SPACES TO TL-EXPECTED
     MOVE WS-LOG TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The player is in survival: the zombie takes it as its target (tick 0) and walks to it.
     MOVE 0 TO PL-MODE(WS-PLAYER)
     MOVE SPACES TO WS-LOG
     MOVE -1 TO WS-T0 WS-TA
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 400 OR (WS-TA >= 0 AND WS-T - WS-T0 > WS-TA + 31)
         CALL "TEST-TICKS" USING WS-ONE
         IF WS-T0 < 0 AND EN-TARGET(WS-ROW) > 0
             MOVE WS-T TO WS-T0
         END-IF
         COMPUTE WS-REL = WS-T - WS-T0
         MOVE 20 TO PL-HEALTH(WS-PLAYER)
         CALL "ARMS-EVENTS" USING WS-CONN WS-ID WS-REL WS-ARROW-TYPE WS-LOG
         MOVE 0 TO WS-N
         INSPECT WS-LOG TALLYING WS-N FOR ALL "S"
         IF WS-TA < 0 AND WS-N > 0
             MOVE WS-REL TO WS-TA
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0118-2 Given the zombie takes a target at tick 0, When it reaches the player and attacks at tick a, Then: 4 aggressive; a swing, not aggressive; a+11 aggressive; a+20 swing, not aggressive; a+31 aggressive" TO TL-CASE
     MOVE WS-TA TO WS-EA
     COMPUTE WS-EB = WS-TA + 11
     COMPUTE WS-EC = WS-TA + 20
     COMPUTE WS-ED = WS-TA + 31
     MOVE SPACES TO TL-EXPECTED
     STRING "4A1 " FUNCTION TRIM(WS-EA) "S01/6 " FUNCTION TRIM(WS-EA) "A0 " FUNCTION TRIM(WS-EB) "A1 "
         FUNCTION TRIM(WS-EC) "S01/6 " FUNCTION TRIM(WS-EC) "A0 " FUNCTION TRIM(WS-ED) "A1" DELIMITED BY SIZE INTO TL-EXPECTED
     MOVE WS-LOG TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0118-2 the zombie walked more than 4 ticks before its first attack" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-TA > 4
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "T" TO TL-MODE

*>   A second player starts to track the aggressive zombie.
     CALL "TEST-JOIN-UNDRAINED" USING WS-NAME2 WS-NAME2-LENGTH WS-CONN2
     MOVE 1 TO PL-MODE(CN-PLAYER(WS-CONN2))
     MOVE SPACES TO WS-LOG
     CALL "ARMS-EVENTS" USING WS-CONN2 WS-ID WS-NONE WS-ARROW-TYPE WS-LOG
     MOVE "acceptance CC-0118-3 Given the zombie is aggressive, When another player starts to track it, Then that player is sent the aggressive bit" TO TL-CASE
     MOVE "A1" TO TL-EXPECTED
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
     MOVE "acceptance CC-0118-4 Given the zombie is aggressive, When its target is no longer a survival player, Then it is no longer aggressive" TO TL-CASE
     MOVE "A0" TO TL-EXPECTED
     MOVE WS-LOG TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-CC0118-ZOMBIE-ARMS.
 COPY CORETEST.
 COPY MOBSPTEST.
 COPY ARMSTEST.
