*> Acceptance test of CC-0157, first story (the whole ender dragon is drawn): docs/protocol/34-entity-models-7-nether-end-bosses.md sections 8.3 (the 36 parts and their 65
*> boxes), 8.4 (setupAnim), 8.5 (the pose, the eyes pass, affectedByCulling false) and 34-entity-models-1-shared-model-and-framework.md section 7.5.2.1 (the distance
*> rule of the base class: d2 < (size x 64 x viewScale)^2, size the mean edge of the 16 x 8 x 16 box, viewScale = clamp(R / 8, 1, 2.5) x entityDistanceScaling).
*> The expected vertices are in BUGDRAGON.cpy, written by client/tests/gen/bugdragon.py from the document text: for every box its six faces, four vertices each (place
*> and texel). The entity mesh holds a box as 36 vertices, face after face (DOWN, UP, WEST, NORTH, EAST, SOUTH), six vertices a face, boxes in the order of the table
*> of 8.3; the model's own vertices come first, the eyes pass after them.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-BUGDRAGON-MODEL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CONTENT.
 COPY CLMODELS.
 COPY TESTLIB.
 COPY BUGDRAGON.
 01 WS-KEY                 PIC X(112).
 01 WS-ROW-AREA            PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-X                   FLOAT-LONG VALUE 10.5.
 01 WS-Y                   FLOAT-LONG VALUE 64.
 01 WS-Z                   FLOAT-LONG VALUE 10.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-ID                  BINARY-LONG VALUE 5.
 01 WS-EYE-TABLE.
    05 WS-EYE              FLOAT-LONG OCCURS 3 TIMES.
 01 WS-SLOT                BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-SET                 BINARY-LONG.
 01 WS-F                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-V0                  BINARY-LONG.
 01 WS-VI                  BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-HITS.
    05 WS-HIT              BINARY-LONG OCCURS 4 TIMES.
 01 WS-OX                  FLOAT-LONG.
 01 WS-OY                  FLOAT-LONG.
 01 WS-OZ                  FLOAT-LONG.
 01 WS-OU                  FLOAT-LONG.
 01 WS-OV                  FLOAT-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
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
     MOVE "ender_dragon" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ROW-AREA WS-STATUS
     CALL "MM-SPAWN" USING CLIENT-STATE WS-ID WS-TYPE WS-X WS-Y WS-Z WS-YAW
*>   One tick fills the flight history with (64, 0): level, straight flight. Then flapTime 0 (the worked example of 11.7).
     CALL "ENTITIES-ANIM-TICK" USING CLIENT-STATE
     MOVE 0 TO EN-TM(1)
     MOVE "N" TO TL-MODE
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: Given a dragon in view, When the frame is meshed, Then all 65 boxes of 34-7 8.3 are drawn twice (the model and the eyes pass of 8.5): 4680 vertices" TO TL-CASE
     MOVE 4680 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-SLOT
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > EA-MT-COUNT
         IF EA-MT-MODEL(WS-S) = EN-MODEL(1) AND WS-SLOT = 0
             MOVE WS-S TO WS-SLOT
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0157 story 1: the dragon's image has a place in the entity atlas" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SLOT > 0
         MOVE 1 TO TL-OBSERVED-N
     ELSE
         MOVE 1 TO WS-SLOT
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO WS-SET
     PERFORM CHECK-SET
*>   The eyes pass (8.5 pass 2): the same 2340 vertices again, full bright, each within the 0.3 percent by which the layer lies outside the body.
     MOVE 0 TO WS-BAD
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2340
         COMPUTE WS-D = FUNCTION ABS(RL-EN-X(WS-I + 2340) - RL-EN-X(WS-I)) + FUNCTION ABS(RL-EN-Y(WS-I + 2340) - RL-EN-Y(WS-I))
             + FUNCTION ABS(RL-EN-Z(WS-I + 2340) - RL-EN-Z(WS-I))
         IF WS-D > 0.15 OR RL-EN-B(WS-I + 2340) NOT = 1 OR RL-EN-COUNT < 4680
             ADD 1 TO WS-BAD
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0157 story 1: Then the eyes pass of 34-7 8.5 draws every box again, full bright (vertices that are not: 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The wings move with the flap time (8.4 step 8): flapTime 0.25.
     MOVE 0.25 TO EN-TM(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE 2 TO WS-SET
     PERFORM CHECK-SET
     MOVE 0 TO EN-TM(1)
*>   affectedByCulling is false (8.5; 34-1 7.5.2.1 item 2): a dragon whose position is 20 blocks outside a plane of the view frustum is still drawn (its wings and
*>   tail reach into the view).
     MOVE 1 TO RL-CULL-ON
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
         MOVE 0 TO RL-CULL-PLANE(WS-I)
     END-PERFORM
     MOVE 1 TO RL-CULL-PLANE(1)
     MOVE -10 TO EN-X(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: Given a dragon whose position is 20 blocks outside the view frustum, When the frame is meshed, Then it is drawn (34-7 8.5: not culled)" TO TL-CASE
     MOVE 4680 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO RL-CULL-ON
*>   The distance rule (34-1 7.5.2.1 item 1): size (16 + 8 + 16) / 3, limit size x 64 x viewScale: 853.33 blocks at a render distance of 8 chunks or less,
*>   1706.67 at 16, 2133.33 from 20 (viewScale at most 2.5); the distance is that of the camera to the dragon's position, in three dimensions.
     MOVE 8 TO PL-VIEW-DISTANCE
     MOVE 110 TO EN-X(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: Given a dragon 100 blocks away, When the frame is meshed, Then it is drawn (34-1 7.5.2.1: limit 853.33 blocks)" TO TL-CASE
     MOVE 4680 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 860 TO EN-X(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: a dragon 850 blocks away at render distance 8 is drawn" TO TL-CASE
     MOVE 4680 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 870 TO EN-X(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: a dragon 860 blocks away at render distance 8 is not drawn" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 860 TO EN-X(1)
     MOVE 164 TO EN-Y(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: a dragon 850 blocks away and 100 higher (855.9 blocks) at render distance 8 is not drawn" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 64 TO EN-Y(1)
     MOVE 16 TO PL-VIEW-DISTANCE
     MOVE 870 TO EN-X(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: a dragon 860 blocks away at render distance 16 is drawn (limit 1706.67)" TO TL-CASE
     MOVE 4680 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 32 TO PL-VIEW-DISTANCE
     MOVE 2130 TO EN-X(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: a dragon 2120 blocks away at render distance 32 is drawn (viewScale 2.5: limit 2133.33)" TO TL-CASE
     MOVE 4680 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 2150 TO EN-X(1)
     CALL "ENTITIES-MESH" USING CLIENT-STATE WS-EYE-TABLE
     MOVE "acceptance CC-0157 story 1: a dragon 2140 blocks away at render distance 32 is not drawn" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE RL-EN-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
*> Every entry of the set WS-SET: the six faces of its box in the mesh hold the four expected vertices each (place within 0.01 block, texel within 0.0005 of
*> the image), every one of them and nothing else.
 CHECK-SET.
     PERFORM VARYING WS-E FROM 1 BY 1 UNTIL WS-E > BX-COUNT
         IF BX-SET(WS-E) = WS-SET
             PERFORM CHECK-ENTRY
         END-IF
     END-PERFORM.
 CHECK-ENTRY.
     MOVE 1 TO WS-OK
     COMPUTE WS-V0 = (BX-CUBOID(WS-E) - 1) * 36
     IF WS-V0 + 36 > RL-EN-COUNT
         MOVE 0 TO WS-OK
     END-IF
     PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F > 6
         MOVE 0 TO WS-HIT(1) WS-HIT(2) WS-HIT(3) WS-HIT(4)
         PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 6
             COMPUTE WS-VI = WS-V0 + (WS-F - 1) * 6 + WS-K
             COMPUTE WS-OX = RL-EN-X(WS-VI) + WS-EYE(1) - EN-X(1)
             COMPUTE WS-OY = RL-EN-Y(WS-VI) + WS-EYE(2) - EN-Y(1)
             COMPUTE WS-OZ = RL-EN-Z(WS-VI) + WS-EYE(3) - EN-Z(1)
             COMPUTE WS-OU = (RL-EN-U(WS-VI) * EA-W - EA-MT-X(WS-SLOT)) / EA-MT-W(WS-SLOT)
             COMPUTE WS-OV = (RL-EN-V(WS-VI) * EA-H - EA-MT-Y(WS-SLOT)) / EA-MT-H(WS-SLOT)
             MOVE 0 TO WS-FOUND
             PERFORM VARYING WS-P FROM 1 BY 1 UNTIL WS-P > 4
                 IF FUNCTION ABS(WS-OX - BX-V(WS-E, WS-F, WS-P, 1)) < 0.01 AND FUNCTION ABS(WS-OY - BX-V(WS-E, WS-F, WS-P, 2)) < 0.01
                         AND FUNCTION ABS(WS-OZ - BX-V(WS-E, WS-F, WS-P, 3)) < 0.01
                         AND FUNCTION ABS(WS-OU - BX-V(WS-E, WS-F, WS-P, 4)) < 0.0005 AND FUNCTION ABS(WS-OV - BX-V(WS-E, WS-F, WS-P, 5)) < 0.0005
                     MOVE 1 TO WS-HIT(WS-P) WS-FOUND
                 END-IF
             END-PERFORM
             IF WS-FOUND = 0
                 MOVE 0 TO WS-OK
             END-IF
         END-PERFORM
         IF WS-HIT(1) + WS-HIT(2) + WS-HIT(3) + WS-HIT(4) NOT = 4
             MOVE 0 TO WS-OK
         END-IF
     END-PERFORM
     MOVE SPACES TO TL-CASE
     IF WS-SET = 1
         STRING "acceptance CC-0157 story 1: Then the box " DELIMITED BY SIZE BX-NAME(WS-E) DELIMITED BY SIZE
             " is drawn where 34-7 8.3 and 8.4 put it at flapTime 0, on its texture region" DELIMITED BY SIZE INTO TL-CASE
     ELSE
         STRING "acceptance CC-0157 story 1: Then the box " DELIMITED BY SIZE BX-NAME(WS-E) DELIMITED BY SIZE
             " is drawn where 34-7 8.4 step 8 puts it at flapTime 0.25 (the wings flap)" DELIMITED BY SIZE INTO TL-CASE
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-OK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-BUGDRAGON-MODEL.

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
