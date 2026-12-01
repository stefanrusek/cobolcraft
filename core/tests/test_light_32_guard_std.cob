*> Guard of the light engine's results (CC-0068; docs/protocol/32-light-engine.md 5.1 to 5.3), standard world of seed 12345 (needs the generated packs of CC_GENERATED_DIR;
*> without them the program asserts nothing): the fingerprints of the light of twelve chunks after generation lighting and after a fixed series of block changes
*> (L32GUARD.cpy) are the values the engine gave before its propagation was made cheaper (head b1bd6e37).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-LIGHT-32-GUARD-STD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 COPY CELLS.
 COPY DIMENSIONS.
 COPY L32GUARDWS.
 01 WS-ENV                 PIC X(1024).
 01 WS-FILE                PIC X(1200).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-B                   BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-ENV
     END-IF
     MOVE SPACES TO WS-FILE
     STRING FUNCTION TRIM(WS-ENV TRAILING) "/vanilla-data/pack.mcmeta" X"00" DELIMITED BY SIZE INTO WS-FILE
     CALL "CBL_CHECK_FILE_EXIST" USING WS-FILE WS-FILE-INFO
     IF RETURN-CODE NOT = 0
         STOP RUN
     END-IF
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE "standard" TO CS-WORLD-TYPE
     MOVE WS-ENV TO CS-GENERATED-DIR
     MOVE "12345" TO CS-SEED-TEXT
     MOVE DIM-STANDARD-OVERWORLD TO GD-DIM
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 0 TO GD-LAMP GD-SOLID
     PERFORM VARYING WS-B FROM 1 BY 1 UNTIL WS-B > CB-BLOCK-COUNT
         IF FUNCTION TRIM(CB-KEY(WS-B)) = "stone"
             MOVE CB-DEFAULT-STATE(WS-B) TO GD-SOLID
         END-IF
         IF FUNCTION TRIM(CB-KEY(WS-B)) = "glowstone"
             MOVE CB-DEFAULT-STATE(WS-B) TO GD-LAMP
         END-IF
     END-PERFORM
     MOVE "standard" TO GD-WORLD
     MOVE 13000912 TO GD-E-SUM(1)
     MOVE 573779393 TO GD-E-HASH(1)
     MOVE 13030938 TO GD-E-SUM(2)
     MOVE 791500040 TO GD-E-HASH(2)
     MOVE 13032805 TO GD-E-SUM(3)
     MOVE 322901373 TO GD-E-HASH(3)
     PERFORM GUARD-RUN
     STOP RUN.

 COPY L32GUARD.
 END PROGRAM TEST-LIGHT-32-GUARD-STD.

 COPY CORETEST.
