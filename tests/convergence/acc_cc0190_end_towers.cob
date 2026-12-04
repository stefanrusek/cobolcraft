*> Convergence acceptance test of CC-0190 (operator report of 2026-12-03: "Towers cut off maybe along chunk borders"; docs/protocol/35-worldgen-features-7-nether-end-misc.md
*> section 8): a standard world with seed 12345 and the real End is created through the client's single-player host; the creative player is teleported into the End beside
*> the tower of spike 1, whose centre (33, 24) is the table's of section 8.2 and whose radius 5 and height 103 are the fixture of section 12 for that seed (order 7 9 5 ...).
*> Its box reaches from x 28 to 38, across the border between the chunks (1, 1) and (2, 1). Once the client's replica holds the chunks round her and no section is left to
*> mesh: the replica holds obsidian in each of the 89 x 103 cells of the tower's disc (the world data arrived whole), and over the region round the tower (one cell beyond its
*> box, y 66 to 103) every plane between an opaque cell and a cell that is not opaque holds exactly one quad of the opaque section meshes and no other plane holds one (the
*> tower is drawn whole, also along the chunk border and the section borders it crosses). Needs the generated packs (a pass without them).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0190-END-TOWERS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONVH.
 COPY CLCONST.
 COPY CONTENT.
 COPY COREAPI.
 COPY NETHERDIM.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/conv-cc0190-end-towers".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 28.
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-FOLDER              PIC X(80) VALUE "EndTowers".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 9.
 01 WS-MODE                BINARY-LONG VALUE 0.
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-ALICE               BINARY-LONG.
 01 WS-JOINED              BINARY-LONG.
 01 WS-DIR-ENV             PIC X(1024).
 01 WS-FILE                PIC X(1100).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-LINE                PIC X(64).
 01 WS-LINE-LENGTH         BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-WANT                PIC X(64).
 01 WS-REACHED             BINARY-LONG.
 01 WS-HITS                BINARY-LONG.
 01 WS-H0                  BINARY-LONG.
 01 WS-DLOG                PIC X(4096).
*> the tower of spike 1 for seed 12345 and the region round it
 01 WS-CX                  BINARY-LONG VALUE 33.
 01 WS-CZ                  BINARY-LONG VALUE 24.
 01 WS-R                   BINARY-LONG VALUE 5.
 01 WS-H                   BINARY-LONG VALUE 103.
 01 WS-X0                  BINARY-LONG VALUE 27.
 01 WS-Y0                  BINARY-LONG VALUE 66.
 01 WS-Z0                  BINARY-LONG VALUE 18.
 78 WS-NX-CELLS            VALUE 13.
 78 WS-NY-CELLS            VALUE 38.
 78 WS-NZ-CELLS            VALUE 13.
 01 WS-ROWS                BINARY-LONG.
 01 WS-DIRTY               BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-X2                  BINARY-LONG.
 01 WS-Y2                  BINARY-LONG.
 01 WS-Z2                  BINARY-LONG.
 01 WS-KEY                 BINARY-LONG.
 01 WS-AXIS                BINARY-LONG.
 01 WS-PX                  BINARY-LONG.
 01 WS-PY                  BINARY-LONG.
 01 WS-PZ                  BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-SA                  BINARY-LONG.
 01 WS-SB                  BINARY-LONG.
 01 WS-EXPECT              BINARY-LONG.
 01 WS-SEEN                BINARY-LONG.
 01 WS-MISSING             BINARY-LONG.
 01 WS-EXTRA               BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 01 WS-OBSIDIAN            BINARY-LONG.
 01 WS-OBS-COUNT           BINARY-LONG.
 01 WS-KEYSTR              PIC X(112).
 01 WS-ID                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-BLOCK-ROW           PIC X(819).
 01 WS-PLANES.
    05 WS-PLANE-COUNT      BINARY-CHAR UNSIGNED OCCURS 59049 TIMES.
 01 WS-SOLID.
    05 WS-IS-SOLID         PIC 9 OCCURS 6760 TIMES.
 01 B-VERTICES BASED.
    05 B-VERTEX OCCURS 150000 TIMES.
       10 B-X              FLOAT-SHORT.
       10 B-Y              FLOAT-SHORT.
       10 B-Z              FLOAT-SHORT.
       10 FILLER           PIC X(32).
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     MOVE SPACES TO WS-DIR-ENV
     ACCEPT WS-DIR-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-DIR-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-DIR-ENV
     END-IF
     MOVE SPACES TO WS-FILE
     STRING FUNCTION TRIM(WS-DIR-ENV TRAILING) "/vanilla-data/pack.mcmeta" X"00" DELIMITED BY SIZE INTO WS-FILE
     CALL "CBL_CHECK_FILE_EXIST" USING WS-FILE WS-FILE-INFO
     IF RETURN-CODE NOT = 0
         MOVE "acceptance CC-0190 End towers drawn whole: no generated packs here, skipped" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 1 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE 0 TO ND-PLACEHOLDER
     CALL "CV-INIT" USING CONVH WS-DIR WS-DIR-LENGTH
     CALL "CV-CLIENT-ADD" USING CONVH WS-NAME WS-NAME-LENGTH WS-ALICE
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-DIR-ENV TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-DIR-ENV TRAILING)) TO CL-GENERATED-DIR-LENGTH
*>   the create-world screen with the standard type and the seed text 12345
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CT-TYPE-STANDARD TO SP-CREATE-TYPE
     MOVE "12345" TO SM-EDIT-SEED
     MOVE 5 TO SM-EDIT-SEED-LENGTH
     CALL "CV-HOST-OPEN" USING CONVH WS-ALICE WS-FOLDER WS-FOLDER-LENGTH WS-MODE
     MOVE 0 TO WS-JOINED
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 20 OR WS-JOINED = 1
         CALL "CV-UNTIL-PLAY" USING CONVH WS-ALICE WS-JOINED
         IF WS-JOINED = 0
             CALL "C$SLEEP" USING 1
         END-IF
     END-PERFORM
     MOVE "/gamemode creative Alice" TO WS-LINE
     PERFORM SAY
     MOVE "/execute in minecraft:the_end run tp Alice 33.5 106 30.5" TO WS-LINE
     PERFORM SAY
     MOVE 0 TO WS-REACHED
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3000 OR WS-REACHED = 1
         CALL "CV-STEP" USING CONVH
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         IF FUNCTION TRIM(PL-DIM-NAME) = "minecraft:the_end" AND PL-LOADED = 1
             MOVE 1 TO WS-REACHED
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0190 End towers drawn whole: Given a standard world of seed 12345 and I am teleported into the End beside the tower at (33, 24)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-REACHED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   Frames until the replica holds the 25 chunks of view distance 2 and none of its sections is left to mesh (at most 6000).
     MOVE 0 TO WS-FRAMES WS-ROWS
     MOVE 1 TO WS-DIRTY
     PERFORM UNTIL (WS-ROWS >= 25 AND WS-DIRTY = 0) OR WS-FRAMES >= 6000
         CALL "CV-STEP" USING CONVH
         ADD 1 TO WS-FRAMES
         SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
         MOVE 0 TO WS-ROWS WS-DIRTY
         PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 1089
             IF WR-USED(WS-ROW) = 1
                 ADD 1 TO WS-ROWS
                 PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 24
                     ADD WR-DIRTY(WS-ROW, WS-S) TO WS-DIRTY
                 END-PERFORM
             END-IF
         END-PERFORM
     END-PERFORM
     MOVE 20 TO WS-N
     CALL "CV-STEPS" USING CONVH WS-N
     SET ADDRESS OF CLIENT-STATE TO CV-ADDR(WS-ALICE)
     MOVE "acceptance CC-0190 End towers drawn whole: Given the replica holds the 25 chunks round me and no section is left to mesh" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-DIRTY TO TL-OBSERVED-N
     IF WS-ROWS < 25
         MOVE -1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The world data in the replica: obsidian in every cell of the disc below the height.
     MOVE "obsidian" TO WS-KEYSTR
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEYSTR WS-ID WS-BLOCK-ROW WS-STATUS
     CALL "CONTENT-STATE-DEFAULT" USING WS-ID WS-OBSIDIAN WS-STATUS
     MOVE 0 TO WS-OBS-COUNT
     PERFORM VARYING WS-Y FROM 0 BY 1 UNTIL WS-Y >= WS-H
         PERFORM VARYING WS-DX FROM -5 BY 1 UNTIL WS-DX > 5
             PERFORM VARYING WS-DZ FROM -5 BY 1 UNTIL WS-DZ > 5
                 IF WS-DX * WS-DX + WS-DZ * WS-DZ <= WS-R * WS-R + 1
                     COMPUTE WS-X = WS-CX + WS-DX
                     COMPUTE WS-Z = WS-CZ + WS-DZ
                     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLK
                     IF WS-STATE = WS-OBSIDIAN
                         ADD 1 TO WS-OBS-COUNT
                     END-IF
                 END-IF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE "acceptance CC-0190 End towers drawn whole: Then my replica holds obsidian in each of the 89 x 103 cells of the tower's disc, on both sides of the chunk border" TO TL-CASE
     MOVE 9167 TO TL-EXPECTED-N
     MOVE WS-OBS-COUNT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The planes: for every quad of the opaque meshes, the doubled coordinates of its centre relative to the region's low corner.
     PERFORM VARYING WS-KEY FROM 1 BY 1 UNTIL WS-KEY > 59049
         MOVE 0 TO WS-PLANE-COUNT(WS-KEY)
     END-PERFORM
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 1089
         IF WR-USED(WS-ROW) = 1
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 24
                 IF WR-OP-COUNT(WS-ROW, WS-S) > 0
                     SET ADDRESS OF B-VERTICES TO WR-OP-ADDR(WS-ROW, WS-S)
                     PERFORM VARYING WS-Q FROM 0 BY 6 UNTIL WS-Q >= WR-OP-COUNT(WS-ROW, WS-S)
                         COMPUTE WS-A = WS-Q + 1
                         COMPUTE WS-B = WS-Q + 3
                         COMPUTE WS-X2 ROUNDED = B-X(WS-A) + B-X(WS-B) + (WR-CX(WS-ROW) * 16 - WS-X0) * 2
                         COMPUTE WS-Y2 ROUNDED = B-Y(WS-A) + B-Y(WS-B) + (PL-MIN-Y + (WS-S - 1) * 16 - WS-Y0) * 2
                         COMPUTE WS-Z2 ROUNDED = B-Z(WS-A) + B-Z(WS-B) + (WR-CZ(WS-ROW) * 16 - WS-Z0) * 2
                         IF WS-X2 >= 0 AND WS-X2 <= 26 AND WS-Y2 >= 0 AND WS-Y2 <= 76 AND WS-Z2 >= 0 AND WS-Z2 <= 26
                             COMPUTE WS-KEY = (WS-Y2 * 27 + WS-Z2) * 27 + WS-X2 + 1
                             ADD 1 TO WS-PLANE-COUNT(WS-KEY)
                         END-IF
                     END-PERFORM
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
*>   The opaque cells of the region.
     PERFORM VARYING WS-PY FROM 0 BY 1 UNTIL WS-PY >= WS-NY-CELLS
         PERFORM VARYING WS-PZ FROM 0 BY 1 UNTIL WS-PZ >= WS-NZ-CELLS
             PERFORM VARYING WS-PX FROM 0 BY 1 UNTIL WS-PX >= WS-NX-CELLS
                 COMPUTE WS-X = WS-X0 + WS-PX
                 COMPUTE WS-Y = WS-Y0 + WS-PY
                 COMPUTE WS-Z = WS-Z0 + WS-PZ
                 CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE WS-SKY WS-BLK
                 COMPUTE WS-CELL = (WS-PY * WS-NZ-CELLS + WS-PZ) * WS-NX-CELLS + WS-PX + 1
                 MOVE ST-OPAQUE(WS-STATE + 1) TO WS-IS-SOLID(WS-CELL)
             END-PERFORM
         END-PERFORM
     END-PERFORM
*>   Every plane between two cells of the region: one quad when exactly one of them is opaque, else none (the planes of the chunk border x = 32 and
*>   of the section borders y = 80 and y = 96 lie inside the tower, between two obsidian cells, and hold none).
     MOVE 0 TO WS-MISSING WS-EXTRA
     PERFORM VARYING WS-PY FROM 0 BY 1 UNTIL WS-PY >= WS-NY-CELLS
         PERFORM VARYING WS-PZ FROM 0 BY 1 UNTIL WS-PZ >= WS-NZ-CELLS
             PERFORM VARYING WS-PX FROM 0 BY 1 UNTIL WS-PX >= WS-NX-CELLS
                 COMPUTE WS-CELL = (WS-PY * WS-NZ-CELLS + WS-PZ) * WS-NX-CELLS + WS-PX + 1
                 MOVE WS-IS-SOLID(WS-CELL) TO WS-SA
                 PERFORM VARYING WS-AXIS FROM 1 BY 1 UNTIL WS-AXIS > 3
                     MOVE WS-PX TO WS-X
                     MOVE WS-PY TO WS-Y
                     MOVE WS-PZ TO WS-Z
                     COMPUTE WS-X2 = WS-PX * 2 + 1
                     COMPUTE WS-Y2 = WS-PY * 2 + 1
                     COMPUTE WS-Z2 = WS-PZ * 2 + 1
                     EVALUATE WS-AXIS
                         WHEN 1
                             ADD 1 TO WS-X
                             ADD 1 TO WS-X2
                         WHEN 2
                             ADD 1 TO WS-Y
                             ADD 1 TO WS-Y2
                         WHEN 3
                             ADD 1 TO WS-Z
                             ADD 1 TO WS-Z2
                     END-EVALUATE
                     IF WS-X < WS-NX-CELLS AND WS-Y < WS-NY-CELLS AND WS-Z < WS-NZ-CELLS
                         COMPUTE WS-CELL = (WS-Y * WS-NZ-CELLS + WS-Z) * WS-NX-CELLS + WS-X + 1
                         MOVE WS-IS-SOLID(WS-CELL) TO WS-SB
                         MOVE 0 TO WS-EXPECT
                         IF WS-SA NOT = WS-SB
                             MOVE 1 TO WS-EXPECT
                         END-IF
                         COMPUTE WS-KEY = (WS-Y2 * 27 + WS-Z2) * 27 + WS-X2 + 1
                         MOVE WS-PLANE-COUNT(WS-KEY) TO WS-SEEN
                         IF WS-SEEN NOT = WS-EXPECT
                             IF WS-EXPECT = 1
                                 ADD 1 TO WS-MISSING
                             ELSE
                                 ADD 1 TO WS-EXTRA
                             END-IF
                         END-IF
                     END-IF
                 END-PERFORM
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE "acceptance CC-0190 End towers drawn whole: Then every face between an opaque and a not opaque cell round the tower (y 66 to 103) has its quad in the section meshes" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-MISSING TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0190 End towers drawn whole: Then no quad of the section meshes lies between two cells alike round the tower" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-EXTRA TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*>   Alice types WS-LINE; the frames then run until the core's reply is in her chat or 600 frames have passed.
 SAY.
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-LINE TRAILING)) TO WS-LINE-LENGTH
     CALL "CV-CHAT-LOG" USING CONVH WS-ALICE WS-DLOG
     MOVE 0 TO WS-HITS
     INSPECT WS-DLOG TALLYING WS-HITS FOR ALL "commands."
     MOVE WS-HITS TO WS-H0
     CALL "CV-SAY" USING CONVH WS-ALICE WS-LINE WS-LINE-LENGTH
     MOVE 0 TO WS-K
     PERFORM UNTIL WS-K >= 600 OR WS-HITS > WS-H0
         CALL "CV-STEP" USING CONVH
         ADD 1 TO WS-K
         CALL "CV-CHAT-LOG" USING CONVH WS-ALICE WS-DLOG
         MOVE 0 TO WS-HITS
         INSPECT WS-DLOG TALLYING WS-HITS FOR ALL "commands."
     END-PERFORM
     MOVE 5 TO WS-N
     CALL "CV-STEPS" USING CONVH WS-N.
 END PROGRAM ACC-CC0190-END-TOWERS.
