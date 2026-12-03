*> Entity colliders of the motion engine (docs/protocol/59-player-movement-simulation.md section 8.5; 51 section 6.1 step 1; CC-0134). The caller of the
*> engine lists the boxes of the entities that are solid for its mover (8.5.2: the boats a player does not ride) for the handle of its world access before
*> it moves; MOTION-AXIS, MOTION-COLLIDES-BOX and MOTION-STEP-UP (motion-move.cob) take them beside the block shapes. A list of another handle is not used.
*> The table is CTMENTITY.cpy. Not built: the search box of 8.5.1 (the caller lists what is near), the grid snapping of a box inside the unit cube at the origin.
*>   MOTION-ENTITIES-CLEAR USING handle                 an empty list for that handle
*>   MOTION-ENTITIES-ADD USING handle, box (6 FLOAT-LONG)    one more box (ME-MAX at most; a box with an edge under 1.0E-7 stops nothing and is left out)
*>   MOTION-ENTITY-CLIP USING world access, box, axis (1 x, 2 y, 3 z), distance in and out    the distance the box may move along the axis
*>   MOTION-ENTITY-OVERLAPS USING world access, box, hit in and out    hit 1 when the box overlaps a collider by more than 1.0E-7 on every axis
*>   MOTION-ENTITY-HEIGHTS USING world access, region (min x, max x, min z, max z), feet y, limit, candidates (64 FLOAT-LONG), count in and out
*>     the step-up heights (51 section 6.1 step 6): the bottom and the top of each collider that overlaps the region, from the feet, above 0 and up to the limit

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-ENTITIES-CLEAR.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMENTITY.
 LINKAGE SECTION.
 01 L-HANDLE               BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE.
     MOVE L-HANDLE TO ME-HANDLE
     MOVE 0 TO ME-COUNT
     GOBACK.
 END PROGRAM MOTION-ENTITIES-CLEAR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-ENTITIES-ADD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMENTITY.
 01 WS-A                   BINARY-LONG.
 01 WS-THIN                BINARY-LONG.
 LINKAGE SECTION.
 01 L-HANDLE               BINARY-LONG.
 01 L-BOX.
    05 L-B                 FLOAT-LONG OCCURS 6 TIMES.
 PROCEDURE DIVISION USING L-HANDLE L-BOX.
     MOVE 0 TO WS-THIN
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         IF L-B(WS-A + 3) - L-B(WS-A) < 0.0000001
             MOVE 1 TO WS-THIN
         END-IF
     END-PERFORM
     IF ME-HANDLE = L-HANDLE AND ME-COUNT < ME-MAX AND WS-THIN = 0
         ADD 1 TO ME-COUNT
         MOVE L-BOX TO ME-BOX(ME-COUNT)
     END-IF
     GOBACK.
 END PROGRAM MOTION-ENTITIES-ADD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-ENTITY-CLIP.
*> A collider that overlaps the box on the two other axes (by more than 1.0E-7) and lies ahead of it along the axis stops the box at its face.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMENTITY.
 01 WS-E                   FLOAT-LONG VALUE 0.0000001.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-BESIDE              BINARY-LONG.
 01 WS-GAP                 FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-BOX.
    05 L-B                 FLOAT-LONG OCCURS 6 TIMES.
 01 L-AXIS                 BINARY-LONG.
 01 L-DIST                 FLOAT-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-BOX L-AXIS L-DIST.
     IF ME-HANDLE NOT = MW-HANDLE
         GOBACK
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > ME-COUNT
         MOVE 1 TO WS-BESIDE
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             IF WS-A NOT = L-AXIS AND (L-B(WS-A + 3) - ME-B(WS-I, WS-A) <= WS-E OR ME-B(WS-I, WS-A + 3) - L-B(WS-A) <= WS-E)
                 MOVE 0 TO WS-BESIDE
             END-IF
         END-PERFORM
         IF WS-BESIDE = 1 AND L-DIST > 0
             COMPUTE WS-GAP = ME-B(WS-I, L-AXIS) - L-B(L-AXIS + 3)
             IF WS-GAP > 0 - WS-E AND WS-GAP < L-DIST
                 COMPUTE L-DIST = FUNCTION MAX(WS-GAP, 0)
             END-IF
         END-IF
         IF WS-BESIDE = 1 AND L-DIST < 0
             COMPUTE WS-GAP = ME-B(WS-I, L-AXIS + 3) - L-B(L-AXIS)
             IF WS-GAP < WS-E AND WS-GAP > L-DIST
                 COMPUTE L-DIST = FUNCTION MIN(WS-GAP, 0)
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-ENTITY-CLIP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-ENTITY-OVERLAPS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMENTITY.
 01 WS-E                   FLOAT-LONG VALUE 0.0000001.
 01 WS-I                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-IN                  BINARY-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-BOX.
    05 L-B                 FLOAT-LONG OCCURS 6 TIMES.
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-BOX L-HIT.
     IF ME-HANDLE NOT = MW-HANDLE
         GOBACK
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > ME-COUNT
         MOVE 1 TO WS-IN
         PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
             IF L-B(WS-A + 3) - ME-B(WS-I, WS-A) <= WS-E OR ME-B(WS-I, WS-A + 3) - L-B(WS-A) <= WS-E
                 MOVE 0 TO WS-IN
             END-IF
         END-PERFORM
         IF WS-IN = 1
             MOVE 1 TO L-HIT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-ENTITY-OVERLAPS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MOTION-ENTITY-HEIGHTS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMENTITY.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-H                   FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMWORLD.
 01 L-REGION.
    05 L-R                 FLOAT-LONG OCCURS 4 TIMES.
 01 L-FEET                 FLOAT-LONG.
 01 L-LIMIT                FLOAT-LONG.
 01 L-CAND-TABLE.
    05 L-CAND              FLOAT-LONG OCCURS 64 TIMES.
 01 L-N                    BINARY-LONG.
 PROCEDURE DIVISION USING MW-WORLD L-REGION L-FEET L-LIMIT L-CAND-TABLE L-N.
     IF ME-HANDLE NOT = MW-HANDLE
         GOBACK
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > ME-COUNT
         IF ME-B(WS-I, 4) > L-R(1) AND ME-B(WS-I, 1) < L-R(2) AND ME-B(WS-I, 6) > L-R(3) AND ME-B(WS-I, 3) < L-R(4)
             PERFORM VARYING WS-K FROM 2 BY 3 UNTIL WS-K > 5
                 COMPUTE WS-H = ME-B(WS-I, WS-K) - L-FEET
                 IF WS-H > 0.000001 AND WS-H <= L-LIMIT AND L-N < 64
                     ADD 1 TO L-N
                     MOVE WS-H TO L-CAND(L-N)
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MOTION-ENTITY-HEIGHTS.
