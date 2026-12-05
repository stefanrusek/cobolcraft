*> Acceptance test of feature 003, user story 1, scenario 15: every block of the closed list of docs/protocol/59 section 10.1 that
*> a walking, jumping or falling Player observes (data-model section 3; each expected value from the section the row cites).
*> Every case builds its blocks around the column (6, y, 6) of the test world (floor top y 10) and clears the site afterwards.
*> Values the documents print are compared to 7 decimals; the first step on ice is derived from 59 sections 4.1 and 4.2
*> (0.098 x 0.216 / F^3) and compared to 5 decimals.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-BLOCKS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 COPY CONTENT.
 01 WS-BKEY                PIC X(40).
 01 WS-IKEY                PIC X(112).
 01 WS-TAG                 PIC X(112).
 01 WS-PROPS               PIC X(80).
 01 WS-S                   BINARY-LONG.
 01 WS-S2                  BINARY-LONG.
 01 WS-BOOTS               BINARY-LONG.
 01 WS-ROW                 PIC X(270).
 01 WS-STATUS              BINARY-LONG.
 01 WS-AT-X                FLOAT-LONG.
 01 WS-AT-Y                FLOAT-LONG.
 01 WS-AT-Z                FLOAT-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-X1                  BINARY-LONG.
 01 WS-Y0                  BINARY-LONG.
 01 WS-Y1                  BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-FLOOR               BINARY-LONG VALUE 2.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE 1 TO CT-OPEN
     CALL "CONTENT-SET-COUNTS"
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "ladder" TO WS-BKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BKEY
     MOVE "scaffolding" TO WS-BKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BKEY
     MOVE "minecraft:causes_suffocation" TO WS-TAG
     MOVE "stone" TO WS-BKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BKEY
     MOVE 0 TO ST-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE "leather_boots" TO WS-IKEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-IKEY WS-BOOTS WS-ROW WS-STATUS
     MOVE "ice" TO WS-BKEY
     PERFORM FIND
     PERFORM LAY-FLOOR
     MOVE 6.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM ONE-TICK
     MOVE "acceptance US1-15: Given a Player at rest on ice, When forward is pressed, Then the first tick moves 0.02249 (59 4.2)" TO TL-CASE
     MOVE 0.02249 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR5
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "packed_ice" TO WS-BKEY
     PERFORM FIND
     PERFORM LAY-FLOOR
     MOVE 6.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM ONE-TICK
     MOVE "acceptance US1-15: Given a Player at rest on packed_ice, When forward is pressed, Then the first tick moves 0.02249 (59 4.2)" TO TL-CASE
     MOVE 0.02249 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR5
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "frosted_ice" TO WS-BKEY
     MOVE "age=0" TO WS-PROPS
     PERFORM FIND
     PERFORM LAY-FLOOR
     MOVE 6.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM ONE-TICK
     MOVE "acceptance US1-15: Given a Player at rest on frosted_ice, When forward is pressed, Then the first tick moves 0.02249 (59 4.2)" TO TL-CASE
     MOVE 0.02249 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR5
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "blue_ice" TO WS-BKEY
     PERFORM FIND
     PERFORM LAY-FLOOR
     MOVE 6.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     PERFORM ONE-TICK
     MOVE "acceptance US1-15: Given a Player at rest on blue_ice, When forward is pressed, Then the first tick moves 0.02188 (59 4.2)" TO TL-CASE
     MOVE 0.02188 TO WS-WANT
     COMPUTE WS-GOT = PL-Z - WS-PREV-Z
     PERFORM NEAR5
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "slime_block" TO WS-BKEY
     PERFORM FIND
     PERFORM LAY-FLOOR
     MOVE 6.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-15: Given a Player at rest on slime, When it walks, Then it moves as 59 10.3 lists" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.0413438 0.0538550 0.0576411 0.0587868" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE 6.5 TO WS-AT-X
     MOVE 13 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE 10 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-15: Given a drop of 3 blocks onto slime, Then tick 10 bounces: stored vy 0.5906876 (59 10.3)" TO TL-CASE
     MOVE 0.5906876 TO WS-WANT
     COMPUTE WS-GOT = PL-VY
     PERFORM NEAR
     PERFORM CLEAR-SITE
     MOVE "red_bed" TO WS-BKEY
     MOVE "facing=north,occupied=false,part=foot" TO WS-PROPS
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 10 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 13.5625 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE 10 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-15: Given a drop of 3 blocks onto a dyed bed, Then tick 10 bounces: stored vy 0.4234157 (59 10.3)" TO TL-CASE
     MOVE 0.4234157 TO WS-WANT
     COMPUTE WS-GOT = PL-VY
     PERFORM NEAR
     PERFORM CLEAR-SITE
     MOVE "soul_sand" TO WS-BKEY
     PERFORM FIND
     PERFORM LAY-FLOOR
     MOVE 6.5 TO WS-AT-X
     MOVE 9.875 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-15: Given a Player at rest on soul_sand, When it walks, Then it moves as 59 8.4 lists" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.098 0.1194032 0.1240777 0.1250986" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "honey_block" TO WS-BKEY
     PERFORM FIND
     PERFORM LAY-FLOOR
     MOVE 6.5 TO WS-AT-X
     MOVE 9.9375 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-15: Given a Player at rest on honey_block, When it walks, Then it moves as 59 8.4 lists" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "0.098 0.1194032 0.1240777 0.1250986" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "honey_block" TO WS-BKEY
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 16 TO WS-Y1
     MOVE 7 TO WS-Z0
     MOVE 7 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 15 TO WS-AT-Y
     MOVE 6.7625 TO WS-AT-Z
     PERFORM PLACE
     MOVE -0.0784 TO PL-VY
     MOVE "acceptance US1-15: Given a Player falling beside a honey wall, Then it slides: -0.1274 a tick from tick 3 (59 10.4)" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "-0.0784 -0.155232 -0.1274 -0.1274" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM CLEAR-SITE
     MOVE "cobweb" TO WS-BKEY
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 10 TO WS-Y1
     MOVE 4 TO WS-Z0
     MOVE 8 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-15: Given a Player in a cobweb, When it walks, Then it moves 0.0245 a tick (59 10.2)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "- 0.0245 0.0245" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 1 TO EF-COUNT
     MOVE 36 TO EF-ID(1)
     MOVE 0 TO EF-AMP(1)
     MOVE "acceptance US1-15: Given the Weaving effect, When it walks in the cobweb, Then it moves 0.049 a tick (44 x1 2.4)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "- 0.049 0.049" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "sweet_berry_bush" TO WS-BKEY
     MOVE "age=0" TO WS-PROPS
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 10 TO WS-Y1
     MOVE 4 TO WS-Z0
     MOVE 8 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-15: Given a Player in a sweet berry bush, When it walks, Then it moves 0.0784 a tick (59 10.2)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "- 0.0784 0.0784" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "powder_snow" TO WS-BKEY
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 10 TO WS-Y1
     MOVE 4 TO WS-Z0
     MOVE 8 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 4.5 TO WS-AT-Z
     PERFORM PLACE
     PERFORM SETTLE
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-15: Given a Player in powder snow without boots, When it walks, Then it moves 0.0882 a tick (59 10.2)" TO WS-NAME
     MOVE 1 TO WS-KIND
     MOVE "- 0.0882 0.0882" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE 1 TO IX-COUNT(4)
     MOVE WS-BOOTS TO IX-ITEM(4)
     MOVE 6.5 TO WS-AT-X
     MOVE 11 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-15: Given leather boots, When the Player stands on powder snow, Then it stays on top (59 10.6)" TO TL-CASE
     MOVE 11 TO WS-WANT
     COMPUTE WS-GOT = PL-Y
     PERFORM NEAR
     MOVE 0 TO IX-COUNT(4)
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-15: When the boots are taken off, Then the Player sinks into the powder snow (59 10.6)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-Y < 10.99
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     PERFORM CLEAR-SITE
*>   The lists of 59 10.2 are for a box that overlaps three column cells at every pass: the starts 12.25 and 20.9 keep it so.
     MOVE "bubble_column" TO WS-BKEY
     MOVE "drag=false" TO WS-PROPS
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 25 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 12.25 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE -0.005 TO PL-VY
     MOVE "acceptance US1-15: Given a Player entering a bubble column up with vy -0.005, Then it moves as 59 10.2 lists" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "-0.005 0.171 0.3118 0.42444" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM CLEAR-SITE
     MOVE "bubble_column" TO WS-BKEY
     MOVE "drag=true" TO WS-PROPS
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 25 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 20.9 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE -0.005 TO PL-VY
     MOVE "acceptance US1-15: Given a Player entering a bubble column down with vy -0.005, Then it moves as 59 10.2 lists" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "-0.005 -0.099 -0.1742 -0.23436 -0.282488" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM CLEAR-SITE
     MOVE "ladder" TO WS-BKEY
     MOVE "facing=north,waterlogged=false" TO WS-PROPS
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 12 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 11.5 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE "acceptance US1-15: Given a Player at rest on a ladder, When no key is held, Then it descends no faster than 0.15 a tick (59 7.3)" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 -0.0784 -0.15" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "oak_trapdoor" TO WS-BKEY
     MOVE "facing=north,half=bottom,open=true,powered=false,waterlogged=false" TO WS-PROPS
     PERFORM FIND
     MOVE 13 TO WS-Y0
     MOVE 13 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 13.9 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE "acceptance US1-15: Given an open trapdoor facing north over a ladder facing north, Then it is climbable (59 7.3)" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 -0.0784 -0.15" TO WS-LIST
     PERFORM RUN-LIST
     MOVE "oak_trapdoor" TO WS-BKEY
     MOVE "facing=south,half=bottom,open=true,powered=false,waterlogged=false" TO WS-PROPS
     PERFORM FIND
     MOVE 13 TO WS-Y0
     MOVE 13 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 13.9 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE "acceptance US1-15: Given an open trapdoor facing south over a ladder facing north, Then it is not climbable (59 7.3)" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 -0.0784 -0.155232" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM CLEAR-SITE
     MOVE "scaffolding" TO WS-BKEY
     MOVE "bottom=false,distance=0,waterlogged=false" TO WS-PROPS
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 10 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 11 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-15: Given a Player on top of scaffolding, When shift is not held, Then the scaffolding holds it (59 10.6)" TO TL-CASE
     MOVE 11 TO WS-WANT
     COMPUTE WS-GOT = PL-Y
     PERFORM NEAR
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     MOVE 3 TO WS-N
     PERFORM RUN-TICKS
     MOVE "acceptance US1-15: When shift is held on top of scaffolding, Then the Player falls through it (59 10.6)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF PL-Y < 10.99
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-UP
     PERFORM CLEAR-SITE
     MOVE "water" TO WS-BKEY
     MOVE "level=0" TO WS-PROPS
     PERFORM FIND
     MOVE WS-S TO WS-S2
     MOVE "potent_sulfur" TO WS-BKEY
     MOVE "potent_sulfur_state=erupting" TO WS-PROPS
     PERFORM FIND
     MOVE 9 TO WS-Y0
     MOVE 9 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE WS-S2 TO WS-S
     MOVE 10 TO WS-Y0
     MOVE 12 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 6.5 TO WS-AT-X
     MOVE 10.3 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE 0.195 TO PL-VY
     MOVE "acceptance US1-15: Given a Player in an erupting geyser column (h 3) with vy 0.195, Then it rises as 59 10.5 lists" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0.195 0.351 0.4758 0.57564" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM CLEAR-SITE
     MOVE "stone" TO WS-BKEY
     PERFORM FIND
     MOVE 10 TO WS-Y0
     MOVE 11 TO WS-Y1
     MOVE 6 TO WS-Z0
     MOVE 6 TO WS-Z1
     PERFORM LAY-COLUMN
     MOVE 5.9 TO WS-AT-X
     MOVE 10 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE 1 TO PL-ON-GROUND
     MOVE "acceptance US1-15: Given a Player whose box reaches into a suffocating block, Then the tick pushes it 0.1 out (59 4.4)" TO WS-NAME
     MOVE 5 TO WS-KIND
     MOVE "-0.1" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM CLEAR-SITE
     MOVE "water" TO WS-BKEY
     MOVE "level=0" TO WS-PROPS
     PERFORM FIND
     MOVE 4 TO WS-X0 WS-Z0
     MOVE 8 TO WS-X1 WS-Z1
     MOVE 10 TO WS-Y0
     MOVE 15 TO WS-Y1
     MOVE WS-S TO WS-BLOCK
     PERFORM FILL
     MOVE 6.5 TO WS-AT-X
     MOVE 12 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE "acceptance US1-15: Given a Player at rest in deep water, When no key is held, Then it sinks as 59 7.4 lists" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 -0.005 -0.009 -0.0122 -0.01476" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM CLEAR-SITE
     MOVE "lava" TO WS-BKEY
     MOVE "level=0" TO WS-PROPS
     PERFORM FIND
     MOVE 4 TO WS-X0 WS-Z0
     MOVE 8 TO WS-X1 WS-Z1
     MOVE 10 TO WS-Y0
     MOVE 15 TO WS-Y1
     MOVE WS-S TO WS-BLOCK
     PERFORM FILL
     MOVE 6.5 TO WS-AT-X
     MOVE 12 TO WS-AT-Y
     MOVE 6.5 TO WS-AT-Z
     PERFORM PLACE
     MOVE "acceptance US1-15: Given a Player at rest in deep lava, When no key is held, Then it sinks as 59 7.5 lists" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 -0.02 -0.03 -0.035" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM CLEAR-SITE
     STOP RUN.

*> The state of block WS-BKEY with the properties WS-PROPS in WS-S.
 FIND.
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-S
     MOVE SPACES TO WS-PROPS.

*> State WS-BLOCK in the cells x WS-X0 to WS-X1, y WS-Y0 to WS-Y1, z WS-Z0 to WS-Z1.
 FILL.
     PERFORM VARYING WS-BX FROM WS-X0 BY 1 UNTIL WS-BX > WS-X1
         PERFORM VARYING WS-BY FROM WS-Y0 BY 1 UNTIL WS-BY > WS-Y1
             PERFORM VARYING WS-BZ FROM WS-Z0 BY 1 UNTIL WS-BZ > WS-Z1
                 CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BLOCK
             END-PERFORM
         END-PERFORM
     END-PERFORM.

*> The site as the test world has it; no key held, no effect, no boots.
 CLEAR-SITE.
     MOVE 4 TO WS-X0 WS-Z0
     MOVE 8 TO WS-X1 WS-Z1
     MOVE 10 TO WS-Y0
     MOVE 25 TO WS-Y1
     MOVE WS-AIR TO WS-BLOCK
     PERFORM FILL
     MOVE 9 TO WS-Y0 WS-Y1
     MOVE WS-FLOOR TO WS-BLOCK
     PERFORM FILL
     MOVE 0 TO EF-COUNT IX-COUNT(4)
*>   Eight ticks without a key: a later press of forward is not the second press of a sprint (59 section 5.2).
     MOVE 8 TO WS-N
     PERFORM RUN-TICKS.

*> State WS-S in the floor cells x 5 to 7, z 4 to 8.
 LAY-FLOOR.
     MOVE 5 TO WS-X0
     MOVE 7 TO WS-X1
     MOVE 4 TO WS-Z0
     MOVE 8 TO WS-Z1
     MOVE 9 TO WS-Y0 WS-Y1
     MOVE WS-S TO WS-BLOCK
     PERFORM FILL.

*> State WS-S in the cells (6, WS-Y0 to WS-Y1, WS-Z0 to WS-Z1).
 LAY-COLUMN.
     MOVE 6 TO WS-X0 WS-X1
     MOVE WS-S TO WS-BLOCK
     PERFORM FILL.

*> The Player at rest at (WS-AT-X, WS-AT-Y, WS-AT-Z), off the ground.
 PLACE.
     MOVE WS-AT-X TO PL-X
     MOVE WS-AT-Y TO PL-Y
     MOVE WS-AT-Z TO PL-Z
     MOVE 0 TO PL-VX PL-VY PL-VZ PL-ON-GROUND PL-STUCK-X PL-STUCK-Y PL-STUCK-Z PL-FALL-DISTANCE PL-SNOW-NOW PL-SNOW-LAST.

 SETTLE.
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS.

 KEY-DOWN.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND.

 KEY-UP.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-BLOCKS.
 COPY CLTEST.
 COPY TESTSTATE.
