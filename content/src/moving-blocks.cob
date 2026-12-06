*> The moving blocks of pistons and shulker boxes (specs/003-vanilla-movement/contracts/moving-blocks.md section 3), on a record of
*> contract/copy/CTMOVING.cpy. The arithmetic is moved from core/src/piston-live-c.cob (PST-MBE-TICK), core/src/piston-push.cob
*> (PST-PUSH-ONE, PST-PUSH-ENTITIES) and core/src/be-31-1.cob (BE-SHULKER-TICK).
*>   MOVING-TICK USING MV-RECORD, ended out, notice out (BINARY-LONG)
*>       A moving piston (30 part 3 section 7.2): the previous progress takes the progress; at 1 the block ends (ended 1, notice 1:
*>       the caller places the moved state and tells the neighbours), else the progress rises by 0.5, at most 1. The caller pushes
*>       the entities (MOVING-PUSH) before a tick that does not end. A lid (31 part 1 section 13.2): closed keeps 0, opened keeps 1,
*>       opening adds 0.1 and closing takes 0.1 in single precision; notice 1 on the tick that leaves 0 or 1 and on the tick that
*>       reaches 1 or 0, which also sets the status and ended 1. The caller pushes the entities after a tick that raised the progress.
*>   MOVING-SHAPE USING MV-RECORD, no-clip direction (BINARY-LONG, -1 none), shape id out
*>       The collision shape of the cell (30 part 3 section 7.5; 51 sections 3.8.8 and 3.8.9), boxes relative to the cell.
*>   MOVING-PUSH USING MV-RECORD, step (BINARY-LONG), box (6 FLOAT-LONG: min x, y, z, max x, y, z), direction out (BINARY-LONG),
*>       distance out (FLOAT-LONG, 0 for no push), slime out (BINARY-LONG)
*>       Step 1: the push of 30 part 3 section 8.1 for a box (direction: the movement direction; slime 1 when the moved state is a
*>       slime block and the box meets the searched area: the caller sets the velocity along the direction's axis to its step), or
*>       of the lid's swept slab (51 section 3.8.8). Step 2, a retracting source piston only, with the box after the push: the
*>       base rule of section 8.4 (direction: the opposite of the movement direction).
*>   MOVING-PISTON-BOXES USING MV-RECORD, mode (1 the measured state of 7.5 step 3, 2 the collision related state of 8.1), boxes out
*>       (count, then boxes in thousandths of a pixel, not shifted): a piston head by the facing (51 rule R-E26) or the moved state's shape.
*>   MOTION-PISTON USING motion state, world access, MV-RECORD
*>       A piston's tick on a player, called before MOVING-TICK (30 part 3 section 8; 59 sections 10.5 and 9.2).
*>   MOTION-PISTON-MOVE USING motion state, world access, no-clip direction, amount, direction
*>       moveEntityByPiston (30 part 3 section 8.3).
*>   MOTION-SHULKER USING motion state, world access, MV-RECORD
*>       An opening lid's push of a player, called after a MOVING-TICK that raised the progress (31 part 1 section 13.5).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVING-TICK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-STEP                FLOAT-SHORT VALUE 0.1.
 01 WS-V                   FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CTMOVING.
 01 L-ENDED                BINARY-LONG.
 01 L-NOTICE               BINARY-LONG.
 PROCEDURE DIVISION USING MV-RECORD L-ENDED L-NOTICE.
     MOVE 0 TO L-ENDED L-NOTICE
     MOVE MV-PROGRESS TO MV-PROGRESS-OLD
     IF MV-KIND = MV-KIND-PISTON
         IF MV-PROGRESS-OLD >= 1
             MOVE 1 TO L-ENDED L-NOTICE
         ELSE
             COMPUTE MV-PROGRESS = MV-PROGRESS + 0.5
             IF MV-PROGRESS >= 1
                 MOVE 1 TO MV-PROGRESS
             END-IF
         END-IF
         GOBACK
     END-IF
     EVALUATE MV-STATUS
         WHEN 0
             MOVE 0 TO MV-PROGRESS
         WHEN 1
             COMPUTE WS-V = MV-PROGRESS + WS-STEP
             MOVE WS-V TO MV-PROGRESS
             IF MV-PROGRESS-OLD = 0
                 MOVE 1 TO L-NOTICE
             END-IF
             IF MV-PROGRESS >= 1
                 MOVE 2 TO MV-STATUS
                 MOVE 1 TO MV-PROGRESS
                 MOVE 1 TO L-NOTICE L-ENDED
             END-IF
         WHEN 2
             MOVE 1 TO MV-PROGRESS
         WHEN OTHER
             COMPUTE WS-V = MV-PROGRESS - WS-STEP
             MOVE WS-V TO MV-PROGRESS
             IF MV-PROGRESS-OLD = 1
                 MOVE 1 TO L-NOTICE
             END-IF
             IF MV-PROGRESS <= 0
                 MOVE 0 TO MV-STATUS
                 MOVE 0 TO MV-PROGRESS
                 MOVE 1 TO L-NOTICE L-ENDED
             END-IF
     END-EVALUATE
     GOBACK.
 END PROGRAM MOVING-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVING-PISTON-BOXES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-KIND                BINARY-LONG.
 01 WS-HEAD                BINARY-LONG.
 01 WS-SHORT               BINARY-LONG.
 01 WS-REST                FLOAT-SHORT.
 01 WS-AXIS                BINARY-LONG.
 01 WS-POSITIVE            BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOVING.
 01 L-MODE                 BINARY-LONG.
 01 L-BOXES.
    05 L-N                 BINARY-LONG.
    05 L-BOX OCCURS 16 TIMES.
       10 L-V              BINARY-LONG OCCURS 6 TIMES.
 PROCEDURE DIVISION USING MV-RECORD L-MODE L-BOXES.
     MOVE 0 TO L-N WS-HEAD WS-SHORT
     IF L-MODE = 1
         IF MV-SOURCE = 1
             MOVE 1 TO WS-HEAD
*>           short = (extending is not equal to (1 - progress < 0.25)), in floats.
             COMPUTE WS-REST = 1 - MV-PROGRESS
             IF (MV-EXTENDING = 1 AND NOT WS-REST < 0.25) OR (MV-EXTENDING = 0 AND WS-REST < 0.25)
                 MOVE 1 TO WS-SHORT
             END-IF
         END-IF
     ELSE
         CALL "PST-BLOCK-KIND" USING MV-STATE WS-KIND
         IF MV-EXTENDING = 0 AND MV-SOURCE = 1 AND (WS-KIND = 3 OR WS-KIND = 4)
             MOVE 1 TO WS-HEAD
             IF MV-PROGRESS > 0.25
                 MOVE 1 TO WS-SHORT
             END-IF
         END-IF
     END-IF
     IF WS-HEAD = 0
         CALL "BSH-COLL-ID" USING MV-STATE WS-SHAPE
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > BSH-N(WS-SHAPE + 1) OR WS-I > 15
             ADD 1 TO L-N
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 6
                 MOVE BSH-V(WS-SHAPE + 1, WS-I, WS-A) TO L-V(L-N, WS-A)
             END-PERFORM
         END-PERFORM
         GOBACK
     END-IF
*>   The head (51 rule R-E26): the platform 4 thick on the facing side, the arm 4 by 4 behind it, 16 long, or 12 when short.
     MOVE 3 TO WS-AXIS
     IF MV-FACING < 2
         MOVE 2 TO WS-AXIS
     END-IF
     IF MV-FACING > 3
         MOVE 1 TO WS-AXIS
     END-IF
     COMPUTE WS-POSITIVE = FUNCTION MOD(MV-FACING, 2)
     MOVE 2 TO L-N
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         MOVE 0 TO L-V(1, WS-A)
         MOVE 16000 TO L-V(1, WS-A + 3)
         MOVE 6000 TO L-V(2, WS-A)
         MOVE 10000 TO L-V(2, WS-A + 3)
     END-PERFORM
     IF WS-POSITIVE = 1
         MOVE 12000 TO L-V(1, WS-AXIS)
         COMPUTE L-V(2, WS-AXIS) = WS-SHORT * 4000 - 4000
         MOVE 12000 TO L-V(2, WS-AXIS + 3)
     ELSE
         MOVE 4000 TO L-V(1, WS-AXIS + 3)
         MOVE 4000 TO L-V(2, WS-AXIS)
         COMPUTE L-V(2, WS-AXIS + 3) = 20000 - WS-SHORT * 4000
     END-IF
     GOBACK.
 END PROGRAM MOVING-PISTON-BOXES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVING-SHAPE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-KIND                BINARY-LONG.
 01 WS-MDIR                BINARY-LONG.
 01 WS-AXIS                BINARY-LONG.
 01 WS-POSITIVE            BINARY-LONG.
 01 WS-EP                  FLOAT-SHORT.
 01 WS-SHIFT               BINARY-LONG.
 01 WS-TENTHS              BINARY-LONG.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-BOXES.
    05 WS-N                BINARY-LONG.
    05 WS-BOX OCCURS 16 TIMES.
       10 WS-V             BINARY-LONG OCCURS 6 TIMES.
 LINKAGE SECTION.
 COPY CTMOVING.
 01 L-NOCLIP               BINARY-LONG.
 01 L-SHAPE                BINARY-LONG.
 PROCEDURE DIVISION USING MV-RECORD L-NOCLIP L-SHAPE.
     MOVE 0 TO L-SHAPE
     IF MV-KIND = MV-KIND-SHULKER
         COMPUTE WS-TENTHS ROUNDED = MV-PROGRESS * 10
         CALL "BSH-SHULKER" USING MV-FACING WS-TENTHS L-SHAPE
         GOBACK
     END-IF
     MOVE 3 TO WS-AXIS
     IF MV-FACING < 2
         MOVE 2 TO WS-AXIS
     END-IF
     IF MV-FACING > 3
         MOVE 1 TO WS-AXIS
     END-IF
     COMPUTE WS-POSITIVE = FUNCTION MOD(MV-FACING, 2)
     MOVE MV-FACING TO WS-MDIR
     IF MV-EXTENDING = 0
         COMPUTE WS-MDIR = MV-FACING + 1 - 2 * WS-POSITIVE
     END-IF
     INITIALIZE BSC-SHAPE
*>   The base (7.5 step 1): the extended base of a retracting source piston, 12 thick, flush with the back (51 rule R-E25).
     CALL "PST-BLOCK-KIND" USING MV-STATE WS-KIND
     IF MV-EXTENDING = 0 AND MV-SOURCE = 1 AND (WS-KIND = 3 OR WS-KIND = 4)
         MOVE 1 TO BSC-N
         MOVE 16000 TO BSC-V(1, 4) BSC-V(1, 5) BSC-V(1, 6)
         IF WS-POSITIVE = 1
             MOVE 12000 TO BSC-V(1, WS-AXIS + 3)
         ELSE
             MOVE 4000 TO BSC-V(1, WS-AXIS)
         END-IF
     END-IF
     IF NOT (MV-PROGRESS < 1 AND L-NOCLIP = WS-MDIR)
         CALL "MOVING-PISTON-BOXES" USING MV-RECORD WS-MODE WS-BOXES
         IF MV-EXTENDING = 1
             COMPUTE WS-EP = MV-PROGRESS - 1
         ELSE
             COMPUTE WS-EP = 1 - MV-PROGRESS
         END-IF
         COMPUTE WS-SHIFT ROUNDED = (2 * WS-POSITIVE - 1) * WS-EP * 16000
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N OR BSC-N >= BSH-MAX-BOXES
             ADD 1 TO BSC-N
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 6
                 MOVE WS-V(WS-I, WS-A) TO BSC-V(BSC-N, WS-A)
             END-PERFORM
             ADD WS-SHIFT TO BSC-V(BSC-N, WS-AXIS) BSC-V(BSC-N, WS-AXIS + 3)
         END-PERFORM
     END-IF
     IF BSC-N > 0
         CALL "BSH-INTERN" USING L-SHAPE
     END-IF
     GOBACK.
 END PROGRAM MOVING-SHAPE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOVING-PUSH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KIND                BINARY-LONG.
 01 WS-FAXIS               BINARY-LONG.
 01 WS-FPOS                BINARY-LONG.
 01 WS-MA                  BINARY-LONG.
 01 WS-W1                  BINARY-LONG.
 01 WS-W0                  BINARY-LONG.
 01 WS-BACK                BINARY-LONG.
 01 WS-DELTA               FLOAT-LONG VALUE 0.5.
 01 WS-EP                  FLOAT-LONG.
 01 WS-P                   FLOAT-LONG.
 01 WS-POLD                FLOAT-LONG.
 01 WS-CELL.
    05 WS-C                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-OFF.
    05 WS-O                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-SEARCH.
    05 WS-S                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-AREA.
    05 WS-AB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-CUT.
    05 WS-INT              FLOAT-LONG OCCURS 6 TIMES.
 01 WS-LO                  FLOAT-LONG.
 01 WS-HI                  FLOAT-LONG.
 01 WS-MV                  FLOAT-LONG.
 01 WS-MAXPUSH             FLOAT-LONG.
 01 WS-D1                  FLOAT-LONG.
 01 WS-D2                  FLOAT-LONG.
 01 WS-DIFF                FLOAT-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-MODE                BINARY-LONG VALUE 2.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-BOXES.
    05 WS-N                BINARY-LONG.
    05 WS-BOX OCCURS 16 TIMES.
       10 WS-V             BINARY-LONG OCCURS 6 TIMES.
 LINKAGE SECTION.
 COPY CTMOVING.
 01 L-STEP                 BINARY-LONG.
 01 L-BOX.
    05 L-E                 FLOAT-LONG OCCURS 6 TIMES.
 01 L-DIR                  BINARY-LONG.
 01 L-DIST                 FLOAT-LONG.
 01 L-SLIME                BINARY-LONG.
 PROCEDURE DIVISION USING MV-RECORD L-STEP L-BOX L-DIR L-DIST L-SLIME.
     MOVE 0 TO L-DIST L-SLIME
     MOVE MV-FACING TO L-DIR
     MOVE 3 TO WS-FAXIS
     IF MV-FACING < 2
         MOVE 2 TO WS-FAXIS
     END-IF
     IF MV-FACING > 3
         MOVE 1 TO WS-FAXIS
     END-IF
     COMPUTE WS-FPOS = FUNCTION MOD(MV-FACING, 2)
     MOVE MV-X TO WS-C(1)
     MOVE MV-Y TO WS-C(2)
     MOVE MV-Z TO WS-C(3)
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         COMPUTE WS-C(WS-A + 3) = WS-C(WS-A) + 1
     END-PERFORM
     IF MV-KIND = MV-KIND-SHULKER
*>       The swept slab (51 section 3.8.8): beyond the cell's face on the lid side, between the stored previous progress and progress.
         MOVE MV-PROGRESS TO WS-P
         MOVE MV-PROGRESS-OLD TO WS-POLD
         IF L-STEP = 1 AND WS-P > WS-POLD
             MOVE WS-CELL TO WS-AREA
             IF WS-FPOS = 1
                 COMPUTE WS-AB(WS-FAXIS) = WS-C(WS-FAXIS + 3) + WS-POLD
                 COMPUTE WS-AB(WS-FAXIS + 3) = WS-C(WS-FAXIS + 3) + WS-P
             ELSE
                 COMPUTE WS-AB(WS-FAXIS) = WS-C(WS-FAXIS) - WS-P
                 COMPUTE WS-AB(WS-FAXIS + 3) = WS-C(WS-FAXIS) - WS-POLD
             END-IF
             MOVE 1 TO WS-HIT
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                 IF WS-AB(WS-A) >= L-E(WS-A + 3) OR WS-AB(WS-A + 3) <= L-E(WS-A)
                     MOVE 0 TO WS-HIT
                 END-IF
             END-PERFORM
             IF WS-HIT = 1
                 COMPUTE L-DIST = WS-P - WS-POLD + 0.01
             END-IF
         END-IF
         GOBACK
     END-IF
     IF MV-EXTENDING = 0
         COMPUTE L-DIR = MV-FACING + 1 - 2 * WS-FPOS
     END-IF
     MOVE 3 TO WS-MA
     IF L-DIR < 2
         MOVE 2 TO WS-MA
     END-IF
     IF L-DIR > 3
         MOVE 1 TO WS-MA
     END-IF
     COMPUTE WS-W1 = FUNCTION MOD(L-DIR, 2)
     COMPUTE WS-W0 = 1 - WS-W1
     IF L-STEP = 2
*>       fixEntityWithinPistonBase (8.4): the unit cell of the piston, the box after the push, and the box cut to the cell.
         IF MV-EXTENDING = 0 AND MV-SOURCE = 1
             COMPUTE WS-BACK = L-DIR + 1 - 2 * WS-W1
             MOVE 1 TO WS-HIT
             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                 COMPUTE WS-INT(WS-A) = FUNCTION MAX(L-E(WS-A), WS-C(WS-A))
                 COMPUTE WS-INT(WS-A + 3) = FUNCTION MIN(L-E(WS-A + 3), WS-C(WS-A + 3))
                 IF WS-C(WS-A) >= L-E(WS-A + 3) OR WS-C(WS-A + 3) <= L-E(WS-A)
                     MOVE 0 TO WS-HIT
                 END-IF
             END-PERFORM
             IF WS-HIT = 1
*>               The back direction has the movement's axis and the other sense.
                 COMPUTE WS-D1 = WS-W0 * (WS-C(WS-MA + 3) - L-E(WS-MA)) + WS-W1 * (L-E(WS-MA + 3) - WS-C(WS-MA)) + 0.01
                 COMPUTE WS-D2 = WS-W0 * (WS-C(WS-MA + 3) - WS-INT(WS-MA)) + WS-W1 * (WS-INT(WS-MA + 3) - WS-C(WS-MA)) + 0.01
                 COMPUTE WS-DIFF = FUNCTION ABS(WS-D1 - WS-D2)
                 IF WS-DIFF < 0.01
                     COMPUTE L-DIST = FUNCTION MIN(WS-D1, WS-DELTA) + 0.01
                 END-IF
             END-IF
             MOVE WS-BACK TO L-DIR
         END-IF
         GOBACK
     END-IF
     CALL "MOVING-PISTON-BOXES" USING MV-RECORD WS-MODE WS-BOXES
     IF WS-N = 0
         GOBACK
     END-IF
     MOVE MV-PROGRESS TO WS-P
     IF MV-EXTENDING = 1
         COMPUTE WS-EP = WS-P - 1
     ELSE
         COMPUTE WS-EP = 1 - WS-P
     END-IF
     MOVE 0 TO WS-O(1) WS-O(2) WS-O(3)
     COMPUTE WS-O(WS-FAXIS) = (2 * WS-FPOS - 1) * WS-EP
*>   The bounds of the shape, moved by the offset and united with the movement area: the box the entity must meet.
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         MOVE 1000000 TO WS-S(WS-A)
         MOVE -1000000 TO WS-S(WS-A + 3)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             COMPUTE WS-LO = WS-C(WS-A) + WS-O(WS-A) + WS-V(WS-I, WS-A) / 16000
             COMPUTE WS-HI = WS-C(WS-A) + WS-O(WS-A) + WS-V(WS-I, WS-A + 3) / 16000
             IF WS-LO < WS-S(WS-A)
                 MOVE WS-LO TO WS-S(WS-A)
             END-IF
             IF WS-HI > WS-S(WS-A + 3)
                 MOVE WS-HI TO WS-S(WS-A + 3)
             END-IF
         END-PERFORM
     END-PERFORM
     COMPUTE WS-S(WS-MA + 3) = WS-S(WS-MA + 3) + WS-W1 * WS-DELTA
     COMPUTE WS-S(WS-MA) = WS-S(WS-MA) - WS-W0 * WS-DELTA
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         IF L-E(WS-A) >= WS-S(WS-A + 3) OR L-E(WS-A + 3) <= WS-S(WS-A)
             GOBACK
         END-IF
     END-PERFORM
     CALL "PST-BLOCK-KIND" USING MV-STATE WS-KIND
     IF WS-KIND = 1
         MOVE 1 TO L-SLIME
     END-IF
     MOVE 0 TO WS-MAXPUSH
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N OR WS-MAXPUSH >= WS-DELTA
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             COMPUTE WS-AB(WS-A) = WS-C(WS-A) + WS-O(WS-A) + WS-V(WS-I, WS-A) / 16000
             COMPUTE WS-AB(WS-A + 3) = WS-C(WS-A) + WS-O(WS-A) + WS-V(WS-I, WS-A + 3) / 16000
         END-PERFORM
*>       The movement area of the box (PistonMath.getMovementArea): the slab beyond the face the movement leaves, one progress step deep.
         COMPUTE WS-LO = WS-W1 * WS-AB(WS-MA + 3) + WS-W0 * (WS-AB(WS-MA) - WS-DELTA)
         COMPUTE WS-HI = WS-W1 * (WS-AB(WS-MA + 3) + WS-DELTA) + WS-W0 * WS-AB(WS-MA)
         MOVE WS-LO TO WS-AB(WS-MA)
         MOVE WS-HI TO WS-AB(WS-MA + 3)
         MOVE 1 TO WS-HIT
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             IF WS-AB(WS-A) >= L-E(WS-A + 3) OR WS-AB(WS-A + 3) <= L-E(WS-A)
                 MOVE 0 TO WS-HIT
             END-IF
         END-PERFORM
         IF WS-HIT = 1
             COMPUTE WS-MV = WS-W1 * (WS-AB(WS-MA + 3) - L-E(WS-MA)) + WS-W0 * (L-E(WS-MA + 3) - WS-AB(WS-MA))
             IF WS-MV > WS-MAXPUSH
                 MOVE WS-MV TO WS-MAXPUSH
             END-IF
         END-IF
     END-PERFORM
     IF WS-MAXPUSH > 0
         COMPUTE L-DIST = FUNCTION MIN(WS-MAXPUSH, WS-DELTA) + 0.01
     END-IF
     GOBACK.
 END PROGRAM MOVING-PUSH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-PISTON-MOVE.
*> USING the motion state, the world access, the no-clip direction, an amount (FLOAT-LONG), a direction (0 down, 1 up, 2 north,
*> 3 south, 4 west, 5 east): moveEntityByPiston (30 part 3 section 8.3): with the no-clip direction in the collision context the
*> player moves by the amount along the direction as a piston's move (MOTION-MOVE), the block effect pass runs at once over the
*> movement and the latest movement record is dropped (59 section 9.2), then the no-clip direction is cleared.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KIND                BINARY-LONG VALUE 2.
 01 WS-VECTOR.
    05 WS-V                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-FROM.
    05 WS-F                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-TO.
    05 WS-T                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-AXIS                BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 01 L-NOCLIP               BINARY-LONG.
 01 L-AMOUNT               FLOAT-LONG.
 01 L-DIR                  BINARY-LONG.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD L-NOCLIP L-AMOUNT L-DIR.
     MOVE 3 TO WS-AXIS
     IF L-DIR < 2
         MOVE 2 TO WS-AXIS
     END-IF
     IF L-DIR > 3
         MOVE 1 TO WS-AXIS
     END-IF
     MOVE 0 TO WS-V(1) WS-V(2) WS-V(3)
     COMPUTE WS-V(WS-AXIS) = L-AMOUNT * (2 * FUNCTION MOD(L-DIR, 2) - 1)
     MOVE MO-X TO WS-F(1)
     MOVE MO-Y TO WS-F(2)
     MOVE MO-Z TO WS-F(3)
     MOVE L-NOCLIP TO MWC-NOCLIP
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     MOVE MO-X TO WS-T(1)
     MOVE MO-Y TO WS-T(2)
     MOVE MO-Z TO WS-T(3)
     CALL "MOTION-BLOCKS-ONCE" USING MO-STATE MW-WORLD WS-FROM WS-TO
     MOVE -1 TO MWC-NOCLIP
     GOBACK.
 END PROGRAM MOTION-PISTON-MOVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-PISTON.
*> USING the motion state, the world access, a moving piston record (before its tick): a piston's tick on a player (30 part 3
*> section 8; 59 section 10.5), not a spectator. The push of section 8.1 (MOVING-PUSH step 1): a moved slime block first sets
*> the velocity on the movement's axis to its step; a push above 0 moves the player along the movement (MOTION-PISTON-MOVE, the
*> no-clip direction the movement's), and for a retracting source piston the base rule of 8.4 follows with the box after the
*> push (MOVING-PUSH step 2). Then the honey rule of 8.2: a honey block that moves horizontally carries a player who is on the
*> ground, whose box meets the unit-wide box from the block's top to 1.500001 above its floor at the current offset, and who
*> is supported by the block's cell or has its x and z inside that box: by the progress step 0.5 along the movement.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-STEP1               BINARY-LONG VALUE 1.
 01 WS-STEP2               BINARY-LONG VALUE 2.
 01 WS-DIR                 BINARY-LONG.
 01 WS-MDIR                BINARY-LONG.
 01 WS-NOCLIP-DIR          BINARY-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-SLIME               BINARY-LONG.
 01 WS-AXIS                BINARY-LONG.
 01 WS-FAXIS               BINARY-LONG.
 01 WS-SIGN                FLOAT-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-MODE                BINARY-LONG VALUE 2.
 01 WS-BOXES.
    05 WS-N                BINARY-LONG.
    05 WS-PBOX OCCURS 16 TIMES.
       10 WS-V             BINARY-LONG OCCURS 6 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-TOP                 FLOAT-LONG.
 01 WS-EP                  FLOAT-LONG.
 01 WS-P                   FLOAT-LONG.
 01 WS-PROBE.
    05 WS-PB               FLOAT-LONG OCCURS 6 TIMES.
 01 WS-STICKS              BINARY-LONG.
 01 WS-DELTA               FLOAT-LONG VALUE 0.5.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 COPY CTMOVING.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD MV-RECORD.
     IF MO-SPECTATOR = 1 OR MV-KIND NOT = MV-KIND-PISTON
         GOBACK
     END-IF
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     COMPUTE WS-B(1) = MO-X - WS-HALF
     MOVE MO-Y TO WS-B(2)
     COMPUTE WS-B(3) = MO-Z - WS-HALF
     COMPUTE WS-B(4) = MO-X + WS-HALF
     COMPUTE WS-B(5) = MO-Y + WS-HEIGHT
     COMPUTE WS-B(6) = MO-Z + WS-HALF
     CALL "MOVING-PUSH" USING MV-RECORD WS-STEP1 WS-BOX WS-MDIR WS-DIST WS-SLIME
     MOVE 3 TO WS-AXIS
     IF WS-MDIR < 2
         MOVE 2 TO WS-AXIS
     END-IF
     IF WS-MDIR > 3
         MOVE 1 TO WS-AXIS
     END-IF
     COMPUTE WS-SIGN = 2 * FUNCTION MOD(WS-MDIR, 2) - 1
     IF WS-SLIME = 1
         EVALUATE WS-AXIS
             WHEN 1
                 MOVE WS-SIGN TO MO-VX
             WHEN 2
                 MOVE WS-SIGN TO MO-VY
             WHEN OTHER
                 MOVE WS-SIGN TO MO-VZ
         END-EVALUATE
     END-IF
     IF WS-DIST > 0
         MOVE WS-MDIR TO WS-NOCLIP-DIR
         CALL "MOTION-PISTON-MOVE" USING MO-STATE MW-WORLD WS-NOCLIP-DIR WS-DIST WS-MDIR
         IF MV-EXTENDING = 0 AND MV-SOURCE = 1
             COMPUTE WS-B(1) = MO-X - WS-HALF
             MOVE MO-Y TO WS-B(2)
             COMPUTE WS-B(3) = MO-Z - WS-HALF
             COMPUTE WS-B(4) = MO-X + WS-HALF
             COMPUTE WS-B(5) = MO-Y + WS-HEIGHT
             COMPUTE WS-B(6) = MO-Z + WS-HALF
             CALL "MOVING-PUSH" USING MV-RECORD WS-STEP2 WS-BOX WS-DIR WS-DIST WS-SLIME
             IF WS-DIST > 0
                 CALL "MOTION-PISTON-MOVE" USING MO-STATE MW-WORLD WS-MDIR WS-DIST WS-DIR
             END-IF
         END-IF
     END-IF
*>   The honey rule (8.2).
     CALL "PST-BLOCK-KIND" USING MV-STATE WS-KIND
     IF WS-KIND = 2 AND WS-MDIR >= 2 AND MO-ON-GROUND = 1
         CALL "MOVING-PISTON-BOXES" USING MV-RECORD WS-MODE WS-BOXES
         MOVE 0 TO WS-TOP
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
             IF WS-V(WS-I, 5) / 16000 > WS-TOP
                 COMPUTE WS-TOP = WS-V(WS-I, 5) / 16000
             END-IF
         END-PERFORM
*>       The movement is horizontal here (WS-MDIR >= 2), so the facing is north, south, west or east: the axis is z or x.
         MOVE 3 TO WS-FAXIS
         IF MV-FACING > 3
             MOVE 1 TO WS-FAXIS
         END-IF
         MOVE MV-PROGRESS TO WS-P
         IF MV-EXTENDING = 1
             COMPUTE WS-EP = WS-P - 1
         ELSE
             COMPUTE WS-EP = 1 - WS-P
         END-IF
         MOVE MV-X TO WS-PB(1)
         COMPUTE WS-PB(2) = MV-Y + WS-TOP
         MOVE MV-Z TO WS-PB(3)
         COMPUTE WS-PB(4) = MV-X + 1
         COMPUTE WS-PB(5) = MV-Y + 1.500001
         COMPUTE WS-PB(6) = MV-Z + 1
         COMPUTE WS-PB(WS-FAXIS) = WS-PB(WS-FAXIS) + (2 * FUNCTION MOD(MV-FACING, 2) - 1) * WS-EP
         COMPUTE WS-PB(WS-FAXIS + 3) = WS-PB(WS-FAXIS + 3) + (2 * FUNCTION MOD(MV-FACING, 2) - 1) * WS-EP
         MOVE 0 TO WS-STICKS
         IF MO-X - WS-HALF < WS-PB(4) AND MO-X + WS-HALF > WS-PB(1) AND MO-Y < WS-PB(5) AND MO-Y + WS-HEIGHT > WS-PB(2)
                 AND MO-Z - WS-HALF < WS-PB(6) AND MO-Z + WS-HALF > WS-PB(3)
             IF MO-SUPPORT = 1 AND MO-SUPPORT-X = MV-X AND MO-SUPPORT-Y = MV-Y AND MO-SUPPORT-Z = MV-Z
                 MOVE 1 TO WS-STICKS
             END-IF
             IF MO-X >= WS-PB(1) AND MO-X <= WS-PB(4) AND MO-Z >= WS-PB(3) AND MO-Z <= WS-PB(6)
                 MOVE 1 TO WS-STICKS
             END-IF
         END-IF
         IF WS-STICKS = 1
             MOVE WS-MDIR TO WS-NOCLIP-DIR
             CALL "MOTION-PISTON-MOVE" USING MO-STATE MW-WORLD WS-NOCLIP-DIR WS-DELTA WS-MDIR
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MOTION-PISTON.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-SHULKER.
*> USING the motion state, the world access, a lid record (after a tick that raised its progress): an opening lid's push of a
*> player (31 part 1 section 13.5; 59 section 10.5), not a spectator: a player whose box is in the swept slab (MOVING-PUSH step
*> 1) is moved along the facing by the slab's size plus 0.01 as a shulker box's move (MOTION-MOVE: a pending stuck multiplier
*> scales it and the velocity is zeroed). The move is recorded and processed by the next tick's block effect pass (59 9.2).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-STEP1               BINARY-LONG VALUE 1.
 01 WS-DIR                 BINARY-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-SLIME               BINARY-LONG.
 01 WS-AXIS                BINARY-LONG.
 01 WS-KIND                BINARY-LONG VALUE 3.
 01 WS-VECTOR.
    05 WS-V                FLOAT-LONG OCCURS 3 TIMES.
 LINKAGE SECTION.
 COPY CTMOTION.
 COPY CTMWORLD.
 COPY CTMOVING.
 PROCEDURE DIVISION USING MO-STATE MW-WORLD MV-RECORD.
     IF MO-SPECTATOR = 1 OR MV-KIND NOT = MV-KIND-SHULKER
         GOBACK
     END-IF
     CALL "MOTION-POSE-BOX" USING MO-POSE WS-HALF WS-HEIGHT
     COMPUTE WS-B(1) = MO-X - WS-HALF
     MOVE MO-Y TO WS-B(2)
     COMPUTE WS-B(3) = MO-Z - WS-HALF
     COMPUTE WS-B(4) = MO-X + WS-HALF
     COMPUTE WS-B(5) = MO-Y + WS-HEIGHT
     COMPUTE WS-B(6) = MO-Z + WS-HALF
     CALL "MOVING-PUSH" USING MV-RECORD WS-STEP1 WS-BOX WS-DIR WS-DIST WS-SLIME
     IF WS-DIST > 0
         MOVE 3 TO WS-AXIS
         IF WS-DIR < 2
             MOVE 2 TO WS-AXIS
         END-IF
         IF WS-DIR > 3
             MOVE 1 TO WS-AXIS
         END-IF
         MOVE 0 TO WS-V(1) WS-V(2) WS-V(3)
         COMPUTE WS-V(WS-AXIS) = WS-DIST * (2 * FUNCTION MOD(WS-DIR, 2) - 1)
         CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-KIND
     END-IF
     GOBACK.
 END PROGRAM MOTION-SHULKER.
