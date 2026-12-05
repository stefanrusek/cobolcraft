*> Implementation test of the changed lines of slice 5 of feature 003 that the example tests do not run.
*>   content/src/motion-blocks.cob, MOTION-GEYSER (docs/protocol/31-block-entities-8 sections 9.4 and 9.6;
*>   docs/protocol/59-player-movement-simulation.md section 10.5): a column height h of 0 (the cell above the potent_sulfur
*>   block P is passable and not a water source: n is 0 and the launch box is the cell above P expanded by -1 in y, from P's y
*>   to P's y + 2; the limit is 0.30000001192092896), and a Player outside the box in z. P is at (0, 60, 0).
*>   content/src/motion-move.cob, MOTION-CLIP-RESET through MOTION-MOVE (59 section 12.3: the ray hits water fluid shapes;
*>   docs/protocol/29a-fluids.md section 1.2: a flowing state of legacy level 1 to 7 has the amount 8 - level; section 1.3:
*>   the shape is the box up to the height, amount / 9, or 1.0 when the block above holds the same fluid). The rays are level
*>   moves of 3 along z through the water cell (0, 30, 1) that end outside the water, so only the clip can reset the distance.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE5-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-ERUPTING             BINARY-LONG.
 01 WS-SULFUR               BINARY-LONG.
 01 WS-WATER-TOP            BINARY-LONG.
 01 WS-PX                   BINARY-LONG VALUE 0.
 01 WS-PY                   BINARY-LONG VALUE 60.
 01 WS-PZ                   BINARY-LONG VALUE 0.
 01 WS-FLOW1                BINARY-LONG.
 01 WS-FLOW3                BINARY-LONG.
 01 WS-FLOW7                BINARY-LONG.
 01 WS-PUT                  BINARY-LONG.
 01 WS-ABOVE                BINARY-LONG.
 01 WS-RAY-Y                FLOAT-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     MOVE "potent_sulfur" TO WS-KEY
     MOVE "potent_sulfur_state=erupting" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-ERUPTING
     MOVE WS-ERUPTING TO WS-SULFUR
     MOVE "water" TO WS-KEY
     MOVE "level=1" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-FLOW1
     MOVE "level=3" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-FLOW3
     MOVE "level=7" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-FLOW7

*>   h = 0: air above P. The limit is 0.3 + 0 x 0.1.
     MOVE 60 TO WS-WATER-TOP
     PERFORM GEYSER-WORLD
     MOVE 0.29 TO MO-VY
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.4, 9.6: air above P (h 0), vy 0.29 is under 0.3: 0.49" TO TL-CASE
     MOVE 0.49 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GEYSER-WORLD
     MOVE 0.31 TO MO-VY
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.4, 9.6: h 0, vy 0.31 is not under 0.3: unchanged" TO TL-CASE
     MOVE 0.31 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   The box with n = 0: from y 60 to y 62.
     PERFORM GEYSER-WORLD
     MOVE 61.9 TO MO-Y
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.4: h 0, feet at 61.9 (the box ends at 62): launched, 0.2" TO TL-CASE
     MOVE 0.2 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GEYSER-WORLD
     MOVE 62.1 TO MO-Y
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.4: h 0, feet at 62.1 (above the box): not launched" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   Beside P (x 1.2: the box x 0.9 to 1.5 meets the cell's width), the head beside P's own cell.
     PERFORM GEYSER-WORLD
     MOVE 1.2 TO MO-X
     MOVE 59 TO MO-Y
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.4: h 0, beside P, feet 59 (top 60.8, the box starts at 60): launched, 0.2" TO TL-CASE
     MOVE 0.2 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GEYSER-WORLD
     MOVE 1.2 TO MO-X
     MOVE 58.1 TO MO-Y
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.4: h 0, beside P, feet 58.1 (top 59.9, under the box): not launched" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   With h = 3 (n = 18) the box starts at the cell above P: the same place beside P is under it.
     MOVE 63 TO WS-WATER-TOP
     PERFORM GEYSER-WORLD
     MOVE 1.2 TO MO-X
     MOVE 59 TO MO-Y
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.6: h 3, beside P, feet 59 (top 60.8, the box starts at 61): not launched" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
*>   h = 0 with flowing water above P: the cell is passable and not a water source, so it is the source cell at once.
     MOVE 60 TO WS-WATER-TOP
     PERFORM GEYSER-WORLD
     MOVE 61 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-FLOW1
     MOVE 0.31 TO MO-VY
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.4: flowing water above P (h 0), vy 0.31 is not under 0.3: unchanged" TO TL-CASE
     MOVE 0.31 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     MOVE 0.29 TO MO-VY
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.4: flowing water above P (h 0), vy 0.29: 0.49" TO TL-CASE
     MOVE 0.49 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR

*>   The box is the cell's width in z: h 3, feet at 62.
     MOVE 63 TO WS-WATER-TOP
     PERFORM GEYSER-WORLD
     MOVE 62 TO MO-Y
     MOVE 1.5 TO MO-Z
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.6: h 3, z 1.5 (the box z 1.2 to 1.8 is past the cell): not launched" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GEYSER-WORLD
     MOVE 62 TO MO-Y
     MOVE -0.5 TO MO-Z
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.6: h 3, z -0.5 (the box z -0.8 to -0.2 is before the cell): not launched" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR
     PERFORM GEYSER-WORLD
     MOVE 62 TO MO-Y
     MOVE 1.2 TO MO-Z
     CALL "MOTION-GEYSER" USING MO-STATE MW-WORLD WS-PX WS-PY WS-PZ
     MOVE "f3 slice5 cover: geyser 31-8 9.6: h 3, z 1.2 (the box z 0.9 to 1.5 meets the cell): launched, 0.2" TO TL-CASE
     MOVE 0.2 TO WS-WANT
     MOVE MO-VY TO WS-GOT
     PERFORM NEAR

*>   The clip reset on water. Flowing water of level 3 (amount 5): the shape ends at 30 + 5/9 = 30.5556.
     MOVE WS-FLOW3 TO WS-PUT
     MOVE 0 TO WS-ABOVE
     MOVE 30.5 TO WS-RAY-Y
     PERFORM CLIP-RAY
     MOVE "f3 slice5 cover: clip 59 12.3, 29a 1.3: level 3 water (top 30.5556), a level ray at y 30.5: reset, 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice5 cover: clip 59 12.3: the level 3 ray ends outside the water" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-IN-WATER TO WS-GOT
     PERFORM NEAR
     MOVE 30.6 TO WS-RAY-Y
     PERFORM CLIP-RAY
     MOVE "f3 slice5 cover: clip 59 12.3, 29a 1.3: level 3 water (top 30.5556), a level ray at y 30.6: no reset, 20" TO TL-CASE
     MOVE 20 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   Level 7 (amount 1): the shape ends at 30 + 1/9 = 30.1111.
     MOVE WS-FLOW7 TO WS-PUT
     MOVE 30.1 TO WS-RAY-Y
     PERFORM CLIP-RAY
     MOVE "f3 slice5 cover: clip 59 12.3, 29a 1.3: level 7 water (top 30.1111), a level ray at y 30.1: reset, 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 30.12 TO WS-RAY-Y
     PERFORM CLIP-RAY
     MOVE "f3 slice5 cover: clip 59 12.3, 29a 1.3: level 7 water (top 30.1111), a level ray at y 30.12: no reset, 20" TO TL-CASE
     MOVE 20 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
*>   A source (amount 8, top 30.8889): a ray at 30.95 passes over it; with water in the cell above the height is 1.0.
     MOVE WS-WATER TO WS-PUT
     MOVE 30.95 TO WS-RAY-Y
     PERFORM CLIP-RAY
     MOVE "f3 slice5 cover: clip 59 12.3, 29a 1.3: a source (top 30.8889), a level ray at y 30.95: no reset, 20" TO TL-CASE
     MOVE 20 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE 1 TO WS-ABOVE
     PERFORM CLIP-RAY
     MOVE "f3 slice5 cover: clip 59 12.3, 29a 1.3: a source under water (height 1.0), a level ray at y 30.95: reset, 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     MOVE "f3 slice5 cover: clip 59 12.3: the ray under two water cells ends outside the water" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-IN-WATER TO WS-GOT
     PERFORM NEAR
*>   Flowing water under water has the height 1.0 too.
     MOVE WS-FLOW7 TO WS-PUT
     PERFORM CLIP-RAY
     MOVE "f3 slice5 cover: clip 59 12.3, 29a 1.3: level 7 water under water (height 1.0), a level ray at y 30.95: reset, 0" TO TL-CASE
     MOVE 0 TO WS-WANT
     MOVE MO-FALL-DISTANCE TO WS-GOT
     PERFORM NEAR
     STOP RUN.

*> A potent_sulfur block at (0, 60, 0) with water sources from y 61 to WS-WATER-TOP, the Player in the column with its feet at 61.
 GEYSER-WORLD.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX WS-CZ
     MOVE 60 TO WS-CY
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SULFUR
     PERFORM VARYING WS-CY FROM 61 BY 1 UNTIL WS-CY > WS-WATER-TOP
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
     END-PERFORM
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 61 TO MO-Y.

*> The state WS-PUT in the cell (0, 30, 1), with WS-ABOVE 1 a water source in the cell above it; the Player at (0.5, WS-RAY-Y,
*> -0.5) with the fall distance 20 moves 3 along z (to z 2.5, its box past the cell).
 CLIP-RAY.
     CALL "TEST-MOWORLD-RESET"
     MOVE 0 TO WS-CX
     MOVE 30 TO WS-CY
     MOVE 1 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-PUT
     IF WS-ABOVE = 1
         MOVE 31 TO WS-CY
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
     END-IF
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE -0.5 TO MO-Z
     MOVE WS-RAY-Y TO MO-Y
     MOVE 20 TO MO-FALL-DISTANCE
     MOVE 0 TO WS-V(1) WS-V(2)
     MOVE 3 TO WS-V(3)
     MOVE MO-KIND-OWN TO WS-MKIND
     CALL "MOTION-MOVE" USING MO-STATE MW-WORLD WS-VECTOR WS-MKIND.

 COPY MOTICK.
 END PROGRAM TEST-F3-SLICE5-COVER.
 COPY TESTSTATE.
 COPY MOWORLD.
