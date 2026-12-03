*> Implementation test of the changed line of slice 10 of feature 003 in core/src/block-lift.cob that the slice's tests do not
*> run (003 T296): a block whose new collision shape adds nothing to its old one lifts nobody (docs/protocol/29b part 2 section
*> 9.5; docs/protocol/59-player-movement-simulation.md section 13.6: the added shape is the new shape without the old one).
*> Alice stands on farmland (top 15/16) at (20, 100, 20), feet at y 100.9375. Dirt to farmland adds no shape; farmland to dirt
*> adds the slab from 15/16 to 1 and lifts her by 1.0 + (1.0 - (0.9375 + 1.0)) = 0.0625.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-F3-SLICE10-COVER.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CTBSHAPE.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-DIRT                BINARY-LONG.
 01 WS-FARM                BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-X                   BINARY-LONG VALUE 20.
 01 WS-Y                   BINARY-LONG VALUE 100.
 01 WS-Z                   BINARY-LONG VALUE 20.
 01 WS-CY                  BINARY-LONG.
 01 WS-MOVE                BINARY-LONG VALUE 30.
 01 WS-FX                  FLOAT-LONG VALUE 20.5.
 01 WS-FY                  FLOAT-LONG VALUE 100.9375.
 01 WS-FZ                  FLOAT-LONG VALUE 20.5.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-FLAGS               BINARY-LONG VALUE 1.
 01 WS-IDS                 PIC X(1024).
 01 WS-Y-EDIT              PIC ZZZ9.9999.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     CALL "TEST-STANDARD-TABLES"
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE "dirt" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-DIRT
     MOVE "farmland" TO WS-KEY
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-FARM
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-FARM
     PERFORM VARYING WS-CY FROM 101 BY 1 UNTIL WS-CY > 103
         CALL "WORLD-SET-BLOCK" USING WS-DIM WS-X WS-CY WS-Z WS-AIR
     END-PERFORM
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-FLAGS
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE "f3 slice10 cover: Alice stands on the farmland, feet at 100.9375, no teleport awaited" TO TL-CASE
     MOVE 1009375 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y(WS-ROW) * 10000 + (1 - CN-TELEPORT-ACKED(WS-ALICE)) * 5000000
     PERFORM ASSERT-N

     CALL "BLOCK-LIFT" USING WS-DIM WS-X WS-Y WS-Z WS-DIRT WS-FARM
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE "f3 slice10 cover: dirt to farmland adds no shape: nobody is lifted, no Player Position is sent (29b-2 9.5; 59 13.6)" TO TL-CASE
     MOVE "100.9375 acked 1 ids ." TO TL-EXPECTED
     PERFORM ASSERT-STATE

     CALL "BLOCK-LIFT" USING WS-DIM WS-X WS-Y WS-Z WS-FARM WS-DIRT
     CALL "TEST-DRAIN-IDS" USING WS-ALICE WS-IDS
     MOVE "f3 slice10 cover: farmland to dirt adds the slab 15/16 to 1: Alice is lifted 0.0625 by a Player Position (73) that is awaited (59 13.6)" TO TL-CASE
     MOVE "101.0000 acked 0 ids 73" TO TL-EXPECTED
     PERFORM ASSERT-STATE
     STOP RUN.

 ASSERT-STATE.
     IF WS-IDS = SPACES
         MOVE "." TO WS-IDS
     END-IF
     MOVE SPACES TO TL-OBSERVED
     PERFORM FORMAT-Y
     MOVE "T" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 FORMAT-Y.
     COMPUTE WS-Y-EDIT ROUNDED = PL-Y(WS-ROW)
     STRING FUNCTION TRIM(WS-Y-EDIT) " acked " FUNCTION CHAR(CN-TELEPORT-ACKED(WS-ALICE) + 49) " ids " FUNCTION TRIM(WS-IDS)
         DELIMITED BY SIZE INTO TL-OBSERVED.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM TEST-F3-SLICE10-COVER.

 COPY CORETEST.
 COPY TESTSTATE.
