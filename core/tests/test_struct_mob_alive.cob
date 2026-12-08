*> Real-data test (skipped as a pass without the generated packs; CC-0209, relates to CC-0207, operator report at an end city: "no shulkers"). A standard world with the End, seed 424242,
*> the real generation path and the real ticks; the player is in creative mode (no mob targets them).
*> C. The swamp hut the real `locate structure minecraft:swamp_hut` names: the player is put there, the hut's chunk is generated, and the witch the hut asks for (36-4 section 5.4:
*>    persistent) is there, is still there 60 ticks after it was first seen (a mob with health 0 is removed after 20) and has its maximum health 26 (20 section 11; 45-2 section 2.1: a
*>    compound without a Health key gives the maximum health).
*> R, M. The same for the persistent drowned of the ocean ruin `locate structure minecraft:ocean_ruin_cold` names (44-2 section 10.9) and for an elder guardian of the monument
*>    `locate structure minecraft:monument` names (44-2 section 10.8); the health expected is the health a mob of the type is summoned with.
*> A. The end city the real `locate structure minecraft:end_city` names from (0, 80, 0) of the End: the player is put at its first chunk, the city's chunks are generated, and a shulker
*>    of a `Sentry` marker (36-8 section 9.4) is there, is still there 60 ticks after it was first seen and has 30 (21 section 6.2).
*> With CC_STRUCT_MOB_MEASURE=1 in the environment the distance despawn of 18 section 6.11 as 36-8 section 9.4 states it for these shulkers is then measured, not changed (MEASURED
*> lines, shown when the program is run by hand from the repository root; one assertion, the part that holds under
*> every reading of the rule: a shulker within 32 blocks of the player is not removed for distance): the shulker when the player stands at it, when the player stands 60 blocks
*> from it, the city's shulkers when the player goes 1000 blocks away and comes back, and the shulkers of a second city that the player walks to chunk by chunk at view
*> distance 8 (the client's default, client/src/sp-host.cob).
*> A chunk's structure mobs are made once (36-8 section 9.4: the marker makes the shulker when the piece is placed): the player leaves the city by 104 blocks (its chunks are
*> released, the shulkers stay within 128 blocks) and comes back, and no further shulker is made.
*> Every wait is on a condition (a mob seen, the feed of the view complete, a tick count from an observed tick), never on a number of ticks from the start.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-STRUCT-MOB-ALIVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CONTENT.
 COPY DIMENSIONS.
 COPY CHUNKFEED.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-ENV                 PIC X(1024).
 01 WS-DIR                 PIC X(1024).
 01 WS-FILE                PIC X(1100).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-CONN                BINARY-LONG.
 01 WS-NAME                PIC X(16).
 01 WS-NAME-LENGTH         BINARY-LONG.
 01 WS-LINE                PIC X(768).
 01 WS-TEXT                PIC X(4096).
 01 WS-DISCARD             PIC X(4096).
 01 WS-ROW                 BINARY-LONG.
 01 WS-OVER                BINARY-LONG.
 01 WS-END                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-P1                  PIC X(80).
 01 WS-P2                  PIC X(40).
 01 WS-P3                  PIC X(40).
 01 WS-P4                  PIC X(40).
 01 WS-AX                  BINARY-LONG.
 01 WS-AZ                  BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-WITCH-TYPE          BINARY-LONG.
 01 WS-SHULKER-TYPE        BINARY-LONG.
 01 WS-WITCH               BINARY-LONG.
 01 WS-WITCH-ID            BINARY-LONG.
 01 WS-WITCH-FIRST         BINARY-DOUBLE.
 01 WS-TICKS               BINARY-LONG.
 01 WS-CAP                 BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-SLEEP               PIC 9V99 VALUE 0.05.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-VIEW                BINARY-LONG.
 01 WS-SUM                 BINARY-LONG.
 01 WS-CELLS               BINARY-LONG.
 01 WS-TX                  FLOAT-LONG.
 01 WS-TY                  FLOAT-LONG.
 01 WS-TZ                  FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-BEST                BINARY-LONG.
 01 WS-S1                  BINARY-LONG.
 01 WS-S1-X                FLOAT-LONG.
 01 WS-S1-Y                FLOAT-LONG.
 01 WS-S1-Z                FLOAT-LONG.
 01 WS-PHASE               BINARY-LONG VALUE 0.
 01 WS-MEASURE             BINARY-LONG VALUE 0.
 01 WS-UNTIL               BINARY-DOUBLE.
 01 WS-START               BINARY-DOUBLE.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-CHUNK               BINARY-LONG.
 01 WS-MADE                BINARY-LONG.
 01 WS-ALIVE               BINARY-LONG.
 01 WS-STEP                BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-M-STRUCT            PIC X(60).
 01 WS-M-KEY               PIC X(40).
 01 WS-M-TYPE              BINARY-LONG.
 01 WS-M-PERSIST           BINARY-LONG.
 01 WS-MOB                 BINARY-LONG.
 01 WS-MOB-ID              BINARY-LONG.
 01 WS-MOB-FIRST           BINARY-DOUBLE.
 01 WS-REF                 BINARY-LONG.
 01 WS-REF-HEALTH          BINARY-LONG.
 01 WS-SHOW-A              PIC -(9)9.
 01 WS-SHOW-B              PIC -(9)9.
 01 WS-SHOW-C              PIC -(9)9.
 01 WS-SHOW-D              PIC -(9)9.
 01 WS-SHOW-E              PIC -(9)9.
 01 WS-SHOW-F              PIC -(9)9.
*> every shulker seen in the End: its UUID (a shulker that comes back with its chunk has a new entity id, 18 6.11.3), where it was first seen, the tick and the phase of that, the player's distance then; the tick and the phase it was last missing at
*> (0 while it is there), the player's distance then and whether its chunk was loaded then
 01 WS-SHULKERS.
    05 SH-COUNT            BINARY-LONG VALUE 0.
    05 SH-E                OCCURS 512 TIMES.
       10 SH-UUID          PIC X(16).
       10 SH-X             FLOAT-LONG.
       10 SH-Y             FLOAT-LONG.
       10 SH-Z             FLOAT-LONG.
       10 SH-FIRST         BINARY-DOUBLE.
       10 SH-FIRST-PHASE   BINARY-LONG.
       10 SH-FIRST-D       BINARY-LONG.
       10 SH-GONE          BINARY-DOUBLE.
       10 SH-GONE-PHASE    BINARY-LONG.
       10 SH-GONE-D        BINARY-LONG.
       10 SH-GONE-LOADED   BINARY-LONG.
       10 SH-SEEN          BINARY-LONG.
       10 SH-HEALTH        BINARY-LONG.
       10 SH-ENTITY        BINARY-LONG.
 COPY WORLDTPL.
 PROCEDURE DIVISION.
*>   A test of a new world's generation: it always generates its world, never a template (WORLDTPL.cpy).
     MOVE 1 TO WT-FRESH
     MOVE "N" TO TL-MODE
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-DIR
     ELSE
         MOVE WS-ENV TO WS-DIR
     END-IF
     MOVE SPACES TO WS-FILE
     STRING FUNCTION TRIM(WS-DIR TRAILING) "/vanilla-data/pack.mcmeta" X"00" DELIMITED BY SIZE INTO WS-FILE
     CALL "CBL_CHECK_FILE_EXIST" USING WS-FILE WS-FILE-INFO
     IF RETURN-CODE NOT = 0
         MOVE "test struct mob alive: no generated packs here, skipped" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 1 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE "standard" TO CS-WORLD-TYPE
     MOVE WS-DIR TO CS-GENERATED-DIR
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE "424242" TO CS-SEED-TEXT
     MOVE 1 TO CS-EXTRA-DIMENSIONS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     MOVE "Opal" TO WS-NAME
     MOVE 4 TO WS-NAME-LENGTH
     CALL "TEST-JOIN-OP" USING WS-NAME WS-NAME-LENGTH WS-CONN
     CALL "TEST-DRAIN-CHAT" USING WS-CONN WS-DISCARD
     MOVE 999999999 TO CN-KA-DEADLINE(WS-CONN)
     MOVE CN-PLAYER(WS-CONN) TO WS-ROW
     MOVE PL-DIM(WS-ROW) TO WS-OVER
     MOVE 0 TO WS-END
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > DIM-TABLE-ROWS
         IF DM-GENERATOR(WS-I) = DIM-GEN-END
             MOVE WS-I TO WS-END
         END-IF
     END-PERFORM
     MOVE "minecraft:witch" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-WITCH-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE "minecraft:shulker" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-SHULKER-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE PL-MODE(WS-ROW) TO WS-SHOW-A
     DISPLAY "MEASURED player game mode " FUNCTION TRIM(WS-SHOW-A)

*>   C. the witch of a swamp hut
     MOVE "locate structure minecraft:swamp_hut" TO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     DISPLAY "MEASURED the overworld: " FUNCTION TRIM(WS-TEXT)
     PERFORM PARSE-ANSWER
     MOVE "test struct mob alive: locate structure minecraft:swamp_hut names a place" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-WITCH WS-WITCH-ID
     IF WS-FOUND = 1
         COMPUTE WS-TX = WS-AX + 8.5
         MOVE 100 TO WS-TY
         COMPUTE WS-TZ = WS-AZ + 8.5
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-OVER WS-TX WS-TY WS-TZ
         MOVE 0 TO WS-TICKS
         PERFORM UNTIL WS-WITCH > 0 OR WS-TICKS > 12000
             PERFORM TICK-ONCE
             CALL "C$SLEEP" USING WS-SLEEP
             ADD 1 TO WS-TICKS
             PERFORM FIND-WITCH
         END-PERFORM
     END-IF
     MOVE "test struct mob alive: the persistent witch of the swamp hut is there once its chunk is generated" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-WITCH > 0
         MOVE 1 TO TL-OBSERVED-N
         MOVE EN-ID(WS-WITCH) TO WS-WITCH-ID
         MOVE CW-TICKS TO WS-WITCH-FIRST
         MOVE EN-X(WS-WITCH) TO WS-SHOW-A
         MOVE EN-Y(WS-WITCH) TO WS-SHOW-B
         MOVE EN-Z(WS-WITCH) TO WS-SHOW-C
         MOVE EN-HEALTH(WS-WITCH) TO WS-SHOW-D
         MOVE WS-TICKS TO WS-SHOW-E
         DISPLAY "MEASURED the hut's witch first seen at " FUNCTION TRIM(WS-SHOW-A) " " FUNCTION TRIM(WS-SHOW-B) " " FUNCTION TRIM(WS-SHOW-C)
             " with health " FUNCTION TRIM(WS-SHOW-D) " after " FUNCTION TRIM(WS-SHOW-E) " waiting ticks"
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-WITCH > 0
         COMPUTE WS-UNTIL = WS-WITCH-FIRST + 60
         PERFORM UNTIL CW-TICKS >= WS-UNTIL
             PERFORM TICK-ONCE
         END-PERFORM
         PERFORM FIND-WITCH
     END-IF
     MOVE "test struct mob alive: 60 ticks after it was first seen the hut's witch is still there (the same entity)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-WITCH > 0 AND WS-WITCH-ID > 0
         IF EN-ID(WS-WITCH) = WS-WITCH-ID
             MOVE 1 TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test struct mob alive: the hut's witch has its maximum health 26 (20 section 11)" TO TL-CASE
     MOVE 26 TO TL-EXPECTED-N
     MOVE -1 TO TL-OBSERVED-N
     IF WS-WITCH > 0
         MOVE EN-HEALTH(WS-WITCH) TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   R. the drowned of an ocean ruin (36-6; 44-2 section 10.9: persistent) and M. an elder guardian of an ocean monument (44-2 section 10.8: no persistence call; no
*>   elder guardian spawns naturally): each is there once its chunk is generated, is the same entity 60 ticks later and has the health a mob of its type is summoned with.
     MOVE "minecraft:ocean_ruin_cold" TO WS-M-STRUCT
     MOVE "drowned" TO WS-M-KEY
     MOVE 1 TO WS-M-PERSIST
     PERFORM STRUCT-MOB-CASE
     MOVE "minecraft:monument" TO WS-M-STRUCT
     MOVE "elder_guardian" TO WS-M-KEY
     MOVE 0 TO WS-M-PERSIST
     PERFORM STRUCT-MOB-CASE

*>   A. a shulker of an end city: the player enters the End at view distance 5 (the feed takes the view distance when a dimension is entered) and stands at the city's first chunk
     MOVE 5 TO WS-VIEW
     PERFORM SET-VIEW
     MOVE "execute in minecraft:the_end run tp @s 0 80 0" TO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     MOVE "locate structure minecraft:end_city" TO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     DISPLAY "MEASURED the End from 0 80 0: " FUNCTION TRIM(WS-TEXT)
     PERFORM PARSE-ANSWER
     MOVE "test struct mob alive: locate structure minecraft:end_city names a place" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-S1
     IF WS-FOUND = 1
         MOVE 1 TO WS-PHASE
         COMPUTE WS-TX = WS-AX + 8.5
         MOVE 100 TO WS-TY
         COMPUTE WS-TZ = WS-AZ + 8.5
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-TX WS-TY WS-TZ
         PERFORM WAIT-FEED
         MOVE WS-TICKS TO WS-SHOW-A
         MOVE SH-COUNT TO WS-SHOW-B
         MOVE CF-D(WS-ROW) TO WS-SHOW-C
         DISPLAY "MEASURED city A: the view of distance " FUNCTION TRIM(WS-SHOW-C) " was complete after " FUNCTION TRIM(WS-SHOW-A) " ticks; shulkers seen so far: "
             FUNCTION TRIM(WS-SHOW-B)
*>       the shulker nearest to the player of those that were made
         MOVE 999999 TO WS-BEST
         PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
             IF SH-FIRST-D(WS-S) < WS-BEST
                 MOVE SH-FIRST-D(WS-S) TO WS-BEST
                 MOVE WS-S TO WS-S1
             END-IF
         END-PERFORM
     END-IF
     MOVE "test struct mob alive: the end city has a shulker once its chunks are generated (36-8 9.4)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-S1 > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-S1 > 0
         MOVE SH-X(WS-S1) TO WS-S1-X
         MOVE SH-Y(WS-S1) TO WS-S1-Y
         MOVE SH-Z(WS-S1) TO WS-S1-Z
         MOVE WS-S1-X TO WS-SHOW-A
         MOVE WS-S1-Y TO WS-SHOW-B
         MOVE WS-S1-Z TO WS-SHOW-C
         MOVE SH-FIRST-D(WS-S1) TO WS-SHOW-D
         DISPLAY "MEASURED city A: the nearest shulker was made at " FUNCTION TRIM(WS-SHOW-A) " " FUNCTION TRIM(WS-SHOW-B) " " FUNCTION TRIM(WS-SHOW-C) ", "
             FUNCTION TRIM(WS-SHOW-D) " blocks from the player"
         COMPUTE WS-UNTIL = SH-FIRST(WS-S1) + 60
         PERFORM UNTIL CW-TICKS >= WS-UNTIL
             PERFORM TICK-ONCE
             PERFORM SCAN-SHULKERS
         END-PERFORM
     END-IF
     MOVE "test struct mob alive: 60 ticks after it was first seen the city's shulker is still there (the same entity)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-S1 > 0
         IF SH-GONE(WS-S1) = 0
             MOVE 1 TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test struct mob alive: the city's shulker has its maximum health 30 (21 section 6.2)" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     MOVE -1 TO TL-OBSERVED-N
     IF WS-S1 > 0
         IF SH-GONE(WS-S1) = 0
             MOVE SH-HEALTH(WS-S1) TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM COUNT-PHASE
     MOVE WS-MADE TO WS-SHOW-A
     MOVE WS-ALIVE TO WS-SHOW-B
     DISPLAY "MEASURED city A, arrival at the city: shulkers made " FUNCTION TRIM(WS-SHOW-A) ", there 60 ticks after the nearest was first seen "
         FUNCTION TRIM(WS-SHOW-B)
     PERFORM SHOW-PHASE

*>   The distance despawn, measured. Nothing below runs without a living shulker.
     IF WS-S1 > 0
         IF SH-GONE(WS-S1) > 0
             MOVE 0 TO WS-S1
         END-IF
     END-IF
     IF WS-S1 = 0
         DISPLAY "MEASURED the distance despawn was not measured: no living shulker"
     ELSE
         MOVE 1 TO WS-MEASURE
     END-IF

*>   a short leave and return: the player goes 104 blocks away (the city's chunks are released, the shulkers are within 128 blocks) for 20 ticks, then comes back
     IF WS-S1 > 0
         MOVE 6 TO WS-PHASE
         PERFORM COUNT-THERE
         MOVE WS-ALIVE TO WS-SHOW-A
         COMPUTE WS-TX = WS-AX + 8.5 + 104
         MOVE 100 TO WS-TY
         COMPUTE WS-TZ = WS-AZ + 8.5
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-TX WS-TY WS-TZ
         MOVE 20 TO WS-CAP
         PERFORM RUN-TICKS
         COMPUTE WS-CX = FUNCTION INTEGER(WS-S1-X / 16)
         COMPUTE WS-CZ = FUNCTION INTEGER(WS-S1-Z / 16)
         CALL "WORLD-FIND" USING WS-END WS-CX WS-CZ WS-CHUNK
         MOVE "test struct mob alive: with the player 104 blocks away the chunk of the city's shulker is released" TO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-CHUNK TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         PERFORM COUNT-THERE
         MOVE WS-ALIVE TO WS-SHOW-B
         MOVE 7 TO WS-PHASE
         COMPUTE WS-TX = WS-AX + 8.5
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-TX WS-TY WS-TZ
         PERFORM WAIT-FEED
         MOVE 20 TO WS-CAP
         PERFORM RUN-TICKS
         PERFORM COUNT-THERE
         MOVE WS-ALIVE TO WS-SHOW-C
         PERFORM COUNT-PHASE
         MOVE WS-MADE TO WS-SHOW-D
         DISPLAY "MEASURED short leave: shulkers in the entity table before " FUNCTION TRIM(WS-SHOW-A) ", with the player 104 blocks away for 20 ticks "
             FUNCTION TRIM(WS-SHOW-B) ", 20 ticks after the return and the complete view " FUNCTION TRIM(WS-SHOW-C) ", made after the return " FUNCTION TRIM(WS-SHOW-D)
         MOVE "test struct mob alive: leaving the city by 104 blocks and coming back makes no further shulker (a chunk's structure mobs are made once)" TO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-MADE TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-IF

*>   The measurements below run only when the environment has CC_STRUCT_MOB_MEASURE=1 (they take several thousand ticks at view distances 5 and 8).
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_STRUCT_MOB_MEASURE"
     IF WS-ENV NOT = "1"
         STOP RUN
     END-IF

*>   the player at the shulker (2 blocks above where it is now) for 1500 ticks: the shulker, and the other shulkers of the view
     IF WS-S1 > 0
         IF SH-GONE(WS-S1) > 0
             MOVE 0 TO WS-S1
         END-IF
     END-IF
     IF WS-S1 > 0
         MOVE 4 TO WS-PHASE
         MOVE EN-X(SH-ENTITY(WS-S1)) TO WS-S1-X
         MOVE EN-Y(SH-ENTITY(WS-S1)) TO WS-S1-Y
         MOVE EN-Z(SH-ENTITY(WS-S1)) TO WS-S1-Z
         MOVE WS-S1-X TO WS-TX
         COMPUTE WS-TY = WS-S1-Y + 2
         MOVE WS-S1-Z TO WS-TZ
         MOVE WS-S1-X TO WS-SHOW-A
         MOVE WS-S1-Y TO WS-SHOW-B
         MOVE WS-S1-Z TO WS-SHOW-C
         DISPLAY "MEASURED at it: the shulker is now at " FUNCTION TRIM(WS-SHOW-A) " " FUNCTION TRIM(WS-SHOW-B) " " FUNCTION TRIM(WS-SHOW-C)
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-TX WS-TY WS-TZ
         PERFORM WAIT-FEED
         PERFORM COUNT-THERE
         MOVE WS-ALIVE TO WS-SHOW-C
         MOVE 1500 TO WS-CAP
         PERFORM RUN-TICKS
         MOVE "test struct mob alive: a shulker with the player 2 blocks from it for 1500 ticks is not removed for distance (18 6.11: within 32 blocks)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         IF SH-GONE(WS-S1) = 0
             MOVE 1 TO TL-OBSERVED-N
         END-IF
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE SH-HEALTH(WS-S1) TO WS-SHOW-A
         MOVE TL-OBSERVED-N TO WS-SHOW-B
         PERFORM COUNT-THERE
         MOVE WS-ALIVE TO WS-SHOW-D
         DISPLAY "MEASURED at it: after 1500 ticks with the player 2 blocks from it the shulker is there " FUNCTION TRIM(WS-SHOW-B) " (1 yes), health " FUNCTION TRIM(WS-SHOW-A)
             "; shulkers in the entity table before " FUNCTION TRIM(WS-SHOW-C) ", after " FUNCTION TRIM(WS-SHOW-D)
         PERFORM SHOW-GONE
         IF SH-GONE(WS-S1) > 0
             MOVE 0 TO WS-S1
         END-IF
     END-IF

*>   the player 60 blocks from the shulker (inside the view, beyond 32 blocks): ticks until the shulker is removed, 6000 at most
     IF WS-S1 > 0
         MOVE 5 TO WS-PHASE
         COMPUTE WS-TX = WS-S1-X + 60
         MOVE WS-S1-Y TO WS-TY
         MOVE WS-S1-Z TO WS-TZ
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-TX WS-TY WS-TZ
         MOVE CW-TICKS TO WS-START
         MOVE 0 TO WS-TICKS
         PERFORM UNTIL SH-GONE(WS-S1) > 0 OR WS-TICKS >= 6000
             PERFORM TICK-ONCE
             PERFORM SCAN-SHULKERS
             ADD 1 TO WS-TICKS
         END-PERFORM
         MOVE 0 TO WS-SHOW-A
         IF SH-GONE(WS-S1) > 0
             MOVE 1 TO WS-SHOW-A
         END-IF
         COMPUTE WS-SHOW-B = CW-TICKS - WS-START
         MOVE SH-GONE-LOADED(WS-S1) TO WS-SHOW-C
         MOVE SH-GONE-D(WS-S1) TO WS-SHOW-D
         DISPLAY "MEASURED away: with the player 60 blocks from it the shulker was removed " FUNCTION TRIM(WS-SHOW-A) " (1 yes) after " FUNCTION TRIM(WS-SHOW-B)
             " ticks (6000 at most), its chunk loaded then " FUNCTION TRIM(WS-SHOW-C) " (1 yes), the player " FUNCTION TRIM(WS-SHOW-D) " blocks from where it was made"
         PERFORM SHOW-GONE
     END-IF

*>   a far leave and return: the player goes 1000 blocks away, waits 20 ticks, then comes back to the city's first chunk
     IF WS-MEASURE = 1
         MOVE 2 TO WS-PHASE
         PERFORM COUNT-THERE
         MOVE WS-ALIVE TO WS-SHOW-A
         COMPUTE WS-TX = WS-AX + 8.5 + 1000
         MOVE 100 TO WS-TY
         COMPUTE WS-TZ = WS-AZ + 8.5
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-TX WS-TY WS-TZ
         PERFORM WAIT-FEED
         MOVE 20 TO WS-CAP
         PERFORM RUN-TICKS
         PERFORM COUNT-THERE
         MOVE WS-ALIVE TO WS-SHOW-B
         PERFORM SHOW-GONE
         MOVE 3 TO WS-PHASE
         COMPUTE WS-TX = WS-AX + 8.5
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-TX WS-TY WS-TZ
         PERFORM WAIT-FEED
         MOVE 20 TO WS-CAP
         PERFORM RUN-TICKS
         PERFORM COUNT-THERE
         MOVE WS-ALIVE TO WS-SHOW-C
         DISPLAY "MEASURED far leave: shulkers in the entity table before " FUNCTION TRIM(WS-SHOW-A) ", with the player 1000 blocks away " FUNCTION TRIM(WS-SHOW-B)
             ", 20 ticks after the return " FUNCTION TRIM(WS-SHOW-C)
     END-IF

*>   a second city, walked to at view distance 8 (the client's default): the player leaves the End, enters it again at view distance 8 nine chunks west of the city's first
*>   chunk and goes east a chunk at a time, waiting for the view each time
     IF WS-MEASURE = 1
         MOVE 9 TO WS-PHASE
         MOVE "execute in minecraft:the_end positioned 1000 100 0 run locate structure minecraft:end_city" TO WS-LINE
         CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
         DISPLAY "MEASURED the End from 1000 100 0: " FUNCTION TRIM(WS-TEXT)
         PERFORM PARSE-ANSWER
         IF WS-FOUND = 1
             MOVE WS-AX TO WS-BX
             MOVE WS-AZ TO WS-BZ
             MOVE 2 TO WS-VIEW
             PERFORM SET-VIEW
             MOVE 8.5 TO WS-TX
             MOVE 100 TO WS-TY
             MOVE 8.5 TO WS-TZ
             CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-OVER WS-TX WS-TY WS-TZ
             PERFORM TICK-ONCE
             MOVE 8 TO WS-VIEW
             PERFORM SET-VIEW
             PERFORM VARYING WS-STEP FROM 9 BY -1 UNTIL WS-STEP < 0
                 COMPUTE WS-PHASE = 20 - WS-STEP
                 COMPUTE WS-TX = WS-BX + 8.5 - 16 * WS-STEP
                 MOVE 100 TO WS-TY
                 COMPUTE WS-TZ = WS-BZ + 8.5
                 CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-END WS-TX WS-TY WS-TZ
                 PERFORM WAIT-FEED
                 MOVE 5 TO WS-CAP
                 PERFORM RUN-TICKS
                 MOVE WS-STEP TO WS-SHOW-A
                 PERFORM COUNT-PHASE
                 MOVE WS-MADE TO WS-SHOW-B
                 MOVE WS-ALIVE TO WS-SHOW-C
                 MOVE CF-D(WS-ROW) TO WS-SHOW-D
                 MOVE WS-TICKS TO WS-SHOW-E
                 DISPLAY "MEASURED city B, the player " FUNCTION TRIM(WS-SHOW-A) " chunks west of the city's first chunk (view distance " FUNCTION TRIM(WS-SHOW-D)
                     ", complete after " FUNCTION TRIM(WS-SHOW-E) " ticks): shulkers first seen in this step " FUNCTION TRIM(WS-SHOW-B) ", of them there 5 ticks later "
                     FUNCTION TRIM(WS-SHOW-C)
                 PERFORM SHOW-PHASE
             END-PERFORM
             MOVE 0 TO WS-MADE WS-ALIVE
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
                 IF SH-FIRST-PHASE(WS-S) >= 11
                     ADD 1 TO WS-MADE
                     IF SH-GONE(WS-S) = 0
                         ADD 1 TO WS-ALIVE
                     END-IF
                 END-IF
             END-PERFORM
             MOVE WS-MADE TO WS-SHOW-A
             MOVE WS-ALIVE TO WS-SHOW-B
             DISPLAY "MEASURED city B, walked to at view distance 8: shulkers made " FUNCTION TRIM(WS-SHOW-A) ", there when the player stands at the city's first chunk "
                 FUNCTION TRIM(WS-SHOW-B)
         END-IF
     END-IF
     STOP RUN.

*> The mob WS-M-KEY of the nearest structure WS-M-STRUCT of the overworld (WS-M-PERSIST 1: only a persistent one counts, a natural one is not): four cases.
 STRUCT-MOB-CASE.
     MOVE SPACES TO WS-KEY
     STRING "minecraft:" FUNCTION TRIM(WS-M-KEY) DELIMITED BY SIZE INTO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-M-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE SPACES TO WS-LINE
     STRING "locate structure " FUNCTION TRIM(WS-M-STRUCT) DELIMITED BY SIZE INTO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     DISPLAY "MEASURED the overworld: " FUNCTION TRIM(WS-TEXT)
     PERFORM PARSE-ANSWER
     MOVE SPACES TO TL-CASE
     STRING "test struct mob alive: locate structure " FUNCTION TRIM(WS-M-STRUCT) " names a place" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-MOB WS-MOB-ID
     IF WS-FOUND = 1
         COMPUTE WS-TX = WS-AX + 8.5
         MOVE 100 TO WS-TY
         COMPUTE WS-TZ = WS-AZ + 8.5
         CALL "CMD-MOVE-PLAYER" USING WS-ROW WS-OVER WS-TX WS-TY WS-TZ
         MOVE 0 TO WS-TICKS
         PERFORM UNTIL WS-MOB > 0 OR WS-TICKS > 12000
             PERFORM TICK-ONCE
             CALL "C$SLEEP" USING WS-SLEEP
             ADD 1 TO WS-TICKS
             PERFORM FIND-MOB
         END-PERFORM
     END-IF
     MOVE SPACES TO TL-CASE
     STRING "test struct mob alive: the " FUNCTION TRIM(WS-M-KEY) " of " FUNCTION TRIM(WS-M-STRUCT) " is there once its chunk is generated" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-MOB > 0
         MOVE 1 TO TL-OBSERVED-N
         MOVE EN-ID(WS-MOB) TO WS-MOB-ID
         MOVE CW-TICKS TO WS-MOB-FIRST
         MOVE EN-X(WS-MOB) TO WS-SHOW-A
         MOVE EN-Y(WS-MOB) TO WS-SHOW-B
         MOVE EN-Z(WS-MOB) TO WS-SHOW-C
         MOVE EN-HEALTH(WS-MOB) TO WS-SHOW-D
         MOVE WS-TICKS TO WS-SHOW-E
         DISPLAY "MEASURED the " FUNCTION TRIM(WS-M-KEY) " first seen at " FUNCTION TRIM(WS-SHOW-A) " " FUNCTION TRIM(WS-SHOW-B) " " FUNCTION TRIM(WS-SHOW-C)
             " with health " FUNCTION TRIM(WS-SHOW-D) " after " FUNCTION TRIM(WS-SHOW-E) " waiting ticks"
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-MOB > 0
         COMPUTE WS-UNTIL = WS-MOB-FIRST + 60
         PERFORM UNTIL CW-TICKS >= WS-UNTIL
             PERFORM TICK-ONCE
         END-PERFORM
         PERFORM FIND-MOB
     END-IF
     MOVE SPACES TO TL-CASE
     STRING "test struct mob alive: 60 ticks after it was first seen the " FUNCTION TRIM(WS-M-KEY) " of " FUNCTION TRIM(WS-M-STRUCT) " is still there (the same entity)"
         DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-MOB > 0 AND WS-MOB-ID > 0
         IF EN-ID(WS-MOB) = WS-MOB-ID
             MOVE 1 TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   the health a mob of the type has when it is summoned without NBT: its maximum health
     MOVE CW-NEXT-ENTITY-ID TO WS-REF
     MOVE SPACES TO WS-LINE
     STRING "summon minecraft:" FUNCTION TRIM(WS-M-KEY) " ~ ~40 ~" DELIMITED BY SIZE INTO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     MOVE -2 TO WS-REF-HEALTH
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-ID(WS-I) = WS-REF AND EN-TYPE(WS-I) = WS-M-TYPE
             MOVE EN-HEALTH(WS-I) TO WS-REF-HEALTH
             CALL "ENTITY-REMOVE" USING WS-I
         END-IF
     END-PERFORM
     MOVE WS-REF-HEALTH TO WS-SHOW-A
     DISPLAY "MEASURED a summoned " FUNCTION TRIM(WS-M-KEY) " has health " FUNCTION TRIM(WS-SHOW-A)
     MOVE SPACES TO TL-CASE
     STRING "test struct mob alive: the " FUNCTION TRIM(WS-M-KEY) " of " FUNCTION TRIM(WS-M-STRUCT) " has the health a summoned one has (its maximum health, 45-2 2.1)"
         DELIMITED BY SIZE INTO TL-CASE
     MOVE WS-REF-HEALTH TO TL-EXPECTED-N
     MOVE -1 TO TL-OBSERVED-N
     IF WS-MOB > 0
         MOVE EN-HEALTH(WS-MOB) TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> WS-MOB: the row of a mob of type WS-M-TYPE of the overworld with the id WS-MOB-ID when that is set (persistent when WS-M-PERSIST is 1), 0 when there is none.
 FIND-MOB.
     MOVE 0 TO WS-MOB
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0 AND EN-TYPE(WS-I) = WS-M-TYPE AND EN-DIM(WS-I) = WS-OVER
             AND (WS-M-PERSIST = 0 OR EN-PERSISTENT(WS-I) = 1) AND (WS-MOB-ID = 0 OR EN-ID(WS-I) = WS-MOB-ID)
             MOVE WS-I TO WS-MOB
         END-IF
     END-PERFORM.

*> One tick; what the connection was sent is dropped.
 TICK-ONCE.
     CALL "TEST-TICKS" USING WS-ONE
     CALL "PB-RESET" USING PB-BUFFER
     CALL "TEST-DRAIN" USING WS-CONN PB-BUFFER WS-CLOSE.

*> WS-CAP ticks, the shulkers looked at after each.
 RUN-TICKS.
     COMPUTE WS-UNTIL = CW-TICKS + WS-CAP
     PERFORM UNTIL CW-TICKS >= WS-UNTIL
         PERFORM TICK-ONCE
         PERFORM SCAN-SHULKERS
     END-PERFORM.

*> Ticks until the feed has sent every chunk of the player's view in the End (20000 ticks at most), the shulkers looked at after each. WS-TICKS is how many ran.
 WAIT-FEED.
     MOVE 0 TO WS-TICKS WS-SUM
     MOVE 1 TO WS-CELLS
     PERFORM UNTIL WS-SUM >= WS-CELLS OR WS-TICKS > 20000
         PERFORM TICK-ONCE
         PERFORM SCAN-SHULKERS
         ADD 1 TO WS-TICKS
         COMPUTE WS-CELLS = (2 * CF-D(WS-ROW) + 1) * (2 * CF-D(WS-ROW) + 1)
         MOVE 0 TO WS-SUM
         IF CF-ACTIVE(WS-ROW) = 1 AND CF-DIM(WS-ROW) = WS-END
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-CELLS
                 ADD CF-SENT(WS-ROW, WS-I) TO WS-SUM
             END-PERFORM
         END-IF
     END-PERFORM.

*> The view distance of the world becomes WS-VIEW (the feed of a player takes it when the player enters a dimension).
 SET-VIEW.
     MOVE CW-SETTINGS TO CORE-SETTINGS
     MOVE WS-VIEW TO CS-VIEW-DISTANCE
     MOVE CORE-SETTINGS TO CW-SETTINGS.

*> WS-WITCH: the row of a persistent witch of the overworld, 0 when there is none.
 FIND-WITCH.
     MOVE 0 TO WS-WITCH
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0 AND EN-TYPE(WS-I) = WS-WITCH-TYPE AND EN-DIM(WS-I) = WS-OVER AND EN-PERSISTENT(WS-I) = 1
             MOVE WS-I TO WS-WITCH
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

*> WS-D: the whole blocks between the player and (WS-DX, WS-DY, WS-DZ).
 MEASURE-DISTANCE.
     COMPUTE WS-D = FUNCTION SQRT((PL-X(WS-ROW) - WS-DX) ** 2 + (PL-Y(WS-ROW) - WS-DY) ** 2 + (PL-Z(WS-ROW) - WS-DZ) ** 2).

*> Every shulker of the End in the entity table is noted (a new one with the tick, the phase and the player's distance); one that was there and is not any more gets the tick, the
*> phase, the player's distance and whether its chunk is loaded.
 SCAN-SHULKERS.
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
         MOVE 0 TO SH-SEEN(WS-S)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0 AND EN-TYPE(WS-I) = WS-SHULKER-TYPE AND EN-DIM(WS-I) = WS-END
             MOVE 0 TO WS-AT
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
*>               by UUID, a shulker that went with its chunk's entities and came back too (it is back: no longer missing)
                 IF SH-UUID(WS-S) = EN-UUID(WS-I)
                     MOVE WS-S TO WS-AT
                     MOVE 0 TO SH-GONE(WS-S)
                 END-IF
             END-PERFORM
             IF WS-AT = 0 AND SH-COUNT < 512
                 ADD 1 TO SH-COUNT
                 MOVE SH-COUNT TO WS-AT
                 MOVE EN-UUID(WS-I) TO SH-UUID(WS-AT)
                 MOVE EN-X(WS-I) TO SH-X(WS-AT) WS-DX
                 MOVE EN-Y(WS-I) TO SH-Y(WS-AT) WS-DY
                 MOVE EN-Z(WS-I) TO SH-Z(WS-AT) WS-DZ
                 PERFORM MEASURE-DISTANCE
                 MOVE WS-D TO SH-FIRST-D(WS-AT)
                 MOVE CW-TICKS TO SH-FIRST(WS-AT)
                 MOVE WS-PHASE TO SH-FIRST-PHASE(WS-AT)
                 MOVE 0 TO SH-GONE(WS-AT) SH-GONE-PHASE(WS-AT) SH-GONE-D(WS-AT) SH-GONE-LOADED(WS-AT)
             END-IF
             IF WS-AT > 0
                 MOVE 1 TO SH-SEEN(WS-AT)
                 MOVE EN-HEALTH(WS-I) TO SH-HEALTH(WS-AT)
                 MOVE WS-I TO SH-ENTITY(WS-AT)
             END-IF
         END-IF
     END-PERFORM
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
         IF SH-SEEN(WS-S) = 0 AND SH-GONE(WS-S) = 0
             MOVE CW-TICKS TO SH-GONE(WS-S)
             MOVE WS-PHASE TO SH-GONE-PHASE(WS-S)
             MOVE SH-X(WS-S) TO WS-DX
             MOVE SH-Y(WS-S) TO WS-DY
             MOVE SH-Z(WS-S) TO WS-DZ
             PERFORM MEASURE-DISTANCE
             MOVE WS-D TO SH-GONE-D(WS-S)
             COMPUTE WS-CX = FUNCTION INTEGER(SH-X(WS-S) / 16)
             COMPUTE WS-CZ = FUNCTION INTEGER(SH-Z(WS-S) / 16)
             CALL "WORLD-FIND" USING WS-END WS-CX WS-CZ WS-CHUNK
             MOVE 0 TO SH-GONE-LOADED(WS-S)
             IF WS-CHUNK > 0
                 MOVE 1 TO SH-GONE-LOADED(WS-S)
             END-IF
         END-IF
     END-PERFORM.

*> WS-MADE: the shulkers first seen in phase WS-PHASE; WS-ALIVE: those of them that are there now.
 COUNT-PHASE.
     MOVE 0 TO WS-MADE WS-ALIVE
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
         IF SH-FIRST-PHASE(WS-S) = WS-PHASE
             ADD 1 TO WS-MADE
             IF SH-GONE(WS-S) = 0
                 ADD 1 TO WS-ALIVE
             END-IF
         END-IF
     END-PERFORM.

*> One line for each shulker that went missing in phase WS-PHASE.
 SHOW-GONE.
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
         IF SH-GONE(WS-S) > 0 AND SH-GONE-PHASE(WS-S) = WS-PHASE
             COMPUTE WS-SHOW-C = SH-GONE(WS-S) - SH-FIRST(WS-S)
             MOVE SH-GONE-D(WS-S) TO WS-SHOW-D
             MOVE SH-GONE-LOADED(WS-S) TO WS-SHOW-E
             MOVE WS-PHASE TO WS-SHOW-F
             DISPLAY "MEASURED   a shulker went missing in phase " FUNCTION TRIM(WS-SHOW-F) ", " FUNCTION TRIM(WS-SHOW-C) " ticks after it was first seen, the player "
                 FUNCTION TRIM(WS-SHOW-D) " blocks from where it was made, its chunk loaded " FUNCTION TRIM(WS-SHOW-E)
         END-IF
     END-PERFORM.

*> WS-ALIVE: the shulkers that are in the entity table now.
 COUNT-THERE.
     MOVE 0 TO WS-ALIVE
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
         IF SH-GONE(WS-S) = 0
             ADD 1 TO WS-ALIVE
         END-IF
     END-PERFORM.

*> One line for each shulker first seen in phase WS-PHASE.
 SHOW-PHASE.
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SH-COUNT
         IF SH-FIRST-PHASE(WS-S) = WS-PHASE
             MOVE SH-FIRST-D(WS-S) TO WS-SHOW-A
             MOVE SH-HEALTH(WS-S) TO WS-SHOW-B
             MOVE WS-PHASE TO WS-SHOW-F
             IF SH-GONE(WS-S) = 0
                 DISPLAY "MEASURED   shulker of phase " FUNCTION TRIM(WS-SHOW-F) ": made " FUNCTION TRIM(WS-SHOW-A) " blocks from the player, health "
                     FUNCTION TRIM(WS-SHOW-B) ", still there"
             ELSE
                 COMPUTE WS-SHOW-C = SH-GONE(WS-S) - SH-FIRST(WS-S)
                 MOVE SH-GONE-D(WS-S) TO WS-SHOW-D
                 MOVE SH-GONE-LOADED(WS-S) TO WS-SHOW-E
                 DISPLAY "MEASURED   shulker of phase " FUNCTION TRIM(WS-SHOW-F) ": made " FUNCTION TRIM(WS-SHOW-A) " blocks from the player, health "
                     FUNCTION TRIM(WS-SHOW-B) ", missing " FUNCTION TRIM(WS-SHOW-C) " ticks after it was first seen, the player " FUNCTION TRIM(WS-SHOW-D)
                     " blocks from it, its chunk loaded " FUNCTION TRIM(WS-SHOW-E)
             END-IF
         END-IF
     END-PERFORM.
 END PROGRAM TEST-STRUCT-MOB-ALIVE.

 COPY CORETEST.
 COPY CMDTEST.
