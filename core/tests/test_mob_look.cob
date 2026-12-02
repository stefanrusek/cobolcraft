*> Implementation test (CC-0104; docs/protocol/44-8 section 15.11): a standard mob keeps a head yaw and a body yaw apart from its entity yaw. A cow of a
*> real test world (MS-TEST-OPEN) is stepped by MOB-HEAD-TICK; the expected numbers are those of the worked examples A and D of 15.11.2, of the look
*> control (15.11.4) and of the look goal (15.11.6), worked out here from the documents.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOB-LOOK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY PROTO REPLACING LEADING ==PB-== BY ==TP-==.
 01 WS-CASE               PIC X(240).
 01 WS-E                  BINARY-DOUBLE.
 01 WS-O                  BINARY-DOUBLE.
 01 WS-PLAYER             BINARY-LONG.
 01 WS-DIM                BINARY-LONG.
 01 WS-FX                 FLOAT-LONG.
 01 WS-FY                 FLOAT-LONG.
 01 WS-FZ                 FLOAT-LONG.
 01 WS-OX                 FLOAT-LONG.
 01 WS-OZ                 FLOAT-LONG.
 01 WS-YAW                FLOAT-SHORT VALUE 0.
 01 WS-EKEY               PIC X(112).
 01 WS-TYPE               BINARY-LONG.
 01 WS-ENTITY-ROW         PIC X(66).
 01 WS-STATUS             BINARY-LONG.
 01 WS-ROW                BINARY-LONG.
 01 WS-SLIME              BINARY-LONG.
 01 WS-T                  BINARY-LONG.
 01 WS-TRACK              BINARY-LONG.
 01 WS-UPD                BINARY-LONG.
 01 WS-TEXT               PIC X(1024).
 01 WS-CAPACITY           BINARY-LONG VALUE 256.
 01 WS-PID                BINARY-LONG.
 01 WS-A                  BINARY-LONG.
 01 WS-UUID               PIC X(16).
 01 WS-D                  FLOAT-LONG.
 01 WS-V0                 FLOAT-LONG.
 01 WS-V1                 FLOAT-LONG.
 01 WS-V2                 FLOAT-LONG.
 01 WS-ANGLE              FLOAT-SHORT.
 01 WS-HEADS              PIC X(60).
 01 WS-BODIES             PIC X(60).
 01 WS-NUM                PIC -(4)9.
 01 WS-PTR                BINARY-LONG.
 01 WS-MODE               BINARY-LONG.
 01 WS-ONE                BINARY-LONG VALUE 1.
 01 WS-FIRST-LOOK         BINARY-LONG.
 01 WS-FIRST-RANDOM       BINARY-LONG.
 01 WS-WANT-LOOK          BINARY-LONG.
 01 WS-WANT-TIME          BINARY-LONG.
 01 WS-GOT-TIME           BINARY-LONG.
 01 WS-RANDOM-TIME        BINARY-LONG.
 01 WS-LENGTH             BINARY-LONG.
 01 WS-Q                  BINARY-DOUBLE.
 01 WS-COUNT              BINARY-LONG VALUE 3.
 01 WS-ARGS.
    05 WS-ARG             BINARY-DOUBLE OCCURS 16 TIMES.
 01 WS-R                  BINARY-DOUBLE.

 PROCEDURE DIVISION.
     CALL "MS-TEST-OPEN" USING WS-PLAYER
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE PL-X(WS-PLAYER) TO WS-FX
     MOVE PL-Y(WS-PLAYER) TO WS-FY
     COMPUTE WS-FZ = PL-Z(WS-PLAYER) + 3
     MOVE "minecraft:cow" TO WS-EKEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-EKEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     CALL "M189-TRACK" USING WS-TYPE WS-TRACK WS-UPD
     MOVE 90 TO WS-YAW
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-ROW
     CALL "TEST-DRAIN-ENTITIES" USING PL-CONN(WS-PLAYER) WS-TEXT
*>   15.11.8: a mob made by a natural spawn has its entity yaw, a head yaw near 0 and the body yaw 0 (the head's constructor value is taken as 0).
     MOVE "CC-0104 15.11.8: a new mob of yaw 90 has head yaw 0" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-YAW(WS-ROW) * 100
     MOVE 0 TO WS-E
     PERFORM CHECK-N
     CALL "PB-INIT" USING TP-BUFFER WS-CAPACITY
     PERFORM READ-ADD
     MOVE "CC-0104 15.11.5: its Add Entity carries the yaw byte 64 (90 degrees)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-V1 * 256 / 360
     MOVE 64 TO WS-E
     PERFORM CHECK-N
     MOVE "CC-0104 15.11.5: and the head yaw byte 0, not the yaw" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-V2 * 256 / 360
     MOVE 0 TO WS-E
     PERFORM CHECK-N
*>   Worked example A: the mob stands, yaw 0, and a look target 60 degrees aside is held (wanted yaw = atan2(dz, dx) - 90 = 60: dx = -sin 60, dz = cos 60).
     MOVE 0 TO EN-YAW(WS-ROW) EN-SENT-YAW(WS-ROW)
     MOVE SPACES TO WS-HEADS WS-BODIES
     MOVE 1 TO WS-PTR
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 26
         COMPUTE EN-LOOK-X(WS-ROW) = EN-X(WS-ROW) - 4 * 0.8660254037844386
         COMPUTE EN-LOOK-Z(WS-ROW) = EN-Z(WS-ROW) + 4 * 0.5
         MOVE 2 TO EN-LOOK-CD(WS-ROW)
         COMPUTE CW-TIME = (WS-T + 100) * WS-UPD
         MOVE EN-X(WS-ROW) TO WS-OX
         MOVE EN-Z(WS-ROW) TO WS-OZ
         CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
         IF WS-T <= 6
             COMPUTE WS-NUM ROUNDED = EN-HEAD-YAW(WS-ROW)
             MOVE WS-NUM TO WS-HEADS(WS-PTR:5)
             ADD 5 TO WS-PTR
         END-IF
         IF WS-T = 1
             CALL "TEST-DRAIN-ENTITIES" USING PL-CONN(WS-PLAYER) WS-TEXT
             MOVE "CC-0104 15.11.5: a standing mob that looks aside sends Rotate Head (85) and no movement packet" TO TL-CASE
             MOVE "85" TO TL-EXPECTED
             MOVE FUNCTION TRIM(WS-TEXT) TO TL-OBSERVED
             MOVE "T" TO TL-MODE
             CALL "TEST-ASSERT" USING TESTLIB-ASSERT
             MOVE "CC-0104 15.11.5: the head yaw sent is the head yaw of the tick (10)" TO WS-CASE
             COMPUTE WS-O ROUNDED = EN-SENT-HEAD(WS-ROW)
             MOVE 10 TO WS-E
             PERFORM CHECK-N
         END-IF
         IF WS-T = 18
             COMPUTE WS-O ROUNDED = EN-BODY-YAW(WS-ROW) * 10
             MOVE "CC-0104 15.11.2 A: tick 18, counter 12: the body yaw is still 0" TO WS-CASE
             MOVE 0 TO WS-E
             PERFORM CHECK-N
         END-IF
         IF WS-T = 19
             COMPUTE WS-O ROUNDED = EN-BODY-YAW(WS-ROW) * 10
             MOVE "CC-0104 15.11.2 A: tick 19, counter 13, limit 52.5: the body yaw is 7.5" TO WS-CASE
             MOVE 75 TO WS-E
             PERFORM CHECK-N
         END-IF
         IF WS-T = 22
             COMPUTE WS-O ROUNDED = EN-BODY-YAW(WS-ROW) * 10
             MOVE "CC-0104 15.11.2 A: tick 22: the body yaw is 30" TO WS-CASE
             MOVE 300 TO WS-E
             PERFORM CHECK-N
         END-IF
     END-PERFORM
     MOVE "CC-0104 15.11.4: the head turns 10 degrees a tick to the look target: 10 20 30 40 50 60" TO TL-CASE
     MOVE "   10   20   30   40   50   60" TO TL-EXPECTED
     MOVE WS-HEADS TO TL-OBSERVED
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "CC-0104 15.11.2 A: tick 26, counter 20: the body yaw is the head yaw 60" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-BODY-YAW(WS-ROW) * 10
     MOVE 600 TO WS-E
     PERFORM CHECK-N
     MOVE "CC-0104 15.11.5: the entity yaw of the standing mob is still 0" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-YAW(WS-ROW) * 10
     MOVE 0 TO WS-E
     PERFORM CHECK-N
     PERFORM READ-ADD
     MOVE "CC-0104 15.11.5: Add Entity now carries the yaw byte 0 and the head yaw byte 42 (60 degrees, floor)" TO WS-CASE
     COMPUTE WS-O ROUNDED = WS-V1 * 256 / 360 * 1000 + WS-V2 * 256 / 360
     MOVE 42 TO WS-E
     PERFORM CHECK-N
*>   15.11.4 step 3: with no look target for two ticks the head returns to the body yaw, 10 degrees a tick.
     MOVE 0 TO EN-LOOK-CD(WS-ROW)
     MOVE 0 TO EN-BODY-YAW(WS-ROW)
     MOVE 50 TO EN-HEAD-YAW(WS-ROW) EN-HEAD-LAST(WS-ROW)
     CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
     MOVE "CC-0104 15.11.4 step 3: no look target: the head goes 10 degrees back to the body yaw (50 to 40)" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-YAW(WS-ROW) * 10
     MOVE 400 TO WS-E
     PERFORM CHECK-N
*>   Worked example D: the mob moved 0.1 block in the tick, yaw 90, body 20, head -30. The look control first turns the head to -20 (step 3), then case 1.
     MOVE 90 TO EN-YAW(WS-ROW)
     MOVE 20 TO EN-BODY-YAW(WS-ROW)
     MOVE -30 TO EN-HEAD-YAW(WS-ROW)
     COMPUTE WS-OX = EN-X(WS-ROW) - 0.1
     CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
     MOVE "CC-0104 15.11.2 D: a mob that moved: the body yaw is the entity yaw 90" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-BODY-YAW(WS-ROW) * 10
     MOVE 900 TO WS-E
     PERFORM CHECK-N
     MOVE "CC-0104 15.11.2 D: and the head is kept within 75 degrees of it (15)" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-YAW(WS-ROW) * 10
     MOVE 150 TO WS-E
     PERFORM CHECK-N
     MOVE "CC-0104 15.11.2 D: the remembered head yaw is 15 and the counter 0" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-LAST(WS-ROW) * 10 + EN-HEAD-STABLE(WS-ROW) * 100000
     MOVE 150 TO WS-E
     PERFORM CHECK-N
*>   15.11.6: a running look-at-player goal sets the look target on an evaluation tick and counts lookTime down; the player stands at -z of the cow
*>   (wanted yaw 180); with lookTime used up the goal stops on the next evaluation.
     MOVE EN-X(WS-ROW) TO WS-OX
     MOVE 0 TO EN-YAW(WS-ROW) EN-BODY-YAW(WS-ROW) EN-HEAD-YAW(WS-ROW) EN-HEAD-LAST(WS-ROW)
     MOVE 1 TO EN-LOOK-GOAL(WS-ROW)
     MOVE WS-PLAYER TO EN-LOOK-WHO(WS-ROW)
     MOVE 1 TO EN-LOOK-TIME(WS-ROW)
     COMPUTE CW-TICKS = 1000 - FUNCTION MOD(EN-ID(WS-ROW), 2)
     MOVE 1 TO EN-AI-FREE(WS-ROW)
     CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
     MOVE "CC-0104 15.11.6: the look-at-player goal turns the head towards the player (10 degrees of the 180) and lookTime is 0" TO WS-CASE
     COMPUTE WS-O ROUNDED = FUNCTION ABS(EN-HEAD-YAW(WS-ROW)) * 10 + EN-LOOK-TIME(WS-ROW) * 100000
     MOVE 100 TO WS-E
     PERFORM CHECK-N
     ADD 2 TO CW-TICKS
     MOVE 1 TO EN-AI-FREE(WS-ROW)
     CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
     MOVE "CC-0104 15.11.6: with lookTime 0 the goal stops on the next evaluation" TO WS-CASE
     MOVE EN-LOOK-GOAL(WS-ROW) TO WS-O
     MOVE 0 TO WS-E
     PERFORM CHECK-N
*>   A mob held by another goal (the standard step did not take the stroll branch) loses its look goal.
     MOVE 1 TO EN-LOOK-GOAL(WS-ROW)
     MOVE 9 TO EN-LOOK-TIME(WS-ROW)
     MOVE 0 TO EN-AI-FREE(WS-ROW)
     CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
     MOVE "CC-0104: a mob held by another goal has no look goal" TO WS-CASE
     MOVE EN-LOOK-GOAL(WS-ROW) TO WS-O
     MOVE 0 TO WS-E
     PERFORM CHECK-N
*>   15.11.4 step 4: while the mob follows its stroll the head is kept within 75 degrees of the body: 100 goes 10 back, then to 75.
     MOVE 0 TO EN-YAW(WS-ROW) EN-BODY-YAW(WS-ROW) EN-LOOK-CD(WS-ROW)
     MOVE 100 TO EN-HEAD-YAW(WS-ROW) EN-HEAD-LAST(WS-ROW)
     MOVE 5 TO EN-COOLDOWN(WS-ROW)
     CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
     MOVE "CC-0104 15.11.4 step 4: a head 100 degrees off the body of a mob on its stroll is put at 75" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-YAW(WS-ROW) * 10
     MOVE 750 TO WS-E
     PERFORM CHECK-N
*>   The stroll takes the MOVE flag: a running look-around goal stops.
     MOVE 2 TO EN-LOOK-GOAL(WS-ROW)
     MOVE 9 TO EN-LOOK-TIME(WS-ROW)
     MOVE 1 TO EN-AI-FREE(WS-ROW)
     CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
     MOVE "CC-0104 15.11.6: a mob that strolls has no look-around goal" TO WS-CASE
     MOVE EN-LOOK-GOAL(WS-ROW) TO WS-O
     MOVE 0 TO WS-E
     PERFORM CHECK-N
     MOVE 0 TO EN-COOLDOWN(WS-ROW)
*>   A mob a player rides: head and body are the entity yaw.
     MOVE 45 TO EN-YAW(WS-ROW)
     MOVE WS-PLAYER TO EN-RIDER(WS-ROW)
     CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
     MOVE 0 TO EN-RIDER(WS-ROW)
     MOVE "CC-0104 15.11.1: a ridden mob's head and body yaw are its entity yaw (45, 45)" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-YAW(WS-ROW) * 1000 + EN-BODY-YAW(WS-ROW)
     MOVE 45045 TO WS-E
     PERFORM CHECK-N
*>   15.11.6: the goals start by their draws. The first start of the look-at-player goal (probability 0.02 an evaluation: the draw RNG-HASH(id, ticks, 31)
*>   mod 50 = 0, the player 3 blocks away, distance 6) is worked out here tick by tick; lookTime is ceil((40 + n) / 2) with n the draw 32 mod 40, less
*>   the tick of the start. The look-around goal starts in the same run: lookTime 20 to 39 less its first tick, a direction of length 1.
     MOVE 0 TO EN-YAW(WS-ROW) EN-BODY-YAW(WS-ROW) EN-HEAD-YAW(WS-ROW) EN-HEAD-LAST(WS-ROW) EN-LOOK-GOAL(WS-ROW) EN-LOOK-CD(WS-ROW)
     MOVE 0 TO WS-FIRST-LOOK WS-FIRST-RANDOM WS-WANT-LOOK
     MOVE 5000 TO CW-TICKS
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 6000 OR (WS-FIRST-LOOK > 0 AND WS-FIRST-RANDOM > 0)
         ADD 1 TO CW-TICKS
         MOVE EN-ID(WS-ROW) TO WS-ARG(1)
         MOVE CW-TICKS TO WS-ARG(2)
         MOVE 31 TO WS-ARG(3)
         CALL "RNG-HASH" USING WS-COUNT WS-ARGS WS-R
         COMPUTE WS-Q = CW-TICKS + EN-ID(WS-ROW)
         IF WS-WANT-LOOK = 0 AND FUNCTION MOD(WS-Q, 2) = 0 AND FUNCTION MOD(WS-R, 50) = 0
             MOVE WS-T TO WS-WANT-LOOK
             MOVE 32 TO WS-ARG(3)
             CALL "RNG-HASH" USING WS-COUNT WS-ARGS WS-R
             COMPUTE WS-WANT-TIME = (41 + FUNCTION MOD(WS-R, 40)) / 2 - 1
         END-IF
         MOVE 1 TO EN-AI-FREE(WS-ROW)
         CALL "MOB-HEAD-TICK" USING WS-ROW WS-OX WS-OZ
         IF WS-FIRST-LOOK = 0 AND EN-LOOK-GOAL(WS-ROW) = 1
             MOVE WS-T TO WS-FIRST-LOOK
             MOVE EN-LOOK-TIME(WS-ROW) TO WS-GOT-TIME
         END-IF
         IF WS-FIRST-RANDOM = 0 AND EN-LOOK-GOAL(WS-ROW) = 2
             MOVE WS-T TO WS-FIRST-RANDOM
             MOVE EN-LOOK-TIME(WS-ROW) TO WS-RANDOM-TIME
             COMPUTE WS-LENGTH ROUNDED = (EN-LOOK-RX(WS-ROW) ** 2 + EN-LOOK-RZ(WS-ROW) ** 2) * 1000
         END-IF
     END-PERFORM
     MOVE "CC-0104 15.11.6: the look-at-player goal starts on the first evaluation whose draw is below 0.02" TO WS-CASE
     MOVE WS-FIRST-LOOK TO WS-O
     MOVE WS-WANT-LOOK TO WS-E
     PERFORM CHECK-N
     MOVE "CC-0104 15.11.6: its lookTime after the first goal tick is ceil((40 + n) / 2) - 1" TO WS-CASE
     MOVE WS-GOT-TIME TO WS-O
     MOVE WS-WANT-TIME TO WS-E
     PERFORM CHECK-N
     MOVE "CC-0104 15.11.6: the look-around goal started too, with lookTime 19 to 38 after its first tick" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-FIRST-RANDOM > 0 AND WS-RANDOM-TIME >= 19 AND WS-RANDOM-TIME <= 38
         MOVE 1 TO WS-O
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N
     MOVE "CC-0104 15.11.6: its direction has the length 1" TO WS-CASE
     MOVE WS-LENGTH TO WS-O
     MOVE 1000 TO WS-E
     PERFORM CHECK-N
*>   15.11.8: a mob that is loaded, summoned or made by a spawn egg on a block has its entity yaw as head and body yaw.
     MOVE 135 TO WS-YAW
     MOVE "minecraft:cow" TO WS-EKEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-EKEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     CALL "MOB-SPAWN-FACE-YAW"
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-SLIME
     MOVE "CC-0104 15.11.8: a mob spawned facing its yaw 135 has head and body yaw 135" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-YAW(WS-SLIME) * 1000 + EN-BODY-YAW(WS-SLIME)
     MOVE 135135 TO WS-E
     PERFORM CHECK-N
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-SLIME
     MOVE "CC-0104 15.11.8: the next mob spawned has head yaw 0 again" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-YAW(WS-SLIME) * 1000
     MOVE 0 TO WS-E
     PERFORM CHECK-N
*>   The step of a standard mob runs the head tick: a standing cow whose head is 50 degrees off its body turns it 10 back.
     MOVE 0 TO EN-COOLDOWN(WS-SLIME) EN-LOOK-CD(WS-SLIME) EN-BODY-YAW(WS-SLIME)
     MOVE 0 TO EN-YAW(WS-SLIME)
     MOVE 50 TO EN-HEAD-YAW(WS-SLIME) EN-HEAD-LAST(WS-SLIME)
     COMPUTE CW-TICKS = 9001 - FUNCTION MOD(EN-ID(WS-SLIME), 2)
     CALL "MOB-STEP" USING WS-SLIME
     MOVE "CC-0104: MOB-STEP of a standard mob runs the look control (head 50 to 40)" TO WS-CASE
     COMPUTE WS-O ROUNDED = EN-HEAD-YAW(WS-SLIME) * 10
     MOVE 400 TO WS-E
     PERFORM CHECK-N
*>   15.11.1: a mob with a control of its own (the slime) keeps the one yaw: ENTITY-MOVE sends Rotate Head with the yaw.
     MOVE "minecraft:slime" TO WS-EKEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-EKEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     CALL "MOB-LOOK-INFO-MODE" USING WS-TYPE WS-MODE
     MOVE "CC-0104 15.11.1: the slime is not under the default rule" TO WS-CASE
     MOVE WS-MODE TO WS-O
     MOVE 0 TO WS-E
     PERFORM CHECK-N
     CALL "PB-FREE" USING TP-BUFFER
     STOP RUN.

 READ-ADD.
     CALL "PB-RESET" USING TP-BUFFER
     CALL "ENTITY-ADD-BUILD" USING WS-ROW TP-BUFFER
     CALL "PB-GET-VARINT" USING TP-BUFFER WS-PID
     CALL "PB-GET-VARINT" USING TP-BUFFER WS-A
     CALL "PB-GET-UUID" USING TP-BUFFER WS-UUID
     CALL "PB-GET-VARINT" USING TP-BUFFER WS-A
     CALL "PB-GET-DOUBLE" USING TP-BUFFER WS-D
     CALL "PB-GET-DOUBLE" USING TP-BUFFER WS-D
     CALL "PB-GET-DOUBLE" USING TP-BUFFER WS-D
     CALL "PB-GET-LPVEC3" USING TP-BUFFER WS-V0 WS-V1 WS-V2
     CALL "PB-GET-ANGLE" USING TP-BUFFER WS-ANGLE
     CALL "PB-GET-ANGLE" USING TP-BUFFER WS-ANGLE
     MOVE WS-ANGLE TO WS-V1
     CALL "PB-GET-ANGLE" USING TP-BUFFER WS-ANGLE
     MOVE WS-ANGLE TO WS-V2.

 CHECK-N.
     MOVE "N" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-E TO TL-EXPECTED-N
     MOVE WS-O TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-MOB-LOOK.
 COPY CORETEST.
 COPY MOBSPTEST.
