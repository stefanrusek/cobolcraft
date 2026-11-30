*> The vibrant lighting mode (CC-0071): the direct light of the sun and the moon and its shadow map. The mode is built from recollection,
*> not from a document (FR-001); its constants are the design values of CLVIBRANT.cpy.
*> SHADOW-MATRIX makes the light's matrix: an orthographic projection along the light's direction around the eye, its centre snapped to
*> whole texels of the shadow map so that a world point keeps its texel while the eye moves. VIBRANT-SUN gives the direction and the
*> strength of the direct light from the sun angle of the sky (sky-render.cob). VIBRANT-FRAME, once a frame from RENDER-LIST-BUILD, sets the
*> frame's shadow pass (RL-SH-*) and the mode's part of the parameter block (RL-VB-PARAM). SHADOW-SECTION appends a section's draw to the
*> shadow pass, SHADOW-EYE-DRAW a mesh built eye-relative (the entity figures).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SHADOW-MATRIX.
*> USING direction (3 FLOAT-LONG: the unit vector towards the light), side (3 FLOAT-LONG: a unit vector at right angles to it, the map's
*> first axis; the second is direction x side), eye (3 FLOAT-LONG, world), half extent (FLOAT-LONG, blocks), map size (BINARY-LONG,
*> texels), depth range (FLOAT-LONG, blocks each way), matrix out (16 FLOAT-LONG, column-major), centre out (2 FLOAT-LONG).
*> The matrix takes a point p given from the eye to clip space: x = (p . side - cx) / half, y = (p . second - cy) / half,
*> depth = (range - p . direction) / (2 range), where (cx, cy) is the centre: with texel = 2 half / size, floor(eye . axis / texel) x texel
*> - eye . axis for each axis (0 down to minus one texel).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SECOND              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-TEXEL               FLOAT-LONG.
 01 WS-ALONG               FLOAT-LONG.
 01 WS-C                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIR-TABLE.
    05 L-DIR               FLOAT-LONG OCCURS 3 TIMES.
 01 L-SIDE-TABLE.
    05 L-SIDE              FLOAT-LONG OCCURS 3 TIMES.
 01 L-EYE-TABLE.
    05 L-EYE               FLOAT-LONG OCCURS 3 TIMES.
 01 L-HALF                 FLOAT-LONG.
 01 L-SIZE                 BINARY-LONG.
 01 L-DEPTH                FLOAT-LONG.
 01 L-OUT-TABLE.
    05 L-OUT               FLOAT-LONG OCCURS 16 TIMES.
 01 L-CENTRE-TABLE.
    05 L-CENTRE            FLOAT-LONG OCCURS 2 TIMES.
 PROCEDURE DIVISION USING L-DIR-TABLE L-SIDE-TABLE L-EYE-TABLE L-HALF L-SIZE L-DEPTH L-OUT-TABLE L-CENTRE-TABLE.
     COMPUTE WS-SECOND(1) = L-DIR(2) * L-SIDE(3) - L-DIR(3) * L-SIDE(2)
     COMPUTE WS-SECOND(2) = L-DIR(3) * L-SIDE(1) - L-DIR(1) * L-SIDE(3)
     COMPUTE WS-SECOND(3) = L-DIR(1) * L-SIDE(2) - L-DIR(2) * L-SIDE(1)
     COMPUTE WS-TEXEL = 2 * L-HALF / L-SIZE
     COMPUTE WS-ALONG = L-EYE(1) * L-SIDE(1) + L-EYE(2) * L-SIDE(2) + L-EYE(3) * L-SIDE(3)
     COMPUTE L-CENTRE(1) = FUNCTION INTEGER(WS-ALONG / WS-TEXEL) * WS-TEXEL - WS-ALONG
     COMPUTE WS-ALONG = L-EYE(1) * WS-SECOND(1) + L-EYE(2) * WS-SECOND(2) + L-EYE(3) * WS-SECOND(3)
     COMPUTE L-CENTRE(2) = FUNCTION INTEGER(WS-ALONG / WS-TEXEL) * WS-TEXEL - WS-ALONG
     PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
         COMPUTE L-OUT(WS-C * 4 - 3) = L-SIDE(WS-C) / L-HALF
         COMPUTE L-OUT(WS-C * 4 - 2) = WS-SECOND(WS-C) / L-HALF
         COMPUTE L-OUT(WS-C * 4 - 1) = 0 - L-DIR(WS-C) / (2 * L-DEPTH)
         MOVE 0 TO L-OUT(WS-C * 4)
     END-PERFORM
     COMPUTE L-OUT(13) = 0 - L-CENTRE(1) / L-HALF
     COMPUTE L-OUT(14) = 0 - L-CENTRE(2) / L-HALF
     MOVE 0.5 TO L-OUT(15)
     MOVE 1 TO L-OUT(16)
     GOBACK.
 END PROGRAM SHADOW-MATRIX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. VIBRANT-SUN.
*> USING CLIENT-STATE (SKY-ANGLES run), direction out (3 FLOAT-LONG), strength out (FLOAT-LONG, 0 to 1): the sun at the angle SK-SUN-ANGLE
*> is at (-sin, cos, 0) (the rotation of the sun's quad, SKY-MATRIX: it turns about the world's Z axis); while it is below the horizon the
*> light is the moon, opposite, with the moon's strength. The strength fades with the sine of the elevation between VB-FADE-LOW and
*> VB-FADE-HIGH and is scaled by 1 - the rain level (SK-BODY-ALPHA).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLVIBRANT.
 01 WS-RAD                 FLOAT-LONG.
 01 WS-BODY                FLOAT-LONG.
 01 WS-FADE                FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-DIR-TABLE.
    05 L-DIR               FLOAT-LONG OCCURS 3 TIMES.
 01 L-STRENGTH             FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-DIR-TABLE L-STRENGTH.
     COMPUTE WS-RAD = SK-SUN-ANGLE * FUNCTION PI / 180
     COMPUTE L-DIR(1) = 0 - FUNCTION SIN(WS-RAD)
     COMPUTE L-DIR(2) = FUNCTION COS(WS-RAD)
     MOVE 0 TO L-DIR(3)
     MOVE 1 TO WS-BODY
     IF L-DIR(2) < 0
         COMPUTE L-DIR(1) = 0 - L-DIR(1)
         COMPUTE L-DIR(2) = 0 - L-DIR(2)
         MOVE VB-MOON-STRENGTH TO WS-BODY
     END-IF
     COMPUTE WS-FADE = (L-DIR(2) - VB-FADE-LOW) / (VB-FADE-HIGH - VB-FADE-LOW)
     COMPUTE WS-FADE = FUNCTION MAX(0, FUNCTION MIN(1, WS-FADE))
     COMPUTE L-STRENGTH = WS-FADE * WS-BODY * SK-BODY-ALPHA
     GOBACK.
 END PROGRAM VIBRANT-SUN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. VIBRANT-FRAME.
*> USING CLIENT-STATE, world shown (BINARY-LONG, 1 = the world is drawn this frame), projection x view (16 FLOAT-LONG, column-major), eye
*> (3 FLOAT-LONG, world): empties the frame's shadow pass and the mode's parameters; in the vibrant mode, with the world shown in a
*> dimension with sky light, sets the parameters (RL-VB-PARAM, the floats of the parameter block, 1 the first):
*>   5 = 1 (the mode's shading is on), 6 the direct light's strength, 7 the gain of the cosine; 9 to 11 the direction towards the light and 12 the constant depth
*>   bias; 13 to 15 the ambient part (level x tint), 16 the edge fade start; 17 to 19 the direct part (level x tint), 20 the depth bias per
*>   slope; 21 to 36 the matrix from the fragment shader's view position to the shadow map's clip space; 37, 38 the sky light range,
*>   39 the largest slope; 41 to 43 the light from below (level x tint);
*> in the vibrant mode in every case (CC-0071, the HDR picture): 45 the exposure and 46 the knee of the tone curve (both 1 with no world
*> shown), and with a world shown 47 the bloom threshold, 48 the bloom strength (between the night's and the day's by the daylight
*> SK-U), 49 the emission's lower level (of 1), 50 its gain, 51 its power.
*> and, when the strength is above 0, the shadow pass (RL-SH-ON 1, RL-SH-LIGHT, RL-SH-CENTRE, RL-SH-DIR).
*> The fragment shader's view position of a point p given from the eye is F p with the rows (row 1 of projection x view) / p00, (row 2) /
*> p11 and row 4 (world.vert); F is a rotation A and a translation t, so the matrix is light x F inverse = light x (A transposed, - A
*> transposed t), and the direction in that space is A x direction.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLVIBRANT.
 COPY CCSHIM.
 01 WS-DIR-TABLE.
    05 WS-DIR              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-SIDE-TABLE.
    05 WS-SIDE             FLOAT-LONG OCCURS 3 TIMES.
 01 WS-LIGHT-TABLE.
    05 WS-LIGHT            FLOAT-LONG OCCURS 16 TIMES.
 01 WS-CENTRE-TABLE.
    05 WS-CENTRE           FLOAT-LONG OCCURS 2 TIMES.
 01 WS-HALF                FLOAT-LONG VALUE VB-SHADOW-HALF.
 01 WS-SIZE                BINARY-LONG VALUE VB-SHADOW-SIZE.
 01 WS-DEPTH               FLOAT-LONG VALUE VB-SHADOW-DEPTH.
 01 WS-STRENGTH            FLOAT-LONG.
 01 WS-A                   FLOAT-LONG OCCURS 9 TIMES.
 01 WS-T                   FLOAT-LONG OCCURS 3 TIMES.
 01 WS-S                   FLOAT-LONG OCCURS 3 TIMES.
 01 WS-DIV                 FLOAT-LONG.
 01 WS-TEXEL-DEPTH         FLOAT-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-WORLD                BINARY-LONG.
 01 L-PV-TABLE.
    05 L-PV                FLOAT-LONG OCCURS 16 TIMES.
 01 L-EYE-TABLE.
    05 L-EYE               FLOAT-LONG OCCURS 3 TIMES.
 PROCEDURE DIVISION USING CLIENT-STATE L-WORLD L-PV-TABLE L-EYE-TABLE.
     MOVE 0 TO RL-SH-ON RL-SH-COUNT RL-SH-STRENGTH
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CC-VK-PARAMS
         MOVE 0 TO RL-VB-PARAM(WS-I)
     END-PERFORM
     IF CL-LIGHT-MODE NOT = CC-LIGHT-VIBRANT
         GOBACK
     END-IF
*>   The way from the HDR target to the window: without a world the identity (exposure 1, knee 1, no bloom).
     MOVE 1 TO RL-VB-PARAM(45) RL-VB-PARAM(46)
     IF L-WORLD NOT = 1
         GOBACK
     END-IF
     MOVE VB-EXPOSURE TO RL-VB-PARAM(45)
     MOVE VB-TONE-KNEE TO RL-VB-PARAM(46)
     MOVE VB-BLOOM-THRESHOLD TO RL-VB-PARAM(47)
     COMPUTE RL-VB-PARAM(48) = VB-BLOOM-NIGHT + (VB-BLOOM-DAY - VB-BLOOM-NIGHT) * SK-U / 1000
     COMPUTE RL-VB-PARAM(49) = VB-EMIT-LOW / 15
     MOVE VB-EMIT-GAIN TO RL-VB-PARAM(50)
     MOVE VB-EMIT-POWER TO RL-VB-PARAM(51)
     IF PL-HAS-SKY NOT = 1
         GOBACK
     END-IF
     COMPUTE RL-VB-PARAM(41) = VB-BOUNCE-LEVEL * VB-BOUNCE-R
     COMPUTE RL-VB-PARAM(42) = VB-BOUNCE-LEVEL * VB-BOUNCE-G
     COMPUTE RL-VB-PARAM(43) = VB-BOUNCE-LEVEL * VB-BOUNCE-B
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE 0 TO WS-SIDE(1) WS-SIDE(2)
     MOVE 1 TO WS-SIDE(3)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE L-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-LIGHT-TABLE WS-CENTRE-TABLE
     MOVE WS-STRENGTH TO RL-SH-STRENGTH
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 16
         MOVE WS-LIGHT(WS-I) TO RL-SH-LIGHT(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         MOVE WS-DIR(WS-I) TO RL-SH-DIR(WS-I)
     END-PERFORM
     MOVE WS-CENTRE(1) TO RL-SH-CENTRE(1)
     MOVE WS-CENTRE(2) TO RL-SH-CENTRE(2)
     IF WS-STRENGTH > 0
         MOVE 1 TO RL-SH-ON
     END-IF
*>   A (row, column) at WS-A((row - 1) x 3 + column) and t: the rows 1, 2 and 4 of projection x view, the first two divided by p00, p11.
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 3
         EVALUATE WS-R
             WHEN 1
                 MOVE RL-PROJ(1) TO WS-DIV
                 MOVE 1 TO WS-I
             WHEN 2
                 MOVE RL-PROJ(6) TO WS-DIV
                 MOVE 2 TO WS-I
             WHEN OTHER
                 MOVE 1 TO WS-DIV
                 MOVE 4 TO WS-I
         END-EVALUATE
         PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
             COMPUTE WS-A((WS-R - 1) * 3 + WS-C) = L-PV((WS-C - 1) * 4 + WS-I) / WS-DIV
         END-PERFORM
         COMPUTE WS-T(WS-R) = L-PV(12 + WS-I) / WS-DIV
     END-PERFORM
     MOVE 1 TO RL-VB-PARAM(5)
     MOVE WS-STRENGTH TO RL-VB-PARAM(6)
     MOVE VB-DIRECT-GAIN TO RL-VB-PARAM(7)
     COMPUTE WS-TEXEL-DEPTH = (2 * WS-HALF / WS-SIZE) / (2 * WS-DEPTH)
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 3
         COMPUTE RL-VB-PARAM(8 + WS-R) = WS-A(WS-R * 3 - 2) * WS-DIR(1) + WS-A(WS-R * 3 - 1) * WS-DIR(2) + WS-A(WS-R * 3) * WS-DIR(3)
     END-PERFORM
     COMPUTE RL-VB-PARAM(12) = VB-BIAS-CONST * WS-TEXEL-DEPTH
     COMPUTE RL-VB-PARAM(13) = VB-AMBIENT-LEVEL * VB-AMBIENT-R
     COMPUTE RL-VB-PARAM(14) = VB-AMBIENT-LEVEL * VB-AMBIENT-G
     COMPUTE RL-VB-PARAM(15) = VB-AMBIENT-LEVEL * VB-AMBIENT-B
     MOVE VB-EDGE-FADE TO RL-VB-PARAM(16)
     IF FUNCTION COS(SK-SUN-ANGLE * FUNCTION PI / 180) < 0
         COMPUTE RL-VB-PARAM(17) = VB-DIRECT-LEVEL * VB-MOON-R
         COMPUTE RL-VB-PARAM(18) = VB-DIRECT-LEVEL * VB-MOON-G
         COMPUTE RL-VB-PARAM(19) = VB-DIRECT-LEVEL * VB-MOON-B
     ELSE
         COMPUTE RL-VB-PARAM(17) = VB-DIRECT-LEVEL * VB-SUN-R
         COMPUTE RL-VB-PARAM(18) = VB-DIRECT-LEVEL * VB-SUN-G
         COMPUTE RL-VB-PARAM(19) = VB-DIRECT-LEVEL * VB-SUN-B
     END-IF
     COMPUTE RL-VB-PARAM(20) = VB-BIAS-SLOPE * WS-TEXEL-DEPTH
*>   Rows 1 to 3 of light x F inverse: the linear part S(row, column) = sum over k of light(row, k) x A(column, k), the translation
*>   light(row, 4) - sum over the columns of S(row, column) x t(column). Row 4 is (0, 0, 0, 1).
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 3
         PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
             COMPUTE WS-S(WS-C) = WS-LIGHT(WS-R) * WS-A(WS-C * 3 - 2) + WS-LIGHT(4 + WS-R) * WS-A(WS-C * 3 - 1)
                 + WS-LIGHT(8 + WS-R) * WS-A(WS-C * 3)
             COMPUTE RL-VB-PARAM(20 + (WS-C - 1) * 4 + WS-R) = WS-S(WS-C)
         END-PERFORM
         COMPUTE RL-VB-PARAM(32 + WS-R) = WS-LIGHT(12 + WS-R) - WS-S(1) * WS-T(1) - WS-S(2) * WS-T(2) - WS-S(3) * WS-T(3)
     END-PERFORM
     MOVE 1 TO RL-VB-PARAM(36)
     COMPUTE RL-VB-PARAM(37) = VB-SKY-LOW / 15
     COMPUTE RL-VB-PARAM(38) = VB-SKY-HIGH / 15
     MOVE VB-BIAS-SLOPE-MAX TO RL-VB-PARAM(39)
     GOBACK.
 END PROGRAM VIBRANT-FRAME.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SHADOW-SECTION.
*> USING CLIENT-STATE, mesh slot (BINARY-LONG), the offsets of the section's lowest corner from the eye (x, y, z: FLOAT-LONG): appends the
*> section's draw to the shadow pass (the block atlas; matrix light x the translation by the offsets) when the section's centre is within
*> the map's half extent plus 14 blocks (half the section's diagonal) of the map's centre along both of the map's axes, and the list has room.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CLVIBRANT.
 COPY CCSHIM.
 01 WS-CLIP                FLOAT-LONG OCCURS 4 TIMES.
 01 WS-REACH               FLOAT-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SLOT                 BINARY-LONG.
 01 L-OFF-X                FLOAT-LONG.
 01 L-OFF-Y                FLOAT-LONG.
 01 L-OFF-Z                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SLOT L-OFF-X L-OFF-Y L-OFF-Z.
     IF RL-SH-COUNT >= CL-MAX-SHADOW-DRAWS
         GOBACK
     END-IF
*>   The centre in clip space: inside while both coordinates are within 1 + 14 / half extent.
     COMPUTE WS-REACH = 1 + 14 / VB-SHADOW-HALF
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 4
         COMPUTE WS-CLIP(WS-R) = RL-SH-LIGHT(WS-R) * L-OFF-X + RL-SH-LIGHT(4 + WS-R) * L-OFF-Y + RL-SH-LIGHT(8 + WS-R) * L-OFF-Z
             + RL-SH-LIGHT(12 + WS-R)
     END-PERFORM
     IF FUNCTION ABS(WS-CLIP(1) + 8 * (RL-SH-LIGHT(1) + RL-SH-LIGHT(5) + RL-SH-LIGHT(9))) > WS-REACH
         GOBACK
     END-IF
     IF FUNCTION ABS(WS-CLIP(2) + 8 * (RL-SH-LIGHT(2) + RL-SH-LIGHT(6) + RL-SH-LIGHT(10))) > WS-REACH
         GOBACK
     END-IF
     ADD 1 TO RL-SH-COUNT
     MOVE L-SLOT TO RL-SH-SLOT(RL-SH-COUNT)
     MOVE CC-TEX-BLOCKS TO RL-SH-TEX(RL-SH-COUNT)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
         MOVE RL-SH-LIGHT(WS-I) TO RL-SH-MATRIX(RL-SH-COUNT, WS-I)
     END-PERFORM
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 4
         MOVE WS-CLIP(WS-R) TO RL-SH-MATRIX(RL-SH-COUNT, 12 + WS-R)
     END-PERFORM
     GOBACK.
 END PROGRAM SHADOW-SECTION.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SHADOW-EYE-DRAW.
*> USING CLIENT-STATE, mesh slot, texture (BINARY-LONG each): appends the draw of a mesh built eye-relative to the shadow pass (the light's
*> matrix as it is) when the frame has a shadow pass and the list has room.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SLOT                 BINARY-LONG.
 01 L-TEX                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SLOT L-TEX.
     IF RL-SH-ON = 0 OR RL-SH-COUNT >= CL-MAX-SHADOW-DRAWS
         GOBACK
     END-IF
     ADD 1 TO RL-SH-COUNT
     MOVE L-SLOT TO RL-SH-SLOT(RL-SH-COUNT)
     MOVE L-TEX TO RL-SH-TEX(RL-SH-COUNT)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 16
         MOVE RL-SH-LIGHT(WS-I) TO RL-SH-MATRIX(RL-SH-COUNT, WS-I)
     END-PERFORM
     GOBACK.
 END PROGRAM SHADOW-EYE-DRAW.
