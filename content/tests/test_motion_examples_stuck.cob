*> Implementation test of the stuck multiplier in the move step (docs/protocol/59 section 8.1 step 3, section 10.5 for the piston
*> and shulker moves, section 10.2 "Worked, stuck blocks"): the multiplier scales the requested movement of the next move, is
*> cleared and zeroes the velocity; a piston move is not scaled. Tick by tick with the block effect pass after travel: walking,
*> falling and a ground jump inside a cobweb, a berry bush and powder snow.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-STUCK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-WEB                  BINARY-LONG.
 01 WS-BUSH                 BINARY-LONG.
 01 WS-SNOW                 BINARY-LONG.
 01 WS-PUT                  BINARY-LONG.
 01 WS-LABEL                PIC X(20).
 01 WS-WALK                 PIC X(40).
 01 WS-DROP                 PIC X(40).
 01 WS-PASS                 BINARY-LONG.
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

*>   8.1 step 3 in free air.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 100 TO MO-Y
     PERFORM SET-STUCK
     MOVE 0 TO WS-V(1) WS-V(2)
     MOVE 0.4 TO WS-V(3)
     MOVE MO-KIND-OWN TO WS-MKIND
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "stuck 59 8.1 step 3: (0.25, 0.05, 0.25) on a requested z of 0.4: moves 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     COMPUTE WS-GOT = MO-Z - 0.5
     PERFORM NEAR
     MOVE "stuck 59 8.1 step 3: the multiplier is cleared" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = MO-STUCK-X + MO-STUCK-Y + MO-STUCK-Z
     PERFORM NEAR
     MOVE "stuck 59 8.1 step 3: the velocity is (0, 0, 0)" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(MO-VX) + FUNCTION ABS(MO-VY) + FUNCTION ABS(MO-VZ)
     PERFORM NEAR
     MOVE 0.5 TO MO-Z
     MOVE 0.1 TO MO-VX
     MOVE -0.2 TO MO-VY
     MOVE 0.3 TO MO-VZ
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "stuck 59 8.1 step 3: without a multiplier the move is the requested 0.4" TO TL-CASE
     MOVE 0.4 TO WS-WANT
     COMPUTE WS-GOT = MO-Z - 0.5
     PERFORM NEAR
     MOVE "stuck 59 8.1 step 3: without a multiplier the velocity stays" TO TL-CASE
     MOVE 0.6 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(MO-VX) + FUNCTION ABS(MO-VY) + FUNCTION ABS(MO-VZ)
     PERFORM NEAR
*>   10.5: a shulker move is scaled, a piston move is not; both consume the multiplier and zero the velocity.
     MOVE 0.5 TO MO-Z
     PERFORM SET-STUCK
     MOVE MO-KIND-SHULKER TO WS-MKIND
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "stuck 59 10.5: a shulker move of 0.4 is scaled: 0.1" TO TL-CASE
     MOVE 0.1 TO WS-WANT
     COMPUTE WS-GOT = MO-Z - 0.5
     PERFORM NEAR
     MOVE "stuck 59 10.5: a shulker move zeroes the velocity" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(MO-VX) + FUNCTION ABS(MO-VY) + FUNCTION ABS(MO-VZ)
     PERFORM NEAR
     MOVE 0.5 TO MO-Z
     PERFORM SET-STUCK
     MOVE MO-KIND-PISTON TO WS-MKIND
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "stuck 59 10.5: a piston move of 0.4 is not scaled: 0.4" TO TL-CASE
     MOVE 0.4 TO WS-WANT
     COMPUTE WS-GOT = MO-Z - 0.5
     PERFORM NEAR
     MOVE "stuck 59 10.5: a piston move consumes the multiplier" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = MO-STUCK-X + MO-STUCK-Y + MO-STUCK-Z
     PERFORM NEAR
     MOVE "stuck 59 10.5: a piston move zeroes the velocity" TO TL-CASE
     MOVE 0 TO WS-WANT
     COMPUTE WS-GOT = FUNCTION ABS(MO-VX) + FUNCTION ABS(MO-VY) + FUNCTION ABS(MO-VZ)
     PERFORM NEAR
     MOVE MO-KIND-OWN TO WS-MKIND

*>   10.2 "Worked, stuck blocks": a stone floor at y 9, the block in the cells above it; a column of the block for the fall.
     MOVE 1 TO WS-BLOCKS
     PERFORM VARYING WS-PASS FROM 1 BY 1 UNTIL WS-PASS > 3
         EVALUATE WS-PASS
             WHEN 1
                 MOVE WS-WEB TO WS-PUT
                 MOVE "cobweb" TO WS-LABEL
                 MOVE "- 0.0245 0.0245 0.0245" TO WS-WALK
                 MOVE "- -0.00392 -0.00392 -0.00392" TO WS-DROP
             WHEN 2
                 MOVE WS-BUSH TO WS-PUT
                 MOVE "berry bush" TO WS-LABEL
                 MOVE "- 0.0784 0.0784 0.0784" TO WS-WALK
                 MOVE "- -0.0588 -0.0588 -0.0588" TO WS-DROP
             WHEN OTHER
                 MOVE WS-SNOW TO WS-PUT
                 MOVE "powder snow" TO WS-LABEL
                 MOVE "- 0.0882 0.0882 0.0882" TO WS-WALK
                 MOVE "- -0.1176 -0.1176 -0.1176" TO WS-DROP
         END-EVALUATE
         CALL "TEST-MOWORLD-RESET"
         MOVE 9 TO WS-CY
         MOVE WS-STONE TO WS-FLOOR
         MOVE -2 TO WS-Z0
         MOVE 12 TO WS-Z1
         PERFORM LAY-Z
         MOVE 10 TO WS-CY
         MOVE WS-PUT TO WS-FLOOR
         PERFORM LAY-Z
         PERFORM NEW-PLAYER
         MOVE 0.5 TO MO-X MO-Z
         MOVE 10 TO MO-Y
         PERFORM SETTLE
         MOVE 0.98 TO WS-F
         MOVE WS-F TO WS-HOLD-FORWARD
         MOVE SPACES TO WS-NAME
         STRING "stuck 59 10.2 worked: walking in " FUNCTION TRIM(WS-LABEL) DELIMITED BY SIZE INTO WS-NAME
         MOVE WS-WALK TO WS-LIST
         MOVE 1 TO WS-KIND1
         PERFORM RUN-LIST
         CALL "TEST-MOWORLD-RESET"
         MOVE 0 TO WS-CX WS-CZ
         PERFORM VARYING WS-CY FROM 20 BY 1 UNTIL WS-CY > 60
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-PUT
         END-PERFORM
         PERFORM NEW-PLAYER
         MOVE 0.5 TO MO-X MO-Z
         MOVE 50 TO MO-Y
         MOVE SPACES TO WS-NAME
         STRING "stuck 59 10.2 worked: falling in " FUNCTION TRIM(WS-LABEL) DELIMITED BY SIZE INTO WS-NAME
         MOVE WS-DROP TO WS-LIST
         MOVE 3 TO WS-KIND1
         PERFORM RUN-LIST
     END-PERFORM
*>   A ground jump inside a cobweb rises 0.42 x 0.05 = 0.021 on that tick.
     CALL "TEST-MOWORLD-RESET"
     MOVE 9 TO WS-CY
     MOVE WS-STONE TO WS-FLOOR
     MOVE -2 TO WS-Z0
     MOVE 2 TO WS-Z1
     PERFORM LAY-Z
     MOVE 10 TO WS-CY
     MOVE WS-WEB TO WS-FLOOR
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 10 TO MO-Y
     PERFORM SETTLE
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "stuck 59 10.2 worked: a ground jump in a cobweb" TO WS-NAME
     MOVE "0.021" TO WS-LIST
     MOVE 3 TO WS-KIND1
     PERFORM RUN-LIST
     STOP RUN.

 SET-STUCK.
     MOVE 0.25 TO MO-STUCK-X MO-STUCK-Z
     MOVE 0.05 TO MO-STUCK-Y
     MOVE 0.1 TO MO-VX
     MOVE -0.2 TO MO-VY
     MOVE 0.3 TO MO-VZ.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-STUCK.
 COPY TESTSTATE.
 COPY MOWORLD.
