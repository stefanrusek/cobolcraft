*> Acceptance test (CC-0068: the engine's block light reaches the client's replica with the falloff of docs/protocol/32-light-engine.md 5.1). A real hosted superflat
*> world of the standard content set (the generated vanilla data, CC_GENERATED_DIR; the default preset: grass at y -61), joined over the memory connection. The console
*> places a glowstone (light 15) on the ground; the replica holds block light 14 down to 1 in the cells 1 to 14 steps away along the ground and 0 at 15.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0068-REPLICA-FALLOFF.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-light-falloff".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 31.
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
 01 WS-D                   PIC 99.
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
     MOVE "acceptance CC-0068 replica falloff: Given a superflat world of the standard content set is open" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The glowstone on the ground (the air cell over the grass at y -61), three cells from the player; the cells west of it along the ground.
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X) + 3
     MOVE -60 TO WS-BY
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z) + 3
     MOVE WS-BX TO WS-E(1)
     MOVE WS-BY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "setblock " FUNCTION TRIM(WS-E(1)) " " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) " minecraft:glowstone"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 3 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "T" TO TL-MODE
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-CX
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 15
         COMPUTE WS-X = WS-BX - WS-N
         CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-BY WS-BZ WS-STATE WS-SKY WS-BLOCK
         MOVE WS-BLOCK TO WS-D
         MOVE WS-D TO TL-OBSERVED(WS-CX:2)
         ADD 3 TO WS-CX
     END-PERFORM
     MOVE "acceptance CC-0068 32§5.1 replica falloff: When a glowstone is placed Then block light 1 to 15 cells west of it along the ground is 14 down to 0" TO TL-CASE
     MOVE "14 13 12 11 10 09 08 07 06 05 04 03 02 01 00" TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-CX
     PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > 15
         COMPUTE WS-Z = WS-BZ + WS-N
         CALL "WORLD-CELL" USING CLIENT-STATE WS-BX WS-BY WS-Z WS-STATE WS-SKY WS-BLOCK
         MOVE WS-BLOCK TO WS-D
         MOVE WS-D TO TL-OBSERVED(WS-CX:2)
         ADD 3 TO WS-CX
     END-PERFORM
     MOVE "acceptance CC-0068 32§5.1 replica falloff: Then block light 1 to 15 cells south of it along the ground is 14 down to 0" TO TL-CASE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-X = WS-BX - 5
     COMPUTE WS-Z = WS-BZ + 4
     CALL "WORLD-CELL" USING CLIENT-STATE WS-X WS-BY WS-Z WS-STATE WS-SKY WS-BLOCK
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0068 32§5.1 replica falloff: Then a cell 5 west and 4 south (9 steps) has block light 6" TO TL-CASE
     MOVE 6 TO TL-EXPECTED-N
     MOVE WS-BLOCK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0068 32§5.2 replica falloff: Then that cell under the open sky has sky light 15" TO TL-CASE
     MOVE 15 TO TL-EXPECTED-N
     MOVE WS-SKY TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.
 END PROGRAM ACC-CC0068-REPLICA-FALLOFF.
 COPY CLTEST.
