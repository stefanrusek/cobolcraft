*> Acceptance test, US1-17 (specs/003-vanilla-movement/spec.md US1 scenario 17; tasks T186): the server keeps a fall distance by
*> docs/protocol/59 section 12 and deals the landing damage of 12.4. One case per row of the table of 12.4 that a block causes and
*> per reset of 12.2 that a block causes. Alice (survival, health 30) falls in the column (20, y, 20) onto the block of the cell
*> (20, 100, 20): packets from 10 above the block's top (reached by an upward packet, which resets the distance) 5, 4.5 and 0.5
*> down, the last with the ground flag, so the distance at the landing is 10.0 and the damage is the health lost. The top of a block
*> is found by probing the server's own support check in steps of 1/16
*> (a block without a collision shape leaves the player on the stone below it, inside its cell). A reset case has stone in the cell (20, 100, 20) and the
*> resetting block in the cell above it; the last packet before the landing ends inside that cell.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-FALL-DAMAGE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY PLMOTION.
 COPY CTBSHAPE.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-CX                  BINARY-LONG VALUE 20.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG VALUE 20.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-TAG                 PIC X(112).
 01 WS-HOLD-KEY            PIC X(112).
 01 WS-HOLD-CX             BINARY-LONG.
 01 WS-STONE-KEY           PIC X(112).
 01 WS-STATE               BINARY-LONG.
 01 WS-MOVE                BINARY-LONG VALUE 30.
 01 WS-FX                  FLOAT-LONG VALUE 20.5.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG VALUE 20.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-FIXED-TOP           FLOAT-LONG VALUE 0.
 01 WS-SUPPORTED           BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-VY                  FLOAT-LONG VALUE 0.
 01 WS-TEXT                PIC X(4096).
 01 WS-ONE                 BINARY-LONG VALUE 1.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW

     CALL "TEST-STANDARD-TABLES"
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "ladder" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE "stone" TO WS-STONE-KEY

     MOVE "stone" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on stone then the damage is floor(7.000001) = 7 (59 12.4)"
         TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     PERFORM LAND-CASE
     MOVE "acceptance US1-17 given that landing then the server fall distance is 0 again (59 12.1 step 3)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-FALL-DISTANCE(WS-ROW) * 1000
     PERFORM ASSERT-N

*>   The straw bed is an ordinary block (59 section 10.1: "the straw bed has neither").
     MOVE "straw_bed" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on the straw bed then the damage is the default 7 "
         & "(59 12.4, 10.1)" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     PERFORM LAND-CASE

     MOVE "red_bed" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on a dyed bed then the distance is halved: damage 2 "
         & "(59 12.4)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     PERFORM LAND-CASE

     MOVE "shelf_mushroom" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on a shelf mushroom then the distance is halved: "
         & "damage 2 (59 12.4)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     PERFORM LAND-CASE

     MOVE "hay_block" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on a hay bale then the damage is floor(7.000001 x "
         & "0.2f) = 1 (59 12.4)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM LAND-CASE

     MOVE "honey_block" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on a honey block then the damage is 1 (59 12.4)"
         TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM LAND-CASE

     MOVE "slime_block" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on a slime block then there is no damage (59 12.4)"
         TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM LAND-CASE
     MOVE 1 TO PL-SNEAKING(WS-ROW)
     MOVE "slime_block" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on a slime block holding shift then there is no "
         & "damage (59 12.4)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM LAND-CASE
     MOVE 0 TO PL-SNEAKING(WS-ROW)

*>   Powder snow carries a player more than 2.5 into a fall as a box 0.9 high (59 section 10.6).
     MOVE "powder_snow" TO WS-KEY
     MOVE 100.9 TO WS-FIXED-TOP
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on powder snow then there is no damage (59 12.4)"
         TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM LAND-CASE
     MOVE 0 TO WS-FIXED-TOP

     MOVE "pointed_dripstone" TO WS-KEY
     MOVE "thickness=tip,vertical_direction=up,waterlogged=false" TO WS-PAIRS
     MOVE "acceptance US1-17 given a 10 block fall when the player lands on an upward dripstone tip then the damage is "
         & "floor(9.500001 x 2) = 19 (59 12.4)" TO TL-CASE
     MOVE 19 TO TL-EXPECTED-N
     PERFORM LAND-CASE

*>   The resets of 59 section 12.2 that a block causes.
     MOVE "water" TO WS-KEY
     MOVE "level=0" TO WS-PAIRS
     MOVE "acceptance US1-17 given a 10 block fall when the player passes through water before the ground then the distance "
         & "was reset: no damage (59 12.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM RESET-CASE

     MOVE "ladder" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the feet cell is a climbable block before the ground then the distance "
         & "was reset: no damage (59 12.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM RESET-CASE

     MOVE "cobweb" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the feet are in a cobweb before the ground then the distance was "
         & "reset: no damage (59 12.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM RESET-CASE

     MOVE "sweet_berry_bush" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the feet are in a berry bush before the ground then the distance was "
         & "reset: no damage (59 12.2)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM RESET-CASE

*>   The honey slide (59 section 10.4): the honey block is the cell (21, 101, 20); the player falls at x 20.75 (the box reaches into
*>   the cell, the centre is 0.75 from the block's centre) with the server velocity -0.2 (old(vy) = -0.124).
     MOVE 20.75 TO WS-FX
     MOVE -0.2 TO WS-VY
     MOVE 21 TO WS-CX
     MOVE "honey_block" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player slides down the side of a honey block before the ground "
         & "then the distance was reset: no damage (59 12.2, 10.4)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM RESET-CASE
*>   Without the slide (the server velocity 0: old(vy) = 0.08) the same fall costs the default 7.
     MOVE 0 TO WS-VY
     MOVE 21 TO WS-CX
     MOVE "honey_block" TO WS-KEY
     MOVE "acceptance US1-17 given a 10 block fall when the player passes a honey block without sliding then the damage is 7 "
         & "(59 10.4)" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     PERFORM RESET-CASE
     STOP RUN.

*> The block WS-KEY (WS-PAIRS) in the cell (20, 100, 20), stone below it, air above it.
 LAND-CASE.
     MOVE WS-KEY TO WS-HOLD-KEY
     MOVE WS-STONE-KEY TO WS-KEY
     MOVE 99 TO WS-CY
     PERFORM PLACE-AT
     MOVE WS-HOLD-KEY TO WS-KEY
     MOVE 100 TO WS-CY
     PERFORM PLACE-AT
     MOVE "air" TO WS-KEY
     MOVE 101 TO WS-CY
     PERFORM PLACE-AT
     PERFORM FIND-TOP
     PERFORM FALL-TO-TOP.

*> Stone in the cell (20, 100, 20), the block WS-KEY in the cell (WS-CX, 101, 20); the fall passes y 101.5 and 101.4.
 RESET-CASE.
     MOVE WS-KEY TO WS-HOLD-KEY
     MOVE WS-CX TO WS-HOLD-CX
     MOVE 20 TO WS-CX
     MOVE WS-STONE-KEY TO WS-KEY
     MOVE 100 TO WS-CY
     PERFORM PLACE-AT
     MOVE "air" TO WS-KEY
     MOVE 101 TO WS-CY
     PERFORM PLACE-AT
     MOVE WS-HOLD-CX TO WS-CX
     MOVE WS-HOLD-KEY TO WS-KEY
     PERFORM PLACE-AT
     MOVE 101 TO WS-TOP
     PERFORM FALL-START
     MOVE 106 TO WS-FY
     PERFORM SEND-MOVE
*>   The inside hooks and the honey slide run in the server's own movement tick (59 sections 12.1 and 13.5): one tick after each
*>   packet that ends inside the cell, with the server velocity WS-VY.
     MOVE 101.5 TO WS-FY
     PERFORM SEND-MOVE
     MOVE WS-VY TO PM-VY(WS-ROW)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE 101.4 TO WS-FY
     PERFORM SEND-MOVE
     MOVE WS-VY TO PM-VY(WS-ROW)
     CALL "TEST-TICKS" USING WS-ONE
     MOVE 101 TO WS-FY
     MOVE 1 TO WS-FLAGS
     PERFORM SEND-MOVE
     PERFORM CHECK-DAMAGE
     MOVE "air" TO WS-KEY
     PERFORM PLACE-AT
     MOVE 20 TO WS-CX.

 FALL-TO-TOP.
     PERFORM FALL-START
     COMPUTE WS-FY = WS-TOP + 5
     PERFORM SEND-MOVE
     COMPUTE WS-FY = WS-TOP + 0.5
     PERFORM SEND-MOVE
     MOVE WS-TOP TO WS-FY
     MOVE 1 TO WS-FLAGS
     PERFORM SEND-MOVE
     PERFORM CHECK-DAMAGE.

 FALL-START.
     MOVE 30 TO PL-HEALTH(WS-ROW)
     MOVE 0 TO PL-HURT-COOLDOWN(WS-ROW)
     MOVE 0 TO WS-FLAGS
     COMPUTE WS-FY = WS-TOP + 9
     PERFORM SEND-MOVE
     COMPUTE WS-FY = WS-TOP + 10
     PERFORM SEND-MOVE.

 CHECK-DAMAGE.
     COMPUTE TL-OBSERVED-N ROUNDED = 30 - PL-HEALTH(WS-ROW)
     PERFORM ASSERT-N
     CALL "TEST-DRAIN-HEALTH" USING WS-ALICE WS-TEXT
     MOVE SPACES TO WS-PAIRS.

 SEND-MOVE.
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS.

 PLACE-AT.
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STATE.

*> The highest y from 101 down in steps of 1/16 at which the server's checks find support and no collision.
 FIND-TOP.
     MOVE 101 TO WS-TOP
     MOVE 0 TO WS-SUPPORTED
     PERFORM UNTIL WS-TOP < 99.99
         CALL "MOVE-SUPPORTED" USING WS-DIM WS-FX WS-TOP WS-FZ WS-SUPPORTED
         CALL "MOVE-COLLIDES" USING WS-DIM WS-FX WS-TOP WS-FZ WS-HIT
         IF WS-SUPPORTED = 1 AND WS-HIT = 0
             EXIT PERFORM
         END-IF
         SUBTRACT 0.0625 FROM WS-TOP
     END-PERFORM
     IF WS-FIXED-TOP > 0
         MOVE WS-FIXED-TOP TO WS-TOP
     END-IF.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-F3US1-FALL-DAMAGE.

 COPY CORETEST.
 COPY TESTSTATE.
