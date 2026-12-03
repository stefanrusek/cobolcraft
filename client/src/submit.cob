*> Render-list submission (research R4; shim-abi.md §9): SUBMIT-FRAME uploads the atlases marked
*> for upload (texture 0 the block atlas, texture 1 the entity atlas, texture 2 the UI atlas,
*> texture 3 the environment atlas, with repeat wrapping, texture 4 the particle atlas, textures 5 and 6 the item and armour glint, repeat wrapping, mip levels from 8 x 8 up) with cc_vk_texture and the render list's
*> meshes with cc_vk_mesh, then records the draws in render-list order between cc_vk_frame_begin
*> (the clear colour) and cc_vk_frame_end. A minimised window skips the frame.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SUBMIT-FRAME.
*> USING CLIENT-STATE, presented out (1 = the frame was drawn and presented).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CCSHIM.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 01 WS-RC                  BINARY-LONG.
 01 WS-TEX                 BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-UI                  BINARY-LONG VALUE 1.
 01 WS-AIR                 BINARY-LONG VALUE 1.
 01 WS-SCENE               BINARY-LONG VALUE 1.
 01 WS-LAST                BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-WRAP                BINARY-LONG.
 01 WS-HDR-ON              BINARY-LONG.
 01 WS-DAYLIGHT            FLOAT-SHORT.
 01 WS-CLEAR               FLOAT-SHORT OCCURS 4 TIMES.
 01 WS-MIPS                BINARY-LONG.
 01 WS-GU                  FLOAT-LONG.
 01 WS-GV                  FLOAT-LONG.
 01 WS-GLINT-UV            FLOAT-SHORT OCCURS 2 TIMES.
 01 WS-PARAMS.
    05 WS-PARAM            FLOAT-SHORT OCCURS CC-VK-PARAMS TIMES VALUE 0.
 01 WS-MAP                 PIC X(1024).
*> What the light map was made from: the daylight, the lighting mode, the brightness option and the phase of the day timeline (lightmap.cob).
 01 WS-MAP-KEY.
    05 WS-KEY-U            BINARY-LONG.
    05 WS-KEY-MODE         BINARY-LONG.
    05 WS-KEY-GAMMA        BINARY-LONG.
    05 WS-KEY-PHASE        BINARY-LONG.
    05 WS-KEY-ENV          BINARY-LONG.
    05 WS-KEY-FLICKER      FLOAT-LONG.
    05 WS-KEY-NV           FLOAT-LONG.
    05 WS-KEY-BOSS         FLOAT-LONG.
    05 WS-KEY-FLASH        FLOAT-LONG.
 01 WS-MAP-MADE            PIC X(52) VALUE HIGH-VALUES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-PRESENTED            BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-PRESENTED.
     CALL STATIC "cc_stat_phase" USING BY VALUE CC-PHASE-SUBMIT
     MOVE CC-TEX-BLOCKS TO WS-TEX
     IF AT-UPLOAD(1) = 1
         CALL STATIC "cc_vk_texture_ex" USING BY VALUE WS-TEX BY VALUE AT-W BY VALUE AT-H
             BY VALUE AT-ADDR BY VALUE AT-MIPS RETURNING WS-RC
         MOVE 0 TO AT-UPLOAD(1)
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > AN-COUNT
             MOVE 0 TO AN-DIRTY(WS-I)
         END-PERFORM
     END-IF
*>   An animated sprite whose frame changed: just its cell (the whole atlas upload above has it already).
     CALL STATIC "cc_vk_texture_update_begin"
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > AN-COUNT
         IF AN-DIRTY(WS-I) = 1
             MOVE AN-SPRITE(WS-I) TO WS-S
             CALL STATIC "cc_vk_texture_update" USING BY VALUE WS-TEX BY VALUE AT-X(WS-S)
                 BY VALUE AT-Y(WS-S) BY VALUE AN-FRAME-W(WS-I) BY VALUE AN-FRAME-H(WS-I)
                 BY VALUE AN-OUT(WS-I) RETURNING WS-RC
             MOVE 0 TO AN-DIRTY(WS-I)
         END-IF
     END-PERFORM
     CALL STATIC "cc_vk_texture_update_end"
     IF AT-UPLOAD(2) = 1
         MOVE CC-TEX-ENTITIES TO WS-TEX
         CALL STATIC "cc_vk_texture" USING BY VALUE WS-TEX BY VALUE EA-W BY VALUE EA-H
             BY VALUE EA-ADDR RETURNING WS-RC
         MOVE 0 TO AT-UPLOAD(2)
     END-IF
     IF AT-UPLOAD(3) = 1
         MOVE CC-TEX-UI TO WS-TEX
         CALL STATIC "cc_vk_texture" USING BY VALUE WS-TEX BY VALUE UA-W BY VALUE UA-H
             BY VALUE UA-ADDR RETURNING WS-RC
         MOVE 0 TO AT-UPLOAD(3)
     END-IF
     IF AT-UPLOAD(4) = 1
         MOVE CC-TEX-ENVIRONMENT TO WS-TEX
         MOVE CC-WRAP-REPEAT TO WS-WRAP
         CALL STATIC "cc_vk_texture_wrap" USING BY VALUE WS-TEX BY VALUE WS-WRAP RETURNING WS-RC
         CALL STATIC "cc_vk_texture" USING BY VALUE WS-TEX BY VALUE XA-W BY VALUE XA-H
             BY VALUE XA-ADDR RETURNING WS-RC
         MOVE 0 TO AT-UPLOAD(4)
     END-IF
     IF AT-UPLOAD(5) = 1
         MOVE CC-TEX-PARTICLES TO WS-TEX
         CALL STATIC "cc_vk_texture" USING BY VALUE WS-TEX BY VALUE PRA-W BY VALUE PRA-H
             BY VALUE PRA-ADDR RETURNING WS-RC
         MOVE 0 TO AT-UPLOAD(5)
     END-IF
     IF AT-UPLOAD(6) = 1
         MOVE CC-TEX-GLINT TO WS-TEX
         MOVE CC-WRAP-REPEAT TO WS-WRAP
         CALL STATIC "cc_vk_texture_wrap" USING BY VALUE WS-TEX BY VALUE WS-WRAP RETURNING WS-RC
*>       The glint is sampled linearly (the blur flag, 54 section 19.3): a mip chain selects the shim's linear sampler.
         MOVE 1 TO WS-MIPS
         IF GT-ITEM-W >= 8 AND GT-ITEM-H >= 8
             MOVE 4 TO WS-MIPS
         END-IF
         CALL STATIC "cc_vk_texture_ex" USING BY VALUE WS-TEX BY VALUE GT-ITEM-W BY VALUE GT-ITEM-H
             BY VALUE GT-ITEM-ADDR BY VALUE WS-MIPS RETURNING WS-RC
         MOVE 0 TO AT-UPLOAD(6)
     END-IF
     IF AT-UPLOAD(7) = 1
         MOVE CC-TEX-GLINT-ARMOR TO WS-TEX
         MOVE CC-WRAP-REPEAT TO WS-WRAP
         CALL STATIC "cc_vk_texture_wrap" USING BY VALUE WS-TEX BY VALUE WS-WRAP RETURNING WS-RC
         MOVE 1 TO WS-MIPS
         IF GT-ARMOR-W >= 8 AND GT-ARMOR-H >= 8
             MOVE 4 TO WS-MIPS
         END-IF
         CALL STATIC "cc_vk_texture_ex" USING BY VALUE WS-TEX BY VALUE GT-ARMOR-W BY VALUE GT-ARMOR-H
             BY VALUE GT-ARMOR-ADDR BY VALUE WS-MIPS RETURNING WS-RC
         MOVE 0 TO AT-UPLOAD(7)
     END-IF
*>   The water overlay's texture (57-1 section 1.6a): its own texture, repeat wrapping, nearest (no mip chain).
     IF AT-UPLOAD(8) = 1
         MOVE CC-TEX-SCREEN TO WS-TEX
         MOVE CC-WRAP-REPEAT TO WS-WRAP
         CALL STATIC "cc_vk_texture_wrap" USING BY VALUE WS-TEX BY VALUE WS-WRAP RETURNING WS-RC
         CALL STATIC "cc_vk_texture" USING BY VALUE WS-TEX BY VALUE UW-W BY VALUE UW-H
             BY VALUE UW-ADDR RETURNING WS-RC
         MOVE 0 TO AT-UPLOAD(8)
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-UPLOAD-COUNT
         CALL STATIC "cc_vk_mesh" USING BY VALUE RL-U-SLOT(WS-I) BY VALUE RL-U-ADDR(WS-I)
             BY VALUE RL-U-COUNT(WS-I) RETURNING WS-RC
     END-PERFORM
     MOVE 0 TO RL-UPLOAD-COUNT L-PRESENTED
*>   The shared light pipeline (CC-0066): the shader path of the lighting mode (LIT-SHADER-PATH) is the first float of the parameter block; the light map is made again when
*>   what it is made from changed. Both are read by the shim at cc_vk_frame_begin.
     CALL "LIT-SHADER-PATH" USING CLIENT-STATE WS-PARAM(1)
*>   The vibrant mode's part of the block (CC-0071; VIBRANT-FRAME: all zero in the other modes).
     PERFORM VARYING WS-I FROM 3 BY 1 UNTIL WS-I > CC-VK-PARAMS
         MOVE RL-VB-PARAM(WS-I) TO WS-PARAM(WS-I)
     END-PERFORM
     CALL STATIC "cc_vk_params" USING BY REFERENCE WS-PARAMS
     CALL "LIGHTMAP-PHASE" USING CLIENT-STATE WS-KEY-PHASE
     MOVE SK-U TO WS-KEY-U
     MOVE CL-LIGHT-MODE TO WS-KEY-MODE
     MOVE CL-GAMMA TO WS-KEY-GAMMA
     MOVE DX-SKYBOX TO WS-KEY-ENV
     COMPUTE WS-KEY-FLASH = DX-FLASH-OLD + (DX-FLASH - DX-FLASH-OLD) * CL-PARTIAL
     MOVE CL-FLICKER TO WS-KEY-FLICKER
     CALL "LIGHTMAP-NIGHT-VISION" USING CLIENT-STATE WS-KEY-NV
     COMPUTE WS-KEY-BOSS = HX-BB-DARK-O + (HX-BB-DARK - HX-BB-DARK-O) * CL-PARTIAL
     IF WS-MAP-KEY NOT = WS-MAP-MADE
         MOVE WS-MAP-KEY TO WS-MAP-MADE
         CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
         CALL STATIC "cc_vk_lightmap" USING BY REFERENCE WS-MAP RETURNING WS-RC
     END-IF
*>   The float targets of the HDR pass exist only while the mode is vibrant (CC-0071): the shim makes or frees them when this changes.
     MOVE 0 TO WS-HDR-ON
     IF CL-LIGHT-MODE = CC-LIGHT-VIBRANT
         MOVE 1 TO WS-HDR-ON
     END-IF
     CALL STATIC "cc_vk_hdr_targets" USING BY VALUE WS-HDR-ON RETURNING WS-RC
     CALL STATIC "cc_vk_frame_begin" USING BY REFERENCE RL-CLEAR(1) RETURNING WS-RC
     IF WS-RC = 0
*>       The daylight factor scales the sky term of the vertices at draw time (shim-abi section 9).
         COMPUTE WS-DAYLIGHT = SK-U / 1000
         CALL STATIC "cc_vk_daylight" USING BY REFERENCE WS-DAYLIGHT
         CALL STATIC "cc_vk_fog" USING BY REFERENCE RL-FOG(1)
*>       The scrolling of the glint texture (54 section 19.4): the translation of the texture matrix for the frame clock, for the glint draws.
         CALL "GLINT-OFFSET" USING CLIENT-STATE WS-GU WS-GV
         MOVE WS-GU TO WS-GLINT-UV(1)
         MOVE WS-GV TO WS-GLINT-UV(2)
         CALL STATIC "cc_vk_glint_offset" USING BY REFERENCE WS-GLINT-UV(1)
*>       The vibrant mode names the frame's passes (CC-0071; shim-abi section 9): the shadow pass (the sections and figures around the eye
*>       seen from the light, depth only) while the frame has a direct light, then the HDR pass. The other modes name none.
         IF CL-LIGHT-MODE = CC-LIGHT-VIBRANT
             IF RL-SH-ON = 1
                 CALL STATIC "cc_vk_pass_begin" USING BY VALUE CC-PASS-SHADOW BY REFERENCE RL-CLEAR(1)
                 PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-SH-COUNT
                     CALL STATIC "cc_vk_draw" USING BY VALUE RL-SH-SLOT(WS-I) BY VALUE CC-PIPE-DEPTH
                         BY VALUE RL-SH-TEX(WS-I) BY REFERENCE RL-SH-MATRIX(WS-I, 1)
                 END-PERFORM
*>               The second shadow map (shadows beyond the first map's reach).
                 CALL STATIC "cc_vk_shadow_cascade"
                 PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-SH-FAR-COUNT
                     CALL STATIC "cc_vk_draw" USING BY VALUE RL-SH-FAR-SLOT(WS-I) BY VALUE CC-PIPE-DEPTH
                         BY VALUE RL-SH-FAR-TEX(WS-I) BY REFERENCE RL-SH-FAR-MATRIX(WS-I, 1)
                 END-PERFORM
             END-IF
*>           The planar water mirror (mirror.cob): the mirror pass of a frame that has a plane.
             IF RL-MR-ON = 1
                 CALL "MIRROR-SUBMIT" USING CLIENT-STATE
             END-IF
*>           The world and the hand are drawn into the HDR target (CC-0071). The hand stays there: it needs the depth target (its depth
*>           clear) and takes the world's light and tone curve.
             CALL STATIC "cc_vk_pass_begin" USING BY VALUE CC-PASS-HDR BY REFERENCE RL-CLEAR(1)
             MOVE 0 TO WS-UI
*>           The light in the air (cc_vk_volume) while the frame has one (its reach, VIBRANT-FRAME): in place of the hand's depth clear
*>           (it clears the depth itself), or before the bloom chain in a list without a hand.
             IF RL-VB-PARAM(56) > 0
                 MOVE 0 TO WS-AIR
             END-IF
*>           The water reflections (their strength, float 24, VIBRANT-FRAME): the scene copy (cc_vk_scene) runs before the first
*>           translucent section mesh of the list (the opaque world and the figures are drawn by then), once.
             MOVE 1 TO WS-SCENE
             IF RL-VB-PARAM(24) > 0
                 MOVE 0 TO WS-SCENE
             END-IF
         END-IF
*>       The UI of the vibrant mode (from the UI mesh's draw, or from the water overlay's draw before it (CC-0146: the overlay is laid over
*>       the finished picture), to the end of the list) is drawn in the final pass, over the tone-mapped
*>       picture: before it (or at the end of a list without a UI draw: the comparison pictures) come the bloom chain (when the frame has
*>       a bloom strength), then the final pass and the HDR target into it.
         COMPUTE WS-LAST = RL-DRAW-COUNT + 1
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-LAST
             MOVE MESH-SLOT-UI TO WS-SLOT
             IF WS-I <= RL-DRAW-COUNT
                 MOVE RL-D-SLOT(WS-I) TO WS-SLOT
             END-IF
             IF CL-LIGHT-MODE = CC-LIGHT-VIBRANT AND WS-UI = 0 AND (WS-SLOT = MESH-SLOT-UI OR WS-SLOT = MESH-SLOT-HAND-WATER)
                 MOVE 1 TO WS-UI
                 IF WS-AIR = 0
                     MOVE 1 TO WS-AIR
                     CALL STATIC "cc_vk_volume"
                 END-IF
                 IF RL-VB-PARAM(48) > 0
                     CALL STATIC "cc_vk_bloom"
                 END-IF
                 CALL STATIC "cc_vk_pass_begin" USING BY VALUE CC-PASS-FINAL BY REFERENCE RL-CLEAR(1)
                 CALL STATIC "cc_vk_fullscreen" USING BY VALUE CC-SOURCE-HDR
             END-IF
             IF WS-SCENE = 0 AND WS-I <= RL-DRAW-COUNT
                 IF RL-D-PIPELINE(WS-I) = CC-PIPE-TRANSLUCENT-CULL AND RL-D-SLOT(WS-I) >= MESH-SLOT-BASE AND RL-D-SLOT(WS-I) < MESH-SLOT-ENTITIES
                     MOVE 1 TO WS-SCENE
                     CALL STATIC "cc_vk_scene"
                 END-IF
             END-IF
*>           Slot -1 is a depth clear, slot -2 sets the fog of the draws that follow from the record's first 13 matrix floats (the clouds' fog range).
             EVALUATE TRUE
                 WHEN WS-I > RL-DRAW-COUNT
                     CONTINUE
                 WHEN RL-D-SLOT(WS-I) = -1 AND WS-AIR = 0
                     MOVE 1 TO WS-AIR
                     CALL STATIC "cc_vk_volume"
                 WHEN RL-D-SLOT(WS-I) = -1
                     CALL STATIC "cc_vk_clear_depth"
                 WHEN RL-D-SLOT(WS-I) = -2
                     CALL STATIC "cc_vk_fog" USING BY REFERENCE RL-D-MATRIX(WS-I, 1)
                 WHEN OTHER
                     CALL STATIC "cc_vk_draw" USING BY VALUE RL-D-SLOT(WS-I) BY VALUE RL-D-PIPELINE(WS-I)
                         BY VALUE RL-D-TEX(WS-I) BY REFERENCE RL-D-MATRIX(WS-I, 1)
             END-EVALUATE
         END-PERFORM
*>       A scene copy the frame did not run (no translucent section in the list) is not owed by the next frame.
         MOVE 1 TO WS-SCENE
         CALL STATIC "cc_vk_frame_end"
         MOVE 1 TO L-PRESENTED
     END-IF
     GOBACK.
 END PROGRAM SUBMIT-FRAME.
