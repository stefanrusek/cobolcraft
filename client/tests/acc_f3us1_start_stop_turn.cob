*> Acceptance test of feature 003, user story 1, scenario 14 (specs/003-vanilla-movement/spec.md): for each way of moving of the
*> spec's Assumptions, starting, stopping and turning change the speed tick by tick as docs/protocol/59 section 7 states: no tick
*> goes from rest to full speed or from full speed to rest where a table builds it up or winds it down. A list printed in 59 is
*> used as printed; a list marked "derived" is computed here from the section's rule and its printed constants (the
*> acceleration added each tick and the drag the tick ends with), to the same 7 decimals. A quarter turn (yaw 0 to 90, forward
*> held) winds the old axis down as a release does and builds the new one (-x) up as a start does; the old axis is not cleared
*> at 0.003, because the two horizontal axes are judged together (59 section 3: vx^2 + vz^2 < 9.0E-6).
*> The world is TEST-PLAY's (F3TICK.cpy); the fluid and climbing parts open the standard set as acc_f3us1_fluids and
*> acc_f3us1_climb do: a pool x 2 to 12, z 2 to 12, y 5 to 9; a wall at z 9 with a ladder in front of it at (7, 10 to 14, 8).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-START-STOP-TURN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 COPY CONTENT.
 01 WS-CONN                BINARY-LONG VALUE 1.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PATH                PIC X(256).
 01 WS-TEXT                PIC X(1024).
 01 WS-BKEY                PIC X(40).
 01 WS-TAG                 PIC X(112).
 01 WS-PROPS               PIC X(80).
 01 WS-WATER               BINARY-LONG.
 01 WS-LAVA                BINARY-LONG.
 01 WS-LADDER              BINARY-LONG.
 01 WS-AT-X                FLOAT-LONG VALUE 7.5.
 01 WS-AT-Y                FLOAT-LONG.
 01 WS-AT-Z                FLOAT-LONG VALUE 3.5.
 01 WS-D1                  FLOAT-LONG.
 01 WS-D2                  FLOAT-LONG.
 01 WS-D3                  FLOAT-LONG.
 PROCEDURE DIVISION.
*>   Walking (59 section 7.2, "Worked: start, stop, sprint on ordinary ground").
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: walking: Given rest, When forward is held, Then the speed builds up" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0980000 0.1515080 0.1807234 0.1966750 0.2053846 0.2101400 0.2127364 0.2141541" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-14: walking: Given the steady walk, When forward is released, Then the speed winds down" TO WS-NAME
     MOVE "0.1178591 0.0643511 0.0351357 0.0191841 0.0104745 0.0057191 0.0031226 0" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 48 TO WS-N
     PERFORM RUN-TICKS
     MOVE 90 TO PL-YAW
     MOVE "acceptance US1-14: walking: Given the steady walk, When the Player turns a quarter, Then the old axis winds down" TO WS-NAME
     MOVE "0.1178591 0.0643511 0.0351357 0.0191841 0.0104745 0.0057191 0.0031226 0.0017050" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 48 TO WS-N
     PERFORM RUN-TICKS
     MOVE 90 TO PL-YAW
     MOVE "acceptance US1-14: walking: Given that quarter turn, Then the new axis builds up" TO WS-NAME
     MOVE 5 TO WS-KIND
     MOVE "-0.0980000 -0.1515080 -0.1807234 -0.1966750 -0.2053846 -0.2101400" TO WS-LIST
     PERFORM RUN-LIST

*>   Sprinting (59 section 7.2: steady 0.2806168, the release list; derived: the build-up from the acceleration 0.1274 and the
*>   drag 0.546).
     PERFORM SPRINT-STEADY
     MOVE "acceptance US1-14: sprinting: Given the walk, When sprint is added, Then the steady speed is 0.2806168" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.2806168" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-14: sprinting: Given the steady sprint, When forward is released, Then the speed winds down" TO WS-NAME
     MOVE "0.1532168 0.0836564 0.0456764 0.0249393 0.0136169 0.0074348 0.0040594 0" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM SPRINT-STEADY
     MOVE 90 TO PL-YAW
     MOVE "acceptance US1-14: sprinting: Given the steady sprint, When the Player turns a quarter, Then the old axis winds down" TO WS-NAME
     MOVE "0.1532168 0.0836564 0.0456764 0.0249393 0.0136169 0.0074348 0.0040594 0.0022164" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM SPRINT-STEADY
     MOVE 90 TO PL-YAW
     MOVE "acceptance US1-14: sprinting: Given that quarter turn, Then the new axis builds up (derived)" TO WS-NAME
     MOVE 5 TO WS-KIND
     MOVE "-0.1274000 -0.1969604 -0.2349404 -0.2556775 -0.2669999 -0.2731820" TO WS-LIST
     PERFORM RUN-LIST

*>   Sneaking (59 section 6: the sneaking factor 0.3; steady 0.0647577; derived: acceleration 0.0294, drag 0.546).
     PERFORM START-PLAY
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM ONE-TICK
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: sneaking: Given rest with shift held, When forward is held, Then the speed builds up (derived)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0294000 0.0454524 0.0542170 0.0590025 0.0616154 0.0630420" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-14: sneaking: Then it settles at 0.0647577" TO WS-NAME
     MOVE "0.0647577" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-14: sneaking: When forward is released, Then the speed winds down (derived)" TO WS-NAME
     MOVE "0.0353577 0.0193053 0.0105407 0.0057552 - 0" TO WS-LIST
     PERFORM RUN-LIST

*>   In the air (59 section 7.2, "Worked: air control and free fall").
     PERFORM START-PLAY
     MOVE 60 TO PL-Y
     MOVE 0 TO PL-VY PL-ON-GROUND
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: in the air: Given horizontal rest, When forward is held, Then the speed builds up" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0196000 0.0374360 0.0536668 0.0684368" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE 0.25 TO PL-VZ
     MOVE "acceptance US1-14: in the air: Given speed 0.25, When no key is held, Then the speed winds down by the drag only" TO WS-NAME
     MOVE "0.25 0.2275 0.2070250 0.1883928" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 0 TO PL-VX
     MOVE 0.25 TO PL-VZ
     MOVE 90 TO PL-YAW
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: in the air: Given speed 0.25, When the Player turns a quarter with forward held, Then the new axis builds up" TO WS-NAME
     MOVE 5 TO WS-KIND
     MOVE "-0.0196000 -0.0374360 -0.0536668 -0.0684368" TO WS-LIST
     PERFORM RUN-LIST

*>   On ice (59 section 7.2, the ice table: acceleration 0.0224906, steady 0.2078617, the release list; derived: the build-up
*>   from rest with the drag 0.98 x 0.91).
     PERFORM START-PLAY
     MOVE 980 TO BSH-SLIP(3)
     MOVE -15.5 TO PL-Z
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: on ice: Given rest, When forward is held, Then the speed builds up (derived)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0224906 0.0425478 0.0604347 0.0763863 0.0906120 0.1032984" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 144 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-14: on ice: Then it settles at 0.2078617" TO WS-NAME
     MOVE "0.2078617" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-14: on ice: When forward is released, Then the Player slides on" TO WS-NAME
     MOVE "0.1853711 0.1653140 0.1474270 0.1314754 0.1172498 0.1045633 0.0932496 0.0831600" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 0 TO BSH-SLIP(3)

*>   Flying (59 section 7.8).
     PERFORM START-PLAY
     MOVE "contract/fixtures/wire/play-s2c-41-player-abilities-creative.hex" TO WS-PATH
     CALL "TEST-FEED" USING CLIENT-STATE WS-CONN WS-PATH
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     PERFORM KEY-DOWN
     PERFORM KEY-UP
     MOVE 30 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-14: flying: setup: the Player flies at rest" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-FLYING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: flying: Given rest, When forward is held, Then the speed builds up" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.049 0.09359 0.1341669 0.1710919" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM FLY-LAPS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-14: flying: Given the steady flight, When forward is released, Then the Player glides on (x 0.91 a tick)" TO WS-NAME
     MOVE "0.4954446 0.4508546" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 40 TO WS-N
     PERFORM FLY-LAPS
     MOVE 0 TO PL-VX
     MOVE 90 TO PL-YAW
     MOVE "acceptance US1-14: flying: Given the steady flight, When the Player turns a quarter, Then the new axis builds up" TO WS-NAME
     MOVE 5 TO WS-KIND
     MOVE "-0.049 -0.09359 -0.1341669 -0.1710919" TO WS-LIST
     PERFORM RUN-LIST

*>   The standard set: ladder, water, lava.
     PERFORM START-PLAY
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE 1 TO CT-OPEN
     CALL "CONTENT-SET-COUNTS"
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "ladder" TO WS-BKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BKEY
     MOVE 0 TO ST-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE "ladder" TO WS-BKEY
     MOVE "facing=north,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-LADDER
     MOVE "water" TO WS-BKEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-WATER
     MOVE "lava" TO WS-BKEY
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-LAVA
*>   Climbing (59 section 7.3, the ladder example).
     MOVE 2 TO WS-BLOCK
     MOVE 9 TO WS-BZ
     PERFORM VARYING WS-BX FROM 2 BY 1 UNTIL WS-BX > 12
         PERFORM VARYING WS-BY FROM 10 BY 1 UNTIL WS-BY > 15
             CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BLOCK
         END-PERFORM
     END-PERFORM
     MOVE 8 TO WS-BZ
     MOVE 7 TO WS-BX
     PERFORM VARYING WS-BY FROM 10 BY 1 UNTIL WS-BY > 14
         CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-LADDER
     END-PERFORM
     MOVE 7.5 TO PL-X
     MOVE 8.5 TO PL-Z
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: climbing: Given the floor at a ladder, When the Player pushes into the wall, Then it climbs 0.1176 a tick from the second tick" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 0.1176 0.1176 0.1176" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 16 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE 6 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-14: climbing: When forward is released, Then the Player slides down 0.15 a tick" TO WS-NAME
     MOVE "-0.15 -0.15 -0.15" TO WS-LIST
     PERFORM RUN-LIST
*>   In water (59 section 7.4: the wading row; derived: the release with the drag 0.8).
     PERFORM START-PLAY
     MOVE WS-WATER TO WS-BLOCK
     PERFORM FILL-POOL
     MOVE 5 TO WS-AT-Y
     PERFORM PLACE
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: in water: Given rest on the pool's floor, When forward is held, Then the speed builds up" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0196 0.03528 0.047824" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 30 TO WS-N
     PERFORM LAPS
     MOVE "acceptance US1-14: in water: Then it settles at 0.098" TO WS-NAME
     MOVE "0.098" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-14: in water: When forward is released, Then the speed winds down (derived)" TO WS-NAME
     MOVE "0.0784000 0.0627200 0.0501760 0.0401408" TO WS-LIST
     PERFORM RUN-LIST
*>   Swimming (59 section 7.4: the swimming row). The release is checked as a winding down: three ticks, each shorter than
*>   the one before and none at rest.
     MOVE 7 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM PLACE
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: swimming: Given rest under water, When the Player sprints forward, Then the speed builds up" TO WS-NAME
     MOVE "0.0196 0.03724 0.053116" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 30 TO WS-N
     PERFORM LAPS
     MOVE "acceptance US1-14: swimming: Then it settles at 0.196" TO WS-NAME
     MOVE "0.196" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK
     COMPUTE WS-D1 = PL-Z - WS-PREV-Z
     PERFORM ONE-TICK
     COMPUTE WS-D2 = PL-Z - WS-PREV-Z
     PERFORM ONE-TICK
     COMPUTE WS-D3 = PL-Z - WS-PREV-Z
     MOVE "acceptance US1-14: swimming: When forward is released, Then the speed winds down over the next ticks (no stop at once)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-D1 < 0.196 AND WS-D1 > WS-D2 AND WS-D2 > WS-D3 AND WS-D3 > 0.003
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
*>   In lava (59 section 7.5; derived: the release with the factor 0.5).
     MOVE WS-LAVA TO WS-BLOCK
     PERFORM FILL-POOL
     MOVE 7 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-14: in lava: Given rest in deep lava, When forward is held, Then the speed builds up" TO WS-NAME
     MOVE "0.0196 0.0294 0.0343" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-14: in lava: When forward is released, Then the speed winds down (derived)" TO WS-NAME
     MOVE "0.0171500 0.0085750 0.0042875 0" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

*> A steady sprint toward +z: forward, then sprint, 40 ticks each.
 SPRINT-STEADY.
     PERFORM START-PLAY
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-LEFT-CONTROL TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS.

*> The Player at rest at (WS-AT-X, WS-AT-Y, WS-AT-Z), off the ground.
 PLACE.
     MOVE WS-AT-X TO PL-X
     MOVE WS-AT-Y TO PL-Y
     MOVE WS-AT-Z TO PL-Z
     MOVE 0 TO PL-VX PL-VY PL-VZ PL-ON-GROUND.

*> WS-N times five ticks, the Player set back to z 3.5 before each five.
 LAPS.
     PERFORM WS-N TIMES
         MOVE 3.5 TO PL-Z
         PERFORM 5 TIMES
             PERFORM ONE-TICK
         END-PERFORM
     END-PERFORM
     MOVE 3.5 TO PL-Z.

 FLY-LAPS.
     PERFORM WS-N TIMES
         MOVE 0.5 TO PL-Z
         PERFORM 5 TIMES
             PERFORM ONE-TICK
         END-PERFORM
     END-PERFORM
     MOVE 0.5 TO PL-Z.

 FILL-POOL.
     PERFORM VARYING WS-BX FROM 2 BY 1 UNTIL WS-BX > 12
         PERFORM VARYING WS-BZ FROM 2 BY 1 UNTIL WS-BZ > 12
             PERFORM VARYING WS-BY FROM 5 BY 1 UNTIL WS-BY > 9
                 CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BLOCK
             END-PERFORM
         END-PERFORM
     END-PERFORM.

 KEY-DOWN.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 KEY-UP.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-START-STOP-TURN.
 COPY CLTEST.
 COPY TESTSTATE.
