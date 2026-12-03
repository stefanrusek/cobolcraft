*> Acceptance test of CC-0125 (a bus error in SUBMIT-FRAME after the player was slain by a zombie). A real hosted superflat world of the
*> standard content set (the generated vanilla data, CC_GENERATED_DIR), joined over the memory connection, in the vibrant lighting mode. A
*> zombie is summoned next to the survival player at midnight and kills the player; frames are built while the death screen is open, and after
*> the respawn: no frame's render list may hold more mesh uploads than RL-UPLOAD has entries (CL-MAX-UPLOADS). The last two parts hold the
*> two frames that fill the list: rows to free behind new section meshes, and more new section meshes than the list holds.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0125-DEATH-FRAMES.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY COREAPI.
 COPY CCSHIM.
 COPY TESTLIB.
 01 WS-DIR                 PIC X(64) VALUE "build/client-test-cc0125".
 01 WS-DIR-LENGTH          BINARY-LONG VALUE 24.
 01 WS-FOLDER              PIC X(80) VALUE "Death".
 01 WS-FOLDER-LENGTH       BINARY-LONG VALUE 5.
 01 WS-NAME                PIC X(64) VALUE "Death".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-MODE                BINARY-LONG VALUE 1.
 01 WS-JOINED              BINARY-LONG.
 01 WS-REASON              PIC X(40) VALUE Z"cobolcraft.disconnect.host_closed".
 01 WS-SCREEN              BINARY-LONG VALUE SCR-CREATE-WORLD.
 01 WS-GEN                 PIC X(1024).
 01 WS-N                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-GY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-E                   PIC -(6)9 OCCURS 3 TIMES.
 01 WS-LINE                PIC X(257).
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-WAITED              BINARY-LONG.
 01 WS-FRAMES              BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-USED                BINARY-LONG.
 01 WS-PENDING             BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-MAX-UPLOADS         BINARY-LONG.
 01 WS-ACTION              BINARY-LONG VALUE ACT-RESPAWN.
 01 WS-CLICKED             BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-NO-EVENTS           PIC X(24).
 01 WS-FRAME-MS            BINARY-LONG VALUE 10.
 01 WS-SEVEN               BINARY-LONG VALUE 7.
 PROCEDURE DIVISION.
     CALL "TEST-SP-START" USING CLIENT-STATE WS-DIR WS-DIR-LENGTH
     MOVE SP-SETTINGS TO CORE-SETTINGS
     MOVE 1 TO CS-HOSTILE-MOBS
     MOVE 7 TO CS-VIEW-DISTANCE
     MOVE CORE-SETTINGS TO SP-SETTINGS
*>   the render distance setting 7: the view distance of the hosted world (CC-0170)
     CALL "TEST-RENDER-DISTANCE" USING CLIENT-STATE WS-SEVEN
     MOVE SPACES TO WS-GEN
     ACCEPT WS-GEN FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-GEN = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-GEN
     END-IF
     MOVE SPACES TO CL-GENERATED-DIR
     MOVE WS-GEN TO CL-GENERATED-DIR
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-GEN)) TO CL-GENERATED-DIR-LENGTH
     MOVE CC-LIGHT-VIBRANT TO CL-LIGHT-MODE
     CALL "SCREEN-OPEN" USING CLIENT-STATE WS-SCREEN
     MOVE CL-TYPE-SUPERFLAT TO SP-CREATE-TYPE
     CALL "SP-OPEN" USING CLIENT-STATE WS-FOLDER WS-FOLDER-LENGTH WS-NAME WS-NAME-LENGTH WS-MODE
     CALL "TEST-SP-JOIN" USING CLIENT-STATE WS-JOINED
     MOVE 40 TO WS-N
     CALL "TEST-TICKS" USING CLIENT-STATE WS-N
     MOVE "N" TO TL-MODE
     MOVE "acceptance CC-0125 death frames: Given a superflat world of the standard content set is open in the vibrant lighting mode" TO TL-CASE
     MOVE 12 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-JOINED * 10 + CL-LIGHT-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     COMPUTE WS-BX = FUNCTION INTEGER(PL-X)
     COMPUTE WS-GY = FUNCTION INTEGER(PL-Y + 0.5)
     COMPUTE WS-BZ = FUNCTION INTEGER(PL-Z)
     MOVE LOW-VALUES TO WS-LINE
     STRING "time set midnight" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamemode survival Alice" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE WS-BX TO WS-E(1)
     MOVE WS-GY TO WS-E(2)
     COMPUTE WS-E(3) = WS-BZ + 2
     MOVE LOW-VALUES TO WS-LINE
     STRING "summon minecraft:zombie " FUNCTION TRIM(WS-E(1)) ".5 " FUNCTION TRIM(WS-E(2)) " " FUNCTION TRIM(WS-E(3)) ".5"
         DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE 0 TO WS-BAD WS-FRAMES WS-MAX-UPLOADS

*>   The zombie attacks until the death screen opens.
     MOVE 0 TO WS-WAITED
     PERFORM UNTIL SM-SCREEN = SCR-DEATH OR WS-WAITED >= 1200
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         ADD 1 TO WS-WAITED
         PERFORM CHECK-UPLOADS
     END-PERFORM
     MOVE "acceptance CC-0125 death frames: When a zombie next to me kills me Then the death screen opens" TO TL-CASE
     MOVE SCR-DEATH TO TL-EXPECTED-N
     MOVE SM-SCREEN TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 100 TIMES
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         PERFORM CHECK-UPLOADS
     END-PERFORM
     MOVE "acceptance CC-0125 death frames: Then no frame up to 100 ticks after my death lists more mesh uploads than the render list holds, none with vertices and no address" TO TL-CASE
     PERFORM ASSERT-BOUND

*>   The respawn (Respawn empties the replica: every chunk row's mesh slots are to be freed while the chunks arrive again). The player is in
*>   creative mode from here, so that the zombie does not kill again.
     MOVE 0 TO WS-BAD WS-MAX-UPLOADS
     CALL "TEST-CLICK" USING CLIENT-STATE WS-ACTION WS-ZERO WS-CLICKED
     MOVE 0 TO WS-WAITED
     PERFORM UNTIL SM-SCREEN = SCR-WORLD OR WS-WAITED >= 100
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-FRAME-MS
         ADD 1 TO WS-WAITED
         PERFORM CHECK-UPLOADS
     END-PERFORM
     MOVE LOW-VALUES TO WS-LINE
     STRING "gamemode creative Alice" DELIMITED BY SIZE INTO WS-LINE
     CALL "CORE-CONSOLE" USING WS-LINE
     MOVE "acceptance CC-0125 death frames: When I respawn Then the world screen is back" TO TL-CASE
     MOVE SCR-WORLD TO TL-EXPECTED-N
     MOVE SM-SCREEN TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM 400 TIMES
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-FRAME-MS
         PERFORM CHECK-UPLOADS
     END-PERFORM
     MOVE "acceptance CC-0125 death frames: Then no frame of the 4 seconds after the respawn lists more mesh uploads than the render list holds" TO TL-CASE
     PERFORM ASSERT-BOUND
*>   The core sends the chunks again at a rate set by its real-clock budgets (CHUNKFEED CF-BUDGET-US, GENQUEUE GQ-MS-HUNDREDTHS), one to
*>   eight a tick: the wait is for the replica, not for a number of ticks (CC-0162). 200 rows: after the 84 that one frame frees (below) more
*>   than the 85 of the next case are left. 600 ticks at most; a replica that never gets there fails the case of the 85 rows.
     MOVE 0 TO WS-WAITED
     PERFORM COUNT-ROWS
     PERFORM UNTIL WS-USED >= 200 OR WS-WAITED >= 600
         CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
         ADD 1 TO WS-WAITED
         PERFORM CHECK-UPLOADS
         PERFORM COUNT-ROWS
     END-PERFORM
     MOVE "acceptance CC-0125 death frames: Then no frame while the chunks arrive again lists more mesh uploads than the render list holds" TO TL-CASE
     PERFORM ASSERT-BOUND

*>   The replica is emptied once more, as Respawn does (WORLD-CLEAR). The first frame frees the slots of as many rows as its list holds. Before
*>   the second, ten section meshes are new in the first row (what the mesher leaves when chunks arrive again while rows are still to be
*>   freed): the uploads of the frame are those ten sections' twenty, then the rows still to be freed.
     MOVE 0 TO WS-BAD WS-MAX-UPLOADS
     CALL "WORLD-CLEAR" USING CLIENT-STATE
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-FRAME-MS
     PERFORM CHECK-UPLOADS
     PERFORM COUNT-ROWS
     MOVE "acceptance CC-0125 death frames: Given the replica was emptied again and one frame freed rows, 85 or more rows are still to be freed" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-PENDING >= 85
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 10
         MOVE 1 TO WR-UPLOAD(1, WS-I)
     END-PERFORM
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-FRAME-MS
     PERFORM CHECK-UPLOADS
     MOVE "acceptance CC-0125 death frames: When ten section meshes are new before the rows to free Then the frame lists no more mesh uploads than the render list holds" TO TL-CASE
     PERFORM ASSERT-BOUND
     MOVE 0 TO WS-WAITED
     PERFORM COUNT-ROWS
     PERFORM UNTIL WS-PENDING = 0 OR WS-WAITED >= 20
         CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-FRAME-MS
         ADD 1 TO WS-WAITED
         PERFORM CHECK-UPLOADS
         PERFORM COUNT-ROWS
     END-PERFORM
     MOVE "acceptance CC-0125 death frames: Then within 20 more frames every row's slots are freed, no frame over what the render list holds" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-PENDING + WS-BAD
     IF WS-MAX-UPLOADS > CL-MAX-UPLOADS
         ADD 1000 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A frame with more new section meshes than its list holds (90 rows of 24 sections, two uploads each), in which every mesh the frame
*>   lists after the sections was uploaded the frame before (so each is uploaded again or freed): those uploads still fit.
     MOVE 0 TO WS-BAD WS-MAX-UPLOADS
     MOVE 1 TO RL-EN-UPLOADED RL-GL-UPLOADED RL-EP-UPLOADED RL-GI-UPLOADED RL-WG-UPLOADED RL-WX-UPLOADED RL-PT-UPLOADED RL-BO-UPLOADED
         RL-HL-UPLOADED RL-HB-UPLOADED RL-EB-UPLOADED RL-HAND-UPLOADED RL-HG-UPLOADED RL-HA-UPLOADED RL-HF-UPLOADED RL-PV-UPLOADED
         RL-IC-UPLOADED RL-GC-UPLOADED RL-UT-UPLOADED
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > 90
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CL-MAX-SECTIONS
             MOVE 1 TO WR-UPLOAD(WS-R, WS-I)
         END-PERFORM
     END-PERFORM
     CALL "TEST-EVENTS-MS" USING CLIENT-STATE WS-NO-EVENTS WS-ZERO WS-FRAME-MS
     PERFORM CHECK-UPLOADS
     MOVE "acceptance CC-0125 death frames: When 2160 section meshes are new in a frame that uploads every other mesh too Then it lists no more mesh uploads than the render list holds" TO TL-CASE
     PERFORM ASSERT-BOUND
     CALL "CORE-STOP" USING WS-REASON
     STOP RUN.

 ASSERT-BOUND.
*>   1 when no frame since the counters were cleared listed more uploads than CL-MAX-UPLOADS and none had vertices at no address.
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-MAX-UPLOADS <= CL-MAX-UPLOADS AND WS-BAD = 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 COUNT-ROWS.
     MOVE 0 TO WS-USED WS-PENDING
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > WR-COUNT
         ADD WR-USED(WS-R) TO WS-USED
         ADD WR-RELEASE(WS-R) TO WS-PENDING
     END-PERFORM.

 CHECK-UPLOADS.
*>   The frame's upload list, then what SUBMIT-FRAME does after the uploads (the list is empty for the next frame).
     ADD 1 TO WS-FRAMES
     IF RL-UPLOAD-COUNT > WS-MAX-UPLOADS
         MOVE RL-UPLOAD-COUNT TO WS-MAX-UPLOADS
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RL-UPLOAD-COUNT OR WS-I > CL-MAX-UPLOADS
         IF RL-U-COUNT(WS-I) > 0 AND RL-U-ADDR(WS-I) = NULL
             ADD 1 TO WS-BAD
         END-IF
     END-PERFORM
     MOVE 0 TO RL-UPLOAD-COUNT.
 END PROGRAM ACC-CC0125-DEATH-FRAMES.
 COPY CLTEST.
