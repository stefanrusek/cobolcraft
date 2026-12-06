*> Contract test, consumer side (core), of specs/003-vanilla-movement/contracts/motion-engine.md section 2: the world access the
*> core hands the motion engine for a dimension row (core/src/player-motion.cob). The cell program answers a world cell of the
*> dimension row with its state and loaded 1 and a cell of a chunk that is not generated with loaded 0 (it generates nothing); the
*> record carries the dimension row as the handle and the dimension's minimum y and height (standin-content: cobolcraft:main, 0 and
*> 256). The no-input tick (contract section 4; 59 section 13.5): PLAYER-OWN-TICK of a player resting on obsidian, with the standard
*> tables, leaves the server velocity (0, -0.0784000015, 0) and the position the client's.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOTION-ENGINE-CORE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CTMWORLD.
 COPY PLMOTION.
 COPY CTBSHAPE.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-PROW                BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-MOVE                BINARY-LONG VALUE 30.
 01 WS-FX                  FLOAT-LONG VALUE 20.5.
 01 WS-FY                  FLOAT-LONG VALUE 101.
 01 WS-FZ                  FLOAT-LONG VALUE 20.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG VALUE 1.
 01 WS-I                   BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-X                   BINARY-LONG VALUE 20.
 01 WS-Y                   BINARY-LONG VALUE 100.
 01 WS-Z                   BINARY-LONG VALUE 20.
 01 WS-SET                 BINARY-LONG VALUE 2.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-SET
     CALL "PLAYER-MOTION-WORLD" USING WS-DIM MW-WORLD
     MOVE "contract motion engine core: the handle is the dimension row (1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MW-HANDLE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine core: the world access carries the dimension's minimum y (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MW-MIN-Y TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine core: the world access carries the dimension's height (256)" TO TL-CASE
     MOVE 256 TO TL-EXPECTED-N
     MOVE MW-HEIGHT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine core: cobolcraft:main has no fast lava (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MW-FAST-LAVA TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE -1 TO WS-STATE WS-LOADED
     CALL MW-CELL-PROGRAM USING MW-HANDLE WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE "contract motion engine core: the cell program answers a world cell with its state (2)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine core: a world cell is loaded 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-LOADED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 16020 TO WS-X
     MOVE -1 TO WS-STATE WS-LOADED
     CALL MW-CELL-PROGRAM USING MW-HANDLE WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE "contract motion engine core: a cell of a chunk that is not generated answers loaded 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-LOADED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine core: a cell of a chunk that is not generated answers state 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1001 TO WS-CX
     MOVE 1 TO WS-CZ
     CALL "WORLD-FIND" USING WS-DIM WS-CX WS-CZ WS-ROW
     MOVE "contract motion engine core: the cell program generated nothing (the chunk has no cache row)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-ROW TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-PROW
     CALL "TEST-STANDARD-TABLES"
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE 20 TO WS-X
     MOVE "obsidian" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
     MOVE "air" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     PERFORM VARYING WS-Y FROM 101 BY 1 UNTIL WS-Y > 103
         CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-STATE
     END-PERFORM
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         CALL "PLAYER-OWN-TICK" USING WS-PROW
     END-PERFORM
     MOVE "contract motion engine core: a no-input tick of a resting player leaves the server velocity x 0 (59 13.5)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VX(WS-PROW) * 10000000000
     PERFORM ASSERT-N
     MOVE "contract motion engine core: a no-input tick of a resting player leaves the server velocity y -0.0784000015 (59 13.5)" TO TL-CASE
     MOVE -784000015 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VY(WS-PROW) * 10000000000
     PERFORM ASSERT-N
     MOVE "contract motion engine core: a no-input tick of a resting player leaves the server velocity z 0 (59 13.5)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-VZ(WS-PROW) * 10000000000
     PERFORM ASSERT-N
     MOVE "contract motion engine core: after the no-input tick the position is the client's (y 101; contract section 4)" TO TL-CASE
     MOVE 101000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PM-Y(WS-PROW) * 1000
     PERFORM ASSERT-N
     STOP RUN.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM CONTRACT-MOTION-ENGINE-CORE.
 COPY CORETEST.
