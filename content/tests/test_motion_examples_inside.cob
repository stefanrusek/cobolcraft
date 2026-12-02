*> Implementation test of the inside hooks of the block effect pass (docs/protocol/59 sections 9.4 and 10.2; 39 section 2.2a;
*> 44 part x1 section 2.4 for Weaving; data-model section 2 "Stuck"): cobweb, cobweb with Weaving, berry bush, powder snow at
*> the feet, bubble columns up and down with the inside and surface rules, the precise flag, the cell processed once a pass,
*> the end box tested once more when a record's budget is used up. The Player's column is x 0, z 0 (the Player at 0.5, 0.5).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-INSIDE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-WEB                  BINARY-LONG.
 01 WS-BUSH                 BINARY-LONG.
 01 WS-SNOW                 BINARY-LONG.
 01 WS-UP                   BINARY-LONG.
 01 WS-DOWN                 BINARY-LONG.
 01 WS-PUT                  BINARY-LONG.
 01 WS-Y0                   BINARY-LONG.
 01 WS-Y1                   BINARY-LONG.
 01 WS-ED                   PIC 9.9(7).
 01 WS-TEXT                 PIC X(40).
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE SPACES TO WS-PROPS
     MOVE "cobweb" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-WEB
     MOVE "powder_snow" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SNOW
     MOVE "sweet_berry_bush" TO WS-KEY
     MOVE "age=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-BUSH
     MOVE "bubble_column" TO WS-KEY
     MOVE "drag=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-UP
     MOVE "drag=true" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-DOWN

*>   9.4 worked 1: standing still at y 64.0, a berry bush in cell 64 and a cobweb in cell 65.
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0 WS-Y1
     MOVE WS-BUSH TO WS-PUT
     PERFORM PUT-COLUMN
     MOVE 65 TO WS-Y0 WS-Y1
     MOVE WS-WEB TO WS-PUT
     PERFORM PUT-COLUMN
     MOVE 64 TO MO-Y
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "inside 59 9.4 worked 1: standing in berry (64) and cobweb (65): the cobweb's multiplier" TO TL-CASE
     MOVE "0.2500000 0.0500000 0.2500000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
     MOVE "inside 59 10.2: a stuck block sets the fall distance to 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "inside 59 9.1: the pass consumes the records" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-REC-COUNT TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   9.4 worked 2: the same cells, falling from 64.5 to 64.2.
     MOVE 0 TO MO-STUCK-X MO-STUCK-Y MO-STUCK-Z
     MOVE 64.5 TO MO-TICK-Y
     MOVE 64.2 TO MO-Y
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE "inside 59 9.4 worked 2: falling 64.5 to 64.2 lists cobweb then berry: the berry's multiplier" TO TL-CASE
     MOVE "0.8000000 0.7500000 0.8000000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
*>   Weaving (44 part x1 section 2.4).
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0 WS-Y1
     MOVE WS-WEB TO WS-PUT
     PERFORM PUT-COLUMN
     MOVE 64 TO MO-Y
     MOVE 1 TO MO-WEAVING
     PERFORM PASS-STILL
     MOVE "inside 44x1 2.4: a cobweb with Weaving: (0.5, 0.25, 0.5)" TO TL-CASE
     MOVE "0.5000000 0.2500000 0.5000000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
     MOVE 0 TO MO-WEAVING MO-STUCK-X MO-STUCK-Y MO-STUCK-Z
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: a cobweb without Weaving: (0.25, 0.05, 0.25)" TO TL-CASE
     MOVE "0.2500000 0.0500000 0.2500000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
*>   Never while flying (data-model section 2).
     MOVE 0 TO MO-STUCK-X MO-STUCK-Y MO-STUCK-Z
     MOVE 1 TO MO-FLYING
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: a flying Player in a cobweb gets no multiplier" TO TL-CASE
     MOVE "0.0000000 0.0000000 0.0000000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
     MOVE "inside 59 10.2: a flying Player in a cobweb keeps the fall distance" TO TL-CASE
     MOVE 3 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 1 TO MO-SPECTATOR
     MOVE 0 TO MO-FLYING
     PERFORM PASS-STILL
     MOVE "inside 59 9.1: no pass for a spectator" TO TL-CASE
     MOVE "0.0000000 0.0000000 0.0000000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
*>   Powder snow: the stuck part only with the feet block.
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0
     MOVE 65 TO WS-Y1
     MOVE WS-SNOW TO WS-PUT
     PERFORM PUT-COLUMN
     MOVE 64.5 TO MO-Y
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: powder snow at the feet: (0.8999999761581421, 1.5, 0.8999999761581421)" TO TL-CASE
     MOVE "0.9000000 1.5000000 0.9000000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
     MOVE "inside 59 10.2: powder snow at the feet sets the fall distance to 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     PERFORM NEW-WORLD
     MOVE 65 TO WS-Y0 WS-Y1
     PERFORM PUT-COLUMN
     MOVE 64 TO MO-Y
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: powder snow at the head only: no multiplier" TO TL-CASE
     MOVE "0.0000000 0.0000000 0.0000000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
     MOVE "inside 59 10.2: powder snow at the head only: the fall distance stays" TO TL-CASE
     MOVE 3 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0 WS-Y1
     PERFORM PUT-COLUMN
     MOVE 64 TO MO-Y
     MOVE 1 TO MO-FLYING
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: powder snow at the feet of a flying Player: no multiplier" TO TL-CASE
     MOVE "0.0000000 0.0000000 0.0000000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK

*>   Bubble column up: the Player at 64.5 overlaps cells 64, 65 and 66.
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0
     MOVE 67 TO WS-Y1
     MOVE WS-UP TO WS-PUT
     PERFORM PUT-COLUMN
     MOVE 64.5 TO MO-Y
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column up, three inside cells from vy 0: 0.18" TO TL-CASE
     MOVE 0.18 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "inside 59 10.2: an inside cell resets the fall distance" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 0.69 TO MO-VY
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column up inside is capped at 0.7" TO TL-CASE
     MOVE 0.7 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-VY
     MOVE 1 TO MO-FLYING
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: a flying Player in a column keeps vy" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-FLYING
*>   One cell processed once a pass: two records of the tick over the same cells.
     MOVE 0 TO MO-VY
     MOVE 1 TO MO-REC-COUNT
     INITIALIZE MO-REC(1)
     MOVE 0.5 TO MO-REC-FROM(1, 1) MO-REC-TO(1, 1) MO-REC-FROM(1, 3)
     MOVE 64.5 TO MO-REC-FROM(1, 2) MO-REC-TO(1, 2)
     MOVE 0.55 TO MO-REC-TO(1, 3)
     MOVE 0.6 TO MO-Z
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE "inside 39 2.2a: two records over the same three cells: each cell once, 0.18" TO TL-CASE
     MOVE 0.18 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 0.5 TO MO-Z
*>   The surface cell: column in 64 and 65, air in 66.
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0
     MOVE 65 TO WS-Y1
     PERFORM PUT-COLUMN
     MOVE 65 TO MO-Y
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column up, the surface cell alone from vy 0: 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "inside 59 10.2: the surface cell leaves the fall distance" TO TL-CASE
     MOVE 3 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 1.75 TO MO-VY
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column up at the surface is capped at 1.8" TO TL-CASE
     MOVE 1.8 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-VY
     MOVE 64.5 TO MO-Y
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column up, one inside and the surface cell from vy 0: 0.16" TO TL-CASE
     MOVE 0.16 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   Order (59 10.2 "Order matters"): column in 64, 65, 66, air above; after travel vy is 0.515. Rising from 64.1 to 64.615 and
*>   falling from 64.815 to 64.3 the end box holds the three cells, so each is precise.
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0
     MOVE 66 TO WS-Y1
     PERFORM PUT-COLUMN
     MOVE 64.1 TO MO-TICK-Y
     MOVE 64.615 TO MO-Y
     MOVE 0.515 TO MO-VY
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE "inside 59 10.2 order: rising, inside, inside, surface from 0.515: 0.735" TO TL-CASE
     MOVE 0.735 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 64.815 TO MO-TICK-Y
     MOVE 64.3 TO MO-Y
     MOVE 0.515 TO MO-VY
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE "inside 59 10.2 order: surface, inside, inside from 0.515: 0.7" TO TL-CASE
     MOVE 0.7 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   Bubble column down.
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0
     MOVE 67 TO WS-Y1
     MOVE WS-DOWN TO WS-PUT
     PERFORM PUT-COLUMN
     MOVE 64.5 TO MO-Y
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column down, three inside cells from vy 0: -0.09" TO TL-CASE
     MOVE -0.09 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "inside 59 10.2: an inside cell of a column down resets the fall distance" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE -0.29 TO MO-VY
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column down inside is capped at -0.3" TO TL-CASE
     MOVE -0.3 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM NEW-WORLD
     MOVE 65 TO WS-Y0 WS-Y1
     PERFORM PUT-COLUMN
     MOVE 65 TO MO-Y
     MOVE -0.5 TO MO-VY
     MOVE 3 TO MO-FALL-DISTANCE
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column down, the surface cell from vy -0.5: -0.53" TO TL-CASE
     MOVE -0.53 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "inside 59 10.2: the surface cell of a column down leaves the fall distance" TO TL-CASE
     MOVE 3 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE -0.89 TO MO-VY
     PERFORM PASS-STILL
     MOVE "inside 59 10.2: column down at the surface is capped at -0.9" TO TL-CASE
     MOVE -0.9 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   Precise (9.4): a column cell in 63 only, left by a rise from 63.5.
     PERFORM NEW-WORLD
     MOVE 63 TO WS-Y0 WS-Y1
     MOVE WS-UP TO WS-PUT
     PERFORM PUT-COLUMN
     MOVE 63.5 TO MO-TICK-Y
     MOVE 64.4 TO MO-Y
     MOVE 0 TO MO-VY
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE "inside 59 9.4: a column cell left by a leg of 0.9 is not precise: vy stays 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 63.5 TO MO-TICK-Y
     MOVE 64.5 TO MO-Y
     MOVE 0 TO MO-VY
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE "inside 59 9.4: the same cell left by a leg of 1.0 is precise: the surface rule, 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   The budget of 16 steps used up: the end box is tested once more (39 section 2.2a).
     PERFORM NEW-WORLD
     MOVE 64 TO WS-Y0 WS-Y1
     MOVE WS-WEB TO WS-PUT
     PERFORM PUT-COLUMN
     MOVE 90 TO MO-TICK-Y
     MOVE 64.5 TO MO-Y
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE "inside 39 2.2a: a record of 25.5 blocks down uses its budget up: the cobweb in the end box counts" TO TL-CASE
     MOVE "0.2500000 0.0500000 0.2500000" TO TL-EXPECTED
     PERFORM ASSERT-STUCK
     STOP RUN.

 NEW-WORLD.
     CALL "TEST-MOWORLD-RESET"
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z MO-TICK-X MO-TICK-Z.

 PUT-COLUMN.
     MOVE 0 TO WS-CX WS-CZ
     PERFORM VARYING WS-CY FROM WS-Y0 BY 1 UNTIL WS-CY > WS-Y1
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-PUT
     END-PERFORM.

 PASS-STILL.
     MOVE MO-X TO MO-TICK-X
     MOVE MO-Y TO MO-TICK-Y
     MOVE MO-Z TO MO-TICK-Z
     MOVE 0 TO MO-REC-COUNT
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD.

 ASSERT-STUCK.
     MOVE SPACES TO WS-TEXT
     COMPUTE WS-ED ROUNDED = MO-STUCK-X
     MOVE WS-ED TO WS-TEXT(1:9)
     COMPUTE WS-ED ROUNDED = MO-STUCK-Y
     MOVE WS-ED TO WS-TEXT(11:9)
     COMPUTE WS-ED ROUNDED = MO-STUCK-Z
     MOVE WS-ED TO WS-TEXT(21:9)
     MOVE "T" TO TL-MODE
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-INSIDE.
 COPY TESTSTATE.
 COPY MOWORLD.
