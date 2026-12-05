*> Implementation test of the lines of content/src/moving-blocks.cob and content/src/piston-resolve.cob that the tests moved with them
*> do not run (003 T053), over the test world of content/tests/MOWORLD.cpy with the standard set: the moving piston shape of
*> docs/protocol/51-block-shapes.md section 3.8.9 (the head of rule R-E26, the base of rule R-E25) for a head facing west and for a
*> retracting source piston; the lid's swept slab of 51 section 3.8.8 for a lid facing down; PistonBaseBlock.isPushable of
*> docs/protocol/30-redstone-3-pistons.md section 5.1 for an extended piston.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-MOVED-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CONTENT.
 COPY CTMWORLD.
 COPY CTMOVING.
 COPY CTBSHAPE.
 01 WS-KEY                 PIC X(40).
 01 WS-PROPS               PIC X(80).
 01 WS-STONE               BINARY-LONG.
 01 WS-PISTON-EAST         BINARY-LONG.
 01 WS-PISTON-WEST         BINARY-LONG.
 01 WS-STICKY-OUT          BINARY-LONG.
 01 WS-BOX-DOWN            BINARY-LONG.
 01 WS-X                   BINARY-LONG VALUE 0.
 01 WS-Y                   BINARY-LONG VALUE 64.
 01 WS-Z                   BINARY-LONG VALUE 0.
 01 WS-EAST                BINARY-LONG VALUE 5.
 01 WS-ALLOW               BINARY-LONG VALUE 1.
 01 WS-PISTON-FACING       BINARY-LONG VALUE 5.
 01 WS-RESULT              BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-E                   PIC -(5)9.
 01 WS-F                   PIC -(3)9.999.
 01 WS-ENDED               BINARY-LONG.
 01 WS-NOTICE              BINARY-LONG.
 01 WS-NOCLIP              BINARY-LONG VALUE -1.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-STEP                BINARY-LONG VALUE 1.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-DIR                 BINARY-LONG.
 01 WS-DIST                FLOAT-LONG.
 01 WS-IS-SLIME            BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     CALL "BSH-BUILD"
     MOVE SPACES TO WS-PROPS
     MOVE "stone" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STONE
     MOVE "piston" TO WS-KEY
     MOVE "extended=false,facing=east" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-PISTON-EAST
     MOVE "extended=false,facing=west" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-PISTON-WEST
     MOVE "sticky_piston" TO WS-KEY
     MOVE "extended=true,facing=east" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-STICKY-OUT
     MOVE "shulker_box" TO WS-KEY
     MOVE "facing=down" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-BOX-DOWN
     SET MW-CELL-PROGRAM TO ENTRY "TEST-MOWORLD-CELL"
     SET MW-MOVING-PROGRAM TO NULL
     MOVE 1 TO MW-HANDLE
     MOVE -64 TO MW-MIN-Y
     MOVE 384 TO MW-HEIGHT
     MOVE 0 TO MW-FAST-LAVA

*>   51 section 3.8.9 with rule R-E26: an extending source piston facing west at progress 0.5. No base; the head is short (platform
*>   (0,0,0,4,16,16), arm (4,6,6,16,10,10)); the shift is step(west) x (0.5 - 1) = +8 pixels along x.
     PERFORM NEW-PISTON-RECORD
     MOVE 4 TO MV-FACING
     MOVE 1 TO MV-EXTENDING
     MOVE WS-STONE TO MV-STATE
     MOVE "f3 moved cover: the head of an extending piston facing west at 0.5 is the short head 8 pixels east (51 3.8.9, R-E26)" TO TL-CASE
     MOVE "8,0,0,12,16,16 12,6,6,24,10,10" TO TL-EXPECTED
     PERFORM SHAPE-TEXT

*>   A retracting source piston facing east at progress 0.5: the base is the extended piston body (R-E25 east (0,0,0,12,16,16)); the
*>   head is not short (false is equal to 1 - 0.5 < 0.25: platform (12,0,0,16,16,16), arm (-4,6,6,12,10,10)); the shift is
*>   step(east) x (1 - 0.5) = +8 pixels along x.
     PERFORM NEW-PISTON-RECORD
     MOVE 5 TO MV-FACING
     MOVE WS-PISTON-EAST TO MV-STATE
     MOVE "f3 moved cover: a retracting source piston facing east at 0.5 is its 12 thick base and the long head 8 pixels east (51 3.8.9, R-E25, R-E26)"
         TO TL-CASE
     MOVE "0,0,0,12,16,16 20,0,0,24,16,16 4,6,6,20,10,10" TO TL-EXPECTED
     PERFORM SHAPE-TEXT

*>   The same facing west: base R-E25 west (4,0,0,16,16,16); head platform (0,0,0,4,16,16), arm (4,6,6,20,10,10); the shift is
*>   step(west) x 0.5 = -8 pixels along x.
     PERFORM NEW-PISTON-RECORD
     MOVE 4 TO MV-FACING
     MOVE WS-PISTON-WEST TO MV-STATE
     MOVE "f3 moved cover: a retracting source piston facing west at 0.5 is its 12 thick base and the long head 8 pixels west (51 3.8.9, R-E25, R-E26)"
         TO TL-CASE
     MOVE "4,0,0,16,16,16 -8,0,0,-4,16,16 -4,6,6,12,10,10" TO TL-EXPECTED
     PERFORM SHAPE-TEXT

*>   The lid's swept slab (51 section 3.8.8): a box facing down in cell (0,64,0), stored progress 0 to 0.1: the slab is y 63.9 to 64.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-SHULKER TO MV-KIND
     MOVE 1 TO MV-HANDLE
     MOVE 64 TO MV-Y
     MOVE WS-BOX-DOWN TO MV-STATE
     MOVE 0 TO MV-FACING
     MOVE 1 TO MV-STATUS MV-OPEN-COUNT
     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
     MOVE 0.2 TO WS-B(1) WS-B(3)
     MOVE 0.8 TO WS-B(4) WS-B(6)
     MOVE 62.15 TO WS-B(2)
     MOVE 63.95 TO WS-B(5)
     MOVE "f3 moved cover: a box in the slab under an opening lid facing down is pushed down by 0.11 (51 3.8.8)" TO TL-CASE
     MOVE "dir 0 distance 0.110 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT
     MOVE 62.0 TO WS-B(2)
     MOVE 63.8 TO WS-B(5)
     MOVE "f3 moved cover: a box under the slab of the lid facing down is not pushed" TO TL-CASE
     MOVE "dir 0 distance 0.000 slime 0" TO TL-EXPECTED
     PERFORM PUSH-TEXT

*>   isPushable (30 part 3 section 5.1): a piston is pushable only while it is not extended.
     CALL "TEST-MOWORLD-RESET"
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-STICKY-OUT
     MOVE -1 TO WS-RESULT
     CALL "PST-PUSHABLE" USING MW-WORLD WS-X WS-Y WS-Z WS-EAST WS-ALLOW WS-PISTON-FACING WS-RESULT
     MOVE "f3 moved cover: an extended sticky piston is not pushable (30 part 3 section 5.1)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-RESULT TO TL-OBSERVED-N
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-MOWORLD-SET" USING WS-X WS-Y WS-Z WS-PISTON-EAST
     MOVE -1 TO WS-RESULT
     CALL "PST-PUSHABLE" USING MW-WORLD WS-X WS-Y WS-Z WS-EAST WS-ALLOW WS-PISTON-FACING WS-RESULT
     MOVE "f3 moved cover: a piston that is not extended is pushable (30 part 3 section 5.1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-RESULT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 NEW-PISTON-RECORD.
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE 1 TO MV-HANDLE
     MOVE 64 TO MV-Y
     MOVE 1 TO MV-SOURCE
     MOVE 0.5 TO MV-PROGRESS.

 SHAPE-TEXT.
     CALL "MOVING-SHAPE" USING MV-RECORD WS-NOCLIP WS-SHAPE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > BSH-N(WS-SHAPE + 1)
         IF WS-I > 1
             STRING " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         END-IF
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 6
             COMPUTE WS-E = BSH-V(WS-SHAPE + 1, WS-I, WS-J) / 1000
             IF WS-J > 1
                 STRING "," DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
             END-IF
             STRING FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
         END-PERFORM
     END-PERFORM
     MOVE SPACE TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 PUSH-TEXT.
     CALL "MOVING-PUSH" USING MV-RECORD WS-STEP WS-BOX WS-DIR WS-DIST WS-IS-SLIME
     MOVE SPACES TO TL-OBSERVED
     MOVE WS-DIR TO WS-E
     COMPUTE WS-F ROUNDED = WS-DIST
     STRING "dir " FUNCTION TRIM(WS-E) " distance " FUNCTION TRIM(WS-F) " slime " FUNCTION CHAR(WS-IS-SLIME + 49)
         DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE SPACE TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 END PROGRAM TEST-F3-MOVED-COVER.
 COPY TESTSTATE.
 COPY MOWORLD.
