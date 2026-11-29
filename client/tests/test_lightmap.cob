*> Implementation test of LIGHTMAP-FILL (CC-0066; lightmap.cob): the 16 x 16 RGBA light map of the foundation, texel (block x, sky y)
*> grey max(max(x / 15, 0.1), y / 15 x daylight) with alpha 255, row 0 first.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHTMAP.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY TESTLIB.
 01 WS-MAP.
    05 WS-TEXEL OCCURS 256 TIMES.
       10 WS-CH            PIC X OCCURS 4 TIMES.
 01 WS-N                   PIC 999.
 01 WS-I                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-NIGHT.
    05 WS-NIGHT-TEXEL OCCURS 256 TIMES.
       10 WS-NIGHT-CH      PIC X OCCURS 4 TIMES.
 PROCEDURE DIVISION.
*>   The grey map of the foundation is left to the vibrant mode (the beta mode has the vanilla map: CC-0069).
     MOVE 2 TO CL-LIGHT-MODE
     MOVE 1000 TO SK-U
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap by day: no light is the floor 0.1 (025), block 15 is 255, sky 15 is 255, block 9 sky 0 is 153, alpha 255"
         TO TL-CASE
     MOVE "025 025 025 255 255 255 153 255" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(1, 1)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(1, 2)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(1, 3)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(1, 4)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(16, 1)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(241, 2)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(10, 3)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(256, 4)) - 1
     STRING WS-N DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 200 TO SK-U
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap at daylight 0.2: sky 15 is 051, sky 15 with block 9 is 153, sky 3 is the floor 025" TO TL-CASE
     MOVE "051 153 025" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(241, 1)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(250, 1)) - 1
     STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-N = FUNCTION ORD(WS-CH(49, 1)) - 1
     STRING WS-N DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The vanilla mode: the light map of 12 section 1.8 with the overworld inputs of 1.8b (worked values: section 9 V6 and V11).
     MOVE 1 TO CL-LIGHT-MODE
     MOVE 6000 TO PL-TIME
     MOVE 0 TO CL-GAMMA
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla V6 by day, gamma 0: (0, 0), (0, 7), (0, 15), (8, 0), (15, 0)" TO TL-CASE
     MOVE "010 010 010 056 056 056 255 255 255 089 077 054 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE 500 TO CL-GAMMA
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla V6 by day, gamma 0.5: (0, 0), (0, 7), (0, 15), (8, 0), (15, 0)" TO TL-CASE
     MOVE "024 024 024 108 108 108 255 255 255 149 129 090 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE 1000 TO CL-GAMMA
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla V6 by day, gamma 1: (0, 0), (0, 7), (0, 15), (8, 0), (15, 0)" TO TL-CASE
     MOVE "038 038 038 160 160 160 255 255 255 210 181 126 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE 500 TO CL-GAMMA
     MOVE 18000 TO PL-TIME
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-NIGHT
     MOVE WS-NIGHT TO WS-MAP
     MOVE "lightmap vanilla V6 at night (tick 18000), gamma 0.5: sky 15 block 0 is (0.2784, 0.2784, 0.5047); alpha 255" TO TL-CASE
     MOVE "071 071 129 255" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE 241 TO WS-T
     PERFORM SHOW-TEXEL
     COMPUTE WS-N = FUNCTION ORD(WS-CH(241, 4)) - 1
     STRING WS-N DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   CC-0069 (operator, 2026-11-29: beta differs from vanilla by the lack of smoothing): the beta mode has the same light map.
     MOVE 0 TO CL-LIGHT-MODE
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap beta CC-0069: at night (tick 18000), gamma 0.5, the map is the vanilla map (1 = all 1024 bytes equal)" TO TL-CASE
     MOVE "1" TO TL-EXPECTED
     MOVE "0" TO TL-OBSERVED
     IF WS-MAP = WS-NIGHT
         MOVE "1" TO TL-OBSERVED
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 1 TO CL-LIGHT-MODE
     MOVE 13140 TO PL-TIME
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla V11: at tick 13140 the sky factor is 0.24 and the sky light colour #7a7aff, as at night" TO TL-CASE
     MOVE "071 071 129" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE 241 TO WS-T
     PERFORM SHOW-TEXEL
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO CL-GAMMA
     MOVE 12205 TO PL-TIME
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla dusk: halfway 11270 to 13140 (tick 12205) the factor is 0.62 and the colour halfway: sky 15, gamma 0" TO TL-CASE
     MOVE "127 127 168" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE 241 TO WS-T
     PERFORM SHOW-TEXEL
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 23795 TO PL-TIME
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla dawn: halfway 22860 to 730 of the next day (tick 23795) as at dusk: sky 15, gamma 0" TO TL-CASE
     MOVE "127 127 168" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE 241 TO WS-T
     PERFORM SHOW-TEXEL
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO PL-TIME
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla dawn: that segment wraps the day: at tick 0 (1140 of 1870 ticks) the factor is 0.7033: sky 15, gamma 0" TO TL-CASE
     MOVE "153 153 189" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE 241 TO WS-T
     PERFORM SHOW-TEXEL
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The operator's rule: no place is darker by day than by night (every texel, every channel, at the default brightness).
     MOVE 500 TO CL-GAMMA
     MOVE 6000 TO PL-TIME
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE 0 TO WS-BAD
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 256
         PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
             IF WS-CH(WS-T, WS-C) < WS-NIGHT-CH(WS-T, WS-C)
                 ADD 1 TO WS-BAD
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE "lightmap vanilla: no texel is darker in any channel at tick 6000 than at tick 18000" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   CC-0067 FR-004, the other inputs of 12 section 1.8b. Expected values computed from the nine steps of 1.8 outside the program.
*>   The nether (3.1: ambient #302821, sky light factor 0) and the end (ambient #3f473f, factor 0): the sky level changes nothing.
     MOVE "T" TO TL-MODE
     MOVE 0 TO CL-GAMMA
     MOVE 6000 TO PL-TIME
     MOVE "minecraft:the_nether" TO PL-DIM-NAME
     CALL "DIMFX-ENV" USING CLIENT-STATE
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla nether inputs, gamma 0: (0, 0), (0, 7), (0, 15), (8, 0), (15, 0)" TO TL-CASE
     MOVE "048 040 033 048 040 033 048 040 033 127 107 077 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE "minecraft:the_end" TO PL-DIM-NAME
     CALL "DIMFX-ENV" USING CLIENT-STATE
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla end inputs without a flash, gamma 0: (0, 0), (0, 7), (0, 15), (8, 0), (15, 0)" TO TL-CASE
     MOVE "063 071 063 063 071 063 063 071 063 142 138 107 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
*>   The end flash (38 section 11) is the sky light factor, with the sky light colour #ac60cd; a third of it under a boss bar with world fog.
     MOVE 0.4 TO DX-FLASH DX-FLASH-OLD
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla end flash 0.4, gamma 0: the sky light factor is 0.4" TO TL-CASE
     MOVE "063 071 063 075 078 078 132 109 145 142 138 107 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE 2 TO HX-BB-COUNT
     MOVE 3 TO HX-BB-FLAGS(1)
     MOVE 5 TO HX-BB-FLAGS(2)
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla end flash 0.4 with a boss bar that makes world fog: the factor is a third of it" TO TL-CASE
     MOVE "063 071 063 067 073 068 086 084 090 142 138 107 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE 0 TO HX-BB-COUNT DX-FLASH DX-FLASH-OLD
     MOVE "minecraft:overworld" TO PL-DIM-NAME
     CALL "DIMFX-ENV" USING CLIENT-STATE
*>   Night Vision (effect id 15) with more than 200 ticks left: factor 1, colour #999999 in place of the ambient colour (step 2).
     MOVE 18000 TO PL-TIME
     MOVE 2 TO EF-COUNT
     MOVE 1 TO EF-ID(1)
     MOVE 5000 TO EF-DUR(1)
     MOVE 15 TO EF-ID(2)
     MOVE 201 TO EF-DUR(2)
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla Night Vision, 201 ticks left, at night, gamma 0: (0, 0), (0, 7), (0, 15), (8, 0), (15, 0)" TO TL-CASE
     MOVE "153 153 153 158 158 164 182 182 214 232 220 197 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE -1 TO EF-DUR(2)
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla Night Vision without end (duration -1): the same" TO TL-CASE
     PERFORM SHOW-FIVE
*>   100 ticks left at the tick's own state (partial tick 1): 0.7 + 0.3 sin(99 x pi x 0.2) = 0.5237.
     MOVE 100 TO EF-DUR(2)
     MOVE 1 TO CL-PARTIAL
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla Night Vision, 100 ticks left: the factor 0.5237 of the flash" TO TL-CASE
     MOVE "080 080 080 085 085 091 109 109 141 159 147 124 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE 0 TO EF-COUNT
*>   The boss bar darkening (step 5): the value of this tick and of the tick before, lerped by the partial tick.
     MOVE 6000 TO PL-TIME
     MOVE 1 TO HX-BB-DARK HX-BB-DARK-O
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla boss darkening 1 by day, gamma 0: every colour times (0.7, 0.6, 0.6) before the clamp" TO TL-CASE
     MOVE "007 006 006 039 033 033 186 159 159 063 046 032 255 217 211" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE 0 TO HX-BB-DARK-O
     MOVE 0.6 TO HX-BB-DARK
     MOVE 0.5 TO CL-PARTIAL
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla boss darkening from 0 to 0.6 at partial tick 0.5: the factor 0.3" TO TL-CASE
     MOVE "009 009 009 051 049 049 241 233 233 081 068 047 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
     MOVE 0 TO HX-BB-DARK
     MOVE 1 TO CL-PARTIAL
*>   The flicker: BlockFactor = 1.4 + 0.1.
     MOVE 0.1 TO CL-FLICKER
     CALL "LIGHTMAP-FILL" USING CLIENT-STATE WS-MAP
     MOVE "lightmap vanilla flicker 0.1 by day, gamma 0: the block light factor is 1.5" TO TL-CASE
     MOVE "010 010 010 056 056 056 255 255 255 095 082 057 255 255 255" TO TL-EXPECTED
     PERFORM SHOW-FIVE
*>   The random walk of a client tick: flicker = (flicker + (r1 - r2) x r3 x r4 x 0.1) x 0.9 with four draws in 0 to 1.
     MOVE 0.5 TO CL-FLICKER
     CALL "LIGHTMAP-TICK" USING CLIENT-STATE
     MOVE "lightmap flicker: one tick from 0.5 gives a value from 0.36 to 0.54 that is neither 0.5 nor 0.45 (a draw was made)" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF CL-FLICKER >= 0.36 AND CL-FLICKER <= 0.54 AND CL-FLICKER NOT = 0.45 AND CL-FLICKER NOT = 0.5
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO CL-FLICKER WS-BAD
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 200
         CALL "LIGHTMAP-TICK" USING CLIENT-STATE
         IF CL-FLICKER > 0.9 OR CL-FLICKER < -0.9
             ADD 1 TO WS-BAD
         END-IF
     END-PERFORM
     MOVE "lightmap flicker: over 200 ticks from 0 the value stays within 0.9 of 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BAD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

 SHOW-TEXEL.
     PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 3
         COMPUTE WS-N = FUNCTION ORD(WS-CH(WS-T, WS-C)) - 1
         STRING WS-N " " DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     END-PERFORM.

 SHOW-FIVE.
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-I
     MOVE 1 TO WS-T
     PERFORM SHOW-TEXEL
     MOVE 113 TO WS-T
     PERFORM SHOW-TEXEL
     MOVE 241 TO WS-T
     PERFORM SHOW-TEXEL
     MOVE 9 TO WS-T
     PERFORM SHOW-TEXEL
     MOVE 16 TO WS-T
     PERFORM SHOW-TEXEL
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-LIGHTMAP.
