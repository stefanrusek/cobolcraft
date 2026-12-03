*> Acceptance test of CC-0170 (the render distance setting is the view distance of a hosted world). A real hosted superflat world of the standard
*> content set (the generated vanilla data, CC_GENERATED_DIR) with the host settings a started client has (SP-DEFAULTS), joined over the memory
*> connection. docs/design/world-types.md section 11.1: the view distance of the integrated server is the larger of 2 and the host's render distance;
*> docs/protocol/12 section 3.3: rdEnd = render distance x 16, rdStart = rdEnd - clamp(rdEnd / 10, 4, 64).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0170-RENDER-DISTANCE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0170".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Distance".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 8.
 01 WS-NAME                PIC X(64) VALUE "Distance".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 8.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-REASON              PIC X(40) VALUE Z"cobolcraft.disconnect.host_closed".
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-OPT-NAME            PIC X(40) VALUE "renderDistance".
 01 WS-OPT-VALUE           PIC X(4096).
 01 WS-OPT-LENGTH          BINARY-LONG.
 01 WS-OPT-OK              BINARY-LONG.
 01 WS-DISTANCE            BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-T                   BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-HELD                BINARY-LONG.
 01 WS-PREV                BINARY-LONG.
 01 WS-N                   BINARY-LONG VALUE 100.
 01 WS-FAR                 BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-PCX                 BINARY-LONG.
 01 WS-PCZ                 BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
*>   the host settings of a started client, not the test helper's
     CALL "SP-DEFAULTS" USING CLIENT-STATE
     MOVE SP-SETTINGS TO CORE-SETTINGS
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE CORE-SETTINGS TO SP-SETTINGS
     MOVE 0 TO SP-PROCESS-PREF
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     MOVE "N" TO TL-MODE

*>   The view distance a hosted world gets from the setting (SP-VIEW-DISTANCE): the setting, at most what the replica holds
*>   (CL-MAX-CHUNKS 1089 rows = the 33 x 33 chunks of distance 16).
     MOVE "32" TO WS-OPT-VALUE
     MOVE 2 TO WS-OPT-LENGTH
     PERFORM SET-DISTANCE
     MOVE "acceptance CC-0170 distance: Given the render distance setting 32 When a world is hosted Then its view distance is 16, the chunks the client holds" TO TL-CASE
     MOVE 16 TO TL-EXPECTED-N
     PERFORM CHECK-DISTANCE
     MOVE "17" TO WS-OPT-VALUE
     PERFORM SET-DISTANCE
     MOVE "acceptance CC-0170 distance: Given the render distance setting 17 When a world is hosted Then its view distance is 16" TO TL-CASE
     MOVE 16 TO TL-EXPECTED-N
     PERFORM CHECK-DISTANCE
     MOVE "16" TO WS-OPT-VALUE
     PERFORM SET-DISTANCE
     MOVE "acceptance CC-0170 distance: Given the render distance setting 16 When a world is hosted Then its view distance is 16" TO TL-CASE
     MOVE 16 TO TL-EXPECTED-N
     PERFORM CHECK-DISTANCE
     MOVE "2" TO WS-OPT-VALUE
     MOVE 1 TO WS-OPT-LENGTH
     PERFORM SET-DISTANCE
     MOVE "acceptance CC-0170 distance: Given the render distance setting 2 When a world is hosted Then its view distance is 2" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     PERFORM CHECK-DISTANCE

*>   A world hosted with the setting 5.
     MOVE "5" TO WS-OPT-VALUE
     MOVE 1 TO WS-OPT-LENGTH
     PERFORM SET-DISTANCE
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     MOVE "viewdist" TO SM-EDIT-SEED
     MOVE 8 TO SM-EDIT-SEED-LENGTH
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE "acceptance CC-0170 distance: Given the render distance setting 5 When I open a single-player world Then I am in it" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-JOINED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0170 distance: Then the world's view distance (Login) is 5" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     MOVE PL-VIEW-DISTANCE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   The chunks arrive over the following ticks: until the count stands still for 100 ticks.
     MOVE 0 TO WS-HELD
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 20
         CALL "TEST-TICKS" USING CLIENT-STATE WS-N
         MOVE WS-HELD TO WS-PREV
         PERFORM COUNT-HELD
         IF WS-HELD = WS-PREV
             MOVE 20 TO WS-T
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0170 distance: Then the world is loaded out to 5 chunks in every direction: 121 chunks (11 x 11)" TO TL-CASE
     MOVE 121 TO TL-EXPECTED-N
     MOVE WS-HELD TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0170 distance: Then the farthest chunk held is 5 chunks from mine" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     MOVE WS-FAR TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "RENDER-LIST-BUILD" USING CLIENT-STATE
     MOVE "acceptance CC-0170 distance: Then the render-distance fog ends at 80 blocks (5 x 16)" TO TL-CASE
     MOVE 80 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-FOG(13)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0170 distance: Then it starts at 72 blocks (80 - clamp(8, 4, 64))" TO TL-CASE
     MOVE 72 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = RL-FOG(12)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 SET-DISTANCE.
     CALL "OPTIONS-SET" USING CLIENT-STATE WS-OPT-NAME WS-OPT-VALUE WS-OPT-LENGTH WS-OPT-OK
     .

 CHECK-DISTANCE.
     MOVE 0 TO WS-DISTANCE
     CALL "SP-VIEW-DISTANCE" USING CLIENT-STATE WS-DISTANCE
     MOVE WS-DISTANCE TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     .

*> The chunks the replica holds and the largest chunk distance (per axis) of one of them from the player's chunk.
 COUNT-HELD.
     MOVE 0 TO WS-HELD WS-FAR
     COMPUTE WS-PCX = FUNCTION INTEGER(PL-X / 16)
     COMPUTE WS-PCZ = FUNCTION INTEGER(PL-Z / 16)
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > WR-COUNT
         IF WR-USED(WS-R) = 1
             ADD 1 TO WS-HELD
             COMPUTE WS-D = FUNCTION MAX(FUNCTION ABS(WR-CX(WS-R) - WS-PCX), FUNCTION ABS(WR-CZ(WS-R) - WS-PCZ))
             IF WS-D > WS-FAR
                 MOVE WS-D TO WS-FAR
             END-IF
         END-IF
     END-PERFORM
     .
 END PROGRAM ACC-CC0170-RENDER-DISTANCE.
 COPY CLTEST.
