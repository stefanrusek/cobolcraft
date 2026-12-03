*> Implementation test of the changed lines of slice 9 of feature 003 in content/src/moving-blocks.cob (MOTION-PISTON) that the
*> example tests do not run (docs/protocol/30-redstone-3-pistons.md sections 7.1, 8.1 and 8.2;
*> docs/protocol/59-player-movement-simulation.md section 10.5):
*>   a moved slime block whose movement is along z sets the velocity's z to the step of the direction (8.1 step 5.2), and the
*>   push of 8.1 moves the player min(0.5, 0.5) + 0.01 = 0.51 along it;
*>   a honey block that a retracting piston pulls carries a player on it by the progress step 0.5 (8.2); its probe box is
*>   shifted by the offset of a retracting block, step(facing) x (1 - progress) (7.1).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE9-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 COPY CTMOVING.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     CALL "TEST-MOWORLD-RESET"

*>   A slime block a piston facing south moves into the cell (0, 64, 2), before its first tick (progress 0: the block is one
*>   cell behind, z 1 to 2). The player's box z 2.0 to 2.6 meets the movement area z 2 to 2.5: the push is 0.5 + 0.01.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 2.3 TO MO-Z
     MOVE 0.05 TO MO-VX
     MOVE -0.0784 TO MO-VY
     MOVE 0.02 TO MO-VZ
     PERFORM PISTON-RECORD
     MOVE 2 TO MV-Z
     MOVE 3 TO MV-FACING
     MOVE WS-SLIME TO MV-STATE
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 slice9 cover: piston 30-3 8.1: a slime block moving south sets vz to 1.0" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 30-3 8.1: a slime block moving south leaves vx 0.05" TO TL-CASE
     MOVE 0.05 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 30-3 8.1: a slime block moving south leaves vy -0.0784" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 30-3 8.1: a slime block moving south pushes the player 0.51 south (z 2.3 to 2.81)" TO TL-CASE
     MOVE 2.81 TO WS-WANT
     MOVE MO-Z TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 30-3 8.1: the push south leaves x 0.5" TO TL-CASE
     MOVE 0.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   The same toward north: the cell (0, 64, -2), the block at z -1 to 0, the player's box z -1.6 to -1.0 meets the movement
*>   area z -1.5 to -1.0.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE -1.3 TO MO-Z
     MOVE 0.05 TO MO-VX
     MOVE 0.02 TO MO-VZ
     PERFORM PISTON-RECORD
     MOVE -2 TO MV-Z
     MOVE 2 TO MV-FACING
     MOVE WS-SLIME TO MV-STATE
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 slice9 cover: piston 30-3 8.1: a slime block moving north sets vz to -1.0" TO TL-CASE
     MOVE -1 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 30-3 8.1: a slime block moving north leaves vx 0.05" TO TL-CASE
     MOVE 0.05 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 30-3 8.1: a slime block moving north pushes the player 0.51 north (z -1.3 to -1.81)" TO TL-CASE
     MOVE -1.81 TO WS-WANT
     MOVE MO-Z TO WS-GOT
     PERFORM NEAR
*>   A stone moving south pushes the same way and leaves the velocity.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 2.3 TO MO-Z
     MOVE 0.02 TO MO-VZ
     PERFORM PISTON-RECORD
     MOVE 2 TO MV-Z
     MOVE 3 TO MV-FACING
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 slice9 cover: piston 30-3 8.1: a stone moving south leaves vz 0.02" TO TL-CASE
     MOVE 0.02 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 30-3 8.1: a stone moving south pushes the player 0.51 south (z 2.81)" TO TL-CASE
     MOVE 2.81 TO WS-WANT
     MOVE MO-Z TO WS-GOT
     PERFORM NEAR

*>   A honey block (15 pixels high) that a piston facing east pulls west into the cell (1, 64, 0), before its first tick
*>   (progress 0: a retracting block is one cell ahead, x 2 to 3). The probe box of 8.2 is x 2 to 3, y 64.9375 to 65.500001.
*>   The player on the ground on the block, x 2.5: carried 0.5 west.
     PERFORM NEW-PLAYER
     MOVE 2.5 TO MO-X
     MOVE 64.9375 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE -0.0784 TO MO-VY
     PERFORM HONEY-RECORD
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 slice9 cover: piston 30-3 8.2, 7.1: honey pulled west at progress 0: the player on it (x 2.5) is carried to 2.0" TO TL-CASE
     MOVE 2 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 59 10.5: the honey carry west leaves the velocity (vy -0.0784)" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 59 10.5: after the honey carry west onGround is false" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-ON-GROUND TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice9 cover: piston 30-3 8.2: the honey carry west leaves y and z" TO TL-CASE
     MOVE 65.4375 TO WS-WANT
     COMPUTE WS-GOT = MO-Y + MO-Z
     PERFORM NEAR
*>   Over the cell the block moves into (x 1.5), where the block is not yet: outside the probe box, not carried.
     PERFORM NEW-PLAYER
     MOVE 1.5 TO MO-X
     MOVE 64.9375 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     PERFORM HONEY-RECORD
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 slice9 cover: piston 30-3 8.2, 7.1: honey pulled west at progress 0: a player at x 1.5 (probe x 2 to 3) stays" TO TL-CASE
     MOVE 1.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
*>   The second tick (progress 0.5: the block and the probe box at x 1.5 to 2.5): a player at x 2.0 is carried to 1.5, one
*>   at x 2.9 is not.
     PERFORM NEW-PLAYER
     MOVE 2 TO MO-X
     MOVE 64.9375 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     PERFORM HONEY-RECORD
     MOVE 0.5 TO MV-PROGRESS
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 slice9 cover: piston 30-3 8.2, 7.1: honey pulled west at progress 0.5: the player at x 2.0 is carried to 1.5" TO TL-CASE
     MOVE 1.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     PERFORM NEW-PLAYER
     MOVE 2.9 TO MO-X
     MOVE 64.9375 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     PERFORM HONEY-RECORD
     MOVE 0.5 TO MV-PROGRESS
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 slice9 cover: piston 30-3 8.2, 7.1: honey pulled west at progress 0.5: a player at x 2.9 (probe x 1.5 to 2.5) stays" TO TL-CASE
     MOVE 2.9 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
*>   In the air over the pulled block: not carried (the sticky test).
     PERFORM NEW-PLAYER
     MOVE 2.5 TO MO-X
     MOVE 64.9375 TO MO-Y
     MOVE 0.5 TO MO-Z
     PERFORM HONEY-RECORD
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "f3 slice9 cover: piston 30-3 8.2: honey pulled west: a player not on the ground stays (x 2.5)" TO TL-CASE
     MOVE 2.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     STOP RUN.

*> A stone an extending piston moves into the cell (0, 64, 0) (the tests set the cell and the facing), before its first tick.
 PISTON-RECORD.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE 0 TO MV-X
     MOVE 64 TO MV-Y
     MOVE 0 TO MV-Z
     MOVE WS-STONE TO MV-STATE
     MOVE 1 TO MV-EXTENDING
     MOVE 0 TO MV-SOURCE.

*> A honey block a retracting piston facing east pulls west into the cell (1, 64, 0), before its first tick.
 HONEY-RECORD.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE 1 TO MV-X
     MOVE 64 TO MV-Y
     MOVE 0 TO MV-Z
     MOVE WS-HONEY TO MV-STATE
     MOVE 5 TO MV-FACING
     MOVE 0 TO MV-EXTENDING
     MOVE 0 TO MV-SOURCE.

 COPY MOTICK.
 END PROGRAM TEST-F3-SLICE9-COVER.
 COPY TESTSTATE.
 COPY MOWORLD.
