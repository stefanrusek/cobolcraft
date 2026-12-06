*> The end crystal in the render path (CC-0195, CC-0196; docs/protocol/34-entity-models-7 sections 7.1, 7.2, 7.3 and 11.6): the render sequence is scale (2, 2, 2) then translate
*> (0, -0.5, 0), with no flip and no yaw; the render list of a tower crystal (show bottom true, the default) holds the outer glass, the inner glass, the cube and the base slab at the
*> documented positions; a crystal whose Set Entity Data entry 9 (BOOLEAN) is false (a crystal placed by a player) holds the three cubes only.
*> Positions: the glass centre is 2 + getY(age) blocks above the entity origin (getY = (f x f + f) x 0.4 - 1.4 with f = sin(0.2 age) / 2 + 0.5; 0.90 at age 0); the corners of the
*> outer glass (8 px cube at scale 2) are 0.5 x sqrt 3 from it, those of the inner glass 0.875 of that, those of the cube 0.765625 x 0.875 of that; the base slab (12 x 4 x 12 px at
*> scale 2) spans x and z -0.75 to 0.75 and y -1.0 to -0.5 about the entity origin.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ENTITY-CRYSTAL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CLMODELS.
 COPY TESTLIB.
 01 WS-KEY                 PIC X(112).
 01 WS-ROW-AREA            PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-X                   FLOAT-LONG VALUE 10.5.
 01 WS-Y                   FLOAT-LONG VALUE 64.
 01 WS-Z                   FLOAT-LONG VALUE 10.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-ID                  BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-G                   BINARY-LONG.
 01 WS-FROM                BINARY-LONG.
 01 WS-TO                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-VALUE               BINARY-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-GETY                FLOAT-LONG.
 01 WS-CY                  FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-WANT                FLOAT-LONG.
 01 WS-WORST               FLOAT-LONG.
 01 WS-MINX                FLOAT-LONG.
 01 WS-MAXX                FLOAT-LONG.
 01 WS-MINY                FLOAT-LONG.
 01 WS-MAXY                FLOAT-LONG.
 01 WS-MINZ                FLOAT-LONG.
 01 WS-MAXZ                FLOAT-LONG.
 01 WS-DIFF                FLOAT-LONG.
 01 WS-OPS.
    05 WS-OV               FLOAT-LONG OCCURS 64 TIMES.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     MOVE 0 TO PK-COUNT
     CALL "ENTITY-ATLAS-BUILD" USING CLIENT-STATE
     MOVE 256 TO PL-HEIGHT
     MOVE 0 TO SK-U
     MOVE 10 TO WS-EYE(1) WS-EYE(3)
     MOVE 64 TO WS-EYE(2)
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "ENTITIES-CLEAR" USING CLIENT-STATE
     MOVE "end_crystal" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     MOVE 1 TO WS-ID
     CALL "MM-SPAWN" USING CLIENT-STATE WS-ID WS-TYPE WS-X WS-Y WS-Z WS-YAW
     MOVE 1 TO WS-ROW
*>   The render sequence (34-7 7.3): two operations, scale (2, 2, 2) and translate (0, -0.5, 0); the last listed acts first on a vertex.
     CALL "ENTITY-CRYSTAL-SEQUENCE" USING CLIENT-STATE WS-ROW WS-OPS
     MOVE "implementation CC-0195 34-7 7.3 the crystal's sequence has two operations" TO TL-CASE
     COMPUTE WS-DIFF = WS-OV(1) - 2
     PERFORM CHECK-SMALL
     MOVE "implementation CC-0195 34-7 7.3 the first is scale (2, 2, 2)" TO TL-CASE
     COMPUTE WS-DIFF = FUNCTION ABS(WS-OV(2) - 2) + FUNCTION ABS(WS-OV(3) - 2) + FUNCTION ABS(WS-OV(4) - 2) + FUNCTION ABS(WS-OV(5) - 2)
     PERFORM CHECK-SMALL
     MOVE "implementation CC-0195 34-7 7.3 the second is translate (0, -0.5, 0)" TO TL-CASE
     COMPUTE WS-DIFF = FUNCTION ABS(WS-OV(6) - 1) + FUNCTION ABS(WS-OV(7)) + FUNCTION ABS(WS-OV(8) + 0.5) + FUNCTION ABS(WS-OV(9))
     PERFORM CHECK-SMALL
*>   A tower crystal (no entry 9 sent: show bottom true) at age 0.
     MOVE "implementation CC-0196 34-7 7.2 show bottom is true until told" TO TL-CASE
     MOVE EN-SB(1) TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CHECK-N
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0195 Given a tower crystal When it is drawn Then the list holds four cuboids" TO TL-CASE
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     MOVE 144 TO TL-EXPECTED-N
     PERFORM CHECK-N
     PERFORM CHECK-PARTS
     MOVE "acceptance CC-0195 at age 0 the glass centre is 0.90 above the entity origin" TO TL-CASE
     COMPUTE WS-DIFF = WS-CY - 0.9
     PERFORM CHECK-SMALL
     PERFORM CHECK-BASE
*>   The model is not flipped: the up face of the base (vertices 7 to 12 of the cuboid) is the lit top, the down face (1 to 6) the bottom.
     MOVE "acceptance CC-0195 the base's up face lies at -0.5" TO TL-CASE
     MOVE 0 TO WS-DIFF
     PERFORM VARYING WS-J FROM 115 BY 1 UNTIL WS-J > 120
         COMPUTE WS-DIFF = WS-DIFF + FUNCTION ABS(RL-EN-Y(WS-J) + WS-EYE(2) - WS-Y + 0.5)
     END-PERFORM
     PERFORM CHECK-SMALL
     MOVE "acceptance CC-0195 the base's up face is twice as bright as its down face" TO TL-CASE
     COMPUTE WS-DIFF = RL-EN-B(115) - 2 * RL-EN-B(109)
     PERFORM CHECK-SMALL
*>   The yaw of the entity does not turn the model (tower crystals have a random yaw).
     MOVE 45 TO EN-YAW(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0195 Given a crystal with yaw 45 Then the list still holds four cuboids" TO TL-CASE
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     MOVE 144 TO TL-EXPECTED-N
     PERFORM CHECK-N
     PERFORM CHECK-BASE
     MOVE 0 TO EN-YAW(1)
*>   Seven ticks later the centre has moved with getY(7) and the cubes have turned about it.
     PERFORM 7 TIMES
         CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     END-PERFORM
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0195 Given the crystal aged 7 ticks Then its age is 7" TO TL-CASE
     MOVE EN-AGE(1) TO TL-OBSERVED-N
     MOVE 7 TO TL-EXPECTED-N
     PERFORM CHECK-N
     PERFORM CHECK-PARTS
     PERFORM CHECK-BASE
*>   A crystal placed by a player: Set Entity Data entry 9 (BOOLEAN) false. The base slab is not drawn.
     MOVE 9 TO WS-INDEX
     MOVE 0 TO WS-VALUE
     CALL "MM-DATA" USING CLIENT-STATE WS-ID WS-INDEX WS-VALUE
     MOVE "acceptance CC-0196 Given entry 9 false Then show bottom is off" TO TL-CASE
     MOVE EN-SB(1) TO TL-OBSERVED-N
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CHECK-N
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0196 Given a placed crystal When it is drawn Then the list holds three cuboids" TO TL-CASE
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     MOVE 108 TO TL-EXPECTED-N
     PERFORM CHECK-N
     PERFORM CHECK-PARTS
     MOVE "acceptance CC-0196 no vertex of a placed crystal lies below the glass" TO TL-CASE
     MOVE 1 TO WS-FROM
     MOVE RL-EN-COUNT TO WS-TO
     PERFORM FIND-BOUNDS
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-MINY > WS-CY - 0.867
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Another entry of the crystal leaves the flag; entry 9 true shows the base again.
     MOVE 5 TO WS-INDEX
     MOVE 1 TO WS-VALUE
     CALL "MM-DATA" USING CLIENT-STATE WS-ID WS-INDEX WS-VALUE
     MOVE "implementation CC-0196 another BOOLEAN entry leaves show bottom" TO TL-CASE
     MOVE EN-SB(1) TO TL-OBSERVED-N
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CHECK-N
     MOVE 9 TO WS-INDEX
     CALL "MM-DATA" USING CLIENT-STATE WS-ID WS-INDEX WS-VALUE
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0196 Given entry 9 true Then the base is drawn again" TO TL-CASE
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     MOVE 144 TO TL-EXPECTED-N
     PERFORM CHECK-N
*>   Entry 9 of another entity type is not the flag.
     CALL "ENTITIES-CLEAR" USING CLIENT-STATE
     MOVE "cow" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     CALL "MM-SPAWN" USING CLIENT-STATE WS-ID WS-TYPE WS-X WS-Y WS-Z WS-YAW
     MOVE 0 TO WS-VALUE
     CALL "MM-DATA" USING CLIENT-STATE WS-ID WS-INDEX WS-VALUE
     MOVE "implementation CC-0196 entry 9 of a cow leaves the row's flag" TO TL-CASE
     MOVE EN-SB(1) TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CHECK-N
     STOP RUN.
 CHECK-PARTS.
*>   The three cubes: every corner of cuboid g (36 vertices) at the documented distance from the glass centre.
     COMPUTE WS-F = FUNCTION SIN(0.2 * EN-AGE(1)) / 2 + 0.5
     COMPUTE WS-GETY = (WS-F * WS-F + WS-F) * 0.4 - 1.4
     COMPUTE WS-CY = 2 + WS-GETY
     PERFORM VARYING WS-G FROM 1 BY 1 UNTIL WS-G > 3
         EVALUATE WS-G
             WHEN 1
                 COMPUTE WS-WANT = 0.5 * FUNCTION SQRT(3)
                 MOVE "acceptance CC-0195 the outer glass is an 8 px cube at scale 2 about the bobbing centre" TO TL-CASE
             WHEN 2
                 COMPUTE WS-WANT = 0.5 * FUNCTION SQRT(3) * 0.875
                 MOVE "acceptance CC-0195 the inner glass is 0.875 of the outer about the same centre" TO TL-CASE
             WHEN OTHER
                 COMPUTE WS-WANT = 0.5 * FUNCTION SQRT(3) * 0.875 * 0.765625
                 MOVE "acceptance CC-0195 the cube is 0.765625 of the inner glass about the same centre" TO TL-CASE
         END-EVALUATE
         MOVE 0 TO WS-WORST
         COMPUTE WS-FROM = WS-G * 36 - 35
         COMPUTE WS-TO = WS-G * 36
         PERFORM VARYING WS-J FROM WS-FROM BY 1 UNTIL WS-J > WS-TO
             COMPUTE WS-DX = RL-EN-X(WS-J) + WS-EYE(1) - WS-X
             COMPUTE WS-DY = RL-EN-Y(WS-J) + WS-EYE(2) - WS-Y - WS-CY
             COMPUTE WS-DZ = RL-EN-Z(WS-J) + WS-EYE(3) - WS-Z
             COMPUTE WS-D = FUNCTION ABS(FUNCTION SQRT(WS-DX * WS-DX + WS-DY * WS-DY + WS-DZ * WS-DZ) - WS-WANT)
             IF WS-D > WS-WORST
                 MOVE WS-D TO WS-WORST
             END-IF
         END-PERFORM
         IF RL-EN-COUNT < WS-TO
             MOVE 9 TO WS-WORST
         END-IF
         MOVE WS-WORST TO WS-DIFF
         PERFORM CHECK-SMALL
     END-PERFORM.
 CHECK-BASE.
*>   The base slab is the fourth cuboid: x and z -0.75 to 0.75, y -1.0 to -0.5 about the entity origin.
     MOVE 109 TO WS-FROM
     MOVE 144 TO WS-TO
     PERFORM FIND-BOUNDS
     MOVE "acceptance CC-0195 the base slab spans x -0.75 to 0.75" TO TL-CASE
     COMPUTE WS-DIFF = FUNCTION ABS(WS-MINX + 0.75) + FUNCTION ABS(WS-MAXX - 0.75)
     PERFORM CHECK-SMALL
     MOVE "acceptance CC-0195 the base slab spans y -1.0 to -0.5 below the entity origin" TO TL-CASE
     COMPUTE WS-DIFF = FUNCTION ABS(WS-MINY + 1) + FUNCTION ABS(WS-MAXY + 0.5)
     PERFORM CHECK-SMALL
     MOVE "acceptance CC-0195 the base slab spans z -0.75 to 0.75" TO TL-CASE
     COMPUTE WS-DIFF = FUNCTION ABS(WS-MINZ + 0.75) + FUNCTION ABS(WS-MAXZ - 0.75)
     PERFORM CHECK-SMALL.
 FIND-BOUNDS.
     MOVE 999 TO WS-MINX WS-MINY WS-MINZ
     MOVE -999 TO WS-MAXX WS-MAXY WS-MAXZ
     PERFORM VARYING WS-J FROM WS-FROM BY 1 UNTIL WS-J > WS-TO OR WS-J > RL-EN-COUNT
         COMPUTE WS-DX = RL-EN-X(WS-J) + WS-EYE(1) - WS-X
         COMPUTE WS-DY = RL-EN-Y(WS-J) + WS-EYE(2) - WS-Y
         COMPUTE WS-DZ = RL-EN-Z(WS-J) + WS-EYE(3) - WS-Z
         COMPUTE WS-MINX = FUNCTION MIN(WS-MINX, WS-DX)
         COMPUTE WS-MAXX = FUNCTION MAX(WS-MAXX, WS-DX)
         COMPUTE WS-MINY = FUNCTION MIN(WS-MINY, WS-DY)
         COMPUTE WS-MAXY = FUNCTION MAX(WS-MAXY, WS-DY)
         COMPUTE WS-MINZ = FUNCTION MIN(WS-MINZ, WS-DZ)
         COMPUTE WS-MAXZ = FUNCTION MAX(WS-MAXZ, WS-DZ)
     END-PERFORM.
 CHECK-SMALL.
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-DIFF < 0.001 AND WS-DIFF > -0.001
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 CHECK-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-ENTITY-CRYSTAL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MM-SPAWN.
*> USING CLIENT-STATE, entity id, type (registry id), x y z (FLOAT-LONG), yaw (FLOAT-SHORT, also the head yaw): Add Entity.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-ADD                 BINARY-LONG VALUE 1.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-UUID                PIC X(16) VALUE LOW-VALUES.
 01 WS-V0                  FLOAT-LONG VALUE 0.
 01 WS-V1                  FLOAT-LONG VALUE 0.
 01 WS-V2                  FLOAT-LONG VALUE 0.
 01 WS-A0                  FLOAT-SHORT VALUE 0.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-TYPE                 BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-YAW                  FLOAT-SHORT.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-TYPE L-X L-Y L-Z L-YAW.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     CALL "PB-PUT-UUID" USING PB-BUFFER WS-UUID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-TYPE
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-X
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Y
     CALL "PB-PUT-DOUBLE" USING PB-BUFFER L-Z
     CALL "PB-PUT-LPVEC3" USING PB-BUFFER WS-V0 WS-V1 WS-V2
     CALL "PB-PUT-ANGLE" USING PB-BUFFER WS-A0
     CALL "PB-PUT-ANGLE" USING PB-BUFFER L-YAW
     CALL "PB-PUT-ANGLE" USING PB-BUFFER L-YAW
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-ZERO
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-ADD
     GOBACK.
 END PROGRAM MM-SPAWN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MM-DATA.
*> USING CLIENT-STATE, entity id, entry index, value (0 or 1): Set Entity Data (0x65) with the one BOOLEAN entry.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WS-SET                 BINARY-LONG VALUE 101.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-INDEX                BINARY-LONG.
 01 L-VALUE                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-INDEX L-VALUE.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ID
     INITIALIZE PB-METADATA-ENTRY
     MOVE L-INDEX TO PB-MD-INDEX
     MOVE PB-MDS-BOOLEAN TO PB-MD-SERIALIZER
     MOVE L-VALUE TO PB-MD-INT
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER PB-METADATA-ENTRY
     MOVE PB-MD-END TO PB-MD-INDEX
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER PB-METADATA-ENTRY
     MOVE 0 TO PB-POS
     CALL "ENTITY-PACKET" USING CLIENT-STATE PB-BUFFER WS-SET
     GOBACK.
 END PROGRAM MM-DATA.
