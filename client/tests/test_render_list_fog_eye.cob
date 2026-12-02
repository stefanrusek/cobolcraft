*> Implementation test of the water fog of RENDER-LIST-BUILD (client/src/render-list.cob): the biome's water fog colour is the
*> attribute at the camera (docs/protocol/12-client-rendering.md section 3.1 "a value at the camera", section 3.3 fog colour;
*> 43 section 5), so the biome is read at the cell of the eye, 1.62 above the feet of a standing Player (standin-content
*> section 3). Feet at y 10.39: the eye is at y 12.01, in the biome cell y 12 to 15, not in the cell y 8 to 11 below it.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-RENDER-LIST-FOG-EYE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CLTINT.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-X                   BINARY-LONG VALUE 0.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG VALUE 0.
 01 WS-BIOME               BINARY-LONG.
 01 WS-E                   PIC -9.9999.
 01 WS-E2                  PIC -9.9999.
 01 WS-E3                  PIC -9.9999.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
*>   Biome 0 in the cell of the feet (no water fog colour of its own: the default #050533), biome 1 with #112244 in the cell above.
     MOVE 0 TO WS-BIOME
     MOVE 8 TO WS-Y
     CALL "TEST-SET-BIOME" USING CLIENT-STATE WS-X WS-Y WS-Z WS-BIOME
     MOVE 1 TO WS-BIOME
     MOVE 12 TO WS-Y
     CALL "TEST-SET-BIOME" USING CLIENT-STATE WS-X WS-Y WS-Z WS-BIOME
*>   Two biomes known from the registry sync (a biome beyond TT-BIOMES reads as plains).
     MOVE 2 TO TT-BIOMES
     MOVE 0 TO TT-PLAINS
     MOVE 0 TO TB-FOG(1) TB-FOG-END(1) TB-FOG-END(2)
     MOVE 4279312964 TO TB-FOG(2)
     MOVE 10.39 TO PL-Y
     MOVE 0 TO PL-OSET PL-EYE
     MOVE 1 TO PL-EYES-WATER
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "render list fog eye: feet at 10.39, the eye (12.01) is in the biome cell above the feet's: its water fog colour #112244" TO TL-CASE
     PERFORM FOG-TEXT
     MOVE " 0.0666  0.1333  0.2666" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   Feet at 10.37: the eye (11.99) is in the cell of the feet, the default water fog colour.
     MOVE 10.37 TO PL-Y
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "render list fog eye: feet at 10.37, the eye (11.99) is in the biome cell of the feet: the default water fog colour #050533" TO TL-CASE
     PERFORM FOG-TEXT
     MOVE " 0.0196  0.0196  0.2000" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 FOG-TEXT.
     MOVE SPACES TO TL-OBSERVED
     MOVE RL-FOG(1) TO WS-E
     MOVE RL-FOG(2) TO WS-E2
     MOVE RL-FOG(3) TO WS-E3
     STRING WS-E " " WS-E2 " " WS-E3 DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE "T" TO TL-MODE.
 END PROGRAM TEST-RENDER-LIST-FOG-EYE.
 COPY CLTEST.
