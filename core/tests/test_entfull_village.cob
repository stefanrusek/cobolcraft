*> Measurement program (lane entfull; operator report at a village after /tp 10000.5 80 0.5 in creative mode: "FATAL entity table: 1024 entities"). Without CC_EF_MEASURE it is
*> one pass (the test list stays green). With it: a standard world (seed CC_EF_SEED, default 12345) from the generated packs, view distance 8 (the client's default), hostile mobs
*> on, an operator in creative mode teleported to 10000.5 80 0.5, then to the village `locate` names from there; the real CORE-TICK path. Every CC_EF_EVERY ticks (default 200)
*> it prints the census of the entity table by type, the number of loaded chunks and the phase:
*>   1 standing in the village for CC_EF_STAY ticks (default 2400)
*>   2 flying round the village on a square of 96 blocks, 8 blocks every 10 ticks, CC_EF_LAPS laps (default 3)
*>   3 1000 blocks away for 200 ticks, then 4 back in the village for 600 ticks
*> It stops early when 1000 rows are in use (the table holds 1024).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ENTFULL-VILLAGE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CONTENT.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-ENV                 PIC X(1024).
 01 WS-DIR                 PIC X(1024).
 01 WS-CONN                BINARY-LONG.
 01 WS-NAME                PIC X(16).
 01 WS-NAME-LENGTH         BINARY-LONG.
 01 WS-LINE                PIC X(768).
 01 WS-TEXT                PIC X(4096).
 01 WS-DISCARD             PIC X(4096).
 01 WS-ROW                 BINARY-LONG.
 01 WS-OVER                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-P1                  PIC X(80).
 01 WS-P2                  PIC X(40).
 01 WS-P3                  PIC X(40).
 01 WS-P4                  PIC X(40).
 01 WS-AX                  BINARY-LONG.
 01 WS-AZ                  BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-TX                  FLOAT-LONG.
 01 WS-TY                  FLOAT-LONG.
 01 WS-TZ                  FLOAT-LONG.
 01 WS-PHASE               BINARY-LONG VALUE 0.
 01 WS-EVERY               BINARY-LONG VALUE 200.
 01 WS-STAY                BINARY-LONG VALUE 2400.
 01 WS-LAPS                BINARY-LONG VALUE 3.
 01 WS-LAP                 BINARY-LONG.
 01 WS-SIDE                BINARY-LONG.
 01 WS-STEP                BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-PATH                PIC X(256).
 01 WS-SLEEP               PIC 9V99 VALUE 0.05.
 01 WS-USED                BINARY-LONG.
 01 WS-STOP                BINARY-LONG VALUE 0.
 01 WS-STATUS              BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-EROW                PIC X(66).
 01 WS-SHOW-A              PIC -(9)9.
 01 WS-SHOW-B              PIC -(9)9.
 01 WS-SHOW-C              PIC -(9)9.
 01 WS-SHOW-D              PIC -(9)9.
 01 WS-TYPES.
    05 WS-BY-TYPE          BINARY-LONG OCCURS 512 TIMES.
    05 WS-NEW-TYPE         BINARY-LONG OCCURS 512 TIMES.
 01 WS-LAST-ID             BINARY-LONG VALUE 0.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_EF_MEASURE"
     IF WS-ENV = SPACES
         MOVE "test entfull village: measurement only with CC_EF_MEASURE" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 1 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     MOVE WS-ENV TO WS-DIR
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE "standard" TO CS-WORLD-TYPE
     MOVE WS-DIR TO CS-GENERATED-DIR
     MOVE 8 TO CS-VIEW-DISTANCE
     MOVE 1 TO CS-HOSTILE-MOBS
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_EF_SEED"
     IF WS-ENV = SPACES
         MOVE "12345" TO CS-SEED-TEXT
     ELSE
         MOVE WS-ENV TO CS-SEED-TEXT
     END-IF
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_EF_EVERY"
     IF WS-ENV NOT = SPACES
         COMPUTE WS-EVERY = FUNCTION NUMVAL(WS-ENV)
     END-IF
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_EF_STAY"
     IF WS-ENV NOT = SPACES
         COMPUTE WS-STAY = FUNCTION NUMVAL(WS-ENV)
     END-IF
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_EF_LAPS"
     IF WS-ENV NOT = SPACES
         COMPUTE WS-LAPS = FUNCTION NUMVAL(WS-ENV)
     END-IF
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     MOVE "Opal" TO WS-NAME
     MOVE 4 TO WS-NAME-LENGTH
     CALL "TEST-JOIN-OP" USING WS-NAME WS-NAME-LENGTH WS-CONN
     CALL "TEST-DRAIN-CHAT" USING WS-CONN WS-DISCARD
     MOVE 999999999 TO CN-KA-DEADLINE(WS-CONN)
     MOVE CN-PLAYER(WS-CONN) TO WS-ROW
     MOVE PL-DIM(WS-ROW) TO WS-OVER
*>   the worker pool of a host (sp-host.cob, hosted.cob), once the player is in
     CALL "GEN-WORKERS-AUTO"
     MOVE "gamemode creative" TO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     MOVE 10000.5 TO WS-TX
     MOVE 80 TO WS-TY
     MOVE 0.5 TO WS-TZ
     CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-OVER WS-TX WS-TY WS-TZ
     CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
     MOVE 100 TO WS-N
     PERFORM RUN-TICKS
     MOVE "locate structure #minecraft:village" TO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     DISPLAY "MEASURED from 10000 0: " FUNCTION TRIM(WS-TEXT)
     PERFORM PARSE-ANSWER
     IF WS-FOUND = 0
         DISPLAY "MEASURED no village"
         STOP RUN
     END-IF
     COMPUTE WS-TX = WS-AX + 0.5
     MOVE 100 TO WS-TY
     COMPUTE WS-TZ = WS-AZ + 0.5
     MOVE 1 TO WS-PHASE
     CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-OVER WS-TX WS-TY WS-TZ
     CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
     MOVE WS-STAY TO WS-N
     PERFORM RUN-TICKS
     MOVE 2 TO WS-PHASE
     PERFORM VARYING WS-LAP FROM 1 BY 1 UNTIL WS-LAP > WS-LAPS OR WS-STOP = 1
         PERFORM VARYING WS-SIDE FROM 1 BY 1 UNTIL WS-SIDE > 4 OR WS-STOP = 1
             PERFORM VARYING WS-STEP FROM 1 BY 1 UNTIL WS-STEP > 24 OR WS-STOP = 1
                 EVALUATE WS-SIDE
                     WHEN 1 ADD 8 TO WS-TX
                     WHEN 2 ADD 8 TO WS-TZ
                     WHEN 3 SUBTRACT 8 FROM WS-TX
                     WHEN OTHER SUBTRACT 8 FROM WS-TZ
                 END-EVALUATE
                 CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-OVER WS-TX WS-TY WS-TZ
     CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
                 MOVE 10 TO WS-N
                 PERFORM RUN-TICKS
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE 3 TO WS-PHASE
     ADD 1000 TO WS-TX
     CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-OVER WS-TX WS-TY WS-TZ
     CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
     MOVE 200 TO WS-N
     PERFORM RUN-TICKS
     MOVE 4 TO WS-PHASE
     SUBTRACT 1000 FROM WS-TX
     CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-OVER WS-TX WS-TY WS-TZ
     CALL "TEST-ACCEPT-TELEPORT" USING WS-CONN
     MOVE 600 TO WS-N
     PERFORM RUN-TICKS
     PERFORM CENSUS
     STOP RUN.

*> WS-N ticks (fewer when the table reaches 1000 rows), the census every WS-EVERY ticks of the world clock.
 RUN-TICKS.
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > WS-N OR WS-STOP = 1
         CALL "TEST-TICKS" USING WS-ONE
         CALL "C$SLEEP" USING WS-SLEEP
         CALL "PB-RESET" USING PB-BUFFER
         CALL "TEST-DRAIN" USING WS-CONN PB-BUFFER WS-CLOSE
*>       the client acknowledges every batch (its rate is what the core then sends)
         MOVE "contract/fixtures/wire/play-c2s-0b-chunk-batch-received.hex" TO WS-PATH
         CALL "TEST-FEED" USING WS-CONN WS-PATH
         MOVE 0 TO WS-USED
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
             IF EN-USED(WS-I) = 1
                 ADD 1 TO WS-USED
             END-IF
         END-PERFORM
         IF WS-USED >= 1000
             MOVE 1 TO WS-STOP
             DISPLAY "MEASURED the table reached 1000 rows"
             PERFORM CENSUS
         ELSE
             IF FUNCTION MOD(CW-TICKS, WS-EVERY) = 0
                 PERFORM CENSUS
             END-IF
         END-IF
     END-PERFORM.

 CENSUS.
     INITIALIZE WS-TYPES
     MOVE 0 TO WS-USED
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1
             ADD 1 TO WS-USED
             ADD 1 TO WS-BY-TYPE(EN-TYPE(WS-I) + 1)
             IF EN-ID(WS-I) > WS-LAST-ID
                 ADD 1 TO WS-NEW-TYPE(EN-TYPE(WS-I) + 1)
             END-IF
         END-IF
     END-PERFORM
     MOVE CW-NEXT-ENTITY-ID TO WS-LAST-ID
     MOVE WS-PHASE TO WS-SHOW-A
     MOVE CW-TICKS TO WS-SHOW-B
     MOVE WS-USED TO WS-SHOW-C
     MOVE CK-COUNT TO WS-SHOW-D
     DISPLAY "CENSUS phase " FUNCTION TRIM(WS-SHOW-A) " tick " FUNCTION TRIM(WS-SHOW-B) " rows " FUNCTION TRIM(WS-SHOW-C) " chunks " FUNCTION TRIM(WS-SHOW-D)
         " at " PL-X(WS-ROW) " " PL-Z(WS-ROW)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 512
         IF WS-BY-TYPE(WS-I) > 0
             COMPUTE WS-K = WS-I - 1
             CALL "ENTITY-ROW-AT" USING WS-K WS-EROW WS-STATUS WS-COUNT
             MOVE WS-BY-TYPE(WS-I) TO WS-SHOW-A
             MOVE WS-NEW-TYPE(WS-I) TO WS-SHOW-B
             DISPLAY "CENSUS   " WS-EROW(4:22) " " FUNCTION TRIM(WS-SHOW-A) " new " FUNCTION TRIM(WS-SHOW-B)
         END-IF
     END-PERFORM.

*> The answer [x, ~, z] of a locate reply in WS-TEXT: WS-FOUND 1 and WS-AX, WS-AZ; 0 when the reply is no success.
 PARSE-ANSWER.
     MOVE 0 TO WS-FOUND
     IF WS-TEXT(1:34) = "commands.locate.structure.success("
         MOVE SPACES TO WS-P1 WS-P2 WS-P3 WS-P4
         UNSTRING WS-TEXT DELIMITED BY "[" OR ", ~, " OR "]," OR ")" INTO WS-P1 WS-P2 WS-P3 WS-P4
         COMPUTE WS-AX = FUNCTION NUMVAL(WS-P2)
         COMPUTE WS-AZ = FUNCTION NUMVAL(WS-P3)
         MOVE 1 TO WS-FOUND
     END-IF.
 END PROGRAM TEST-ENTFULL-VILLAGE.

 COPY CORETEST.
 COPY CMDTEST.
