*> Implementation test (feature 003, T011): the shared test helper TEST-PISTON-POWER of core/tests/COREMOVE.cpy. It places a piston of a stated kind and facing with a power source behind it in
*> an opened standard world; the piston's block event (docs/protocol/30-redstone-3-pistons.md section 2: type 0 extend, data the facing) is raised by the next server tick, which a joined Player
*> sees as the Block Event packet (id 7) and as the extended base.
*> Needs the generated packs (CC_GENERATED_DIR): without them the test fails, it does not skip.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-PISTON-HELPER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY CBLOCKS.
 COPY PROTO.
 01 WS-SKIP                BINARY-LONG.
 01 WS-WORLD-FOLDER        PIC X(64) VALUE "build/f3-piston-helper-world".
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-PX                  BINARY-LONG.
 01 WS-PY                  BINARY-LONG.
 01 WS-PZ                  BINARY-LONG.
 01 WS-K                   PIC X(48).
 01 WS-PR                  PIC X(160).
 01 WS-ST                  BINARY-LONG.
 01 WS-GOT                 BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 3.
 01 WS-BUDGET              BINARY-LONG VALUE 512.
 01 WS-RESULT              BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-FACING              BINARY-LONG.
 01 WS-PLACED              BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-EVENT-ID            BINARY-LONG VALUE 7.
 01 WS-FOUND               BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-EX                  BINARY-LONG.
 01 WS-EY                  BINARY-LONG.
 01 WS-EZ                  BINARY-LONG.
 01 WS-P0                  BINARY-LONG.
 01 WS-P1                  BINARY-LONG.
 01 WS-EBLOCK              BINARY-LONG.
 01 WS-CASE                PIC X(240).
 01 WS-OBS                 PIC X(120).
 01 WS-EXP                 PIC X(120).
 01 WS-N1                  PIC -(5)9.
 01 WS-N2                  PIC -(5)9.
 01 WS-N3                  PIC -(5)9.
 01 WS-N4                  PIC -(5)9.
 01 WS-N5                  PIC -(5)9.
 01 WS-N6                  PIC -(5)9.
 COPY WORLDTPL.
 PROCEDURE DIVISION.
     MOVE 1 TO WT-FRESH
     CALL "PT-OPEN-IN" USING WS-SKIP WS-WORLD-FOLDER
     MOVE "N" TO TL-MODE
     MOVE "test f3 piston helper: the generated packs are there and the standard world is open" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-SKIP TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-SKIP = 1
         MOVE 1 TO RETURN-CODE
         STOP RUN
     END-IF
     MOVE DIM-STANDARD-OVERWORLD TO WS-DIM
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE 1 TO PL-MODE(WS-ROW)
     PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 12
         PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 12
             MOVE 100 TO WS-Y
             MOVE "stone" TO WS-K
             PERFORM PUT-DEF
             PERFORM VARYING WS-Y FROM 101 BY 1 UNTIL WS-Y > 106
                 MOVE "air" TO WS-K
                 PERFORM PUT-DEF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE 0.5 TO PL-X(WS-ROW)
     MOVE 110.0 TO PL-Y(WS-ROW)
     MOVE 20.5 TO PL-Z(WS-ROW)
     MOVE 10 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY

*>   A. a normal piston facing east at (4, 102, 3): the base is there unextended, the redstone block is behind it (west)
     MOVE 4 TO WS-PX MOVE 102 TO WS-PY MOVE 3 TO WS-PZ
     MOVE 0 TO WS-KIND MOVE 5 TO WS-FACING
     MOVE "piston" TO WS-K
     MOVE "extended=false,facing=east" TO WS-PR
     PERFORM PLACE-AND-CHECK
     MOVE 3 TO WS-X MOVE 102 TO WS-Y MOVE 3 TO WS-Z
     MOVE "test f3 piston helper: the power source of a piston facing east is the redstone block west of it" TO WS-CASE
     PERFORM CHECK-SOURCE
     MOVE "piston" TO WS-K
     MOVE "extended=true,facing=east" TO WS-PR
     MOVE "test f3 piston helper: the next tick raises the extend event of the piston facing east (Block Event 7, type 0, data 5)" TO WS-CASE
     PERFORM TICK-AND-CHECK

*>   B. a sticky piston facing up at (8, 102, 8): the redstone block is below it
     MOVE 8 TO WS-PX MOVE 102 TO WS-PY MOVE 8 TO WS-PZ
     MOVE 1 TO WS-KIND MOVE 1 TO WS-FACING
     MOVE "sticky_piston" TO WS-K
     MOVE "extended=false,facing=up" TO WS-PR
     PERFORM PLACE-AND-CHECK
     MOVE 8 TO WS-X MOVE 101 TO WS-Y MOVE 8 TO WS-Z
     MOVE "test f3 piston helper: the power source of a piston facing up is the redstone block below it" TO WS-CASE
     PERFORM CHECK-SOURCE
     MOVE "sticky_piston" TO WS-K
     MOVE "extended=true,facing=up" TO WS-PR
     MOVE "test f3 piston helper: the next tick raises the extend event of the sticky piston facing up (Block Event 7, type 0, data 1)" TO WS-CASE
     PERFORM TICK-AND-CHECK

*>   C. a normal piston facing north at (4, 102, 9): the redstone block is south of it
     MOVE 4 TO WS-PX MOVE 102 TO WS-PY MOVE 9 TO WS-PZ
     MOVE 0 TO WS-KIND MOVE 2 TO WS-FACING
     MOVE "piston" TO WS-K
     MOVE "extended=false,facing=north" TO WS-PR
     PERFORM PLACE-AND-CHECK
     MOVE 4 TO WS-X MOVE 102 TO WS-Y MOVE 10 TO WS-Z
     MOVE "test f3 piston helper: the power source of a piston facing north is the redstone block south of it" TO WS-CASE
     PERFORM CHECK-SOURCE
     MOVE "piston" TO WS-K
     MOVE "extended=true,facing=north" TO WS-PR
     MOVE "test f3 piston helper: the next tick raises the extend event of the piston facing north (Block Event 7, type 0, data 2)" TO WS-CASE
     PERFORM TICK-AND-CHECK
     CALL "PB-FREE" USING PB-BUFFER
     STOP RUN.

 PLACE-AND-CHECK.
*>   the helper places the piston of WS-KIND and WS-FACING at (WS-PX, WS-PY, WS-PZ); the base of key WS-K with the pairs WS-PR is there
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-EVENT-ID PB-BUFFER WS-FOUND
     MOVE 0 TO WS-PLACED
     CALL "TEST-PISTON-POWER" USING WS-DIM WS-PX WS-PY WS-PZ WS-KIND WS-FACING WS-PLACED
     CALL "PT-STATE" USING WS-K WS-PR WS-ST
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-PX WS-PY WS-PZ WS-GOT
     MOVE WS-PLACED TO WS-N1
     MOVE WS-GOT TO WS-N2
     MOVE SPACES TO WS-OBS
     STRING "placed " WS-N1 " state " WS-N2 DELIMITED BY SIZE INTO WS-OBS
     MOVE 1 TO WS-N1
     MOVE WS-ST TO WS-N2
     MOVE SPACES TO WS-EXP
     STRING "placed " WS-N1 " state " WS-N2 DELIMITED BY SIZE INTO WS-EXP
     MOVE SPACES TO WS-CASE
     STRING "test f3 piston helper: the helper places " FUNCTION TRIM(WS-K) " [" FUNCTION TRIM(WS-PR) "] and answers 1"
         DELIMITED BY SIZE INTO WS-CASE
     PERFORM ASSERT-T.

 CHECK-SOURCE.
*>   the cell (WS-X, WS-Y, WS-Z) holds a redstone block
     MOVE "redstone_block" TO WS-K
     PERFORM MAKE-DEF
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-GOT
     MOVE "N" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-ST TO TL-EXPECTED-N
     MOVE WS-GOT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 TICK-AND-CHECK.
*>   one server tick: the Player gets the Block Event of the piston (position, type 0, data the facing, the piston's block id) and the base (key WS-K, pairs WS-PR) is extended
     MOVE 1 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS
     CALL "PT-STATE" USING WS-K WS-PR WS-ST
     MOVE -1 TO WS-ID WS-EX WS-EY WS-EZ WS-P0 WS-P1 WS-EBLOCK
     CALL "TEST-DRAIN-PACKET" USING WS-ALICE WS-EVENT-ID PB-BUFFER WS-FOUND
     IF WS-FOUND = 1
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-ID
         CALL "PB-GET-BLOCK-EVENT" USING PB-BUFFER WS-EX WS-EY WS-EZ WS-P0 WS-P1 WS-EBLOCK
     END-IF
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-PX WS-PY WS-PZ WS-GOT
     MOVE WS-EX TO WS-N1 MOVE WS-EY TO WS-N2 MOVE WS-EZ TO WS-N3 MOVE WS-P0 TO WS-N4 MOVE WS-P1 TO WS-N5 MOVE WS-EBLOCK TO WS-N6
     MOVE SPACES TO WS-OBS
     STRING "event at" WS-N1 WS-N2 WS-N3 " type" WS-N4 " data" WS-N5 " block" WS-N6 DELIMITED BY SIZE INTO WS-OBS
     MOVE WS-GOT TO WS-N1
     STRING " base" WS-N1 DELIMITED BY SIZE INTO WS-OBS(72:)
     MOVE WS-PX TO WS-N1 MOVE WS-PY TO WS-N2 MOVE WS-PZ TO WS-N3 MOVE 0 TO WS-N4 MOVE WS-FACING TO WS-N5
     MOVE CB-S-BLOCK(WS-ST + 1) TO WS-N6
     MOVE SPACES TO WS-EXP
     STRING "event at" WS-N1 WS-N2 WS-N3 " type" WS-N4 " data" WS-N5 " block" WS-N6 DELIMITED BY SIZE INTO WS-EXP
     MOVE WS-ST TO WS-N1
     STRING " base" WS-N1 DELIMITED BY SIZE INTO WS-EXP(72:)
     PERFORM ASSERT-T.

 ASSERT-T.
     MOVE "T" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-EXP TO TL-EXPECTED
     MOVE WS-OBS TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 MAKE-DEF.
     MOVE SPACES TO WS-PR
     CALL "PT-STATE" USING WS-K WS-PR WS-ST.

 PUT-DEF.
     PERFORM MAKE-DEF
     CALL "LEVEL-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-ST WS-FLAGS WS-BUDGET WS-RESULT.
 END PROGRAM TEST-F3-PISTON-HELPER.

 COPY NOSPAWN.
 COPY CORETEST.
 COPY PORTALTEST.
 COPY COREMOVE.
