*> Contract test (specs/003-vanilla-movement/contracts/moving-blocks.md sections 1 and 5, core side; T051): the live piston and shulker paths leave
*> block entities whose moving block records (CTMOVING.cpy, PLAYER-MOTION-RECORD of core/src/player-motion.cob) have the members the content
*> contract test states (docs/protocol/30-redstone-3-pistons.md sections 3.2, 6 and 7; 31-block-entities-1 section 13), and other entities
*> are pushed as before (the values of acc_wrapb_piston_push). Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOVING-BLOCKS-CORE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY CBLOCKS.
 COPY CITEMS.
 01 WS-SKIP                BINARY-LONG.
 01 WS-WORLD-FOLDER        PIC X(64) VALUE "build/f3-moving-core-world".
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-K                   PIC X(48).
 01 WS-PR                  PIC X(160).
 01 WS-ST                  BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 3.
 01 WS-BUDGET              BINARY-LONG VALUE 512.
 01 WS-RESULT              BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-CASE                PIC X(240).
 01 WS-ITEM                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-CLOUD               BINARY-LONG.
 01 WS-BARE                PIC X(48).
 01 WS-CODE                BINARY-LONG.
 01 WS-FACE-N              BINARY-LONG.
 01 WS-FLAG-N              BINARY-LONG.
 01 WS-TYPE-N              BINARY-LONG.
 01 WS-IX                  FLOAT-LONG.
 01 WS-IY                  FLOAT-LONG.
 01 WS-IZ                  FLOAT-LONG.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-ZERO2               FLOAT-LONG VALUE 0.
 01 WS-ZERO3               FLOAT-LONG VALUE 0.
 01 WS-IROW                BINARY-LONG.
 01 WS-PUSH-ROW             BINARY-LONG.
 01 WS-DELAY               BINARY-LONG VALUE 32767.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-PX                  FLOAT-LONG.
 01 WS-OBS-N               BINARY-DOUBLE SIGNED.
 01 WS-EXP-N               BINARY-DOUBLE SIGNED.
 01 WS-KIND                BINARY-LONG.
 01 WS-PLACED              BINARY-LONG.
 01 WS-BE                  BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-ACTION              BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-E                   PIC -(9)9.
 01 WS-WHAT                PIC X(48).
 01 WS-EXP                 PIC X(160).
 COPY BESTATE.
 COPY CTMOVING.
 COPY WORLDTPL.
 PROCEDURE DIVISION.
*>   A test of the world creation itself (or on a stand-in for it): it always generates its world, never a template (WORLDTPL.cpy).
     MOVE 1 TO WT-FRESH
     MOVE "T" TO TL-MODE
     CALL "PT-OPEN-IN" USING WS-SKIP WS-WORLD-FOLDER
     IF WS-SKIP = 1
         MOVE "N" TO TL-MODE
         MOVE "contract moving blocks core: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE DIM-STANDARD-OVERWORLD TO WS-DIM
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE 1 TO PL-MODE(WS-ROW)
     PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > 14
         PERFORM VARYING WS-X FROM 0 BY 1 UNTIL WS-X > 15
             MOVE 100 TO WS-Y
             MOVE "stone" TO WS-K
             PERFORM PUT-DEF
             PERFORM VARYING WS-Y FROM 101 BY 1 UNTIL WS-Y > 108
                 MOVE "air" TO WS-K
                 PERFORM PUT-DEF
             END-PERFORM
         END-PERFORM
     END-PERFORM
     MOVE 8.5 TO WS-PX
     MOVE WS-PX TO PL-X(WS-ROW)
     MOVE 101.0 TO PL-Y(WS-ROW)
     MOVE 5.5 TO PL-Z(WS-ROW)
     MOVE 10 TO WS-TICKS PERFORM RUN-TICKS
     MOVE "stone" TO WS-K PERFORM FIND-ITEM MOVE WS-ITEM TO WS-STONE
     MOVE 0 TO WS-CLOUD
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > ET-COUNT
         CALL "KEY-BARE" USING ET-KEY(WS-I) WS-BARE
         IF WS-BARE = "area_effect_cloud"
             COMPUTE WS-CLOUD = WS-I - 1
         END-IF
     END-PERFORM

*>   A. a live extend (30 part 3 sections 3.2 and 6): the piston at x 1 faces east, a stone at x 2. After the tick of the block event the stone's moving block is at x 3 and the head's at x 2.
     MOVE 1 TO WS-Z MOVE 101 TO WS-Y
     MOVE 2 TO WS-X MOVE "stone" TO WS-K PERFORM PUT-DEF
     MOVE 1 TO WS-X MOVE 0 TO WS-KIND MOVE 5 TO WS-FACE-N
     CALL "TEST-PISTON-POWER" USING WS-DIM WS-X WS-Y WS-Z WS-KIND WS-FACE-N WS-PLACED
     MOVE 1 TO WS-TICKS PERFORM RUN-TICKS
     MOVE 3 TO WS-X
     MOVE "contract moving blocks core: a live extend leaves the pushed stone's record (piston, the stone, facing east, extending, no source)" TO WS-CASE
     MOVE "found 1 kind 1 cell 3,101,1 state stone facing 5 extending 1 source 0 progress 1 status 0 count 0" TO WS-EXP
     PERFORM CHECK-RECORD
     MOVE 2 TO WS-X
     MOVE "contract moving blocks core: a live extend leaves the head's record (piston, the head, facing east, extending, source)" TO WS-CASE
     MOVE "found 1 kind 1 cell 2,101,1 state piston_head facing 5 extending 1 source 1 progress 1 status 0 count 0" TO WS-EXP
     PERFORM CHECK-RECORD

*>   B. a live contract: a sticky piston at x 1 pushes a stone to x 3; with the power gone the stone's moving block is at x 2 and the base's at x 1.
     MOVE 4 TO WS-Z MOVE 101 TO WS-Y
     MOVE 2 TO WS-X MOVE "stone" TO WS-K PERFORM PUT-DEF
     MOVE 1 TO WS-X MOVE 1 TO WS-KIND MOVE 5 TO WS-FACE-N
     CALL "TEST-PISTON-POWER" USING WS-DIM WS-X WS-Y WS-Z WS-KIND WS-FACE-N WS-PLACED
     PERFORM RUN-12
     MOVE 0 TO WS-X MOVE "air" TO WS-K PERFORM PUT-DEF
     MOVE 1 TO WS-TICKS PERFORM RUN-TICKS
     MOVE 2 TO WS-X
     MOVE "contract moving blocks core: a live contract leaves the pulled stone's record (piston, the stone, facing east, not extending, no source)" TO WS-CASE
     MOVE "found 1 kind 1 cell 2,101,4 state stone facing 5 extending 0 source 0 progress 1 status 0 count 0" TO WS-EXP
     PERFORM CHECK-RECORD
     MOVE 1 TO WS-X
     MOVE "contract moving blocks core: a live contract leaves the base's record (piston, the base, facing east, not extending, source)" TO WS-CASE
     MOVE "found 1 kind 1 cell 1,101,4 state sticky_piston facing 5 extending 0 source 1 progress 1 status 0 count 0" TO WS-EXP
     PERFORM CHECK-RECORD

*>   C. a live shulker box (31 part 1 section 13): opened by the Player, the lid's record has the box's state and facing, the opening status and the open count.
     MOVE 8 TO WS-X MOVE 101 TO WS-Y MOVE 7 TO WS-Z
     MOVE 1 TO WS-FACE-N MOVE 1 TO WS-ACTION
     CALL "TEST-SHULKER-OPEN" USING WS-ALICE WS-DIM WS-X WS-Y WS-Z WS-FACE-N WS-ACTION WS-COUNT
     MOVE 1 TO WS-TICKS PERFORM RUN-TICKS
     MOVE "contract moving blocks core: a live shulker box leaves the lid's record (shulker, the box, facing up, opening, open count 1)" TO WS-CASE
     MOVE "found 1 kind 2 cell 8,101,7 state shulker_box facing 1 extending 0 source 0 progress 1 status 1 count 1" TO WS-EXP
     PERFORM CHECK-RECORD
*>   The lid is ticked (31 part 1 section 13.2): after the one tick its record's progress is 0.1 and the previous progress 0.
     COMPUTE WS-OBS-N ROUNDED = MV-PROGRESS * 1000 + MV-PROGRESS-OLD * 1000000
     MOVE 100 TO WS-EXP-N
     MOVE "contract moving blocks core: a live shulker box is ticked: the lid's record has progress 0.1 after one tick, previous progress 0" TO WS-CASE
     PERFORM ASSERT-N
*>   The core's moving-block program of the world access (contracts/moving-blocks.md section 2) answers the record of a cell.
     CALL "PLAYER-MOTION-MOVING" USING WS-DIM WS-X WS-Y WS-Z MV-RECORD WS-FOUND
     COMPUTE WS-OBS-N = WS-FOUND * 10 + MV-KIND
     MOVE 12 TO WS-EXP-N
     MOVE "contract moving blocks core: the core's moving-block program answers the lid's record for the box's cell (found, kind 2)" TO WS-CASE
     PERFORM ASSERT-N
     MOVE 6 TO WS-X MOVE 1 TO WS-Z
     CALL "PLAYER-MOTION-MOVING" USING WS-DIM WS-X WS-Y WS-Z MV-RECORD WS-FOUND
     MOVE WS-FOUND TO WS-OBS-N
     MOVE 0 TO WS-EXP-N
     MOVE "contract moving blocks core: the core's moving-block program answers nothing for a cell without a block entity" TO WS-CASE
     PERFORM ASSERT-N
     MOVE 8 TO WS-X MOVE 7 TO WS-Z

*>   D. a block entity that is neither, and no block entity: no record.
     MOVE 12 TO WS-X MOVE 101 TO WS-Y MOVE 7 TO WS-Z
     MOVE "furnace" TO WS-K PERFORM PUT-DEF
     MOVE "contract moving blocks core: a furnace has no moving block record" TO WS-CASE
     MOVE "found 0 kind 0 cell 0,0,0 state air facing 0 extending 0 source 0 progress 1 status 0 count 0" TO WS-EXP
     PERFORM CHECK-RECORD
     MOVE 13 TO WS-X
     MOVE "contract moving blocks core: no block entity has no moving block record" TO WS-CASE
     PERFORM CHECK-RECORD
     MOVE 512 TO WS-BE
     CALL "PLAYER-MOTION-RECORD" USING WS-BE MV-RECORD WS-FOUND
     COMPUTE WS-OBS-N = WS-FOUND + BE-USED(WS-BE)
     MOVE 0 TO WS-EXP-N
     MOVE "contract moving blocks core: an unused block entity entry has no moving block record" TO WS-CASE
     PERFORM ASSERT-N

*>   E. other entities are pushed as before (the values of acc_wrapb_piston_push cases A and G): an item in the head's way ends at x 3.135, an area effect cloud stays at x 2.3.
     MOVE 10 TO WS-Z MOVE 101 TO WS-Y
     MOVE 1 TO WS-X MOVE 0 TO WS-KIND MOVE 5 TO WS-FACE-N
     CALL "TEST-PISTON-POWER" USING WS-DIM WS-X WS-Y WS-Z WS-KIND WS-FACE-N WS-PLACED
     MOVE 2.3 TO WS-IX MOVE 101.0 TO WS-IY MOVE 10.5 TO WS-IZ
     PERFORM SPAWN-ITEM
     PERFORM RUN-12
     COMPUTE WS-OBS-N = FUNCTION INTEGER(EN-X(WS-IROW) * 1000 + 0.5)
     MOVE 3135 TO WS-EXP-N
     MOVE "contract moving blocks core: the extending head pushes the item in its way to x 3.135 as before" TO WS-CASE
     PERFORM ASSERT-N
     MOVE 13 TO WS-Z
     CALL "ENTITY-ALLOC" USING WS-IROW
     MOVE WS-CLOUD TO EN-TYPE(WS-IROW)
     MOVE WS-DIM TO EN-DIM(WS-IROW)
     MOVE 2.3 TO EN-X(WS-IROW)
     MOVE 101.0 TO EN-Y(WS-IROW)
     MOVE 13.5 TO EN-Z(WS-IROW)
     CALL "TEST-PISTON-POWER" USING WS-DIM WS-X WS-Y WS-Z WS-KIND WS-FACE-N WS-PLACED
     PERFORM RUN-12
     COMPUTE WS-OBS-N = FUNCTION INTEGER(EN-X(WS-IROW) * 1000 + 0.5)
     MOVE 2300 TO WS-EXP-N
     MOVE "contract moving blocks core: an area effect cloud in the head's way stays at x 2.3 as before" TO WS-CASE
     PERFORM ASSERT-N
     MOVE 0 TO EN-USED(WS-IROW)
     STOP RUN.

 CHECK-RECORD.
*>   the record of the block entity at (WS-X, WS-Y, WS-Z); progress 1: the record's progress pair is the block entity's (or there is no record)
     CALL "BE-FIND" USING WS-DIM WS-X WS-Y WS-Z WS-BE
     CALL "PLAYER-MOTION-RECORD" USING WS-BE MV-RECORD WS-FOUND
     MOVE SPACES TO WS-WHAT
     CALL "KEY-BARE" USING CB-KEY(CB-S-BLOCK(MV-STATE + 1) + 1) WS-WHAT
     MOVE 1 TO WS-OBS-N
     IF WS-FOUND = 1
         IF MV-PROGRESS NOT = BE-PROGRESS(WS-BE) OR MV-PROGRESS-OLD NOT = BE-PROGRESS-OLD(WS-BE)
             MOVE 0 TO WS-OBS-N
         END-IF
     END-IF
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-P
     MOVE WS-FOUND TO WS-E
     STRING "found " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-KIND TO WS-E
     STRING " kind " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-X TO WS-E
     STRING " cell " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-Y TO WS-E
     STRING "," FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-Z TO WS-E
     STRING "," FUNCTION TRIM(WS-E) " state " FUNCTION TRIM(WS-WHAT) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-FACING TO WS-E
     STRING " facing " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-EXTENDING TO WS-E
     STRING " extending " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-SOURCE TO WS-E
     STRING " source " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE WS-OBS-N TO WS-E
     STRING " progress " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-STATUS TO WS-E
     STRING " status " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE MV-OPEN-COUNT TO WS-E
     STRING " count " FUNCTION TRIM(WS-E) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-P
     MOVE "T" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-EXP TO TL-EXPECTED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 RUN-12.
     MOVE 12 TO WS-TICKS
     PERFORM RUN-TICKS.

 SPAWN-ITEM.
*>   a stone item (pickup delay 32767) at (WS-IX, WS-IY, WS-IZ) with no motion; its row in WS-IROW
     CALL "GI-SPAWN" USING WS-DIM WS-IX WS-IY WS-IZ WS-ZERO WS-ZERO2 WS-ZERO3 WS-STONE WS-ONE WS-DELAY WS-IROW.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     MOVE WS-CASE TO TL-CASE
     MOVE WS-EXP-N TO TL-EXPECTED-N
     MOVE WS-OBS-N TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 MAKE-DEF.
     MOVE SPACES TO WS-PR
     CALL "PT-STATE" USING WS-K WS-PR WS-ST.

 PUT-DEF.
     PERFORM MAKE-DEF
     PERFORM PUT-ST.

 PUT-ST.
     CALL "LEVEL-SET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-ST WS-FLAGS WS-BUDGET WS-RESULT.

 RUN-TICKS.
     CALL "TEST-TICKS" USING WS-TICKS.

 FIND-ITEM.
     MOVE 0 TO WS-ITEM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > IT-COUNT
         IF IT-KEY(WS-I) = WS-K
             COMPUTE WS-ITEM = WS-I - 1
         END-IF
     END-PERFORM.

 END PROGRAM CONTRACT-MOVING-BLOCKS-CORE.

 COPY NOSPAWN.
 COPY CORETEST.
 COPY PORTALTEST.

 COPY COREMOVE.
