*> Acceptance test, edge case "damage takes momentum", core (specs/003-vanilla-movement/spec.md; tasks T225): each damage dealt
*> to a Player marks the velocity changed and is followed by one Set Entity Motion with the server velocity (docs/protocol/59
*> section 13.5); drowning, a fully blocked hit and a second hit that only adds the difference are followed by none, the second
*> hit's extra knockback still applied. Alice and Bobby (survival) stand on an obsidian platform (x 17 to 23, z 17 to 25, top at
*> y 101) of a world opened as the cobolcraft set with the standard tables. The causes are those of RULES.cpy (CAUSE-*).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-DAMAGE-MOMENTUM.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY PLMOTION.
 COPY CTBSHAPE.
 COPY PROTO.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-BOB                 BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-BROW                BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-STATE               BINARY-LONG.
 01 WS-MOVE                BINARY-LONG VALUE 30.
 01 WS-WHO                 BINARY-LONG.
 01 WS-FX                  FLOAT-LONG VALUE 20.5.
 01 WS-FY                  FLOAT-LONG VALUE 101.
 01 WS-FZ                  FLOAT-LONG VALUE 20.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG VALUE 1.
 01 WS-TICKS               BINARY-LONG.
 01 WS-TEXT                PIC X(4096).
 01 WS-103                 BINARY-LONG VALUE 103.
 01 WS-36                  BINARY-LONG VALUE 36.
 01 WS-FOUND               BINARY-LONG.
 01 WS-GOT                 BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-QX                  FLOAT-LONG.
 01 WS-QY                  FLOAT-LONG.
 01 WS-QZ                  FLOAT-LONG.
 01 WS-EX                  FLOAT-LONG.
 01 WS-EY                  FLOAT-LONG.
 01 WS-EZ                  FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-F                   FLOAT-SHORT.
 01 WS-N                   BINARY-LONG.
 01 WS-BOOL                BINARY-LONG.
 01 WS-SAVE-X              FLOAT-LONG.
 01 WS-ENT-KEY             PIC X(112).
 01 WS-COW-TYPE            BINARY-LONG.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-COW                 BINARY-LONG.
 01 WS-MX                  FLOAT-LONG.
 01 WS-AMOUNT              BINARY-LONG VALUE 3.
 01 WS-POWER               FLOAT-LONG VALUE 4.
 01 WS-RESIST-ID           BINARY-LONG VALUE 10.
 01 WS-RESIST-AMP          BINARY-LONG VALUE 3.
 01 WS-RESIST-TICKS        BINARY-LONG VALUE 3.
 01 WS-ZERO-FLAGS          BINARY-LONG VALUE 0.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ZERO2               BINARY-LONG VALUE 0.
 01 WS-ZERO3               BINARY-LONG VALUE 0.
 01 WS-BX                  FLOAT-LONG.
 01 WS-EDIT                PIC -9(9).
 01 WS-CAUSES.
    05 FILLER              PIC X(57) VALUE "010204050611121314151617181920212224252627".
 01 WS-CAUSE-TABLE REDEFINES WS-CAUSES.
    05 WS-CAUSE-ID         PIC 99 OCCURS 21 TIMES.
    05 FILLER              PIC X(15).
 01 WS-I                   BINARY-LONG.
 01 WS-CAUSE               BINARY-LONG.
 01 WS-CAUSE-TEXT          PIC 99.
 01 WS-POINT               BINARY-LONG VALUE 1.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-NONE2               BINARY-LONG VALUE 0.
 01 WS-MILLI               BINARY-LONG.
 01 WS-RESULT              BINARY-LONG.
 01 WS-DROWN               BINARY-LONG VALUE 8.
 01 WS-GENERIC             BINARY-LONG VALUE 16.
 01 WS-COUNT               BINARY-LONG.
 01 WS-COUNT2              BINARY-LONG.
 01 WS-TEXT2               PIC X(4100).
 01 WS-SHIELD              BINARY-LONG.
 01 WS-ITEM-ROW            PIC X(270).
 01 WS-HAND                BINARY-LONG VALUE 0.
 01 WS-PX                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-FANG                BINARY-LONG VALUE 6.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE "Bobby" TO WS-NAME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-BOB
     MOVE CN-PLAYER(WS-BOB) TO WS-BROW
     CALL "TEST-STANDARD-TABLES"
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     PERFORM VARYING WS-CX FROM 13 BY 1 UNTIL WS-CX > 26
         PERFORM VARYING WS-CZ FROM 17 BY 1 UNTIL WS-CZ > 25
             PERFORM VARYING WS-CY FROM 98 BY 1 UNTIL WS-CY > 104
                 MOVE "air" TO WS-KEY
                 IF WS-CY = 100 AND WS-CX >= 17 AND WS-CX <= 23
                     MOVE "obsidian" TO WS-KEY
                 END-IF
                 PERFORM PLACE-AT
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE WS-BOB TO WS-WHO
     MOVE 23.5 TO WS-FX
     MOVE 18.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE WS-ALICE TO WS-WHO
     MOVE 20.5 TO WS-FX WS-FZ
     PERFORM SEND-MOVE
     MOVE 5 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS

*>   Every damage cause but drowning (RULES.cpy CAUSE-*; 59 section 13.5: every accepted full hit marks, even without knockback).
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 21
         MOVE WS-CAUSE-ID(WS-I) TO WS-CAUSE WS-CAUSE-TEXT
         PERFORM REST-ALICE
         CALL "HEALTH-DAMAGE" USING WS-ROW WS-POINT WS-CAUSE WS-NONE WS-NONE2
         MOVE SPACES TO TL-CASE
         STRING "edge damage: given 1 point of cause " WS-CAUSE-TEXT " when it is dealt then the velocity is marked (59 13.5)"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE PA-VEL-MARK(WS-ROW) TO TL-OBSERVED-N
         PERFORM ASSERT-N
         PERFORM COUNT-MOTION
         MOVE SPACES TO TL-CASE
         STRING "edge damage: given cause " WS-CAUSE-TEXT " then no Set Entity Motion is sent before the next tracker pass"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-COUNT TO TL-OBSERVED-N
         PERFORM ASSERT-N
         MOVE 1 TO WS-TICKS
         CALL "TEST-TICKS" USING WS-TICKS
         PERFORM COUNT-MOTION
         MOVE SPACES TO TL-CASE
         STRING "edge damage: given cause " WS-CAUSE-TEXT " when the next tick runs then one Set Entity Motion follows"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE WS-COUNT TO TL-OBSERVED-N
         PERFORM ASSERT-N
         MOVE 1 TO WS-TICKS
         CALL "TEST-TICKS" USING WS-TICKS
         PERFORM COUNT-MOTION
         MOVE SPACES TO TL-CASE
         STRING "edge damage: given cause " WS-CAUSE-TEXT " when another tick runs then no second Set Entity Motion follows"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-COUNT TO TL-OBSERVED-N
         PERFORM ASSERT-N
     END-PERFORM

*>   The velocity the mark sends is the server velocity (a resting player's (0, -0.0784000015, 0), quantised).
     PERFORM REST-ALICE
     CALL "HEALTH-DAMAGE" USING WS-ROW WS-POINT WS-GENERIC WS-NONE WS-NONE2
     MOVE PM-VX(WS-ROW) TO WS-EX
     MOVE PM-VY(WS-ROW) TO WS-EY
     MOVE PM-VZ(WS-ROW) TO WS-EZ
     PERFORM QUANTISE
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE "edge damage: given generic damage to a resting player then the Set Entity Motion carries the server velocity" TO TL-CASE
     PERFORM CHECK-MOTION
     MOVE "edge damage: given a resting player then that server velocity y is -0.0784000 (59 13.5)" TO TL-CASE
     MOVE -784000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N

*>   Drowning is in no_impact: hurt, no mark, no packet.
     PERFORM REST-ALICE
     CALL "HEALTH-DAMAGE" USING WS-ROW WS-POINT WS-DROWN WS-NONE WS-NONE2
     MOVE "edge damage: given 1 point of drowning when it is dealt then the player is hurt (health 19)" TO TL-CASE
     MOVE 19 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-HEALTH(WS-ROW)
     PERFORM ASSERT-N
     MOVE "edge damage: given drowning then the velocity is not marked (59 13.5 no_impact)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PA-VEL-MARK(WS-ROW) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM COUNT-MOTION
     MOVE "edge damage: given drowning when two ticks run then no Set Entity Motion follows" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   A second hit inside the hurt window that only adds the difference: Bobby 1 block east, yaw 90, sprinting, full charge, after
*>   half a point of generic damage whose mark was sent. No default knockback, no mark, no packet; the sprint knockback 0.5 along
*>   Bobby's facing is still applied (17 section 4.6: x = 0 / 2 - 0.5, y = min(0.4, -0.0784 / 2 + 0.5)).
     PERFORM REST-ALICE
     MOVE WS-BOB TO WS-WHO
     MOVE 21.5 TO WS-FX
     MOVE 90 TO WS-YAW
     MOVE 31 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE 30 TO WS-MOVE
     MOVE 0 TO WS-YAW
     MOVE 1 TO PL-SPRINTING(WS-BROW)
     MOVE WS-ALICE TO WS-WHO
     MOVE 20.5 TO WS-FX
     MOVE 500 TO WS-MILLI
     CALL "HEALTH-HURT" USING WS-ROW WS-MILLI WS-GENERIC WS-NONE WS-NONE2 WS-RESULT
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM COUNT-MOTION
     MOVE "edge damage: given half a point of generic damage when the next tick runs then its one Set Entity Motion is sent" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "TEST-ATTACK" USING WS-BOB PL-ENTITY-ID(WS-ROW)
     MOVE "edge damage: given a sprint hit inside the hurt window then only the difference is dealt (health 19)" TO TL-CASE
     MOVE 19 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-HEALTH(WS-ROW)
     PERFORM ASSERT-N
     MOVE "edge damage: given that difference-only hit then the velocity is not marked (59 13.5 row 2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PA-VEL-MARK(WS-ROW) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge damage: given that hit then its sprint knockback is still applied: the server velocity x is -0.5" TO TL-CASE
     MOVE -5000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge damage: given that hit then the server velocity y is 0.4 (the cap)" TO TL-CASE
     MOVE 4000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     PERFORM COUNT-MOTION
     MOVE "edge damage: given that hit then no Set Entity Motion is sent at once" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM COUNT-MOTION
     MOVE "edge damage: given that hit when the next tick runs then no Set Entity Motion follows" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 0 TO PL-SPRINTING(WS-BROW)

*>   A fully blocked hit: Alice faces east with a raised shield, Bobby's hit from the east is blocked.
     PERFORM REST-ALICE
     MOVE "minecraft:shield" TO WS-ENT-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-ENT-KEY WS-SHIELD WS-ITEM-ROW WS-STATUS
     MOVE 0 TO PL-HELD(WS-ROW)
     MOVE WS-SHIELD TO PL-SLOT-ITEM(WS-ROW, 1)
     MOVE 1 TO PL-SLOT-COUNT(WS-ROW, 1)
     MOVE 0 TO PL-SLOT-VAR(WS-ROW, 1)
     MOVE -90 TO PL-YAW(WS-ROW)
     MOVE 0 TO PL-PITCH(WS-ROW)
     CALL "COMBAT-BLOCK-RAISE" USING WS-ROW WS-HAND
     MOVE 10 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     CALL "TEST-ATTACK" USING WS-BOB PL-ENTITY-ID(WS-ROW)
     MOVE "edge damage: given a raised shield toward the attacker when a player hits then the hit is fully blocked (health 20)" TO TL-CASE
     MOVE 20 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-HEALTH(WS-ROW)
     PERFORM ASSERT-N
     MOVE "edge damage: given a fully blocked hit then the velocity is not marked (59 13.5)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE PA-VEL-MARK(WS-ROW) TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM COUNT-MOTION
     MOVE "edge damage: given a fully blocked hit then no Set Entity Motion is sent, at once or by the next tick" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "COMBAT-BLOCK-LOWER" USING WS-ROW
     MOVE 0 TO PL-SLOT-ITEM(WS-ROW, 1) PL-SLOT-COUNT(WS-ROW, 1)
     MOVE WS-BOB TO WS-WHO
     MOVE 23.5 TO WS-FX
     MOVE 18.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE WS-ALICE TO WS-WHO
     MOVE 20.5 TO WS-FX WS-FZ

*>   A damage source with a position and no attacker player (an evoker fang's bite, 17 section 4.4 step 9): magic damage, then the
*>   default knockback away from the point 1 block east, on the server velocity; one Set Entity Motion, by the next tracker pass.
     PERFORM REST-ALICE
     CALL "HEALTH-MAGIC-HIT" USING WS-ROW WS-FANG WS-NONE WS-RESULT
     MOVE 21.5 TO WS-PX
     MOVE 20.5 TO WS-PZ
     CALL "COMBAT-POINT-KNOCKBACK" USING WS-ROW WS-PX WS-PZ
     PERFORM COUNT-MOTION
     MOVE "edge damage: given a bite with a source position then no Set Entity Motion is sent before the next tracker pass" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "edge damage: given that bite then the default knockback is on the server velocity: x -0.4" TO TL-CASE
     MOVE -4000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge damage: given that bite then the server velocity y is 0.3608 (-0.0784 / 2 + 0.4)" TO TL-CASE
     MOVE 3608000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE -0.3999878 TO WS-QX
     MOVE 0.3608008 TO WS-QY
     MOVE 0 TO WS-QZ
     MOVE "edge damage: given that bite when the next tick runs then Set Entity Motion carries (-0.3999878, 0.3608008, 0)" TO TL-CASE
     PERFORM CHECK-MOTION
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM COUNT-MOTION
     MOVE "edge damage: given that bite when another tick runs then no second Set Entity Motion follows" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

*> How many Set Entity Motion (103) packets the connection of Alice held, into WS-COUNT (the connection is drained).
 COUNT-MOTION.
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE SPACES TO WS-TEXT2
     STRING " " WS-TEXT DELIMITED BY SIZE INTO WS-TEXT2
     MOVE 0 TO WS-COUNT WS-COUNT2
     INSPECT WS-TEXT2 TALLYING WS-COUNT FOR ALL " 103 " WS-COUNT2 FOR ALL " 103x"
     COMPUTE WS-COUNT = WS-COUNT + 2 * WS-COUNT2.

*> Alice back at (WS-FX, 101, WS-FZ) on the ground, full health, no hurt window, the server velocity at rest after its ticks.
 REST-ALICE.
     MOVE 101 TO WS-FY
     MOVE 1 TO WS-FLAGS
     MOVE WS-ALICE TO WS-WHO
     PERFORM SEND-MOVE
     MOVE 0 TO PM-VX(WS-ROW) PM-VY(WS-ROW) PM-VZ(WS-ROW)
     MOVE 3 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE 20 TO PL-HEALTH(WS-ROW)
     MOVE 0 TO PL-HURT-COOLDOWN(WS-ROW)
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT.

*> The expected vector (WS-EX, WS-EY, WS-EZ) as the LpVec3 codec carries it, into WS-QX, WS-QY, WS-QZ.
 QUANTISE.
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-LPVEC3" USING PB-BUFFER WS-EX WS-EY WS-EZ
     MOVE 0 TO PB-POS
     CALL "PB-GET-LPVEC3" USING PB-BUFFER WS-QX WS-QY WS-QZ.

*> One Set Entity Motion to Alice about herself with the vector (WS-QX, WS-QY, WS-QZ), compared in units of 1.0E-7 as one text.
 CHECK-MOTION.
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-103 PB-BUFFER WS-FOUND
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     MOVE 1 TO WS-N
     COMPUTE TL-EXPECTED-N ROUNDED = WS-QX * 10000000
     PERFORM PUT-EXPECTED
     COMPUTE TL-EXPECTED-N ROUNDED = WS-QY * 10000000
     PERFORM PUT-EXPECTED
     COMPUTE TL-EXPECTED-N ROUNDED = WS-QZ * 10000000
     PERFORM PUT-EXPECTED
     MOVE "none" TO TL-OBSERVED
     IF WS-FOUND = 1
         MOVE 0 TO PB-POS
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT
         CALL "PB-GET-LPVEC3" USING PB-BUFFER WS-EX WS-EY WS-EZ
         MOVE SPACES TO TL-OBSERVED
         MOVE 1 TO WS-N
         IF WS-GOT NOT = PL-ENTITY-ID(WS-ROW)
             STRING "other entity " DELIMITED BY SIZE INTO TL-OBSERVED POINTER WS-N
         END-IF
         COMPUTE TL-OBSERVED-N ROUNDED = WS-EX * 10000000
         PERFORM PUT-OBSERVED
         COMPUTE TL-OBSERVED-N ROUNDED = WS-EY * 10000000
         PERFORM PUT-OBSERVED
         COMPUTE TL-OBSERVED-N ROUNDED = WS-EZ * 10000000
         PERFORM PUT-OBSERVED
     END-IF
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 PUT-EXPECTED.
     MOVE TL-EXPECTED-N TO WS-EDIT
     STRING WS-EDIT " " DELIMITED BY SIZE INTO TL-EXPECTED POINTER WS-N.

 PUT-OBSERVED.
     MOVE TL-OBSERVED-N TO WS-EDIT
     STRING WS-EDIT " " DELIMITED BY SIZE INTO TL-OBSERVED POINTER WS-N.

 SEND-MOVE.
     CALL "TEST-MOVE" USING WS-WHO WS-MOVE WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS.

 PLACE-AT.
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STATE.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-F3US1-DAMAGE-MOMENTUM.
 COPY CORETEST.
