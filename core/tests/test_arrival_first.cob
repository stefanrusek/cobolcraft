*> The arrival-first rule (CC-0205; core/src/chunk-feed.cob CHUNK-FEED-ARRIVE, gen-queue.cob GEN-QUEUE-PURGE and GEN-QUEUE-SAVED): after a teleport in a dimension whose chunks come from
*> the generation queue, the requests around the old position are dropped (the queue's entries, the job in progress, a busy worker's request), the chunk under the arrival point and its
*> ring are queued by the teleport itself, the first chunk generated and the first chunk sent is the arrival chunk, then its ring; a chunk that the save holds is read from the save and
*> never generated. Standard pipeline over core/tests/fixtures/gen, view distance 2 (25 chunks, the arrival chunk is cell 13 of the feed square).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ARRIVAL-FIRST.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY GENSTAGE.
 COPY CLIMATE.
 COPY CBLOCKS.
 COPY CHUNKFEED.
 COPY GENQUEUE.
 01 WS-DIR                 PIC X(1100) VALUE "core/tests/fixtures/gen".
 01 WS-STATUS              BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-DIM3                BINARY-LONG VALUE 3.
 01 WS-MINS.
    05 WS-MIN              BINARY-DOUBLE OCCURS 6 TIMES.
 01 WS-MAXS.
    05 WS-MAX              BINARY-DOUBLE OCCURS 6 TIMES.
 01 WS-OFFSET              BINARY-DOUBLE VALUE 0.
 01 WS-NAME                PIC X(40).
 01 WS-PLAYER-NAME         PIC X(16) VALUE "Arrive".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 6.
 01 WS-CONN                BINARY-LONG.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-TEXT                PIC X(1024).
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG VALUE 250.
 01 WS-Z                   FLOAT-LONG VALUE 8.5.
 01 WS-ROW                 BINARY-LONG.
 01 WS-OLD-ROW             BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG VALUE 0.
 01 WS-OLD-CX              BINARY-LONG.
 01 WS-OLD-CZ              BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-TICKS               BINARY-LONG.
 01 WS-STALE               BINARY-LONG.
 01 WS-RING1               BINARY-LONG.
 01 WS-SUM                 BINARY-LONG.
 01 WS-INNER               BINARY-LONG.
 01 WS-FIRST-SENT          BINARY-LONG.
 01 WS-FIRST-GEN           BINARY-LONG.
 01 WS-NINE-TOTAL          BINARY-LONG.
 01 WS-NINE-INNER          BINARY-LONG.
 01 WS-GENERATED           BINARY-DOUBLE.
 01 WS-WORKERS             BINARY-LONG.
 01 WS-COMMAND              PIC X(120) VALUE "mkdir -p build/core-test-world/dimensions/minecraft/overworld/region".
 01 WS-SLEEP               PIC 9V99 VALUE 0.05.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 12345 TO CW-SEED
     MOVE 6 TO CB-BLOCK-COUNT
     MOVE 300 TO CB-STATE-COUNT
     MOVE 11 TO CB-EPOCH
     MOVE "minecraft:air" TO CB-KEY(1)
     MOVE 13 TO CB-KEY-LENGTH(1)
     MOVE 0 TO CB-DEFAULT-STATE(1)
     MOVE "minecraft:stone" TO CB-KEY(2)
     MOVE 15 TO CB-KEY-LENGTH(2)
     MOVE 1 TO CB-DEFAULT-STATE(2)
     MOVE "minecraft:water" TO CB-KEY(3)
     MOVE 15 TO CB-KEY-LENGTH(3)
     MOVE 86 TO CB-DEFAULT-STATE(3)
     MOVE "minecraft:lava" TO CB-KEY(4)
     MOVE 14 TO CB-KEY-LENGTH(4)
     MOVE 102 TO CB-DEFAULT-STATE(4)
     MOVE 2 TO CBI-COUNT
     MOVE "minecraft:plains" TO CBI-KEY(1)
     MOVE 16 TO CBI-KEY-LENGTH(1)
     MOVE "minecraft:desert" TO CBI-KEY(2)
     MOVE 16 TO CBI-KEY-LENGTH(2)
     CALL "CLIMATE-POINTS-RESET"
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
         MOVE -10000 TO WS-MIN(WS-I)
         MOVE 10000 TO WS-MAX(WS-I)
     END-PERFORM
     MOVE 1399 TO WS-MAX(6)
     MOVE "minecraft:plains" TO WS-NAME
     CALL "CLIMATE-POINT-ADD" USING WS-NAME WS-MINS WS-MAXS WS-OFFSET
     MOVE 10000 TO WS-MAX(6)
     MOVE 1400 TO WS-MIN(6)
     MOVE "minecraft:desert" TO WS-NAME
     CALL "CLIMATE-POINT-ADD" USING WS-NAME WS-MINS WS-MAXS WS-OFFSET
     CALL "WORLDGEN-FREE"
     CALL "NOISES-LOAD" USING WS-DIR WS-STATUS
     CALL "DENSITY-FUNCTIONS-LOAD" USING WS-DIR WS-STATUS
     CALL "GEN-QUEUE-RESET"
     INITIALIZE GEN-STAGES


     CALL "TEST-JOIN-UNDRAINED" USING WS-PLAYER-NAME WS-NAME-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-PLAYER
     MOVE 3 TO PL-DIM(WS-PLAYER)
     MOVE 8.5 TO PL-X(WS-PLAYER)
     MOVE 250 TO PL-Y(WS-PLAYER)
     MOVE 8.5 TO PL-Z(WS-PLAYER)
     CALL "CHUNKS-INITIAL-BATCH" USING WS-CONN
     CALL "TEST-TICKS-ANSWERED" USING WS-TWO
     CALL "TEST-DRAIN-IDS" USING WS-CONN WS-TEXT
*>   a chunk that the save holds, far from every view: all air, written as a changed chunk is and released
     CALL "SYSTEM" USING WS-COMMAND
     MOVE 300 TO WS-CX
     CALL "WORLD-CACHE-ROW-NEW" USING WS-DIM3 WS-CX WS-CZ WS-ROW
     MOVE 1 TO CK-CHANGED(WS-ROW)
     CALL "PERSIST-CHUNK-SAVE" USING WS-ROW
     CALL "WORLD-CHUNK-RELEASE" USING WS-ROW

*>   the queue holds requests around chunk (0, 0) and the job of the tick is one of them: a teleport to chunk (100, 0)
     MOVE "arrival first: before the teleport the queue holds requests around the old position and a job is in progress there" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF GQ-COUNT > 0 AND GJ-ACTIVE NOT = 0 AND GJ-CX < 3
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 100 TO WS-CX
     PERFORM DO-TELEPORT
     PERFORM COUNT-QUEUE
     MOVE "arrival first: after the teleport no queued chunk lies outside the view around the arrival point" TO TL-CASE
     MOVE WS-STALE TO TL-OBSERVED-N
     MOVE 0 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival first: the job in progress around the old position is dropped and the job is the arrival chunk" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF GJ-ACTIVE NOT = 0 AND GJ-CX = 100 AND GJ-CZ = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival first: the eight chunks of the ring round the arrival chunk are queued by the teleport itself" TO TL-CASE
     MOVE WS-RING1 TO TL-OBSERVED-N
     MOVE 8 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE GQ-GENERATED TO WS-GENERATED
     MOVE 0 TO WS-TICKS WS-SUM WS-FIRST-SENT WS-FIRST-GEN WS-NINE-TOTAL WS-NINE-INNER
     PERFORM UNTIL WS-SUM >= 9 OR WS-TICKS > 6000
         CALL "TEST-TICKS-ANSWERED" USING WS-ONE
         ADD 1 TO WS-TICKS
         IF WS-FIRST-GEN = 0 AND GQ-GENERATED > WS-GENERATED
             MOVE 2 TO WS-FIRST-GEN
             CALL "WORLD-FIND" USING WS-DIM3 WS-CX WS-CZ WS-ROW
             IF WS-ROW > 0
                 MOVE 1 TO WS-FIRST-GEN
             END-IF
         END-IF
         PERFORM COUNT-SENT
         IF WS-FIRST-SENT = 0 AND WS-SUM > 0
             MOVE 2 TO WS-FIRST-SENT
             IF WS-SUM = 1 AND CF-SENT(WS-PLAYER, 13) = 1
                 MOVE 1 TO WS-FIRST-SENT
             END-IF
         END-IF
     END-PERFORM
     MOVE WS-SUM TO WS-NINE-TOTAL
     MOVE WS-INNER TO WS-NINE-INNER
     MOVE "arrival first: the first chunk generated after the teleport is the arrival chunk" TO TL-CASE
     MOVE WS-FIRST-GEN TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival first: the first chunk sent after the teleport is the arrival chunk, alone" TO TL-CASE
     MOVE WS-FIRST-SENT TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival first: the first nine chunks sent are the arrival chunk and its ring (sent 9, of them in the ring 9)" TO TL-CASE
     COMPUTE TL-OBSERVED-N = WS-NINE-TOTAL * 10 + WS-NINE-INNER
     MOVE 99 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   a teleport to the chunk the save holds: read from the save inside the teleport, never generated, sent by the next tick
     MOVE GQ-GENERATED TO WS-GENERATED
     MOVE 300 TO WS-CX
     PERFORM DO-TELEPORT
     CALL "WORLD-FIND" USING WS-DIM3 WS-CX WS-CZ WS-ROW
     MOVE "arrival first: an arrival chunk that the save holds is loaded by the teleport itself, from the save (nothing generated)" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0 AND GQ-GENERATED = WS-GENERATED AND NOT (GJ-ACTIVE NOT = 0 AND GJ-CX = 300 AND GJ-CZ = 0)
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "TEST-TICKS-ANSWERED" USING WS-ONE
     MOVE "arrival first: the saved arrival chunk is sent by the first tick after the teleport" TO TL-CASE
     MOVE CF-SENT(WS-PLAYER, 13) TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   with a generation worker: its request around the old position is dropped, the arrival chunk is its next
     MOVE 1 TO WS-WORKERS
     CALL "GEN-WORKERS-CONFIG" USING WS-WORKERS
     MOVE 500 TO WS-CX
     PERFORM DO-TELEPORT
     CALL "TEST-TICKS-ANSWERED" USING WS-TWO
     MOVE "arrival first: before the next teleport the worker is busy with a request" TO TL-CASE
     MOVE GW-BUSY(1) TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE GW-CX(1) TO WS-OLD-CX
     MOVE GW-CZ(1) TO WS-OLD-CZ
     MOVE GQ-GENERATED TO WS-GENERATED
     MOVE 700 TO WS-CX
     PERFORM DO-TELEPORT
     MOVE "arrival first: the worker's request around the old position is dropped and the worker makes the arrival chunk" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF GW-BUSY(1) = 1 AND GW-CX(1) = 700 AND GW-CZ(1) = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-TICKS
     PERFORM UNTIL GQ-GENERATED > WS-GENERATED OR WS-TICKS > 6000
         CALL "TEST-TICKS-ANSWERED" USING WS-ONE
         ADD 1 TO WS-TICKS
         IF GQ-GENERATED = WS-GENERATED
             CALL "C$SLEEP" USING WS-SLEEP
         END-IF
     END-PERFORM
     CALL "WORLD-FIND" USING WS-DIM3 WS-CX WS-CZ WS-ROW
     CALL "WORLD-FIND" USING WS-DIM3 WS-OLD-CX WS-OLD-CZ WS-OLD-ROW
     MOVE "arrival first: the first chunk the worker delivers after the teleport is the arrival chunk (the old request never loads)" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0 AND WS-OLD-ROW = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-WORKERS
     CALL "GEN-WORKERS-CONFIG" USING WS-WORKERS
     GOBACK.

 DO-TELEPORT.
     COMPUTE WS-X = WS-CX * 16 + 8.5
     CALL "CMD-MOVE-PLAYER" USING WS-PLAYER WS-DIM3 WS-X WS-Y WS-Z
     CALL "TEST-DRAIN-IDS" USING WS-CONN WS-TEXT.

 COUNT-QUEUE.
     MOVE 0 TO WS-STALE WS-RING1
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > GQ-COUNT
         COMPUTE WS-DX = FUNCTION ABS(GQ-X(WS-I) - WS-CX)
         COMPUTE WS-DZ = FUNCTION ABS(GQ-Z(WS-I) - WS-CZ)
         IF WS-DX > 3 OR WS-DZ > 3 OR GQ-DIM(WS-I) NOT = 3
             ADD 1 TO WS-STALE
         END-IF
         IF FUNCTION MAX(WS-DX, WS-DZ) = 1
             ADD 1 TO WS-RING1
         END-IF
     END-PERFORM.

 COUNT-SENT.
     MOVE 0 TO WS-SUM WS-INNER
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 25
         ADD CF-SENT(WS-PLAYER, WS-I) TO WS-SUM
     END-PERFORM
     PERFORM VARYING WS-DZ FROM 1 BY 1 UNTIL WS-DZ > 3
         PERFORM VARYING WS-DX FROM 1 BY 1 UNTIL WS-DX > 3
             COMPUTE WS-I = WS-DZ * 5 + WS-DX + 1
             ADD CF-SENT(WS-PLAYER, WS-I) TO WS-INNER
         END-PERFORM
     END-PERFORM.
 END PROGRAM TEST-ARRIVAL-FIRST.
 COPY CORETEST.
