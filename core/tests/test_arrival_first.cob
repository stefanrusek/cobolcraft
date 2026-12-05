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
 01 WS-REGION               PIC X(8) VALUE "region".
 01 WS-REGION-DIR           PIC X(1024).
 01 WS-REGION-LENGTH        BINARY-LONG.
 01 WS-OUTCOME              BINARY-LONG.
 01 WS-CAPACITY             BINARY-LONG VALUE 64.
 01 WS-JUNK                 PIC X(16) VALUE "not a chunk".
 01 WS-JUNK-LENGTH          BINARY-LONG VALUE 16.
 01 WS-KEEP                 BINARY-LONG.
 01 WS-JOB-CX               BINARY-LONG.
 01 WS-JOB-CZ               BINARY-LONG.
 01 WS-FAR                  BINARY-LONG VALUE 9000.
 01 WS-FAR-Z                BINARY-LONG VALUE 9000.
 01 WS-FOUND                BINARY-LONG.
 COPY PROTO.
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

*>   a teleport of two chunks (to chunk (102, 0)): the requests the new view still holds are kept, the job too when its chunk is one of them
     CALL "TEST-TICKS-ANSWERED" USING WS-TWO
     MOVE GJ-CX TO WS-JOB-CX
     MOVE GJ-CZ TO WS-JOB-CZ
     MOVE 0 TO WS-KEEP
     IF GJ-ACTIVE NOT = 0 AND WS-JOB-CX >= 99 AND WS-JOB-CX <= 105 AND FUNCTION ABS(WS-JOB-CZ) <= 3
         MOVE 1 TO WS-KEEP
     END-IF
     MOVE 0 TO WS-FOUND
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > GQ-COUNT
         IF GQ-X(WS-I) >= 99
             ADD 1 TO WS-FOUND
         END-IF
     END-PERFORM
     MOVE 102 TO WS-CX
     PERFORM DO-TELEPORT
     PERFORM COUNT-QUEUE
     MOVE "arrival first: a teleport of two chunks drops the requests outside the new view and keeps the ones inside it" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-STALE = 0 AND WS-FOUND > 0 AND GQ-COUNT >= WS-FOUND - 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "arrival first: the job in progress is kept when the new view holds its chunk, dropped for the arrival chunk when not" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-KEEP = 1 AND GJ-ACTIVE NOT = 0 AND GJ-CX = WS-JOB-CX AND GJ-CZ = WS-JOB-CZ
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     IF WS-KEEP = 0 AND GJ-ACTIVE NOT = 0 AND FUNCTION ABS(GJ-CX - 102) <= 3
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   while a spawn area is being made nothing is dropped
     CALL "GEN-QUEUE-WANT" USING WS-DIM3 WS-FAR WS-FAR-Z
     MOVE 1 TO GQ-SP-STATE
     CALL "GEN-QUEUE-PURGE"
     PERFORM FIND-FAR
     MOVE "arrival first: while a spawn area is being made a request outside every view stays queued" TO TL-CASE
     MOVE WS-FOUND TO TL-OBSERVED-N
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO GQ-SP-STATE
     CALL "GEN-QUEUE-PURGE"
     PERFORM FIND-FAR
     MOVE "arrival first: afterwards the request outside every view is dropped" TO TL-CASE
     MOVE WS-FOUND TO TL-OBSERVED-N
     MOVE 0 TO TL-EXPECTED-N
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

*>   a chunk whose entry in the save does not read (07 section 6.3: it reads as absent) is generated: the teleport starts its job
     CALL "PERSIST-DIM-DIR" USING WS-DIM3 WS-REGION WS-REGION-DIR WS-REGION-LENGTH
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-APPEND-BYTES" USING PB-BUFFER WS-JUNK WS-JUNK-LENGTH
     MOVE 400 TO WS-CX
     CALL "REGION-WRITE" USING WS-REGION-DIR WS-REGION-LENGTH WS-CX WS-CZ PB-BUFFER WS-OUTCOME
     CALL "PB-FREE" USING PB-BUFFER
     PERFORM DO-TELEPORT
     CALL "WORLD-FIND" USING WS-DIM3 WS-CX WS-CZ WS-ROW
     MOVE "arrival first: an arrival chunk whose entry in the save does not read is not loaded from it and its generation starts (job at the arrival chunk)" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-OUTCOME = 0 AND WS-ROW = 0 AND GJ-ACTIVE NOT = 0 AND GJ-CX = 400 AND GJ-CZ = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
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
     CALL "TEST-TICKS-ANSWERED" USING WS-TWO
     MOVE GW-CX(1) TO WS-OLD-CX
     MOVE GW-CZ(1) TO WS-OLD-CZ
     MOVE GW-SLOT(1) TO WS-KEEP
     MOVE 702 TO WS-CX
     PERFORM DO-TELEPORT
     MOVE "arrival first: a teleport of two chunks leaves the worker with its request when the new view holds that chunk" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-OLD-CX >= 699 AND GW-BUSY(1) = 1 AND GW-CX(1) = WS-OLD-CX AND GW-CZ(1) = WS-OLD-CZ AND GW-SLOT(1) = WS-KEEP
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   the arrival's larger pool: while the arrival chunk or a chunk of its ring is still to be made the pool is the loading pool (here 2 workers for a pool of 1)
     MOVE 2 TO GQ-LOAD-WORKERS
     MOVE 900 TO WS-CX
     PERFORM DO-TELEPORT
     MOVE "arrival first: after a teleport the loading pool makes the arrival chunk and its ring (two workers busy, the first with the arrival chunk)" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF GW-BUSY(1) = 1 AND GW-CX(1) = 900 AND GW-CZ(1) = 0 AND GW-BUSY(2) = 1 AND FUNCTION ABS(GW-CX(2) - 900) <= 1 AND FUNCTION ABS(GW-CZ(2)) <= 1
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-TICKS WS-INNER
     PERFORM UNTIL WS-INNER >= 9 OR WS-TICKS > 6000
         CALL "TEST-TICKS-ANSWERED" USING WS-ONE
         ADD 1 TO WS-TICKS
         CALL "C$SLEEP" USING WS-SLEEP
         MOVE 0 TO WS-INNER
         PERFORM VARYING WS-DZ FROM -1 BY 1 UNTIL WS-DZ > 1
             PERFORM VARYING WS-DX FROM 899 BY 1 UNTIL WS-DX > 901
                 CALL "WORLD-FIND" USING WS-DIM3 WS-DX WS-DZ WS-ROW
                 IF WS-ROW > 0
                     ADD 1 TO WS-INNER
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   the second worker ends the request it was given while the arrival was served; only an idle worker above the pool is stopped
     MOVE 0 TO WS-TICKS
     PERFORM UNTIL GW-BUSY(2) = 0 OR WS-TICKS > 6000
         CALL "TEST-TICKS-ANSWERED" USING WS-ONE
         ADD 1 TO WS-TICKS
         CALL "C$SLEEP" USING WS-SLEEP
     END-PERFORM
     CALL "TEST-TICKS-ANSWERED" USING WS-TWO
     MOVE "arrival first: once the arrival chunk and its ring are loaded the pool is its usual size again (the second worker is stopped)" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-INNER = 9 AND GW-SLOT(2) = 0 AND GW-BUSY(2) = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     MOVE 1 TO TL-EXPECTED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   a chunk that is loaded already: the read from the save answers its row
     MOVE 900 TO WS-DX
     MOVE 0 TO WS-DZ
     CALL "WORLD-FIND" USING WS-DIM3 WS-DX WS-DZ WS-ROW
     MOVE WS-ROW TO WS-KEEP
     MOVE 0 TO WS-ROW
     CALL "WORLD-CHUNK-LOAD-SAVED" USING WS-DIM3 WS-DX WS-DZ WS-ROW
     MOVE "arrival first: the read from the save of a chunk that is loaded already answers that chunk's row" TO TL-CASE
     MOVE 0 TO TL-OBSERVED-N
     IF WS-KEEP > 0 AND WS-ROW = WS-KEEP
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

 FIND-FAR.
     MOVE 0 TO WS-FOUND
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > GQ-COUNT
         IF GQ-X(WS-I) = 9000 AND GQ-Z(WS-I) = 9000
             MOVE 1 TO WS-FOUND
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
