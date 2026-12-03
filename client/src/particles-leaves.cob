*> The falling leaves of the live client (CC-0089): the client level's animate tick sampler (docs/protocol/42-particles-6-emitters-blocks.md
*> sections 1.1 and 1.2) with the block step of the leaves blocks that shed leaves (42-particles-4-block-item-dust-ambient.md section 8.4;
*> 42-particles-6 sections 2.1 and 3.4), the colour of a tinted leaf (42-particles-4 section 8.3; 43-tint-sources.md) and the block colliders of
*> a particle (42-particles-1-shared-model-engine.md section 4.4). The particle itself is the library's (P4-LEAF-NEW, PFALL-TICK), made and
*> ticked by particles-live.cob (class 8).
*> Of the animate tick only the block steps of the leaves and of the firefly bush (particles-firefly.cob) are run: the other animateTick overrides, the fluid, marker and ambient steps of 42-6
*> section 1.2 and the dripping water of leaves in rain (42-6 section 3.4; its particle class is not wired in particles-live.cob) are not.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ANIMATE-TICK.
*> USING CLIENT-STATE: one ClientLevel.animateTick around the player's block (42-6 section 1.2): 667 times a cell at radius 16 and a cell at
*> radius 32, each coordinate the centre plus ri(r) - ri(r); a cell that holds a leaves block gets its block step (LEAVES-ANIMATE), a cell that holds a
*> firefly bush its own (FIREFLY-ANIMATE, particles-firefly.cob; CC-0099). Called by
*> CL-STEP once per client tick before the particle engine tick (section 1.1). The level's random source of the cell pick is the C library's
*> arc4random_uniform (a uniform integer below the radius; 8004 draws a tick), the block step's is PARTICLE-RANDOM. The samples lie within 31
*> blocks of the player, so in the 5 x 5 chunks around the player's: their rows are looked up once a tick and the state of a sample is read
*> from its chunk's cells (a chunk not loaded, or a y outside the world, holds no block).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CELLS.
 01 WS-PX                  BINARY-LONG.
 01 WS-PY                  BINARY-LONG.
 01 WS-PZ                  BINARY-LONG.
 01 WS-BASE-CX             BINARY-LONG.
 01 WS-BASE-CZ             BINARY-LONG.
 01 WS-BASE-X              BINARY-LONG.
 01 WS-BASE-Z              BINARY-LONG.
 01 WS-CHUNK-X             BINARY-LONG.
 01 WS-CHUNK-Z             BINARY-LONG.
 01 WS-ROWS.
    05 WS-ROW-Z            OCCURS 5 TIMES.
       10 WS-ROW           BINARY-LONG OCCURS 5 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-PASS                BINARY-LONG.
 01 WS-RADIUS              BINARY-LONG.
 01 WS-R1                  BINARY-LONG.
 01 WS-R2                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-RX                  BINARY-LONG.
 01 WS-RZ                  BINARY-LONG.
 01 WS-LY                  BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-FIREFLY-BUSH        BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     CALL "FIREFLY-BUSH-ID" USING CLIENT-STATE WS-FIREFLY-BUSH
     COMPUTE WS-PX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-PY = FUNCTION INTEGER(PL-Y)
     COMPUTE WS-PZ = FUNCTION INTEGER(PL-Z)
     COMPUTE WS-BASE-CX = FUNCTION INTEGER(WS-PX / 16) - 2
     COMPUTE WS-BASE-CZ = FUNCTION INTEGER(WS-PZ / 16) - 2
     COMPUTE WS-BASE-X = WS-BASE-CX * 16
     COMPUTE WS-BASE-Z = WS-BASE-CZ * 16
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 5
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
             COMPUTE WS-CHUNK-X = WS-BASE-CX + WS-I - 1
             COMPUTE WS-CHUNK-Z = WS-BASE-CZ + WS-J - 1
             CALL "WORLD-ROW" USING CLIENT-STATE WS-CHUNK-X WS-CHUNK-Z WS-ROW(WS-J, WS-I)
         END-PERFORM
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 667
         PERFORM VARYING WS-PASS FROM 1 BY 1 UNTIL WS-PASS > 2
             COMPUTE WS-RADIUS = 16 * WS-PASS
             CALL STATIC "arc4random_uniform" USING BY VALUE WS-RADIUS RETURNING WS-R1
             CALL STATIC "arc4random_uniform" USING BY VALUE WS-RADIUS RETURNING WS-R2
             COMPUTE WS-CX = WS-PX + WS-R1 - WS-R2
             CALL STATIC "arc4random_uniform" USING BY VALUE WS-RADIUS RETURNING WS-R1
             CALL STATIC "arc4random_uniform" USING BY VALUE WS-RADIUS RETURNING WS-R2
             COMPUTE WS-CY = WS-PY + WS-R1 - WS-R2
             CALL STATIC "arc4random_uniform" USING BY VALUE WS-RADIUS RETURNING WS-R1
             CALL STATIC "arc4random_uniform" USING BY VALUE WS-RADIUS RETURNING WS-R2
             COMPUTE WS-CZ = WS-PZ + WS-R1 - WS-R2
             COMPUTE WS-LY = WS-CY - PL-MIN-Y
             IF WS-LY >= 0 AND WS-LY < PL-HEIGHT
                 COMPUTE WS-RX = WS-CX - WS-BASE-X
                 COMPUTE WS-RZ = WS-CZ - WS-BASE-Z
                 DIVIDE WS-RX BY 16 GIVING WS-CHUNK-X REMAINDER WS-RX
                 DIVIDE WS-RZ BY 16 GIVING WS-CHUNK-Z REMAINDER WS-RZ
                 MOVE WS-ROW(WS-CHUNK-Z + 1, WS-CHUNK-X + 1) TO WS-R
                 IF WS-R > 0
                     SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-R)
                     COMPUTE WS-CELL = WS-LY * 256 + WS-RZ * 16 + WS-RX + 1
                     MOVE CE-STATE(WS-CELL) TO WS-STATE
                     IF ST-LEAF(WS-STATE + 1) = 1
                         CALL "LEAVES-ANIMATE" USING CLIENT-STATE WS-CX WS-CY WS-CZ WS-STATE
                     END-IF
                     IF WS-STATE > 0 AND ST-BLOCK(WS-STATE + 1) = WS-FIREFLY-BUSH
                         CALL "FIREFLY-ANIMATE" USING CLIENT-STATE WS-CX WS-CY WS-CZ
                     END-IF
                 END-IF
             END-IF
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM ANIMATE-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LEAVES-ANIMATE.
*> USING CLIENT-STATE, block x, y, z, state id of a leaves block: FallingParticlesLeavesBlock.animateTick (42-4 section 8.4): a block that
*> sheds leaves (P4-LEAF-CHANCE) draws one float; below its chance, and when the up face of the collision shape of the block below is not
*> full, one leaf particle is made at (x + rd, y - 0.05, z + rd) with no velocity (spawnParticleBelow, 42-6 section 2.1). tinted_leaves takes
*> the block's fixed colour, else the client leaf tint of the position (42-4 section 8.3: the in-world colour of tint source 0 of the block,
*> white without one).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CLTINT.
 COPY CLTINTQ.
 01 WS-BLOCK-ID            BINARY-LONG.
 01 WS-NAME                PIC X(32).
 01 WS-CHANCE              FLOAT-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-FIXED               BINARY-DOUBLE.
 01 WS-FOUND               BINARY-LONG.
 01 WS-DRAW                FLOAT-LONG.
 01 WS-FULL                BINARY-LONG.
 01 WS-EMIT                BINARY-LONG.
 01 WS-RX                  FLOAT-LONG.
 01 WS-RZ                  FLOAT-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-ZERO-1              FLOAT-LONG VALUE 0.
 01 WS-ZERO-2              FLOAT-LONG VALUE 0.
 01 WS-ZERO-3              FLOAT-LONG VALUE 0.
 01 WS-INDEX               BINARY-LONG VALUE 0.
 01 WS-KIND                BINARY-LONG.
 01 WS-C1                  BINARY-DOUBLE.
 01 WS-C2                  BINARY-DOUBLE.
 01 WS-HAS                 BINARY-LONG.
 01 WS-COLOUR              BINARY-DOUBLE.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-STATE.
     MOVE ST-BLOCK(L-STATE + 1) TO WS-BLOCK-ID
     MOVE SPACES TO WS-NAME
     IF WS-BLOCK-ID >= 0 AND WS-BLOCK-ID < 2048
         MOVE ST-BLOCK-NAME(WS-BLOCK-ID + 1) TO WS-NAME
     END-IF
     CALL "P4-LEAF-CHANCE" USING WS-NAME WS-CHANCE WS-TYPE WS-FIXED WS-FOUND
     IF WS-TYPE = 0
         GOBACK
     END-IF
     CALL "PARTICLE-RANDOM" USING WS-DRAW
*>   The block below is asked only when the draw passes (the answer changes nothing else, and no draw depends on it).
     MOVE 1 TO WS-FULL
     IF WS-DRAW < WS-CHANCE
         CALL "LEAF-BELOW-FULL" USING CLIENT-STATE L-X L-Y L-Z WS-FULL
     END-IF
     CALL "P4-LEAF-EMIT" USING WS-CHANCE WS-DRAW WS-FULL WS-EMIT
     IF WS-EMIT = 0
         GOBACK
     END-IF
     CALL "PARTICLE-RANDOM" USING WS-RX
     CALL "PARTICLE-RANDOM" USING WS-RZ
     COMPUTE WS-X = L-X + WS-RX
     COMPUTE WS-Y = L-Y - 0.05
     COMPUTE WS-Z = L-Z + WS-RZ
     CALL "PARTICLE-SPAWN" USING CLIENT-STATE WS-TYPE WS-X WS-Y WS-Z WS-ZERO-1 WS-ZERO-2 WS-ZERO-3
     IF WS-TYPE = 46
         MOVE WS-FIXED TO WS-COLOUR
         IF WS-FIXED = 0
             CALL "TINT-BLOCK-SOURCE" USING WS-NAME WS-INDEX WS-KIND WS-C1 WS-C2
             MOVE 0 TO WS-HAS
             INITIALIZE TINT-QUERY
             IF WS-KIND NOT = TS-NONE
                 MOVE 1 TO WS-HAS
                 MOVE WS-NAME TO TQ-NAME
                 MOVE 1 TO TQ-MODE
                 MOVE L-X TO TQ-X
                 MOVE L-Y TO TQ-Y
                 MOVE L-Z TO TQ-Z
                 MOVE CL-TINT-RADIUS TO TQ-RADIUS
                 CALL "TINT-SOURCE-COLOR" USING CLIENT-STATE WS-KIND WS-C1 WS-C2 TINT-QUERY
             END-IF
             CALL "P4-LEAF-TINT-COLOR" USING WS-HAS TQ-COLOUR WS-COLOUR
         END-IF
         CALL "PARTICLE-TINT-LAST" USING WS-COLOUR
     END-IF
     GOBACK.
 END PROGRAM LEAVES-ANIMATE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LEAF-BELOW-FULL.
*> USING CLIENT-STATE, block x, y, z, full out (1 = the up face of the collision shape of the block below is full, isFaceFull(shape, UP) of
*> 42-4 section 8.4): the face shape of the collision shape on the up side (BSH-FACE, 51 section 1.8.1) is the full cube's. A cell without a
*> block, and a fluid cell (no collision shape, 29a section 1.2), has no full face.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-Y                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-CUBE                BINARY-LONG VALUE 1.
 01 WS-UP                  BINARY-LONG VALUE 1.
 01 WS-FACE                BINARY-LONG.
 01 WS-FULL-FACE           BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-FULL                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-FULL.
     MOVE 0 TO L-FULL
     COMPUTE WS-Y = L-Y - 1
     CALL "WORLD-CELL" USING CLIENT-STATE L-X WS-Y L-Z WS-STATE WS-SKY WS-BLOCK
     IF WS-STATE = 0
         GOBACK
     END-IF
     IF ST-FLUID(WS-STATE + 1) NOT = 0 AND ST-FLUID(WS-STATE + 1) NOT = 4
         GOBACK
     END-IF
     CALL "BSH-COLL-ID" USING WS-STATE WS-SHAPE
     IF WS-SHAPE = 0
         GOBACK
     END-IF
     CALL "BSH-FACE" USING WS-SHAPE WS-UP WS-FACE
     CALL "BSH-FACE" USING WS-CUBE WS-UP WS-FULL-FACE
     IF WS-FACE = WS-FULL-FACE
         MOVE 1 TO L-FULL
     END-IF
     GOBACK.
 END PROGRAM LEAF-BELOW-FULL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PARTICLE-TINT-LAST.
*> USING colour (ARGB, BINARY-DOUBLE): the particle the last PARTICLE-SPAWN call made (PQ-LAST) takes the red, green and blue of the colour
*> option (42-4 section 8.2, tinted_leaves); nothing when that call made none.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLPCL.
 COPY CLPSTORE.
 LINKAGE SECTION.
 01 L-ARGB                 BINARY-DOUBLE.
 PROCEDURE DIVISION USING L-ARGB.
     IF PQ-LAST = 0
         GOBACK
     END-IF
     MOVE PQ-DATA(PQ-LAST)(1:240) TO PCL
     CALL "P4-LEAF-TINT" USING PCL L-ARGB
     MOVE PCL TO PQ-DATA(PQ-LAST)
     GOBACK.
 END PROGRAM PARTICLE-TINT-LAST.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PARTICLE-COLLIDERS.
*> USING CLIENT-STATE, PCL, PCL-COLLIDERS out: the block collision boxes of the replica a particle can meet in its next move (42-1 section
*> 4.4, the block collision scan). The query box is the particle's box expanded towards its velocity, and by 0.03 more on each side (the tick
*> that moves the particle first changes the velocity by at most the wind 10 x 0.0025 and the gravity 0.00075, 42-4 section 8.2). The cells
*> scanned are those the query box reaches and a margin of one cell: an inner cell gives every box of its collision shape; a cell on the
*> margin along one axis only when its shape reaches out of its cell (the large collision shapes); cells on the margin along two or three
*> axes none (the moving piston is not asked). A cell without a chunk, without a block, or of a fluid gives nothing; a scaffolding answers
*> for the particle's bottom, not descending (51 section 3.8.5). The list holds every box of those cells (64 at most): the resolver
*> (PCL-COLLIDE) clips only against the boxes in the particle's way.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTBSHAPE.
 01 WS-SLACK               FLOAT-LONG VALUE 0.03.
 01 WS-EPSILON             FLOAT-LONG VALUE 0.0000001.
 01 WS-D                   FLOAT-LONG OCCURS 3 TIMES.
 01 WS-QMIN                FLOAT-LONG.
 01 WS-QMAX                FLOAT-LONG.
 01 WS-LOW                 BINARY-LONG OCCURS 3 TIMES.
 01 WS-HIGH                BINARY-LONG OCCURS 3 TIMES.
 01 WS-A                   BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-CELL-TABLE.
    05 WS-CELL             BINARY-LONG OCCURS 3 TIMES.
 01 WS-MARGINS             BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-DESC                BINARY-LONG VALUE 0.
 01 WS-LARGE               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-OFF-X               FLOAT-LONG.
 01 WS-OFF-Y               FLOAT-LONG.
 01 WS-OFF-Z               FLOAT-LONG.
 01 WS-OFFS.
    05 WS-OFF              FLOAT-LONG OCCURS 3 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CLPCL.
 PROCEDURE DIVISION USING CLIENT-STATE PCL PCL-COLLIDERS.
     MOVE 0 TO WS-K
     MOVE PC-XD TO WS-D(1)
     MOVE PC-YD TO WS-D(2)
     MOVE PC-ZD TO WS-D(3)
     PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
         COMPUTE WS-QMIN = PC-BB-MIN(WS-A) + FUNCTION MIN(WS-D(WS-A), 0) - WS-SLACK - WS-EPSILON
         COMPUTE WS-QMAX = PC-BB-MAX(WS-A) + FUNCTION MAX(WS-D(WS-A), 0) + WS-SLACK + WS-EPSILON
         COMPUTE WS-LOW(WS-A) = FUNCTION INTEGER(WS-QMIN) - 1
         COMPUTE WS-HIGH(WS-A) = FUNCTION INTEGER(WS-QMAX) + 1
     END-PERFORM
     PERFORM VARYING WS-Y FROM WS-LOW(2) BY 1 UNTIL WS-Y > WS-HIGH(2)
         PERFORM VARYING WS-Z FROM WS-LOW(3) BY 1 UNTIL WS-Z > WS-HIGH(3)
             PERFORM VARYING WS-X FROM WS-LOW(1) BY 1 UNTIL WS-X > WS-HIGH(1)
                 MOVE WS-X TO WS-CELL(1)
                 MOVE WS-Y TO WS-CELL(2)
                 MOVE WS-Z TO WS-CELL(3)
                 MOVE 0 TO WS-MARGINS
                 PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                     IF WS-CELL(WS-A) = WS-LOW(WS-A) OR WS-CELL(WS-A) = WS-HIGH(WS-A)
                         ADD 1 TO WS-MARGINS
                     END-IF
                 END-PERFORM
                 IF WS-MARGINS < 2
                     MOVE 0 TO WS-SHAPE
                     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLOCK
                     IF WS-STATE NOT = 0
                         IF ST-FLUID(WS-STATE + 1) = 0 OR ST-FLUID(WS-STATE + 1) = 4
                             CALL "BSH-SCAFFOLD-COLL" USING WS-STATE WS-Y PC-BB-MIN(2) WS-DESC WS-SHAPE
                         END-IF
                     END-IF
                     IF WS-SHAPE NOT = 0
                         MOVE BSH-N(WS-SHAPE + 1) TO WS-N
                         MOVE 0 TO WS-LARGE
                         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
                             PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 6
                                 MOVE BSH-V(WS-SHAPE + 1, WS-I, WS-A) TO WS-V
                                 IF WS-V < 0 OR WS-V > 16000
                                     MOVE 1 TO WS-LARGE
                                 END-IF
                             END-PERFORM
                         END-PERFORM
                         IF WS-MARGINS = 0 OR WS-LARGE = 1
                             MOVE 0 TO WS-OFF(1) WS-OFF(2) WS-OFF(3)
                             IF WS-SHAPE > 1
                                 CALL "BSH-OFFSET" USING WS-STATE WS-X WS-Y WS-Z WS-OFF-X WS-OFF-Y WS-OFF-Z
                                 MOVE WS-OFF-X TO WS-OFF(1)
                                 MOVE WS-OFF-Y TO WS-OFF(2)
                                 MOVE WS-OFF-Z TO WS-OFF(3)
                             END-IF
                             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
                                     OR WS-K >= PCL-MAX-COLLIDERS
                                 ADD 1 TO WS-K
                                 PERFORM VARYING WS-A FROM 1 BY 1 UNTIL WS-A > 3
                                     COMPUTE PK-MIN(WS-K, WS-A) = WS-CELL(WS-A) + WS-OFF(WS-A)
                                         + BSH-V(WS-SHAPE + 1, WS-I, WS-A) / 16000
                                     COMPUTE PK-MAX(WS-K, WS-A) = WS-CELL(WS-A) + WS-OFF(WS-A)
                                         + BSH-V(WS-SHAPE + 1, WS-I, WS-A + 3) / 16000
                                 END-PERFORM
                             END-PERFORM
                         END-IF
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE WS-K TO PK-COUNT OF PCL-COLLIDERS
     GOBACK.
 END PROGRAM PARTICLE-COLLIDERS.
