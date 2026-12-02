*> Acceptance test of feature 003, user story 1, scenario 9: fluids (docs/protocol/59 sections 7.4, 7.5, 6.3, 7.6 and 7.7 with 53
*> section 9.1). A pool in the floor of the test world: the cells x 2 to 12, z 2 to 12, y 5 to 9 hold water sources, later lava
*> sources; the pool's floor is at y 5, its banks' top at y 10, air from y 10.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-FLUIDS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 COPY CONTENT.
 01 WS-BKEY                PIC X(40).
 01 WS-PROPS               PIC X(80).
 01 WS-WATER               BINARY-LONG.
 01 WS-LAVA                BINARY-LONG.
 01 WS-AT-X                FLOAT-LONG VALUE 7.5.
 01 WS-AT-Y                FLOAT-LONG.
 01 WS-AT-Z                FLOAT-LONG VALUE 7.5.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE 1 TO CT-OPEN
     CALL "CONTENT-SET-COUNTS"
     MOVE 0 TO ST-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE "water" TO WS-BKEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-WATER
     MOVE "lava" TO WS-BKEY
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-LAVA
     MOVE WS-WATER TO WS-BLOCK
     PERFORM FILL-POOL
*>   Water: sinking, rising, the sneak sink (59 sections 7.4 and 6.3).
     MOVE 8 TO WS-AT-Y
     PERFORM PLACE
     MOVE "acceptance US1-9: Given a Player at rest in deep water, When no key is held, Then it sinks as 59 7.4 lists" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 -0.005 -0.009 -0.0122 -0.01476" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 6.5 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-9: When jump is held in deep water, Then it rises (59 6.3: 0.04 a tick added)" TO WS-NAME
     MOVE "0.04 0.067 0.0886 0.10588 0.119704" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-UP
     MOVE 8.5 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-9: When shift is held in water, Then it sinks faster (59 6.3: 0.04 a tick taken)" TO WS-NAME
     MOVE "-0.04 -0.077 -0.1066 -0.13028 -0.149224" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-UP
*>   Water: wading on the pool's floor.
     MOVE 5 TO WS-AT-Y
     MOVE 3.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-9: Given a Player on the floor of the pool, When forward is held, Then it wades as 59 7.4 lists" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0196 0.03528 0.047824" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 30 TO WS-N
     PERFORM LAPS
     PERFORM ONE-TICK
     MOVE "acceptance US1-9: Then wading settles at 0.098 blocks a tick (1.96 blocks a second)" TO TL-CASE
     MOVE 0.098 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
*>   Water: swimming (sprint with the eyes under water).
     MOVE 7 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM PLACE
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-9: Given a Player under water, When it sprints forward, Then it moves as 59 7.4 lists for a swimmer" TO WS-NAME
     MOVE "0.0196 0.03724 0.053116" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "acceptance US1-9: Then it swims (the swimming flag), a level look keeping its height (53 9.1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-SWIMMING = 1 AND FUNCTION ABS(PL-Y - 7) < 0.0000001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE 30 TO WS-N
     PERFORM LAPS
     PERFORM ONE-TICK
     MOVE "acceptance US1-9: Then swimming settles at 0.196 blocks a tick (3.92 blocks a second)" TO TL-CASE
     MOVE 0.196 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR
     MOVE 90 TO PL-PITCH
     MOVE 0 TO PL-VY
     MOVE 8.5 TO PL-Y
     MOVE 3.5 TO PL-Z
     MOVE "acceptance US1-9: When the swimmer looks straight down, Then the look steers it down (53 9.1: k 0.085)" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "-0.085 -0.14722" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 0 TO PL-PITCH
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE CC-KEY-LEFT-CONTROL TO WS-KEY
     PERFORM KEY-UP
     MOVE 5 TO WS-N
     PERFORM RUN-TICKS
*>   Water: over the edge of the pool (59 section 7.6). The bank is the cell z 13; its top is y 10.
     MOVE 9.3 TO WS-AT-Y
     MOVE 12.69 TO WS-AT-Z
     PERFORM PLACE
     MOVE -0.005 TO PL-VY
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-9: Given a Player pushing against the bank 0.7 under its top, Then no ledge assist (vy -0.009)" TO TL-CASE
     MOVE -0.009 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     MOVE 9.45 TO WS-AT-Y
     PERFORM PLACE
     MOVE -0.005 TO PL-VY
     PERFORM ONE-TICK
     MOVE "acceptance US1-9: Given it 0.55 under the top, When it pushes against the bank, Then the ledge assist sets vy 0.3" TO TL-CASE
     MOVE 0.3 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     MOVE 14 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-9: Then the Player leaves the pool over its edge and stands on the bank (y 10, z past 13)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-Y = 10 AND PL-ON-GROUND = 1 AND PL-Z > 13 AND PL-IN-WATER = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
*>   Lava (59 section 7.5).
     MOVE WS-LAVA TO WS-BLOCK
     PERFORM FILL-POOL
     MOVE 8 TO WS-AT-Y
     MOVE 3.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE "acceptance US1-9: Given a Player at rest in deep lava, When no key is held, Then it sinks as 59 7.5 lists" TO WS-NAME
     MOVE "0 -0.02 -0.03 -0.035" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 7 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-9: When jump is held in deep lava, Then it rises 0.04 a tick" TO WS-NAME
     MOVE "0.04 0.04 0.04" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-UP
     MOVE 8 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-9: When shift is held in lava, Then it sinks as with no key (the sneak sink is water only)" TO WS-NAME
     MOVE "0 -0.02 -0.03 -0.035" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-UP
     MOVE 7 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-9: When forward is held in deep lava, Then it moves as 59 7.5 lists" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0196 0.0294 0.0343" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 9.45 TO WS-AT-Y
     MOVE 12.69 TO WS-AT-Z
     PERFORM PLACE
     MOVE -0.005 TO PL-VY
     PERFORM ONE-TICK
     MOVE "acceptance US1-9: When it pushes against the bank of the lava pool 0.55 under its top, Then the ledge assist sets vy 0.3" TO TL-CASE
     MOVE 0.3 TO WS-WANT
     MOVE PL-VY TO WS-GOT
     PERFORM NEAR
     STOP RUN.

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
 END PROGRAM ACC-F3US1-FLUIDS.
 COPY CLTEST.
 COPY TESTSTATE.
