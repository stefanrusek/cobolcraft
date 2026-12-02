*> Implementation test of the motion engine in lava (docs/protocol/59 section 7.5: every row of the table and the worked fluid
*> currents, with the fast lava rule of 29a section 8.3). Deep lava: sources at x -1 to 1, y 10 to 29, z 0 to 40 over stone at y 9.
*> Shallow lava without a floor: one layer of sources at y 10, z 60 to 62. Shallow lava on a floor: level 5 (height 3/9) at y 10,
*> z 78 to 100. Currents toward +z: water levels 0, 1, 2 at z 120 to 122 and lava levels 0, 2, 4 at z 140 to 142, each one cell wide.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-LAVA.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-LAVA                 BINARY-LONG.
 01 WS-L2                   BINARY-LONG.
 01 WS-L4                   BINARY-LONG.
 01 WS-L5                   BINARY-LONG.
 01 WS-W1                   BINARY-LONG.
 01 WS-W2                   BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM BUILD-WORLD
     MOVE 1 TO WS-FLUIDS
     MOVE SPACES TO WS-LIST2
*>   The rows of the table of 59 section 7.5, deep lava.
     PERFORM NEW-DIVER
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "lava 59 7.5: deep lava, forward" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.0196 0.0294 0.0343" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 60 TO WS-N
     PERFORM RUN-TICKS
     MOVE "lava 59 7.5: deep lava, forward: toward 0.0392 a tick" TO WS-NAME
     MOVE "0.0392" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-DIVER
     MOVE "lava 59 7.5: deep lava, no keys" TO WS-NAME
     MOVE 3 TO WS-KIND1
     MOVE "0 -0.02 -0.03 -0.035" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 40 TO WS-N
     PERFORM RUN-TICKS
     MOVE "lava 59 7.5: deep lava, no keys: toward -0.04 a tick" TO WS-NAME
     MOVE "-0.04" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-DIVER
     MOVE 1 TO WS-HOLD-JUMP
     MOVE "lava 59 7.5: deep lava, jump held (0.04 a tick, stored 0)" TO WS-NAME
     MOVE "0.04 0.04 0.04" TO WS-LIST
     MOVE 5 TO WS-KIND2
     MOVE "0 0 0" TO WS-LIST2
     PERFORM RUN-LIST
     PERFORM NEW-DIVER
     MOVE 1 TO MO-SHIFT
     MOVE "lava 59 7.5: deep lava, shift held (the sneak sink is water only)" TO WS-NAME
     MOVE "0 -0.02 -0.03 -0.035" TO WS-LIST
     PERFORM RUN-LIST
*>   Shallow lava (the height at most 0.4).
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 61.5 TO MO-Z
     MOVE 10.6 TO MO-Y
     MOVE "lava 59 7.5: shallow lava, falling free, no keys" TO WS-NAME
     MOVE "0 -0.025 -0.045 -0.061" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 81.5 TO MO-Z
     MOVE 10 TO MO-Y
     PERFORM SETTLE
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD
     MOVE "lava 59 7.5: shallow lava on the floor, forward" TO WS-NAME
     MOVE 1 TO WS-KIND1
     MOVE "0.0196 0.0294 0.0343" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 60 TO WS-N
     PERFORM RUN-TICKS
     MOVE "lava 59 7.5: shallow lava on the floor, forward: toward 0.0392 a tick" TO WS-NAME
     MOVE "0.0392" TO WS-LIST
     PERFORM RUN-LIST
*>   The worked fluid currents (flow average toward +z, the height at least 0.4, no keys).
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 121.5 TO MO-Z
     MOVE 10 TO MO-Y
     MOVE "lava 59 7.5: water current 0.014 once a tick, travel times 0.8" TO WS-NAME
     MOVE "0.014 0.0252 0.03416 0.041328" TO WS-LIST
     PERFORM RUN-LIST
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 141.5 TO MO-Z
     MOVE 10 TO MO-Y
     MOVE "lava 59 7.5: lava current 0.0023333 twice a tick, the first lifted to 0.0045" TO WS-NAME
     MOVE "0.0045 0.00575 0.006375 0.0066875" TO WS-LIST
     MOVE 2 TO WS-KIND2
     MOVE "0.0034167 0.0040417 - -" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 1 TO MW-FAST-LAVA
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE 141.5 TO MO-Z
     MOVE 10 TO MO-Y
     MOVE "lava 29a 8.3: fast lava current 0.007 twice a tick" TO WS-NAME
     MOVE "0.007 0.014 0.0175" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 0 TO MW-FAST-LAVA
     STOP RUN.

*> A Player at rest in the middle of the deep lava (y 15), off the ground.
 NEW-DIVER.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X MO-Z
     MOVE 15 TO MO-Y.

 BUILD-WORLD.
     MOVE "lava" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-LAVA
     MOVE "level=2" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-L2
     MOVE "level=4" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-L4
     MOVE "level=5" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-L5
     MOVE "water" TO WS-KEY
     MOVE "level=1" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-W1
     MOVE "level=2" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-W2
     PERFORM VARYING WS-CX FROM -1 BY 1 UNTIL WS-CX > 1
         PERFORM VARYING WS-CZ FROM 0 BY 1 UNTIL WS-CZ > 40
             MOVE 9 TO WS-CY
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
             PERFORM VARYING WS-CY FROM 10 BY 1 UNTIL WS-CY > 29
                 CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LAVA
             END-PERFORM
         END-PERFORM
         MOVE 10 TO WS-CY
         PERFORM VARYING WS-CZ FROM 60 BY 1 UNTIL WS-CZ > 62
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LAVA
         END-PERFORM
         PERFORM VARYING WS-CZ FROM 78 BY 1 UNTIL WS-CZ > 100
             MOVE 9 TO WS-CY
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
             MOVE 10 TO WS-CY
             CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-L5
         END-PERFORM
     END-PERFORM
     MOVE 0 TO WS-CX
     MOVE 9 TO WS-CY
     PERFORM VARYING WS-CZ FROM 120 BY 1 UNTIL WS-CZ > 122
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     END-PERFORM
     PERFORM VARYING WS-CZ FROM 140 BY 1 UNTIL WS-CZ > 142
         CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
     END-PERFORM
     MOVE 10 TO WS-CY
     MOVE 120 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-WATER
     MOVE 121 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-W1
     MOVE 122 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-W2
     MOVE 140 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-LAVA
     MOVE 141 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-L2
     MOVE 142 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-L4.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-LAVA.
 COPY TESTSTATE.
 COPY MOWORLD.
