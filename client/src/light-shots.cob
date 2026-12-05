*> One picture per lighting mode of a fixed scene (CC-0066 FR-006). With an output folder set (CL-CMP-DIR: --light-shots <folder>) and a world
*> shown, LIGHT-SHOTS, every frame before the sky is worked out, draws the lighting modes beta, vanilla and vibrant in turn: it sets the mode,
*> marks every section for meshing, waits until no section has waited for meshing for CL-CMP-QUIET-MS of the frame clock (the chunks have
*> arrived and are meshed), asks the shim for a screenshot <folder>/<mode>.png (cc_vk_screenshot) and goes on once it is served. After the
*> third picture the player's own mode is put back, the folder is cleared and, with --screenshot-then-exit, the run ends. The view is the one
*> of --camera when given.
*> So that two runs give the same picture, whatever moves by itself is held still while the pictures are made:
*>   - the time of day, the day count (the moon's phase, the stars) and the game time (the clouds' scroll) are CL-CMP-TIME
*>     (--light-shots-time, default 6000) in every frame, whatever the server's Set Time says;
*>   - rain and thunder are 0 (the sky and the daylight do not darken);
*>   - the block light flicker of the light map is 0 (12 section 1.8b: a random walk);
*>   - the animated sprites of the block atlas show step 0 of their schedule;
*>   - LIGHT-SHOTS-STILL, after the render list is built, keeps only the draws of the terrain sections, the sun, the moon, the stars, the
*>     clouds and their fog records: entities, ground items, particles, weather, the block outline, the hand, the HUD and every other
*>     screen part are not in the picture.
*>     With --light-shots-entities (CL-CMP-ENTITIES 1; CC-0067) the entity mesh and the ground item mesh stay in the picture: such a
*>     picture shows how they are lit, and two runs of it are equal only as far as the entities stand still.
*>     With --light-shots-particles (CL-CMP-PARTICLES 1; CC-0089) the particle mesh stays in the picture; particles move and are made
*>     at random, so two runs of such a picture differ in them.
*> A screenshot the shim could not write is one ERROR line; the next mode follows.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-SHOTS.
*> USING CLIENT-STATE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CCSHIM.
 COPY CLCONST.
 01 WS-RC                  BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-SECTIONS            BINARY-LONG.
 01 WS-DIRTY               BINARY-LONG.
 01 WS-PARTICLES           PIC Z(4)9.
 01 WS-DIR                 PIC X(257).
 01 WS-PATH                PIC X(300).
 01 WS-MODE-NAMES.
    05 FILLER              PIC X(8) VALUE "beta".
    05 FILLER              PIC X(8) VALUE "vanilla".
    05 FILLER              PIC X(8) VALUE "vibrant".
 01 FILLER REDEFINES WS-MODE-NAMES.
    05 WS-MODE-NAME        PIC X(8) OCCURS 3 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     IF CL-CMP-STEP = 0
         IF CL-CMP-DIR-LENGTH = 0 OR SM-SCREEN NOT = SCR-WORLD OR PL-LOADED NOT = 1
             GOBACK
         END-IF
         MOVE CL-LIGHT-MODE TO CL-CMP-SAVED-MODE
         MOVE 1 TO CL-CMP-STEP
         MOVE 0 TO CL-CMP-PENDING
         MOVE CC-LIGHT-BETA TO CL-LIGHT-MODE
         CALL "WORLD-DIRTY-ALL" USING CLIENT-STATE
         MOVE CL-NOW-MS TO CL-CMP-QUIET-FROM
     END-IF
*>   What moves by itself is held still.
     MOVE CL-CMP-TIME TO PL-TIME PL-DAY-TICKS PL-GAME-TIME
     MOVE 0 TO PL-RAIN PL-THUNDER
     MOVE 0 TO CL-FLICKER
     MOVE 0 TO AN-TICKS
     COMPUTE AN-NEXT-MS = CL-NOW-MS + 50
     MOVE SPACES TO WS-PATH
     STRING CL-CMP-DIR(1:CL-CMP-DIR-LENGTH) "/" FUNCTION TRIM(WS-MODE-NAME(CL-CMP-STEP)) ".png" X"00"
         DELIMITED BY SIZE INTO WS-PATH
     IF CL-CMP-PENDING = 1
         CALL STATIC "cc_vk_screenshot_result" RETURNING WS-RC
         IF WS-RC = CC-AGAIN
             GOBACK
         END-IF
         MOVE 0 TO CL-CMP-PENDING
         IF WS-RC = 0
             DISPLAY "light-shots: saved " FUNCTION TRIM(WS-PATH)
*>           The particles of the frame before (six vertices each); they are in the picture only with --light-shots-particles.
             COMPUTE WS-PARTICLES = RL-PT-COUNT / 6
             DISPLAY "light-shots: particles alive " WS-PARTICLES
         ELSE
             DISPLAY "ERROR light-shots: could not write " FUNCTION TRIM(WS-PATH)
         END-IF
         ADD 1 TO CL-CMP-STEP
         IF CL-CMP-STEP > 3
             MOVE CL-CMP-SAVED-MODE TO CL-LIGHT-MODE
             MOVE 0 TO CL-CMP-STEP CL-CMP-DIR-LENGTH
             IF CL-SHOT-EXIT = 1
                 MOVE 1 TO CL-QUIT
             END-IF
         ELSE
             COMPUTE CL-LIGHT-MODE = CL-CMP-STEP - 1
         END-IF
         CALL "WORLD-DIRTY-ALL" USING CLIENT-STATE
         MOVE CL-NOW-MS TO CL-CMP-QUIET-FROM
         GOBACK
     END-IF
     CALL "WORLD-SECTIONS" USING CLIENT-STATE WS-SECTIONS
     MOVE 0 TO WS-DIRTY
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > WR-COUNT OR WS-DIRTY = 1
         IF WR-USED(WS-R) = 1
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > WS-SECTIONS OR WS-DIRTY = 1
                 MOVE WR-DIRTY(WS-R, WS-S) TO WS-DIRTY
             END-PERFORM
         END-IF
     END-PERFORM
     IF WS-DIRTY = 1
         MOVE CL-NOW-MS TO CL-CMP-QUIET-FROM
     END-IF
     IF CL-NOW-MS - CL-CMP-QUIET-FROM >= CL-CMP-QUIET-MS
         MOVE SPACES TO WS-DIR
         STRING CL-CMP-DIR(1:CL-CMP-DIR-LENGTH) X"00" DELIMITED BY SIZE INTO WS-DIR
         CALL "CBL_CREATE_DIR" USING WS-DIR
         MOVE 0 TO RETURN-CODE
         CALL STATIC "cc_vk_screenshot" USING BY REFERENCE WS-PATH RETURNING WS-RC
         IF WS-RC = 0
             MOVE 1 TO CL-CMP-PENDING
         END-IF
     END-IF
     GOBACK.
 END PROGRAM LIGHT-SHOTS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-SHOTS-STILL.
*> USING CLIENT-STATE: while the pictures are made, the render list keeps only the draws of the terrain sections, the sky bodies (with the vibrant mode's glow), the clouds
*> and the fog records (slot -2), in their order; with CL-CMP-ENTITIES 1 also the entity mesh, the water mask of the boats (CC-0130) and the ground item mesh, with CL-CMP-PARTICLES 1
*> also the particle mesh.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 01 WS-KEPT                BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     IF CL-CMP-STEP = 0
         GOBACK
     END-IF
     MOVE 0 TO WS-KEPT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-DRAW-COUNT
         MOVE RL-D-SLOT(WS-I) TO WS-SLOT
         IF WS-SLOT = -2 OR (WS-SLOT >= MESH-SLOT-BASE AND WS-SLOT < MESH-SLOT-ENTITIES)
                 OR (WS-SLOT >= MESH-SLOT-SUN AND WS-SLOT <= MESH-SLOT-CLOUDS) OR WS-SLOT = MESH-SLOT-GLOW
                 OR (CL-CMP-ENTITIES = 1 AND (WS-SLOT = MESH-SLOT-ENTITIES OR WS-SLOT = MESH-SLOT-GROUND-ITEMS OR WS-SLOT = MESH-SLOT-WATER-MASK))
                 OR (CL-CMP-PARTICLES = 1 AND WS-SLOT = MESH-SLOT-PARTICLES)
             ADD 1 TO WS-KEPT
             MOVE RL-DRAW(WS-I) TO RL-DRAW(WS-KEPT)
         END-IF
     END-PERFORM
     MOVE WS-KEPT TO RL-DRAW-COUNT
*>   The shadow pass of the vibrant mode (CC-0071) likewise: without CL-CMP-ENTITIES the figures cast no shadow in the pictures.
     MOVE 0 TO WS-KEPT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-SH-COUNT
         IF CL-CMP-ENTITIES = 1 OR RL-SH-SLOT(WS-I) NOT = MESH-SLOT-ENTITIES
             ADD 1 TO WS-KEPT
             MOVE RL-SH-DRAW(WS-I) TO RL-SH-DRAW(WS-KEPT)
         END-IF
     END-PERFORM
     MOVE WS-KEPT TO RL-SH-COUNT
     MOVE 0 TO WS-KEPT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-SH-FAR-COUNT
         IF CL-CMP-ENTITIES = 1 OR RL-SH-FAR-SLOT(WS-I) NOT = MESH-SLOT-ENTITIES
             ADD 1 TO WS-KEPT
             MOVE RL-SH-FAR-DRAW(WS-I) TO RL-SH-FAR-DRAW(WS-KEPT)
         END-IF
     END-PERFORM
     MOVE WS-KEPT TO RL-SH-FAR-COUNT
     GOBACK.
 END PROGRAM LIGHT-SHOTS-STILL.
