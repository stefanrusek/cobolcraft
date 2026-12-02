*> The legs and the cell list of the block effect pass of the motion engine (content/src/motion-blocks.cob;
*> docs/protocol/59-player-movement-simulation.md sections 9.2 and 9.3). Package-private.
*>   MC-RECORD   one movement record: start, end, requested movement, 1 when it has a requested movement.
*>   MC-LEGS     the straight legs of a record: MC-LEG-END the feet position at the leg's end, MC-LEG-D its vector.
*>   MC-LEG      one leg with the box of the mover: half width and height.
*>   MC-CELLS    the cells listed for a leg, in order, each with its step number.
 78 MC-MAX-CELLS                  VALUE 512.
 01 MC-RECORD.
    05 MC-REC-FROM                FLOAT-LONG OCCURS 3 TIMES.
    05 MC-REC-TO                  FLOAT-LONG OCCURS 3 TIMES.
    05 MC-REC-ASKED               FLOAT-LONG OCCURS 3 TIMES.
    05 MC-REC-HAS-ASKED           BINARY-LONG.
 01 MC-LEGS.
    05 MC-LEG-COUNT               BINARY-LONG.
    05 MC-LEG-ROW OCCURS 3 TIMES.
       10 MC-LEG-END              FLOAT-LONG OCCURS 3 TIMES.
       10 MC-LEG-D                FLOAT-LONG OCCURS 3 TIMES.
 01 MC-LEG.
    05 MC-END                     FLOAT-LONG OCCURS 3 TIMES.
    05 MC-D                       FLOAT-LONG OCCURS 3 TIMES.
    05 MC-HALF                    FLOAT-LONG.
    05 MC-HEIGHT                  FLOAT-LONG.
 01 MC-CELLS.
    05 MC-COUNT                   BINARY-LONG.
    05 MC-MAX-STEP                BINARY-LONG.
    05 MC-ENDED                   BINARY-LONG.
    05 MC-CELL OCCURS 512 TIMES.
       10 MC-X                    BINARY-LONG.
       10 MC-Y                    BINARY-LONG.
       10 MC-Z                    BINARY-LONG.
       10 MC-STEP                 BINARY-LONG.
