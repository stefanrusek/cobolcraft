*> Acceptance test, edge case "push", core (specs/003-vanilla-movement/spec.md; tasks T216): the server keeps one velocity per
*> player (docs/protocol/59 section 13.5; PLMOTION.cpy PM-VX, PM-VY, PM-VZ) and sends it at the documented moments. Alice and
*> Bobby (survival) stand on an obsidian platform (x 17 to 23, z 17 to 25, top at y 101) of a world opened as the cobolcraft set
*> with the standard tables. Expected values are those of 59 section 13.5 and its worked examples; a packet velocity the document
*> does not state in quantised form is the documented server velocity passed through the LpVec3 codec (00 section 4.6).
*> The tick order of 13.5 (packets, tracker sends, entity ticks, block entities, the player's own movement) makes a push applied
*> between two CORE-TICKs a push of the packet phase: the next tick sends the velocity before the own movement of that tick.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-SERVER-VELOCITY.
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
     MOVE 3 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS

*>   59 section 13.5: "For a player standing still on ordinary ground it is (0, -0.0784000015, 0)."
     MOVE "edge push: given a resting player when its ticks ran then the server velocity x is 0 (59 13.5)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000000
     PERFORM ASSERT-N
     MOVE "edge push: given a resting player then the server velocity y is -0.0784000015 (59 13.5)" TO TL-CASE
     MOVE -784000015 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000000
     PERFORM ASSERT-N
     MOVE "edge push: given a resting player then the server velocity z is 0 (59 13.5)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VZ(WS-ROW) * 10000000000
     PERFORM ASSERT-N
     MOVE "edge push: given the own tick then the position is the client's again (59 13.5; y 101)" TO TL-CASE
     MOVE 101000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-Y(WS-ROW) * 1000
     PERFORM ASSERT-N
     MOVE "edge push: given no hit when ticks ran then no Set Entity Motion was sent to the player" TO TL-CASE
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-103 PB-BUFFER WS-FOUND
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   The fluid current belongs to the player's own tick (59 section 13.5 "fluid currents"; 2.2 step 5): one application per tick.
     MOVE "water" TO WS-KEY
     MOVE 101 TO WS-CY
     MOVE 24 TO WS-CZ
     MOVE 19 TO WS-CX
     MOVE "level=1" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 20 TO WS-CX
     MOVE "level=2" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 21 TO WS-CX
     MOVE "level=3" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE SPACES TO WS-PAIRS
     MOVE 24.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE PM-VX(WS-ROW) TO WS-SAVE-X
     MOVE "edge push: given a player in flowing water when a tick ran then the current changed the server velocity (59 13.5)"
         TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(WS-SAVE-X) > 0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     PERFORM SEND-MOVE
     PERFORM SEND-MOVE
     MOVE "edge push: given that player when two Move Player packets arrive in one tick then the current is not applied again"
         TO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-SAVE-X * 10000000000
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000000
     PERFORM ASSERT-N
     MOVE "air" TO WS-KEY
     PERFORM VARYING WS-CX FROM 19 BY 1 UNTIL WS-CX > 21
         PERFORM PLACE-AT
     END-PERFORM
     MOVE 20.5 TO WS-FZ
     PERFORM REST-ALICE

*>   59 section 13.5: "the collision response and block speed factor of the replayed packet moves".
     MOVE "obsidian" TO WS-KEY
     MOVE 21 TO WS-CX
     MOVE 101 TO WS-CY
     MOVE 20 TO WS-CZ
     PERFORM PLACE-AT
     MOVE 0.3 TO PM-VX(WS-ROW)
     MOVE 0.2 TO PM-VZ(WS-ROW)
     MOVE 21.6 TO WS-FX
     MOVE 21.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE "edge push: given a packet whose replayed move meets a block on x then the packet is accepted (x 21.6)" TO TL-CASE
     MOVE 21600 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-X(WS-ROW) * 1000
     PERFORM ASSERT-N
     MOVE "edge push: given that replayed move then the server velocity x is 0 (59 13.5, 8.2 collision response)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: given that replayed move then the server velocity z stays 0.2 (speed factor 1)" TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VZ(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "air" TO WS-KEY
     PERFORM PLACE-AT
     MOVE "soul_sand" TO WS-KEY
     MOVE 20 TO WS-CX
     MOVE 100 TO WS-CY
     PERFORM PLACE-AT
     MOVE 20.5 TO WS-FX WS-FZ
     MOVE 100.875 TO WS-FY
     PERFORM SEND-MOVE
     MOVE 0.3 TO PM-VX(WS-ROW)
     MOVE 0 TO PM-VZ(WS-ROW)
     MOVE 20.6 TO WS-FX
     PERFORM SEND-MOVE
     MOVE "edge push: given a replayed move on soul sand then the server velocity x is 0.3 x 0.4f = 0.12 (59 13.5, 8.3)" TO TL-CASE
     MOVE 1200000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "obsidian" TO WS-KEY
     PERFORM PLACE-AT
     MOVE 101 TO WS-FY
     PERFORM REST-ALICE

*>   53 section 5.1: the server's replay of a Move Player is clamped by the edge rule too.
     MOVE 1 TO PL-SNEAKING(WS-ROW)
     MOVE 23.5 TO WS-FX
     MOVE 22.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE 24.4 TO WS-FX
     PERFORM SEND-MOVE
     MOVE "edge push: given a sneaking player when a packet crosses the platform edge then the replayed move is clamped (53 5.1)"
         TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PM-MOVE-X(WS-ROW) < 0.85 AND PM-MOVE-X(WS-ROW) > 0.5
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE 0 TO PL-SNEAKING(WS-ROW)
     MOVE 20.5 TO WS-FX WS-FZ
     PERFORM REST-ALICE

*>   59 section 13.5: "a server-side ground jump (with the 0.2 sprint boost) when a position packet leaves the ground upward".
     MOVE 101.42 TO WS-FY
     MOVE 0 TO WS-FLAGS
     PERFORM SEND-MOVE
     MOVE "edge push: given a packet that leaves the ground upward then the server velocity y is the jump power 0.42f (59 6.2)"
         TO TL-CASE
     MOVE 4200000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: given that jump without sprint then the server velocity z stays 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VZ(WS-ROW) * 10000000
     PERFORM ASSERT-N
     PERFORM REST-ALICE
*>   A Move Player Pos Rot on the ground turns the player to yaw 0 (facing +z) first.
     MOVE 31 TO WS-MOVE
     PERFORM SEND-MOVE
     MOVE 30 TO WS-MOVE
     MOVE 1 TO PL-SPRINTING(WS-ROW)
     MOVE 101.42 TO WS-FY
     MOVE 0 TO WS-FLAGS
     PERFORM SEND-MOVE
     MOVE "edge push: given a sprinting player facing +z when a packet leaves the ground upward then the server velocity z is 0.2"
         TO TL-CASE
     MOVE 2000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VZ(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 0 TO PL-SPRINTING(WS-ROW)
     PERFORM REST-ALICE

*>   Worked example "fall damage while walking": a 10 block fall that starts without a jump (the ground is left by a packet
*>   that does not rise) and lands exactly on the top, so the server velocity is the resting one all along.
     MOVE 0 TO WS-FLAGS
     PERFORM SEND-MOVE
     MOVE 110 TO WS-FY
     PERFORM SEND-MOVE
     MOVE 111 TO WS-FY
     PERFORM SEND-MOVE
     MOVE 106 TO WS-FY
     PERFORM SEND-MOVE
     MOVE 101.5 TO WS-FY
     PERFORM SEND-MOVE
     MOVE 101 TO WS-FY
     MOVE 1 TO WS-FLAGS
     PERFORM SEND-MOVE
     MOVE "edge push: given a 10 block fall when the player lands then the damage is 7 (59 12.4)" TO TL-CASE
     MOVE 13 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-HEALTH(WS-ROW)
     PERFORM ASSERT-N
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-103 PB-BUFFER WS-FOUND
     MOVE "edge push: given that damage then no Set Entity Motion is sent before the next tracker pass (59 13.5)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE 0 TO WS-EX WS-EZ
     MOVE -0.0784000015 TO WS-EY
     PERFORM QUANTISE
     MOVE "edge push: worked fall damage: the next tick sends Set Entity Motion with the server velocity (0, -0.0784, 0)" TO TL-CASE
     PERFORM CHECK-MOTION
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-103 PB-BUFFER WS-FOUND
     MOVE "edge push: given the mark was sent when another tick runs then no second Set Entity Motion follows" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     PERFORM REST-ALICE

*>   Worked example "sprint hit by a player": Bobby 1 block east, yaw 90, sprinting, full charge.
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
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     CALL "TEST-ATTACK" USING WS-BOB PL-ENTITY-ID(WS-ROW)
     MOVE -0.6999939 TO WS-QX
     MOVE 0.3999878 TO WS-QY
     MOVE 0 TO WS-QZ
     MOVE "edge push: worked sprint hit: Set Entity Motion at once with (-0.6999939, 0.3999878, 0)" TO TL-CASE
     PERFORM CHECK-MOTION
     MOVE "edge push: worked sprint hit: the server velocity x afterwards is 0 (restored)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: worked sprint hit: the server velocity y afterwards is -0.0784 (restored)" TO TL-CASE
     MOVE -784000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 0 TO PL-SPRINTING(WS-BROW)
     MOVE WS-BOB TO WS-WHO
     MOVE 23.5 TO WS-FX
     MOVE 18.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE WS-ALICE TO WS-WHO
     MOVE 20.5 TO WS-FX WS-FZ
     PERFORM REST-ALICE

*>   Worked example "explosion": radius 4, centre level with the feet 4 blocks west of the player.
*>   Resistance IV for the explosion: its 22 points (17 section 4.11) would kill a player of 20 health.
     CALL "EFFECT-ADD" USING WS-ROW WS-RESIST-ID WS-RESIST-AMP WS-RESIST-TICKS WS-ZERO-FLAGS
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     MOVE 16.5 TO WS-BX
     CALL "EXPLODE-RUN" USING WS-DIM WS-BX WS-FY WS-FZ WS-POWER WS-ZERO WS-ZERO2 WS-ZERO3
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-36 PB-BUFFER WS-FOUND
     MOVE 0 TO PB-POS
     CALL "PB-GET-VARINT" USING PB-BUFFER WS-GOT
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-D
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-D
     CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-D
     CALL "PB-GET-FLOAT" USING PB-BUFFER WS-F
     CALL "PB-GET-INT" USING PB-BUFFER WS-N
     CALL "PB-GET-BOOL" USING PB-BUFFER WS-BOOL
     MOVE 0 TO WS-EX WS-EY WS-EZ
     IF WS-FOUND = 1 AND WS-BOOL = 1
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-EX
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-EY
         CALL "PB-GET-DOUBLE" USING PB-BUFFER WS-EZ
     END-IF
     MOVE "edge push: worked explosion: the Explode knockback x is 0.4634350" TO TL-CASE
     MOVE 4634350 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-EX * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: worked explosion: the Explode knockback y is 0.1876912" TO TL-CASE
     MOVE 1876912 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = WS-EY * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: worked explosion: the server velocity x is 0.4634350 (the knockback added)" TO TL-CASE
     MOVE 4634350 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: worked explosion: the server velocity y is 0.1092912 (the knockback added)" TO TL-CASE
     MOVE 1092912 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE PM-VX(WS-ROW) TO WS-EX
     MOVE PM-VY(WS-ROW) TO WS-EY
     MOVE PM-VZ(WS-ROW) TO WS-EZ
     PERFORM QUANTISE
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE "edge push: worked explosion: the damaged player's next tracker pass sends the server velocity (59 13.5 tick order)"
         TO TL-CASE
     PERFORM CHECK-MOTION
     MOVE "edge push: worked explosion: after its own movement tick the server velocity x is 0.2530355" TO TL-CASE
     MOVE 2530355 TO TL-EXPECTED-N
*>   The value is 0.25303555...: the document's seven digits are its first seven, so the comparison truncates.
     COMPUTE TL-OBSERVED-N = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: worked explosion: after its own movement tick the server velocity y is 0.0287054" TO TL-CASE
     MOVE 287054 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 40 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     PERFORM REST-ALICE

*>   Worked example "mob hit (default knockback from the east) on a standing player".
     MOVE "minecraft:cow" TO WS-ENT-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-ENT-KEY WS-COW-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE 21.5 TO WS-MX
     CALL "MOB-SPAWN" USING WS-DIM WS-COW-TYPE WS-MX WS-FY WS-FZ WS-YAW WS-COW
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-TEXT
     CALL "HEALTH-MOB-HIT" USING WS-ROW WS-AMOUNT WS-COW
     MOVE "edge push: worked mob hit: the server velocity x after the default knockback is -0.4" TO TL-CASE
     MOVE -4000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: worked mob hit: the server velocity y after the default knockback is 0.3608" TO TL-CASE
     MOVE 3608000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     MOVE -0.3999878 TO WS-QX
     MOVE 0.3608008 TO WS-QY
     MOVE 0 TO WS-QZ
     MOVE "edge push: worked mob hit: a hit of the packet phase is sent by the next pass as (-0.3999878, 0.3608008, 0)" TO TL-CASE
     PERFORM CHECK-MOTION
     MOVE "edge push: worked mob hit: the player's server movement (ground friction 0.6) leaves x -0.2184" TO TL-CASE
     MOVE -2184000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "edge push: worked mob hit: the player's server movement leaves y 0.2751840" TO TL-CASE
     MOVE 2751840 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     STOP RUN.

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
 END PROGRAM ACC-F3US1-SERVER-VELOCITY.
 COPY CORETEST.
