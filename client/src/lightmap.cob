*> The light map of the world shaders (CC-0066; shim-abi section 9 cc_vk_lightmap; 12 section 1.8): 16 x 16 RGBA, texel
*> (block level x, sky level y), row 0 first.
*> In the vanilla and vibrant modes (CL-LIGHT-MODE 1 and 2; CC-0067, CC-0071) it is the light map of 12 section 1.8 with the overworld inputs of 1.8b: BlockFactor
*> 1.4, the block light tint #ffd88c, the ambient colour #0a0a0a, the sky factor and the sky light colour of the day timeline (3.2:
*> 1.0 and white from tick 730 to 11270, 0.24 and #7a7aff from 13140 to 22860, linear between), the brightness option CL-GAMMA
*> (thousandths). The other inputs (CC-0067 FR-004): the dimension's inputs as DIMFX-ENV keeps them (3.1: the nether has the ambient colour
*> #302821 and the sky light factor 0, the end #3f473f, the sky light colour #ac60cd and its flash as the factor), the flicker CL-FLICKER
*> (LIGHTMAP-TICK), the Night Vision factor of the player's effect 15 (LIGHTMAP-NIGHT-VISION) with the colour #999999, and the boss bar
*> darkening (HX-BB-DARK, 57-5 section 4) lerped from the tick before by the partial tick. Inputs without a source take their neutral
*> value: the Darkness effect, the water vision of Conduit Power.
*> In the other modes it is the brightness the client drew before the lighting modes: grey max(max(x / 15, 0.1), y / 15 x daylight),
*> the daylight being SK-U thousandths (the beta mode does not read the map).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHTMAP-PHASE.
*> USING CLIENT-STATE, phase out (BINARY-LONG, thousandths): how far the sky light of the day timeline is from day (0) to night (1000)
*> at the time of day PL-TIME (12 section 3.2: the tracks visual/sky_light_factor and visual/sky_light_color share their keyframes).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-T                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-PHASE                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-PHASE.
     COMPUTE WS-T = FUNCTION MOD(PL-TIME, 24000)
     MOVE 0 TO L-PHASE
     IF WS-T > 11270
         COMPUTE L-PHASE = FUNCTION MIN((WS-T - 11270) * 1000 / 1870, 1000)
     END-IF
     IF WS-T > 22860
         COMPUTE L-PHASE = 1000 - (WS-T - 22860) * 1000 / 1870
     END-IF
     IF WS-T < 730
         COMPUTE L-PHASE = 1000 - (WS-T + 1140) * 1000 / 1870
     END-IF
     GOBACK.
 END PROGRAM LIGHTMAP-PHASE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHTMAP-FILL.
*> USING CLIENT-STATE, the map out (1024 bytes).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-PHASE               BINARY-LONG.
 01 WS-B                   FLOAT-LONG.
 01 WS-S                   FLOAT-LONG.
 01 WS-U                   FLOAT-LONG.
 01 WS-GAMMA               FLOAT-LONG.
 01 WS-SKY-FACTOR          FLOAT-LONG.
 01 WS-LEVEL               FLOAT-LONG.
 01 WS-BLOCK-B             FLOAT-LONG.
 01 WS-SKY-B               FLOAT-LONG.
 01 WS-MIX                 FLOAT-LONG.
 01 WS-MAX                 FLOAT-LONG.
 01 WS-LIFT                FLOAT-LONG.
 01 WS-BLOCK-FACTOR        FLOAT-LONG.
 01 WS-NV                  FLOAT-LONG.
 01 WS-BOSS                FLOAT-LONG.
 01 WS-BOSS-TINTS.
    05 FILLER              FLOAT-LONG VALUE 0.7.
    05 FILLER              FLOAT-LONG VALUE 0.6.
    05 FILLER              FLOAT-LONG VALUE 0.6.
 01 FILLER REDEFINES WS-BOSS-TINTS.
    05 WS-BOSS-TINT        FLOAT-LONG OCCURS 3 TIMES.
 01 WS-COLOURS.
    05 WS-TINT             FLOAT-LONG OCCURS 3 TIMES.
    05 WS-SKY-COLOUR       FLOAT-LONG OCCURS 3 TIMES.
    05 WS-AMBIENT          FLOAT-LONG OCCURS 3 TIMES.
    05 WS-COLOUR           FLOAT-LONG OCCURS 3 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-MAP.
    05 L-TEXEL OCCURS 256 TIMES.
       10 L-CH             PIC X OCCURS 4 TIMES.
 PROCEDURE DIVISION USING CLIENT-STATE L-MAP.
*>   The vibrant mode (CC-0071) is built on the vanilla mode's light map.
     IF CL-LIGHT-MODE = 0
         PERFORM VARYING WS-Y FROM 0 BY 1 UNTIL WS-Y > 15
             PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
                 COMPUTE WS-B = FUNCTION MAX(WS-X / 15, 0.1)
                 COMPUTE WS-S = WS-Y * SK-U / 15000
                 IF WS-S > WS-B
                     MOVE WS-S TO WS-B
                 END-IF
                 COMPUTE WS-V ROUNDED = WS-B * 255
                 COMPUTE WS-T = WS-Y * 16 + WS-X + 1
                 MOVE FUNCTION CHAR(WS-V + 1) TO L-CH(WS-T, 1) L-CH(WS-T, 2) L-CH(WS-T, 3)
                 MOVE FUNCTION CHAR(256) TO L-CH(WS-T, 4)
             END-PERFORM
         END-PERFORM
         GOBACK
     END-IF
*>   The inputs (12 section 1.8b).
     CALL "LIGHTMAP-PHASE" USING CLIENT-STATE WS-PHASE
     COMPUTE WS-U = WS-PHASE / 1000
     COMPUTE WS-SKY-FACTOR = 1 - 0.76 * WS-U
     COMPUTE WS-SKY-COLOUR(1) = 1 - WS-U * (1 - 122 / 255)
     MOVE WS-SKY-COLOUR(1) TO WS-SKY-COLOUR(2)
     MOVE 1 TO WS-SKY-COLOUR(3)
     MOVE 1 TO WS-TINT(1)
     COMPUTE WS-TINT(2) = 216 / 255
     COMPUTE WS-TINT(3) = 140 / 255
     COMPUTE WS-AMBIENT(1) = 10 / 255
     MOVE WS-AMBIENT(1) TO WS-AMBIENT(2) WS-AMBIENT(3)
*>   The nether and the end (DIMFX-ENV: DX-SKYBOX 1 and 2; 3.1): their ambient colour and the sky light factor 0; in the end the
*>   factor is the end flash intensity (38 section 11), a third of it while a boss bar makes world fog (flag 0x04), and the sky light
*>   colour is #ac60cd.
     IF DX-SKYBOX = 1 OR DX-SKYBOX = 2
         MOVE 0 TO WS-SKY-FACTOR
         MOVE DX-AMBIENT-R TO WS-AMBIENT(1)
         MOVE DX-AMBIENT-G TO WS-AMBIENT(2)
         MOVE DX-AMBIENT-B TO WS-AMBIENT(3)
     END-IF
     IF DX-SKYBOX = 2
         COMPUTE WS-SKY-FACTOR = DX-FLASH-OLD + (DX-FLASH - DX-FLASH-OLD) * CL-PARTIAL
         PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > HX-BB-COUNT
             IF FUNCTION MOD(HX-BB-FLAGS(WS-C), 8) >= 4
                 COMPUTE WS-SKY-FACTOR = (DX-FLASH-OLD + (DX-FLASH - DX-FLASH-OLD) * CL-PARTIAL) / 3
             END-IF
         END-PERFORM
         COMPUTE WS-SKY-COLOUR(1) = 172 / 255
         COMPUTE WS-SKY-COLOUR(2) = 96 / 255
         COMPUTE WS-SKY-COLOUR(3) = 205 / 255
     END-IF
     COMPUTE WS-BLOCK-FACTOR = 1.4 + CL-FLICKER
*>   Step 2: the night vision colour #999999 times its factor, where that is more than the ambient colour.
     CALL "LIGHTMAP-NIGHT-VISION" USING CLIENT-STATE WS-NV
     PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
         IF 0.6 * WS-NV > WS-AMBIENT(WS-C)
             COMPUTE WS-AMBIENT(WS-C) = 0.6 * WS-NV
         END-IF
     END-PERFORM
     COMPUTE WS-BOSS = HX-BB-DARK-O + (HX-BB-DARK - HX-BB-DARK-O) * CL-PARTIAL
     COMPUTE WS-GAMMA = CL-GAMMA / 1000
     PERFORM VARYING WS-Y FROM 0 BY 1 UNTIL WS-Y > 15
         PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
*>           Steps 1 to 4: the two brightnesses on the light curve, the ambient colour, the sky light, the tinted block light.
             COMPUTE WS-LEVEL = WS-Y / 15
             COMPUTE WS-SKY-B = WS-LEVEL / (4 - 3 * WS-LEVEL) * WS-SKY-FACTOR
             COMPUTE WS-LEVEL = WS-X / 15
             COMPUTE WS-BLOCK-B = WS-LEVEL / (4 - 3 * WS-LEVEL) * WS-BLOCK-FACTOR
             COMPUTE WS-MIX = 0.9 * (2 * WS-LEVEL - 1) * (2 * WS-LEVEL - 1)
             MOVE 0 TO WS-MAX
             PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
                 COMPUTE WS-COLOUR(WS-C) = WS-AMBIENT(WS-C) + WS-SKY-COLOUR(WS-C) * WS-SKY-B
                     + (WS-TINT(WS-C) + (1 - WS-TINT(WS-C)) * WS-MIX) * WS-BLOCK-B
*>               Step 5: the boss bar darkening. Step 6 (the Darkness effect) has no source. Step 7: the clamp.
                 COMPUTE WS-COLOUR(WS-C) = WS-COLOUR(WS-C) + (WS-COLOUR(WS-C) * WS-BOSS-TINT(WS-C) - WS-COLOUR(WS-C)) * WS-BOSS
                 IF WS-COLOUR(WS-C) > 1
                     MOVE 1 TO WS-COLOUR(WS-C)
                 END-IF
                 IF WS-COLOUR(WS-C) > WS-MAX
                     MOVE WS-COLOUR(WS-C) TO WS-MAX
                 END-IF
             END-PERFORM
*>           Steps 8 and 9: the lift of the dark levels, as far as the brightness option says.
             COMPUTE WS-LIFT = (1 - (1 - WS-MAX) ** 4) / WS-MAX
             COMPUTE WS-T = WS-Y * 16 + WS-X + 1
             PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
                 COMPUTE WS-V ROUNDED = (WS-COLOUR(WS-C) + (WS-COLOUR(WS-C) * WS-LIFT - WS-COLOUR(WS-C)) * WS-GAMMA) * 255
                 MOVE FUNCTION CHAR(WS-V + 1) TO L-CH(WS-T, WS-C)
             END-PERFORM
             MOVE FUNCTION CHAR(256) TO L-CH(WS-T, 4)
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM LIGHTMAP-FILL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHTMAP-TICK.
*> USING CLIENT-STATE: one client tick of the block light flicker (12 section 1.8b): flicker += (r1 - r2) x r3 x r4 x 0.1, then
*> flicker *= 0.9, with four successive draws of a random source without a seed.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-R                   FLOAT-LONG OCCURS 4 TIMES.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         COMPUTE WS-R(WS-I) = FUNCTION RANDOM
     END-PERFORM
     COMPUTE CL-FLICKER = (CL-FLICKER + (WS-R(1) - WS-R(2)) * WS-R(3) * WS-R(4) * 0.1) * 0.9
     GOBACK.
 END PROGRAM LIGHTMAP-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHTMAP-NIGHT-VISION.
*> USING CLIENT-STATE, factor out (FLOAT-LONG): the NightVisionFactor of 12 section 1.8b from the player's Night Vision effect (mob
*> effect id 15, 43 section effect colours): 1 while it has more than 200 ticks left (or no end), else
*> 0.7 + 0.3 x sin((remaining ticks - partial tick) x pi x 0.2); 0 without the effect.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-FACTOR               FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-FACTOR.
     MOVE 0 TO L-FACTOR
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EF-COUNT
         IF EF-ID(WS-I) = 15
             MOVE 1 TO L-FACTOR
             IF EF-DUR(WS-I) >= 0 AND EF-DUR(WS-I) <= 200
                 COMPUTE L-FACTOR = 0.7 + 0.3 * FUNCTION SIN((EF-DUR(WS-I) - CL-PARTIAL) * FUNCTION PI * 0.2)
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM LIGHTMAP-NIGHT-VISION.
