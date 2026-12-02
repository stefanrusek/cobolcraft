*> Contract test, consumer side (core), of specs/003-vanilla-movement/contracts/movement-blocks.md: the server's movement check
*> (core/src/movement.cob MOVE-COLLIDES-BOX) gives for a scaffolding state the shape BSH-COLL-AT gives with the server's context
*> (feet height of the checked position, descending 0, no piston move). The check answers a hit, so each case compares the hit
*> with the overlap of the checked box and the shape BSH-COLL-AT answers, and with the answer of 51 section 3.8.5: a body above
*> the cell meets the stable shape, a body not under an unstable bottom cell meets the plate (0,0,0,16,2,16), any other body
*> nothing. The scaffolding cell is (6, 54, 8); the box is 0.7 wide and 1.75 high at the cell's centre.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOVEMENT-BLOCKS-CORE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY COREAPI.
 COPY CTBSCTX.
 01 WS-DIM                 BINARY-LONG VALUE 1.
 01 WS-BX                  BINARY-LONG VALUE 6.
 01 WS-BY                  BINARY-LONG VALUE 54.
 01 WS-BZ                  BINARY-LONG VALUE 8.
 01 WS-STATE               BINARY-LONG.
 01 WS-KEY                 PIC X(112) VALUE "scaffolding".
 01 WS-PAIRS               PIC X(160).
 01 WS-X                   FLOAT-LONG VALUE 6.5.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG VALUE 8.5.
 01 WS-HALF                FLOAT-LONG VALUE 0.35.
 01 WS-HEIGHT              FLOAT-LONG VALUE 1.75.
 01 WS-BOX.
    05 WS-B                FLOAT-LONG OCCURS 6 TIMES.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-HAS                 BINARY-LONG.
 01 WS-OVERLAP             BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-NAME                PIC X(60).
 01 WS-WANT                PIC X(60).
 01 WS-NAME-A               PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH          BINARY-LONG VALUE 5.
 01 WS-ALICE                BINARY-LONG.
 01 WS-ROW                  BINARY-LONG.
 01 WS-SET                  PIC X(16).
 01 WS-I                    BINARY-LONG.
 01 WS-E                    PIC 9.
 01 WS-POSE                 BINARY-LONG.
 01 WS-POSE-IDS             PIC X(7) VALUE "0123457".
 01 FILLER REDEFINES WS-POSE-IDS.
    05 WS-POSE-ID           PIC 9 OCCURS 7 TIMES.
 01 WS-P-HALF               FLOAT-LONG.
 01 WS-P-HEIGHT             FLOAT-LONG.
 01 WS-P-EYE                FLOAT-LONG.
 01 WS-W-HALF               FLOAT-LONG.
 01 WS-W-HEIGHT             FLOAT-LONG.
 01 WS-W-EYE                FLOAT-LONG.
 01 WS-CLIMB                BINARY-LONG.
 01 WS-TAG                  PIC X(112).
 01 WS-TKEY                 PIC X(40).
 01 WS-CX                   BINARY-LONG.
 01 WS-CY                   BINARY-LONG.
 01 WS-CZ                   BINARY-LONG.
 01 WS-FX                   FLOAT-LONG.
 01 WS-FY                   FLOAT-LONG.
 01 WS-FZ                   FLOAT-LONG.
 01 WS-BOOTS                BINARY-LONG.
 01 WS-OTHER-BOOTS          BINARY-LONG.
 01 WS-SLOT                 BINARY-LONG VALUE 36.
 01 WS-ONE                  BINARY-LONG VALUE 1.
 01 WS-ZERO                 BINARY-LONG VALUE 0.
 01 WS-ZERO-COUNT           BINARY-LONG VALUE 0.
 01 WS-ZERO-DAMAGE          BINARY-LONG VALUE 0.
 01 WS-NUM                  PIC -(6)9.
 01 WS-LAND-Y               FLOAT-LONG.
 01 WS-LAND-PACKET          BINARY-LONG VALUE 30.
 01 WS-LAND-YAW             FLOAT-SHORT VALUE 0.
 01 WS-LAND-PITCH           FLOAT-SHORT VALUE 0.
 01 WS-LAND-FLAGS           BINARY-LONG.
 COPY CITEMS.
 COPY CTBSHAPE.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE 0 TO CS-DEFAULT-MODE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-JOIN" USING WS-NAME-A WS-NAME-LENGTH WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW
*>   The pose boxes (T073, gap S3; 53 section 2.1, standin-content section 3): the server's box and eye height of every pose are
*>   those of PLAYER-POSE-BOX under both content sets.
     MOVE "cobolcraft set" TO WS-SET
     PERFORM POSE-CASES
     CALL "TEST-STANDARD-TABLES"
     MOVE "standard set" TO WS-SET
     PERFORM POSE-CASES
*>   The climbable test (T073, gap S4; 59 section 7.3): the one cell of the feet, answered by the BSH-CLIMB kind of its state. The
*>   tag-defined kinds come from the open set's tags: the test makes sure of the members it asserts and builds the tables again.
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "vine" TO WS-TKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-TKEY
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "scaffolding" TO WS-TKEY
     CALL "TEST-TAG-NEED" USING WS-TAG WS-TKEY
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE 6 TO WS-CX
     MOVE 8 TO WS-CZ
     MOVE 8.5 TO WS-FZ
     MOVE 53 TO WS-CY
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 6.5 TO WS-FX
     MOVE 54.0 TO WS-FY
     MOVE "contract movement blocks core: climbable test 59 7.3, a ladder in the feet cell: 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 53 TO WS-CY
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 6.5 TO WS-FX
     MOVE 54.0 TO WS-FY
     MOVE "contract movement blocks core: climbable test 59 7.3, a ladder in the head cell only: 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 53 TO WS-CY
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 5.9 TO WS-FX
     MOVE 54.0 TO WS-FY
     MOVE "contract movement blocks core: climbable test 59 7.3, a ladder in the next cell that the box overlaps: 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 53 TO WS-CY
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "scaffolding" TO WS-KEY
     MOVE "distance=0,bottom=false,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 6.5 TO WS-FX
     MOVE 54.5 TO WS-FY
     MOVE "contract movement blocks core: climbable test 59 7.3, scaffolding in the feet cell: 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 53 TO WS-CY
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "vine" TO WS-KEY
     MOVE "east=false,north=true,south=false,up=false,west=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 6.5 TO WS-FX
     MOVE 54.0 TO WS-FY
     MOVE "contract movement blocks core: climbable test 59 7.3, a block of the climbable tag in the feet cell: 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 53 TO WS-CY
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 53 TO WS-CY
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "oak_trapdoor" TO WS-KEY
     MOVE "facing=north,half=bottom,open=true,powered=false,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 6.5 TO WS-FX
     MOVE 54.2 TO WS-FY
     MOVE "contract movement blocks core: climbable test 59 7.3, open trapdoor facing north above a north-facing ladder: 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 53 TO WS-CY
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 53 TO WS-CY
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "oak_trapdoor" TO WS-KEY
     MOVE "facing=south,half=bottom,open=true,powered=false,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 6.5 TO WS-FX
     MOVE 54.2 TO WS-FY
     MOVE "contract movement blocks core: climbable test 59 7.3, open trapdoor facing south above a north-facing ladder: 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 53 TO WS-CY
     MOVE "stone" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 53 TO WS-CY
     MOVE "ladder" TO WS-KEY
     MOVE "facing=north,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "oak_trapdoor" TO WS-KEY
     MOVE "facing=north,half=bottom,open=false,powered=false,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 6.5 TO WS-FX
     MOVE 54.2 TO WS-FY
     MOVE "contract movement blocks core: climbable test 59 7.3, closed trapdoor above a ladder: 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
*>   The scaffolding cases below were written for a column with nothing under the cell (no chunk was loaded before the test
*>   joined a player): the cell under it is air.
     MOVE 53 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 54 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 55 TO WS-CY
     MOVE "air" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
*>   The collision context of the player (T073; data-model section 5): descending the sneak state, the snow walker the feet slot
*>   (container slot 36) holding leather boots, the fall distance the server fall distance (PLMOTION.cpy).
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > IT-COUNT
         IF IT-KEY(WS-I) = "leather_boots" OR IT-KEY(WS-I) = "minecraft:leather_boots"
             COMPUTE WS-BOOTS = WS-I - 1
         END-IF
         IF IT-KEY(WS-I) = "iron_boots" OR IT-KEY(WS-I) = "minecraft:iron_boots"
             COMPUTE WS-OTHER-BOOTS = WS-I - 1
         END-IF
     END-PERFORM
     MOVE 0 TO PL-SNEAKING(WS-ROW)
     MOVE 0 TO PM-FALL-DISTANCE(WS-ROW)
     CALL "MENU-PLAYER-SET-X" USING WS-ROW WS-SLOT WS-ZERO WS-ZERO-COUNT WS-ZERO-DAMAGE
     MOVE "not sneaking, no boots, no fall" TO WS-NAME
     MOVE "descending 0 walker 0 fall 0 noclip -1" TO WS-WANT
     PERFORM CONTEXT-CASE
     MOVE 1 TO PL-SNEAKING(WS-ROW)
     MOVE "sneaking" TO WS-NAME
     MOVE "descending 1 walker 0 fall 0 noclip -1" TO WS-WANT
     PERFORM CONTEXT-CASE
     MOVE 0 TO PL-SNEAKING(WS-ROW)
     CALL "MENU-PLAYER-SET-X" USING WS-ROW WS-SLOT WS-BOOTS WS-ONE WS-ZERO
     MOVE "leather boots in the feet slot" TO WS-NAME
     MOVE "descending 0 walker 1 fall 0 noclip -1" TO WS-WANT
     PERFORM CONTEXT-CASE
     CALL "MENU-PLAYER-SET-X" USING WS-ROW WS-SLOT WS-OTHER-BOOTS WS-ONE WS-ZERO
     MOVE "iron boots in the feet slot" TO WS-NAME
     MOVE "descending 0 walker 0 fall 0 noclip -1" TO WS-WANT
     PERFORM CONTEXT-CASE
     CALL "MENU-PLAYER-SET-X" USING WS-ROW WS-SLOT WS-ZERO WS-ZERO-COUNT WS-ZERO-DAMAGE
     MOVE 3 TO PM-FALL-DISTANCE(WS-ROW)
     MOVE "a fall of 3 blocks so far" TO WS-NAME
     MOVE "descending 0 walker 0 fall 3000 noclip -1" TO WS-WANT
     PERFORM CONTEXT-CASE
*>   The movement check with the player's context (59 section 10.6): powder snow in the cell (6, 54, 8), the position (6.5, 54.5, 8.5)
*>   inside it: with a fall of 3 blocks to that height the snow is the box 0.9 high, without a fall it is empty.
     MOVE 54 TO WS-CY
     MOVE "powder_snow" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 6.5 TO WS-FX
     MOVE 54.5 TO WS-FY
     MOVE 0 TO PL-POSE(WS-ROW)
     MOVE PL-Y(WS-ROW) TO WS-LAND-Y
     MOVE 54.5 TO PL-Y(WS-ROW)
     MOVE 3 TO PM-FALL-DISTANCE(WS-ROW)
     MOVE "contract movement blocks core: the check of a player 3 blocks into a fall meets the powder snow (59 10.6)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CHECK-CASE
     MOVE 0 TO PM-FALL-DISTANCE(WS-ROW)
     MOVE "contract movement blocks core: the check of a player without a fall does not meet the powder snow (59 10.6)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CHECK-CASE
     MOVE WS-LAND-Y TO PL-Y(WS-ROW)
     MOVE "air" TO WS-KEY
     PERFORM PLACE-AT
     MOVE "scaffolding" TO WS-KEY
     MOVE "distance=3,bottom=true,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE
     MOVE 54.0 TO WS-Y
     MOVE "unstable bottom cell, feet at its foot" TO WS-NAME
     MOVE "shape 1 overlap 1 check 1" TO WS-WANT
     PERFORM COMPARE
     MOVE 54.5 TO WS-Y
     MOVE "unstable bottom cell, feet above its plate" TO WS-NAME
     MOVE "shape 1 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     MOVE 53.5 TO WS-Y
     MOVE "unstable bottom cell, feet under the cell" TO WS-NAME
     MOVE "shape 0 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     MOVE 55.0 TO WS-Y
     MOVE "unstable bottom cell, feet on its top" TO WS-NAME
     MOVE "shape 1 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     MOVE "distance=0,bottom=false,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE
     MOVE 54.0 TO WS-Y
     MOVE "stable cell, feet at its foot" TO WS-NAME
     MOVE "shape 0 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
     MOVE 55.0 TO WS-Y
     MOVE "stable cell, feet on its top" TO WS-NAME
     MOVE "shape 1 overlap 0 check 0" TO WS-WANT
     PERFORM COMPARE
*>   The landing rule (T187; 59 section 12.4, contracts/block-movement.md section 3 BSH-FALL-ON): the server's fall step asks the
*>   block tables for the rule of the legacy cell. A fall of 10.0 (packets 5, 4.5 and 0.5 down after an upward packet) onto an
*>   upward dripstone tip in the cell (6, 70, 8) costs floor((10 + 2.5 + 0.000001 - 3) x 2) = 19; onto a hay bale floor(7.000001 x
*>   0.2f) = 1.
     MOVE 70 TO WS-CY
     MOVE "hay_block" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 71 TO WS-LAND-Y
     MOVE "contract movement blocks core: the landing rule of a hay bale: a fall of 10 costs 1 (59 12.4)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM LAND-CASE
     MOVE "pointed_dripstone" TO WS-KEY
     MOVE "thickness=tip,vertical_direction=up,waterlogged=false" TO WS-PAIRS
     PERFORM PLACE-AT
     MOVE 71 TO WS-LAND-Y
     MOVE 0 TO WS-HIT
     PERFORM UNTIL WS-HIT = 1 OR WS-LAND-Y < 70.01
         CALL "MOVE-SUPPORTED" USING WS-DIM WS-FX WS-LAND-Y WS-FZ WS-HIT
         IF WS-HIT = 0
             SUBTRACT 0.0625 FROM WS-LAND-Y
         END-IF
     END-PERFORM
     MOVE "contract movement blocks core: the landing rule of an upward dripstone tip: a fall of 10 costs 19 (59 12.4)" TO TL-CASE
     MOVE 19 TO TL-EXPECTED-N
     PERFORM LAND-CASE
     STOP RUN.

 LAND-CASE.
     MOVE 30 TO PL-HEALTH(WS-ROW)
     MOVE 0 TO PL-HURT-COOLDOWN(WS-ROW) PL-SNEAKING(WS-ROW) WS-LAND-FLAGS
     MOVE 6.5 TO WS-FX
     COMPUTE WS-FY = WS-LAND-Y + 9
     PERFORM LAND-MOVE
     COMPUTE WS-FY = WS-LAND-Y + 10
     PERFORM LAND-MOVE
     COMPUTE WS-FY = WS-LAND-Y + 5
     PERFORM LAND-MOVE
     COMPUTE WS-FY = WS-LAND-Y + 0.5
     PERFORM LAND-MOVE
     MOVE WS-LAND-Y TO WS-FY
     MOVE 1 TO WS-LAND-FLAGS
     PERFORM LAND-MOVE
     COMPUTE TL-OBSERVED-N ROUNDED = 30 - PL-HEALTH(WS-ROW)
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 LAND-MOVE.
     CALL "TEST-MOVE" USING WS-ALICE WS-LAND-PACKET WS-FX WS-FY WS-FZ WS-LAND-YAW WS-LAND-PITCH WS-LAND-FLAGS.

 PLACE.
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-BX WS-BY WS-BZ WS-STATE.

 COMPARE.
     MOVE WS-Y TO BSX-FEET-Y
     MOVE 0 TO BSX-FALL-DISTANCE BSX-DESCENDING BSX-SNOW-WALKER
     MOVE -1 TO BSX-NOCLIP
     CALL "BSH-COLL-AT" USING WS-STATE WS-BY BSX-CONTEXT WS-SHAPE
     MOVE 0 TO WS-HAS WS-OVERLAP
     IF WS-SHAPE NOT = 0
         MOVE 1 TO WS-HAS
         COMPUTE WS-B(1) = WS-X - WS-HALF
         MOVE WS-Y TO WS-B(2)
         COMPUTE WS-B(3) = WS-Z - WS-HALF
         COMPUTE WS-B(4) = WS-X + WS-HALF
         COMPUTE WS-B(5) = WS-Y + WS-HEIGHT
         COMPUTE WS-B(6) = WS-Z + WS-HALF
         CALL "BSH-OVERLAPS" USING WS-SHAPE WS-BX WS-BY WS-BZ WS-BOX WS-OVERLAP
     END-IF
     CALL "MOVE-COLLIDES-BOX" USING WS-DIM WS-X WS-Y WS-Z WS-HALF WS-HEIGHT WS-HIT
     MOVE SPACES TO TL-CASE TL-OBSERVED
     STRING "contract movement blocks core: " FUNCTION TRIM(WS-NAME)
         ": the check answers the shape of BSH-COLL-AT (51 section 3.8.5)" DELIMITED BY SIZE INTO TL-CASE
     STRING "shape " FUNCTION CHAR(WS-HAS + 49) " overlap " FUNCTION CHAR(WS-OVERLAP + 49)
         " check " FUNCTION CHAR(WS-HIT + 49) DELIMITED BY SIZE INTO TL-OBSERVED
     MOVE WS-WANT TO TL-EXPECTED
     MOVE SPACE TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 PLACE-AT.
     CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-STATE
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-CX WS-CY WS-CZ WS-STATE.

 CLIMB-CASE.
     MOVE -1 TO WS-CLIMB
     CALL "MOVE-CLIMBING" USING WS-DIM WS-FX WS-FY WS-FZ WS-CLIMB
     MOVE WS-CLIMB TO TL-OBSERVED-N
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 CHECK-CASE.
     MOVE -1 TO WS-HIT
     CALL "MOVE-COLLIDES-PLAYER" USING WS-ROW WS-FX WS-FY WS-FZ WS-HIT
     MOVE WS-HIT TO TL-OBSERVED-N
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 CONTEXT-CASE.
     MOVE -9 TO BSX-DESCENDING BSX-SNOW-WALKER BSX-NOCLIP
     MOVE -9 TO BSX-FALL-DISTANCE
     CALL "MOVE-CONTEXT-OF" USING WS-ROW BSX-CONTEXT
     MOVE SPACES TO TL-CASE TL-OBSERVED
     STRING "contract movement blocks core: the player's collision context, " FUNCTION TRIM(WS-NAME) DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO WS-I
     MOVE BSX-DESCENDING TO WS-NUM
     STRING "descending " FUNCTION TRIM(WS-NUM) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE BSX-SNOW-WALKER TO WS-NUM
     STRING " walker " FUNCTION TRIM(WS-NUM) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     COMPUTE WS-NUM ROUNDED = BSX-FALL-DISTANCE * 1000
     STRING " fall " FUNCTION TRIM(WS-NUM) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE BSX-NOCLIP TO WS-NUM
     STRING " noclip " FUNCTION TRIM(WS-NUM) DELIMITED BY SIZE INTO TL-OBSERVED WITH POINTER WS-I
     MOVE WS-WANT TO TL-EXPECTED
     MOVE SPACE TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

 POSE-CASES.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 7
         MOVE WS-POSE-ID(WS-I) TO WS-POSE PL-POSE(WS-ROW)
         MOVE WS-POSE-ID(WS-I) TO WS-E
         CALL "PLAYER-POSE-BOX" USING WS-POSE WS-W-HALF WS-W-HEIGHT WS-W-EYE
         MOVE -1 TO WS-P-HALF WS-P-HEIGHT WS-P-EYE
         CALL "MOVE-POSE-BOX" USING WS-POSE WS-P-HALF WS-P-HEIGHT
         CALL "POSE-EYE" USING WS-ROW WS-P-EYE
         MOVE SPACES TO TL-CASE
         STRING "contract movement blocks core: " FUNCTION TRIM(WS-SET) ", pose " WS-E
             ": half width, height and eye height (thousandths) of PLAYER-POSE-BOX" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE TL-EXPECTED-N ROUNDED = WS-W-HALF * 1000000000 + WS-W-HEIGHT * 1000000 + WS-W-EYE * 1000
         COMPUTE TL-OBSERVED-N ROUNDED = WS-P-HALF * 1000000000 + WS-P-HEIGHT * 1000000 + WS-P-EYE * 1000
         MOVE "N" TO TL-MODE
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
     MOVE 0 TO PL-POSE(WS-ROW).

 END PROGRAM CONTRACT-MOVEMENT-BLOCKS-CORE.

 COPY CORETEST.
 COPY TESTSTATE.
