*> Entities, items and the hand through the light map (CC-0067 FR-006; 12 sections 1.9 and 6.10, 34-1 section 6: an entity's light coordinate is the
*> block and sky light of the cell of its light probe, and its vertices are multiplied by the light map at that coordinate).
*> The programs that draw them work with one scalar light per figure and write brightness = shade x light on every vertex. In the beta mode that scalar
*> was max(sky x daylight, block) / 15 and nothing here changed it; since CC-0069 the beta mode is the vanilla mode without the smooth lighting, so in every
*> mode LIGHT-MARK replaces the scalar by a mark,
*> 1024 + (block + 16 x sky) / 256, far above any brightness written without it (at most 1), and remembers the two light levels; a vertex written with
*> the mark has a brightness of 16 or more (the least shade any of them writes is 0.1: 102) and a sky term of 0. LIT-FLUSH turns the marked vertices written since the mark into lit vertices
*> (shim-abi section 9): brightness block x 16 + 256 x sky x 16, sky term -(1 + shade + 256 x 255) with shade = brightness / mark in 255ths, which
*> the world shaders draw as shade x the light map. A vertex that was not written with the mark (a full bright layer: brightness 1) stays as it is.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-MARK.
*> USING CLIENT-STATE, sky light, block light (BINARY-LONG, 0 to 15), light (FLOAT-LONG, in: the scalar light; out: the mark). The vertices of the mark before are finished first.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SKY                  BINARY-LONG.
 01 L-BLOCK                BINARY-LONG.
 01 L-LIGHT                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SKY L-BLOCK L-LIGHT.
     CALL "LIT-FLUSH" USING CLIENT-STATE
     COMPUTE CL-LIT-SKY = FUNCTION MAX(0, FUNCTION MIN(15, L-SKY))
     COMPUTE CL-LIT-BLOCK = FUNCTION MAX(0, FUNCTION MIN(15, L-BLOCK))
     COMPUTE L-LIGHT = 1024 + (CL-LIT-BLOCK + 16 * CL-LIT-SKY) / 256
     GOBACK.
 END PROGRAM LIGHT-MARK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIT-FLUSH.
*> USING CLIENT-STATE: the marked vertices of the entity mesh and of the ground item mesh written since the last LIGHT-MARK become lit vertices of
*> its light; the next mark starts at the present counts.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 01 WS-FROM                BINARY-LONG.
 01 WS-MARK                FLOAT-LONG.
 01 WS-LEVELS              FLOAT-SHORT.
 01 WS-SHADE               BINARY-LONG.
 01 WS-LAST-B              FLOAT-SHORT.
 01 WS-LAST-SKY            FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     COMPUTE WS-MARK = 1024 + (CL-LIT-BLOCK + 16 * CL-LIT-SKY) / 256
     COMPUTE WS-LEVELS = CL-LIT-BLOCK * 16 + 256 * CL-LIT-SKY * 16
     MOVE -1 TO WS-LAST-B
     COMPUTE WS-FROM = CL-LIT-EN + 1
     PERFORM VARYING WS-I FROM WS-FROM BY 1 UNTIL WS-I > RL-EN-COUNT OR WS-I > CL-MAX-ENTITY-VERTICES
         IF RL-EN-SKY(WS-I) = 0 AND RL-EN-B(WS-I) >= 16
*>           The vertices of a face have one brightness: the sky term of the brightness before is kept.
             IF RL-EN-B(WS-I) NOT = WS-LAST-B
                 MOVE RL-EN-B(WS-I) TO WS-LAST-B
                 COMPUTE WS-SHADE ROUNDED = FUNCTION MIN(1, WS-LAST-B / WS-MARK) * 255
                 COMPUTE WS-LAST-SKY = 0 - 65281 - WS-SHADE
             END-IF
             MOVE WS-LAST-SKY TO RL-EN-SKY(WS-I)
             MOVE WS-LEVELS TO RL-EN-B(WS-I)
         END-IF
     END-PERFORM
     MOVE RL-EN-COUNT TO CL-LIT-EN
     COMPUTE WS-FROM = CL-LIT-GI + 1
     PERFORM VARYING WS-I FROM WS-FROM BY 1 UNTIL WS-I > RL-GI-COUNT OR WS-I > CL-MAX-GI-VERTICES
         IF RL-GI-SKY(WS-I) = 0 AND RL-GI-B(WS-I) >= 16
*>           The vertices of a face have one brightness: the sky term of the brightness before is kept.
             IF RL-GI-B(WS-I) NOT = WS-LAST-B
                 MOVE RL-GI-B(WS-I) TO WS-LAST-B
                 COMPUTE WS-SHADE ROUNDED = FUNCTION MIN(1, WS-LAST-B / WS-MARK) * 255
                 COMPUTE WS-LAST-SKY = 0 - 65281 - WS-SHADE
             END-IF
             MOVE WS-LAST-SKY TO RL-GI-SKY(WS-I)
             MOVE WS-LEVELS TO RL-GI-B(WS-I)
         END-IF
     END-PERFORM
     MOVE RL-GI-COUNT TO CL-LIT-GI
     GOBACK.
 END PROGRAM LIT-FLUSH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIT-FLUSH-HAND.
*> USING CLIENT-STATE: the marked vertices of the hand mesh and of the arm mesh, wherever they are (the hand mesh is kept between frames and built again
*> only when its key changes), become lit vertices of the light of the last LIGHT-MARK: HAND-MESH marks the light at the eye before it builds.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 01 WS-MARK                FLOAT-LONG.
 01 WS-LEVELS              FLOAT-SHORT.
 01 WS-SHADE               BINARY-LONG.
 01 WS-LAST-B              FLOAT-SHORT.
 01 WS-LAST-SKY            FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     COMPUTE WS-MARK = 1024 + (CL-LIT-BLOCK + 16 * CL-LIT-SKY) / 256
     COMPUTE WS-LEVELS = CL-LIT-BLOCK * 16 + 256 * CL-LIT-SKY * 16
     MOVE -1 TO WS-LAST-B
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-HAND-COUNT
         IF RL-HAND-SKY(WS-I) = 0 AND RL-HAND-B(WS-I) >= 16
*>           The vertices of a face have one brightness: the sky term of the brightness before is kept.
             IF RL-HAND-B(WS-I) NOT = WS-LAST-B
                 MOVE RL-HAND-B(WS-I) TO WS-LAST-B
                 COMPUTE WS-SHADE ROUNDED = FUNCTION MIN(1, WS-LAST-B / WS-MARK) * 255
                 COMPUTE WS-LAST-SKY = 0 - 65281 - WS-SHADE
             END-IF
             MOVE WS-LAST-SKY TO RL-HAND-SKY(WS-I)
             MOVE WS-LEVELS TO RL-HAND-B(WS-I)
         END-IF
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-HA-COUNT
         IF RL-HA-SKY(WS-I) = 0 AND RL-HA-B(WS-I) >= 16
*>           The vertices of a face have one brightness: the sky term of the brightness before is kept.
             IF RL-HA-B(WS-I) NOT = WS-LAST-B
                 MOVE RL-HA-B(WS-I) TO WS-LAST-B
                 COMPUTE WS-SHADE ROUNDED = FUNCTION MIN(1, WS-LAST-B / WS-MARK) * 255
                 COMPUTE WS-LAST-SKY = 0 - 65281 - WS-SHADE
             END-IF
             MOVE WS-LAST-SKY TO RL-HA-SKY(WS-I)
             MOVE WS-LEVELS TO RL-HA-B(WS-I)
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM LIT-FLUSH-HAND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIT-SHADER-PATH.
*> USING CLIENT-STATE, path out (FLOAT-SHORT): the first float of the parameter block (shim-abi section 9: below 0.5 the world shaders combine a lit
*> vertex without the light map, else through it). The beta mode draws through the light map as the vanilla mode does (CC-0069): 1; the other modes
*> their number.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-PATH                 FLOAT-SHORT.
 PROCEDURE DIVISION USING CLIENT-STATE L-PATH.
     MOVE CL-LIGHT-MODE TO L-PATH
     IF CL-LIGHT-MODE = 0
         MOVE 1 TO L-PATH
     END-IF
     GOBACK.
 END PROGRAM LIT-SHADER-PATH.
