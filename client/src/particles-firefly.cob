*> The fireflies of the live client (CC-0099): the raw brightness of a block position as the client level reads it (docs/protocol/32-light-engine.md
*> section 1.2; 33-world-simulation.md sections 3.5 and 3.6) and the block step of the firefly bush in the animate tick (42-particles-6-emitters-blocks.md
*> section 3.4, P6-C-FIREFLY-BUSH of the library). The particle itself is the library's (P4-FIREFLY-NEW, P4-FIREFLY-TICK, P4-FIREFLY-LIGHT of
*> particles-42-4-d.cob), made, ticked and meshed by particles-live.cob (class 10).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LEVEL-RAW-BRIGHTNESS.
*> USING CLIENT-STATE, block x, y, z, brightness out (0 to 15): getMaxLocalRawBrightness(pos) (32 section 1.2): 15 when x or z is outside the world
*> border range (below -30000000, or 30000000 and above); else the larger of the block light and the sky light less the sky darkness. The sky darkness
*> is (int)(15 - L), L the sky_light_level of the level (33 section 3.5): 15 times the day track of the overworld timeline (1 from tick 133 to 11867,
*> linear to 0.26666668 at 13670, that value to 22330, linear back to 1 at 24133; 15 x 0.26666668 is 4 in the 32-bit arithmetic of the section, so L is
*> 4 + 11 f with f the 1-to-0 ramp), then the weather layers of section 3.6: with rain above thunder by r', L moves by r' towards its blend with 4 of
*> alpha 0.3125; with thunder t, by t towards its blend with 4 of alpha 0.52734375. The time is the client's time of day (PL-TIME), the rain and
*> thunder levels the client's (PL-RAIN, PL-THUNDER). The light is the replica's (WORLD-CELL: a cell without a chunk has full sky light).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-T                   BINARY-LONG.
 01 WS-F                   FLOAT-LONG.
 01 WS-L                   FLOAT-LONG.
 01 WS-RAIN                FLOAT-LONG.
 01 WS-THUNDER             FLOAT-LONG.
 01 WS-DARKEN              BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-BRIGHT               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-BRIGHT.
     IF L-X < -30000000 OR L-Z < -30000000 OR L-X >= 30000000 OR L-Z >= 30000000
         MOVE 15 TO L-BRIGHT
         GOBACK
     END-IF
     MOVE PL-TIME TO WS-T
     EVALUATE TRUE
         WHEN WS-T < 133
             COMPUTE WS-F = (WS-T + 1670) / 1803
         WHEN WS-T <= 11867
             MOVE 1 TO WS-F
         WHEN WS-T < 13670
             COMPUTE WS-F = (13670 - WS-T) / 1803
         WHEN WS-T <= 22330
             MOVE 0 TO WS-F
         WHEN OTHER
             COMPUTE WS-F = (WS-T - 22330) / 1803
     END-EVALUATE
     COMPUTE WS-L = 4 + 11 * WS-F
     MOVE PL-THUNDER TO WS-THUNDER
     COMPUTE WS-RAIN = PL-RAIN - WS-THUNDER
     IF WS-RAIN > 0
         COMPUTE WS-L = WS-L + WS-RAIN * 0.3125 * (4 - WS-L)
     END-IF
     IF WS-THUNDER > 0
         COMPUTE WS-L = WS-L + WS-THUNDER * 0.52734375 * (4 - WS-L)
     END-IF
     COMPUTE WS-DARKEN = FUNCTION INTEGER-PART(15 - WS-L)
     CALL "WORLD-CELL" USING CLIENT-STATE L-X L-Y L-Z WS-STATE WS-SKY WS-BLOCK
*>   A dimension without a sky has no sky light layer: its part is 0 (32 section 1.2).
     IF PL-HAS-SKY = 0
         MOVE 0 TO WS-SKY
     END-IF
     COMPUTE L-BRIGHT = FUNCTION MAX(WS-BLOCK, WS-SKY - WS-DARKEN)
     GOBACK.
 END PROGRAM LEVEL-RAW-BRIGHTNESS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. FIREFLY-BUSH-ID.
*> USING CLIENT-STATE, block id out: the block id of firefly_bush in the state tables (ST-BLOCK-NAME), -1 when the content set has none. The id found
*> is kept and tried first on the next call.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KEPT                BINARY-LONG VALUE 0.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ID                   BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ID.
     IF ST-BLOCK-NAME(WS-KEPT + 1) = "firefly_bush"
         MOVE WS-KEPT TO L-ID
         GOBACK
     END-IF
     MOVE -1 TO L-ID
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2048
         IF ST-BLOCK-NAME(WS-I) = "firefly_bush"
             COMPUTE L-ID = WS-I - 1
             MOVE L-ID TO WS-KEPT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM FIREFLY-BUSH-ID.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. FIREFLY-ANIMATE.
*> USING CLIENT-STATE, block x, y, z of a firefly bush: FireflyBushBlock.animateTick (42-6 section 3.4), the particle part: when the raw brightness of
*> the position is 13 or less and a draw is 0.7 or less, one firefly at (x + rd x 10 - 5, y + rd x 5, z + rd x 10 - 5) with no velocity
*> (P6-C-FIREFLY-BUSH), added through the normal particle entry (PARTICLE-ADD: the Particles option and the 32-block distance decide). The sound part
*> of the block step (ri(30) and the attribute firefly_bush_sounds) is not run.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLP6EM.
 01 WS-P.
    05 WS-PP               BINARY-LONG OCCURS 3 TIMES.
 01 WS-PROPS.
    05 WS-PR               BINARY-LONG OCCURS 12 TIMES.
 01 WS-TYPE                BINARY-LONG VALUE 126.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z.
     MOVE L-X TO WS-PP(1)
     MOVE L-Y TO WS-PP(2)
     MOVE L-Z TO WS-PP(3)
     INITIALIZE WS-PROPS
     CALL "LEVEL-RAW-BRIGHTNESS" USING CLIENT-STATE L-X L-Y L-Z WS-PR(1)
     MOVE 0 TO EM-COUNT EM-CUR EM-SOUND-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         CALL "PARTICLE-RANDOM" USING EM-DRAW(WS-I)
     END-PERFORM
     CALL "P6-C-FIREFLY-BUSH" USING WS-P WS-PROPS P6-EMITS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EM-COUNT
         CALL "PARTICLE-ADD" USING CLIENT-STATE WS-TYPE EM-X(WS-I) EM-Y(WS-I) EM-Z(WS-I) EM-VX(WS-I) EM-VY(WS-I) EM-VZ(WS-I)
     END-PERFORM
     GOBACK.
 END PROGRAM FIREFLY-ANIMATE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. FIREFLY-IN-AIR.
*> USING CLIENT-STATE, PCL, air out (1 = the block at BlockPos.containing(x, y, z) of the particle is air, 42-4 section 12 tick step 1): state 0 (also
*> a cell without a chunk or outside the world's height) or one of the blocks air, cave_air and void_air.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-BLOCK-ID            BINARY-LONG.
 01 WS-NAME                PIC X(32).
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CLPCL.
 01 L-AIR                  BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE PCL L-AIR.
     MOVE 1 TO L-AIR
     COMPUTE WS-X = FUNCTION INTEGER(PC-X)
     COMPUTE WS-Y = FUNCTION INTEGER(PC-Y)
     COMPUTE WS-Z = FUNCTION INTEGER(PC-Z)
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLOCK
     IF WS-STATE = 0
         GOBACK
     END-IF
     MOVE ST-BLOCK(WS-STATE + 1) TO WS-BLOCK-ID
     MOVE SPACES TO WS-NAME
     IF WS-BLOCK-ID >= 0 AND WS-BLOCK-ID < 2048
         MOVE ST-BLOCK-NAME(WS-BLOCK-ID + 1) TO WS-NAME
     END-IF
     IF WS-NAME NOT = "air" AND WS-NAME NOT = "cave_air" AND WS-NAME NOT = "void_air"
         MOVE 0 TO L-AIR
     END-IF
     GOBACK.
 END PROGRAM FIREFLY-IN-AIR.
