*> Acceptance test of CC-0126 (the render list's draw table holds a frame with more section draws than it has entries). A real hosted
*> superflat world of the standard content set (the generated vanilla data, CC_GENERATED_DIR), joined over the memory connection. The player
*> holds an iron sword and looks at the ground in the rain, a cow stands three blocks in front, the entity hitboxes are shown (F3+B). 400 more chunk rows with an opaque mesh in each
*> of their 24 sections (9600 section draws; RL-DRAW has CL-MAX-DRAWS = 8192 entries) lie in the player's chunk:
*> the frame is built in each lighting mode, and its draws after the section draws (entities, hitboxes, hand, UI and the others) must fit.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0126-DRAW-LIST-FULL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0126".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Draws".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 5.
 01 WS-NAME                PIC X(64) VALUE "Draws".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-REASON              PIC X(40) VALUE Z"cobolcraft.disconnect.host_closed".
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 3 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-REAL-ROWS           BINARY-LONG.
 01 WS-FIRST               BINARY-LONG.
 01 WS-SECTIONS            BINARY-LONG.
 01 WS-OTHERS              BINARY-LONG.
 01 WS-KEEP-MODE           BINARY-LONG.
 01 WS-OK                  BINARY-LONG OCCURS 3 TIMES.
 01 WS-AFTER               BINARY-LONG OCCURS 3 TIMES.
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
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE LOW-VALUES TO WS-LINE
     STRING "time set noon" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "give Alice minecraft:iron_sword" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     MOVE WS-BZ TO WS-E(3)
     MOVE LOW-VALUES TO WS-LINE
     STRING "tp Alice " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5 0 60"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     COMPUTE WS-E(3) = WS-BZ + 3
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:cow " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "weather rain" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 1 TO CL-HITBOXES
     MOVE 60 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0126 draw list: Given a superflat world is open in the rain, I hold an iron sword and look at the ground, a cow near, the hitboxes shown" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-JOINED * 10 + TG-HIT
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   400 more rows, every section with an opaque mesh of one quad, all in the player's chunk (in view). Only
*>   RENDER-LIST-BUILD runs while they are there; they are taken away before the next step of the client.
     MOVE WR-COUNT TO WS-REAL-ROWS
     COMPUTE WS-FIRST = WR-COUNT + 1
     ADD 400 TO WR-COUNT
     PERFORM VARYING WS-R FROM WS-FIRST BY 1 UNTIL WS-R > WR-COUNT
         MOVE 1 TO WR-USED(WS-R)
         MOVE 0 TO WR-RELEASE(WS-R)
         COMPUTE WR-CX(WS-R) = FUNCTION INTEGER(PL-X / 16)
         COMPUTE WR-CZ(WS-R) = FUNCTION INTEGER(PL-Z / 16)
         PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > CL-MAX-SECTIONS
             MOVE 0 TO WR-UPLOAD(WS-R, WS-S) WR-TR-COUNT(WS-R, WS-S)
             MOVE 6 TO WR-OP-COUNT(WS-R, WS-S)
         END-PERFORM
     END-PERFORM
     MOVE CL-LIGHT-MODE TO WS-KEEP-MODE
     PERFORM VARYING CL-LIGHT-MODE FROM 0 BY 1 UNTIL CL-LIGHT-MODE > 2
         CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
         PERFORM COUNT-DRAWS
         MOVE 0 TO WS-OK(CL-LIGHT-MODE + 1)
         IF RL-DRAW-COUNT <= CL-MAX-DRAWS AND WS-SECTIONS >= CL-MAX-DRAWS - 64
             MOVE 1 TO WS-OK(CL-LIGHT-MODE + 1)
         END-IF
         MOVE WS-OTHERS TO WS-AFTER(CL-LIGHT-MODE + 1)
         MOVE 0 TO RL-UPLOAD-COUNT
     END-PERFORM
     MOVE WS-KEEP-MODE TO CL-LIGHT-MODE
     PERFORM VARYING WS-R FROM WS-FIRST BY 1 UNTIL WS-R > WR-COUNT
         MOVE 0 TO WR-USED(WS-R)
         PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > CL-MAX-SECTIONS
             MOVE 0 TO WR-OP-COUNT(WS-R, WS-S)
         END-PERFORM
     END-PERFORM
     MOVE WS-REAL-ROWS TO WR-COUNT
     MOVE "acceptance CC-0126 draw list: When 9600 section meshes are in view Then in the beta, vanilla and vibrant modes the frame lists no more draws than the render list holds, the section draws filling it" TO TL-CASE
     MOVE 111 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-OK(1) * 100 + WS-OK(2) * 10 + WS-OK(3)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0126 draw list: Then each of those frames lists more than 7 draws that are no section's (entities, rain, highlight, hitboxes, hand, UI and the others)" TO TL-CASE
     MOVE 111 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
         IF WS-AFTER(WS-I) > 7
             COMPUTE TL-OBSERVED-N = TL-OBSERVED-N + 10 ** (3 - WS-I)
         END-IF
     END-PERFORM
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 COUNT-DRAWS.
*>   The frame's draws of section meshes, and its other draws from the first section draw on (the sky's draws come before).
     MOVE 0 TO WS-SECTIONS WS-OTHERS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-DRAW-COUNT OR WS-I > CL-MAX-DRAWS
         IF RL-D-SLOT(WS-I) >= MESH-SLOT-BASE AND RL-D-SLOT(WS-I) < MESH-SLOT-ENTITIES
             ADD 1 TO WS-SECTIONS
         ELSE
             IF WS-SECTIONS > 0
                 ADD 1 TO WS-OTHERS
             END-IF
         END-IF
     END-PERFORM.
 END PROGRAM ACC-CC0126-DRAW-LIST-FULL.
 COPY CLTEST.
