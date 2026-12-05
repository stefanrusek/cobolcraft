*> Implementation test of the vibrant mode's light arithmetic (CC-0071; shadow.cob): SHADOW-MATRIX (the orthographic light matrix around the
*> eye, snapped to the shadow map's texels), VIBRANT-SUN (the direction and strength of the direct light from the sun angle) and
*> SHADOW-SECTION (the shadow pass's draw of a section inside the map's volume). Plain numbers: half extent 64 blocks, a 2048-texel map
*> (one texel = 1/16 block), depth range 256 blocks each way.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-SHADOW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY TESTLIB.
 01 WS-DIR-TABLE.
    05 WS-DIR              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-SIDE-TABLE.
    05 WS-SIDE             FLOAT-LONG OCCURS 3 TIMES.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-HALF                FLOAT-LONG VALUE 64.
 01 WS-SIZE                BINARY-LONG VALUE 2048.
 01 WS-DEPTH               FLOAT-LONG VALUE 256.
 01 WS-FAR-HALF            FLOAT-LONG VALUE 128.
 01 WS-M-TABLE.
    05 WS-M                FLOAT-LONG OCCURS 16 TIMES.
 01 WS-CENTRE-TABLE.
    05 WS-CENTRE           FLOAT-LONG OCCURS 2 TIMES.
 01 WS-P                   FLOAT-LONG OCCURS 3 TIMES.
 01 WS-Q                   FLOAT-LONG OCCURS 3 TIMES.
 01 WS-CLIP                FLOAT-LONG OCCURS 3 TIMES.
 01 WS-R                   BINARY-LONG.
 01 WS-E                   PIC -(7)9 OCCURS 4 TIMES.
 01 WS-STRENGTH            FLOAT-LONG.
 01 WS-TONE-TABLE.
    05 WS-TONE             FLOAT-LONG OCCURS 8 TIMES.
 01 WS-SLOT                BINARY-LONG.
 01 WS-OX                  FLOAT-LONG.
 01 WS-OY                  FLOAT-LONG.
 01 WS-OZ                  FLOAT-LONG.
 01 WS-TEX                 BINARY-LONG.
 01 WS-WORLD               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-PV-TABLE.
    05 WS-PV               FLOAT-LONG OCCURS 16 TIMES.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-SAME                FLOAT-LONG VALUE 64.
 01 WS-FAR-SAME            FLOAT-LONG VALUE 128.
 01 WS-HALF2               FLOAT-LONG.
 01 WS-SHIFT               FLOAT-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-BACK                BINARY-LONG.
 01 WS-TEXEL               BINARY-LONG.
 01 WS-CY                  FLOAT-LONG.
 01 WS-XE                  FLOAT-LONG.
 01 WS-XE-PREV             FLOAT-LONG.
 01 WS-XE-FIRST            FLOAT-LONG.
 01 WS-KEPT                FLOAT-LONG.
 01 WS-MR-OP               BINARY-LONG VALUE 6.
 01 WS-MR-TR               BINARY-LONG VALUE 0.
 01 WS-MR-S                BINARY-LONG.
 01 WS-MR-Y                FLOAT-SHORT.
 01 WS-MR-N                BINARY-LONG.
 PROCEDURE DIVISION.
*>   The light straight overhead, the map's first axis along +Z: the second axis is +X.
     MOVE 0 TO WS-DIR(1) WS-DIR(3) WS-SIDE(1) WS-SIDE(2) WS-EYE(1) WS-EYE(2) WS-EYE(3)
     MOVE 1 TO WS-DIR(2) WS-SIDE(3)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-SAME WS-ZERO
     MOVE "shadow matrix: a point 5 below the eye, straight under the light, is the map's centre (texel 1024 1024), depth 261/512" TO TL-CASE
     MOVE 0 TO WS-P(1) WS-P(3)
     MOVE -5 TO WS-P(2)
     MOVE "1024000 1024000 509766" TO TL-EXPECTED
     PERFORM SHOW-TEXEL
     MOVE "shadow matrix: the point 16 along +Z and 8 along +X of the eye is texel 1280 1152 (16 texels a block), at the eye's height depth 1/2" TO TL-CASE
     MOVE 8 TO WS-P(1)
     MOVE 0 TO WS-P(2)
     MOVE 16 TO WS-P(3)
     MOVE "1280000 1152000 500000" TO TL-EXPECTED
     PERFORM SHOW-TEXEL
     MOVE "shadow matrix: a caster 99 above the eye is nearer to the light (depth 157/512)" TO TL-CASE
     MOVE 0 TO WS-P(1) WS-P(3)
     MOVE 99 TO WS-P(2)
     MOVE "1024000 1024000 306641" TO TL-EXPECTED
     PERFORM SHOW-TEXEL
*>   Snapping: the eye moves 0.03 along +X (under a texel, 0.0625): the world point (0, -5, 0) keeps its texel.
     MOVE 0.03 TO WS-EYE(1)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-SAME WS-ZERO
     MOVE "shadow matrix: the eye moved 0.03 (less than a texel): the world point keeps its texel 1024 1024" TO TL-CASE
     MOVE -5 TO WS-P(2)
     MOVE "1024000 1024000 509766" TO TL-EXPECTED
     PERFORM SHOW-TEXEL
     MOVE 0.07 TO WS-EYE(1)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-SAME WS-ZERO
     MOVE "shadow matrix: the eye moved 0.07 (over a texel): the world point moves one whole texel (1024 1023)" TO TL-CASE
     MOVE "1024000 1023000 509766" TO TL-EXPECTED
     PERFORM SHOW-TEXEL
     MOVE 1000000.1125 TO WS-EYE(1)
     MOVE -2000000.49 TO WS-EYE(3)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-SAME WS-ZERO
     MOVE "shadow matrix: far from the origin the world point (1000000, -5, -2000000) is still on whole texels (1032 1023)" TO TL-CASE
     MOVE 1000000 TO WS-P(1)
     MOVE -2000000 TO WS-P(3)
     MOVE "1032000 1023000 509766" TO TL-EXPECTED
     PERFORM SHOW-TEXEL
     MOVE "shadow matrix: the snapped centre lies at most a texel behind the eye along both axes (-0.01 and -0.05 blocks: -10 -50)" TO TL-CASE
     MOVE "-10 -50" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     COMPUTE WS-E(1) ROUNDED = WS-CENTRE(1) * 1000
     COMPUTE WS-E(2) ROUNDED = WS-CENTRE(2) * 1000
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A slanted light (3/5 east, 4/5 up): the axes are +Z and (0.8, -0.6, 0); depth falls along the direction.
     MOVE 0 TO WS-EYE(1) WS-EYE(2) WS-EYE(3)
     MOVE 0.6 TO WS-DIR(1)
     MOVE 0.8 TO WS-DIR(2)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-SAME WS-ZERO
     MOVE "shadow matrix: light from (0.6, 0.8, 0): the point (6, 8, 0) towards the light stays at the centre, 10 nearer (246/512)" TO TL-CASE
     MOVE 6 TO WS-P(1)
     MOVE 8 TO WS-P(2)
     MOVE 0 TO WS-P(3)
     MOVE "1024000 1024000 480469" TO TL-EXPECTED
     PERFORM SHOW-TEXEL
     MOVE "shadow matrix: light from (0.6, 0.8, 0): the point (10, 0, 0) is 8 blocks along the second axis (texel 1024 1152), 6 nearer" TO TL-CASE
     MOVE 10 TO WS-P(1)
     MOVE 0 TO WS-P(2)
     MOVE "1024000 1152000 488281" TO TL-EXPECTED
     PERFORM SHOW-TEXEL

*>   The direct light of the time of day: the sun at angle a is at (-sin a, cos a, 0); below the horizon the moon, opposite, weaker.
     MOVE 1 TO SK-BODY-ALPHA
     MOVE 0 TO SK-SUN-ANGLE
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE "vibrant sun: angle 0 (noon) is straight up with full strength (0 1000 0 1000)" TO TL-CASE
     MOVE "0 1000 0 1000" TO TL-EXPECTED
     PERFORM SHOW-SUN
     MOVE -30 TO SK-SUN-ANGLE
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE "vibrant sun: angle -30 (morning) is 30 degrees towards +X, the east (500 866 0 1000)" TO TL-CASE
     MOVE "500 866 0 1000" TO TL-EXPECTED
     PERFORM SHOW-SUN
     MOVE 30 TO SK-SUN-ANGLE
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE "vibrant sun: angle 30 (afternoon) is 30 degrees towards -X, the west (-500 866 0 1000)" TO TL-CASE
     MOVE "-500 866 0 1000" TO TL-EXPECTED
     PERFORM SHOW-SUN
     MOVE 90 TO SK-SUN-ANGLE
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE "vibrant sun: on the horizon (angle 90) the strength is 0" TO TL-CASE
     MOVE "-1000 0 0 0" TO TL-EXPECTED
     PERFORM SHOW-SUN
     MOVE 85 TO SK-SUN-ANGLE
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE "vibrant sun: 5 degrees up (sine 0.0872) the strength is in the fade ((0.0872 - 0.02) / 0.12 = 0.560)" TO TL-CASE
     MOVE "-996 87 0 560" TO TL-EXPECTED
     PERFORM SHOW-SUN
     MOVE 180 TO SK-SUN-ANGLE
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE "vibrant sun: at midnight (angle 180) the moon is straight up with the moon's strength 0.12" TO TL-CASE
     MOVE "0 1000 0 120" TO TL-EXPECTED
     PERFORM SHOW-SUN
     MOVE 0 TO SK-SUN-ANGLE
     MOVE 0.25 TO SK-BODY-ALPHA
     CALL "VIBRANT-SUN" USING CLIENT-STATE WS-DIR-TABLE WS-STRENGTH
     MOVE "vibrant sun: rain level 0.75 leaves a quarter of the strength" TO TL-CASE
     MOVE "0 1000 0 250" TO TL-EXPECTED
     PERFORM SHOW-SUN

*>   The tone of the light by the sun's height (VIBRANT-TONE): direct rgb, ambient rgb, the cosine's gain (x 1000), the air's strength (x 10000).
     MOVE 0 TO SK-SUN-ANGLE
     MOVE 1 TO WS-STRENGTH
     MOVE "vibrant tone: at noon direct 0.80 x (1.00, 0.94, 0.82), ambient 0.66 x (0.72, 0.84, 1.00), gain 2.5, air 0.70" TO TL-CASE
     MOVE "800 752 656 475 554 660 2500 7000" TO TL-EXPECTED
     PERFORM SHOW-LIGHT-TONE
     MOVE 70 TO SK-SUN-ANGLE
     MOVE "vibrant tone: 20 degrees up (sine 0.342) the tint is between gold and noon (0.321 of the way), gain 2.5 / 0.342, air 0.70 + 1.10 x 0.658 squared" TO TL-CASE
     MOVE "800 665 455 475 554 660 7310 11762" TO TL-EXPECTED
     PERFORM SHOW-LIGHT-TONE
     MOVE 85 TO SK-SUN-ANGLE
     MOVE 0.70142 TO WS-STRENGTH
     MOVE "vibrant tone: 5 degrees up the tint is between horizon and gold (0.396), the ambient 0.709 towards twilight 0.95 x (1.00, 0.90, 0.78), gain 2.5 / 0.30" TO TL-CASE
     MOVE "561 377 185 795 764 731 8333 16166" TO TL-EXPECTED
     PERFORM SHOW-LIGHT-TONE
     MOVE 100 TO SK-SUN-ANGLE
     MOVE 0.3 TO WS-STRENGTH
     MOVE "vibrant tone: the sun 10 degrees down: the moon's tint 0.80 x 0.3 x (0.60, 0.75, 1.00), the night's ambient 0.90 x (0.70, 0.82, 1.00) 0.421 towards twilight" TO TL-CASE
     MOVE "144 180 240 761 786 836 8333 3628" TO TL-EXPECTED
     PERFORM SHOW-LIGHT-TONE
     MOVE 180 TO SK-SUN-ANGLE
     MOVE 0.12 TO WS-STRENGTH
     MOVE "vibrant tone: at midnight the moon's tint 0.80 x 0.12 x (0.60, 0.75, 1.00), the night's ambient 0.90 x (0.70, 0.82, 1.00), gain 2.5, air 0.70 x 0.25" TO TL-CASE
     MOVE "58 72 96 630 738 900 2500 1750" TO TL-EXPECTED
     PERFORM SHOW-LIGHT-TONE

*>   The shadow pass's section draws: light overhead, the eye at the origin; a section is 16 blocks, its lowest corner given from the eye.
     MOVE 1 TO SK-BODY-ALPHA
     MOVE 0 TO WS-EYE(1) WS-EYE(2) WS-EYE(3) WS-DIR(1) WS-DIR(3)
     MOVE 1 TO WS-DIR(2)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-SAME WS-ZERO
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 16
         MOVE WS-M(WS-R) TO RL-SH-LIGHT(WS-R)
     END-PERFORM
     MOVE 64 TO RL-SH-HALF2
     MOVE WS-CENTRE(1) TO RL-SH-CENTRE(1)
     MOVE WS-CENTRE(2) TO RL-SH-CENTRE(2)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-FAR-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-FAR-SAME WS-ZERO
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 16
         MOVE WS-M(WS-R) TO RL-SH-FAR-LIGHT(WS-R)
     END-PERFORM
     CALL "SHADOW-PREPARE" USING CLIENT-STATE
     MOVE "shadow prepare: the reach of a section's centre in 1/65536 of the clip space: (1 + 14 / 64) and (1 + 14 / 128) x 65536 along both axes, the low ends their negatives" TO TL-CASE
     MOVE "79872 79872 72704 72704 -79872 -79872 -72704 -72704" TO TL-EXPECTED
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 4
         MOVE RL-SH-REACH(WS-R) TO WS-E(WS-R)
     END-PERFORM
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " " FUNCTION TRIM(WS-E(4)) " " DELIMITED BY SIZE INTO TL-OBSERVED
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 4
         MOVE RL-SH-REACH-LOW(WS-R) TO WS-E(WS-R)
     END-PERFORM
     STRING FUNCTION TRIM(TL-OBSERVED) " " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " " FUNCTION TRIM(WS-E(4)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "shadow prepare: the first 12 numbers of each matrix as single floats (x 1000: 1/64 and 1/128 are 15.625 and 7.8125 along the first axis), the centre's part 8 x the axis's row" TO TL-CASE
     MOVE "16 8 125 63" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 0 TO WS-CY
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 12
         COMPUTE WS-CY = WS-CY + FUNCTION ABS(RL-SH-SHORT(WS-R) - RL-SH-LIGHT(WS-R)) + FUNCTION ABS(RL-SH-FAR-SHORT(WS-R) - RL-SH-FAR-LIGHT(WS-R))
     END-PERFORM
     COMPUTE WS-E(1) ROUNDED = (FUNCTION ABS(RL-SH-SHORT(1)) + FUNCTION ABS(RL-SH-SHORT(5)) + FUNCTION ABS(RL-SH-SHORT(9))) * 1000 + WS-CY * 1000000
     COMPUTE WS-E(2) ROUNDED = (FUNCTION ABS(RL-SH-FAR-SHORT(1)) + FUNCTION ABS(RL-SH-FAR-SHORT(5)) + FUNCTION ABS(RL-SH-FAR-SHORT(9))) * 1000
     COMPUTE WS-E(3) ROUNDED = FUNCTION ABS(RL-SH-MID(1) - RL-SH-LIGHT(13)) * 1000
     COMPUTE WS-E(4) ROUNDED = FUNCTION ABS(RL-SH-MID(3) - RL-SH-FAR-LIGHT(13)) * 1000
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " " FUNCTION TRIM(WS-E(4)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   An entity outside the view (SHADOW-ENTITY; the point is given from the eye): the view looks along +z, each of its four planes
*>   45 degrees from the axis. Light overhead: a figure 20 blocks behind the eye at its height casts no shadow into the view; one 40
*>   blocks up and 10 ahead (above the view) does: 64 blocks down the light's way it is inside; the same figure 80 blocks ahead is
*>   outside the first map (64 + 6 blocks). The light low in the west (towards -x): the figure behind the eye still casts none (its
*>   shadow runs east, behind the right plane); a figure 30 blocks west and 10 ahead (left of the view) casts one into the view.
     MOVE 0 TO RL-CULL-PLANE(1) RL-CULL-PLANE(2) RL-CULL-PLANE(3) RL-CULL-PLANE(4) RL-CULL-PLANE(5) RL-CULL-PLANE(6)
         RL-CULL-PLANE(7) RL-CULL-PLANE(8) RL-CULL-PLANE(9) RL-CULL-PLANE(10) RL-CULL-PLANE(11) RL-CULL-PLANE(12)
     MOVE 0.70710678 TO RL-CULL-PLANE(1) RL-CULL-PLANE(3) RL-CULL-PLANE(6) RL-CULL-PLANE(8) RL-CULL-PLANE(9) RL-CULL-PLANE(12)
     MOVE -0.70710678 TO RL-CULL-PLANE(4) RL-CULL-PLANE(11)
     MOVE 0 TO RL-SH-DIR(1) RL-SH-DIR(3)
     MOVE 1 TO RL-SH-DIR(2)
     MOVE SPACES TO TL-OBSERVED
     MOVE 0 TO WS-OX WS-OY
     MOVE -20 TO WS-OZ
     CALL "SHADOW-ENTITY" USING CLIENT-STATE WS-OX WS-OY WS-OZ WS-SLOT
     MOVE WS-SLOT TO WS-E(1)
     MOVE 40 TO WS-OY
     MOVE 10 TO WS-OZ
     CALL "SHADOW-ENTITY" USING CLIENT-STATE WS-OX WS-OY WS-OZ WS-SLOT
     MOVE WS-SLOT TO WS-E(2)
     MOVE 80 TO WS-OZ
     CALL "SHADOW-ENTITY" USING CLIENT-STATE WS-OX WS-OY WS-OZ WS-SLOT
     MOVE WS-SLOT TO WS-E(3)
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " " DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE -1 TO RL-SH-DIR(1)
     MOVE 0 TO RL-SH-DIR(2)
     MOVE 0 TO WS-OY
     MOVE -20 TO WS-OZ
     CALL "SHADOW-ENTITY" USING CLIENT-STATE WS-OX WS-OY WS-OZ WS-SLOT
     MOVE WS-SLOT TO WS-E(1)
     MOVE -30 TO WS-OX
     MOVE 10 TO WS-OZ
     CALL "SHADOW-ENTITY" USING CLIENT-STATE WS-OX WS-OY WS-OZ WS-SLOT
     MOVE WS-SLOT TO WS-E(2)
     STRING FUNCTION TRIM(TL-OBSERVED) " " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "shadow entity: light overhead: behind the eye 0, above the view 1, outside the first map 0; light in the west: behind the eye 0, left of the view 1" TO TL-CASE
     MOVE "0 1 0 0 1" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO RL-SH-COUNT RL-SH-FAR-COUNT
     MOVE 77 TO WS-SLOT
     MOVE 32 TO WS-OX
     MOVE -16 TO WS-OY
     MOVE -48 TO WS-OZ
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE "shadow section: a section inside the map is a draw (count 1, slot 77, block atlas 0) whose matrix moves its corner: x -0.75, y 0.5, depth 272/512" TO TL-CASE
     MOVE "1 77 0 -750 500 531" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE RL-SH-COUNT TO WS-E(1)
     MOVE RL-SH-SLOT(1) TO WS-E(2)
     MOVE RL-SH-TEX(1) TO WS-E(3)
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " " DELIMITED BY SIZE INTO TL-OBSERVED
     COMPUTE WS-E(1) ROUNDED = RL-SH-MATRIX(1, 13) * 1000
     COMPUTE WS-E(2) ROUNDED = RL-SH-MATRIX(1, 14) * 1000
     COMPUTE WS-E(3) ROUNDED = RL-SH-MATRIX(1, 15) * 1000
     STRING FUNCTION TRIM(TL-OBSERVED) " " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "shadow section: the section is a draw of the second map too (count 1, slot 77): x -48/128, y 32/128, depth 272/512" TO TL-CASE
     MOVE "1 77 0 -375 250 531" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE RL-SH-FAR-COUNT TO WS-E(1)
     MOVE RL-SH-FAR-SLOT(1) TO WS-E(2)
     MOVE RL-SH-FAR-TEX(1) TO WS-E(3)
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " " DELIMITED BY SIZE INTO TL-OBSERVED
     COMPUTE WS-E(1) ROUNDED = RL-SH-FAR-MATRIX(1, 13) * 1000
     COMPUTE WS-E(2) ROUNDED = RL-SH-FAR-MATRIX(1, 14) * 1000
     COMPUTE WS-E(3) ROUNDED = RL-SH-FAR-MATRIX(1, 15) * 1000
     STRING FUNCTION TRIM(TL-OBSERVED) " " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 100 TO WS-OX
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE -16 TO WS-OX
     MOVE -110 TO WS-OZ
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE "shadow section: sections wholly outside the map along either axis are not drawn (count stays 1)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE RL-SH-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "shadow section: both sections outside the first map are inside the second (128 blocks each way): its count is 3" TO TL-CASE
     MOVE 3 TO TL-EXPECTED-N
     MOVE RL-SH-FAR-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 150 TO WS-OX
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE -16 TO WS-OX
     MOVE -170 TO WS-OZ
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE "shadow section: sections wholly outside the second map along either axis are in neither list (counts 1 and 3)" TO TL-CASE
     MOVE 1003 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = RL-SH-COUNT * 1000 + RL-SH-FAR-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE CL-MAX-SHADOW-DRAWS TO RL-SH-FAR-COUNT
     MOVE -110 TO WS-OZ
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE "shadow section: a full list of the second map takes no more draws" TO TL-CASE
     MOVE CL-MAX-SHADOW-DRAWS TO TL-EXPECTED-N
     MOVE RL-SH-FAR-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 3 TO RL-SH-FAR-COUNT
     MOVE 60 TO WS-OX
     MOVE 0 TO WS-OZ
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE "shadow section: a section that reaches into the map's edge is drawn (count 2)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE RL-SH-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE CL-MAX-SHADOW-DRAWS TO RL-SH-COUNT
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE "shadow section: a full list takes no more draws" TO TL-CASE
     MOVE CL-MAX-SHADOW-DRAWS TO TL-EXPECTED-N
     MOVE RL-SH-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A mesh built eye-relative (the entity figures): drawn with the light's matrix as it is, only while the frame has a shadow pass.
     MOVE 1 TO RL-SH-COUNT
     MOVE 0 TO RL-SH-ON
     MOVE MESH-SLOT-ENTITIES TO WS-SLOT
     MOVE 1 TO WS-TEX
     CALL "SHADOW-EYE-DRAW" USING CLIENT-STATE WS-SLOT WS-TEX
     MOVE "shadow eye draw: a frame without a shadow pass takes no draw (count stays 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE RL-SH-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO RL-SH-ON
     CALL "SHADOW-EYE-DRAW" USING CLIENT-STATE WS-SLOT WS-TEX
     MOVE "shadow eye draw: with a shadow pass the mesh is drawn (count 2, texture 1) with the light's matrix (depth offset 0.5)" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 2150 + MESH-SLOT-ENTITIES * 10000
     COMPUTE TL-OBSERVED-N = RL-SH-COUNT * 1000 + RL-SH-TEX(2) * 100 + RL-SH-MATRIX(2, 15) * 100 + RL-SH-SLOT(2) * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "shadow eye draw: the mesh is a draw of the second map too (its sixth draw, texture 1), with that map's matrix (1/128 a block)" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 6108 + MESH-SLOT-ENTITIES * 10000
     COMPUTE TL-OBSERVED-N ROUNDED = RL-SH-FAR-COUNT * 1000 + RL-SH-FAR-TEX(6) * 100 + RL-SH-FAR-MATRIX(6, 9) * 1024 + RL-SH-FAR-SLOT(6) * 10000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE CL-MAX-SHADOW-DRAWS TO RL-SH-COUNT
     CALL "SHADOW-EYE-DRAW" USING CLIENT-STATE WS-SLOT WS-TEX
     MOVE "shadow eye draw: a full list takes no more draws" TO TL-CASE
     MOVE CL-MAX-SHADOW-DRAWS TO TL-EXPECTED-N
     MOVE RL-SH-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The comparison pictures (light-shots.cob): without CL-CMP-ENTITIES the figures cast no shadow; with it they do.
     MOVE 2 TO RL-SH-COUNT
     MOVE 6 TO RL-SH-FAR-COUNT
     MOVE 0 TO RL-DRAW-COUNT
     MOVE 1 TO CL-CMP-STEP
     MOVE 1 TO CL-CMP-ENTITIES
     CALL "LIGHT-SHOTS-STILL" USING CLIENT-STATE
     MOVE "light shots: with the entities kept the shadow pass keeps the figures' draw (count 2)" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     MOVE RL-SH-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "light shots: with the entities kept the second map keeps the figures' draw (count 6)" TO TL-CASE
     MOVE 6 TO TL-EXPECTED-N
     MOVE RL-SH-FAR-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO CL-CMP-ENTITIES
     CALL "LIGHT-SHOTS-STILL" USING CLIENT-STATE
     MOVE "light shots: without the entities the second map keeps only the sections' draws (count 5)" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     MOVE RL-SH-FAR-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "light shots: without the entities the shadow pass keeps only the section's draw (count 1, slot 77)" TO TL-CASE
     MOVE 1077 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = RL-SH-COUNT * 1000 + RL-SH-SLOT(1)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The frame's set-up: outside the vibrant mode, or with no world shown, or without sky light, nothing is set.
     MOVE 0 TO CL-CMP-STEP
     MOVE 0 TO SK-SUN-ANGLE
     MOVE 1 TO PL-HAS-SKY
     MOVE 1 TO WS-WORLD
     MOVE 1 TO CL-LIGHT-MODE
     MOVE 1 TO RL-VB-PARAM(5)
     MOVE 1 TO RL-SH-ON
     PERFORM SET-PV
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: in the vanilla mode there is no shadow pass and the parameters are zero" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = RL-SH-ON * 10 + RL-VB-PARAM(5)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 2 TO CL-LIGHT-MODE
     MOVE 0 TO PL-HAS-SKY
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: in a dimension without sky light there is no shadow pass and the parameters are zero" TO TL-CASE
     COMPUTE TL-OBSERVED-N = RL-SH-ON * 10 + RL-VB-PARAM(5)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO PL-HAS-SKY
     MOVE 0 TO WS-WORLD
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: with no world shown there is no shadow pass and the parameters are zero" TO TL-CASE
     COMPUTE TL-OBSERVED-N = RL-SH-ON * 10 + RL-VB-PARAM(5)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   CC-0071, HDR: the tone and bloom parameters (floats 45 to 51) are set whenever the mode is vibrant.
     MOVE "vibrant frame: with no world shown the tone curve is the identity (exposure 1, knee 1), no bloom, no emission gain" TO TL-CASE
     MOVE 110 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = RL-VB-PARAM(45) * 100 + RL-VB-PARAM(46) * 10 + RL-VB-PARAM(48) * 1000 + RL-VB-PARAM(50)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-WORLD
     MOVE 0 TO PL-HAS-SKY
     MOVE 0 TO SK-U
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: a world without sky light at daylight 0: exposure 1.00, knee 0.85, threshold 1, bloom 0.60, emission from 13/15, gain 3, power 3; shading off" TO TL-CASE
     MOVE "1000 850 1000 600 867 3000 3000 0" TO TL-EXPECTED
     PERFORM SHOW-TONE
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   CC-0071, the water reflections: floats 24, 28 and 32 (the strength, the share at a straight look, the reach) and the projection
*>   terms of the scene copy's view depth (floats 59 and 60) are set whenever a world is shown, with or without sky light.
     MOVE "vibrant frame: a world shown has the reflection's strength 1.00, share 0.40 at a straight look, reach 48 and the projection's depth terms" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1040048 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-VB-PARAM(24) * 1000000 + RL-VB-PARAM(28) * 100000 + RL-VB-PARAM(32)
     IF RL-VB-PARAM(59) NOT = RL-PROJ(11) OR RL-VB-PARAM(60) NOT = RL-PROJ(15)
         MOVE -1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO PL-HAS-SKY
     MOVE 1000 TO SK-U
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: at full daylight the bloom strength is the day's (0.15); the light from below is 0.60 x (1.00, 0.92, 0.80)" TO TL-CASE
     MOVE "1000 850 1000 150 867 3000 3000 1 600 552 480" TO TL-EXPECTED
     PERFORM SHOW-TONE
     COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(41) * 1000
     COMPUTE WS-E(2) ROUNDED = RL-VB-PARAM(42) * 1000
     COMPUTE WS-E(3) ROUNDED = RL-VB-PARAM(43) * 1000
     STRING " " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-R
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE 0 TO WS-WORLD
*>   Noon, the camera looking along +Z with p00 = 1 and p11 = -1: the view position is (-x, y, z) of the point given from the eye, so
*>   the light (0, 1, 0) is (0, 1, 0) there, and the view position (0, -5, 0) (5 under the eye) is the map's centre at depth 261/512.
     MOVE 1 TO WS-WORLD
     MOVE -0.5 TO RL-PROJ(11)
     MOVE -0.05 TO RL-PROJ(15)
     MOVE 0.25 TO RL-FOG(1)
     MOVE 0.5 TO RL-FOG(2)
     MOVE 0.75 TO RL-FOG(3)
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: at noon the light in the air: strength 0.70, forward 1.5, haze 0.0016, reach 48, the projection's terms, the fog colour, haze reach 256 (x 10000)" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "7000 15000 16 480000 10000 -10000 -5000 -500 2500 5000 7500 2560000 " TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-R
     PERFORM VARYING WS-I FROM 53 BY 1 UNTIL WS-I > 64
         COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(WS-I) * 10000
         STRING FUNCTION TRIM(WS-E(1)) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-R
     END-PERFORM
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "vibrant frame: the saturation 0.15 (float 52), the direct light's sky level 3/15 (float 40), the open air's share 0.05 (float 44) (x 1000)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 150200050 TO TL-EXPECTED-N
     COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(52) * 1000
     COMPUTE WS-E(2) ROUNDED = RL-VB-PARAM(40) * 1000
     COMPUTE WS-E(3) ROUNDED = RL-VB-PARAM(44) * 1000
     COMPUTE TL-OBSERVED-N = FUNCTION NUMVAL(WS-E(1)) * 1000000 + FUNCTION NUMVAL(WS-E(2)) * 1000 + FUNCTION NUMVAL(WS-E(3))
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "vibrant frame: the second map: 128 blocks each way (float 8 = 64/128, its matrix 1/128 a block), at the eye's place the same centre (floats 3 and 4 are 0)" TO TL-CASE
     MOVE 500008 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-VB-PARAM(8) * 1000000 + RL-SH-FAR-LIGHT(9) * 1024 + (RL-VB-PARAM(3) + RL-VB-PARAM(4)) * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "T" TO TL-MODE
     MOVE "vibrant frame: at noon in the vibrant mode: on, weight 1, light (0, 1, 0) in view space, the sun's direct part 0.80 x (1.00, 0.94, 0.82), a shadow pass" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "1 1000 0 1000 0 800 752 656 1" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-R
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
         EVALUATE WS-I
             WHEN 1 COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(5)
             WHEN 2 COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(6) * 1000
             WHEN 3 COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(9) * 1000
             WHEN 4 COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(10) * 1000
             WHEN 5 COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(11) * 1000
             WHEN 6 COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(17) * 1000
             WHEN 7 COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(18) * 1000
             WHEN OTHER COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(19) * 1000
         END-EVALUATE
         STRING FUNCTION TRIM(WS-E(1)) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-R
     END-PERFORM
     MOVE RL-SH-ON TO WS-E(1)
     STRING FUNCTION TRIM(WS-E(1)) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-R
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "vibrant frame: the matrix takes the view position (0, -5, 0) to the map's centre (clip 0 0) at depth 261/512" TO TL-CASE
     MOVE "0 0 509766" TO TL-EXPECTED
     MOVE 0 TO WS-P(1) WS-P(3)
     MOVE -5 TO WS-P(2)
     PERFORM SHOW-VIEW
     MOVE "vibrant frame: the view position (8, 0, 16) is the point (-8, 0, 16): clip x 16/64, y -8/64, depth 1/2" TO TL-CASE
     MOVE "250000 -125000 500000" TO TL-EXPECTED
     MOVE 8 TO WS-P(1)
     MOVE 0 TO WS-P(2)
     MOVE 16 TO WS-P(3)
     PERFORM SHOW-VIEW
     MOVE 180 TO SK-SUN-ANGLE
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: at midnight the light is the moon: weight 1, the direct part 0.80 x 0.12 x (0.60, 0.75, 1.00)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1000058072096 TO TL-EXPECTED-N
     COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(6) * 1000
     COMPUTE WS-E(2) ROUNDED = RL-VB-PARAM(17) * 1000
     COMPUTE WS-E(3) ROUNDED = RL-VB-PARAM(18) * 1000
     COMPUTE WS-E(4) ROUNDED = RL-VB-PARAM(19) * 1000
     COMPUTE TL-OBSERVED-N = FUNCTION NUMVAL(WS-E(1)) * 1000000000 + FUNCTION NUMVAL(WS-E(2)) * 1000000 + FUNCTION NUMVAL(WS-E(3)) * 1000 + FUNCTION NUMVAL(WS-E(4))
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 90 TO SK-SUN-ANGLE
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: with the sun on the horizon the mode is on with no direct part, and the frame has no shadow pass and no light in the air" TO TL-CASE
     MOVE 10 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = RL-VB-PARAM(5) * 10 + RL-SH-ON + RL-VB-PARAM(17) * 1000 + RL-VB-PARAM(56) + RL-VB-PARAM(53) * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The shadow stands still (CC-0071, eighth stage). The afternoon sun at 35 degrees from overhead, the player's feet on the ground at
*>   height 200 far from the world's origin, the eye still; a caster's edge at (1003.37, 201): its place in the map rounded to a texel
*>   boundary, and from there along the light down to the ground at 200, is the shadow edge's x. Over 40 ticks (0.015 degrees each) the
*>   true edge moves 0.0153 block to the east; a texel of the map is 0.0625 x 1.4142 block of the ground there.
     MOVE 1 TO SK-BODY-ALPHA
     MOVE 1000.3 TO WS-EYE(1)
     MOVE 201.62 TO WS-EYE(2)
     MOVE 1000.7 TO WS-EYE(3)
     MOVE 200 TO PL-Y
     MOVE 1 TO PL-ON-GROUND
     MOVE 0 TO WS-BACK
     PERFORM VARYING WS-T FROM 0 BY 1 UNTIL WS-T > 39
         COMPUTE SK-SUN-ANGLE = 35 + 0.015 * WS-T
         CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
         COMPUTE WS-CY = RL-SH-LIGHT(2) * (1003.37 - WS-EYE(1)) + RL-SH-LIGHT(6) * (201 - WS-EYE(2)) + RL-SH-LIGHT(14)
         COMPUTE WS-TEXEL = FUNCTION INTEGER((WS-CY * 0.5 + 0.5) * 2048 + 0.5)
         COMPUTE WS-XE = WS-EYE(1) + (WS-TEXEL / 1024 - 1 - RL-SH-LIGHT(6) * (200 - WS-EYE(2)) - RL-SH-LIGHT(14)) / RL-SH-LIGHT(2)
         IF WS-T = 0
             MOVE WS-XE TO WS-XE-FIRST
         ELSE
             IF WS-XE < WS-XE-PREV - 0.000001
                 ADD 1 TO WS-BACK
             END-IF
         END-IF
         MOVE WS-XE TO WS-XE-PREV
     END-PERFORM
     MOVE "vibrant frame: a still eye, 40 ticks of the afternoon: the edge of a one-block caster's shadow on the player's ground never steps back (0 of 39 steps)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BACK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "vibrant frame: over the 40 ticks the edge moves east by no more than the sun's own 0.0153 block and one texel of the ground (0.0884): 0 to 1037 (x 10000)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-XE - WS-XE-FIRST >= -0.000001 AND WS-XE - WS-XE-FIRST <= 0.1037
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "vibrant frame: the map's second half extent is 64 x the stretch x the light's height: 73.61 blocks at 35.585 degrees (stretch 1.4142), a ground texel 0.0884 block" TO TL-CASE
     MOVE 7361 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = 100 / FUNCTION SQRT(RL-SH-LIGHT(2) ** 2 + RL-SH-LIGHT(6) ** 2)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "vibrant frame: the second map's clip place of a point is the first's x float 8 + floats 3 and 4 along both axes (differences 0, x 1000000)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE WS-CLIP(1) = RL-SH-LIGHT(1) * 5 + RL-SH-LIGHT(5) * -3 + RL-SH-LIGHT(9) * 7 + RL-SH-LIGHT(13)
     COMPUTE WS-CLIP(2) = RL-SH-LIGHT(2) * 5 + RL-SH-LIGHT(6) * -3 + RL-SH-LIGHT(10) * 7 + RL-SH-LIGHT(14)
     COMPUTE WS-P(1) = RL-SH-FAR-LIGHT(1) * 5 + RL-SH-FAR-LIGHT(5) * -3 + RL-SH-FAR-LIGHT(9) * 7 + RL-SH-FAR-LIGHT(13)
     COMPUTE WS-P(2) = RL-SH-FAR-LIGHT(2) * 5 + RL-SH-FAR-LIGHT(6) * -3 + RL-SH-FAR-LIGHT(10) * 7 + RL-SH-FAR-LIGHT(14)
     COMPUTE TL-OBSERVED-N ROUNDED = FUNCTION ABS(WS-P(1) - WS-CLIP(1) * RL-VB-PARAM(8) - RL-VB-PARAM(3)) * 1000000
         + FUNCTION ABS(WS-P(2) - WS-CLIP(2) * RL-VB-PARAM(8) - RL-VB-PARAM(4)) * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The ground the grid is fixed to is where the player last stood: in the air the plane is kept, on new ground it follows.
     MOVE RL-SH-LIGHT(14) TO WS-KEPT
     MOVE 207 TO PL-Y
     MOVE 0 TO PL-ON-GROUND
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: with the player in the air (feet at 207) the grid keeps the ground they left (plane 200, the matrix unchanged)" TO TL-CASE
     MOVE 200000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-SH-PLANE * 1000 + FUNCTION ABS(RL-SH-LIGHT(14) - WS-KEPT) * 1000000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO PL-ON-GROUND
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "vibrant frame: once the player stands at 207 the grid is fixed to that ground (plane 207)" TO TL-CASE
     MOVE 207000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-SH-PLANE * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "vibrant frame: the second half extent at noon is 64 blocks (stretch 1), with the light on the horizon 64 x 0.8409 (the stretch's limit): 6400 5382" TO TL-CASE
     MOVE 64005382 TO TL-EXPECTED-N
     MOVE 0 TO SK-SUN-ANGLE
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     COMPUTE WS-E(1) ROUNDED = 100 / FUNCTION SQRT(RL-SH-LIGHT(2) ** 2 + RL-SH-LIGHT(6) ** 2)
     MOVE 90 TO SK-SUN-ANGLE
     CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     COMPUTE WS-E(2) ROUNDED = 100 / FUNCTION SQRT(RL-SH-LIGHT(2) ** 2 + RL-SH-LIGHT(6) ** 2)
     COMPUTE TL-OBSERVED-N = FUNCTION NUMVAL(WS-E(1)) * 10000 + FUNCTION NUMVAL(WS-E(2))
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Where the stretch changes (the light's height 0.8409: between 32.75 and 32.77 degrees) the grid changes once: the same edge on the
*>   player's ground (plane 200 again) moves by less than a texel of the coarser grid (0.0884 block).
     MOVE 200 TO PL-Y
     PERFORM VARYING WS-T FROM 0 BY 1 UNTIL WS-T > 1
         COMPUTE SK-SUN-ANGLE = 32.75 + 0.02 * WS-T
         CALL "VIBRANT-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
         COMPUTE WS-CY = RL-SH-LIGHT(2) * (1003.37 - WS-EYE(1)) + RL-SH-LIGHT(6) * (201 - WS-EYE(2)) + RL-SH-LIGHT(14)
         COMPUTE WS-TEXEL = FUNCTION INTEGER((WS-CY * 0.5 + 0.5) * 2048 + 0.5)
         MOVE WS-XE TO WS-XE-PREV
         COMPUTE WS-XE = WS-EYE(1) + (WS-TEXEL / 1024 - 1 - RL-SH-LIGHT(6) * (200 - WS-EYE(2)) - RL-SH-LIGHT(14)) / RL-SH-LIGHT(2)
         COMPUTE WS-E(WS-T + 1) ROUNDED = 100 / FUNCTION SQRT(RL-SH-LIGHT(2) ** 2 + RL-SH-LIGHT(6) ** 2)
     END-PERFORM
     MOVE "vibrant frame: across the change of the stretch (second half extents 53.83 and 76.11) the edge on the player's ground moves less than 0.0884 block" TO TL-CASE
     MOVE 538376111 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = FUNCTION NUMVAL(WS-E(1)) * 100000 + FUNCTION NUMVAL(WS-E(2)) * 10
     IF FUNCTION ABS(WS-XE - WS-XE-PREV) < 0.0884
         ADD 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   SHADOW-MATRIX with its own second half extent and a shift of the grid: light from (-0.6, 0.8, 0), second half extent 64 x 0.8 (a
*>   texel is 1/16 block of level ground along X), the grid fixed to the ground at 200 (shift 200 x -0.6): the ground point
*>   (1003.0625, 200) is on a texel boundary, 25 texels from the centre (1049), whatever the eye's place.
     MOVE -0.6 TO WS-DIR(1)
     MOVE 0.8 TO WS-DIR(2)
     MOVE 0 TO WS-DIR(3) WS-SIDE(1) WS-SIDE(2)
     MOVE 1 TO WS-SIDE(3)
     MOVE 1000.3 TO WS-EYE(1)
     MOVE 201.62 TO WS-EYE(2)
     MOVE 0 TO WS-EYE(3)
     MOVE 51.2 TO WS-HALF2
     MOVE -120 TO WS-SHIFT
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-HALF2 WS-SHIFT
     MOVE "shadow matrix: second half extent 51.2, grid fixed to the ground at 200: the ground point (1003.0625, 200) is the texel boundary 1049 (x 1000: 1049000)" TO TL-CASE
     MOVE 1049000 TO TL-EXPECTED-N
     COMPUTE WS-CY = WS-M(2) * (1003.0625 - WS-EYE(1)) + WS-M(6) * (200 - WS-EYE(2)) + WS-M(14)
     COMPUTE TL-OBSERVED-N ROUNDED = (WS-CY * 0.5 + 0.5) * 2048 * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   SHADOW-SECTION's reach along the second axis follows that axis's own half extent: with the second half extent 128 a section whose
*>   centre is 150 blocks along it is outside (reach 128 + 14), one 140 blocks along it inside.
     MOVE 0 TO WS-EYE(1) WS-EYE(2) WS-EYE(3) WS-DIR(1) WS-DIR(3)
     MOVE 1 TO WS-DIR(2)
     CALL "SHADOW-MATRIX" USING WS-DIR-TABLE WS-SIDE-TABLE WS-EYE-TABLE WS-HALF WS-SIZE WS-DEPTH WS-M-TABLE WS-CENTRE-TABLE WS-FAR-SAME WS-ZERO
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 16
         MOVE WS-M(WS-R) TO RL-SH-LIGHT(WS-R)
     END-PERFORM
     MOVE 128 TO RL-SH-HALF2
     CALL "SHADOW-PREPARE" USING CLIENT-STATE
     MOVE 0 TO RL-SH-COUNT RL-SH-FAR-COUNT
     MOVE 142 TO WS-OX
     MOVE -8 TO WS-OY WS-OZ
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE 132 TO WS-OX
     CALL "SHADOW-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ
     MOVE "shadow section: with the second half extent 128 a section 150 blocks along the second axis is not drawn, one 140 blocks along it is (count 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE RL-SH-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The mirror pass's section list (CC-0071, the planar water mirror; mirror.cob): one view plane that looks along +x, the plane 2
*>   blocks under the eye.
     MOVE 0 TO RL-MR-COUNT
     MOVE -2 TO RL-MR-DY
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
         MOVE 0 TO RL-CULL-PLANE(WS-I)
     END-PERFORM
     MOVE 1 TO RL-CULL-PLANE(1)
     MOVE 0 TO RL-MR-PAD(1) RL-MR-PAD(2) RL-MR-PAD(3) RL-MR-PAD(4)
     MOVE 10 TO WS-OX
     MOVE -100 TO WS-OY
     MOVE -8 TO WS-OZ
     CALL "MIRROR-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ WS-MR-OP WS-MR-TR
     MOVE -100 TO WS-OX
     MOVE -8 TO WS-OY
     CALL "MIRROR-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ WS-MR-OP WS-MR-TR
     MOVE 10 TO WS-OX
     CALL "MIRROR-SECTION" USING CLIENT-STATE WS-SLOT WS-OX WS-OY WS-OZ WS-MR-OP WS-MR-TR
     MOVE "mirror section: a section under the plane and one whose mirror image lies outside a view plane are not in the mirror pass, one inside is (count 1)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE RL-MR-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The votes for the mirror's plane (MIRROR-VOTE, MIRROR-FRAME) in the vibrant mode (light mode 2): the eye at height 105.9 in a world from -64; a pool at 104.89 in
*>   the section around the eye (150 quads); a sea at 62.89 in a section 40 blocks away along x and z (4000 quads).
     MOVE 2 TO CL-LIGHT-MODE
     MOVE 1 TO WS-WORLD
     MOVE 1 TO RL-VB-PARAM(24)
     MOVE 0 TO PL-EYES-WATER PL-EYES-LAVA
     MOVE -64 TO PL-MIN-Y
     MOVE 0 TO WS-EYE(1) WS-EYE(3)
     MOVE 105.9 TO WS-EYE(2)
     MOVE 0 TO RL-MR-VOTE-COUNT
     MOVE 8 TO WS-MR-S
     MOVE 14.89 TO WS-MR-Y
     MOVE 4000 TO WS-MR-N
     MOVE 40 TO WS-OX WS-OZ
     MOVE -57.9 TO WS-OY
     CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     MOVE 11 TO WS-MR-S
     MOVE 8.89 TO WS-MR-Y
     MOVE 150 TO WS-MR-N
     MOVE -2 TO WS-OX
     MOVE -3 TO WS-OZ
     MOVE -9.9 TO WS-OY
     CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     CALL "MIRROR-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "mirror vote: a pool of 150 quads 1 block under the eye wins over a sea of 4000 quads 43 blocks under it and 40 blocks away (plane at 104.89, x 100)" TO TL-CASE
     MOVE 10489 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-MR-ON * RL-MR-LEVEL * 100
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Water above the eye (a section 20 blocks away, its water at 120.89) has no vote.
     MOVE 0 TO RL-MR-VOTE-COUNT
     MOVE 12 TO WS-MR-S
     MOVE 8.89 TO WS-MR-Y
     MOVE 4000 TO WS-MR-N
     MOVE 20 TO WS-OX WS-OZ
     MOVE 6.1 TO WS-OY
     CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     MOVE 11 TO WS-MR-S
     MOVE 150 TO WS-MR-N
     MOVE -40 TO WS-OX WS-OZ
     MOVE -9.9 TO WS-OY
     CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     CALL "MIRROR-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "mirror vote: water above the eye (4000 quads) has no vote, a pool under the eye 24 blocks away is the plane (104.89, x 100)" TO TL-CASE
     MOVE 10489 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-MR-ON * RL-MR-LEVEL * 100
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Eight heights of far water (sections 100 blocks away, 1700 down to 1000 quads: the last is the weakest), a ninth that is weaker than each of them (1 quad),
*>   then the pool around the eye as the tenth height: the pool takes the place of the weakest of the eight.
     MOVE 0 TO RL-MR-VOTE-COUNT
     MOVE 100 TO WS-OX WS-OZ
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
         MOVE WS-I TO WS-MR-S
         MOVE 3.89 TO WS-MR-Y
         COMPUTE WS-MR-N = 1800 - WS-I * 100
         COMPUTE WS-OY = (WS-I - 1) * 16 - 64 - 105.9
         CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     END-PERFORM
     MOVE 10 TO WS-MR-S
     MOVE 1 TO WS-MR-N
     MOVE -25.9 TO WS-OY
     CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     MOVE 11 TO WS-MR-S
     MOVE 8.89 TO WS-MR-Y
     MOVE 150 TO WS-MR-N
     MOVE -2 TO WS-OX
     MOVE -3 TO WS-OZ
     MOVE -9.9 TO WS-OY
     CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     CALL "MIRROR-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "mirror vote: after eight heights of far water and a weaker ninth, the pool around the eye as the tenth height is the plane (104.89, x 100)" TO TL-CASE
     MOVE 10489 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-MR-ON * RL-MR-LEVEL * 100
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The plane's height for the shaders is that from the origin of the view as drawn (CC-0135): with the world's up direction (0, 0.8, 0.6) in the view and the
*>   view's origin moved by (0, 0.1, 0.05) (the bob), the pool 1.01 under the eye lies 1.01 - 0.08 - 0.03 = 0.9 under that origin; RL-MR-DY stays the height from the eye.
     MOVE 0 TO RL-VIEW(5) RL-VIEW(13)
     MOVE 0.8 TO RL-VIEW(6)
     MOVE 0.6 TO RL-VIEW(7)
     MOVE 0.1 TO RL-VIEW(14)
     MOVE 0.05 TO RL-VIEW(15)
     MOVE 0 TO RL-MR-VOTE-COUNT
     MOVE 11 TO WS-MR-S
     MOVE 8.89 TO WS-MR-Y
     MOVE 150 TO WS-MR-N
     MOVE -2 TO WS-OX
     MOVE -3 TO WS-OZ
     MOVE -9.9 TO WS-OY
     CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     CALL "MIRROR-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "mirror frame: a view whose origin the bob moved 0.11 up along the world's up direction has the plane 0.9 under it (float 36, x 1000)" TO TL-CASE
     MOVE -900 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-MR-ON * RL-VB-PARAM(36) * 1000
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "mirror frame: the plane's height from the eye stays 1.01 under it in that view (x 100)" TO TL-CASE
     MOVE -101 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-MR-ON * RL-MR-DY * 100
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A view whose origin lies on the plane's other side has no plane.
     MOVE 2 TO RL-VIEW(14)
     MOVE 0 TO RL-MR-VOTE-COUNT
     MOVE 11 TO WS-MR-S
     MOVE 8.89 TO WS-MR-Y
     MOVE 150 TO WS-MR-N
     MOVE -2 TO WS-OX
     MOVE -3 TO WS-OZ
     MOVE -9.9 TO WS-OY
     CALL "MIRROR-VOTE" USING CLIENT-STATE WS-MR-S WS-MR-Y WS-MR-N WS-OX WS-OY WS-OZ
     CALL "MIRROR-FRAME" USING CLIENT-STATE WS-WORLD WS-PV-TABLE WS-EYE-TABLE
     MOVE "mirror frame: a view whose origin the view effects moved under the plane has no mirror pass (on 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE RL-MR-ON TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO RETURN-CODE
     STOP RUN.

*> VIBRANT-TONE of SK-SUN-ANGLE and WS-STRENGTH equals TL-EXPECTED (the case TL-CASE).
 SHOW-LIGHT-TONE.
     CALL "VIBRANT-TONE" USING CLIENT-STATE WS-STRENGTH WS-TONE-TABLE
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-R
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
         IF WS-I = 8
             COMPUTE WS-E(1) ROUNDED = WS-TONE(WS-I) * 10000
         ELSE
             COMPUTE WS-E(1) ROUNDED = WS-TONE(WS-I) * 1000
         END-IF
         STRING FUNCTION TRIM(WS-E(1)) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-R
     END-PERFORM
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> Projection x view of a camera at the eye looking along +Z with p00 = 1, p11 = -1 (y down in clip space) and clip w = z:
*> right is -X (render-list.cob), so clip x = -x, clip y = -y, clip w = z.
 SET-PV.
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 16
         MOVE 0 TO WS-PV(WS-R) RL-PROJ(WS-R)
     END-PERFORM
     MOVE 1 TO RL-PROJ(1)
     MOVE -1 TO RL-PROJ(6)
     MOVE -1 TO WS-PV(1)
     MOVE -1 TO WS-PV(6)
     MOVE 1 TO WS-PV(12)
     MOVE 0 TO WS-EYE(1) WS-EYE(2) WS-EYE(3).

*> The clip position (x 1000000) of the view position WS-P under the matrix of the parameter block (floats 21 to 36).
 SHOW-VIEW.
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 3
         COMPUTE WS-CLIP(WS-R) = RL-VB-PARAM(20 + WS-R) * WS-P(1) + RL-VB-PARAM(24 + WS-R) * WS-P(2) + RL-VB-PARAM(28 + WS-R) * WS-P(3)
             + RL-VB-PARAM(32 + WS-R)
         COMPUTE WS-E(WS-R) ROUNDED = WS-CLIP(WS-R) * 1000000
     END-PERFORM
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The texel (x 1000) and the depth (x 1000000) of the world point WS-P under the matrix WS-M of the eye WS-EYE.
 SHOW-TEXEL.
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 3
         COMPUTE WS-Q(WS-R) = WS-P(WS-R) - WS-EYE(WS-R)
     END-PERFORM
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 3
         COMPUTE WS-CLIP(WS-R) = WS-M(WS-R) * WS-Q(1) + WS-M(4 + WS-R) * WS-Q(2) + WS-M(8 + WS-R) * WS-Q(3) + WS-M(12 + WS-R)
     END-PERFORM
     COMPUTE WS-E(1) ROUNDED = (WS-CLIP(1) * 0.5 + 0.5) * WS-SIZE * 1000
     COMPUTE WS-E(2) ROUNDED = (WS-CLIP(2) * 0.5 + 0.5) * WS-SIZE * 1000
     COMPUTE WS-E(3) ROUNDED = WS-CLIP(3) * 1000000
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The tone part of the parameter block as text: floats 45 to 49 in thousandths, 50, 51 in thousandths, then float 5.
 SHOW-TONE.
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-R
     PERFORM VARYING WS-I FROM 45 BY 1 UNTIL WS-I > 51
         COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(WS-I) * 1000
         STRING FUNCTION TRIM(WS-E(1)) " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-R
     END-PERFORM
     COMPUTE WS-E(1) ROUNDED = RL-VB-PARAM(5)
     STRING FUNCTION TRIM(WS-E(1)) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-R.

 SHOW-SUN.
     COMPUTE WS-E(1) ROUNDED = WS-DIR(1) * 1000
     COMPUTE WS-E(2) ROUNDED = WS-DIR(2) * 1000
     COMPUTE WS-E(3) ROUNDED = WS-DIR(3) * 1000
     COMPUTE WS-E(4) ROUNDED = WS-STRENGTH * 1000
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " " FUNCTION TRIM(WS-E(4)) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-SHADOW.

 COPY CLTEST.
