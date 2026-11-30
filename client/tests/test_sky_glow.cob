*> Implementation test of the vibrant mode's sky at a low sun (CC-0071; client/src/sky-render.cob SKY-GLOW-MESH, SKY-BODIES-MESH,
*> SKY-RENDER-BEHIND): the glow fan round the horizon point on the sun's side and the sun sprite's factor and tint by the sun's height.
*> The expected numbers are worked out here from the design values of the ticket's list (glow: alpha 0.70 at the elevation sine 0.05,
*> to 0 over 0.40 above and 0.25 below it; colour 1, 0.55, 0.22; the fan 160 wide, 70 tall, its ring at 60 of the centre's 100; sun
*> sprite x 1.4, its tint 1, 0.92, 0.75 at the horizon and white from the elevation sine 0.60).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-SKY-GLOW.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-ALPHA               FLOAT-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-ADDR                POINTER.
 01 WS-ANGLE               FLOAT-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-PV-TABLE.
    05 WS-PV               FLOAT-LONG OCCURS 16 TIMES.
 01 WS-F1                  PIC -(3)9.999.
 01 WS-F2                  PIC -(3)9.999.
 01 WS-F3                  PIC -(3)9.999.
 01 WS-F4                  PIC -(3)9.999.
 01 B-VERTEX BASED.
    05 B-V OCCURS 48 TIMES.
       10 B-X              FLOAT-SHORT.
       10 B-Y              FLOAT-SHORT.
       10 B-Z              FLOAT-SHORT.
       10 B-U              FLOAT-SHORT.
       10 B-V-TEX          FLOAT-SHORT.
       10 B-B              FLOAT-SHORT.
       10 B-A              FLOAT-SHORT.
       10 B-SKY            FLOAT-SHORT.
       10 B-R              FLOAT-SHORT.
       10 B-G              FLOAT-SHORT.
       10 B-BLUE           FLOAT-SHORT.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE 64 TO UA-W UA-H
     MOVE 0 TO AT-SPRITE-COUNT
     MOVE 1 TO SK-BODY-ALPHA

*>   The sun 10 degrees above the western horizon (angle 80: elevation sine 0.17365): 0.70 x (1 - (0.17365 - 0.05) / 0.40) = 0.484.
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     MOVE 80 TO SK-SUN-ANGLE
     CALL "SKY-GLOW-MESH" USING CLIENT-STATE WS-ALPHA WS-COUNT WS-ADDR WS-ANGLE
     MOVE "sky glow: vibrant, the sun 10 degrees up in the west: alpha 0.484 (x 1000), 48 vertices, the fan's frame at angle 90" TO TL-CASE
     MOVE "N" TO TL-MODE
     COMPUTE TL-OBSERVED-N = FUNCTION INTEGER(WS-ALPHA * 1000 + 0.5) * 100000 + WS-COUNT * 1000 + WS-ANGLE
     COMPUTE TL-EXPECTED-N = 484 * 100000 + 48 * 1000 + 90
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     SET ADDRESS OF B-VERTEX TO WS-ADDR
     MOVE "sky glow: the first triangle: the centre (0, 100, 0) with the alpha, then the ring at (160, 60, 0) and (147.821, 60, -26.788) with alpha 0" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED TL-EXPECTED
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         COMPUTE WS-F1 ROUNDED = B-X(WS-I)
         COMPUTE WS-F2 ROUNDED = B-Y(WS-I)
         COMPUTE WS-F3 ROUNDED = B-Z(WS-I)
         COMPUTE WS-F4 ROUNDED = B-A(WS-I)
         STRING FUNCTION TRIM(TL-OBSERVED) " " FUNCTION TRIM(WS-F1) "," FUNCTION TRIM(WS-F2) "," FUNCTION TRIM(WS-F3) ","
             FUNCTION TRIM(WS-F4) DELIMITED BY SIZE INTO TL-OBSERVED
     END-PERFORM
     MOVE "0.000,100.000,0.000,0.484 160.000,60.000,0.000,0.000 147.821,60.000,-26.788,0.000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "sky glow: every vertex is the UI atlas swatch (4 / 64, 60 / 64) tinted 1, 0.55, 0.22; the last ring point closes the fan at (160, 60, 0)" TO TL-CASE
     MOVE SPACES TO TL-OBSERVED TL-EXPECTED
     COMPUTE WS-F1 ROUNDED = B-U(48)
     COMPUTE WS-F2 ROUNDED = B-V-TEX(48)
     COMPUTE WS-F3 ROUNDED = B-G(48)
     COMPUTE WS-F4 ROUNDED = B-BLUE(48)
     STRING FUNCTION TRIM(WS-F1) "," FUNCTION TRIM(WS-F2) "," FUNCTION TRIM(WS-F3) "," FUNCTION TRIM(WS-F4) DELIMITED BY SIZE
         INTO TL-OBSERVED
     COMPUTE WS-F1 ROUNDED = B-R(48)
     COMPUTE WS-F2 ROUNDED = B-X(48)
     COMPUTE WS-F3 ROUNDED = B-Z(48)
     COMPUTE WS-F4 ROUNDED = B-B(48)
     STRING FUNCTION TRIM(TL-OBSERVED) " " FUNCTION TRIM(WS-F1) "," FUNCTION TRIM(WS-F2) "," FUNCTION TRIM(WS-F3) ","
         FUNCTION TRIM(WS-F4) DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "0.063,0.938,0.550,0.220 1.000,160.000,0.000,1.000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Rising in the east (angle 280: the same height) the fan's frame is at angle 270; a rain level of 0.5 halves the alpha.
     MOVE 280 TO SK-SUN-ANGLE
     MOVE 0.5 TO SK-BODY-ALPHA
     CALL "SKY-GLOW-MESH" USING CLIENT-STATE WS-ALPHA WS-COUNT WS-ADDR WS-ANGLE
     MOVE "sky glow: the sun 10 degrees up in the east with a rain level of 0.5: alpha 0.242 (x 1000), the frame at angle 270" TO TL-CASE
     MOVE "N" TO TL-MODE
     COMPUTE TL-OBSERVED-N = FUNCTION INTEGER(WS-ALPHA * 1000 + 0.5) * 100000 + WS-COUNT * 1000 + WS-ANGLE
     COMPUTE TL-EXPECTED-N = 242 * 100000 + 48 * 1000 + 270
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO SK-BODY-ALPHA

*>   10 degrees below the horizon (angle 100: sine -0.17365): 0.70 x (1 - (0.05 + 0.17365) / 0.25) = 0.074.
     MOVE 100 TO SK-SUN-ANGLE
     CALL "SKY-GLOW-MESH" USING CLIENT-STATE WS-ALPHA WS-COUNT WS-ADDR WS-ANGLE
     MOVE "sky glow: the sun 10 degrees below the western horizon: alpha 0.074 (x 1000)" TO TL-CASE
     COMPUTE TL-OBSERVED-N = FUNCTION INTEGER(WS-ALPHA * 1000 + 0.5) * 100000 + WS-COUNT * 1000 + WS-ANGLE
     COMPUTE TL-EXPECTED-N = 74 * 100000 + 48 * 1000 + 90
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   No glow at noon, at midnight, or in another mode.
     MOVE 0 TO SK-SUN-ANGLE
     CALL "SKY-GLOW-MESH" USING CLIENT-STATE WS-ALPHA WS-COUNT WS-ADDR WS-ANGLE
     MOVE "sky glow: at noon there is no glow (alpha 0, no vertex)" TO TL-CASE
     COMPUTE TL-OBSERVED-N = FUNCTION INTEGER(WS-ALPHA * 1000 + 0.5) * 100000 + WS-COUNT
     MOVE 0 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 180 TO SK-SUN-ANGLE
     CALL "SKY-GLOW-MESH" USING CLIENT-STATE WS-ALPHA WS-COUNT WS-ADDR WS-ANGLE
     MOVE "sky glow: at midnight there is no glow" TO TL-CASE
     COMPUTE TL-OBSERVED-N = FUNCTION INTEGER(WS-ALPHA * 1000 + 0.5) * 100000 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 80 TO SK-SUN-ANGLE
     MOVE CC-LIGHT-VANILLA TO CL-LIGHT-MODE
     CALL "SKY-GLOW-MESH" USING CLIENT-STATE WS-ALPHA WS-COUNT WS-ADDR WS-ANGLE
     MOVE "sky glow: the vanilla mode has no glow at a low sun" TO TL-CASE
     COMPUTE TL-OBSERVED-N = FUNCTION INTEGER(WS-ALPHA * 1000 + 0.5) * 100000 + WS-COUNT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The sun's sprite (here the flat swatch, tint 1, 0.95, 0.6): in vibrant x 1.4 and x the tint by the height: at the sine 0.17365
*>   green 0.92 + 0.08 x 0.17365 / 0.60 = 0.9432, blue 0.75 + 0.25 x 0.2894 = 0.8224; white from the sine 0.60; below the horizon the
*>   horizon's tint. The other modes keep the sprite as it is.
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     CALL "SKY-BODIES-MESH" USING CLIENT-STATE
     MOVE "sky glow: the vibrant sun 10 degrees up: tint 1.400, 0.95 x 1.320 = 1.254, 0.6 x 1.151 = 0.691" TO TL-CASE
     PERFORM SUN-TINT
     MOVE "1.400,1.254,0.691" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO SK-SUN-ANGLE
     CALL "SKY-BODIES-MESH" USING CLIENT-STATE
     MOVE "sky glow: the vibrant sun at noon: 1.4 x the sprite's tint (1.400, 1.330, 0.840)" TO TL-CASE
     PERFORM SUN-TINT
     MOVE "1.400,1.330,0.840" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 100 TO SK-SUN-ANGLE
     CALL "SKY-BODIES-MESH" USING CLIENT-STATE
     MOVE "sky glow: the vibrant sun below the horizon keeps the horizon's tint (1.400, 0.95 x 1.288 = 1.224, 0.6 x 1.05 = 0.630)" TO TL-CASE
     PERFORM SUN-TINT
     MOVE "1.400,1.224,0.630" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 80 TO SK-SUN-ANGLE
     MOVE CC-LIGHT-VANILLA TO CL-LIGHT-MODE
     CALL "SKY-BODIES-MESH" USING CLIENT-STATE
     MOVE "sky glow: the vanilla sun keeps the sprite's tint (1.000, 0.950, 0.600)" TO TL-CASE
     PERFORM SUN-TINT
     MOVE "1.000,0.950,0.600" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The render list: in vibrant at tick 12000 the glow is the first sky draw (the UI pipeline, the UI atlas), before the sun; the
*>   other modes' list starts with the sun.
     MOVE 1 TO PL-HAS-SKY
     MOVE 0 TO PL-EYE-WATER PL-EYE-LAVA DX-SKYBOX PL-RAIN
     MOVE 12000 TO PL-TIME
     MOVE 24000 TO PL-DAY-TICKS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 16
         MOVE 0 TO WS-PV(WS-I)
     END-PERFORM
     MOVE 1 TO WS-PV(1) WS-PV(6) WS-PV(11) WS-PV(16)
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     MOVE 0 TO RL-DRAW-COUNT RL-UPLOAD-COUNT
     CALL "SKY-RENDER-BEHIND" USING CLIENT-STATE WS-PV-TABLE
     MOVE "sky glow: vibrant at tick 12000: the first sky draw is the glow (slot, UI pipeline, UI atlas), its upload 48 vertices, then the sun" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-OBSERVED-N
     IF RL-D-SLOT(1) = MESH-SLOT-GLOW AND RL-D-PIPELINE(1) = CC-PIPE-UI AND RL-D-TEX(1) = CC-TEX-UI
         ADD 100 TO TL-OBSERVED-N
     END-IF
     IF RL-U-SLOT(1) = MESH-SLOT-GLOW AND RL-U-COUNT(1) = 48
         ADD 10 TO TL-OBSERVED-N
     END-IF
     IF RL-D-SLOT(2) = MESH-SLOT-SUN
         ADD 1 TO TL-OBSERVED-N
     END-IF
     MOVE 111 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "sky glow: the glow's matrix is the body frame at angle 90 (identity projection: columns (0 0 1) (-1 0 0) (0 -1 0))" TO TL-CASE
     COMPUTE TL-OBSERVED-N = RL-D-MATRIX(1, 3) * 100 + RL-D-MATRIX(1, 5) * 10 + RL-D-MATRIX(1, 10)
     COMPUTE TL-EXPECTED-N = 100 - 10 - 1
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE CC-LIGHT-VANILLA TO CL-LIGHT-MODE
     MOVE 0 TO RL-DRAW-COUNT RL-UPLOAD-COUNT
     CALL "SKY-RENDER-BEHIND" USING CLIENT-STATE WS-PV-TABLE
     MOVE "sky glow: vanilla at tick 12000: the first sky draw is the sun" TO TL-CASE
     MOVE RL-D-SLOT(1) TO TL-OBSERVED-N
     MOVE MESH-SLOT-SUN TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   A list with room for the three bodies only takes no sky draw in vibrant (the glow is a fourth).
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     COMPUTE RL-DRAW-COUNT = CL-MAX-DRAWS - CL-DRAW-RESERVE - 3
     MOVE RL-DRAW-COUNT TO WS-COUNT
     MOVE 0 TO RL-UPLOAD-COUNT
     CALL "SKY-RENDER-BEHIND" USING CLIENT-STATE WS-PV-TABLE
     MOVE "sky glow: a list with room for three draws only takes no sky draw" TO TL-CASE
     COMPUTE TL-OBSERVED-N = RL-DRAW-COUNT - WS-COUNT
     MOVE 0 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SUN-TINT.
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED TL-EXPECTED
     COMPUTE WS-F1 ROUNDED = SK-BV-R(1)
     COMPUTE WS-F2 ROUNDED = SK-BV-G(1)
     COMPUTE WS-F3 ROUNDED = SK-BV-BLUE(1)
     STRING FUNCTION TRIM(WS-F1) "," FUNCTION TRIM(WS-F2) "," FUNCTION TRIM(WS-F3) DELIMITED BY SIZE INTO TL-OBSERVED.
 END PROGRAM TEST-SKY-GLOW.

 COPY CLTEST.
