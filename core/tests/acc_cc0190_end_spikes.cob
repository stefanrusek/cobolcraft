*> Acceptance test of CC-0190 (operator report of 2026-12-03: "Towers cut off maybe along chunk borders"; docs/protocol/35-worldgen-features-7-nether-end-misc.md
*> section 8): in a standard world with the real End, the chunks of the main island that the ten pillars touch (chunks -3 to 2 on both axes) are generated through the
*> world's own path (WORLD-CHUNK), once in ascending and once in descending order, each time in a newly opened world. After each pass every pillar is compared with
*> the rule of section 8.2 cell by cell over its box (cx - r .. cx + r, 0 .. H + 10, cz - r .. cz + r): obsidian where dx^2 + dz^2 <= r^2 + 1 and y < H (the count is the
*> disc count of the section times H), air elsewhere above y 65, except the bedrock at (cx, H, cz), the fire at (cx, H + 1, cz) and, for a guarded pillar, the 73 iron
*> bars of the cage with the connections of step 2; and the End holds one end crystal at (cx + 0.5, H + 1, cz + 0.5) per pillar. The expected list is the fixture of
*> section 12 of that document for world seed 12345 (order 7 9 5 0 6 8 1 4 3 2) and the centres of the table of 8.2, not the generator's own list.
*> Needs the generated packs (a pass without them).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0190-END-SPIKES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY NETHERDIM.
 COPY CONTENT.
 01 WS-SKIP                BINARY-LONG.
 01 WS-FOLDER-A            PIC X(64) VALUE "build/cc0190-world-a".
 01 WS-FOLDER-B            PIC X(64) VALUE "build/cc0190-world-b".
 01 WS-CENTRES.
    05 FILLER              PIC X(8) VALUE "+042+000".
    05 FILLER              PIC X(8) VALUE "+033+024".
    05 FILLER              PIC X(8) VALUE "+012+039".
    05 FILLER              PIC X(8) VALUE "-013+039".
    05 FILLER              PIC X(8) VALUE "-034+024".
    05 FILLER              PIC X(8) VALUE "-042-001".
    05 FILLER              PIC X(8) VALUE "-034-025".
    05 FILLER              PIC X(8) VALUE "-013-040".
    05 FILLER              PIC X(8) VALUE "+012-040".
    05 FILLER              PIC X(8) VALUE "+033-025".
 01 WS-CENTRE-TAB REDEFINES WS-CENTRES.
    05 WS-CENTRE           OCCURS 10 TIMES.
       10 WS-C-X           PIC S999 SIGN LEADING SEPARATE.
       10 WS-C-Z           PIC S999 SIGN LEADING SEPARATE.
 01 WS-ORDER-TEXT          PIC X(10) VALUE "7950681432".
 01 WS-ORDER-TAB REDEFINES WS-ORDER-TEXT.
    05 WS-ORDER            PIC 9 OCCURS 10 TIMES.
 01 WS-DISC-TEXT           PIC X(8) VALUE "21375789".
 01 WS-DISC-TAB REDEFINES WS-DISC-TEXT.
    05 WS-DISC             PIC 99 OCCURS 4 TIMES.
 01 WS-PASS                BINARY-LONG.
 01 WS-PASS-NAME           PIC X(10).
 01 WS-S                   BINARY-LONG.
 01 WS-S-TEXT              PIC 9.
 01 WS-K                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-G                   BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-NEGR                BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-RR                  BINARY-LONG.
 01 WS-DD                  BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DY                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-CHX                 BINARY-LONG.
 01 WS-CHZ                 BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-WANT                BINARY-LONG.
 01 WS-OBSIDIAN            BINARY-LONG.
 01 WS-BEDROCK             BINARY-LONG.
 01 WS-FIRE                BINARY-LONG.
 01 WS-BARS                BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-KEY                 PIC X(48).
 01 WS-PAIRS               PIC X(160).
 01 WS-NONE                PIC X(160) VALUE SPACES.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 01 WS-BN                  PIC X(5).
 01 WS-BS                  PIC X(5).
 01 WS-BW                  PIC X(5).
 01 WS-BE                  PIC X(5).
 01 WS-OBS-COUNT           BINARY-LONG.
 01 WS-WRONG               BINARY-LONG.
 01 WS-BAR-COUNT           BINARY-LONG.
 01 WS-CRYSTALS            BINARY-LONG.
 01 WS-KEY112              PIC X(112).
 01 WS-CRYSTAL             BINARY-LONG.
 01 WS-ROW-TEXT            PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     PERFORM VARYING WS-PASS FROM 1 BY 1 UNTIL WS-PASS > 2
         IF WS-PASS = 1
             MOVE "ascending" TO WS-PASS-NAME
             CALL "PT-OPEN-IN" USING WS-SKIP WS-FOLDER-A
         ELSE
             MOVE "descending" TO WS-PASS-NAME
             CALL "PT-OPEN-IN" USING WS-SKIP WS-FOLDER-B
         END-IF
         IF WS-SKIP = 1
             MOVE "acceptance CC-0190 End pillars whole: no generated packs here, skipped" TO TL-CASE
             MOVE 1 TO TL-EXPECTED-N
             MOVE 1 TO TL-OBSERVED-N
             CALL "TEST-ASSERT" USING TESTLIB-ASSERT
             STOP RUN
         END-IF
         MOVE 0 TO ND-PLACEHOLDER
         MOVE 12345 TO CW-SEED
         MOVE "obsidian" TO WS-KEY
         CALL "PT-STATE" USING WS-KEY WS-NONE WS-OBSIDIAN
         MOVE "bedrock" TO WS-KEY
         CALL "PT-STATE" USING WS-KEY WS-NONE WS-BEDROCK
         MOVE "fire" TO WS-KEY
         CALL "PT-STATE" USING WS-KEY WS-NONE WS-FIRE
         MOVE "end_crystal" TO WS-KEY112
         CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY112 WS-CRYSTAL WS-ROW-TEXT WS-STATUS
*>       the 36 chunks of the pillars, in the order of the pass
         PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 5
             PERFORM VARYING WS-J FROM 0 BY 1 UNTIL WS-J > 5
                 IF WS-PASS = 1
                     COMPUTE WS-CHX = WS-I - 3
                     COMPUTE WS-CHZ = WS-J - 3
                 ELSE
                     COMPUTE WS-CHX = 2 - WS-I
                     COMPUTE WS-CHZ = 2 - WS-J
                 END-IF
                 CALL "WORLD-CHUNK" USING DIM-STANDARD-END WS-CHX WS-CHZ WS-ROW
             END-PERFORM
         END-PERFORM
         PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 10
             PERFORM CHECK-SPIKE
         END-PERFORM
     END-PERFORM
     CALL "SYSTEM" USING "rm -rf build/cc0190-world-a build/cc0190-world-b"
     STOP RUN.

 CHECK-SPIKE.
     COMPUTE WS-S-TEXT = WS-S - 1
     MOVE WS-ORDER(WS-S) TO WS-K
     DIVIDE WS-K BY 3 GIVING WS-R
     ADD 2 TO WS-R
     COMPUTE WS-H = 76 + 3 * WS-K
     MOVE 0 TO WS-G
     IF WS-K = 1 OR WS-K = 2
         MOVE 1 TO WS-G
     END-IF
     MOVE WS-C-X(WS-S) TO WS-CX
     MOVE WS-C-Z(WS-S) TO WS-CZ
     COMPUTE WS-NEGR = 0 - WS-R
     COMPUTE WS-TOP = WS-H + 10
     COMPUTE WS-RR = WS-R * WS-R + 1
     MOVE 0 TO WS-OBS-COUNT WS-WRONG WS-BAR-COUNT
     PERFORM VARYING WS-Y FROM 0 BY 1 UNTIL WS-Y > WS-TOP
         PERFORM VARYING WS-DX FROM WS-NEGR BY 1 UNTIL WS-DX > WS-R
             PERFORM VARYING WS-DZ FROM WS-NEGR BY 1 UNTIL WS-DZ > WS-R
                 COMPUTE WS-X = WS-CX + WS-DX
                 COMPUTE WS-Z = WS-CZ + WS-DZ
                 COMPUTE WS-DD = WS-DX * WS-DX + WS-DZ * WS-DZ
                 COMPUTE WS-DY = WS-Y - WS-H
                 CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
                 IF WS-DD <= WS-RR AND WS-Y < WS-H
                     IF WS-STATE = WS-OBSIDIAN
                         ADD 1 TO WS-OBS-COUNT
                     END-IF
                 ELSE
                     IF WS-Y > 65
                         PERFORM EXPECT-ABOVE
                         IF WS-STATE NOT = WS-WANT
                             ADD 1 TO WS-WRONG
                         END-IF
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0190 End pillars whole: chunks generated " FUNCTION TRIM(WS-PASS-NAME) ", pillar " WS-S-TEXT
         " is obsidian in every cell of its disc below its height" DELIMITED BY SIZE INTO TL-CASE
     COMPUTE TL-EXPECTED-N = WS-DISC(WS-R - 1) * WS-H
     MOVE WS-OBS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0190 End pillars whole: chunks generated " FUNCTION TRIM(WS-PASS-NAME) ", pillar " WS-S-TEXT
         " wrong cells above y 65 outside the obsidian (air, bedrock cap, fire, cage)" DELIMITED BY SIZE INTO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-WRONG TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0190 End pillars whole: chunks generated " FUNCTION TRIM(WS-PASS-NAME) ", pillar " WS-S-TEXT
         " iron bars of the cage in the cells of step 2 (73 when guarded, else 0)" DELIMITED BY SIZE INTO TL-CASE
     COMPUTE TL-EXPECTED-N = 73 * WS-G
     MOVE WS-BAR-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-FX = WS-CX + 0.5
     COMPUTE WS-FY = WS-H + 1
     COMPUTE WS-FZ = WS-CZ + 0.5
     MOVE 0 TO WS-CRYSTALS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-TYPE(WS-I) = WS-CRYSTAL AND EN-DIM(WS-I) = DIM-STANDARD-END
                 AND EN-X(WS-I) = WS-FX AND EN-Y(WS-I) = WS-FY AND EN-Z(WS-I) = WS-FZ
             ADD 1 TO WS-CRYSTALS
         END-IF
     END-PERFORM
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0190 End pillars whole: chunks generated " FUNCTION TRIM(WS-PASS-NAME) ", pillar " WS-S-TEXT
         " has one end crystal above its bedrock" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-CRYSTALS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     .

*> EXPECT-ABOVE: WS-WANT, the state section 8.2 leaves in a cell above y 65 that is not obsidian (offsets WS-DX, WS-DY from the height, WS-DZ)
 EXPECT-ABOVE.
     MOVE WS-AIR TO WS-WANT
     IF WS-DX = 0 AND WS-DZ = 0 AND WS-DY = 0
         MOVE WS-BEDROCK TO WS-WANT
     END-IF
     IF WS-DX = 0 AND WS-DZ = 0 AND WS-DY = 1
         MOVE WS-FIRE TO WS-WANT
     END-IF
     IF WS-G = 1 AND WS-DY >= 0 AND WS-DY <= 3
         IF WS-DX = -2 OR WS-DX = 2 OR WS-DZ = -2 OR WS-DZ = 2 OR WS-DY = 3
             MOVE 0 TO WS-A WS-B
             IF WS-DX = -2 OR WS-DX = 2 OR WS-DY = 3
                 MOVE 1 TO WS-A
             END-IF
             IF WS-DZ = -2 OR WS-DZ = 2 OR WS-DY = 3
                 MOVE 1 TO WS-B
             END-IF
             MOVE "false" TO WS-BN WS-BS WS-BW WS-BE
             IF WS-A = 1 AND WS-DZ NOT = -2
                 MOVE "true" TO WS-BN
             END-IF
             IF WS-A = 1 AND WS-DZ NOT = 2
                 MOVE "true" TO WS-BS
             END-IF
             IF WS-B = 1 AND WS-DX NOT = -2
                 MOVE "true" TO WS-BW
             END-IF
             IF WS-B = 1 AND WS-DX NOT = 2
                 MOVE "true" TO WS-BE
             END-IF
             MOVE SPACES TO WS-PAIRS
             STRING "east=" FUNCTION TRIM(WS-BE) ",north=" FUNCTION TRIM(WS-BN) ",south=" FUNCTION TRIM(WS-BS)
                 ",waterlogged=false,west=" FUNCTION TRIM(WS-BW) DELIMITED BY SIZE INTO WS-PAIRS
             MOVE "iron_bars" TO WS-KEY
             CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-BARS
             MOVE WS-BARS TO WS-WANT
             IF WS-STATE = WS-BARS
                 ADD 1 TO WS-BAR-COUNT
             END-IF
         END-IF
     END-IF
     .
 END PROGRAM ACC-CC0190-END-SPIKES.

 COPY CORETEST.
 COPY PORTALTEST.
