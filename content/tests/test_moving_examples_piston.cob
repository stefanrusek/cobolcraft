*> Implementation test of a moving piston on the motion engine (specs/003-vanilla-movement tasks T255; docs/protocol/59 sections
*> 9.2 and 10.5 with their worked examples; 30 part 3 sections 7.5, 8.1 to 8.4 and 12.7): MOTION-MOVE with the mover kind piston
*> (the per-tick limit of 0.51 on each axis with its accumulators), MOTION-BLOCKS-ONCE (the block effect pass at once over one
*> movement, the latest record dropped), MOTION-PISTON (push, slime launch, honey carry, the base fix, a retraction) and the
*> collision shape of a moving piston cell from its record with the no-clip direction.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOVING-EXAMPLES-PISTON.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 COPY CTMOVING.
 01 WS-WEB                  BINARY-LONG.
 01 WS-PISTON               BINARY-LONG.
 01 WS-MOVING               BINARY-LONG.
 01 WS-FROM.
    05 WS-FR                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-TO.
    05 WS-T                 FLOAT-LONG OCCURS 3 TIMES.
 01 WS-HALF                 FLOAT-LONG.
 01 WS-HEIGHT               FLOAT-LONG.
 01 WS-BX                   FLOAT-LONG.
 01 WS-BY                   FLOAT-LONG.
 01 WS-BZ                   FLOAT-LONG.
 01 WS-HIT                  BINARY-LONG.
 01 WS-CLEAR                BINARY-LONG VALUE 0.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE SPACES TO WS-PROPS
     MOVE "cobweb" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-WEB
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-PISTON
     MOVE "moving_piston" TO WS-KEY
     MOVE "facing=east,type=normal" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-MOVING

*>   The per-tick limit (30 part 3 section 8.3): at most 0.51 on an axis within a tick, the first non-zero axis of x, y, z only.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 100 TO MO-Y
     MOVE MO-KIND-PISTON TO WS-MKIND
     MOVE 0.51 TO WS-V(1)
     MOVE 0 TO WS-V(2) WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "piston 30-3 8.3: the first piston move of 0.51 east in a tick moves 0.51" TO TL-CASE
     MOVE 1.01 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "piston 30-3 8.3: a second piston move of 0.51 east in the same tick moves nothing" TO TL-CASE
     MOVE 1.01 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE -0.3 TO WS-V(1)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "piston 30-3 8.3: a piston move of 0.3 west after it moves 0.3 (the accumulator falls to 0.21)" TO TL-CASE
     MOVE 0.71 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE 0.51 TO WS-V(1)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "piston 30-3 8.3: 0.51 east again moves the 0.3 the accumulator has left" TO TL-CASE
     MOVE 1.01 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO WS-V(1)
     MOVE 0.3 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "piston 30-3 8.3: the y axis has its own accumulator: 0.3 up moves 0.3" TO TL-CASE
     MOVE 100.3 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE 0.2 TO WS-V(2)
     MOVE 0.4 TO WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "piston 30-3 8.3: a move of (0, 0.2, 0.4) takes its first non-zero axis only: y 0.2" TO TL-CASE
     MOVE 100.5 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "piston 30-3 8.3: that move leaves z as it was" TO TL-CASE
     MOVE 0.5 TO WS-WANT
     MOVE MO-Z TO WS-GOT
     PERFORM NEAR
*>   The next tick: the block effect pass of the player's tick starts a new game tick for the accumulators.
     MOVE MO-X TO MO-TICK-X
     MOVE MO-Y TO MO-TICK-Y
     MOVE MO-Z TO MO-TICK-Z
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD
     MOVE 0.51 TO WS-V(1)
     MOVE 0 TO WS-V(2) WS-V(3)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "piston 30-3 8.3: in the next game tick 0.51 east moves 0.51 again" TO TL-CASE
     MOVE 1.52 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   The block effect pass at once over one movement (59 section 9.2): the inside pass of the given movement, then the latest
*>   stored record is dropped; the earlier records stay for the tick's own pass.
     CALL "TEST-MOWORLD-RESET"
     MOVE 3 TO WS-CX
     MOVE 64 TO WS-CY
     MOVE 0 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WEB
     PERFORM NEW-PLAYER
     MOVE 3.2 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 2 TO MO-REC-COUNT
     MOVE 0 TO MO-REC-FROM(1, 1)
     MOVE 64 TO MO-REC-FROM(1, 2) MO-REC-TO(1, 2) MO-REC-FROM(2, 2) MO-REC-TO(2, 2)
     MOVE 0.5 TO MO-REC-FROM(1, 3) MO-REC-TO(1, 3) MO-REC-FROM(2, 3) MO-REC-TO(2, 3)
     MOVE 1 TO MO-REC-TO(1, 1)
     MOVE 2 TO MO-REC-FROM(2, 1)
     MOVE 3.2 TO MO-REC-TO(2, 1)
     MOVE 2 TO WS-FR(1)
     MOVE 64 TO WS-FR(2) WS-T(2)
     MOVE 0.5 TO WS-FR(3) WS-T(3)
     MOVE 3.2 TO WS-T(1)
     CALL "MOTION-BLOCKS-ONCE" USING MO-STATE MW-WORLD WS-FROM WS-TO
     MOVE "piston 59 9.2: the pass at once over a movement into a cobweb sets the stuck multiplier (x 0.25)" TO TL-CASE
     MOVE 0.25 TO WS-WANT
     MOVE MO-STUCK-X TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 9.2: the latest movement record is dropped (1 of 2 left)" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE MO-REC-COUNT TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 9.2: the earlier record is kept (its end x 1)" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE MO-REC-TO(1, 1) TO WS-GOT
     PERFORM NEAR
*>   The step-on rule runs first when on the ground: slime under the feet, |vy| under 0.1: vx times 0.4 (59 section 10.3).
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SLIME
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 65 TO MO-Y
     MOVE 1 TO MO-ON-GROUND
     MOVE 0.1 TO MO-VX
     MOVE 0.5 TO WS-FR(1) WS-T(1)
     MOVE 65 TO WS-FR(2) WS-T(2)
     CALL "MOTION-BLOCKS-ONCE" USING MO-STATE MW-WORLD WS-FROM WS-TO
     MOVE "piston 59 9.2: the pass at once runs the step-on rule when on the ground (slime: vx 0.1 x 0.4)" TO TL-CASE
     MOVE 0.04 TO WS-WANT
     MOVE MO-VX TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 9.2: with no stored record nothing is dropped (0 left)" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-REC-COUNT TO WS-GOT
     PERFORM NEAR

*>   Worked 59 10.5 "piston push over soul sand": velocity (0, -0.0784, 0.0273809), on ground, the box touching the front face
*>   of a block a piston moves east; the first tick pushes 0.51; the speed factor 0.4 applies; onGround false.
     CALL "TEST-MOWORLD-RESET"
     MOVE 63 TO WS-CY
     PERFORM VARYING WS-CX FROM 0 BY 1 UNTIL WS-CX > 5
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SOUL
     END-PERFORM
     PERFORM NEW-PLAYER
     MOVE 2.3 TO MO-X
     MOVE 63.875 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE -0.0784 TO MO-VY
     MOVE 0.0273809 TO MO-VZ
     PERFORM STONE-RECORD
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston 59 10.5 worked push: the player moves +0.51 on x" TO TL-CASE
     MOVE 2.81 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 10.5 worked push: the speed factor 0.4 of soul sand applies: vz 0.0109524" TO TL-CASE
     MOVE 0.0109524 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 10.5 worked push: vy stays -0.0784" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 10.5 worked push: onGround is false" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-ON-GROUND TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 9.2: the piston move leaves no movement record" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-REC-COUNT TO WS-GOT
     PERFORM NEAR
     MOVE "piston 30-3 8.3: the no-clip direction is cleared after the move" TO TL-CASE
     MOVE -1 TO WS-WANT
     MOVE MWC-NOCLIP TO WS-GOT
     PERFORM NEAR
*>   A spectator is not collected (30 part 3 section 8.1 step 3).
     MOVE 2.3 TO MO-X
     MOVE 1 TO MO-SPECTATOR
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston 30-3 8.1: a spectator is not pushed" TO TL-CASE
     MOVE 2.3 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   Worked "slime piston upward": the player stands on the moving slime, velocity (0, -0.0784, 0.1178591): vy 1.0, up 0.51.
     CALL "TEST-MOWORLD-RESET"
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 65 TO MO-Y
     MOVE 1 TO MO-ON-GROUND
     MOVE -0.0784 TO MO-VY
     MOVE 0.1178591 TO MO-VZ
     PERFORM STONE-RECORD
     MOVE 0 TO MV-X
     MOVE 65 TO MV-Y
     MOVE 1 TO MV-FACING
     MOVE WS-SLIME TO MV-STATE
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston 59 10.5 worked slime: the piston sets vy to 1.0" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 10.5 worked slime: the player moves up 0.51" TO TL-CASE
     MOVE 65.51 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 10.5 worked slime: vz stays 0.1178591" TO TL-CASE
     MOVE 0.1178591 TO WS-WANT
     MOVE MO-VZ TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 10.5 worked slime: onGround is false" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-ON-GROUND TO WS-GOT
     PERFORM NEAR

*>   Worked "honey carry": on the ground on top of a honey block (15 pixels high) that a piston starts moving east: +0.5 on x.
     PERFORM NEW-PLAYER
     MOVE 1.5 TO MO-X
     MOVE 64.9375 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     MOVE -0.0784 TO MO-VY
     PERFORM STONE-RECORD
     MOVE WS-HONEY TO MV-STATE
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston 59 10.5 worked honey: the block entity phase moves the player +0.5 on x (no 0.01 margin)" TO TL-CASE
     MOVE 2 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 10.5 worked honey: the velocity is unchanged (vy -0.0784)" TO TL-CASE
     MOVE -0.0784 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE "piston 59 10.5 worked honey: onGround is false" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-ON-GROUND TO WS-GOT
     PERFORM NEAR
*>   Not on the ground: not carried (the sticky test of 30 part 3 section 8.2).
     MOVE 1.5 TO MO-X
     MOVE 0 TO MO-ON-GROUND
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston 30-3 8.2: a player in the air above the honey block is not carried" TO TL-CASE
     MOVE 1.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
*>   A honey block moving up carries nobody sideways or up without a push (8.2: horizontal movements only); the push of 8.1
*>   moves the player standing on it up by 0.51.
     MOVE 1.5 TO MO-X
     MOVE 1 TO MO-ON-GROUND
     MOVE 1 TO MV-X
     MOVE 65 TO MV-Y
     MOVE 1 TO MV-FACING
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston 30-3 8.1: a honey block moving up pushes the player on it up 0.51 (64.9375 to 65.4475)" TO TL-CASE
     MOVE 65.4475 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "piston 30-3 8.2: a honey block moving up does not move the player sideways" TO TL-CASE
     MOVE 1.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   The base fix (30 part 3 section 8.4): a retracting source piston facing east in cell (0, 64, 0), the head not short at
*>   progress 0, one cell east and moving west. A box x 0.9 to 1.5: the head's platform (movement area x 1.25 to 1.75) pushes it
*>   west min(1.5 - 1.25, 0.5) + 0.01 = 0.26; the box x 0.64 to 1.24 is then 0.36 inside the base cell: back east
*>   min(0.36 + 0.01, 0.5) + 0.01 = 0.38: x 1.2 - 0.26 + 0.38 = 1.32.
     PERFORM NEW-PLAYER
     MOVE 1.2 TO MO-X
     MOVE 64 TO MO-Y
     MOVE 0.5 TO MO-Z
     PERFORM STONE-RECORD
     MOVE 0 TO MV-X MV-EXTENDING
     MOVE 1 TO MV-SOURCE
     MOVE WS-PISTON TO MV-STATE
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston 30-3 8.4: a box pulled into the base cell of a retracting piston is put back: x 1.32" TO TL-CASE
     MOVE 1.32 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   A retraction leaves the player: a stone pulled west from under and from beside the player moves nobody.
     PERFORM NEW-PLAYER
     MOVE 2.5 TO MO-X
     MOVE 65 TO MO-Y
     MOVE 0.5 TO MO-Z
     MOVE 1 TO MO-ON-GROUND
     PERFORM STONE-RECORD
     MOVE 1 TO MV-X
     MOVE 0 TO MV-EXTENDING
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston: a stone pulled west from under the player does not move it (x 2.5)" TO TL-CASE
     MOVE 2.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR
     MOVE 3.5 TO MO-X
     MOVE 64 TO MO-Y
     CALL "MOTION-PISTON" USING MO-STATE MW-WORLD MV-RECORD
     MOVE "piston: a stone pulled west away from the player beside it does not move it (x 3.5)" TO TL-CASE
     MOVE 3.5 TO WS-WANT
     MOVE MO-X TO WS-GOT
     PERFORM NEAR

*>   The collision shape of a moving piston cell comes from its record (30 part 3 section 7.5; 51 section 3.8.9): a stone
*>   extending east at progress 0.5 in cell (2, 64, 0) is the cube x 1.5 to 2.5; with the no-clip direction of its movement it
*>   has no shape; without a record the cell is empty.
     CALL "TEST-MOWORLD-RESET"
     MOVE 2 TO WS-CX
     MOVE 64 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-MOVING
     PERFORM NEW-PLAYER
     PERFORM STONE-RECORD
     MOVE 0.5 TO MV-PROGRESS
     CALL "TEST-MOVING-SET" USING MV-RECORD
     SET MW-MOVING-PROGRAM TO ENTRY "TEST-MOVING-CELL"
     MOVE 0.1 TO WS-HALF
     MOVE 0.5 TO WS-HEIGHT
     MOVE 1.75 TO WS-BX
     MOVE 64 TO WS-BY
     MOVE 0.5 TO WS-BZ
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "piston 30-3 7.5: a box in the cell west of a stone moving east at 0.5 meets it (the shape reaches out of its cell)" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     MOVE 2.75 TO WS-BX
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "piston 30-3 7.5: a box in the east part of the moving cell, which the stone has not reached, meets nothing" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     MOVE 1.75 TO WS-BX
     MOVE 5 TO MWC-NOCLIP
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "piston 30-3 7.5: with the no-clip direction of the movement (east) the moving stone is not met" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     MOVE 4 TO MWC-NOCLIP
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "piston 30-3 7.5: with another no-clip direction (west) the moving stone is met" TO TL-CASE
     MOVE 1 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     MOVE -1 TO MWC-NOCLIP
     INITIALIZE MV-RECORD
     CALL "TEST-MOVING-SET" USING MV-RECORD
     CALL "MOTION-COLLIDES-BOX" USING MW-WORLD WS-BX WS-BY WS-BZ WS-HALF WS-HEIGHT WS-HIT
     MOVE "piston 51 3.8.9: a moving piston cell without a record is empty" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE WS-HIT TO WS-GOT
     PERFORM NEAR
     STOP RUN.

*> A stone a piston moves east into cell (2, 64, 0), before its first tick (progress 0: the stone is still in x 1 to 2).
 STONE-RECORD.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE 2 TO MV-X
     MOVE 64 TO MV-Y
     MOVE 0 TO MV-Z
     MOVE WS-STONE TO MV-STATE
     MOVE 5 TO MV-FACING
     MOVE 1 TO MV-EXTENDING
     MOVE 0 TO MV-SOURCE.

 COPY MOTICK.
 END PROGRAM TEST-MOVING-EXAMPLES-PISTON.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOVING-STORE.
*> USING operation (PIC X: S set, G get), a moving block record: the one record of the test's moving-block program.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOVING REPLACING LEADING ==MV-== BY ==KP-==.
 LINKAGE SECTION.
 01 L-OP                    PIC X.
 COPY CTMOVING.
 PROCEDURE DIVISION USING L-OP MV-RECORD.
     IF L-OP = "S"
         MOVE MV-RECORD TO KP-RECORD
     ELSE
         MOVE KP-RECORD TO MV-RECORD
     END-IF
     GOBACK.
 END PROGRAM TEST-MOVING-STORE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOVING-SET.
*> USING a moving block record: the record the test's moving-block program answers for its cell (kind 0: none).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OP                   PIC X VALUE "S".
 LINKAGE SECTION.
 COPY CTMOVING.
 PROCEDURE DIVISION USING MV-RECORD.
     CALL "TEST-MOVING-STORE" USING WS-OP MV-RECORD
     GOBACK.
 END PROGRAM TEST-MOVING-SET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOVING-CELL.
*> The moving-block program of the test (contracts/moving-blocks.md section 2). USING handle, block x, y, z (BINARY-LONG), record
*> out, found out: the stored record when its kind is not 0 and its cell is the one asked.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-OP                   PIC X VALUE "G".
 COPY CTMOVING REPLACING LEADING ==MV-== BY ==KP-==.
 LINKAGE SECTION.
 01 L-HANDLE                BINARY-LONG.
 01 L-X                     BINARY-LONG.
 01 L-Y                     BINARY-LONG.
 01 L-Z                     BINARY-LONG.
 COPY CTMOVING.
 01 L-FOUND                 BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE L-X L-Y L-Z MV-RECORD L-FOUND.
     MOVE 0 TO L-FOUND
     CALL "TEST-MOVING-STORE" USING WS-OP KP-RECORD
     IF KP-KIND NOT = 0 AND KP-X = L-X AND KP-Y = L-Y AND KP-Z = L-Z
         MOVE KP-RECORD TO MV-RECORD
         MOVE 1 TO L-FOUND
     END-IF
     GOBACK.
 END PROGRAM TEST-MOVING-CELL.
 COPY TESTSTATE.
 COPY MOWORLD.
