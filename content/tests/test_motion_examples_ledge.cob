*> Implementation test of the ledge assist of the motion engine (docs/protocol/59 section 7.6) in water and in lava. Each pool is
*> fluid sources at x -1 to 1, y 60 to 62 and six cells along z over stone at y 59, air from y 63, with a stone bank (y 59 to 62,
*> top 63) on its +z side: water at z 0 to 5, lava at z 20 to 25, water under a top slab (cell 0, 64, 45) at z 40 to 45, water
*> under a cell of low water (0, 64, 65; level 7) at z 60 to 65. The Player pushes +z against the bank with vy -0.005.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOTION-EXAMPLES-LEDGE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MOTICKWS.
 01 WS-LAVA                 BINARY-LONG.
 01 WS-W7                   BINARY-LONG.
 01 WS-SLAB                 BINARY-LONG.
 01 WS-POOL-Z               BINARY-LONG.
 01 WS-FILL                 BINARY-LONG.
 01 WS-START-Y              FLOAT-LONG.
 01 WS-START-Z              FLOAT-LONG.
 PROCEDURE DIVISION.
     PERFORM OPEN-SET
     PERFORM BUILD-WORLD
     MOVE 1 TO WS-FLUIDS
     MOVE SPACES TO WS-LIST2
     MOVE 5 TO WS-KIND1
     MOVE 3 TO WS-KIND2
     MOVE 62.45 TO WS-START-Y
     MOVE 5.69 TO WS-START-Z
     PERFORM NEW-PUSHER
     MOVE "ledge 59 7.6: water, startY 62.45 (box bottom over 63): free, vy 0.3; the next tick rises 0.3" TO WS-NAME
     MOVE "0.3 -" TO WS-LIST
     MOVE "-0.005 0.3" TO WS-LIST2
     PERFORM RUN-LIST
     MOVE 62.30 TO WS-START-Y
     PERFORM NEW-PUSHER
     MOVE "ledge 59 7.6: water, startY 62.30 (box bottom in cell 62, which holds water): not free, vy as travel left it" TO WS-NAME
     MOVE "-0.009" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 62.45 TO WS-START-Y
     MOVE 3.5 TO WS-START-Z
     PERFORM NEW-PUSHER
     MOVE "ledge 59 7.6: water, startY 62.45, no horizontal collision: no assist" TO WS-NAME
     MOVE "-0.009" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 25.69 TO WS-START-Z
     PERFORM NEW-PUSHER
     MOVE "ledge 59 7.6: lava, startY 62.45: free, vy 0.3" TO WS-NAME
     MOVE "0.3" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 62.30 TO WS-START-Y
     PERFORM NEW-PUSHER
     MOVE "ledge 59 7.6: lava, startY 62.30: not free, vy as travel left it (-0.005 x 0.5 - 0.02)" TO WS-NAME
     MOVE "-0.0225" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 62.45 TO WS-START-Y
     MOVE 45.69 TO WS-START-Z
     PERFORM NEW-PUSHER
     MOVE "ledge 59 7.6: water, startY 62.45, a top slab in the way of the moved box: not free" TO WS-NAME
     MOVE "-0.009" TO WS-LIST
     PERFORM RUN-LIST
     MOVE 65.69 TO WS-START-Z
     PERFORM NEW-PUSHER
     MOVE "ledge 59 7.6: water, startY 62.45, low water (level 7) in a cell the moved box touches: not free" TO WS-NAME
     MOVE "-0.009" TO WS-LIST
     PERFORM RUN-LIST
     STOP RUN.

 NEW-PUSHER.
     PERFORM NEW-PLAYER
     MOVE 0.5 TO MO-X
     MOVE WS-START-Z TO MO-Z
     MOVE WS-START-Y TO MO-Y
     MOVE -0.005 TO MO-VY
     MOVE 0.98 TO WS-F
     MOVE WS-F TO WS-HOLD-FORWARD.

 BUILD-WORLD.
     MOVE "lava" TO WS-KEY
     MOVE "level=0" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-LAVA
     MOVE "water" TO WS-KEY
     MOVE "level=7" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-W7
     MOVE "oak_slab" TO WS-KEY
     MOVE "type=top,waterlogged=false" TO WS-PROPS
     CALL "TEST-STATE-OF" USING WS-KEY WS-PROPS WS-SLAB
     MOVE WS-WATER TO WS-FILL
     MOVE 0 TO WS-POOL-Z
     PERFORM BUILD-POOL
     MOVE 40 TO WS-POOL-Z
     PERFORM BUILD-POOL
     MOVE 60 TO WS-POOL-Z
     PERFORM BUILD-POOL
     MOVE WS-LAVA TO WS-FILL
     MOVE 20 TO WS-POOL-Z
     PERFORM BUILD-POOL
     MOVE 0 TO WS-CX
     MOVE 64 TO WS-CY
     MOVE 45 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-SLAB
     MOVE 65 TO WS-CZ
     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-W7.

 BUILD-POOL.
     PERFORM VARYING WS-CX FROM -1 BY 1 UNTIL WS-CX > 1
         PERFORM VARYING WS-CZ FROM WS-POOL-Z BY 1 UNTIL WS-CZ > WS-POOL-Z + 8
             PERFORM VARYING WS-CY FROM 59 BY 1 UNTIL WS-CY > 62
                 IF WS-CY = 59 OR WS-CZ > WS-POOL-Z + 5
                     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-STONE
                 ELSE
                     CALL "TEST-MOWORLD-SET" USING WS-CX WS-CY WS-CZ WS-FILL
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM.

 COPY MOTICK.
 END PROGRAM TEST-MOTION-EXAMPLES-LEDGE.
 COPY TESTSTATE.
 COPY MOWORLD.
