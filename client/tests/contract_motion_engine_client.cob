*> Contract test, consumer side (client), of specs/003-vanilla-movement/contracts/motion-engine.md section 2: the world access the
*> client hands the motion engine (client/src/physics-world.cob). The cell program answers a replica cell with its state and loaded 1
*> and a cell of a chunk the client lacks with loaded 0; the record carries the dimension's minimum y and height, the fast lava flag
*> of the dimension (29a section 8.3) and the collision context of the tick (PL-CTX-Y, PL-CTX-DESC). The cases of the tick order are
*> added at the head of the slice that builds the tick.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOTION-ENGINE-CLIENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 COPY CTMWORLD.
 01 WS-SERVER              BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-Z0                  FLOAT-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-LOADED              BINARY-LONG.
 01 WS-KEY                 BINARY-LONG.
 01 WS-DOWN                BINARY-LONG VALUE CC-EV-KEY-DOWN.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 3 TO WS-X
     MOVE 12 TO WS-Y
     MOVE 4 TO WS-Z
     MOVE 2 TO WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 10.25 TO PL-CTX-Y
     MOVE 1 TO PL-CTX-DESC
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     MOVE "contract motion engine client: the world access carries the dimension's minimum y (0, the test dimension of TEST-PLAY)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MW-MIN-Y TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine client: the world access carries the dimension's height (256)" TO TL-CASE
     MOVE 256 TO TL-EXPECTED-N
     MOVE MW-HEIGHT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine client: the collision context carries the feet height of the tick (PL-CTX-Y 10.25)" TO TL-CASE
     MOVE 1025 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = MWC-FEET-Y * 100
     PERFORM ASSERT-N
     MOVE "contract motion engine client: the collision context carries the descending flag of the tick (PL-CTX-DESC 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MWC-DESCENDING TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine client: outside the_nether the fast lava flag is 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MW-FAST-LAVA TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE -1 TO WS-STATE WS-LOADED
     CALL MW-CELL-PROGRAM USING MW-HANDLE WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE "contract motion engine client: the cell program answers a replica cell with its state (2)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine client: a replica cell is loaded 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-LOADED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 13 TO WS-Y
     MOVE -1 TO WS-STATE WS-LOADED
     CALL MW-CELL-PROGRAM USING MW-HANDLE WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE "contract motion engine client: an empty replica cell answers state 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine client: an empty replica cell is loaded 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-LOADED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1000 TO WS-X
     MOVE -1 TO WS-LOADED
     CALL MW-CELL-PROGRAM USING MW-HANDLE WS-X WS-Y WS-Z WS-STATE WS-LOADED
     MOVE "contract motion engine client: a cell of a chunk the client lacks answers loaded 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-LOADED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "minecraft:the_nether" TO PL-DIM-NAME
     MOVE 0 TO PL-CTX-DESC
     MOVE -64 TO PL-MIN-Y
     MOVE 384 TO PL-HEIGHT
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     MOVE "contract motion engine client: in the_nether the fast lava flag is 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MW-FAST-LAVA TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine client: the minimum y follows the dimension (-64)" TO TL-CASE
     MOVE -64 TO TL-EXPECTED-N
     MOVE MW-MIN-Y TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine client: the height follows the dimension (384)" TO TL-CASE
     MOVE 384 TO TL-EXPECTED-N
     MOVE MW-HEIGHT TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "contract motion engine client: the descending flag follows PL-CTX-DESC (0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MWC-DESCENDING TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   One client tick of a walking Player calls the entries in the order of 59 section 2.2 (clean-up, input, jump, travel with the
*>   move inside), observed on the state: from rest on the ground with forward held the tick moves 0.098 (the acceleration is
*>   added before the move), stores 0.098 x 0.546 = 0.0535080 (the drag after it) and ends with vy -0.0784 (gravity after the move).
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     CALL "TEST-TICKS" USING CLIENT-STATE WS-TWO
     MOVE PL-Z TO WS-Z0
     MOVE CC-KEY-W TO WS-KEY
     CALL "TEST-KEY-TICK" USING CLIENT-STATE WS-KEY WS-DOWN
     MOVE "contract motion engine client: a walking tick in the order of 59 2.2: z moves 0.0980000" TO TL-CASE
     MOVE 980000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = (PL-Z - WS-Z0) * 10000000
     PERFORM ASSERT-N
     MOVE "contract motion engine client: a walking tick: the stored vz is 0.0535080" TO TL-CASE
     MOVE 535080 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VZ * 10000000
     PERFORM ASSERT-N
     MOVE "contract motion engine client: a walking tick: the stored vy is -0.0784000" TO TL-CASE
     MOVE -784000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 10000000
     PERFORM ASSERT-N
     MOVE "contract motion engine client: a walking tick: on ground 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE PL-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM CONTRACT-MOTION-ENGINE-CLIENT.
 COPY CLTEST.
