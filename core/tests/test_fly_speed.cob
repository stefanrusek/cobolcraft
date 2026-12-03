*> Implementation test (CC-0140; docs/protocol/18-mob-framework.md section 3.2.2 "Swimming and flying speeds", the table "One formula for every medium"
*> and its worked numbers): the distance a bee, a parrot and an allay cover in a tick with the flying move control.
*>   bee, parrot (generic travelInAir): the input (0, +-f, f) with f = modifier x flying_speed, normalised when longer than 1, times k = 0.02; drag 0.91 on every axis.
*>   allay (travelFlying with speed = f): the same input times k = f.
*>   Steady state D = k x input / 0.09: bee 0.1333 (modifier 1.0), 0.1571 (modifier 1.4, the input normalised), parrot 0.0889, allay 0.1111.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-FLY-SPEED.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 01 WS-CASE               PIC X(240).
 01 WS-E                  BINARY-DOUBLE.
 01 WS-O                  BINARY-DOUBLE.
 01 WS-PLAYER             BINARY-LONG.
 01 WS-DIM                BINARY-LONG.
 01 WS-FX                 FLOAT-LONG.
 01 WS-FY                 FLOAT-LONG.
 01 WS-FZ                 FLOAT-LONG.
 01 WS-YAW                FLOAT-SHORT VALUE 0.
 01 WS-EKEY               PIC X(112).
 01 WS-TYPE               BINARY-LONG.
 01 WS-ENTITY-ROW         PIC X(66).
 01 WS-STATUS             BINARY-LONG.
 01 WS-ROW                BINARY-LONG.
 01 WS-BEE                BINARY-LONG.
 01 WS-PARROT             BINARY-LONG.
 01 WS-ALLAY              BINARY-LONG.
 01 WS-I                  BINARY-LONG.
 01 WS-TICKS              BINARY-LONG.
 01 WS-WX                 FLOAT-LONG.
 01 WS-WY                 FLOAT-LONG.
 01 WS-WZ                 FLOAT-LONG.
 01 WS-RISE               FLOAT-LONG.
 01 WS-MOD                FLOAT-LONG.
 01 WS-TURN               FLOAT-LONG VALUE 20.
 01 WS-YAWF               FLOAT-SHORT.
 01 WS-STEP-Y             FLOAT-LONG.
 01 WS-STEP-Z             FLOAT-LONG.
 01 WS-FULL               BINARY-LONG.

 PROCEDURE DIVISION.
     CALL "MS-TEST-OPEN" USING WS-PLAYER
     MOVE 1000 TO CW-TIME
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE PL-X(WS-PLAYER) TO WS-FX
     COMPUTE WS-FY = PL-Y(WS-PLAYER) + 12
     MOVE PL-Z(WS-PLAYER) TO WS-FZ
     MOVE "minecraft:bee" TO WS-EKEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-EKEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-BEE
     MOVE "minecraft:parrot" TO WS-EKEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-EKEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-PARROT
     MOVE "minecraft:allay" TO WS-EKEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-EKEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-ALLAY
     MOVE 0 TO WS-FULL

*>   Bee, modifier 1.0: f = 0.6, the input (0, +-0.6, 0.6) is shorter than 1, so each axis gains 0.02 x 0.6 = 0.012 a tick.
     MOVE WS-BEE TO WS-ROW
     MOVE 1.0 TO WS-MOD
     MOVE 500 TO WS-RISE
     MOVE 1 TO WS-TICKS
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 bee from rest: the first tick covers 0.02 x 0.6 = 0.012 blocks forward (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Z * 100000
     MOVE 1200 TO WS-E
     PERFORM CHECK-N
     MOVE "test fly speed 18 3.2.2 bee from rest: the velocity kept after the 0.91 drag is 0.01092 (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-VZ(WS-BEE) * 100000
     MOVE 1092 TO WS-E
     PERFORM CHECK-N
     MOVE 200 TO WS-TICKS
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 bee steady state, modifier 1.0: 0.1333 blocks a tick forward (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Z * 100000
     MOVE 13333 TO WS-E
     PERFORM CHECK-N
     MOVE "test fly speed 18 3.2.2 bee steady state, target above: 0.1333 blocks a tick up (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Y * 100000
     MOVE 13333 TO WS-E
     PERFORM CHECK-N
     MOVE -500 TO WS-RISE
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 bee steady state, target below: 0.1333 blocks a tick down (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Y * 100000
     MOVE -13333 TO WS-E
     PERFORM CHECK-N
     MOVE 0 TO WS-RISE
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 bee steady state, level target (dy = 0): the vertical input points down (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Y * 100000
     MOVE -13333 TO WS-E
     PERFORM CHECK-N
*>   Bee, modifier 1.4 (BeeAttack): f = 0.84, the input (0, 0.84, 0.84) is longer than 1 and is normalised to (0, 0.70711, 0.70711).
     MOVE 1.4 TO WS-MOD
     MOVE 500 TO WS-RISE
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 bee steady state, modifier 1.4: normalised input, 0.02 x 0.70711 / 0.09 = 0.15713 forward (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Z * 100000
     MOVE 15713 TO WS-E
     PERFORM CHECK-N
*>   An input whose squared length is below 1.0E-7 is zeroed: modifier 0.0001 gives f = 0.00006.
     MOVE 0.0001 TO WS-MOD
     MOVE 1 TO WS-TICKS
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 bee, modifier 0.0001: an input shorter than sqrt(1.0E-7) is zeroed, no move (x 1000000000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = (WS-STEP-Z - WS-STEP-Y) * 1000000000
     MOVE 0 TO WS-E
     PERFORM CHECK-N
     MOVE 200 TO WS-TICKS
*>   Parrot: f = 0.4, 0.02 x 0.4 / 0.09.
     MOVE WS-PARROT TO WS-ROW
     MOVE 1.0 TO WS-MOD
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 parrot steady state, modifier 1.0: 0.02 x 0.4 / 0.09 = 0.08889 forward (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Z * 100000
     MOVE 8889 TO WS-E
     PERFORM CHECK-N
     MOVE "test fly speed 18 3.2.2 parrot steady state, target above: 0.08889 up (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Y * 100000
     MOVE 8889 TO WS-E
     PERFORM CHECK-N
*>   Allay: travelFlying with k = f = 0.1: 0.1 x 0.1 / 0.09.
     MOVE WS-ALLAY TO WS-ROW
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 allay steady state, modifier 1.0: 0.1 x 0.1 / 0.09 = 0.11111 forward (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Z * 100000
     MOVE 11111 TO WS-E
     PERFORM CHECK-N
     MOVE "test fly speed 18 3.2.2 allay steady state, target above: 0.11111 up (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Y * 100000
     MOVE 11111 TO WS-E
     PERFORM CHECK-N
*>   The whole mob tick (STDMOB-STEP): the same distance a tick, one drag of 0.91 a tick.
     MOVE 1 TO WS-FULL
     MOVE WS-BEE TO WS-ROW
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 bee in the mob tick (STDMOB-STEP), modifier 1.0: 0.1333 blocks a tick forward (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Z * 100000
     MOVE 13333 TO WS-E
     PERFORM CHECK-N
     MOVE WS-PARROT TO WS-ROW
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 parrot in the mob tick (STDMOB-STEP), modifier 1.0: 0.08889 forward (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Z * 100000
     MOVE 8889 TO WS-E
     PERFORM CHECK-N
     MOVE WS-ALLAY TO WS-ROW
     PERFORM FLY-TICKS
     MOVE "test fly speed 18 3.2.2 allay in the mob tick (STDMOB-STEP), modifier 1.0: 0.11111 forward (x 100000)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-STEP-Z * 100000
     MOVE 11111 TO WS-E
     PERFORM CHECK-N
     STOP RUN.

*> WS-TICKS ticks of WS-ROW from rest at the start point toward the point 500 blocks ahead (+z, yaw 0) and WS-RISE above; the row is put back
*> on the start point after every tick, so WS-STEP-Y and WS-STEP-Z are the distance of the last tick.
 FLY-TICKS.
     MOVE 0 TO EN-VX(WS-ROW) EN-VY(WS-ROW) EN-VZ(WS-ROW)
     MOVE 0 TO WS-YAWF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-TICKS
         MOVE WS-FX TO EN-X(WS-ROW)
         MOVE WS-FY TO EN-Y(WS-ROW)
         MOVE WS-FZ TO EN-Z(WS-ROW)
         MOVE WS-FX TO WS-WX
         COMPUTE WS-WY = WS-FY + WS-RISE
         COMPUTE WS-WZ = WS-FZ + 500
         IF WS-FULL = 1
             MOVE 0 TO EN-YAW(WS-ROW)
             MOVE WS-WX TO EN-FLY-X(WS-ROW)
             MOVE WS-WY TO EN-FLY-Y(WS-ROW)
             MOVE WS-WZ TO EN-FLY-Z(WS-ROW)
             MOVE WS-MOD TO EN-FLY-MOD(WS-ROW)
             MOVE 1 TO EN-FLY-ON(WS-ROW)
             CALL "STDMOB-STEP" USING WS-ROW
         ELSE
             CALL "M44-FLY-MOVE" USING WS-ROW WS-WX WS-WY WS-WZ WS-MOD WS-TURN WS-YAWF
         END-IF
         COMPUTE WS-STEP-Y = EN-Y(WS-ROW) - WS-FY
         COMPUTE WS-STEP-Z = EN-Z(WS-ROW) - WS-FZ
     END-PERFORM.

 CHECK-N.
     MOVE "N" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-E TO TL-EXPECTED-N
     MOVE WS-O TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-FLY-SPEED.
 COPY CORETEST.
 COPY MOBSPTEST.
