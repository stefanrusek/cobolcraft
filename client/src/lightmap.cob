*> The light map of the world shaders (CC-0066; shim-abi section 9 cc_vk_lightmap; 12 section 1.8 for its shape): 16 x 16 RGBA, texel
*> (block level x, sky level y), row 0 first. The foundation fills it with the brightness the client drew before the lighting modes:
*> grey max(max(x / 15, 0.1), y / 15 x daylight), the daylight being SK-U thousandths; the light map of 12 section 1.8 replaces this
*> fill in CC-0067.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHTMAP-FILL.
*> USING CLIENT-STATE, the map out (1024 bytes).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-B                   FLOAT-LONG.
 01 WS-S                   FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-MAP.
    05 L-TEXEL OCCURS 256 TIMES.
       10 L-CH             PIC X OCCURS 4 TIMES.
 PROCEDURE DIVISION USING CLIENT-STATE L-MAP.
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
     GOBACK.
 END PROGRAM LIGHTMAP-FILL.
