*> The local player's water vision (docs/protocol/12-client-rendering.md section 3.3b): a counter of 0 to 600 client ticks with the
*> eyes in water (PL-WATER-VISION-TIME; client only, never sent or saved) and the value 0 to 1 read from it. The value shortens the
*> water fog (section 3.3c: the end distance times max(0.25, value)) and lifts its colour (section 3.3d step 4); RENDER-LIST-BUILD
*> reads it.
*>   WATER-VISION-TICK USING CLIENT-STATE: once per client tick, after the tick's fluid update set the eye flag (PL-EYES-WATER) and
*>     before the tick's movement (PHYS-TICK): with the eyes in water the counter grows by 1 (by 10 for a spectator, PL-MODE 3), with
*>     the eyes out it falls by 10; it stays within 0 to 600.
*>   WATER-VISION USING CLIENT-STATE, value (FLOAT-LONG): 0 with the eyes out of water whatever the counter holds, 1 from 600, else
*>     0.6 x a + 0.39999998 x b with a = min(counter / 100, 1) and b = 0 below 100, else (counter - 100) / 500.
*> A new player entity (Login and every Respawn: DIMENSION-ENTER) starts with the counter at 0.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WATER-VISION-TICK.
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     IF PL-EYES-WATER = 1
         IF PL-MODE = 3
             ADD 10 TO PL-WATER-VISION-TIME
         ELSE
             ADD 1 TO PL-WATER-VISION-TIME
         END-IF
     ELSE
         SUBTRACT 10 FROM PL-WATER-VISION-TIME
     END-IF
     COMPUTE PL-WATER-VISION-TIME = FUNCTION MAX(0, FUNCTION MIN(600, PL-WATER-VISION-TIME))
     GOBACK.
 END PROGRAM WATER-VISION-TICK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WATER-VISION.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-A                   FLOAT-LONG.
 01 WS-B                   FLOAT-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-VALUE                FLOAT-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-VALUE.
     MOVE 0 TO L-VALUE
     IF PL-EYES-WATER = 0
         GOBACK
     END-IF
     IF PL-WATER-VISION-TIME >= 600
         MOVE 1 TO L-VALUE
         GOBACK
     END-IF
     COMPUTE WS-A = FUNCTION MIN(PL-WATER-VISION-TIME / 100, 1)
     MOVE 0 TO WS-B
     IF PL-WATER-VISION-TIME >= 100
         COMPUTE WS-B = (PL-WATER-VISION-TIME - 100) / 500
     END-IF
     COMPUTE L-VALUE = 0.6 * WS-A + 0.39999998 * WS-B
     GOBACK.
 END PROGRAM WATER-VISION.
