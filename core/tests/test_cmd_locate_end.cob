*> Real-data test (skipped as a pass without the generated packs; CC-0175, operator report: `/locate structure minecraft:end_city` typed in the End "didn't find anything").
*> In a standard world with the End, a player standing in the End at (0, 80, 0), (1000, 100, 0), (10000, 100, 0) and (100000, 100, 0) runs `locate structure minecraft:end_city`
*> through the real command chain. The structure state is one per dimension generator (docs/protocol/36-structures-1 section 4.1: the possible structure sets are those with a biome of
*> that generator's biome source), so in the End the set end_cities (38 section 10: random_spread, spacing 20, separation 11, triangular, salt 10387313; biomes end_highlands and
*> end_midlands) is searched (36-1 section 11) and the reply is commands.locate.structure.success [structure, coordinates, distance] (16 section 7.7). For each place the answer is checked
*> against the docs without the production placement code: its chunk is the potential chunk of its spacing cell (36-1 section 4.3, computed here with the Java LCG of 10 section 2.6), the
*> position is that chunk's minimum block corner (36-1 section 4.8, no locate offset in the set), the cell is within 100 cells of the source's (16 section 7.7), the distance is the floor of
*> the horizontal distance, and the End chunk of the real world at the answer holds purpur blocks (36-8 section 8.2: the first piece of the city begins at the chunk's block (7, y, 7)).
*> A structure of the overworld is not in the End's state: `locate structure minecraft:village_plains` and `locate structure minecraft:stronghold` in the End are
*> commands.locate.structure.not_found.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-CMD-LOCATE-END.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 01 WS-ENV                 PIC X(1024).
 01 WS-DIR                 PIC X(1024).
 01 WS-FILE                PIC X(1100).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-ID-OPAL             BINARY-LONG.
 01 WS-NAME                PIC X(16).
 01 WS-NAME-LENGTH         BINARY-LONG.
 01 WS-LINE                PIC X(768).
 01 WS-TEXT                PIC X(4096).
 01 WS-DISCARD             PIC X(4096).
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-PLACE-X             BINARY-LONG.
 01 WS-PLACE-Y             BINARY-LONG.
 01 WS-SHOW-X              PIC -(9)9.
 01 WS-SHOW-Y              PIC -(9)9.
 01 WS-CASE                PIC X(240).
 01 WS-PREFIX              PIC X(56) VALUE "commands.locate.structure.success(minecraft:end_city,[".
 01 WS-P1                  PIC X(80).
 01 WS-P2                  PIC X(40).
 01 WS-P3                  PIC X(40).
 01 WS-P4                  PIC X(40).
 01 WS-AX                  BINARY-LONG.
 01 WS-AZ                  BINARY-LONG.
 01 WS-AD                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-RX                  BINARY-LONG.
 01 WS-RZ                  BINARY-LONG.
 01 WS-SRX                 BINARY-LONG.
 01 WS-SRZ                 BINARY-LONG.
 01 WS-POT-X               BINARY-LONG.
 01 WS-POT-Z               BINARY-LONG.
 01 WS-DX                  BINARY-DOUBLE.
 01 WS-DZ                  BINARY-DOUBLE.
 01 WS-D2                  BINARY-DOUBLE.
 01 WS-DIST                BINARY-LONG.
*> the Java LCG (10 section 2.6): 48-bit state, multiplier 0x5DEECE66D, addend 0xB; next(31) is the state shifted right by 17
 01 WS-K-MULT              BINARY-DOUBLE VALUE 25214903917.
 01 WS-K-ADD               BINARY-DOUBLE VALUE 11.
 01 WS-K-48                BINARY-DOUBLE VALUE 281474976710656.
 01 WS-K-17                BINARY-DOUBLE VALUE 131072.
 01 WS-K-31                BINARY-DOUBLE VALUE 2147483648.
 01 WS-K-A                 BINARY-DOUBLE VALUE 341873128712.
 01 WS-K-B                 BINARY-DOUBLE VALUE 132897987541.
 01 WS-K-SALT              BINARY-DOUBLE VALUE 10387313.
 01 WS-WIDE                PIC S9(34).
 01 WS-STATE               BINARY-DOUBLE.
 01 WS-MASK                BINARY-DOUBLE.
 01 WS-U                   BINARY-DOUBLE.
 01 WS-R                   BINARY-DOUBLE.
 01 WS-DRAW                BINARY-LONG.
 01 WS-DRAW-A              BINARY-LONG.
 01 WS-DRAW-B              BINARY-LONG.
 01 WS-BOUND               BINARY-LONG VALUE 9.
 01 WS-KEY                 PIC X(112).
 01 WS-PAIRS               PIC X(600).
 01 WS-PURPUR              BINARY-LONG.
 01 WS-STATE-AT            BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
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
         MOVE "test locate in the End: no generated packs here, skipped" TO TL-CASE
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
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE 1 TO CS-EXTRA-DIMENSIONS
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE "Opal" TO WS-NAME
     MOVE 4 TO WS-NAME-LENGTH
     CALL "TEST-JOIN-OP" USING WS-NAME WS-NAME-LENGTH WS-ID-OPAL
     CALL "TEST-DRAIN-CHAT" USING WS-ID-OPAL WS-DISCARD
     MOVE 999999999 TO CN-KA-DEADLINE(WS-ID-OPAL)
     MOVE CN-PLAYER(WS-ID-OPAL) TO WS-ROW
     MOVE 0 TO WS-DIM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > DIM-TABLE-ROWS
         IF DM-GENERATOR(WS-I) = DIM-GEN-END
             MOVE WS-I TO WS-DIM
         END-IF
     END-PERFORM
     MOVE "minecraft:purpur_block" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-PURPUR

     MOVE 0 TO WS-PLACE-X
     MOVE 80 TO WS-PLACE-Y
     PERFORM CHECK-PLACE
     MOVE 1000 TO WS-PLACE-X
     MOVE 100 TO WS-PLACE-Y
     PERFORM CHECK-PLACE
     MOVE 10000 TO WS-PLACE-X
     PERFORM CHECK-PLACE
     MOVE 100000 TO WS-PLACE-X
     PERFORM CHECK-PLACE

*>   36-1 section 4.1 and section 11 step 2: no placement of a village is in the End's state
     MOVE "locate structure minecraft:village_plains" TO WS-LINE
     CALL "TEST-RUN" USING WS-ID-OPAL WS-LINE WS-TEXT
     DISPLAY "MEASURED the End, village_plains: " FUNCTION TRIM(WS-TEXT)
     MOVE "T" TO TL-MODE
     MOVE "test locate in the End: a structure of the overworld is not found from the End" TO TL-CASE
     MOVE "commands.locate.structure.not_found(minecraft:village_plains)" TO TL-EXPECTED
     MOVE FUNCTION TRIM(WS-TEXT) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   nor a concentric_rings placement of the overworld (36-1 section 11 step 3 walks the placements of the state only)
     MOVE "locate structure minecraft:stronghold" TO WS-LINE
     CALL "TEST-RUN" USING WS-ID-OPAL WS-LINE WS-TEXT
     DISPLAY "MEASURED the End, stronghold: " FUNCTION TRIM(WS-TEXT)
     MOVE "test locate in the End: the stronghold of the overworld is not found from the End" TO TL-CASE
     MOVE "commands.locate.structure.not_found(minecraft:stronghold)" TO TL-EXPECTED
     MOVE FUNCTION TRIM(WS-TEXT) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     GOBACK.

*> The player is put at (WS-PLACE-X, WS-PLACE-Y, 0) of the End and runs the command there.
 CHECK-PLACE.
     MOVE WS-PLACE-X TO WS-SHOW-X
     MOVE WS-PLACE-Y TO WS-SHOW-Y
     MOVE SPACES TO WS-LINE
     STRING "execute in minecraft:the_end run tp @s " FUNCTION TRIM(WS-SHOW-X) " " FUNCTION TRIM(WS-SHOW-Y) " 0" DELIMITED BY SIZE INTO WS-LINE
     CALL "TEST-RUN" USING WS-ID-OPAL WS-LINE WS-TEXT
     MOVE SPACES TO WS-CASE
     STRING "test locate in the End at x " FUNCTION TRIM(WS-SHOW-X) ": the player stands in the End" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-DIM TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "locate structure minecraft:end_city" TO WS-LINE
     CALL "TEST-RUN" USING WS-ID-OPAL WS-LINE WS-TEXT
     DISPLAY "MEASURED the End, x " FUNCTION TRIM(WS-SHOW-X) " y " FUNCTION TRIM(WS-SHOW-Y) " z 0: " FUNCTION TRIM(WS-TEXT)
     MOVE SPACES TO WS-CASE
     STRING "test locate in the End at x " FUNCTION TRIM(WS-SHOW-X) ": locate structure minecraft:end_city is a success" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE WS-PREFIX TO TL-EXPECTED
     MOVE WS-TEXT(1:54) TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE
     IF WS-TEXT(1:54) NOT = WS-PREFIX(1:54)
         EXIT PARAGRAPH
     END-IF
*>   the answer: [x, ~, z] and the distance
     MOVE SPACES TO WS-P1 WS-P2 WS-P3 WS-P4
     UNSTRING WS-TEXT DELIMITED BY "[" OR ", ~, " OR "]," OR ")" INTO WS-P1 WS-P2 WS-P3 WS-P4
     COMPUTE WS-AX = FUNCTION NUMVAL(WS-P2)
     COMPUTE WS-AZ = FUNCTION NUMVAL(WS-P3)
     COMPUTE WS-AD = FUNCTION NUMVAL(WS-P4)
     COMPUTE WS-CX = FUNCTION INTEGER(WS-AX / 16)
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-AZ / 16)
     MOVE SPACES TO WS-CASE
     STRING "test locate in the End at x " FUNCTION TRIM(WS-SHOW-X) ": the position is the minimum block corner of a chunk (36-1 4.8)" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-AX = WS-CX * 16 AND WS-AZ = WS-CZ * 16
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM FIND-POTENTIAL
     MOVE SPACES TO WS-CASE
     STRING "test locate in the End at x " FUNCTION TRIM(WS-SHOW-X) ": the chunk x is the potential chunk of its spacing cell (36-1 4.3)" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-POT-X TO TL-EXPECTED-N
     MOVE WS-CX TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO WS-CASE
     STRING "test locate in the End at x " FUNCTION TRIM(WS-SHOW-X) ": the chunk z is the potential chunk of its spacing cell (36-1 4.3)" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-POT-Z TO TL-EXPECTED-N
     MOVE WS-CZ TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   16 section 7.7: radius 100 cells around the source's cell
     COMPUTE WS-SRX = FUNCTION INTEGER(FUNCTION INTEGER(WS-PLACE-X / 16) / 20)
     MOVE 0 TO WS-SRZ
     MOVE SPACES TO WS-CASE
     STRING "test locate in the End at x " FUNCTION TRIM(WS-SHOW-X) ": the cell is within 100 cells of the source's" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF FUNCTION ABS(WS-RX - WS-SRX) <= 100 AND FUNCTION ABS(WS-RZ - WS-SRZ) <= 100
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-DX = WS-AX - WS-PLACE-X
     MOVE WS-AZ TO WS-DZ
     COMPUTE WS-D2 = WS-DX * WS-DX + WS-DZ * WS-DZ
     COMPUTE WS-DIST = FUNCTION INTEGER(FUNCTION SQRT(WS-D2))
     MOVE SPACES TO WS-CASE
     STRING "test locate in the End at x " FUNCTION TRIM(WS-SHOW-X) ": the distance is the floor of the horizontal distance" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-DIST TO TL-EXPECTED-N
     MOVE WS-AD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   the chunk of the real world at the answer: the city's blocks
     MOVE 0 TO WS-COUNT
     PERFORM VARYING WS-BY FROM 60 BY 1 UNTIL WS-BY > 200
         PERFORM VARYING WS-BZ FROM WS-AZ BY 1 UNTIL WS-BZ > WS-AZ + 15
             PERFORM VARYING WS-BX FROM WS-AX BY 1 UNTIL WS-BX > WS-AX + 15
                 CALL "WORLD-GET-BLOCK" USING WS-DIM WS-BX WS-BY WS-BZ WS-STATE-AT
                 IF WS-STATE-AT = WS-PURPUR
                     ADD 1 TO WS-COUNT
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     DISPLAY "MEASURED the End chunk " WS-CX " " WS-CZ " purpur blocks: " WS-COUNT
     MOVE SPACES TO WS-CASE
     STRING "test locate in the End at x " FUNCTION TRIM(WS-SHOW-X) ": the End chunk at the answer holds purpur blocks" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-COUNT > 50
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> 36-1 section 4.3 for the set end_cities: the potential chunk (WS-POT-X, WS-POT-Z) of the spacing cell (WS-RX, WS-RZ) of the chunk (WS-CX, WS-CZ).
 FIND-POTENTIAL.
     COMPUTE WS-RX = FUNCTION INTEGER(WS-CX / 20)
     COMPUTE WS-RZ = FUNCTION INTEGER(WS-CZ / 20)
     COMPUTE WS-WIDE = WS-RX * WS-K-A + WS-RZ * WS-K-B + CW-SEED + WS-K-SALT
     COMPUTE WS-STATE = FUNCTION MOD(WS-WIDE, WS-K-48)
     MOVE WS-K-MULT TO WS-MASK
     CALL "CBL_XOR" USING WS-MASK WS-STATE BY VALUE 8
     PERFORM DRAW-NEXT
     MOVE WS-DRAW TO WS-DRAW-A
     PERFORM DRAW-NEXT
     MOVE WS-DRAW TO WS-DRAW-B
     COMPUTE WS-POT-X = WS-RX * 20 + FUNCTION INTEGER((WS-DRAW-A + WS-DRAW-B) / 2)
     PERFORM DRAW-NEXT
     MOVE WS-DRAW TO WS-DRAW-A
     PERFORM DRAW-NEXT
     MOVE WS-DRAW TO WS-DRAW-B
     COMPUTE WS-POT-Z = WS-RZ * 20 + FUNCTION INTEGER((WS-DRAW-A + WS-DRAW-B) / 2).

*> nextInt(9) of the Java LCG: the bound is not a power of two, so u = next(31), r = u mod 9, drawn again while u - r + 8 overflows 31 bits.
 DRAW-NEXT.
     MOVE -1 TO WS-DRAW
     PERFORM UNTIL WS-DRAW >= 0
         COMPUTE WS-WIDE = WS-STATE * WS-K-MULT + WS-K-ADD
         COMPUTE WS-STATE = FUNCTION MOD(WS-WIDE, WS-K-48)
         COMPUTE WS-U = FUNCTION INTEGER(WS-STATE / WS-K-17)
         COMPUTE WS-R = FUNCTION MOD(WS-U, WS-BOUND)
         IF WS-U - WS-R + WS-BOUND - 1 < WS-K-31
             MOVE WS-R TO WS-DRAW
         END-IF
     END-PERFORM.
 END PROGRAM TEST-CMD-LOCATE-END.

 COPY CORETEST.
 COPY CMDTEST.
