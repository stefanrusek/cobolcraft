*> Implementation test of powder snow (docs/protocol/59 sections 10.6, 7.3, 10.2 and 2.2 step 4): the shape under a fall and with
*> leather boots through MOTION-MOVE, the in-powder-snow flags of this and the last tick, the climb-up with boots.
*> Stone at (0, 9, 0), powder snow at (0, 10, 0): the snow's top is y 11.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-SNOW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-SNOW                 BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE SPACES TO WS-PROPS
     MOVE "powder_snow" TO WS-KEY
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SNOW
*>   10.6 rule 1: a fall distance above 2.5 makes the box 0.9 high.
     PERFORM SNOW-WORLD
     MOVE 11.2 TO MO-Y
     MOVE 3 TO MO-FALL-DISTANCE
     MOVE -0.5 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "snow 59 10.6: fall distance 3, no boots: the landing move stops on the 0.9 high box (y 10.9)" TO TL-CASE
     MOVE 10.9 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "snow 59 10.6: that move lands (on ground)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
*>   The landing resets the fall distance (12.1); on the next tick the shape is empty.
     MOVE 0 TO MO-FALL-DISTANCE
     MOVE -0.0784 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "snow 59 10.6 worked: with the fall distance 0 the next move sinks 0.0784 into the snow" TO TL-CASE
     MOVE 10.8216 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     PERFORM SNOW-WORLD
     MOVE 11.2 TO MO-Y
     MOVE 2.5 TO MO-FALL-DISTANCE
     MOVE -0.5 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "snow 59 10.6: fall distance 2.5 is not above 2.5: the move goes through (y 10.7)" TO TL-CASE
     MOVE 10.7 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
*>   10.6 rule 2: leather boots, the feet above the cell's top, shift not held.
     PERFORM SNOW-WORLD
     MOVE 11 TO MO-Y
     MOVE 1 TO MO-SNOW-BOOTS
     MOVE -0.0784 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "snow 59 10.6: boots, standing on top: the full cube holds the Player (y 11)" TO TL-CASE
     MOVE 11 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE "snow 59 10.6: boots, standing on top: on ground" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-ON-GROUND TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 1 TO MO-SHIFT
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "snow 59 10.6 worked: boots and shift: sinks (y 10.9216)" TO TL-CASE
     MOVE 10.9216 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     MOVE 0 TO MO-SHIFT
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "snow 59 10.6: boots, the feet inside the cell: the shape is empty (y 10.8432)" TO TL-CASE
     MOVE 10.8432 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR
     PERFORM SNOW-WORLD
     MOVE 11 TO MO-Y
     MOVE -0.0784 TO WS-V(2)
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND
     MOVE "snow 59 10.6: no boots, on top: sinks (y 10.9216)" TO TL-CASE
     MOVE 10.9216 TO WS-WANT
     MOVE MO-Y TO WS-GOT
     PERFORM NEAR

*>   The flags (10.2; 2.2 step 4).
     PERFORM SNOW-WORLD
     MOVE 10.5 TO MO-Y
     PERFORM PASS-STILL
     MOVE "snow 59 10.2: a pass touching powder snow sets in-powder-snow-now" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-SNOW-NOW TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "snow 59 2.2 step 4: the last-tick flag is not set by the pass" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-SNOW-LAST TO TL-OBSERVED-N
     PERFORM ASSERT-N
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "snow 59 2.2 step 4: at the next tick's start the last-tick flag takes the value" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-SNOW-LAST TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE "snow 59 2.2 step 4: and the now flag is cleared" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE MO-SNOW-NOW TO TL-OBSERVED-N
     PERFORM ASSERT-N
     MOVE 13 TO MO-Y
     PERFORM PASS-STILL
     CALL "MOTION-FLUIDS" USING MO-STATE MW-WORLD
     MOVE "snow 59 2.2 step 4: a tick outside the snow clears the last-tick flag" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = MO-SNOW-LAST + MO-SNOW-NOW
     PERFORM ASSERT-N
     MOVE 9.3 TO MO-Y
     MOVE 1 TO MO-FLYING
     PERFORM PASS-STILL
     MOVE "snow 59 10.2: the head of a flying Player in powder snow: the now flag is set" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE MO-SNOW-NOW TO TL-OBSERVED-N
     PERFORM ASSERT-N

*>   7.3 worked: leather boots, jump held, inside a column of snow (y 20 to 60), the feet at 40.5.
     PERFORM COLUMN-WORLD
     MOVE 1 TO MO-SNOW-BOOTS
     MOVE "snow 59 7.3 worked: boots, jump held, inside the snow" TO WS-NAME
     MOVE "0 -0.1176 0.1764 0.1764" TO WS-LIST
     MOVE "-0.0784 0.1176 0.1176 0.1176" TO WS-LIST2
     MOVE 3 TO WS-KIND1
     MOVE 5 TO WS-KIND2
     PERFORM RUN-LIST
     PERFORM COLUMN-WORLD
     MOVE "snow 59 7.3: no boots, jump held, inside the snow: no climb-up" TO WS-NAME
     MOVE "0 -0.1176 -0.1176 -0.1176" TO WS-LIST
     MOVE 3 TO WS-KIND1
     PERFORM RUN-LIST
     STOP RUN.

 SNOW-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     MOVE 9 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     MOVE 10 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SNOW
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 0 TO WS-V(1) WS-V(3) WS-BLOCKS WS-FLUIDS.

 COLUMN-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     PERFORM VARYING WS-CY FROM 20 BY 1 UNTIL WS-CY > 60
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SNOW
     END-PERFORM
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 40.5 TO MO-Y
     MOVE 1 TO WS-BLOCKS WS-FLUIDS WS-HOLD-JUMP.

 PASS-STILL.
     MOVE MO-X TO MO-TICK-X
     MOVE MO-Y TO MO-TICK-Y
     MOVE MO-Z TO MO-TICK-Z
     MOVE 0 TO MO-REC-COUNT
     CALL "MOTION-BLOCKS" USING MO-STATE MW-WORLD.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-SNOW.
 COPY TESTSTATE.
 COPY MOWORLD.
