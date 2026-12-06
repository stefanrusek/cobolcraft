*> Paragraphs of the tick-by-tick tests of the motion engine (test infrastructure; data in MOTICKWS.cpy). COPY it as the last
*> paragraphs of the test program.
*>   OPEN-SET     the standard set's tables and the states the tests use.
*>   NEW-PLAYER   a cleared motion state: walking speed 0.1 (as a float), no effects, the world access of the test world.
*>   LAY-Z        the state WS-FLOOR in the cells (0, WS-CY, WS-Z0 .. WS-Z1).
*>   SETTLE       two ticks without input: the first leaves the gravity in the velocity, the second lands (on ground, supporting block).
*>   DO-TICK      one tick in the order of 59 section 2.2 steps 20 to 27 (with WS-FLUIDS 1 the fluid update of steps 5 and 7, MOTION-FLUIDS,
*>                and the sink of step 19, MOTION-SINK, first): flying, MOTION-FLY-INPUT with the jump key WS-HOLD-JUMP
*>                and the shift the test set in MO-SHIFT; MOTION-CLEANUP, the input (WS-HOLD-FORWARD the forward impulse),
*>                MOTION-JUMP, MOTION-TRAVEL; with WS-BLOCKS 1 the position at the start of the tick is kept in MO-TICK-X, -Y, -Z
*>                and the block effect pass (MOTION-BLOCKS, step 28) follows travel; WS-TOTAL sums the z displacement.
*>   RUN-LIST     one tick per value of WS-LIST (a "-" runs the tick without a check): the value of kind WS-KIND1 is compared
*>                (1 z displacement, 2 stored vz, 3 y displacement, 4 height over WS-BASE-Y, 5 stored vy, 7 fall distance, else z); WS-LIST2 with
*>                WS-KIND2 likewise when it is not spaces. The case is WS-NAME, the kind and the tick.
*>   NEAR         WS-GOT against WS-WANT to 7 decimals (one unit of the seventh allowed).
*>   NEAR-TOTAL   the same for a total of displacements the document prints rounded (five units of the seventh allowed; the bound of
*>                SC-001 is 0.001 blocks).
 OPEN-SET.
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
*>   The tag-defined rows the tests assert: the test makes sure of the member (TEST-TAG-NEED) before the tables are built.
     MOVE "minecraft:fences" TO WS-TAG
     MOVE "oak_fence" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:causes_suffocation" TO WS-TAG
     MOVE "stone" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "ladder" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "vine" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "scaffolding" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     MOVE "minecraft:fall_damage_resetting" TO WS-TAG
     MOVE "cobweb" TO WS-KEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-KEY
     CALL "BSH-BUILD"
     MOVE SPACES TO WS-PROPS
     MOVE "stone" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STONE
     MOVE "ice" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-ICE
     MOVE "honey_block" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-HONEY
     MOVE "soul_sand" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SOUL
     MOVE "slime_block" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SLIME
     MOVE "oak_fence" TO WS-KEY
     MOVE "east=false,north=false,south=false,waterlogged=false,west=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-FENCE
     MOVE "water" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-WATER
     SET MW-CELL-PROGRAM TO ENTRY "TEST-MOWORLD-CELL"
     SET MW-MOVING-PROGRAM TO NULL
     MOVE 0 TO MW-HANDLE MW-FAST-LAVA
     MOVE -64 TO MW-MIN-Y
     MOVE 384 TO MW-HEIGHT.

 NEW-PLAYER.
     INITIALIZE MO-STATE
     MOVE -1 TO MO-JUMP-BOOST MO-LEVITATION
     MOVE 0.1 TO WS-F
     MOVE WS-F TO MO-ATTR-SPEED
     MOVE 0.3 TO MO-ATTR-SNEAK
     MOVE 0 TO MWC-FEET-Y MWC-FALL-DISTANCE MWC-DESCENDING MWC-SNOW-WALKER
     MOVE -1 TO MWC-NOCLIP
     MOVE 0 TO WS-HOLD-FORWARD WS-HOLD-JUMP WS-TOTAL.

 LAY-Z.
     MOVE 0 TO WS-CX
     PERFORM VARYING WS-CZ FROM WS-Z0 BY 1 UNTIL WS-CZ > WS-Z1
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-FLOOR
     END-PERFORM.

 SETTLE.
     PERFORM DO-TICK
     PERFORM DO-TICK
     MOVE 0 TO WS-TOTAL.

 DO-TICK.
     MOVE MO-X TO WS-PREV-X
     MOVE MO-Y TO WS-PREV-Y
     MOVE MO-Z TO WS-PREV-Z
     IF WS-BLOCKS = 1
         MOVE MO-X TO MO-TICK-X
         MOVE MO-Y TO MO-TICK-Y
         MOVE MO-Z TO MO-TICK-Z
     END-IF
     IF WS-FLUIDS = 1
         CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     END-IF
     IF WS-FLUIDS = 1
         CALL "MOTION-SINK" USING MO-STATE
     END-IF
     MOVE WS-HOLD-JUMP TO MO-JUMPING
     IF MO-FLYING = 1
         CALL "MOTION-FLY-INPUT" USING MO-STATE
     END-IF
     CALL "MOTION-CLEANUP" USING MO-STATE MW-WORLD
     MOVE WS-HOLD-FORWARD TO MO-FORWARD
     CALL "MOTION-JUMP" USING MO-STATE MW-WORLD
     CALL "MOTION-TRAVEL" USING MO-STATE MW-WORLD
     IF WS-BLOCKS = 1
         CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     END-IF
     COMPUTE WS-TOTAL = WS-TOTAL + MO-Z - WS-PREV-Z.

 RUN-TICKS.
     PERFORM WS-N TIMES
         PERFORM DO-TICK
     END-PERFORM.

 RUN-LIST.
     MOVE 1 TO WS-PTR WS-PTR2
     MOVE 0 TO WS-TICK
     PERFORM UNTIL WS-PTR > FUNCTION LENGTH(FUNCTION TRIM(WS-LIST))
         MOVE SPACES TO WS-TOKEN WS-TOKEN2
         UNSTRING WS-LIST DELIMITED BY ALL SPACE INTO WS-TOKEN WITH POINTER WS-PTR
         IF WS-LIST2 NOT = SPACES
             UNSTRING WS-LIST2 DELIMITED BY ALL SPACE INTO WS-TOKEN2 WITH POINTER WS-PTR2
         END-IF
         PERFORM DO-TICK
         ADD 1 TO WS-TICK
         MOVE WS-TICK TO WS-TICK-ED
         IF WS-TOKEN NOT = "-"
             MOVE WS-KIND1 TO WS-KIND
             COMPUTE WS-WANT = FUNCTION NUMVAL(WS-TOKEN)
             PERFORM CHECK-KIND
         END-IF
         IF WS-TOKEN2 NOT = "-" AND WS-TOKEN2 NOT = SPACES
             MOVE WS-KIND2 TO WS-KIND
             COMPUTE WS-WANT = FUNCTION NUMVAL(WS-TOKEN2)
             PERFORM CHECK-KIND
         END-IF
     END-PERFORM
     MOVE SPACES TO WS-LIST2.

 CHECK-KIND.
     MOVE SPACES TO TL-CASE
     EVALUATE WS-KIND
         WHEN 1
             COMPUTE WS-GOT = MO-Z - WS-PREV-Z
             STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": z displacement" DELIMITED BY SIZE INTO TL-CASE
         WHEN 2
             MOVE MO-VZ TO WS-GOT
             STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": stored vz" DELIMITED BY SIZE INTO TL-CASE
         WHEN 3
             COMPUTE WS-GOT = MO-Y - WS-PREV-Y
             STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": y displacement" DELIMITED BY SIZE INTO TL-CASE
         WHEN 4
             COMPUTE WS-GOT = MO-Y - WS-BASE-Y
             STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": height" DELIMITED BY SIZE INTO TL-CASE
         WHEN 5
             MOVE MO-VY TO WS-GOT
             STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": stored vy" DELIMITED BY SIZE INTO TL-CASE
         WHEN 7
             MOVE MO-FALL-DISTANCE TO WS-GOT
             STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": fall distance" DELIMITED BY SIZE INTO TL-CASE
         WHEN OTHER
             MOVE MO-Z TO WS-GOT
             STRING FUNCTION TRIM(WS-NAME) ": tick" WS-TICK-ED ": z" DELIMITED BY SIZE INTO TL-CASE
     END-EVALUATE
     PERFORM NEAR.

 NEAR.
     COMPUTE TL-EXPECTED-N ROUNDED = WS-WANT * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GOT * 10000000
     IF FUNCTION ABS(TL-EXPECTED-N - TL-OBSERVED-N) <= 1
         MOVE TL-EXPECTED-N TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N.

 NEAR-TOTAL.
     COMPUTE TL-EXPECTED-N ROUNDED = WS-WANT * 10000000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-GOT * 10000000
     IF FUNCTION ABS(TL-EXPECTED-N - TL-OBSERVED-N) <= 5
         MOVE TL-EXPECTED-N TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
