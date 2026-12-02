*> Contract test, consumer side (client), of specs/003-vanilla-movement/contracts/block-movement.md: the client's collision query
*> (PHYS-CELL-SHAPE) gives the shape BSH-COLL-AT (content/src/block-movement.cob) gives with the client's collision context
*> (PL-CTX-Y the feet height of the tick, PL-CTX-DESC the shift key; data-model section 5; 51 section 3.8.5) for scaffolding above and
*> below the feet and for a light block, and a landing reads its restitution from BSH-BOUNCE (59 section 8.2): with the table value of
*> the landed-on state set to 500 the vertical speed after the tick is that of client/src/physics-bounce.cob's formula with 0.5
*> (v -0.5, moved -0.3: (0.6 x 0.08 + 0.5) x (1 - 0.6 x 0.02) x 0.5 = 0.270712), less the gravity 0.08, times the drag 0.98: 0.186898.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. CONTRACT-MOVEMENT-BLOCKS-CLIENT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY CCSHIM.
 COPY CONTENT.
 COPY CTBSHAPE.
 COPY CTBSCTX.
 COPY TESTLIB.
 01 WS-SERVER              BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-SHAPE               BINARY-LONG.
 01 WS-WANT                BINARY-LONG.
 01 WS-ABOVE               BINARY-LONG.
 01 WS-BELOW               BINARY-LONG.
 01 WS-BLOCK               PIC X(40).
 01 WS-P1                  PIC X(80).
 01 WS-CLIMB               BINARY-LONG.
 01 WS-TAG                 PIC X(112).
 01 WS-SET                 PIC X(16).
 01 WS-I                   BINARY-LONG.
 01 WS-E                   PIC 9.
 01 WS-POSE                BINARY-LONG.
 01 WS-POSE-IDS            PIC X(4) VALUE "0531".
 01 FILLER REDEFINES WS-POSE-IDS.
    05 WS-POSE-ID          PIC 9 OCCURS 4 TIMES.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-EYE                 FLOAT-LONG.
 01 WS-W-HALF              FLOAT-LONG.
 01 WS-W-HEIGHT            FLOAT-LONG.
 01 WS-W-EYE               FLOAT-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-PLAY" USING CLIENT-STATE WS-SERVER
     MOVE 1 TO CT-OPEN
     MOVE CT-TYPE-STANDARD TO CT-SET-TYPE
     CALL "CONTENT-SET-COUNTS"
     MOVE 0 TO ST-READY
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     MOVE 0 TO WS-X WS-Z
     MOVE 11 TO WS-Y
     MOVE SPACES TO WS-P1
     MOVE 0 TO BSX-FALL-DISTANCE BSX-SNOW-WALKER
     MOVE -1 TO BSX-NOCLIP
     MOVE "scaffolding" TO WS-BLOCK
     MOVE "distance=0,bottom=false,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
*>   The feet above the scaffolding's top (y 12), shift up.
     MOVE 12 TO PL-CTX-Y BSX-FEET-Y
     MOVE 0 TO PL-CTX-DESC BSX-DESCENDING
     MOVE "contract movement blocks client: scaffolding, feet above, shift up: the shape of BSH-COLL-AT" TO TL-CASE
     PERFORM ASSERT-SAME
     MOVE WS-SHAPE TO WS-ABOVE
*>   The feet below its top.
     MOVE 10.5 TO PL-CTX-Y BSX-FEET-Y
     MOVE "contract movement blocks client: scaffolding, feet below its top: the shape of BSH-COLL-AT" TO TL-CASE
     PERFORM ASSERT-SAME
     MOVE WS-SHAPE TO WS-BELOW
     MOVE "contract movement blocks client: scaffolding: the shape above the feet differs from the shape below them" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ABOVE NOT = WS-BELOW
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
*>   The feet above, shift down.
     MOVE 12 TO PL-CTX-Y BSX-FEET-Y
     MOVE 1 TO PL-CTX-DESC BSX-DESCENDING
     MOVE "contract movement blocks client: scaffolding, feet above, shift down: the shape of BSH-COLL-AT" TO TL-CASE
     PERFORM ASSERT-SAME
     MOVE "contract movement blocks client: scaffolding: shift changes the shape above the feet" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ABOVE NOT = WS-SHAPE
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     PERFORM ASSERT-N
     MOVE 0 TO PL-CTX-DESC BSX-DESCENDING
     MOVE "light" TO WS-BLOCK
     MOVE "level=15,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: a light block: the shape of BSH-COLL-AT" TO TL-CASE
     PERFORM ASSERT-SAME
*>   The landing: stone at (0, 11, 0) with the restitution 500 thousandths in BSH-BOUNCE, the Player 0.3 above it falling at 0.5.
     MOVE "stone" TO WS-BLOCK
     MOVE SPACES TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STONE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STONE
     MOVE 500 TO BSH-BOUNCE(WS-STONE + 1)
     MOVE 0.5 TO PL-X PL-Z
     MOVE 12.3 TO PL-Y
     MOVE -0.5 TO PL-VY
     MOVE 0 TO PL-ON-GROUND
     CALL "TEST-TICKS" USING CLIENT-STATE WS-ONE
     MOVE 0 TO BSH-BOUNCE(WS-STONE + 1)
     MOVE "contract movement blocks client: a landing reads the restitution of BSH-BOUNCE (500): vertical speed 0.186898 after the tick" TO TL-CASE
     MOVE 186898 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-VY * 1000000
     PERFORM ASSERT-N
     MOVE "contract movement blocks client: the landing is on the stone's top (y 12)" TO TL-CASE
     MOVE 12000000 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N ROUNDED = PL-Y * 1000000
     PERFORM ASSERT-N
*>   The climbing query (T070; 59 section 7.3): the cell of the feet at (2, 12, 2), answered by the BSH-CLIMB kind of its state.
*>   The tag-defined kinds come from the open set's tags: the test makes sure of the members it asserts and builds the tables again.
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "vine" TO WS-BLOCK
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BLOCK
     MOVE "minecraft:climbable" TO WS-TAG
     MOVE "scaffolding" TO WS-BLOCK
     CALL "TEST-TAG-NEED" USING WS-TAG WS-BLOCK
     MOVE 0 TO BSH-READY
     CALL "BSH-BUILD"
     MOVE 2 TO WS-X WS-Z
     MOVE 2.5 TO PL-X PL-Z
     MOVE 12.2 TO PL-Y
     MOVE 11 TO WS-Y
     MOVE "stone" TO WS-BLOCK
     MOVE SPACES TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "vine" TO WS-BLOCK
     MOVE "east=false,north=true,south=false,up=false,west=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, a block of the climbable tag (kind 1): 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 11 TO WS-Y
     MOVE "stone" TO WS-BLOCK
     MOVE SPACES TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "scaffolding" TO WS-BLOCK
     MOVE "distance=0,bottom=false,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, scaffolding (kind 2): 2, does not hold a sneaking Player" TO TL-CASE
     MOVE 2 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 11 TO WS-Y
     MOVE "stone" TO WS-BLOCK
     MOVE SPACES TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "ladder" TO WS-BLOCK
     MOVE "facing=north,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, a ladder (kind 3): 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 11 TO WS-Y
     MOVE "ladder" TO WS-BLOCK
     MOVE "facing=north,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "oak_trapdoor" TO WS-BLOCK
     MOVE "facing=north,half=bottom,open=true,powered=false,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, open trapdoor facing north above a north-facing ladder: 1" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 11 TO WS-Y
     MOVE "ladder" TO WS-BLOCK
     MOVE "facing=north,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "oak_trapdoor" TO WS-BLOCK
     MOVE "facing=south,half=bottom,open=true,powered=false,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, open trapdoor facing south above a north-facing ladder: 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 11 TO WS-Y
     MOVE "ladder" TO WS-BLOCK
     MOVE "facing=north,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "oak_trapdoor" TO WS-BLOCK
     MOVE "facing=north,half=bottom,open=false,powered=false,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, closed trapdoor above a ladder: 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 11 TO WS-Y
     MOVE "stone" TO WS-BLOCK
     MOVE SPACES TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "oak_trapdoor" TO WS-BLOCK
     MOVE "facing=north,half=bottom,open=true,powered=false,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, open trapdoor above stone: 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 11 TO WS-Y
     MOVE "vine" TO WS-BLOCK
     MOVE "east=false,north=true,south=false,up=false,west=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "oak_trapdoor" TO WS-BLOCK
     MOVE "facing=north,half=bottom,open=true,powered=false,waterlogged=false" TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, open trapdoor above a vine (no other climbable counts): 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
     MOVE 11 TO WS-Y
     MOVE "stone" TO WS-BLOCK
     MOVE SPACES TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE 12 TO WS-Y
     MOVE "stone" TO WS-BLOCK
     MOVE SPACES TO WS-P1
     CALL "TEST-STATE-OF" USING WS-BLOCK WS-P1 WS-STATE
     CALL "TEST-SET-BLOCK" USING CLIENT-STATE WS-X WS-Y WS-Z WS-STATE
     MOVE "contract movement blocks client: climbing query 59 7.3, stone: 0" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM CLIMB-CASE
*>   The pose boxes (T070, gap K12; 53 section 2.1, standin-content section 3): the client's box and eye height of each pose are
*>   those of PLAYER-POSE-BOX under both content sets.
     MOVE "standard set" TO WS-SET
     PERFORM POSE-CASES
     MOVE CT-TYPE-COBOLCRAFT TO CT-SET-TYPE
     MOVE "cobolcraft set" TO WS-SET
     PERFORM POSE-CASES
     STOP RUN.

 CLIMB-CASE.
     MOVE -1 TO WS-CLIMB
     CALL "PHYS-CLIMBING" USING CLIENT-STATE WS-CLIMB
     MOVE WS-CLIMB TO TL-OBSERVED-N
     PERFORM ASSERT-N.

 POSE-CASES.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
         MOVE WS-POSE-ID(WS-I) TO WS-POSE PL-POSE
         MOVE WS-POSE-ID(WS-I) TO WS-E
         CALL "PLAYER-POSE-BOX" USING WS-POSE WS-W-HALF WS-W-HEIGHT WS-W-EYE
         MOVE -1 TO WS-HALF WS-HEIGHT WS-EYE
         CALL "PHYS-BOX" USING CLIENT-STATE WS-HALF WS-HEIGHT
         CALL "PHYS-EYE" USING WS-POSE WS-EYE
         MOVE SPACES TO TL-CASE
         STRING "contract movement blocks client: " FUNCTION TRIM(WS-SET) ", pose " WS-E
             ": half width, height and eye height (thousandths) of PLAYER-POSE-BOX" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE TL-EXPECTED-N ROUNDED = WS-W-HALF * 1000000000 + WS-W-HEIGHT * 1000000 + WS-W-EYE * 1000
         COMPUTE TL-OBSERVED-N ROUNDED = WS-HALF * 1000000000 + WS-HEIGHT * 1000000 + WS-EYE * 1000
         PERFORM ASSERT-N
     END-PERFORM
     MOVE 0 TO WS-POSE PL-POSE
     CALL "PLAYER-POSE-BOX" USING WS-POSE WS-W-HALF WS-W-HEIGHT WS-W-EYE
     MOVE -1 TO WS-HALF WS-HEIGHT
     CALL "PHYS-STAND-BOX" USING WS-HALF WS-HEIGHT
     MOVE SPACES TO TL-CASE
     STRING "contract movement blocks client: " FUNCTION TRIM(WS-SET)
         ", the standing box: half width and height (thousandths) of PLAYER-POSE-BOX pose 0" DELIMITED BY SIZE INTO TL-CASE
     COMPUTE TL-EXPECTED-N ROUNDED = WS-W-HALF * 1000000 + WS-W-HEIGHT * 1000
     COMPUTE TL-OBSERVED-N ROUNDED = WS-HALF * 1000000 + WS-HEIGHT * 1000
     PERFORM ASSERT-N.

 ASSERT-SAME.
     MOVE -1 TO WS-SHAPE WS-WANT
     CALL "PHYS-CELL-SHAPE" USING CLIENT-STATE WS-X WS-Y WS-Z WS-SHAPE
     CALL "BSH-COLL-AT" USING WS-STATE WS-Y BSX-CONTEXT WS-WANT
     MOVE WS-WANT TO TL-EXPECTED-N
     MOVE WS-SHAPE TO TL-OBSERVED-N
     PERFORM ASSERT-N.

 ASSERT-N.
     MOVE "N" TO TL-MODE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM CONTRACT-MOVEMENT-BLOCKS-CLIENT.
 COPY CLTEST.
 COPY TESTSTATE.
