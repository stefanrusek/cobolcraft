*> The first-person water overlay (docs/protocol/57-client-closures-1-rendering-and-animation.md sections 1.5 and 1.6a; CC-0146): with the local player's
*> eyes in water, in first person and not as a spectator, one quad of textures/misc/underwater.png lies over the finished world and hand, under the fire
*> overlay and the GUI.
*>   WATER-OVERLAY-TEXTURE-BUILD USING CLIENT-STATE: loads assets/minecraft/textures/misc/underwater.png of the pack stack into UW (RGBA; texture 7,
*>     CC-TEX-SCREEN: its own texture, repeat wrapping, nearest, no mip chain) and marks it for upload (AT-UPLOAD 8); an image no pack has is not loaded
*>     (width 0): no overlay is drawn then.
*>   WATER-OVERLAY-MESH USING CLIENT-STATE, world (BINARY-LONG, 1 = the world is drawn behind the screen): RL-HW-COUNT and RL-HW-VERTEX for this frame
*>     (0 when nothing is drawn).
*> Condition (1.6a): a world, the first person view (CL-CAMERA 0), the local player not sleeping (PL-SLEEP) and not a spectator (PL-MODE 3), and its eye
*> flag for water (PL-EYES-WATER: the flag of the tick's fluid update, the one that drives the water vision; not the fog's test).
*> Geometry: the camera space of the hand pass (+x right, +y up, looking along -z): x and y from -1 to 1 at z = -0.5; corners in the order (-1, -1),
*> (1, -1), (1, 1), (-1, 1), the six vertices 1 2 3 1 3 4.
*> Texture coordinates: (uO + 4, vO + 4), (uO, vO + 4), (uO, vO), (uO + 4, vO) with uO = -yaw / 64 and vO = pitch / 64 (the player's angles of the
*> current tick, in degrees, the yaw not wrapped): four repeats across the quad.
*> Colour: alpha floor(0.1 x 255) = 25 of 255; red = green = blue = floor(b0 x 255) of 255 with b0 = c + a x (1 - c), c = l / (4 - 3 l), l = L / 15,
*> a the dimension type's ambient_light (PL-AMBIENT) and L the raw brightness of the cell of the eye of the current tick (LEVEL-RAW-BRIGHTNESS: the
*> larger of the block light and the sky light less the sky darkness). The UI pipeline draws it: texel x colour, alpha blended, no light map and no fog.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WATER-OVERLAY-TEXTURE-BUILD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-PATH                PIC X(256).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-IMAGE               PIC X(1048576).
 01 WS-CAPACITY            BINARY-LONG VALUE 1048576.
 01 WS-W                   BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-BYTES               BINARY-LONG.
 01 B-COPY                 PIC X(1048576) BASED.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE SPACES TO WS-PATH
     MOVE "assets/minecraft/textures/misc/underwater.png" TO WS-PATH
     MOVE 45 TO WS-LENGTH
     CALL "PACK-IMAGE" USING CLIENT-STATE WS-PATH WS-LENGTH WS-IMAGE WS-CAPACITY WS-W WS-H WS-FOUND
     IF UW-ADDR NOT = NULL
         FREE UW-ADDR
     END-IF
     MOVE NULL TO UW-ADDR
     MOVE 0 TO UW-W UW-H
     IF WS-FOUND = 1
         COMPUTE WS-BYTES = WS-W * WS-H * 4
         ALLOCATE WS-BYTES CHARACTERS RETURNING UW-ADDR
         SET ADDRESS OF B-COPY TO UW-ADDR
         MOVE WS-IMAGE(1:WS-BYTES) TO B-COPY(1:WS-BYTES)
         MOVE WS-W TO UW-W
         MOVE WS-H TO UW-H
         MOVE 1 TO AT-UPLOAD(8)
     END-IF
     GOBACK.
 END PROGRAM WATER-OVERLAY-TEXTURE-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WATER-OVERLAY-MESH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-POSE                BINARY-LONG.
 01 WS-EYE                 FLOAT-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-BRIGHT              BINARY-LONG.
 01 WS-LEVEL               FLOAT-SHORT.
 01 WS-CURVE               FLOAT-SHORT.
 01 WS-B0                  FLOAT-SHORT.
 01 WS-CHANNEL             BINARY-LONG.
 01 WS-ALPHA               BINARY-LONG.
 01 WS-UO                  FLOAT-LONG.
 01 WS-VO                  FLOAT-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-CORNERS.
    05 WS-C OCCURS 4 TIMES.
       10 WS-X             FLOAT-SHORT.
       10 WS-Y             FLOAT-SHORT.
       10 WS-U             FLOAT-SHORT.
       10 WS-V             FLOAT-SHORT.
 01 WS-ORDER-DATA          PIC X(6) VALUE "123134".
 01 WS-ORDER REDEFINES WS-ORDER-DATA.
    05 WS-ORD              PIC 9 OCCURS 6 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-WORLD                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-WORLD.
     MOVE 0 TO RL-HW-COUNT
     IF L-WORLD NOT = 1 OR PL-EYES-WATER NOT = 1 OR CL-CAMERA NOT = 0 OR PL-MODE = 3 OR PL-SLEEP = 1 OR UW-W = 0
         GOBACK
     END-IF
*>   The light at the eye of the current tick.
     MOVE PL-POSE TO WS-POSE
     CALL "PHYS-EYE" USING WS-POSE WS-EYE
     COMPUTE WS-CX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-CY = FUNCTION INTEGER(PL-Y + WS-EYE)
     COMPUTE WS-CZ = FUNCTION INTEGER(PL-Z)
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE WS-CX WS-CY WS-CZ WS-BRIGHT
     COMPUTE WS-LEVEL = WS-BRIGHT / 15
     COMPUTE WS-CURVE = WS-LEVEL / (4 - 3 * WS-LEVEL)
     COMPUTE WS-B0 = WS-CURVE + PL-AMBIENT * (1 - WS-CURVE)
     COMPUTE WS-CHANNEL = FUNCTION INTEGER(WS-B0 * 255)
     COMPUTE WS-ALPHA = FUNCTION INTEGER(0.1 * 255)
     COMPUTE WS-UO = 0 - PL-YAW / 64
     COMPUTE WS-VO = PL-PITCH / 64
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 4
         MOVE -1 TO WS-X(WS-K)
         COMPUTE WS-U(WS-K) = WS-UO + 4
         IF WS-K = 2 OR WS-K = 3
             MOVE 1 TO WS-X(WS-K)
             MOVE WS-UO TO WS-U(WS-K)
         END-IF
         MOVE -1 TO WS-Y(WS-K)
         COMPUTE WS-V(WS-K) = WS-VO + 4
         IF WS-K >= 3
             MOVE 1 TO WS-Y(WS-K)
             MOVE WS-VO TO WS-V(WS-K)
         END-IF
     END-PERFORM
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 6
         MOVE WS-ORD(WS-K) TO WS-N
         ADD 1 TO RL-HW-COUNT
         MOVE WS-X(WS-N) TO RL-HW-X(RL-HW-COUNT)
         MOVE WS-Y(WS-N) TO RL-HW-Y(RL-HW-COUNT)
         MOVE -0.5 TO RL-HW-Z(RL-HW-COUNT)
         MOVE WS-U(WS-N) TO RL-HW-U(RL-HW-COUNT)
         MOVE WS-V(WS-N) TO RL-HW-V(RL-HW-COUNT)
         MOVE 1 TO RL-HW-B(RL-HW-COUNT)
         COMPUTE RL-HW-A(RL-HW-COUNT) = WS-ALPHA / 255
         MOVE 0 TO RL-HW-SKY(RL-HW-COUNT)
         COMPUTE RL-HW-R(RL-HW-COUNT) = WS-CHANNEL / 255
         MOVE RL-HW-R(RL-HW-COUNT) TO RL-HW-G(RL-HW-COUNT) RL-HW-BLUE(RL-HW-COUNT)
     END-PERFORM
     GOBACK.
 END PROGRAM WATER-OVERLAY-MESH.
