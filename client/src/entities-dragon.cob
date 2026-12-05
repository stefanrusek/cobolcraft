*> The ender dragon's own drawing rules (CC-0157): whether it is drawn at its distance (ENTITY-DRAGON-SHOWN), the rays of its death (ENTITY-DRAGON-RAYS) and the
*> particles of its death (ENTITY-DRAGON-DEATH-FX). The model, its pose and its passes are in entmodel-34-7-8.cob, entities-models.cob and entities-beam.cob.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-DRAGON-SHOWN.
*> USING CLIENT-STATE, replica row of an ender dragon, eye (3 FLOAT-LONG), shown out (BINARY-LONG, 1 or 0): the distance rule of the entity base class (34-1 section
*> 7.5.2.1 item 1), which the dragon does not override: shown when the squared distance from the camera to the dragon's position is below (size x 64 x viewScale)^2,
*> size = the mean of the three edges of its box (16 x 8 x 16 from the registry: EN-BOX-HALF, EN-BOX-HEIGHT), viewScale = clamp(R / 8, 1, 2.5) x entityDistanceScaling,
*> R the render distance in chunks (PL-VIEW-DISTANCE: the distance the server announced, which a single-player world takes from the setting). The client has no
*> entity distance option: the scaling is its default 1.0 (13 section 7.2).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-SIZE                FLOAT-LONG.
 01 WS-SCALE               FLOAT-LONG.
 01 WS-LIMIT               FLOAT-LONG.
 01 WS-D2                  FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-EYE-TABLE.
    05 L-EYE               FLOAT-LONG OCCURS 3 TIMES.
 01 L-SHOWN                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-EYE-TABLE L-SHOWN.
     COMPUTE WS-SIZE = (EN-BOX-HALF(L-ROW) * 4 + EN-BOX-HEIGHT(L-ROW)) / 3
     COMPUTE WS-SCALE = FUNCTION MIN(FUNCTION MAX(PL-VIEW-DISTANCE / 8, 1), 2.5)
     COMPUTE WS-LIMIT = WS-SIZE * 64 * WS-SCALE
     COMPUTE WS-D2 = (EN-X(L-ROW) - L-EYE(1)) * (EN-X(L-ROW) - L-EYE(1)) + (EN-Y(L-ROW) - L-EYE(2)) * (EN-Y(L-ROW) - L-EYE(2))
         + (EN-Z(L-ROW) - L-EYE(3)) * (EN-Z(L-ROW) - L-EYE(3))
     MOVE 0 TO L-SHOWN
     IF WS-D2 < WS-LIMIT * WS-LIMIT
         MOVE 1 TO L-SHOWN
     END-IF
     GOBACK.
 END PROGRAM ENTITY-DRAGON-SHOWN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-DRAGON-PHASE-SET.
*> USING CLIENT-STATE, entity id, entry index, serializer, int value: the ender dragon's phase (21 section 6.4: Set Entity Data entry 16, VarInt serializer 1): kept in
*> EN-DPH; a phase that differs from the one held starts its tick count (EN-DPT) at 0. Entries of other entities, indexes and serializers change nothing.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 01 L-INDEX                BINARY-LONG.
 01 L-SERIAL               BINARY-LONG.
 01 L-INT                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID L-INDEX L-SERIAL L-INT.
     CALL "ENTITY-FIND" USING CLIENT-STATE L-ID WS-ROW
     IF WS-ROW > 0 AND L-INDEX = 16 AND L-SERIAL = 1
         IF EN-KEY(WS-ROW) = "ender_dragon" AND EN-DPH(WS-ROW) NOT = L-INT
             MOVE L-INT TO EN-DPH(WS-ROW)
             MOVE 0 TO EN-DPT(WS-ROW)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM ENTITY-DRAGON-PHASE-SET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-DRAGON-RAYS.
*> USING CLIENT-STATE, eye (3 FLOAT-LONG): the death rays of every dying ender dragon that is shown (34-7 8.5 pass 3, 8.6), added to the mesh of the coloured beams
*> (RL-EB: eye-relative, the white swatch of the UI atlas, full bright, a colour and an alpha on every vertex). deathTime = EN-DD + the partial tick (8.2), p =
*> deathTime / 200 (at most 1). Each ray is nine vertices (three triangles from the centre: white of alpha 1 - g; the far corners magenta of alpha 0). The rotation of
*> a ray is multiplied onto the one before it (8.6 step 5), then the ray is placed by the dragon's pose with the translate (0, -1, -2) innermost (8.5). Only whole
*> rays that fit the mesh are added. Called by RENDER-LIST-BUILD after PORTAL-MESH (which empties the mesh), while the rows hold the frame's positions.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-R                   BINARY-LONG.
 01 WS-SHOWN               BINARY-LONG.
 01 WS-P                   FLOAT-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-IN-G.
    05 WS-IN               FLOAT-LONG OCCURS 16 TIMES.
 01 WS-OUT-G.
    05 WS-OV               FLOAT-LONG OCCURS 64 TIMES.
 01 WS-RAY-G.
    05 WS-RAY              FLOAT-LONG OCCURS 64 TIMES.
 01 WS-OPS-G.
    05 WS-OP               FLOAT-LONG OCCURS 64 TIMES.
 01 WS-ALPHA               FLOAT-LONG.
 01 WS-M-G.
    05 WS-M                FLOAT-LONG OCCURS 9 TIMES.
 01 WS-Q-G.
    05 WS-Q                FLOAT-LONG OCCURS 9 TIMES.
 01 WS-T-G.
    05 WS-T                FLOAT-LONG OCCURS 9 TIMES.
 01 WS-SA                  FLOAT-LONG.
 01 WS-CA                  FLOAT-LONG.
 01 WS-SB                  FLOAT-LONG.
 01 WS-CB                  FLOAT-LONG.
 01 WS-SC                  FLOAT-LONG.
 01 WS-CC                  FLOAT-LONG.
 01 WS-SX                  FLOAT-LONG.
 01 WS-CX                  FLOAT-LONG.
 01 WS-SY                  FLOAT-LONG.
 01 WS-CY                  FLOAT-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-W                   FLOAT-LONG.
 01 WS-TU                  FLOAT-SHORT.
 01 WS-TV                  FLOAT-SHORT.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-EYE-TABLE.
    05 L-EYE               FLOAT-LONG OCCURS 3 TIMES.
 PROCEDURE DIVISION USING CLIENT-STATE L-EYE-TABLE.
     COMPUTE WS-TU = 4 / UA-W
     COMPUTE WS-TV = (UA-H - 4) / UA-H
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > CL-MAX-ENTITIES
         MOVE 0 TO WS-SHOWN
         IF EN-USED(WS-R) = 1 AND EN-KEY(WS-R) = "ender_dragon" AND EN-HP(WS-R) <= 0
             CALL "ENTITY-DRAGON-SHOWN" USING CLIENT-STATE WS-R L-EYE-TABLE WS-SHOWN
         END-IF
         IF WS-SHOWN = 1
             COMPUTE WS-P = FUNCTION MIN((EN-DD(WS-R) + CL-PARTIAL) / 200, 1)
             MOVE WS-P TO WS-IN(1)
             CALL "EF7-DRAGON-RAY-COUNT" USING WS-IN-G WS-OUT-G
             MOVE WS-OV(1) TO WS-N
             CALL "EF7-DRAGON-RAY-COLOR" USING WS-IN-G WS-OUT-G
             MOVE WS-OV(2) TO WS-ALPHA
             CALL "ENTITY-DRAGON-SEQUENCE" USING CLIENT-STATE WS-R WS-OPS-G
             COMPUTE WS-SY = FUNCTION SIN(WS-OP(3) * FUNCTION PI / 180)
             COMPUTE WS-CY = FUNCTION COS(WS-OP(3) * FUNCTION PI / 180)
             COMPUTE WS-SX = FUNCTION SIN(WS-OP(7) * FUNCTION PI / 180)
             COMPUTE WS-CX = FUNCTION COS(WS-OP(7) * FUNCTION PI / 180)
             MOVE 0 TO WS-M(2) WS-M(3) WS-M(4) WS-M(6) WS-M(7) WS-M(8)
             MOVE 1 TO WS-M(1) WS-M(5) WS-M(9)
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N OR RL-EB-COUNT + 9 > CL-MAX-BEAM-VERTICES
                 MOVE WS-P TO WS-IN(1)
                 MOVE WS-I TO WS-IN(2)
                 CALL "EF7-DRAGON-RAY" USING WS-IN-G WS-RAY-G
*>               The running rotation x rotationXYZ(r1, r2, r3) x rotationXYZ(r4, r5, r6): rotationXYZ(a, b, c) = Rx(a) Ry(b) Rz(c) (12 section 6.7).
                 PERFORM VARYING WS-H FROM 0 BY 3 UNTIL WS-H > 3
                     COMPUTE WS-SA = FUNCTION SIN(WS-RAY(WS-H + 1))
                     COMPUTE WS-CA = FUNCTION COS(WS-RAY(WS-H + 1))
                     COMPUTE WS-SB = FUNCTION SIN(WS-RAY(WS-H + 2))
                     COMPUTE WS-CB = FUNCTION COS(WS-RAY(WS-H + 2))
                     COMPUTE WS-SC = FUNCTION SIN(WS-RAY(WS-H + 3))
                     COMPUTE WS-CC = FUNCTION COS(WS-RAY(WS-H + 3))
                     COMPUTE WS-Q(1) = WS-CB * WS-CC
                     COMPUTE WS-Q(2) = 0 - WS-CB * WS-SC
                     MOVE WS-SB TO WS-Q(3)
                     COMPUTE WS-Q(4) = WS-SA * WS-SB * WS-CC + WS-CA * WS-SC
                     COMPUTE WS-Q(5) = WS-CA * WS-CC - WS-SA * WS-SB * WS-SC
                     COMPUTE WS-Q(6) = 0 - WS-SA * WS-CB
                     COMPUTE WS-Q(7) = WS-SA * WS-SC - WS-CA * WS-SB * WS-CC
                     COMPUTE WS-Q(8) = WS-CA * WS-SB * WS-SC + WS-SA * WS-CC
                     COMPUTE WS-Q(9) = WS-CA * WS-CB
                     PERFORM VARYING WS-K FROM 0 BY 3 UNTIL WS-K > 6
                         COMPUTE WS-T(WS-K + 1) = WS-M(WS-K + 1) * WS-Q(1) + WS-M(WS-K + 2) * WS-Q(4) + WS-M(WS-K + 3) * WS-Q(7)
                         COMPUTE WS-T(WS-K + 2) = WS-M(WS-K + 1) * WS-Q(2) + WS-M(WS-K + 2) * WS-Q(5) + WS-M(WS-K + 3) * WS-Q(8)
                         COMPUTE WS-T(WS-K + 3) = WS-M(WS-K + 1) * WS-Q(3) + WS-M(WS-K + 2) * WS-Q(6) + WS-M(WS-K + 3) * WS-Q(9)
                     END-PERFORM
                     MOVE WS-T-G TO WS-M-G
                 END-PERFORM
                 MOVE WS-RAY(7) TO WS-IN(1)
                 MOVE WS-RAY(8) TO WS-IN(2)
                 CALL "EF7-DRAGON-RAY-VERTS" USING WS-IN-G WS-OUT-G
                 PERFORM VARYING WS-K FROM 0 BY 3 UNTIL WS-K > 24
*>                   The ray's rotation, then the pose, innermost first: translate (0, -1, -2) and (0, -1.501, 0), scale (-1, -1, 1), translate (0, 0, 1), the rotation
*>                   about X and the one about Y (ENTITY-DRAGON-SEQUENCE, as ENTITY-MODEL-EMIT applies them), then from the dragon's position to the eye.
                     COMPUTE WS-X = 0 - (WS-M(1) * WS-OV(WS-K + 1) + WS-M(2) * WS-OV(WS-K + 2) + WS-M(3) * WS-OV(WS-K + 3))
                     COMPUTE WS-Y = 2.501 - (WS-M(4) * WS-OV(WS-K + 1) + WS-M(5) * WS-OV(WS-K + 2) + WS-M(6) * WS-OV(WS-K + 3))
                     COMPUTE WS-Z = WS-M(7) * WS-OV(WS-K + 1) + WS-M(8) * WS-OV(WS-K + 2) + WS-M(9) * WS-OV(WS-K + 3) - 1
                     COMPUTE WS-W = WS-Y * WS-CX - WS-Z * WS-SX
                     COMPUTE WS-Z = WS-Y * WS-SX + WS-Z * WS-CX
                     MOVE WS-W TO WS-Y
                     COMPUTE WS-W = WS-X * WS-CY + WS-Z * WS-SY
                     COMPUTE WS-Z = WS-Z * WS-CY - WS-X * WS-SY
                     MOVE WS-W TO WS-X
                     ADD 1 TO RL-EB-COUNT
                     COMPUTE RL-EB-X(RL-EB-COUNT) = WS-X + EN-X(WS-R) - L-EYE(1)
                     COMPUTE RL-EB-Y(RL-EB-COUNT) = WS-Y + EN-Y(WS-R) - L-EYE(2)
                     COMPUTE RL-EB-Z(RL-EB-COUNT) = WS-Z + EN-Z(WS-R) - L-EYE(3)
                     MOVE WS-TU TO RL-EB-U(RL-EB-COUNT)
                     MOVE WS-TV TO RL-EB-V(RL-EB-COUNT)
                     MOVE 1 TO RL-EB-B(RL-EB-COUNT)
                     MOVE 0 TO RL-EB-SKY(RL-EB-COUNT)
                     MOVE 1 TO RL-EB-R(RL-EB-COUNT) RL-EB-BLUE(RL-EB-COUNT)
*>                   The first vertex of each triangle is the centre.
                     IF WS-K = 0 OR 9 OR 18
                         MOVE WS-ALPHA TO RL-EB-A(RL-EB-COUNT)
                         MOVE 1 TO RL-EB-G(RL-EB-COUNT)
                     ELSE
                         MOVE 0 TO RL-EB-A(RL-EB-COUNT)
                         MOVE 0 TO RL-EB-G(RL-EB-COUNT)
                     END-IF
                 END-PERFORM
             END-PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM ENTITY-DRAGON-RAYS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-DRAGON-DEATH-FX.
*> USING CLIENT-STATE, replica row of an ender dragon: one client tick of the death particles (42-7 rows 6.29 and 6.30, section 6.29a), all made by the client itself:
*>   health above 0 and the phase DYING (EN-DPH 9): the phase's tick count (EN-DPT, 0 when the phase began) is read, then raised by 1; a count read that is a multiple
*>     of 10 makes one explosion_emitter (the first tick of the phase, then every 10th);
*>   health 0 or less: the death time (EN-DD) rises by 1 up to 200, and a tick that raised it to 180 .. 200 makes one explosion_emitter; then one explosion every tick.
*> Each particle is at (x +- 4, y + 2 +- 2, z +- 4) of the dragon with velocity 0 (P7-MOB site dragon_death, three draws).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-FX.
    05 WS-FXI              FLOAT-LONG OCCURS 16 TIMES.
 01 WS-SITE                PIC X(24) VALUE "dragon_death".
 01 WS-DRAWS               BINARY-LONG VALUE 3.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW.
     MOVE EN-X(L-ROW) TO WS-FXI(1)
     MOVE EN-Y(L-ROW) TO WS-FXI(2)
     MOVE EN-Z(L-ROW) TO WS-FXI(3)
     MOVE 1 TO WS-FXI(4)
     IF EN-HP(L-ROW) > 0
         IF EN-DPH(L-ROW) = 9
             IF FUNCTION MOD(EN-DPT(L-ROW), 10) = 0
                 CALL "ENTITY-MOB-PARTICLES" USING CLIENT-STATE WS-SITE WS-FX WS-DRAWS
             END-IF
             ADD 1 TO EN-DPT(L-ROW)
         END-IF
         GOBACK
     END-IF
     IF EN-DD(L-ROW) < 200
         ADD 1 TO EN-DD(L-ROW)
         IF EN-DD(L-ROW) >= 180
             CALL "ENTITY-MOB-PARTICLES" USING CLIENT-STATE WS-SITE WS-FX WS-DRAWS
         END-IF
     END-IF
     MOVE 0 TO WS-FXI(4)
     CALL "ENTITY-MOB-PARTICLES" USING CLIENT-STATE WS-SITE WS-FX WS-DRAWS
     GOBACK.
 END PROGRAM ENTITY-DRAGON-DEATH-FX.
