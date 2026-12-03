*> The planar water mirror of the vibrant mode (CC-0071, thirteenth stage; shim-abi section 9 cc_vk_mirror). The world is drawn a second
*> time, mirrored at one level plane, into the shim's mirror target; the level reflecting faces (water) in that plane take their mirrored
*> colour from it, so the mirror image does not depend on what the picture itself shows. The plane's height is voted by the translucent
*> section meshes in view: MESH-SECTION keeps, per section, the height of most of its level reflecting quads (MIRROR-TALLY,
*> MIRROR-TALLY-BEST); RENDER-LIST-BUILD hands the sections in view to MIRROR-VOTE, which weighs a section's quads by how large they
*> can be in the picture (near water under the eye counts for more than far or deep water); the next vibrant frame's MIRROR-FRAME
*> takes the height with the most weight, when it lies under the eye. MIRROR-SECTION lists the sections of the pass; MIRROR-SUBMIT
*> draws it.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MIRROR-TALLY.
*> USING the tally (CLMIRROR.cpy), a height (FLOAT-SHORT): one more quad at that height; a fifth height is not counted.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLMIRROR REPLACING ==WS-MIRROR-TALLY== BY ==L-TALLY== ==VALUE 0== BY ====.
 01 L-Y                    FLOAT-SHORT.
 PROCEDURE DIVISION USING L-TALLY L-Y.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MT-COUNT
         IF MT-Y(WS-I) = L-Y
             ADD 1 TO MT-N(WS-I)
             GOBACK
         END-IF
     END-PERFORM
     IF MT-COUNT < 4
         ADD 1 TO MT-COUNT
         MOVE L-Y TO MT-Y(MT-COUNT)
         MOVE 1 TO MT-N(MT-COUNT)
     END-IF
     GOBACK.
 END PROGRAM MIRROR-TALLY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MIRROR-TALLY-BEST.
*> USING the tally, height out (FLOAT-SHORT), count out (BINARY-LONG): the height with most quads (the first of equals) and its count;
*> 0 and 0 for an empty tally.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLMIRROR REPLACING ==WS-MIRROR-TALLY== BY ==L-TALLY== ==VALUE 0== BY ====.
 01 L-Y                    FLOAT-SHORT.
 01 L-N                    BINARY-LONG.
 PROCEDURE DIVISION USING L-TALLY L-Y L-N.
     MOVE 0 TO L-Y L-N
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MT-COUNT
         IF MT-N(WS-I) > L-N
             MOVE MT-Y(WS-I) TO L-Y
             MOVE MT-N(WS-I) TO L-N
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MIRROR-TALLY-BEST.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MIRROR-FRAME.
*> USING CLIENT-STATE, world shown (BINARY-LONG), projection x view (16 FLOAT-LONG), eye (3 FLOAT-LONG); after VIBRANT-FRAME and after
*> RL-CULL-PLANE is set. The frame has a mirror pass (RL-MR-ON 1) in the vibrant mode with the world shown, water reflections on
*> (float 24 of the parameter block), the eye in no fluid, and votes of the vibrant frame before whose height with the most weight lies
*> more than 0.05 under the eye: that height is the plane (RL-MR-LEVEL; RL-MR-DY from the eye; float 36 of the parameter block, which
*> is 0 or 1 in a frame without a plane, is its height from the origin of the view as drawn, RL-VIEW with the view effects: the shim's
*> shaders work in that view; a frame whose view effects lift that origin to the plane or under it has no plane). The votes are emptied for this frame's sections (RL-MR-VOTING 1). In every other frame
*> the votes stay as they are (the comparison pictures draw the modes in turn).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CCSHIM.
 01 WS-I                   BINARY-LONG.
 01 WS-BEST                FLOAT-LONG.
 01 WS-LEVEL               FLOAT-LONG VALUE 0.
 01 WS-SEEN                FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-WORLD                BINARY-LONG.
 01 L-PV-TABLE.
    05 L-PV                FLOAT-LONG OCCURS 16 TIMES.
 01 L-EYE-TABLE.
    05 L-EYE               FLOAT-LONG OCCURS 3 TIMES.
 PROCEDURE DIVISION USING CLIENT-STATE L-WORLD L-PV-TABLE L-EYE-TABLE.
     MOVE 0 TO RL-MR-ON RL-MR-VOTING RL-MR-COUNT
     IF CL-LIGHT-MODE NOT = CC-LIGHT-VIBRANT OR L-WORLD NOT = 1 OR RL-VB-PARAM(24) = 0 OR PL-EYES-WATER = 1 OR PL-EYES-LAVA = 1
         GOBACK
     END-IF
     MOVE 1 TO RL-MR-VOTING
     MOVE 0 TO WS-BEST
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-MR-VOTE-COUNT
         IF RL-MR-VOTE-W(WS-I) > WS-BEST
             MOVE RL-MR-VOTE-W(WS-I) TO WS-BEST
             MOVE RL-MR-VOTE-Y(WS-I) TO WS-LEVEL
         END-IF
     END-PERFORM
     MOVE 0 TO RL-MR-VOTE-COUNT
*>   The plane's height in the view as it is drawn (CC-0135): the view effects (VIEW-POSE: the tilt and the bob) move the view's origin
*>   off the eye, by the view matrix's fourth column; along the world's up direction in the view (its second column) that is this far.
     COMPUTE WS-SEEN = WS-LEVEL - L-EYE(2) + RL-VIEW(13) * RL-VIEW(5) + RL-VIEW(14) * RL-VIEW(6) + RL-VIEW(15) * RL-VIEW(7)
     IF WS-BEST NOT > 0 OR WS-LEVEL > L-EYE(2) - 0.05 OR WS-SEEN NOT < 0
         GOBACK
     END-IF
     MOVE 1 TO RL-MR-ON
     MOVE WS-LEVEL TO RL-MR-LEVEL
     COMPUTE RL-MR-DY = WS-LEVEL - L-EYE(2)
     MOVE WS-SEEN TO RL-VB-PARAM(36)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 16
         MOVE L-PV(WS-I) TO RL-MR-PV(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
         MOVE L-PV(WS-I) TO RL-MR-PVS(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         COMPUTE RL-MR-PAD(WS-I) = 9 * (FUNCTION ABS(RL-CULL-PLANE(WS-I * 3 - 2)) + FUNCTION ABS(RL-CULL-PLANE(WS-I * 3 - 1))
             + FUNCTION ABS(RL-CULL-PLANE(WS-I * 3)))
     END-PERFORM
     GOBACK.
 END PROGRAM MIRROR-FRAME.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MIRROR-VOTE.
*> USING CLIENT-STATE, section number (1 the lowest), the height of the section's water in the section (FLOAT-SHORT), its quads
*> (BINARY-LONG), the offsets of the section's lowest corner from the eye (x, y, z: FLOAT-LONG): the quads count for that height in
*> the world with the weight quads x h / d ** 3, h the eye's height above the water and d the distance from the eye to the nearest
*> point of the section's water plane (the share of the picture a level quad there can fill: near water under the eye counts for
*> more than a sea far away or a cave lake deep under it). Water less than 0.05 under the eye, or above it, has no vote (it cannot
*> be the plane). With eight heights held, a ninth takes the place of the one with the least weight when it has more.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 01 WS-WEAKEST             BINARY-LONG.
 01 WS-LEVEL               FLOAT-LONG.
 01 WS-H                   FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-D2                  FLOAT-LONG.
 01 WS-W                   FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-S                    BINARY-LONG.
 01 L-Y                    FLOAT-SHORT.
 01 L-N                    BINARY-LONG.
 01 L-OFF-X                FLOAT-LONG.
 01 L-OFF-Y                FLOAT-LONG.
 01 L-OFF-Z                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-S L-Y L-N L-OFF-X L-OFF-Y L-OFF-Z.
     COMPUTE WS-H = 0 - L-OFF-Y - L-Y
     IF WS-H < 0.05
         GOBACK
     END-IF
     COMPUTE WS-DX = 0 - L-OFF-X - 16
     COMPUTE WS-DX = FUNCTION MAX(L-OFF-X, WS-DX, 0)
     COMPUTE WS-DZ = 0 - L-OFF-Z - 16
     COMPUTE WS-DZ = FUNCTION MAX(L-OFF-Z, WS-DZ, 0)
     COMPUTE WS-D2 = WS-DX * WS-DX + WS-DZ * WS-DZ + WS-H * WS-H
     COMPUTE WS-W = L-N * WS-H / (WS-D2 * FUNCTION SQRT(WS-D2))
     COMPUTE WS-LEVEL = (L-S - 1) * 16 + PL-MIN-Y + L-Y
     MOVE 1 TO WS-WEAKEST
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-MR-VOTE-COUNT
         IF RL-MR-VOTE-Y(WS-I) = WS-LEVEL
             COMPUTE RL-MR-VOTE-W(WS-I) = RL-MR-VOTE-W(WS-I) + WS-W
             GOBACK
         END-IF
         IF RL-MR-VOTE-W(WS-I) < RL-MR-VOTE-W(WS-WEAKEST)
             MOVE WS-I TO WS-WEAKEST
         END-IF
     END-PERFORM
     IF RL-MR-VOTE-COUNT < 8
         ADD 1 TO RL-MR-VOTE-COUNT
         MOVE RL-MR-VOTE-COUNT TO WS-WEAKEST
         MOVE 0 TO RL-MR-VOTE-W(WS-WEAKEST)
     END-IF
     IF WS-W > RL-MR-VOTE-W(WS-WEAKEST)
         MOVE WS-LEVEL TO RL-MR-VOTE-Y(WS-WEAKEST)
         MOVE WS-W TO RL-MR-VOTE-W(WS-WEAKEST)
     END-IF
     GOBACK.
 END PROGRAM MIRROR-VOTE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MIRROR-SECTION.
*> USING CLIENT-STATE, the opaque mesh's slot (BINARY-LONG), the offsets of the section's lowest corner from the eye (x, y, z:
*> FLOAT-LONG), the vertices of its opaque and of its translucent mesh (BINARY-LONG): appends the section to the mirror pass's list
*> (matrix projection x view x the translation by the offsets: the shim's vertex shader mirrors) when the list has room, the section
*> reaches above the plane, its centre lies within VB-MIRROR-REACH blocks of the eye (level distance) and the mirror image of its box
*> (18 blocks wide) is inside the four side planes of the view.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CLVIBRANT.
 01 WS-CX                  FLOAT-LONG.
 01 WS-CY                  FLOAT-LONG.
 01 WS-CZ                  FLOAT-LONG.
 01 WS-SUM                 FLOAT-LONG.
 01 WS-FZERO               FLOAT-LONG VALUE 0.
 01 WS-P                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SLOT                 BINARY-LONG.
 01 L-OFF-X                FLOAT-LONG.
 01 L-OFF-Y                FLOAT-LONG.
 01 L-OFF-Z                FLOAT-LONG.
 01 L-OP                   BINARY-LONG.
 01 L-TR                   BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SLOT L-OFF-X L-OFF-Y L-OFF-Z L-OP L-TR.
     COMPUTE WS-CX = L-OFF-X + 8
     COMPUTE WS-CY = 2 * RL-MR-DY - L-OFF-Y - 8
     COMPUTE WS-CZ = L-OFF-Z + 8
     IF RL-MR-COUNT >= CL-MAX-SHADOW-DRAWS OR L-OFF-Y + 16 <= RL-MR-DY OR WS-CX * WS-CX + WS-CZ * WS-CZ > VB-MIRROR-REACH * VB-MIRROR-REACH
         GOBACK
     END-IF
     PERFORM VARYING WS-P FROM 1 BY 1 UNTIL WS-P > 4
         COMPUTE WS-SUM = RL-CULL-PLANE(WS-P * 3 - 2) * WS-CX + RL-CULL-PLANE(WS-P * 3 - 1) * WS-CY + RL-CULL-PLANE(WS-P * 3) * WS-CZ
             + RL-MR-PAD(WS-P)
         IF WS-SUM < WS-FZERO
             GOBACK
         END-IF
     END-PERFORM
     ADD 1 TO RL-MR-COUNT
     MOVE RL-MR-COUNT TO WS-N
     MOVE L-SLOT TO RL-MR-SLOT(WS-N)
     MOVE L-OP TO RL-MR-OP(WS-N)
     MOVE L-TR TO RL-MR-TR(WS-N)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
         MOVE RL-MR-PVS(WS-I) TO RL-MR-MATRIX(WS-N, WS-I)
     END-PERFORM
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 4
         COMPUTE RL-MR-MATRIX(WS-N, 12 + WS-R) = RL-MR-PV(WS-R) * L-OFF-X + RL-MR-PV(4 + WS-R) * L-OFF-Y
             + RL-MR-PV(8 + WS-R) * L-OFF-Z + RL-MR-PV(12 + WS-R)
     END-PERFORM
     GOBACK.
 END PROGRAM MIRROR-SECTION.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MIRROR-SUBMIT.
*> USING CLIENT-STATE, inside a frame before its HDR pass, while RL-MR-ON is 1: the mirror pass (cc_vk_mirror, cleared to the frame's
*> clear colour). In the order of the frame's draw list: its first draws with the UI pipeline (the sky's bodies); the opaque meshes of
*> the pass's own sections; the list's draws up to its first fog record; the translucent meshes of the pass's own sections; the rest
*> of the list (the clouds between their fog records, the ground items, the weather, the particles) up to the hand's depth clear or
*> the UI mesh. Left out of the list's draws: the section meshes (the pass has its own), the glint and crumbling pipelines (the pass
*> has none), the target highlight and the hitboxes. The fog of the frame is set again at the end.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-PART                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     CALL STATIC "cc_vk_mirror" USING BY REFERENCE RL-CLEAR(1)
     MOVE 1 TO WS-I
     PERFORM UNTIL WS-I > RL-DRAW-COUNT OR RL-D-PIPELINE(WS-I) NOT = CC-PIPE-UI OR RL-D-SLOT(WS-I) < MESH-SLOT-BASE
         CALL STATIC "cc_vk_draw" USING BY VALUE RL-D-SLOT(WS-I) BY VALUE RL-D-PIPELINE(WS-I)
             BY VALUE RL-D-TEX(WS-I) BY REFERENCE RL-D-MATRIX(WS-I, 1)
         ADD 1 TO WS-I
     END-PERFORM
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > RL-MR-COUNT
         IF RL-MR-OP(WS-N) > 0
             CALL STATIC "cc_vk_draw" USING BY VALUE RL-MR-SLOT(WS-N) BY VALUE CC-PIPE-OPAQUE-CULL
                 BY VALUE CC-TEX-BLOCKS BY REFERENCE RL-MR-MATRIX(WS-N, 1)
         END-IF
     END-PERFORM
*>   Part 1: the list up to its first fog record; part 2: from there on, after the pass's translucent sections.
     PERFORM VARYING WS-PART FROM 1 BY 1 UNTIL WS-PART > 2
         PERFORM UNTIL WS-I > RL-DRAW-COUNT OR RL-D-SLOT(WS-I) = -1 OR RL-D-SLOT(WS-I) = MESH-SLOT-UI OR (WS-PART = 1 AND RL-D-SLOT(WS-I) = -2)
             MOVE RL-D-SLOT(WS-I) TO WS-SLOT
             EVALUATE TRUE
                 WHEN WS-SLOT = -2
                     CALL STATIC "cc_vk_fog" USING BY REFERENCE RL-D-MATRIX(WS-I, 1)
                 WHEN WS-SLOT < MESH-SLOT-ENTITIES OR WS-SLOT = MESH-SLOT-HIGHLIGHT OR WS-SLOT = MESH-SLOT-HITBOX OR RL-D-PIPELINE(WS-I) = CC-PIPE-GLINT OR RL-D-PIPELINE(WS-I) = CC-PIPE-CRUMBLING OR RL-D-PIPELINE(WS-I) = CC-PIPE-UI
                     CONTINUE
*>               The water mask of the boats (CC-0130) is no draw of the mirror pass: the pass has no depth-only pipeline.
                 WHEN RL-D-PIPELINE(WS-I) = CC-PIPE-DEPTH
                     CONTINUE
                 WHEN OTHER
                     CALL STATIC "cc_vk_draw" USING BY VALUE WS-SLOT BY VALUE RL-D-PIPELINE(WS-I)
                         BY VALUE RL-D-TEX(WS-I) BY REFERENCE RL-D-MATRIX(WS-I, 1)
             END-EVALUATE
             ADD 1 TO WS-I
         END-PERFORM
         IF WS-PART = 1
             PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > RL-MR-COUNT
                 IF RL-MR-TR(WS-N) > 0
                     COMPUTE WS-SLOT = RL-MR-SLOT(WS-N) + 1
                     CALL STATIC "cc_vk_draw" USING BY VALUE WS-SLOT BY VALUE CC-PIPE-TRANSLUCENT-CULL
                         BY VALUE CC-TEX-BLOCKS BY REFERENCE RL-MR-MATRIX(WS-N, 1)
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
     CALL STATIC "cc_vk_fog" USING BY REFERENCE RL-FOG(1)
     GOBACK.
 END PROGRAM MIRROR-SUBMIT.
