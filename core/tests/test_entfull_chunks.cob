*> CC-0219 (docs/protocol 18 section 6.11.3): the entities of a chunk that leaves the view of every player (more than view distance + 2 chunks from each player's chunk) are
*> written to the chunk's entities/ storage and leave the entity table; they come back with their saved state (type, position, health, UUID, persistence) when the chunk is
*> loaded again, each once, with a new network id (the UUID stays). A cobolcraft world at view distance 2, night and no hostile mobs (no natural spawn).
*>   1 a still, persistent mob with 5 health and a ground item near the spawn; the player goes 1000 chunks away: both rows leave the table; back: both are there once.
*>   2 the player walks 1000 chunks east one chunk a step and leaves a persistent mob in each chunk it enters: the table holds the mobs within 4 chunks of the
*>     player and the player (6 rows), not one row per chunk visited; back at the start the first mobs are there, each once.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ENTFULL-CHUNKS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY ETIDS.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-NAME                PIC X(16) VALUE "Ada".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 3.
 01 WS-CONN                BINARY-LONG.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ITEM-ROW            BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-VX                  FLOAT-LONG VALUE 0.
 01 WS-VY                  FLOAT-LONG VALUE 0.
 01 WS-VZ                  FLOAT-LONG VALUE 0.
 01 WS-YAW                 FLOAT-SHORT VALUE 30.
 01 WS-ITEM                BINARY-LONG VALUE 3.
 01 WS-ITEM-COUNT          BINARY-LONG VALUE 7.
 01 WS-DELAY               BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-USED                BINARY-LONG.
 01 WS-UUID                PIC X(16).
 01 WS-MOB-UUID            PIC X(16).
 01 WS-MOB-ID              BINARY-LONG.
 01 WS-MOB-X               FLOAT-LONG.
 01 WS-MOB-Y               FLOAT-LONG.
 01 WS-MOB-Z               FLOAT-LONG.
 01 WS-ITEM-UUID           PIC X(16).
 01 WS-FIRST.
    05 WS-FIRST-UUID       PIC X(16) OCCURS 3 TIMES.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE "219" TO CS-SEED-TEXT
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-CONN
     MOVE 999999999 TO CN-KA-DEADLINE(WS-CONN)
     MOVE CN-PLAYER(WS-CONN) TO WS-PLAYER
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM

*>   1: a mob and a ground item in chunk (1, 1), two chunks from the player's chunk (0, 0).
     MOVE ET-SODGRAZER TO WS-TYPE
     MOVE 20.5 TO WS-FX MOVE 60 TO WS-FY MOVE 20.5 TO WS-FZ
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-ROW
     MOVE 5 TO EN-HEALTH(WS-ROW)
     MOVE 1 TO EN-PERSISTENT(WS-ROW) EN-NO-AI(WS-ROW)
     MOVE EN-UUID(WS-ROW) TO WS-MOB-UUID
     MOVE EN-ID(WS-ROW) TO WS-MOB-ID
     MOVE EN-X(WS-ROW) TO WS-MOB-X
     MOVE EN-Y(WS-ROW) TO WS-MOB-Y
     MOVE EN-Z(WS-ROW) TO WS-MOB-Z
     MOVE 24.5 TO WS-FX MOVE 22.5 TO WS-FZ
     CALL "GI-SPAWN" USING WS-DIM WS-FX WS-FY WS-FZ WS-VX WS-VY WS-VZ WS-ITEM WS-ITEM-COUNT WS-DELAY WS-ITEM-ROW
     MOVE EN-UUID(WS-ITEM-ROW) TO WS-ITEM-UUID
     MOVE 16000.5 TO WS-FX MOVE 0.5 TO WS-FZ
     PERFORM GO-TO
     CALL "TEST-TICKS" USING WS-ONE
     MOVE "test entfull chunks: the mob of a chunk 1000 chunks from the player is not in the entity table (18 6.11.3)" TO TL-CASE
     MOVE WS-MOB-UUID TO WS-UUID
     PERFORM COUNT-UUID
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-N TO TL-OBSERVED-N
     PERFORM CHECK-N
     MOVE "test entfull chunks: the ground item of that chunk is not in the entity table" TO TL-CASE
     MOVE WS-ITEM-UUID TO WS-UUID
     PERFORM COUNT-UUID
     MOVE WS-N TO TL-OBSERVED-N
     PERFORM CHECK-N
     MOVE 0.5 TO WS-FX MOVE 0.5 TO WS-FZ
     PERFORM GO-TO
     MOVE "test entfull chunks: back at the spawn the mob is in the table once (its chunk loaded again)" TO TL-CASE
     MOVE WS-MOB-UUID TO WS-UUID
     PERFORM COUNT-UUID
     MOVE WS-AT TO WS-ROW
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-N TO TL-OBSERVED-N
     PERFORM CHECK-N
     IF WS-N = 1
         MOVE "test entfull chunks: the mob that came back has its type" TO TL-CASE
         MOVE ET-SODGRAZER TO TL-EXPECTED-N
         MOVE EN-TYPE(WS-ROW) TO TL-OBSERVED-N
         PERFORM CHECK-N
         MOVE "test entfull chunks: the mob that came back has its health 5" TO TL-CASE
         MOVE 5 TO TL-EXPECTED-N
         MOVE EN-HEALTH(WS-ROW) TO TL-OBSERVED-N
         PERFORM CHECK-N
         MOVE "test entfull chunks: the mob that came back is persistent (PersistenceRequired)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE EN-PERSISTENT(WS-ROW) TO TL-OBSERVED-N
         PERFORM CHECK-N
         MOVE "test entfull chunks: the mob that came back is at its position" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         IF EN-X(WS-ROW) = WS-MOB-X AND EN-Y(WS-ROW) = WS-MOB-Y AND EN-Z(WS-ROW) = WS-MOB-Z
             MOVE 1 TO TL-OBSERVED-N
         END-IF
         PERFORM CHECK-N
         MOVE "test entfull chunks: the mob that came back has a new network id (its UUID stays)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         IF EN-ID(WS-ROW) NOT = WS-MOB-ID
             MOVE 1 TO TL-OBSERVED-N
         END-IF
         PERFORM CHECK-N
     END-IF
     MOVE "test entfull chunks: back at the spawn the ground item is in the table once with its stack" TO TL-CASE
     MOVE WS-ITEM-UUID TO WS-UUID
     PERFORM COUNT-UUID
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-N TO TL-OBSERVED-N
     IF WS-N = 1
         IF EN-ITEM(WS-AT) NOT = WS-ITEM OR EN-ITEM-COUNT(WS-AT) NOT = WS-ITEM-COUNT
             MOVE 0 TO TL-OBSERVED-N
         END-IF
     END-IF
     PERFORM CHECK-N
*>   the mob and the item leave again before the walk
     MOVE -15999.5 TO WS-FX MOVE 0.5 TO WS-FZ
     PERFORM GO-TO
     CALL "TEST-TICKS" USING WS-ONE

*>   2: 1000 chunks east of the spawn, one chunk a step, a persistent still mob in each chunk entered.
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 1000
         COMPUTE WS-FX = WS-K * 16 + 8.5
         MOVE 8.5 TO WS-FZ
         PERFORM GO-TO
         MOVE 60 TO WS-FY
         CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-FX WS-FY WS-FZ WS-YAW WS-ROW
         MOVE 1 TO EN-PERSISTENT(WS-ROW) EN-NO-AI(WS-ROW)
         IF WS-K <= 3
             MOVE EN-UUID(WS-ROW) TO WS-FIRST-UUID(WS-K)
         END-IF
         CALL "TEST-TICKS" USING WS-ONE
     END-PERFORM
     MOVE 0 TO WS-USED
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1
             ADD 1 TO WS-USED
         END-IF
     END-PERFORM
     MOVE "test entfull chunks: after walking 1000 chunks the table holds the player and the mobs of the 5 chunks within 4 of it" TO TL-CASE
     MOVE 6 TO TL-EXPECTED-N
     MOVE WS-USED TO TL-OBSERVED-N
     PERFORM CHECK-N
     MOVE 24.5 TO WS-FX MOVE 8.5 TO WS-FZ
     PERFORM GO-TO
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
         MOVE SPACES TO TL-CASE
         STRING "test entfull chunks: back at the start the mob of chunk " FUNCTION CHAR(WS-K + 49) " is in the table once"
             DELIMITED BY SIZE INTO TL-CASE
         MOVE WS-FIRST-UUID(WS-K) TO WS-UUID
         PERFORM COUNT-UUID
         MOVE 1 TO TL-EXPECTED-N
         MOVE WS-N TO TL-OBSERVED-N
         PERFORM CHECK-N
     END-PERFORM
     STOP RUN.

*> The player goes to (WS-FX, 60, WS-FZ) in its dimension; the chunks follow; the connection is drained.
 GO-TO.
     MOVE 60 TO WS-FY
     CALL "CMD-MOVE-PLAYER" USING WS-PLAYER WS-DIM WS-FX WS-FY WS-FZ
     CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
     CALL "PB-RESET" USING PB-BUFFER
     CALL "TEST-DRAIN" USING WS-CONN PB-BUFFER WS-CLOSE.

*> WS-N: the rows in use with the UUID WS-UUID; WS-AT the last of them.
 COUNT-UUID.
     MOVE 0 TO WS-N WS-AT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-UUID(WS-I) = WS-UUID
             ADD 1 TO WS-N
             MOVE WS-I TO WS-AT
         END-IF
     END-PERFORM.

 CHECK-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-ENTFULL-CHUNKS.

 COPY CORETEST.
