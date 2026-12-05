*> Implementation test of MOTION-FALL, the server's fall bookkeeping for one position packet (docs/protocol/59 section 12.1 as it
*> runs on the server: the three steps with the packet's vertical displacement and ground flag, then the reset of an upward
*> packet; 12.2 the water reset), with the landing output group of contracts/motion-engine.md section 3.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-FALLSERVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-DY                   FLOAT-LONG.
 01 WS-GROUND               BINARY-LONG.
 01 WS-DYF                  FLOAT-SHORT.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET

*>   Step 2: a downward packet without the ground flag adds its size as a single-precision value.
     PERFORM FLOOR-WORLD
     MOVE 20 TO MO-Y
     MOVE -0.0784 TO WS-DY
     MOVE 0 TO WS-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.1 step 2: a packet 0.0784 down adds (double)(float)0.0784" TO TL-CASE
     MOVE -0.0784 TO WS-DYF
     COMPUTE WS-WANT = 0 - WS-DYF
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "fallserver 59 12.1: a packet without the ground flag is no landing" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE -0.1552 TO WS-DY
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.1 worked: packets 0.0784 and 0.1552 down: 0.2336" TO TL-CASE
     MOVE 0.2336 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   A level packet and a packet with a zero displacement leave the distance.
     MOVE 0 TO WS-DY
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.1 step 2: a packet with dy 0 leaves the distance" TO TL-CASE
     MOVE 0.2336 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   Step 3: the ground flag of the packet lands: the output group has the distance after step 2 and the legacy cell.
     PERFORM FLOOR-WORLD
     MOVE 10 TO MO-Y
     MOVE 9.5 TO MO-FALL-DISTANCE
     MOVE -0.5 TO WS-DY
     MOVE 1 TO WS-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.1 step 3: distance 9.5, a packet 0.5 down with the ground flag: landed 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "fallserver 59 12.1 step 3: the landing distance is 10.0" TO TL-CASE
     MOVE 10 TO WS-WANT
     MOVE MO-LAND-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "fallserver 59 12.1 step 3: the landing cell's state is the stone 0.2 below the feet" TO TL-CASE
     MOVE WS-STONE TO TL-EXPECTED-N
     MOVE MO-LAND-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "fallserver 59 12.1 step 3: the distance returns to 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   Step 3 with distance 0: the fall-on hook does not run (no landing output).
     MOVE 0 TO WS-DY
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.1 step 3: on the ground with distance 0: landed 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   The ground flag is the packet's: a flag sent in mid air lands there (the landing cell is air, state 0).
     PERFORM FLOOR-WORLD
     MOVE 20 TO MO-Y
     MOVE 4 TO MO-FALL-DISTANCE
     MOVE -1 TO WS-DY
     MOVE 1 TO WS-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.1: a ground flag in mid air lands with 5.0" TO TL-CASE
     MOVE 5 TO WS-WANT
     MOVE MO-LAND-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "fallserver 59 12.1: a ground flag in mid air: the landing cell is air" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-LAND-STATE TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   The upward packet (server only).
     PERFORM FLOOR-WORLD
     MOVE 20 TO MO-Y
     MOVE 7 TO MO-FALL-DISTANCE
     MOVE 0.42 TO WS-DY
     MOVE 0 TO WS-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.1: a packet moving upward resets the distance" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "fallserver 59 12.1: an upward packet is no landing" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   Step 1: not in water, the fluid update runs again: a packet that ends in water resets and does not accumulate.
     PERFORM FLOOR-WORLD
     MOVE 0 TO WS-CX WS-CZ
     MOVE 10 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
     MOVE 10.2 TO MO-Y
     MOVE 20 TO MO-FALL-DISTANCE
     MOVE -0.9 TO WS-DY
     MOVE 0 TO WS-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.2: distance 20, a packet ending in water: 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "fallserver 59 12.1 step 1: the packet ending in water sets in water" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-IN-WATER TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 10 TO MO-Y
     MOVE -0.2 TO WS-DY
     MOVE 1 TO WS-GROUND
     CALL "MOTION-FALL" USING MO-STATE MW-WORLD WS-DY WS-GROUND
     MOVE "fallserver 59 12.1 step 3: a landing in water with distance 0: landed 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-LANDED TO TL-OBSERVED-N
     PERFORM ASSERT-N
     STOP RUN.

 FLOOR-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 9 TO WS-CY
     MOVE WS-STONE TO WS-FLOOR
     MOVE -1 TO WS-Z0
     MOVE 1 TO WS-Z1
     PERFORM LAY-Z
     PERFORM NEW-PLAYER
     MOVE 1 TO MO-FALL-MODE
     MOVE 0.5 TO MO-X MO-Z.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-FALLSERVER.
 COPY TESTSTATE.
 COPY MOWORLD.
