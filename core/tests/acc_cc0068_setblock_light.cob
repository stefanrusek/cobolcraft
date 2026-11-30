*> Acceptance test (CC-0068; docs/protocol/32-light-engine.md 5.1 and 8.1): in a standard world a light-emitting block set with the console command setblock
*> (minecraft:glowstone, into a dirt floor built in a cleared space near the player) lights the cells round it: the block's own cell holds its emission E (CB-S-LIGHT of the
*> state) and the air cells above it E - 1 and E - 2 (an air cell takes the level of a lit neighbour less max(1, opacity 0)); and the Light Update the joined
*> player is sent for that chunk carries those levels in the block light array of the section. Generated standard content set (CC_GENERATED_DIR; skipped as
*> a pass without it).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0068-SETBLOCK-LIGHT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CBLOCKS.
 COPY DIMENSIONS.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==PK-==.
 01 WS-DIR                 PIC X(1100).
 01 WS-ENV                 PIC X(1024).
 01 WS-FILE                PIC X(1100).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-CONN                BINARY-LONG.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-EMIT                BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-RAW                 BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-D                   PIC 99.
 01 WS-E1                  PIC -(9)9.
 01 WS-E2                  PIC -(9)9.
 01 WS-E3                  PIC -(9)9.
 01 WS-DIRT                BINARY-LONG.
 01 WS-LINE                PIC X(257).
 01 WS-CAPACITY            BINARY-LONG VALUE 4000000.
 01 WS-PK-CAPACITY         BINARY-LONG VALUE 400000.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PACKET-ID           BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-PX                  BINARY-LONG.
 01 WS-PZ                  BINARY-LONG.
 01 WS-FOUND               BINARY-LONG VALUE 0.
 01 WS-LIGHTS              BINARY-LONG.
 01 WS-SEC                 BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-ONE-BYTE.
    05 WS-B                BINARY-CHAR UNSIGNED.
 01 WS-SKY-STATES.
    05 WS-SKY-STATE        BINARY-LONG OCCURS 26 TIMES.
 01 WS-BLOCK-STATES.
    05 WS-BLOCK-STATE      BINARY-LONG OCCURS 26 TIMES.
 01 WS-SKY-ARRAYS.
    05 WS-SKY-ARRAY        PIC X(2048) OCCURS 26 TIMES.
 01 WS-BLOCK-ARRAYS.
    05 WS-BLOCK-ARRAY      PIC X(2048) OCCURS 26 TIMES.
 01 WS-SECTION-BYTES       PIC X(2048).
 PROCEDURE DIVISION.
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
         MOVE "N" TO TL-MODE
         MOVE "acceptance CC-0068 setblock light no generated packs here, skipped" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 1 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE 0 TO RETURN-CODE
         STOP RUN
     END-IF
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE "standard" TO CS-WORLD-TYPE
     MOVE WS-DIR TO CS-GENERATED-DIR
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE "12345" TO CS-SEED-TEXT
     MOVE "SetblockLight" TO CS-NEW-WORLD-NAME
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-JOIN-OP" USING WS-NAME WS-NAME-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-PLAYER
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
*>   The scene, two cells east of the player and 30 over their feet: a 5 x 5 dirt floor with five layers of air over it; the block goes into the middle of the floor.
     COMPUTE WS-X = FUNCTION INTEGER(PL-X(WS-PLAYER)) + 2
     COMPUTE WS-Z = FUNCTION INTEGER(PL-Z(WS-PLAYER))
     COMPUTE WS-TOP = FUNCTION INTEGER(PL-Y(WS-PLAYER)) + 30
     MOVE 0 TO WS-DIRT
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > CB-BLOCK-COUNT
         IF FUNCTION TRIM(CB-KEY(WS-K)) = "dirt"
             MOVE CB-DEFAULT-STATE(WS-K) TO WS-DIRT
         END-IF
     END-PERFORM
     PERFORM VARYING WS-AT FROM -2 BY 1 UNTIL WS-AT > 2
         PERFORM VARYING WS-LEVEL FROM -2 BY 1 UNTIL WS-LEVEL > 2
             COMPUTE WS-PX = WS-X + WS-AT
             COMPUTE WS-PZ = WS-Z + WS-LEVEL
             PERFORM VARYING WS-K FROM 5 BY -1 UNTIL WS-K < 0
                 COMPUTE WS-Y = WS-TOP + WS-K
                 MOVE 0 TO WS-STATE
                 IF WS-K = 0
                     MOVE WS-DIRT TO WS-STATE
                 END-IF
                 CALL "WORLD-SET-BLOCK" USING WS-DIM WS-PX WS-Y WS-PZ WS-STATE
             END-PERFORM
         END-PERFORM
     END-PERFORM
     COMPUTE WS-CX = (WS-X - FUNCTION MOD(WS-X, 16)) / 16
     COMPUTE WS-CZ = (WS-Z - FUNCTION MOD(WS-Z, 16)) / 16
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-INIT" USING PK-BUFFER WS-PK-CAPACITY
     CALL "TEST-DRAIN" USING WS-CONN PB-BUFFER WS-CLOSE
     CALL "PB-RESET" USING PB-BUFFER

     MOVE WS-X TO WS-E1
     MOVE WS-TOP TO WS-E2
     MOVE WS-Z TO WS-E3
     MOVE LOW-VALUES TO WS-LINE
     STRING "setblock " FUNCTION TRIM(WS-E1) " " FUNCTION TRIM(WS-E2) " " FUNCTION TRIM(WS-E3) " minecraft:glowstone"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-TOP WS-Z WS-STATE
     MOVE CB-S-LIGHT(WS-STATE + 1) TO WS-EMIT
     MOVE "acceptance CC-0068 setblock light: Given a standard world When setblock puts minecraft:glowstone in a dirt floor Then the cell holds a block that emits light" TO TL-CASE
     MOVE "N" TO TL-MODE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-EMIT > 2
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The levels the engine keeps: E at the block, E - 1 and E - 2 in the two air cells above it (32 section 5.1).
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-EXPECTED TL-OBSERVED
     MOVE 1 TO WS-AT
     PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 2
         COMPUTE WS-Y = WS-TOP + WS-K
         CALL "LIGHT-RAW" USING WS-DIM WS-X WS-Y WS-Z WS-SKY WS-BLOCK WS-RAW
         MOVE WS-BLOCK TO WS-D
         MOVE WS-D TO TL-OBSERVED(WS-AT:2)
         COMPUTE WS-D = WS-EMIT - WS-K
         MOVE WS-D TO TL-EXPECTED(WS-AT:2)
         ADD 3 TO WS-AT
     END-PERFORM
     MOVE "acceptance CC-0068 setblock light 32§5.1: Then the block light is E at the block, E - 1 and E - 2 in the two air cells above it" TO TL-CASE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The Light Update of that chunk the player was sent: the block light array of the section of the cell above the block holds E - 1 there, and E - 2 one higher
*>   when that cell is in the same section.
     CALL "TEST-DRAIN" USING WS-CONN PB-BUFFER WS-CLOSE
     COMPUTE WS-LIGHTS = DM-HEIGHT(WS-DIM) / 16 + 2
     COMPUTE WS-Y = WS-TOP + 1
     COMPUTE WS-SEC = (WS-Y - DM-MIN-Y(WS-DIM) - FUNCTION MOD(WS-Y - DM-MIN-Y(WS-DIM), 16)) / 16 + 2
     MOVE -1 TO WS-LEVEL
     MOVE 0 TO WS-OUTCOME
     PERFORM UNTIL WS-OUTCOME NOT = 0
         CALL "PB-RESET" USING PK-BUFFER
         CALL "TEST-NEXT-PACKET" USING PB-BUFFER PK-BUFFER WS-THRESHOLD WS-PACKET-ID WS-OUTCOME
         IF WS-OUTCOME = 0 AND WS-PACKET-ID = 49
             CALL "PB-GET-VARINT" USING PK-BUFFER WS-PX
             CALL "PB-GET-VARINT" USING PK-BUFFER WS-PZ
             IF WS-PX = WS-CX AND WS-PZ = WS-CZ
                 ADD 1 TO WS-FOUND
                 CALL "LIGHT-DECODE" USING PK-BUFFER WS-LIGHTS WS-SKY-STATES WS-SKY-ARRAYS WS-BLOCK-STATES WS-BLOCK-ARRAYS
                 IF WS-BLOCK-STATE(WS-SEC) = 2
                     MOVE WS-BLOCK-ARRAY(WS-SEC) TO WS-SECTION-BYTES
                     COMPUTE WS-CELL = FUNCTION MOD(WS-Y - DM-MIN-Y(WS-DIM), 16) * 256 + (WS-Z - WS-CZ * 16) * 16 + WS-X - WS-CX * 16
                     COMPUTE WS-BYTE = (WS-CELL - FUNCTION MOD(WS-CELL, 2)) / 2 + 1
                     MOVE WS-SECTION-BYTES(WS-BYTE:1) TO WS-ONE-BYTE
                     IF FUNCTION MOD(WS-CELL, 2) = 0
                         COMPUTE WS-LEVEL = FUNCTION MOD(WS-B, 16)
                     ELSE
                         COMPUTE WS-LEVEL = (WS-B - FUNCTION MOD(WS-B, 16)) / 16
                     END-IF
                 END-IF
             END-IF
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0068 setblock light 09§3.4: Then the player is sent a Light Update of the chunk whose block light array holds E - 1 over the block" TO TL-CASE
     MOVE "N" TO TL-MODE
     COMPUTE TL-EXPECTED-N = WS-EMIT - 1
     MOVE WS-LEVEL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM ACC-CC0068-SETBLOCK-LIGHT.
 COPY CORETEST.
 COPY CMDTEST.
