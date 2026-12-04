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
