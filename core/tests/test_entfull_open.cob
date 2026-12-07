*> CC-0219 (docs/protocol 18 section 6.11.3): a world whose entities/ storage holds more entities than the entity table has rows (1024) opens; the stored entities stay
*> stored until their chunk is loaded. A cobolcraft world (view distance 2, night, no hostile mobs) is saved, then 520 still, persistent mobs in chunk (100, 100) and 520
*> in chunk (-100, 100) are written to their chunks' payloads (1040 stored); the world is opened again and a player goes to each chunk in turn (by the spawn, where one
*> tick passes, so the first chunk's mobs are stored again before the second chunk's come in).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ENTFULL-OPEN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY ETIDS.
 COPY PROTO.
 01 WS-WORLD               PIC X(64) VALUE Z"build/core-test-world".
 01 WS-CREATED             BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-NAME                PIC X(16) VALUE "Ada".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 3.
 01 WS-CONN                BINARY-LONG.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-USED                BINARY-LONG.
 01 WS-ENTITIES            PIC X(8) VALUE "entities".
 01 WS-DIR                 PIC X(1024).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE "219" TO CS-SEED-TEXT
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     MOVE CW-DIM(1) TO WS-DIM
     CALL "CORE-SAVE"
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PERSIST-DIM-DIR" USING WS-DIM WS-ENTITIES WS-DIR WS-LENGTH
     MOVE ET-SODGRAZER TO WS-TYPE
     MOVE 100 TO WS-CX MOVE 100 TO WS-CZ
     PERFORM STORE-CHUNK
     MOVE -100 TO WS-CX
     PERFORM STORE-CHUNK

     CALL "CORE-WORLD-OPEN" USING WS-WORLD CORE-SETTINGS WS-CREATED
     MOVE 16001 TO CW-TIME
     MOVE "test entfull open: a world storing 1040 entities opens and none is in the table before its chunk is loaded" TO TL-CASE
     PERFORM COUNT-USED
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-USED TO TL-OBSERVED-N
     PERFORM CHECK-N
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-CONN
     MOVE 999999999 TO CN-KA-DEADLINE(WS-CONN)
     MOVE CN-PLAYER(WS-CONN) TO WS-PLAYER
     MOVE 1608.5 TO WS-FX MOVE 1608.5 TO WS-FZ
     PERFORM GO-TO
     MOVE "test entfull open: the player at chunk (100, 100): its 520 mobs are in the table" TO TL-CASE
     MOVE 100 TO WS-CX
     PERFORM COUNT-CHUNK
     MOVE 520 TO TL-EXPECTED-N
     MOVE WS-N TO TL-OBSERVED-N
     PERFORM CHECK-N
*>   back at the spawn for a tick (the mobs of chunk (100, 100) go to its storage), then to chunk (-100, 100)
     MOVE 0.5 TO WS-FX WS-FZ
     PERFORM GO-TO
     CALL "TEST-TICKS" USING WS-ONE
     MOVE -1591.5 TO WS-FX MOVE 1608.5 TO WS-FZ
     PERFORM GO-TO
     MOVE "test entfull open: the player at chunk (-100, 100): its 520 mobs are in the table" TO TL-CASE
     MOVE -100 TO WS-CX
     PERFORM COUNT-CHUNK
     MOVE 520 TO TL-EXPECTED-N
     MOVE WS-N TO TL-OBSERVED-N
     PERFORM CHECK-N
     MOVE "test entfull open: and those of chunk (100, 100) are not (they went back to its storage)" TO TL-CASE
     MOVE 100 TO WS-CX
     PERFORM COUNT-CHUNK
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-N TO TL-OBSERVED-N
     PERFORM CHECK-N
     STOP RUN.

*> 520 still, persistent mobs in chunk (WS-CX, WS-CZ) are written to its entities/ payload and taken out of the table again.
 STORE-CHUNK.
     PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 519
         COMPUTE WS-FX = WS-CX * 16 + FUNCTION MOD(WS-K, 16) + 0.5
         DIVIDE WS-K BY 16 GIVING WS-Q
         COMPUTE WS-FZ = WS-CZ * 16 + FUNCTION MOD(WS-Q, 16) + 0.5
         DIVIDE WS-K BY 256 GIVING WS-Q
         COMPUTE WS-FY = 60 + WS-Q
         CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-ROW
         MOVE 1 TO EN-PERSISTENT(WS-ROW) EN-NO-AI(WS-ROW)
     END-PERFORM
     CALL "PB-RESET" USING PB-BUFFER
     CALL "ENTITY-NBT-WRITE" USING WS-DIM WS-CX WS-CZ PB-BUFFER
     CALL "REGION-WRITE" USING WS-DIR WS-LENGTH WS-CX WS-CZ PB-BUFFER WS-OUTCOME
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0
             CALL "ENTITY-REMOVE" USING WS-I
         END-IF
     END-PERFORM.

*> The player goes to (WS-FX, 60, WS-FZ); the chunks follow; the connection is drained.
 GO-TO.
     MOVE 60 TO WS-FY
     CALL "CMD-MOVE-PLAYER" USING WS-PLAYER WS-DIM WS-FX WS-FY WS-FZ
     CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
     CALL "PB-RESET" USING PB-BUFFER
     CALL "TEST-DRAIN" USING WS-CONN PB-BUFFER WS-CLOSE.

 COUNT-USED.
     MOVE 0 TO WS-USED
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1
             ADD 1 TO WS-USED
         END-IF
     END-PERFORM.

*> WS-N: the mobs in the table in chunk (WS-CX, 100).
 COUNT-CHUNK.
     MOVE 0 TO WS-N
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0 AND FUNCTION INTEGER(EN-X(WS-I) / 16) = WS-CX
                 AND FUNCTION INTEGER(EN-Z(WS-I) / 16) = 100
             ADD 1 TO WS-N
         END-IF
     END-PERFORM.

 CHECK-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-ENTFULL-OPEN.

 COPY CORETEST.
