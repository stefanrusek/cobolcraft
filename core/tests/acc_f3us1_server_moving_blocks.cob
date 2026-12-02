*> Acceptance test, scenario US1-18, server (specs/003-vanilla-movement tasks T264; docs/protocol/59 section 10.5 with its worked
*> examples, 30 part 3 sections 7.2, 7.6 and 8, 31 part 1 sections 13.2 and 13.5, 53 section 10.3 rule 7; data-model section 7):
*> a live piston's tick changes a player's server velocity and leaves the accepted position; an opened shulker box is ticked,
*> tells its neighbours and pushes a player's server motion; a Move Player whose box meets only what the last accepted box met
*> is accepted and one that walks into a block, a moving one included, is refused; the chunk data lists a moving piston's
*> block entity. Other entities are pushed as before (contract_moving_blocks_core, case E). Needs the generated packs. A moving
*> block made by the tick of its block event has had its first tick in that CORE-TICK (progress 0.5): the tick the cases run
*> directly (PST-MBE-TICK, BE-SHULKER-RUN) is the next one, without the player's own movement tick after it.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-F3US1-SERVER-MOVING-BLOCKS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY CBLOCKS.
 COPY CITEMS.
 01 WS-SKIP                BINARY-LONG.
 01 WS-WORLD-FOLDER        PIC X(64) VALUE "build/f3-moving-acc-world".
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
 COPY PLMOTION.
 01 WS-P-NOW               FLOAT-LONG.
 01 WS-MOVE-ID             BINARY-LONG VALUE 30.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 01 WS-PITCH               FLOAT-SHORT VALUE 0.
 01 WS-MFLAGS              BINARY-LONG VALUE 1.
 01 WS-TP                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG VALUE 0.
 01 WS-CZ                  BINARY-LONG VALUE 0.
 01 WS-BCOUNT              BINARY-LONG.
 01 WS-HEADS.
    05 WS-HEAD             BINARY-LONG OCCURS 320 TIMES.
 01 WS-DATA                PIC X(65536).
 01 WS-OFFSET              BINARY-LONG.
 01 WS-HITS                BINARY-LONG.
 01 WS-POWERED             BINARY-LONG.
 01 WS-OBSERVER            BINARY-LONG.
 01 WS-OBSERVER-ON         BINARY-LONG.
 01 WS-SEEN-ON             BINARY-LONG.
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
         MOVE "acceptance US1-18 server: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     MOVE DIM-STANDARD-OVERWORLD TO WS-DIM
     CALL "TEST-JOIN" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
     MOVE 0 TO PL-MODE(WS-ROW)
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

*>   A. Worked 59 10.5 "piston push over soul sand" on the server velocity: a stone pushed east at z 1 (its moving block in
*>   cell (3, 101, 1), at progress 0.5 in x 2.5 to 3.5), the player's box touching its front face on a soul sand floor.
     MOVE 1 TO WS-Z
     PERFORM START-PISTON
     MOVE "acceptance US1-18 server: setup: after the tick of the block event the moving block is at progress 0.5" TO WS-CASE
     MOVE 5000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = BE-PROGRESS(WS-BE) * 10000
     PERFORM ASSERT-N
     MOVE 100 TO WS-Y
     MOVE "soul_sand" TO WS-K
     MOVE 3 TO WS-X PERFORM PUT-DEF
     MOVE 4 TO WS-X PERFORM PUT-DEF
     MOVE 3.8 TO PL-X(WS-ROW)
     MOVE 100.875 TO PL-Y(WS-ROW)
     MOVE 1.5 TO PL-Z(WS-ROW)
     PERFORM REST-MOTION
     MOVE 0.0273809 TO PM-VZ(WS-ROW)
     CALL "PST-MBE-TICK" USING WS-BE
     MOVE "acceptance US1-18 server: given a piston's tick pushes the player over soul sand then the server velocity z is 0.0273809 x 0.4 = 0.0109524 (59 10.5)" TO WS-CASE
     MOVE 109524 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VZ(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that push then the server's move was 0.51 east" TO WS-CASE
     MOVE 5100000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-MOVE-X(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that push then the server's onGround is false" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     MOVE PM-ON-GROUND(WS-ROW) TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that push then the accepted position is unchanged (x 3.8)" TO WS-CASE
     MOVE 38000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that push then the motion record is at the accepted position again" TO WS-CASE
     MOVE 38000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-X(WS-ROW) * 10000
     PERFORM ASSERT-N

*>   B. A pending stuck multiplier is dropped without scaling and the velocity zeroed (59 10.5).
     MOVE 3 TO WS-Z
     PERFORM START-PISTON
     MOVE 3.8 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     MOVE 3.5 TO PL-Z(WS-ROW)
     PERFORM REST-MOTION
     MOVE 0.1 TO PM-VX(WS-ROW)
     MOVE 0.3 TO PM-VZ(WS-ROW)
     MOVE 0.25 TO PM-STUCK-X(WS-ROW) PM-STUCK-Z(WS-ROW)
     MOVE 0.05 TO PM-STUCK-Y(WS-ROW)
     CALL "PST-MBE-TICK" USING WS-BE
     MOVE "acceptance US1-18 server: given a pending stuck multiplier when a piston pushes then the push is not scaled (0.51)" TO WS-CASE
     MOVE 5100000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-MOVE-X(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given a pending stuck multiplier then the server velocity is (0, 0, 0)" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = (FUNCTION ABS(PM-VX(WS-ROW)) + FUNCTION ABS(PM-VY(WS-ROW)) + FUNCTION ABS(PM-VZ(WS-ROW))) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given a pending stuck multiplier then it is consumed" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = (PM-STUCK-X(WS-ROW) + PM-STUCK-Y(WS-ROW) + PM-STUCK-Z(WS-ROW)) * 10000000
     PERFORM ASSERT-N

*>   C. The collision response: a fence post (x 4.375 to 4.625) 0.275 east of the pushed box stops the push; vx becomes 0.
     MOVE 5 TO WS-Z
     PERFORM START-PISTON
     MOVE 4 TO WS-X MOVE 101 TO WS-Y
     MOVE "oak_fence" TO WS-K PERFORM PUT-DEF
     MOVE 3.8 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     MOVE 5.5 TO PL-Z(WS-ROW)
     PERFORM REST-MOTION
     MOVE 0.2 TO PM-VX(WS-ROW)
     CALL "PST-MBE-TICK" USING WS-BE
     MOVE "acceptance US1-18 server: given a fence post 0.275 east when a piston pushes then the server's move is 0.275" TO WS-CASE
     MOVE 2750000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-MOVE-X(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that collision then the server velocity x is 0 (the collision response)" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VX(WS-ROW) * 10000000
     PERFORM ASSERT-N

*>   D. Worked "slime piston upward": the piston at (12, 101, 2) faces up, the slime block above it; after the event's tick
*>   the slime's moving block is in cell (12, 103, 2) at y 102.5 to 103.5; the player stands on it.
     MOVE 12 TO WS-X MOVE 102 TO WS-Y MOVE 2 TO WS-Z
     MOVE "slime_block" TO WS-K PERFORM PUT-DEF
     MOVE 101 TO WS-Y MOVE 0 TO WS-KIND MOVE 1 TO WS-FACE-N
     CALL "TEST-PISTON-POWER" USING WS-DIM WS-X WS-Y WS-Z WS-KIND WS-FACE-N WS-PLACED
     MOVE 1 TO WS-TICKS PERFORM RUN-TICKS
     MOVE 103 TO WS-Y
     CALL "BE-FIND" USING WS-DIM WS-X WS-Y WS-Z WS-BE
     MOVE 12.5 TO PL-X(WS-ROW)
     MOVE 103.5 TO PL-Y(WS-ROW)
     MOVE 2.5 TO PL-Z(WS-ROW)
     PERFORM REST-MOTION
     MOVE 0.1178591 TO PM-VZ(WS-ROW)
     CALL "PST-MBE-TICK" USING WS-BE
     MOVE "acceptance US1-18 server: given a slime block moving up under the player then the server velocity y is 1.0 (59 10.5)" TO WS-CASE
     MOVE 10000000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VY(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that slime launch then the server's move was 0.51 up" TO WS-CASE
     MOVE 5100000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-MOVE-Y(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that slime launch then the server velocity z stays 0.1178591" TO WS-CASE
     MOVE 1178591 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VZ(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that slime launch then the accepted position is unchanged (y 103.5)" TO WS-CASE
     MOVE 1035000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N

*>   E. The chunk data lists a moving piston's block entity (gap S18; 30 part 3 section 7.6): a fresh extension at z 7.
     MOVE 7 TO WS-Z
     PERFORM START-PISTON
     CALL "BE-CHUNK-PACKET" USING WS-DIM WS-CX WS-CZ WS-BCOUNT WS-HEADS WS-DATA
     MOVE 0 TO WS-FOUND WS-OFFSET WS-HITS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-BCOUNT
         IF WS-HEAD(WS-I * 5 - 4) = 3 AND WS-HEAD(WS-I * 5 - 3) = 101 AND WS-HEAD(WS-I * 5 - 2) = 7 AND WS-HEAD(WS-I * 5 - 1) = 11
             MOVE 1 TO WS-FOUND
             IF WS-HEAD(WS-I * 5) > 0
                 INSPECT WS-DATA(WS-OFFSET + 1:WS-HEAD(WS-I * 5)) TALLYING WS-HITS FOR ALL "blockState" ALL "progress" ALL "extending"
             END-IF
         END-IF
         ADD WS-HEAD(WS-I * 5) TO WS-OFFSET
     END-PERFORM
     MOVE "acceptance US1-18 server: given a moving piston in a chunk then the chunk data lists its block entity (type 11) at its cell (gap S18)" TO WS-CASE
     MOVE 1 TO WS-EXP-N
     MOVE WS-FOUND TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that entry then its tag names blockState, progress and extending (30-3 7.6)" TO WS-CASE
     MOVE 3 TO WS-EXP-N
     MOVE WS-HITS TO WS-OBS-N
     PERFORM ASSERT-N

*>   F. Move Player against a moving block (53 section 10.3 rule 7): the stone's moving block of z 7 is in x 2.5 to 3.5. A
*>   box that already met it may move on inside it; a box that did not meet it may not walk into it.
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE
     MOVE 3.4 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     MOVE 7.5 TO PL-Z(WS-ROW)
     MOVE CN-TELEPORT-ID(WS-ALICE) TO WS-TP
     MOVE 3.5 TO WS-FX
     MOVE 101 TO WS-FY
     MOVE 7.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE "acceptance US1-18 server: given a box that meets a moving block when it moves on inside it then the move is accepted (x 3.5)" TO WS-CASE
     MOVE 35000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that accepted move then no Player Position was answered" TO WS-CASE
     MOVE WS-TP TO WS-EXP-N
     MOVE CN-TELEPORT-ID(WS-ALICE) TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE 4.2 TO PL-X(WS-ROW)
     MOVE 3.7 TO WS-FX
     PERFORM SEND-MOVE
     MOVE "acceptance US1-18 server: given a box that did not meet the moving block when it walks into it then the move is refused (x 4.2)" TO WS-CASE
     MOVE 42000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that refused move then one Player Position was answered" TO WS-CASE
     COMPUTE WS-EXP-N = WS-TP + 1
     MOVE CN-TELEPORT-ID(WS-ALICE) TO WS-OBS-N
     PERFORM ASSERT-N
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE

*>   G. A Player already inside a block may move within it; one outside may not walk into it.
     MOVE 12 TO WS-TICKS PERFORM RUN-TICKS
     MOVE 8.5 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     MOVE 12.5 TO PL-Z(WS-ROW)
     MOVE 8 TO WS-X MOVE 101 TO WS-Y MOVE 12 TO WS-Z
     MOVE "stone" TO WS-K PERFORM PUT-DEF
     MOVE CN-TELEPORT-ID(WS-ALICE) TO WS-TP
     MOVE 8.6 TO WS-FX
     MOVE 12.5 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE "acceptance US1-18 server: given a Player inside a block when it moves within it then the move is accepted (x 8.6)" TO WS-CASE
     MOVE 86000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-X(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE 13.9 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE "acceptance US1-18 server: given a Player inside a block when it leaves it then the move is accepted (z 13.9)" TO WS-CASE
     MOVE 139000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-Z(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given those two moves then no Player Position was answered" TO WS-CASE
     MOVE WS-TP TO WS-EXP-N
     MOVE CN-TELEPORT-ID(WS-ALICE) TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE 12.8 TO WS-FZ
     PERFORM SEND-MOVE
     MOVE "acceptance US1-18 server: given a Player outside a block when it walks into it then the move is refused (z 13.9)" TO WS-CASE
     MOVE 139000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-Z(WS-ROW) * 10000
     PERFORM ASSERT-N
     CALL "TEST-ACCEPT-TELEPORT" USING WS-ALICE

*>   H. A shulker box that is opened is ticked (31 part 1 section 13.2): the lid's progress, the status, the neighbour updates
*>   (an observer that faces the box sees them) and, after the close, the way back.
     MOVE 8.5 TO PL-X(WS-ROW)
     MOVE 101 TO PL-Y(WS-ROW)
     MOVE 5.5 TO PL-Z(WS-ROW)
     MOVE 9 TO WS-X MOVE 101 TO WS-Y MOVE 7 TO WS-Z
     MOVE "observer" TO WS-K
     MOVE "facing=west,powered=false" TO WS-PR
     CALL "PT-STATE" USING WS-K WS-PR WS-OBSERVER
     MOVE "facing=west,powered=true" TO WS-PR
     CALL "PT-STATE" USING WS-K WS-PR WS-OBSERVER-ON
     MOVE WS-OBSERVER TO WS-ST
     PERFORM PUT-ST
     MOVE 6 TO WS-TICKS PERFORM RUN-TICKS
     MOVE 8 TO WS-X
     MOVE 1 TO WS-FACE-N MOVE 1 TO WS-ACTION
     CALL "TEST-SHULKER-OPEN" USING WS-ALICE WS-DIM WS-X WS-Y WS-Z WS-FACE-N WS-ACTION WS-COUNT
     CALL "BE-FIND" USING WS-DIM WS-X WS-Y WS-Z WS-BE
     MOVE 1 TO WS-TICKS PERFORM RUN-TICKS
     MOVE "acceptance US1-18 server: given an opened shulker box when one tick runs then its lid progress is 0.1 (31-1 13.2)" TO WS-CASE
     MOVE 1000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = BE-PROGRESS(WS-BE) * 10000
     PERFORM ASSERT-N
     MOVE 0 TO WS-SEEN-ON
     PERFORM 6 TIMES
         MOVE 9 TO WS-X
         CALL "WORLD-GET-BLOCK" USING WS-DIM WS-X WS-Y WS-Z WS-ST
         IF WS-ST = WS-OBSERVER-ON
             MOVE 1 TO WS-SEEN-ON
         END-IF
         MOVE 1 TO WS-TICKS PERFORM RUN-TICKS
     END-PERFORM
     MOVE "acceptance US1-18 server: given the first opening tick then the neighbours are told (the observer facing the box fires)" TO WS-CASE
     MOVE 1 TO WS-EXP-N
     MOVE WS-SEEN-ON TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE 3 TO WS-TICKS PERFORM RUN-TICKS
     MOVE "acceptance US1-18 server: given ten ticks then the lid is opened (status 2)" TO WS-CASE
     MOVE 2 TO WS-EXP-N
     MOVE BE-STATUS(WS-BE) TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given ten ticks then the lid progress is 1" TO WS-CASE
     MOVE 10000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = BE-PROGRESS(WS-BE) * 10000
     PERFORM ASSERT-N
     MOVE 0 TO WS-ACTION
     MOVE 8 TO WS-X
     CALL "TEST-SHULKER-OPEN" USING WS-ALICE WS-DIM WS-X WS-Y WS-Z WS-FACE-N WS-ACTION WS-COUNT
     MOVE 1 TO WS-TICKS PERFORM RUN-TICKS
     MOVE "acceptance US1-18 server: given the box is closed when one tick runs then its lid progress is 0.9 (status closing)" TO WS-CASE
     MOVE 39000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = BE-STATUS(WS-BE) * 10000 + BE-PROGRESS(WS-BE) * 10000
     PERFORM ASSERT-N
     MOVE 9 TO WS-TICKS PERFORM RUN-TICKS
     MOVE "acceptance US1-18 server: given ten closing ticks then the lid is closed at progress 0" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = BE-STATUS(WS-BE) * 10000 + BE-PROGRESS(WS-BE) * 10000
     PERFORM ASSERT-N

*>   I. The opening lid pushes a player's server motion (31 part 1 section 13.5; 59 10.5 worked "shulker lid"): a second box at
*>   (11, 101, 7), the player put on top of it, the lid's ticks run directly.
     MOVE 11 TO WS-X
     MOVE 1 TO WS-ACTION
     CALL "TEST-SHULKER-OPEN" USING WS-ALICE WS-DIM WS-X WS-Y WS-Z WS-FACE-N WS-ACTION WS-COUNT
     CALL "BE-FIND" USING WS-DIM WS-X WS-Y WS-Z WS-BE
     MOVE 11.5 TO PL-X(WS-ROW)
     MOVE 102 TO PL-Y(WS-ROW)
     MOVE 7.5 TO PL-Z(WS-ROW)
     PERFORM REST-MOTION
     MOVE 0.05 TO PM-VZ(WS-ROW)
     CALL "BE-SHULKER-RUN" USING WS-BE
     MOVE "acceptance US1-18 server: given a player on an opening lid when its first tick runs then the server's move is 0.11 up" TO WS-CASE
     MOVE 1100000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-MOVE-Y(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that lid push then the server velocity is unchanged (z 0.05)" TO WS-CASE
     MOVE 500000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-VZ(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that lid push then the server's onGround is false" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     MOVE PM-ON-GROUND(WS-ROW) TO WS-OBS-N
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given that lid push then the accepted position is unchanged (y 102)" TO WS-CASE
     MOVE 1020000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PL-Y(WS-ROW) * 10000
     PERFORM ASSERT-N
     MOVE 0.25 TO PM-STUCK-X(WS-ROW) PM-STUCK-Z(WS-ROW)
     MOVE 0.05 TO PM-STUCK-Y(WS-ROW)
     MOVE 102.1 TO PL-Y(WS-ROW)
     CALL "BE-SHULKER-RUN" USING WS-BE
     MOVE "acceptance US1-18 server: given a pending cobweb multiplier when the lid pushes then the move is 0.0055 up" TO WS-CASE
     MOVE 55000 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = PM-MOVE-Y(WS-ROW) * 10000000
     PERFORM ASSERT-N
     MOVE "acceptance US1-18 server: given a pending cobweb multiplier then the server velocity is (0, 0, 0)" TO WS-CASE
     MOVE 0 TO WS-EXP-N
     COMPUTE WS-OBS-N ROUNDED = (FUNCTION ABS(PM-VX(WS-ROW)) + FUNCTION ABS(PM-VY(WS-ROW)) + FUNCTION ABS(PM-VZ(WS-ROW))) * 10000000
     PERFORM ASSERT-N
     STOP RUN.

*> A piston at (1, 101, WS-Z) facing east pushes a stone at (2, 101, WS-Z); one CORE-TICK runs its block event; WS-BE is the
*> block entity of the stone's moving block in cell (3, 101, WS-Z).
 START-PISTON.
     MOVE 101 TO WS-Y
     MOVE 2 TO WS-X MOVE "stone" TO WS-K PERFORM PUT-DEF
     MOVE 1 TO WS-X MOVE 0 TO WS-KIND MOVE 5 TO WS-FACE-N
     CALL "TEST-PISTON-POWER" USING WS-DIM WS-X WS-Y WS-Z WS-KIND WS-FACE-N WS-PLACED
     MOVE 1 TO WS-TICKS PERFORM RUN-TICKS
     MOVE 3 TO WS-X
     CALL "BE-FIND" USING WS-DIM WS-X WS-Y WS-Z WS-BE.

*> The server motion of a resting player on the ground: velocity (0, -0.0784, 0), no stuck multiplier.
 REST-MOTION.
     MOVE 0 TO PM-VX(WS-ROW) PM-VZ(WS-ROW) PM-STUCK-X(WS-ROW) PM-STUCK-Y(WS-ROW) PM-STUCK-Z(WS-ROW)
     MOVE -0.0784 TO PM-VY(WS-ROW)
     MOVE 1 TO PM-ON-GROUND(WS-ROW)
     MOVE 0 TO PM-PISTON-X(WS-ROW) PM-PISTON-Y(WS-ROW) PM-PISTON-Z(WS-ROW).

 SEND-MOVE.
     CALL "TEST-MOVE" USING WS-ALICE WS-MOVE-ID WS-FX WS-FY WS-FZ WS-YAW WS-PITCH WS-MFLAGS.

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

 END PROGRAM ACC-F3US1-SERVER-MOVING-BLOCKS.

 COPY NOSPAWN.
 COPY CORETEST.
 COPY PORTALTEST.

 COPY COREMOVE.
