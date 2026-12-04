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
*> texels), depth range (FLOAT-LONG, blocks each way), matrix out (16 FLOAT-LONG, column-major), centre out (2 FLOAT-LONG), the half
*> extent along the second axis (FLOAT-LONG, blocks), the shift of the second axis's grid (FLOAT-LONG, blocks).
*> The matrix takes a point p given from the eye to clip space: x = (p . side - cx) / half, y = (p . second - cy) / second half,
*> depth = (range - p . direction) / (2 range), where (cx, cy) is the centre: with texel = 2 half / size (of each axis),
*> floor(a / texel) x texel - a for each axis (0 down to minus one texel), a being eye . side on the first axis and eye . second + the
*> shift on the second: the second axis's texel boundaries are the points with p . second + shift a whole number of texels.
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
 01 L-HALF2                FLOAT-LONG.
 01 L-SHIFT                FLOAT-LONG.
 PROCEDURE DIVISION USING L-DIR-TABLE L-SIDE-TABLE L-EYE-TABLE L-HALF L-SIZE L-DEPTH L-OUT-TABLE L-CENTRE-TABLE L-HALF2 L-SHIFT.
     COMPUTE WS-SECOND(1) = L-DIR(2) * L-SIDE(3) - L-DIR(3) * L-SIDE(2)
     COMPUTE WS-SECOND(2) = L-DIR(3) * L-SIDE(1) - L-DIR(1) * L-SIDE(3)
     COMPUTE WS-SECOND(3) = L-DIR(1) * L-SIDE(2) - L-DIR(2) * L-SIDE(1)
     COMPUTE WS-TEXEL = 2 * L-HALF / L-SIZE
     COMPUTE WS-ALONG = L-EYE(1) * L-SIDE(1) + L-EYE(2) * L-SIDE(2) + L-EYE(3) * L-SIDE(3)
     COMPUTE L-CENTRE(1) = FUNCTION INTEGER(WS-ALONG / WS-TEXEL) * WS-TEXEL - WS-ALONG
     COMPUTE WS-TEXEL = 2 * L-HALF2 / L-SIZE
     COMPUTE WS-ALONG = L-EYE(1) * WS-SECOND(1) + L-EYE(2) * WS-SECOND(2) + L-EYE(3) * WS-SECOND(3) + L-SHIFT
     COMPUTE L-CENTRE(2) = FUNCTION INTEGER(WS-ALONG / WS-TEXEL) * WS-TEXEL - WS-ALONG
     PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
         COMPUTE L-OUT(WS-C * 4 - 3) = L-SIDE(WS-C) / L-HALF
         COMPUTE L-OUT(WS-C * 4 - 2) = WS-SECOND(WS-C) / L-HALF2
         COMPUTE L-OUT(WS-C * 4 - 1) = 0 - L-DIR(WS-C) / (2 * L-DEPTH)
         MOVE 0 TO L-OUT(WS-C * 4)
     END-PERFORM
     COMPUTE L-OUT(13) = 0 - L-CENTRE(1) / L-HALF
     COMPUTE L-OUT(14) = 0 - L-CENTRE(2) / L-HALF2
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
 PROGRAM-ID. VIBRANT-TONE.
*> USING CLIENT-STATE (SKY-ANGLES run), strength (FLOAT-LONG, of VIBRANT-SUN), tone out (8 FLOAT-LONG): 1 to 3 the direct part (level x
*> tint x strength; the sun's tint by its elevation sine s: the horizon tint at 0, gold at VB-WARM-LOW, the noon tint from VB-WARM-HIGH;
*> the moon's tint while the sun is below the horizon), 4 to 6 the ambient part (level x tint: the day's with the sun up, the night's
*> with it down, each towards the twilight level and tint by max(0, 1 - |s| / VB-TWILIGHT-SPAN)), 7 the gain of the cosine (VB-DIRECT-GAIN / max(|s|, VB-GAIN-FLOOR)), 8 the strength of the light
*> in the air (VB-AIR-NOON + (VB-AIR-LOW - VB-AIR-NOON) x (1 - |s|) squared, times VB-AIR-MOON for the moon).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLVIBRANT.
 01 WS-S                   FLOAT-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-T                   FLOAT-LONG.
 01 WS-LEVEL               FLOAT-LONG.
 01 WS-TINT                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-BASE                FLOAT-LONG OCCURS 4 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-STRENGTH             FLOAT-LONG.
 01 L-TONE-TABLE.
    05 L-TONE              FLOAT-LONG OCCURS 8 TIMES.
 PROCEDURE DIVISION USING CLIENT-STATE L-STRENGTH L-TONE-TABLE.
     COMPUTE WS-S = FUNCTION COS(SK-SUN-ANGLE * FUNCTION PI / 180)
     COMPUTE L-TONE(8) = VB-AIR-NOON + (VB-AIR-LOW - VB-AIR-NOON) * (1 - FUNCTION ABS(WS-S)) ** 2
     EVALUATE TRUE
         WHEN WS-S < 0
             MOVE VB-MOON-R TO WS-TINT(1)
             MOVE VB-MOON-G TO WS-TINT(2)
             MOVE VB-MOON-B TO WS-TINT(3)
             COMPUTE L-TONE(8) = L-TONE(8) * VB-AIR-MOON
         WHEN WS-S < VB-WARM-LOW
             COMPUTE WS-F = WS-S / VB-WARM-LOW
             COMPUTE WS-TINT(1) = VB-HORIZON-R + (VB-GOLD-R - VB-HORIZON-R) * WS-F
             COMPUTE WS-TINT(2) = VB-HORIZON-G + (VB-GOLD-G - VB-HORIZON-G) * WS-F
             COMPUTE WS-TINT(3) = VB-HORIZON-B + (VB-GOLD-B - VB-HORIZON-B) * WS-F
         WHEN OTHER
             COMPUTE WS-F = FUNCTION MIN(1, (WS-S - VB-WARM-LOW) / (VB-WARM-HIGH - VB-WARM-LOW))
             COMPUTE WS-TINT(1) = VB-GOLD-R + (VB-SUN-R - VB-GOLD-R) * WS-F
             COMPUTE WS-TINT(2) = VB-GOLD-G + (VB-SUN-G - VB-GOLD-G) * WS-F
             COMPUTE WS-TINT(3) = VB-GOLD-B + (VB-SUN-B - VB-GOLD-B) * WS-F
     END-EVALUATE
     COMPUTE L-TONE(1) = VB-DIRECT-LEVEL * WS-TINT(1) * L-STRENGTH
     COMPUTE L-TONE(2) = VB-DIRECT-LEVEL * WS-TINT(2) * L-STRENGTH
     COMPUTE L-TONE(3) = VB-DIRECT-LEVEL * WS-TINT(3) * L-STRENGTH
     COMPUTE WS-T = FUNCTION MAX(0, 1 - FUNCTION ABS(WS-S) / VB-TWILIGHT-SPAN)
     IF WS-S < 0
         MOVE VB-NIGHT-LEVEL TO WS-BASE(4)
         MOVE VB-NIGHT-R TO WS-BASE(1)
         MOVE VB-NIGHT-G TO WS-BASE(2)
         MOVE VB-NIGHT-B TO WS-BASE(3)
     ELSE
         MOVE VB-AMBIENT-LEVEL TO WS-BASE(4)
         MOVE VB-AMBIENT-R TO WS-BASE(1)
         MOVE VB-AMBIENT-G TO WS-BASE(2)
         MOVE VB-AMBIENT-B TO WS-BASE(3)
     END-IF
     COMPUTE WS-LEVEL = WS-BASE(4) + (VB-TWILIGHT-LEVEL - WS-BASE(4)) * WS-T
     COMPUTE L-TONE(4) = WS-LEVEL * (WS-BASE(1) + (VB-TWILIGHT-R - WS-BASE(1)) * WS-T)
     COMPUTE L-TONE(5) = WS-LEVEL * (WS-BASE(2) + (VB-TWILIGHT-G - WS-BASE(2)) * WS-T)
     COMPUTE L-TONE(6) = WS-LEVEL * (WS-BASE(3) + (VB-TWILIGHT-B - WS-BASE(3)) * WS-T)
     COMPUTE L-TONE(7) = VB-DIRECT-GAIN / FUNCTION MAX(FUNCTION ABS(WS-S), VB-GAIN-FLOOR)
     GOBACK.
 END PROGRAM VIBRANT-TONE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. VIBRANT-FRAME.
*> USING CLIENT-STATE, world shown (BINARY-LONG, 1 = the world is drawn this frame), projection x view (16 FLOAT-LONG, column-major), eye
*> (3 FLOAT-LONG, world): empties the frame's shadow pass and the mode's parameters; in the vibrant mode, with the world shown in a
*> dimension with sky light, sets the parameters (RL-VB-PARAM, the floats of the parameter block, 1 the first):
*>   3, 4 and 8 the second shadow map's place against the first (clip x and y of the first x float 8 + floats 3 and 4);
*>   5 = 1 (the mode's shading is on), 6 = 1 (the weight of the mode's sky part; the direct light's strength is in 17 to 19), 7 the gain of the cosine (VIBRANT-TONE); 9 to 11 the direction towards the light and 12 the constant depth
*>   bias; 13 to 15 the ambient part (level x tint), 16 the edge fade start; 17 to 19 the direct part (level x tint), 20 the factor on the
*>   depth of the face's own plane in the shadow test; 21 to 36 the matrix from the fragment shader's view position to the shadow map's clip space; 37, 38 the sky light range,
*>   39 the plane's largest depth change a texel (texels), 40 the sky light level (of 1) from which the direct light inside the map is full; 41 to 43 the light from
*>   below (level x tint);
*> in the vibrant mode in every case (CC-0071, the HDR picture): 45 the exposure and 46 the knee of the tone curve (both 1 with no world
*> shown), and with a world shown 47 the bloom threshold, 48 the bloom strength (between the night's and the day's by the daylight
*> SK-U), 49 the emission's lower level (of 1), 50 its gain, 51 its power, 52 the saturation (added to 1).
*> and, when the strength is above 0, the shadow pass (RL-SH-ON 1, RL-SH-LIGHT, RL-SH-CENTRE, RL-SH-DIR) and the light in the air
*> (cc_vk_volume, fullscreen.frag kind 6): 44 the share a wholly lit way keeps, 53 its strength (VIBRANT-TONE), 54 the forward weight, 55 the haze density (x min(1, strength
*> x VB-HAZE-FADE)), 56 the reach of the march, 57 and 58 the projection's focal terms, 59 and 60 the projection's depth terms (view
*> depth = float 60 / (depth + float 59)), 61 to 63 the haze colour (the frame's fog colour), 64 the haze's reach.
*> The shadow stands still (CC-0071, eighth stage). The light turns about the world's Z axis, so the map's second axis is (the light's
*> height, - its x, 0) and a point's place along it is height x (x - (y - plane) x light x / height) for any plane. The map's half
*> extent along that axis is VB-SHADOW-HALF x stretch x the light's height: a texel is then a fixed part of a block (1/16 x stretch) of
*> level ground along X whatever the sun's angle, and with the grid's shift plane x light x its boundaries stand still on the ground at
*> the height `plane` while the sun moves. The stretch is a power of VB-SHADOW-STRETCH (it stops growing at VB-SHADOW-STRETCH-MAX) chosen so
*> that stretch x height is within a square root of VB-SHADOW-STRETCH of 1 (the map covers about as much as a square one). The plane
*> (RL-SH-PLANE) is the height of the player's feet when they last stood on the ground.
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
 01 WS-FAR-HALF            FLOAT-LONG VALUE VB-SHADOW-FAR-HALF.
 01 WS-FAR-CENTRE-TABLE.
    05 WS-FAR-CENTRE       FLOAT-LONG OCCURS 2 TIMES.
 01 WS-STRETCH             FLOAT-LONG.
 01 WS-ROOT                FLOAT-LONG.
 01 WS-HALF2               FLOAT-LONG.
 01 WS-FAR-HALF2           FLOAT-LONG.
 01 WS-SHIFT               FLOAT-LONG.
 01 WS-SIZE                BINARY-LONG VALUE VB-SHADOW-SIZE.
 01 WS-DEPTH               FLOAT-LONG VALUE VB-SHADOW-DEPTH.
 01 WS-STRENGTH            FLOAT-LONG.
 01 WS-TONE-TABLE.
    05 WS-TONE             FLOAT-LONG OCCURS 8 TIMES.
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
     MOVE 0 TO RL-SH-ON RL-SH-COUNT RL-SH-STRENGTH RL-SH-FAR-COUNT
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
     MOVE VB-SATURATION TO RL-VB-PARAM(52)
*>   The water reflections (floats 24, 28 and 32: not part of the shadow matrix, whose fourth row no shader reads) and the projection's
*>   depth terms, from which the shim's scene copy takes the view depth.
     MOVE VB-WATER-STRENGTH TO RL-VB-PARAM(24)
     MOVE VB-WATER-F0 TO RL-VB-PARAM(28)
     MOVE VB-WATER-REACH TO RL-VB-PARAM(32)
     MOVE RL-PROJ(11) TO RL-VB-PARAM(59)
     MOVE RL-PROJ(15) TO RL-VB-PARAM(60)
     IF PL-HAS-SKY NOT = 1
         GOBACK
     END-IF
     COMPUTE RL-VB-PARAM(41) = VB-BOUNCE-LEVEL * VB-BOUNCE-R
     COMPUTE RL-VB-PARAM(42) = VB-BOUNCE-LEVEL * VB-BOUNCE-G
     COMPUTE RL-VB-PARAM(43) = VB-BOUNCE-LEVEL * VB-BOUNCE-B
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE 0 TO WS-SIDE(1) WS-SIDE(2)
     MOVE 1 TO WS-SIDE(3)
     IF PL-ON-GROUND = 1
         MOVE PL-Y TO RL-SH-PLANE
     END-IF
     COMPUTE WS-ROOT = FUNCTION SQRT(VB-SHADOW-STRETCH)
     MOVE 1 TO WS-STRETCH
     PERFORM UNTIL WS-STRETCH * WS-DIR(2) * WS-ROOT >= 1 OR WS-STRETCH >= VB-SHADOW-STRETCH-MAX
         COMPUTE WS-STRETCH = WS-STRETCH * VB-SHADOW-STRETCH
     END-PERFORM
     COMPUTE WS-HALF2 = WS-HALF * FUNCTION MAX(WS-STRETCH * WS-DIR(2), 1 / WS-ROOT)
     COMPUTE WS-FAR-HALF2 = WS-HALF2 * WS-FAR-HALF / WS-HALF
     MOVE WS-HALF2 TO RL-SH-HALF2
     COMPUTE WS-SHIFT = RL-SH-PLANE * WS-DIR(1)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE L-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-LIGHT-TABLE WS-CENTRE-TABLE WS-HALF2 WS-SHIFT
     MOVE WS-STRENGTH TO RL-SH-STRENGTH
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 16
         MOVE WS-LIGHT(WS-I) TO RL-SH-LIGHT(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         MOVE WS-DIR(WS-I) TO RL-SH-DIR(WS-I)
     END-PERFORM
     MOVE WS-CENTRE(1) TO RL-SH-CENTRE(1)
     MOVE WS-CENTRE(2) TO RL-SH-CENTRE(2)
*>   The second map: the same axes, its own half extent and snapped centre. Its clip x and y are the first map's x float 8 (the ratio
*>   of the half extents) + floats 3 and 4 (the centres' difference in its half extents).
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE L-EYE-TABLE WS-FAR-HALF WS-SIZE WS-DEPTH WS-LIGHT-TABLE WS-FAR-CENTRE-TABLE WS-FAR-HALF2 WS-SHIFT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 16
         MOVE WS-LIGHT(WS-I) TO RL-SH-FAR-LIGHT(WS-I)
         MOVE RL-SH-LIGHT(WS-I) TO WS-LIGHT(WS-I)
     END-PERFORM
     COMPUTE RL-VB-PARAM(3) = (WS-CENTRE(1) - WS-FAR-CENTRE(1)) / WS-FAR-HALF
     COMPUTE RL-VB-PARAM(4) = (WS-CENTRE(2) - WS-FAR-CENTRE(2)) / WS-FAR-HALF2
     COMPUTE RL-VB-PARAM(8) = WS-HALF / WS-FAR-HALF
     CALL "VIBRANT-TONE" USING CLIENT-STATE WS-STRENGTH WS-TONE-TABLE
     IF WS-STRENGTH > 0
         MOVE 1 TO RL-SH-ON
         CALL "SHADOW-PREPARE" USING CLIENT-STATE
         MOVE WS-TONE(8) TO RL-VB-PARAM(53)
         MOVE VB-AIR-FORWARD TO RL-VB-PARAM(54)
         MOVE VB-AIR-OPEN TO RL-VB-PARAM(44)
         COMPUTE RL-VB-PARAM(55) = VB-HAZE-DENSITY * FUNCTION MIN(1, WS-STRENGTH * VB-HAZE-FADE)
         MOVE VB-AIR-REACH TO RL-VB-PARAM(56)
         MOVE RL-PROJ(1) TO RL-VB-PARAM(57)
         MOVE RL-PROJ(6) TO RL-VB-PARAM(58)
         MOVE RL-PROJ(11) TO RL-VB-PARAM(59)
         MOVE RL-PROJ(15) TO RL-VB-PARAM(60)
         MOVE RL-FOG(1) TO RL-VB-PARAM(61)
         MOVE RL-FOG(2) TO RL-VB-PARAM(62)
         MOVE RL-FOG(3) TO RL-VB-PARAM(63)
         MOVE VB-HAZE-REACH TO RL-VB-PARAM(64)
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
     MOVE 1 TO RL-VB-PARAM(6)
     MOVE WS-TONE(7) TO RL-VB-PARAM(7)
     COMPUTE WS-TEXEL-DEPTH = (2 * WS-HALF / WS-SIZE) / (2 * WS-DEPTH)
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 3
         COMPUTE RL-VB-PARAM(8 + WS-R) = WS-A(WS-R * 3 - 2) * WS-DIR(1) + WS-A(WS-R * 3 - 1) * WS-DIR(2) + WS-A(WS-R * 3) * WS-DIR(3)
     END-PERFORM
     COMPUTE RL-VB-PARAM(12) = VB-BIAS-CONST * WS-TEXEL-DEPTH
     MOVE WS-TONE(4) TO RL-VB-PARAM(13)
     MOVE WS-TONE(5) TO RL-VB-PARAM(14)
     MOVE WS-TONE(6) TO RL-VB-PARAM(15)
     MOVE VB-EDGE-FADE TO RL-VB-PARAM(16)
     MOVE WS-TONE(1) TO RL-VB-PARAM(17)
     MOVE WS-TONE(2) TO RL-VB-PARAM(18)
     MOVE WS-TONE(3) TO RL-VB-PARAM(19)
     MOVE VB-BIAS-SLOPE TO RL-VB-PARAM(20)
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
     COMPUTE RL-VB-PARAM(40) = VB-SUN-SKY / 15
     GOBACK.
 END PROGRAM VIBRANT-FRAME.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SHADOW-PREPARE.
*> USING CLIENT-STATE: what SHADOW-SECTION needs of the frame's two shadow matrices (RL-SH-LIGHT, RL-SH-FAR-LIGHT) and of the first map's
*> half extent along its second axis (RL-SH-HALF2), worked out once a frame: RL-SH-SHORT, RL-SH-FAR-SHORT, RL-SH-MID, RL-SH-REACH and
*> RL-SH-REACH-LOW. A section's centre is inside a map while both clip coordinates are within 1 + 14 / the axis's half extent (14
*> blocks: half the section's diagonal).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLVIBRANT.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
         MOVE RL-SH-LIGHT(WS-I) TO RL-SH-SHORT(WS-I)
         MOVE RL-SH-FAR-LIGHT(WS-I) TO RL-SH-FAR-SHORT(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         COMPUTE RL-SH-MID(WS-I) = RL-SH-LIGHT(12 + WS-I) + 8 * (RL-SH-LIGHT(WS-I) + RL-SH-LIGHT(4 + WS-I) + RL-SH-LIGHT(8 + WS-I))
         COMPUTE RL-SH-MID(2 + WS-I) = RL-SH-FAR-LIGHT(12 + WS-I)
             + 8 * (RL-SH-FAR-LIGHT(WS-I) + RL-SH-FAR-LIGHT(4 + WS-I) + RL-SH-FAR-LIGHT(8 + WS-I))
     END-PERFORM
     COMPUTE RL-SH-REACH(1) = (1 + 14 / VB-SHADOW-HALF) * 65536
     COMPUTE RL-SH-REACH(2) = (1 + 14 / RL-SH-HALF2) * 65536
     COMPUTE RL-SH-REACH(3) = (1 + 14 / VB-SHADOW-FAR-HALF) * 65536
     COMPUTE RL-SH-REACH(4) = (1 + 14 * VB-SHADOW-HALF / (RL-SH-HALF2 * VB-SHADOW-FAR-HALF)) * 65536
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         COMPUTE RL-SH-REACH-LOW(WS-I) = 0 - RL-SH-REACH(WS-I)
     END-PERFORM
     GOBACK.
 END PROGRAM SHADOW-PREPARE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SHADOW-SECTION.
*> USING CLIENT-STATE, mesh slot (BINARY-LONG), the offsets of the section's lowest corner from the eye (x, y, z: FLOAT-LONG): appends the
*> section's draw to the shadow pass (the block atlas; matrix light x the translation by the offsets) when the section's centre is within
*> the map's half extent plus 14 blocks (half the section's diagonal) of the map's centre along both of the map's axes (each axis with
*> its own half extent: the second axis's is RL-SH-HALF2), and the list has room;
*> and to the second map's list (RL-SH-FAR-DRAW) by the same test with that map's matrix and half extent.
*> The frame's part of the work is SHADOW-PREPARE's (run after the matrices are set): the centre's clip coordinate is compared as a whole
*> number of 1/65536 (RL-SH-REACH), one axis at a time, and the matrix's first 12 numbers are copied as single floats (RL-SH-SHORT).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CCSHIM.
 01 WS-AT                  BINARY-LONG.
 01 WS-HIGH                BINARY-LONG.
 01 WS-LOW                 BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 K-1                    BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SLOT                 BINARY-LONG.
 01 L-OFF-X                FLOAT-LONG.
 01 L-OFF-Y                FLOAT-LONG.
 01 L-OFF-Z                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SLOT L-OFF-X L-OFF-Y L-OFF-Z.
*>   The second map first (CC-0071), into its own list.
     MOVE RL-SH-REACH(3) TO WS-HIGH
     MOVE RL-SH-REACH-LOW(3) TO WS-LOW
     COMPUTE WS-AT = (RL-SH-FAR-LIGHT(1) * L-OFF-X + RL-SH-FAR-LIGHT(5) * L-OFF-Y + RL-SH-FAR-LIGHT(9) * L-OFF-Z + RL-SH-MID(3)) * 65536
     IF WS-AT <= WS-HIGH AND WS-AT >= WS-LOW AND RL-SH-FAR-COUNT < CL-MAX-SHADOW-DRAWS
         MOVE RL-SH-REACH(4) TO WS-HIGH
         MOVE RL-SH-REACH-LOW(4) TO WS-LOW
         COMPUTE WS-AT = (RL-SH-FAR-LIGHT(2) * L-OFF-X + RL-SH-FAR-LIGHT(6) * L-OFF-Y + RL-SH-FAR-LIGHT(10) * L-OFF-Z + RL-SH-MID(4)) * 65536
         IF WS-AT <= WS-HIGH AND WS-AT >= WS-LOW
             ADD 1 TO RL-SH-FAR-COUNT
             MOVE RL-SH-FAR-COUNT TO WS-N
             MOVE L-SLOT TO RL-SH-FAR-SLOT(WS-N)
             MOVE CC-TEX-BLOCKS TO RL-SH-FAR-TEX(WS-N)
             PERFORM VARYING WS-I FROM K-1 BY 1 UNTIL WS-I > 12
                 MOVE RL-SH-FAR-SHORT(WS-I) TO RL-SH-FAR-MATRIX(WS-N, WS-I)
             END-PERFORM
             PERFORM VARYING WS-R FROM K-1 BY 1 UNTIL WS-R > 4
                 COMPUTE RL-SH-FAR-MATRIX(WS-N, 12 + WS-R) = RL-SH-FAR-LIGHT(WS-R) * L-OFF-X + RL-SH-FAR-LIGHT(4 + WS-R) * L-OFF-Y
                     + RL-SH-FAR-LIGHT(8 + WS-R) * L-OFF-Z + RL-SH-FAR-LIGHT(12 + WS-R)
             END-PERFORM
         END-IF
     END-IF
     IF RL-SH-COUNT >= CL-MAX-SHADOW-DRAWS
         GOBACK
     END-IF
     MOVE RL-SH-REACH(1) TO WS-HIGH
     MOVE RL-SH-REACH-LOW(1) TO WS-LOW
     COMPUTE WS-AT = (RL-SH-LIGHT(1) * L-OFF-X + RL-SH-LIGHT(5) * L-OFF-Y + RL-SH-LIGHT(9) * L-OFF-Z + RL-SH-MID(1)) * 65536
     IF WS-AT > WS-HIGH OR WS-AT < WS-LOW
         GOBACK
     END-IF
     MOVE RL-SH-REACH(2) TO WS-HIGH
     MOVE RL-SH-REACH-LOW(2) TO WS-LOW
     COMPUTE WS-AT = (RL-SH-LIGHT(2) * L-OFF-X + RL-SH-LIGHT(6) * L-OFF-Y + RL-SH-LIGHT(10) * L-OFF-Z + RL-SH-MID(2)) * 65536
     IF WS-AT > WS-HIGH OR WS-AT < WS-LOW
         GOBACK
     END-IF
     ADD 1 TO RL-SH-COUNT
     MOVE RL-SH-COUNT TO WS-N
     MOVE L-SLOT TO RL-SH-SLOT(WS-N)
     MOVE CC-TEX-BLOCKS TO RL-SH-TEX(WS-N)
     PERFORM VARYING WS-I FROM K-1 BY 1 UNTIL WS-I > 12
         MOVE RL-SH-SHORT(WS-I) TO RL-SH-MATRIX(WS-N, WS-I)
     END-PERFORM
     PERFORM VARYING WS-R FROM K-1 BY 1 UNTIL WS-R > 4
         COMPUTE RL-SH-MATRIX(WS-N, 12 + WS-R) = RL-SH-LIGHT(WS-R) * L-OFF-X + RL-SH-LIGHT(4 + WS-R) * L-OFF-Y
             + RL-SH-LIGHT(8 + WS-R) * L-OFF-Z + RL-SH-LIGHT(12 + WS-R)
     END-PERFORM
     GOBACK.
 END PROGRAM SHADOW-SECTION.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SHADOW-ENTITY.
*> USING CLIENT-STATE, a point from the eye (x, y, z: FLOAT-LONG; an entity's feet and a block above them), answer out (BINARY-LONG):
*> 1 when a figure there that is outside the view (ENTITIES-MESH: a sphere of 6 blocks round the point) stays in the entity mesh for
*> the shadow pass, else 0. It stays while the sphere is inside the first shadow map (within the map's half extent plus 6 blocks along
*> both of the map's axes) and the sphere, moved VB-ENTITY-REACH blocks along the light's way, is not wholly behind one plane of the
*> view (RL-CULL-PLANE) both where it is and where it ends: a shadow that cannot reach the view costs no mesh.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLVIBRANT.
 01 WS-AT                  FLOAT-LONG.
 01 WS-END                 FLOAT-LONG.
 01 WS-FZERO               FLOAT-LONG VALUE 0.
 01 WS-P                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-DX                   FLOAT-LONG.
 01 L-DY                   FLOAT-LONG.
 01 L-DZ                   FLOAT-LONG.
 01 L-SEEN                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-DX L-DY L-DZ L-SEEN.
     MOVE 0 TO L-SEEN
     PERFORM VARYING WS-P FROM 0 BY 3 UNTIL WS-P > 9
         COMPUTE WS-AT = RL-CULL-PLANE(WS-P + 1) * L-DX + RL-CULL-PLANE(WS-P + 2) * L-DY + RL-CULL-PLANE(WS-P + 3) * L-DZ + 6
         COMPUTE WS-END = WS-AT - VB-ENTITY-REACH * (RL-CULL-PLANE(WS-P + 1) * RL-SH-DIR(1) + RL-CULL-PLANE(WS-P + 2) * RL-SH-DIR(2)
             + RL-CULL-PLANE(WS-P + 3) * RL-SH-DIR(3))
         IF WS-AT < WS-FZERO AND WS-END < WS-FZERO
             GOBACK
         END-IF
     END-PERFORM
     COMPUTE WS-AT = RL-SH-LIGHT(1) * L-DX + RL-SH-LIGHT(5) * L-DY + RL-SH-LIGHT(9) * L-DZ + RL-SH-LIGHT(13)
     COMPUTE WS-END = RL-SH-LIGHT(2) * L-DX + RL-SH-LIGHT(6) * L-DY + RL-SH-LIGHT(10) * L-DZ + RL-SH-LIGHT(14)
     IF FUNCTION ABS(WS-AT) <= 1 + 6 / VB-SHADOW-HALF AND FUNCTION ABS(WS-END) <= 1 + 6 / VB-SHADOW-HALF
         MOVE 1 TO L-SEEN
     END-IF
     GOBACK.
 END PROGRAM SHADOW-ENTITY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SHADOW-EYE-DRAW.
*> USING CLIENT-STATE, mesh slot, texture (BINARY-LONG each): appends the draw of a mesh built eye-relative to the shadow pass (the light's
*> matrix as it is) when the frame has a shadow pass and the list has room, and likewise to the second map's list with its matrix.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-SLOT                 BINARY-LONG.
 01 L-TEX                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-SLOT L-TEX.
     IF RL-SH-ON = 1 AND RL-SH-FAR-COUNT < CL-MAX-SHADOW-DRAWS
         ADD 1 TO RL-SH-FAR-COUNT
         MOVE L-SLOT TO RL-SH-FAR-SLOT(RL-SH-FAR-COUNT)
         MOVE L-TEX TO RL-SH-FAR-TEX(RL-SH-FAR-COUNT)
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 16
             MOVE RL-SH-FAR-LIGHT(WS-I) TO RL-SH-FAR-MATRIX(RL-SH-FAR-COUNT, WS-I)
         END-PERFORM
     END-IF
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
