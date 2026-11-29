*> Acceptance test (CC-0067: a light source placed in an open world lights what is around it). A real hosted superflat world of the standard
*> content set (the generated vanilla data, CC_GENERATED_DIR; the default preset: grass at y -61), joined over the memory connection. The
*> console places a glowstone (light 15, 32 section 5) on the ground with `setblock`; the server's Light Update reaches the client: the
*> replica holds block light 14 in the cells next to the glowstone, 13 two cells away, and the sections around it wait for meshing again.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0067-LIGHT-UPDATE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-light-update".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 30.
 01 WS-FOLDER              PIC X(80) VALUE "Glow".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 4.
 01 WS-NAME                PIC X(64) VALUE "Glow".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-REASON              PIC X(40) VALUE Z"cobolcraft.disconnect.host_closed".
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-N                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-AIR                 BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 3 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-FX                  FLOAT-SHORT.
 01 WS-FY                  FLOAT-SHORT.
 01 WS-FZ                  FLOAT-SHORT.
 01 WS-FB                  FLOAT-SHORT.
 01 WS-FU                  FLOAT-SHORT.
 01 WS-FV                  FLOAT-SHORT.
 01 WS-FS                  FLOAT-SHORT.
 01 WS-FR                  FLOAT-SHORT.
 01 WS-FG                  FLOAT-SHORT.
 01 WS-FBL                 FLOAT-SHORT.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0067 light update: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The glowstone on the ground (the air cell over the grass at y -61), three cells from the player.
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X) + 3
     MOVE -60 TO WS-BY
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z) + 3
     COMPUTE WS-X = WS-BX - 1
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-BY WS-BZ WS-AIR WS-SKY WS-BLOCK
     MOVE "acceptance CC-0067 light update: Given no light source, the cell beside the place has block light 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE WS-BX TO WS-E(1)
     MOVE WS-BY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "setblock " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " minecraft:glowstone"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 3 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N

     CALL "WORLD-CELL" USING CLIENT-STATE WS-BX WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE "acceptance CC-0067 light update: When the console places a glowstone Then the client's replica holds the block" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-STATE NOT = WS-AIR
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-X = WS-BX - 1
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE "acceptance CC-0067 light update: Then the cell west of the glowstone has block light 14 in the replica" TO TL-CASE
     MOVE 14 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-Y = WS-BY + 1
     CALL "WORLD-CELL" USING CLIENT-STATE WS-BX WS-Y WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE "acceptance CC-0067 light update: Then the cell over the glowstone has block light 14 in the replica" TO TL-CASE
     MOVE 14 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-Z = WS-BZ - 2
     CALL "WORLD-CELL" USING CLIENT-STATE WS-BX WS-BY WS-Z WS-STATE WS-SKY WS-BLOCK
     MOVE "acceptance CC-0067 light update: Then the cell two cells north of the glowstone has block light 13 in the replica" TO TL-CASE
     MOVE 13 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The mesh of the ground beside it (the top face of the grass west of the glowstone, section 1 of its chunk): a lit vertex whose block
*>   light part (the brightness modulo 256: level x 16) is the smooth value of cells of block light 12 to 14.
     COMPUTE WS-X = WS-BX - 1
     COMPUTE WS-CX = (WS-X - FUNCTION MOD(WS-X, 16)) / 16
     COMPUTE WS-CZ = (WS-BZ - FUNCTION MOD(WS-BZ, 16)) / 16
     CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-ROW
     COMPUTE WS-FX = FUNCTION MOD(WS-X, 16) + 0.5
     MOVE 4 TO WS-FY
     COMPUTE WS-FZ = FUNCTION MOD(WS-BZ, 16) + 0.5
     CALL "TEST-MESH-VERTEX" USING WR-OP-ADDR(WS-ROW, 1) WR-OP-COUNT(WS-ROW, 1) WS-FX WS-FY WS-FZ WS-FOUND WS-FB WS-FU WS-FV WS-FS
         WS-FR WS-FG WS-FBL
     MOVE "acceptance CC-0067 light update: Then the ground beside the glowstone is meshed again with block light of 12 or more" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     COMPUTE WS-N = WS-FB
     IF WS-FOUND = 1 AND WR-DIRTY(WS-ROW, 1) = 0 AND FUNCTION MOD(WS-N, 256) >= 192
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The world saved, left and opened again (its chunks now come from the region files): a second glowstone, four cells from the first.
     CALL "SP-QUIT" USING CLIENT-STATE
     MOVE 5 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "acceptance CC-0067 light update: Given the world is saved, left and opened again" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-X = WS-BX - 1
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE "acceptance CC-0067 light update: Then the saved glowstone still gives block light 14 to the cell west of it" TO TL-CASE
     MOVE 14 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-BX = WS-BX - 6
     MOVE WS-BX TO WS-E(1)
     MOVE LOW-VALUES TO WS-LINE
     STRING "setblock " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " minecraft:glowstone"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 3 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     COMPUTE WS-X = WS-BX - 1
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
     MOVE "acceptance CC-0067 light update: When a glowstone is placed in the reopened world Then the cell west of it has block light 14" TO TL-CASE
     MOVE 14 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.
 END PROGRAM ACC-CC0067-LIGHT-UPDATE.
 COPY CLTEST.
