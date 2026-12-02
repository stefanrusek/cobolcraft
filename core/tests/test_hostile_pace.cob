*> Implementation test (docs/protocol/18-mob-framework.md sections 3.2.1, 3.2 item 7 and 4.2; 20-mobs-overworld-hostile.md sections 4.1, 4.3 and 5): the pace of a
*> zombie, a husk, a baby zombie and a skeleton in the whole mob tick (MOBS-TICK) on flat stone at difficulty normal.
*>   chase: (movement_speed x modifier) squared / 0.454 blocks a tick: zombie and husk 0.23 x 1.0: 0.11652; baby zombie 0.23 x 1.5: 0.26217; skeleton 0.25 x 1.0: 0.13767.
*>   strafe of the bow goal: speed 0.25 x 0.25, inputs 0.5 forward and 0.5 sideways: 0.0625 x sqrt(0.5) / 0.454 = 0.09734.
*>   the bow: attackTime 40 after a shot (not Hard), then 20 ticks of use: 60 ticks from shot to shot.
*>   the melee attack: every 20 ticks; in reach while the boxes are nearer than 0.8283 on x and z: 0.3 + 0.8283 + 0.3 = 1.4283 between the centres.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-HOSTILE-PACE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY BRWORLD.
 01 WS-NAME                PIC X(16) VALUE "Stefan".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 6.
 01 WS-CONN                BINARY-LONG.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-SKEY                PIC X(112).
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-MOB                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-FLOOR               BINARY-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-SIZE                BINARY-LONG VALUE 61.
 01 WS-KIND1               BINARY-LONG VALUE 1.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-PX                  FLOAT-LONG.
 01 WS-GAP                 FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PREV-X              FLOAT-LONG.
 01 WS-PREV-Z              FLOAT-LONG.
 01 WS-STEP                FLOAT-LONG.
 01 WS-SUM                 FLOAT-LONG.
 01 WS-BABY                BINARY-LONG.
 01 WS-FROM                BINARY-LONG.
 01 WS-TO                  BINARY-LONG.
 01 WS-HOLD                BINARY-LONG.
 01 WS-PREV-DRAW           BINARY-LONG.
 01 WS-PREV-CD             BINARY-LONG.
 01 WS-LAST                BINARY-LONG.
 01 WS-GAP-TICKS           BINARY-LONG.
 01 WS-EVENTS              BINARY-LONG.
 01 WS-HITS                BINARY-LONG.
 01 WS-MEAN                BINARY-LONG.
 01 WS-E                   BINARY-DOUBLE.
 01 WS-O                   BINARY-DOUBLE.
 01 WS-CASE                PIC X(240).

 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE 1 TO CS-HOSTILE-MOBS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-STANDARD-TABLES"
     CALL "BR-WORLD-READY"
     MOVE 2 TO BW-DIFFICULTY
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-PLAYER
     MOVE 0 TO PL-MODE(WS-PLAYER)
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE "minecraft:stone" TO WS-SKEY
     CALL "MS-TEST-STATE" USING WS-SKEY WS-STONE
     COMPUTE WS-CX = FUNCTION INTEGER(PL-X(WS-PLAYER))
     COMPUTE WS-CZ = FUNCTION INTEGER(PL-Z(WS-PLAYER))
     COMPUTE WS-FLOOR = FUNCTION INTEGER(PL-Y(WS-PLAYER)) + 40
     COMPUTE WS-X0 = WS-CX - 30
     COMPUTE WS-Z0 = WS-CZ - 30
     CALL "MS-TEST-FLOOR" USING WS-DIM WS-X0 WS-Z0 WS-SIZE WS-FLOOR WS-KIND1
     COMPUTE WS-FY = WS-FLOOR + 1
     COMPUTE WS-FZ = WS-CZ + 0.5
     COMPUTE WS-FX = WS-CX - 16 + 0.5
     MOVE WS-FY TO PL-Y(WS-PLAYER)
     MOVE WS-FZ TO PL-Z(WS-PLAYER)

*>   Chase: the target 30 blocks east, the mean step of ticks 21 to 60.
     MOVE 30 TO WS-GAP
     MOVE 60 TO WS-N
     MOVE 21 TO WS-FROM
     MOVE 60 TO WS-TO
     MOVE 0 TO WS-HOLD
     MOVE "minecraft:zombie" TO WS-KEY
     MOVE 0 TO WS-BABY
     PERFORM RUN-MOB
     MOVE "test hostile pace 18 3.2.1 zombie chase: mean blocks a tick 0.11652 (x 100000, to 1 percent)" TO WS-CASE
     MOVE 11652 TO WS-E
     PERFORM CHECK-PACE
     MOVE "minecraft:husk" TO WS-KEY
     PERFORM RUN-MOB
     MOVE "test hostile pace 20 4.3 husk chase: mean blocks a tick 0.11652 (x 100000, to 1 percent)" TO WS-CASE
     MOVE 11652 TO WS-E
     PERFORM CHECK-PACE
     MOVE "minecraft:zombie" TO WS-KEY
     MOVE 1 TO WS-BABY
     PERFORM RUN-MOB
     MOVE "test hostile pace 20 4.1 baby zombie chase (+0.5 multiplied-base): mean blocks a tick 0.26217 (x 100000, to 1 percent)" TO WS-CASE
     MOVE 26217 TO WS-E
     PERFORM CHECK-PACE
*>   The skeleton (follow range 16) paths to a target in the radius while its seeTime is below 20: the target 14 blocks east, the steps of ticks 3 to 18.
     MOVE 0 TO WS-BABY
     MOVE "minecraft:skeleton" TO WS-KEY
     MOVE 14 TO WS-GAP
     MOVE 18 TO WS-N
     MOVE 3 TO WS-FROM
     MOVE 18 TO WS-TO
     PERFORM RUN-MOB
     MOVE "test hostile pace 20 5 skeleton approach (bow goal 1.0): mean blocks a tick 0.13767 (x 100000, to 1 percent)" TO WS-CASE
     MOVE 13767 TO WS-E
     PERFORM CHECK-PACE

*>   Strafe and the bow: the target 10 blocks east (between the quarter and three quarters of the radius 15), 400 ticks; the steps of ticks 41 to 400.
     MOVE 10 TO WS-GAP
     MOVE 400 TO WS-N
     MOVE 41 TO WS-FROM
     MOVE 400 TO WS-TO
     PERFORM RUN-MOB
     MOVE "test hostile pace 18 3.2 item 7 skeleton strafe: mean blocks a tick 0.09734 (x 100000, to 1 percent)" TO WS-CASE
     MOVE 9734 TO WS-E
     PERFORM CHECK-PACE
     MOVE "test hostile pace 20 5 skeleton bow at difficulty normal: 60 ticks from shot to shot (40 + 20 of use)" TO WS-CASE
     MOVE 60 TO WS-E
     MOVE WS-GAP-TICKS TO WS-O
     PERFORM CHECK-N
     MOVE "test hostile pace 20 5 skeleton bow: it shot more than once in 400 ticks" TO WS-CASE
     MOVE 1 TO WS-E
     MOVE 0 TO WS-O
     IF WS-EVENTS > 1
         MOVE 1 TO WS-O
     END-IF
     PERFORM CHECK-N

*>   The zombie's attack: held at 1.0 from the target, 100 ticks: the ticks from hit to hit.
     MOVE "minecraft:zombie" TO WS-KEY
     MOVE 1.0 TO WS-GAP
     MOVE 100 TO WS-N
     MOVE 1 TO WS-HOLD
     PERFORM RUN-MOB
     MOVE "test hostile pace 18 4.2 MeleeAttackGoal zombie: 20 ticks from hit to hit" TO WS-CASE
     MOVE 20 TO WS-E
     MOVE WS-GAP-TICKS TO WS-O
     PERFORM CHECK-N
*>   Reach: held with the centres 1.42 apart it hits, 1.44 apart it does not (0.3 + 0.8283 + 0.3 = 1.4283).
     MOVE 1.42 TO WS-GAP
     MOVE 60 TO WS-N
     PERFORM RUN-MOB
     MOVE "test hostile pace 18 4.2 melee range zombie: centres 1.42 apart, it hits" TO WS-CASE
     MOVE 1 TO WS-E
     MOVE 0 TO WS-O
     IF WS-EVENTS > 0
         MOVE 1 TO WS-O
     END-IF
     PERFORM CHECK-N
     MOVE 1.44 TO WS-GAP
     PERFORM RUN-MOB
     MOVE "test hostile pace 18 4.2 melee range zombie: centres 1.44 apart, it does not hit" TO WS-CASE
     MOVE 0 TO WS-E
     MOVE WS-EVENTS TO WS-O
     PERFORM CHECK-N
     STOP RUN.

*> One mob of WS-KEY (a baby with WS-BABY 1) at the west point, the player WS-GAP blocks east of it, WS-N ticks of MOBS-TICK at night. WS-HOLD 1 puts the mob
*> back on its point before every tick. Out: the mean step of ticks WS-FROM to WS-TO, x 100000 (WS-MEAN); WS-EVENTS the shots
*> (the bow released with the attack timer set) or hits (the attack timer set from 0) and WS-GAP-TICKS the ticks between the last two.
 RUN-MOB.
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     COMPUTE WS-PX = WS-FX + WS-GAP
     MOVE WS-PX TO PL-X(WS-PLAYER)
     MOVE 20 TO PL-HEALTH(WS-PLAYER)
     MOVE 16001 TO CW-TIME
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-MOB
     MOVE WS-BABY TO EN-VARIANT(WS-MOB)
     MOVE 0 TO WS-SUM WS-EVENTS WS-LAST WS-GAP-TICKS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         ADD 1 TO CW-TIME
         MOVE 20 TO PL-HEALTH(WS-PLAYER)
         MOVE WS-PX TO PL-X(WS-PLAYER)
         MOVE WS-FZ TO PL-Z(WS-PLAYER)
         IF WS-HOLD = 1
             MOVE WS-FX TO EN-X(WS-MOB)
             MOVE WS-FZ TO EN-Z(WS-MOB)
             MOVE 0 TO EN-VX(WS-MOB) EN-VZ(WS-MOB)
         END-IF
         MOVE EN-X(WS-MOB) TO WS-PREV-X
         MOVE EN-Z(WS-MOB) TO WS-PREV-Z
         MOVE EN-DRAW(WS-MOB) TO WS-PREV-DRAW
         MOVE EN-COOLDOWN(WS-MOB) TO WS-PREV-CD
         CALL "MOBS-TICK"
         COMPUTE WS-STEP = FUNCTION SQRT((EN-X(WS-MOB) - WS-PREV-X) ** 2 + (EN-Z(WS-MOB) - WS-PREV-Z) ** 2)
         IF WS-I >= WS-FROM AND WS-I <= WS-TO
             ADD WS-STEP TO WS-SUM
         END-IF
         IF (WS-PREV-DRAW > 0 AND EN-DRAW(WS-MOB) = 0 AND EN-SHOOT-TIME(WS-MOB) > 0)
                 OR (WS-HOLD = 1 AND EN-COOLDOWN(WS-MOB) > WS-PREV-CD)
             ADD 1 TO WS-EVENTS
             IF WS-LAST > 0
                 COMPUTE WS-GAP-TICKS = WS-I - WS-LAST
             END-IF
             MOVE WS-I TO WS-LAST
         END-IF
     END-PERFORM
     COMPUTE WS-MEAN ROUNDED = WS-SUM / (WS-TO - WS-FROM + 1) * 100000
     CALL "ENTITY-REMOVE" USING WS-MOB.

*> Within 1 percent of the documented figure the observed value is reported as the expected one; otherwise as measured.
 CHECK-PACE.
     MOVE WS-MEAN TO WS-O
     IF FUNCTION ABS(WS-MEAN - WS-E) * 100 <= WS-E
         MOVE WS-E TO WS-O
     END-IF
     PERFORM CHECK-N.

 CHECK-N.
     MOVE "N" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-E TO TL-EXPECTED-N
     MOVE WS-O TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-HOSTILE-PACE.
 COPY CORETEST.
 COPY MOBSPTEST.
