*> Acceptance test of feature 003, user story 1, scenario 10: climbing (docs/protocol/59 section 7.3 with steps 3 and 5 of section
*> 7.2). On the floor of the test world (top y 10) a wall of the floor's block stands in the cells z 9, x 2 to 12, y 10 to 15;
*> against it, in the cells z 8, y 10 to 14: a vine at x 3, a ladder facing north at x 7, scaffolding at x 11.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-CLIMB.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY F3TICKWS.
 COPY CONTENT.
 01 WS-BKEY                PIC X(40).
 01 WS-TAG                 PIC X(112).
 01 WS-PROPS               PIC X(80).
 01 WS-LADDER              BINARY-LONG.
 01 WS-VINE                BINARY-LONG.
 01 WS-SCAFFOLD            BINARY-LONG.
 01 WS-AT-X                FLOAT-LONG.
 01 WS-AT-Y                FLOAT-LONG.
 PROCEDURE DIVISION.
     PERFORM START-PLAY
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     MOVE 1 TO CT-OPEN
     CALL "CONTENT-SET-COUNTS"
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "ladder" TO WS-BKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BKEY
     MOVE "vine" TO WS-BKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BKEY
     MOVE "scaffolding" TO WS-BKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BKEY
     MOVE 0 TO ST-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE "ladder" TO WS-BKEY
     MOVE "facing=north,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-LADDER
     MOVE "vine" TO WS-BKEY
     MOVE "east=false,north=false,south=true,up=false,west=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-VINE
     MOVE "scaffolding" TO WS-BKEY
     MOVE "bottom=false,distance=0,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-BKEY WS-PROPS WS-SCAFFOLD
     MOVE 2 TO WS-BLOCK
     MOVE 9 TO WS-BZ
     PERFORM VARYING WS-BX FROM 2 BY 1 UNTIL WS-BX > 12
         PERFORM VARYING WS-BY FROM 10 BY 1 UNTIL WS-BY > 15
             CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-BLOCK
         END-PERFORM
     END-PERFORM
     MOVE 8 TO WS-BZ
     PERFORM VARYING WS-BY FROM 10 BY 1 UNTIL WS-BY > 14
         MOVE 3 TO WS-BX
         CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-VINE
         MOVE 7 TO WS-BX
         CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-LADDER
         MOVE 11 TO WS-BX
         CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-SCAFFOLD
     END-PERFORM
*>   The ladder: climbing, holding still, descending.
     MOVE 7.5 TO PL-X
     MOVE 8.5 TO PL-Z
     MOVE 2 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-10: Given a Player on the floor at a ladder, When it pushes into the wall, Then it climbs 0.1176 a tick" TO WS-NAME
     MOVE 3 TO WS-KIND
     MOVE "0 0.1176 0.1176 0.1176 0.1176" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 5 TO WS-N
     PERFORM RUN-TICKS
     MOVE CC-KEY-W TO WS-KEY
     PERFORM KEY-UP
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-10: When shift is held on the ladder, Then the Player holds still (moves 0 each tick)" TO WS-NAME
     MOVE "0 0 0" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     MOVE "acceptance US1-10: When no key is held on the ladder, Then it descends, no faster than 0.15 a tick" TO WS-NAME
     MOVE "-0.0784 -0.15 -0.15" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-SPACE TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-10: When jump is held on the ladder, Then it climbs 0.1176 a tick after the tick of the press" TO WS-NAME
     MOVE "- 0.1176 0.1176" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-SPACE TO WS-KEY
     PERFORM KEY-UP
*>   Sideways.
     MOVE 7.3 TO WS-AT-X
     MOVE 12 TO WS-AT-Y
     PERFORM PLACE
     MOVE 0.28 TO PL-VX
     MOVE "acceptance US1-10: Given a sideways velocity 0.28 on the ladder, Then the tick moves 0.15 sideways" TO WS-NAME
     MOVE 5 TO WS-KIND
     MOVE "0.15" TO WS-LIST
     PERFORM RUN-LIST
*>   The vine.
     MOVE 3 TO WS-KIND
     MOVE 3.5 TO WS-AT-X
     MOVE 13 TO WS-AT-Y
     PERFORM PLACE
     MOVE "acceptance US1-10: Given a Player at rest on a vine, When no key is held, Then it descends, no faster than 0.15 a tick" TO WS-NAME
     MOVE "0 -0.0784 -0.15 -0.15" TO WS-LIST
     PERFORM RUN-LIST
     MOVE CC-KEY-LEFT-SHIFT TO WS-KEY
     PERFORM KEY-DOWN
     MOVE "acceptance US1-10: When shift is held on the vine, Then the Player holds still" TO WS-NAME
     MOVE "0 0" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM KEY-UP
*>   Scaffolding does not hold a sneaking Player.
     MOVE 11.5 TO WS-AT-X
     MOVE 13.5 TO WS-AT-Y
     PERFORM PLACE
     MOVE CC-KEY-LEFT-SHIFT TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     MOVE "acceptance US1-10: Given a Player inside scaffolding, When shift is held, Then it descends, no faster than 0.15 a tick" TO WS-NAME
     MOVE "0 -0.0784 -0.15 -0.15" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

*> The Player at rest at (WS-AT-X, WS-AT-Y, 8.5), off the ground.
 PLACE.
     MOVE WS-AT-X TO PL-X
     MOVE WS-AT-Y TO PL-Y
     MOVE 8.5 TO PL-Z
     MOVE 0 TO PL-VX PL-VY PL-VZ PL-ON-GROUND.

 KEY-DOWN.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-DOWN TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 KEY-UP.
     MOVE WS-KEY TO WS-FIRST-KEY
     MOVE WS-UP TO WS-FIRST-KIND
     PERFORM ONE-TICK.

 COPY F3TICK.
 END PROGRAM ACC-F3US1-CLIMB.
 COPY CLTEST.
 COPY TESTSTATE.
