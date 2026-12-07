*> Acceptance test of CC-0213 (docs/protocol/45-entity-nbt-9-bosses-and-decorations.md sections 6.1, 7.1 and 7.2; 44 part 9 section 5.3; 36-8 section 9.4): an item frame keeps its
*> facing, item, rotation, Fixed and Invisible across save and load. In a standard world (the generated packs) four frames are placed on the four side faces of a stone block near
*> Alice (north: a stick turned 1 step; south: a glow frame with an elytra turned 3 steps; west: a stone turned 5 steps, fixed; east: empty, invisible), a fifth is read from an entity
*> compound (Facing 11, which is east: abs(11 % 6) = 5; an elytra with the component minecraft:damage 7, ItemRotation 2, Invisible 1) and the sixth is the frame of an end ship, made by
*> the real generation of the End chunk that holds the ship's Elytra marker. Two paintings hang near them (45-9 section 8.1, 44 part 9 section 5.4): the first placeable variant that
*> is 2 wide and 1 high facing south, and the first with an even height facing west, each at the box centre the documents give for its block position. The world is saved and the program runs itself again (argument "reload" and the marker cell): the new process opens the saved
*> folder and every frame is there once with its facing, item, rotation and flags, the components of the fifth frame's item are the bytes that were read, the ship's frame holds its
*> elytra after its chunk is loaded again, and Alice, joining, is sent Set Entity Data (101) with the direction (entry 8), the item (entry 9) and the rotation (entry 10) of each of the
*> five frames near her; each painting is there once at its box centre with its facing and variant, and she is sent its direction and variant (entry 9). The same after a second
*> save and reopen inside that process; then Alice (creative) hits the fifth frame: its item leaves, and its components with it. Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0213-FRAME-SAVE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY NETHERDIM.
 COPY PROJSTATE.
 COPY ENKEEP.
 COPY STRUCTDATA.
 COPY STRUCTPIECE.
 COPY STRUCTEC.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==PK-==.
 01 WS-ARGS                BINARY-LONG.
 01 WS-ARG                 PIC X(32).
 01 WS-COMMAND             PIC X(1200).
 01 WS-STATUS              BINARY-LONG.
 01 WS-SKIP                BINARY-LONG.
 01 WS-FOLDER              PIC X(64) VALUE "build/core-test-cc0213".
 01 WS-FOLDER-Z            PIC X(64) VALUE Z"build/core-test-cc0213".
 01 WS-CREATED             BINARY-LONG.
 01 WS-NAME-A              PIC X(16) VALUE "Alice".
 01 WS-LENGTH-A            BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW-A               BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 262144.
 01 WS-PK-CAPACITY         BINARY-LONG VALUE 65536.
 01 WS-KEY                 PIC X(112).
 01 WS-KEY48               PIC X(48).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-ITEM-ROW            PIC X(270).
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STONE-STATE         BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-STICK               BINARY-LONG.
 01 WS-ELYTRA              BINARY-LONG.
 01 WS-STONE               BINARY-LONG.
 01 WS-FRAME-ITEM          BINARY-LONG.
 01 WS-FRAME-TYPE          BINARY-LONG.
 01 WS-GLOW-TYPE           BINARY-LONG.
*> the stone block the four frames hang on
 01 WS-PX                  BINARY-LONG.
 01 WS-PY                  BINARY-LONG.
 01 WS-PZ                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DY                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-HELD                BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-DONE                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-GLOW                BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-FOUND-ROW           BINARY-LONG.
 01 WS-WHEN                PIC X(40).
*> the six frames: cell, dimension, facing, item, rotation, glow, fixed, invisible
 01 WS-FRAMES.
    05 WS-F OCCURS 6 TIMES.
       10 WS-F-DIM         BINARY-LONG.
       10 WS-F-X           BINARY-LONG.
       10 WS-F-Y           BINARY-LONG.
       10 WS-F-Z           BINARY-LONG.
       10 WS-F-FACING      BINARY-LONG.
       10 WS-F-ITEM        BINARY-LONG.
       10 WS-F-ROT         BINARY-LONG.
       10 WS-F-GLOW        BINARY-LONG.
       10 WS-F-FIXED       BINARY-LONG.
       10 WS-F-INVISIBLE   BINARY-LONG.
       10 WS-F-NAME        PIC X(40).
 01 WS-FRAME-COUNT         BINARY-LONG.
*> the two paintings: block position, facing, variant id, width, height, the box centre
 01 WS-PAINTINGS.
    05 WS-P OCCURS 2 TIMES.
       10 WS-P-BX          BINARY-LONG.
       10 WS-P-BY          BINARY-LONG.
       10 WS-P-BZ          BINARY-LONG.
       10 WS-P-FACING      BINARY-LONG.
       10 WS-P-VID         BINARY-LONG.
       10 WS-P-W           BINARY-LONG.
       10 WS-P-H           BINARY-LONG.
       10 WS-P-X           FLOAT-LONG.
       10 WS-P-Y           FLOAT-LONG.
       10 WS-P-Z           FLOAT-LONG.
       10 WS-P-NAME        PIC X(48).
       10 WS-P-ROW         BINARY-LONG.
 01 WS-VCOUNT              BINARY-LONG.
 01 WS-VIDS.
    05 WS-VID              BINARY-LONG OCCURS 64 TIMES.
 01 WS-VWS.
    05 WS-VW               BINARY-LONG OCCURS 64 TIMES.
 01 WS-VHS.
    05 WS-VH               BINARY-LONG OCCURS 64 TIMES.
 01 WS-PAINT-KIND          BINARY-LONG VALUE 13.
 01 WS-EW                  BINARY-LONG.
 01 WS-EH                  BINARY-LONG.
 01 WS-EDIR                BINARY-LONG.
 01 WS-EX                  BINARY-LONG.
 01 WS-EY                  BINARY-LONG.
 01 WS-EZ                  BINARY-LONG.
 01 WS-EN                  BINARY-LONG.
 01 WS-EE                  BINARY-LONG.
 01 WS-EKEY                PIC X(64).
 01 WS-ELEN                BINARY-LONG.
 01 WS-PAINT-KEY           PIC X(112) VALUE "minecraft:painting".
 01 WS-PAINT-TYPE          BINARY-LONG.
 01 WS-DIFF                FLOAT-LONG.
*> NBT of the fifth frame
 01 WN                     PIC X(32).
 01 WL                     BINARY-LONG.
 01 WS-ELEMENT             BINARY-LONG VALUE -1.
 01 WS-T-DOUBLE            BINARY-LONG VALUE 6.
 01 WS-THREE               BINARY-LONG VALUE 3.
 01 WS-TEXT                PIC X(64).
 01 WS-TEXT-LENGTH         BINARY-LONG.
 01 WS-D                   FLOAT-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-INT                 BINARY-LONG.
 01 WS-ROW-OUT             BINARY-LONG.
 01 WS-PASS-OUT            BINARY-LONG.
 01 WS-COMP-EXPECTED       PIC X(24).
*> the end ship
 01 WS-SEED                BINARY-DOUBLE.
 01 WS-SET                 BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-SX                  BINARY-LONG.
 01 WS-SZ                  BINARY-LONG.
 01 WS-FLAG                BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-VALID               BINARY-LONG.
 01 WS-SHIP                BINARY-LONG.
 01 WS-MX                  BINARY-LONG.
 01 WS-MY                  BINARY-LONG.
 01 WS-MZ                  BINARY-LONG.
 01 WS-FACE                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-PC-DIM              BINARY-LONG VALUE DIM-STANDARD-OVERWORLD.
 01 WS-PC-X                BINARY-LONG.
 01 WS-PC-Z                BINARY-LONG.
 01 WS-PC-ROW              BINARY-LONG.
 01 WS-SET-KEY             PIC X(80) VALUE "minecraft:end_cities".
 01 WS-LX                  BINARY-LONG VALUE 6.
 01 WS-LZ                  BINARY-LONG VALUE 7.
 01 WS-NUM-TEXT            PIC -(7)9.
 01 WS-NUMS.
    05 WS-NUM              PIC X(12) OCCURS 4 TIMES.
*> the packets Alice is sent
 01 WS-CLOSE               BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PACKET-ID           BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-HEX                 PIC X(1024).
 01 WS-BODIES.
    05 WS-BODY             PIC X(64) OCCURS 64 TIMES.
 01 WS-BODY-COUNT          BINARY-LONG.
 01 WS-EXPECT-HEX          PIC X(64).
 01 WS-HEX-PTR             BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-V7                  BINARY-LONG.
 01 WS-HEX-DIGITS          PIC X(16) VALUE "0123456789abcdef".
 01 B-AREA                 PIC X(512) BASED.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-INIT" USING PK-BUFFER WS-PK-CAPACITY
     ACCEPT WS-ARGS FROM ARGUMENT-NUMBER
     IF WS-ARGS > 0
         PERFORM RELOADED
         STOP RUN
     END-IF
     CALL "PT-OPEN-IN" USING WS-SKIP WS-FOLDER
     IF WS-SKIP = 1
         MOVE "acceptance CC-0213 frame save: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
*>   the real End generator (PT-OPEN-IN keeps the placeholder island)
     MOVE 0 TO ND-PLACEHOLDER
     PERFORM FIND-CONTENT
     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
     COMPUTE WS-PX = FUNCTION INTEGER(PL-X(WS-ROW-A)) + 3
     COMPUTE WS-PY = FUNCTION INTEGER(PL-Y(WS-ROW-A)) + 12
     COMPUTE WS-PZ = FUNCTION INTEGER(PL-Z(WS-ROW-A))
     PERFORM EXPECT-FRAMES

*>   A stone block in the air with its four side cells free.
     PERFORM VARYING WS-I FROM 2 BY 1 UNTIL WS-I > 5
         CALL "DECOR-STEP" USING WS-I WS-DX WS-DY WS-DZ
         COMPUTE WS-CX = WS-PX + WS-DX
         COMPUTE WS-CZ = WS-PZ + WS-DZ
         CALL "WORLD-SET-BLOCK" USING DIM-STANDARD-OVERWORLD WS-CX WS-PY WS-CZ WS-AIR
     END-PERFORM
     CALL "WORLD-SET-BLOCK" USING DIM-STANDARD-OVERWORLD WS-PX WS-PY WS-PZ WS-STONE-STATE
     COMPUTE WS-HELD = PL-HELD(WS-ROW-A) + 1
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
*>       the frame item in the hand places the frame on the face
         MOVE 1 TO PL-SLOT-COUNT(WS-ROW-A, WS-HELD)
         MOVE WS-FRAME-ITEM TO PL-SLOT-ITEM(WS-ROW-A, WS-HELD)
         MOVE WS-F-GLOW(WS-I) TO WS-GLOW
         CALL "ITEM-FRAME-PLACE" USING WS-ROW-A WS-PX WS-PY WS-PZ WS-F-FACING(WS-I) WS-GLOW WS-ROW
         IF WS-ROW > 0
             CALL "PJ-FIND" USING EN-ID(WS-ROW) WS-SLOT
*>           the item in the hand goes in, then the frame is used once per step
             IF WS-F-ITEM(WS-I) > 0
                 MOVE 1 TO PL-SLOT-COUNT(WS-ROW-A, WS-HELD)
                 MOVE WS-F-ITEM(WS-I) TO PL-SLOT-ITEM(WS-ROW-A, WS-HELD)
                 CALL "ITEM-FRAME-INTERACT" USING WS-ROW WS-ROW-A WS-DONE
                 PERFORM WS-F-ROT(WS-I) TIMES
                     CALL "ITEM-FRAME-INTERACT" USING WS-ROW WS-ROW-A WS-DONE
                 END-PERFORM
             END-IF
             MOVE WS-F-FIXED(WS-I) TO PJ-I5(WS-SLOT)
             MOVE WS-F-INVISIBLE(WS-I) TO PJ-I6(WS-SLOT)
         END-IF
     END-PERFORM
     MOVE 0 TO PL-SLOT-COUNT(WS-ROW-A, WS-HELD)

*>   The fifth frame: an entity compound as an entities file holds it (45-9 section 7.1).
     CALL "PB-RESET" USING PB-BUFFER
     MOVE "id" TO WN MOVE 2 TO WL
     MOVE "minecraft:item_frame" TO WS-TEXT
     MOVE 20 TO WS-TEXT-LENGTH
     CALL "NBT-WRITE-STRING" USING PB-BUFFER WN WL WS-TEXT WS-TEXT-LENGTH
     MOVE "Pos" TO WN MOVE 3 TO WL
     CALL "NBT-WRITE-LIST-BEGIN" USING PB-BUFFER WN WL WS-T-DOUBLE WS-THREE
     COMPUTE WS-D = WS-F-X(5) + 0.03125
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WN WS-ELEMENT WS-D
     COMPUTE WS-D = WS-F-Y(5) + 0.5
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WN WS-ELEMENT WS-D
     COMPUTE WS-D = WS-F-Z(5) + 0.5
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WN WS-ELEMENT WS-D
     MOVE "Item" TO WN MOVE 4 TO WL
     CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WN WL
     MOVE "id" TO WN MOVE 2 TO WL
     MOVE "minecraft:elytra" TO WS-TEXT
     MOVE 16 TO WS-TEXT-LENGTH
     CALL "NBT-WRITE-STRING" USING PB-BUFFER WN WL WS-TEXT WS-TEXT-LENGTH
     MOVE "count" TO WN MOVE 5 TO WL
     MOVE 1 TO WS-INT
     CALL "NBT-WRITE-INT" USING PB-BUFFER WN WL WS-INT
     MOVE "components" TO WN MOVE 10 TO WL
     CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WN WL
     MOVE "minecraft:damage" TO WN MOVE 16 TO WL
     MOVE 7 TO WS-INT
     CALL "NBT-WRITE-INT" USING PB-BUFFER WN WL WS-INT
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     MOVE "ItemRotation" TO WN MOVE 12 TO WL
     MOVE 2 TO WS-BYTE
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-BYTE
     MOVE "Facing" TO WN MOVE 6 TO WL
     MOVE 11 TO WS-BYTE
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-BYTE
     MOVE "Invisible" TO WN MOVE 9 TO WL
     MOVE 1 TO WS-BYTE
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-BYTE
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     MOVE 0 TO PB-POS
     CALL "ENTITY-NBT-ONE" USING DIM-STANDARD-OVERWORLD PB-BUFFER WS-ROW-OUT WS-PASS-OUT

*>   Two more paintings from entity compounds that hold no block_pos and no variant (45-9 section 8.1): facing NORTH (2D id 2) and EAST (2D id 3).
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         CALL "PB-RESET" USING PB-BUFFER
         MOVE "id" TO WN MOVE 2 TO WL
         MOVE "minecraft:painting" TO WS-TEXT
         MOVE 18 TO WS-TEXT-LENGTH
         CALL "NBT-WRITE-STRING" USING PB-BUFFER WN WL WS-TEXT WS-TEXT-LENGTH
         MOVE "Pos" TO WN MOVE 3 TO WL
         CALL "NBT-WRITE-LIST-BEGIN" USING PB-BUFFER WN WL WS-T-DOUBLE WS-THREE
         COMPUTE WS-D = WS-PX + 2 * WS-I + 0.5
         CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WN WS-ELEMENT WS-D
         COMPUTE WS-D = WS-PY + 6.5
         CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WN WS-ELEMENT WS-D
         COMPUTE WS-D = WS-PZ + 0.5
         CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WN WS-ELEMENT WS-D
         MOVE "facing" TO WN MOVE 6 TO WL
         COMPUTE WS-BYTE = WS-I + 1
         CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-BYTE
         CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
         MOVE 0 TO PB-POS
         CALL "ENTITY-NBT-ONE" USING DIM-STANDARD-OVERWORLD PB-BUFFER WS-ROW-OUT WS-PASS-OUT
     END-PERFORM
*>   The block position of a painting of an even width from its box centre (44 part 9 section 5.4), on the row of the last one: facing north the centre lies half a block to the
*>   west of the block's centre line, facing west half a block to the south, facing east half a block to the north.
     MOVE 0 TO WS-FOUND-ROW
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > EN-COUNT
         IF EN-USED(WS-J) = 1 AND EN-TYPE(WS-J) = WS-PAINT-TYPE
             MOVE WS-J TO WS-FOUND-ROW
         END-IF
     END-PERFORM
     IF WS-FOUND-ROW > 0
         MOVE 2 TO WS-EW
         MOVE 1 TO WS-EH
         MOVE 2 TO WS-EDIR
         CALL "HANGING9-BLOCK-POS" USING WS-FOUND-ROW WS-EDIR WS-EW WS-EH WS-EX WS-EY WS-EZ
         MOVE "acceptance CC-0213 frame save: 44-9 5.4 the block x of a painting 2 wide facing north is that of its centre moved half a block east" TO TL-CASE
         COMPUTE TL-EXPECTED-N = FUNCTION INTEGER(EN-X(WS-FOUND-ROW) + 0.5)
         MOVE WS-EX TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE 4 TO WS-EDIR
         CALL "HANGING9-BLOCK-POS" USING WS-FOUND-ROW WS-EDIR WS-EW WS-EH WS-EX WS-EY WS-EZ
         MOVE "acceptance CC-0213 frame save: 44-9 5.4 the block z of a painting 2 wide facing west is that of its centre moved half a block north" TO TL-CASE
         COMPUTE TL-EXPECTED-N = FUNCTION INTEGER(EN-Z(WS-FOUND-ROW) - 0.5)
         MOVE WS-EZ TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE 5 TO WS-EDIR
         CALL "HANGING9-BLOCK-POS" USING WS-FOUND-ROW WS-EDIR WS-EW WS-EH WS-EX WS-EY WS-EZ
         MOVE "acceptance CC-0213 frame save: 44-9 5.4 the block z of a painting 2 wide facing east is that of its centre moved half a block south" TO TL-CASE
         COMPUTE TL-EXPECTED-N = FUNCTION INTEGER(EN-Z(WS-FOUND-ROW) + 0.5)
         MOVE WS-EZ TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-IF
*>   The key of a painting variant by its registry id: none for an id the registry does not hold.
     MOVE 9999 TO WS-EDIR
     CALL "PAINTING-VARIANT-KEY" USING WS-EDIR WS-EKEY WS-ELEN
     MOVE "acceptance CC-0213 frame save: 45-9 8.1 a variant id the registry does not hold has no key (length 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-ELEN TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The two paintings, each at the box centre of its block position, facing and size.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         MOVE 0 TO WS-ROW
         IF WS-P-W(WS-I) > 0
             CALL "DECOR-SPAWN" USING WS-PAINT-KIND WS-PAINT-KEY DIM-STANDARD-OVERWORLD WS-P-X(WS-I) WS-P-Y(WS-I) WS-P-Z(WS-I) WS-P-FACING(WS-I) WS-ROW
         END-IF
         IF WS-ROW > 0
             CALL "PJ-FIND" USING EN-ID(WS-ROW) WS-SLOT
             MOVE WS-P-W(WS-I) TO PJ-I2(WS-SLOT)
             MOVE WS-P-H(WS-I) TO PJ-I3(WS-SLOT)
             MOVE WS-P-VID(WS-I) TO PJ-I4(WS-SLOT)
         END-IF
     END-PERFORM

*>   The sixth frame: the End chunk of a ship's Elytra marker is generated (36-8 section 9.4).
     PERFORM FIND-SHIP
     MOVE "acceptance CC-0213 frame save: Given an end city with a ship is found in the outer End" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-SHIP > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-SHIP = 0
         STOP RUN
     END-IF
     CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-MX WS-MY WS-MZ WS-STATE
     MOVE DIM-STANDARD-END TO WS-F-DIM(6)
     MOVE WS-MX TO WS-F-X(6)
     MOVE WS-MY TO WS-F-Y(6)
     MOVE WS-MZ TO WS-F-Z(6)
     MOVE WS-FACE TO WS-F-FACING(6)

     MOVE "Given, before the save," TO WS-WHEN
     PERFORM CHECK-FRAMES
     PERFORM CHECK-COMPONENTS
     PERFORM CHECK-PAINTINGS
     PERFORM CHECK-EXTRA
     CALL "TEST-TICKS" USING WS-THREE
     PERFORM CHECK-SENT
     CALL "CORE-SAVE"

*>   The game is quit and started again: a new process opens the saved world.
     MOVE SPACES TO WS-COMMAND
     MOVE 1 TO WS-I
     MOVE WS-MX TO WS-NUM-TEXT
     MOVE FUNCTION TRIM(WS-NUM-TEXT) TO WS-NUM(1)
     MOVE WS-MY TO WS-NUM-TEXT
     MOVE FUNCTION TRIM(WS-NUM-TEXT) TO WS-NUM(2)
     MOVE WS-MZ TO WS-NUM-TEXT
     MOVE FUNCTION TRIM(WS-NUM-TEXT) TO WS-NUM(3)
     MOVE WS-FACE TO WS-NUM-TEXT
     MOVE FUNCTION TRIM(WS-NUM-TEXT) TO WS-NUM(4)
     STRING FUNCTION TRIM(FUNCTION MODULE-PATH) " reload " FUNCTION TRIM(WS-NUM(1)) " " FUNCTION TRIM(WS-NUM(2)) " "
         FUNCTION TRIM(WS-NUM(3)) " " FUNCTION TRIM(WS-NUM(4)) DELIMITED BY SIZE INTO WS-COMMAND
     CALL "SYSTEM" USING WS-COMMAND
     COMPUTE WS-STATUS = RETURN-CODE / 256
     STOP RUN RETURNING WS-STATUS.

 RELOADED.
     ACCEPT WS-ARG FROM ARGUMENT-VALUE
     ACCEPT WS-ARG FROM ARGUMENT-VALUE
     COMPUTE WS-MX = FUNCTION NUMVAL(WS-ARG)
     ACCEPT WS-ARG FROM ARGUMENT-VALUE
     COMPUTE WS-MY = FUNCTION NUMVAL(WS-ARG)
     ACCEPT WS-ARG FROM ARGUMENT-VALUE
     COMPUTE WS-MZ = FUNCTION NUMVAL(WS-ARG)
     ACCEPT WS-ARG FROM ARGUMENT-VALUE
     COMPUTE WS-FACE = FUNCTION NUMVAL(WS-ARG)
     MOVE 0 TO ND-PLACEHOLDER
     CALL "PT-SETTINGS" USING WS-SKIP CORE-SETTINGS
     CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
     MOVE "acceptance CC-0213 frame save: When the game is started again and the saved world is opened (an existing world: created 0)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-CREATED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM FIND-CONTENT
     CALL "TEST-JOIN-UNDRAINED" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
*>   Alice joins where she left (US12-3), so the block is where it was put.
     COMPUTE WS-PX = FUNCTION INTEGER(PL-X(WS-ROW-A)) + 3
     COMPUTE WS-PY = FUNCTION INTEGER(PL-Y(WS-ROW-A)) + 12
     COMPUTE WS-PZ = FUNCTION INTEGER(PL-Z(WS-ROW-A))
     PERFORM EXPECT-FRAMES
     MOVE DIM-STANDARD-END TO WS-F-DIM(6)
     MOVE WS-MX TO WS-F-X(6)
     MOVE WS-MY TO WS-F-Y(6)
     MOVE WS-MZ TO WS-F-Z(6)
     MOVE WS-FACE TO WS-F-FACING(6)
*>   the ship's chunk is loaded again (its saved form; the generation must not add a second frame)
     CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-MX WS-MY WS-MZ WS-STATE
     MOVE "Then, after the reload," TO WS-WHEN
     PERFORM CHECK-FRAMES
     PERFORM CHECK-COMPONENTS
     PERFORM LOAD-PAINTING-CHUNKS
     PERFORM CHECK-PAINTINGS
     PERFORM CHECK-EXTRA
     CALL "TEST-TICKS" USING WS-THREE
     PERFORM CHECK-SENT

*>   Saved once more from the loaded state, left and opened again inside this process.
     CALL "CORE-SAVE"
     CALL "CORE-CONN-CLOSED" USING WS-ALICE
     CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
     CALL "TEST-JOIN-UNDRAINED" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
     CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-MX WS-MY WS-MZ WS-STATE
     MOVE "Then, after a second save and reopen," TO WS-WHEN
     PERFORM CHECK-FRAMES
     PERFORM CHECK-COMPONENTS
     PERFORM LOAD-PAINTING-CHUNKS
     PERFORM CHECK-PAINTINGS
     PERFORM CHECK-EXTRA
     CALL "TEST-TICKS" USING WS-THREE
     PERFORM CHECK-SENT

*>   Alice (creative) hits the frame read from a compound: the item leaves it (44 part 9 section 5.3), and its components with it.
     MOVE 5 TO WS-I
     PERFORM FIND-FRAME
     MOVE "acceptance CC-0213 frame save: When Alice hits the frame read from a compound Then its item is gone and no components stay with the frame (item 0, 0 bytes)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE -1 TO TL-OBSERVED-N
     IF WS-FOUND = 1
         CALL "ITEM-FRAME-HURT" USING WS-FOUND-ROW WS-ROW-A WS-AIR WS-DONE
         CALL "PJ-FIND" USING EN-ID(WS-FOUND-ROW) WS-SLOT
         COMPUTE TL-OBSERVED-N = PJ-I2(WS-SLOT) * 1000 + EK-ITEM-COMP-LEN(WS-FOUND-ROW)
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     .

 FIND-CONTENT.
     MOVE "stone" TO WS-KEY48
     CALL "PT-STATE" USING WS-KEY48 WS-PAIRS WS-STONE-STATE
     MOVE "minecraft:stick" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-STICK WS-ITEM-ROW WS-STATUS
     MOVE "minecraft:elytra" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-ELYTRA WS-ITEM-ROW WS-STATUS
     MOVE "minecraft:stone" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-STONE WS-ITEM-ROW WS-STATUS
     MOVE "minecraft:item_frame" TO WS-KEY
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-FRAME-ITEM WS-ITEM-ROW WS-STATUS
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-FRAME-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE "minecraft:glow_item_frame" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-GLOW-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE "minecraft:painting" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-PAINT-TYPE WS-ENTITY-ROW WS-STATUS
     CALL "PAINTING-VARIANTS" USING WS-VCOUNT WS-VIDS WS-VWS WS-VHS
*>   the components compound of the fifth frame's item, as the file holds its payload: Int "minecraft:damage" 7, End
     MOVE SPACES TO WS-COMP-EXPECTED
     STRING X"030010" "minecraft:damage" X"00000007" X"00" DELIMITED BY SIZE INTO WS-COMP-EXPECTED
     .

 EXPECT-FRAMES.
*>   What each frame is expected to be, from the cell of the stone block (WS-PX, WS-PY, WS-PZ).
     INITIALIZE WS-FRAMES
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
         MOVE DIM-STANDARD-OVERWORLD TO WS-F-DIM(WS-I)
         MOVE WS-PX TO WS-F-X(WS-I)
         MOVE WS-PY TO WS-F-Y(WS-I)
         MOVE WS-PZ TO WS-F-Z(WS-I)
     END-PERFORM
     MOVE "the frame on the north face" TO WS-F-NAME(1)
     MOVE 2 TO WS-F-FACING(1)
     SUBTRACT 1 FROM WS-F-Z(1)
     MOVE WS-STICK TO WS-F-ITEM(1)
     MOVE 1 TO WS-F-ROT(1)
     MOVE "the glow frame on the south face" TO WS-F-NAME(2)
     MOVE 3 TO WS-F-FACING(2)
     ADD 1 TO WS-F-Z(2)
     MOVE WS-ELYTRA TO WS-F-ITEM(2)
     MOVE 3 TO WS-F-ROT(2)
     MOVE 1 TO WS-F-GLOW(2)
     MOVE "the fixed frame on the west face" TO WS-F-NAME(3)
     MOVE 4 TO WS-F-FACING(3)
     SUBTRACT 1 FROM WS-F-X(3)
     MOVE WS-STONE TO WS-F-ITEM(3)
     MOVE 5 TO WS-F-ROT(3)
     MOVE 1 TO WS-F-FIXED(3)
     MOVE "the invisible frame on the east face" TO WS-F-NAME(4)
     MOVE 5 TO WS-F-FACING(4)
     ADD 1 TO WS-F-X(4)
     MOVE 1 TO WS-F-INVISIBLE(4)
     MOVE "the frame read from a compound" TO WS-F-NAME(5)
     MOVE 5 TO WS-F-FACING(5)
     ADD 3 TO WS-F-Y(5)
     MOVE WS-ELYTRA TO WS-F-ITEM(5)
     MOVE 2 TO WS-F-ROT(5)
     MOVE 1 TO WS-F-INVISIBLE(5)
     MOVE "the frame of the end ship" TO WS-F-NAME(6)
     MOVE WS-ELYTRA TO WS-F-ITEM(6)
*>   The paintings (44 part 9 section 5.4): the box centre is the block centre moved 0.46875 against the facing, 0.5 along the counter-clockwise direction for an even width (of south:
*>   east, +x; of west: south, +z) and 0.5 up for an even height. The first: facing south at (px + 10, py, pz), 2 wide and 1 high, so (bx + 1.0, by + 0.5, bz + 0.03125), the
*>   worked example of 45-9 section 14.3. The second: facing west at (px + 10, py + 4, pz), the first variant with an even height.
     INITIALIZE WS-PAINTINGS
     MOVE "the painting 2 wide and 1 high facing south" TO WS-P-NAME(1)
     MOVE "the painting of an even height facing west" TO WS-P-NAME(2)
     PERFORM VARYING WS-J FROM WS-VCOUNT BY -1 UNTIL WS-J < 1
         IF WS-VW(WS-J) = 2 AND WS-VH(WS-J) = 1
             MOVE WS-VID(WS-J) TO WS-P-VID(1)
             MOVE 2 TO WS-P-W(1)
             MOVE 1 TO WS-P-H(1)
         END-IF
         IF FUNCTION MOD(WS-VH(WS-J), 2) = 0
             MOVE WS-VID(WS-J) TO WS-P-VID(2)
             MOVE WS-VW(WS-J) TO WS-P-W(2)
             MOVE WS-VH(WS-J) TO WS-P-H(2)
         END-IF
     END-PERFORM
     COMPUTE WS-P-BX(1) = WS-PX + 10
     MOVE WS-PY TO WS-P-BY(1)
     MOVE WS-PZ TO WS-P-BZ(1)
     MOVE 3 TO WS-P-FACING(1)
     COMPUTE WS-P-X(1) = WS-P-BX(1) + 1.0
     COMPUTE WS-P-Y(1) = WS-P-BY(1) + 0.5
     COMPUTE WS-P-Z(1) = WS-P-BZ(1) + 0.03125
     COMPUTE WS-P-BX(2) = WS-PX + 10
     COMPUTE WS-P-BY(2) = WS-PY + 4
     MOVE WS-PZ TO WS-P-BZ(2)
     MOVE 4 TO WS-P-FACING(2)
     COMPUTE WS-P-X(2) = WS-P-BX(2) + 0.96875
     COMPUTE WS-P-Y(2) = WS-P-BY(2) + 1.0
     COMPUTE WS-P-Z(2) = WS-P-BZ(2) + 0.5
     IF FUNCTION MOD(WS-P-W(2), 2) = 0
         ADD 0.5 TO WS-P-Z(2)
     END-IF
     .

*> The chunks of the two paintings are loaded: their stored entities enter the table with them (CC-0219, 18 section 6.11.3).
 LOAD-PAINTING-CHUNKS.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         COMPUTE WS-PC-X = FUNCTION INTEGER(WS-P-X(WS-I) / 16)
         COMPUTE WS-PC-Z = FUNCTION INTEGER(WS-P-Z(WS-I) / 16)
         CALL "WORLD-CHUNK-LOAD" USING WS-PC-DIM WS-PC-X WS-PC-Z WS-PC-ROW
     END-PERFORM.

 CHECK-PAINTINGS.
*>   The painting rows at painting WS-I's box centre: how many, and of the last one the facing, the size and the variant.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         MOVE 0 TO WS-FOUND WS-FOUND-ROW
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > EN-COUNT
             IF EN-USED(WS-J) = 1 AND EN-TYPE(WS-J) = WS-PAINT-TYPE AND EN-DIM(WS-J) = DIM-STANDARD-OVERWORLD
                 COMPUTE WS-DIFF = FUNCTION ABS(EN-X(WS-J) - WS-P-X(WS-I)) + FUNCTION ABS(EN-Y(WS-J) - WS-P-Y(WS-I)) + FUNCTION ABS(EN-Z(WS-J) - WS-P-Z(WS-I))
                 IF WS-DIFF < 0.000001
                     ADD 1 TO WS-FOUND
                     MOVE WS-J TO WS-FOUND-ROW
                 END-IF
             END-IF
         END-PERFORM
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0213 frame save: " FUNCTION TRIM(WS-WHEN) " " FUNCTION TRIM(WS-P-NAME(WS-I))
             " is there once at its box centre (1) with its facing, width, height and variant id" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE TL-EXPECTED-N = 10000000 + WS-P-FACING(WS-I) * 1000000 + WS-P-W(WS-I) * 100000 + WS-P-H(WS-I) * 10000 + WS-P-VID(WS-I)
         COMPUTE TL-OBSERVED-N = WS-FOUND * 10000000
         IF WS-FOUND > 0
             CALL "PJ-FIND" USING EN-ID(WS-FOUND-ROW) WS-SLOT
*>           a row with no decor state (slot 0) is no painting: only the count shows
             IF WS-SLOT > 0
                 COMPUTE TL-OBSERVED-N = TL-OBSERVED-N + PJ-I1(WS-SLOT) * 1000000 + PJ-I2(WS-SLOT) * 100000 + PJ-I3(WS-SLOT) * 10000 + PJ-I4(WS-SLOT)
             END-IF
         END-IF
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         MOVE WS-FOUND-ROW TO WS-P-ROW(WS-I)
     END-PERFORM
     .

 CHECK-EXTRA.
*>   The paintings made from compounds: one facing north and one facing east, each with a size.
     MOVE 0 TO WS-EN WS-EE
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > EN-COUNT
         IF EN-USED(WS-J) = 1 AND EN-TYPE(WS-J) = WS-PAINT-TYPE AND EN-DIM(WS-J) = DIM-STANDARD-OVERWORLD
             CALL "PJ-FIND" USING EN-ID(WS-J) WS-SLOT
             IF WS-SLOT > 0
                 IF PJ-I1(WS-SLOT) = 2 AND PJ-I2(WS-SLOT) > 0 AND PJ-I3(WS-SLOT) > 0
                     ADD 1 TO WS-EN
                 END-IF
                 IF PJ-I1(WS-SLOT) = 5 AND PJ-I2(WS-SLOT) > 0 AND PJ-I3(WS-SLOT) > 0
                     ADD 1 TO WS-EE
                 END-IF
             END-IF
         END-IF
     END-PERFORM
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0213 frame save: " FUNCTION TRIM(WS-WHEN)
         " the paintings of the compounds with facing 2 and 3 are there: one facing north (1) and one facing east (1)" DELIMITED BY SIZE INTO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-EN * 10 + WS-EE
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     .

 FIND-FRAME.
*>   The frame rows of frame WS-I's dimension whose position lies in its cell: the count in WS-FOUND, the last row in WS-FOUND-ROW.
     MOVE 0 TO WS-FOUND WS-FOUND-ROW
     PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > EN-COUNT
         IF EN-USED(WS-J) = 1 AND (EN-TYPE(WS-J) = WS-FRAME-TYPE OR EN-TYPE(WS-J) = WS-GLOW-TYPE) AND EN-DIM(WS-J) = WS-F-DIM(WS-I)
             COMPUTE WS-CX = FUNCTION INTEGER(EN-X(WS-J))
             COMPUTE WS-CY = FUNCTION INTEGER(EN-Y(WS-J))
             COMPUTE WS-CZ = FUNCTION INTEGER(EN-Z(WS-J))
             IF WS-CX = WS-F-X(WS-I) AND WS-CY = WS-F-Y(WS-I) AND WS-CZ = WS-F-Z(WS-I)
                 ADD 1 TO WS-FOUND
                 MOVE WS-J TO WS-FOUND-ROW
             END-IF
         END-IF
     END-PERFORM
     .

 CHECK-FRAMES.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 6
         PERFORM FIND-FRAME
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0213 frame save: " FUNCTION TRIM(WS-WHEN) " " FUNCTION TRIM(WS-F-NAME(WS-I))
             " is there once (1) with its facing, rotation, glow, fixed, invisible and item (the last digit 1)" DELIMITED BY SIZE INTO TL-CASE
         COMPUTE TL-EXPECTED-N = 1000000 + WS-F-FACING(WS-I) * 100000 + WS-F-ROT(WS-I) * 10000 + WS-F-GLOW(WS-I) * 1000
             + WS-F-FIXED(WS-I) * 100 + WS-F-INVISIBLE(WS-I) * 10 + 1
         COMPUTE TL-OBSERVED-N = WS-FOUND * 1000000
         IF WS-FOUND > 0
             CALL "PJ-FIND" USING EN-ID(WS-FOUND-ROW) WS-SLOT
             MOVE 0 TO WS-GLOW
             IF EN-TYPE(WS-FOUND-ROW) = WS-GLOW-TYPE AND PJ-I4(WS-SLOT) = 1
                 MOVE 1 TO WS-GLOW
             END-IF
             COMPUTE TL-OBSERVED-N = TL-OBSERVED-N + PJ-I1(WS-SLOT) * 100000 + PJ-I3(WS-SLOT) * 10000 + WS-GLOW * 1000
                 + PJ-I5(WS-SLOT) * 100 + PJ-I6(WS-SLOT) * 10
             IF PJ-I2(WS-SLOT) = WS-F-ITEM(WS-I)
                 ADD 1 TO TL-OBSERVED-N
             END-IF
         END-IF
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
     .

 CHECK-COMPONENTS.
     MOVE 5 TO WS-I
     PERFORM FIND-FRAME
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0213 frame save: " FUNCTION TRIM(WS-WHEN)
         " the item of the frame read from a compound has its components (minecraft:damage 7: the 24 bytes of the compound's payload)" DELIMITED BY SIZE INTO TL-CASE
     MOVE 24 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-FOUND = 1
         MOVE EK-ITEM-COMP-LEN(WS-FOUND-ROW) TO TL-OBSERVED-N
         IF EK-ITEM-COMP-LEN(WS-FOUND-ROW) = 24 AND EK-ITEM-COMP-RAW(WS-FOUND-ROW)(1:24) NOT = WS-COMP-EXPECTED
             MOVE -1 TO TL-OBSERVED-N
         END-IF
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     .

 PUT-HEX-VARINT.
*>   WS-V as a VarInt, in hex, appended to WS-EXPECT-HEX at WS-HEX-PTR.
     PERFORM UNTIL WS-V < 128
         COMPUTE WS-V7 = FUNCTION MOD(WS-V, 128) + 128
         PERFORM PUT-HEX-BYTE
         COMPUTE WS-V = FUNCTION INTEGER(WS-V / 128)
     END-PERFORM
     MOVE WS-V TO WS-V7
     PERFORM PUT-HEX-BYTE
     .

 PUT-HEX-BYTE.
     COMPUTE WS-N = FUNCTION INTEGER(WS-V7 / 16) + 1
     MOVE WS-HEX-DIGITS(WS-N:1) TO WS-EXPECT-HEX(WS-HEX-PTR:1)
     COMPUTE WS-N = FUNCTION MOD(WS-V7, 16) + 1
     MOVE WS-HEX-DIGITS(WS-N:1) TO WS-EXPECT-HEX(WS-HEX-PTR + 1:1)
     ADD 2 TO WS-HEX-PTR
     .

 CHECK-SENT.
*>   What a player near the frames is sent: Alice leaves and joins again, and the packets of that join are read. Every Set Entity Data (101) body is kept as hex.
     CALL "CORE-CONN-CLOSED" USING WS-ALICE
     CALL "TEST-JOIN-UNDRAINED" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
     CALL "TEST-TICKS" USING WS-THREE
     CALL "PB-RESET" USING PB-BUFFER
     CALL "TEST-DRAIN" USING WS-ALICE PB-BUFFER WS-CLOSE
     MOVE 0 TO WS-BODY-COUNT WS-OUTCOME
     PERFORM UNTIL WS-OUTCOME NOT = 0
         CALL "TEST-NEXT-PACKET" USING PB-BUFFER PK-BUFFER WS-THRESHOLD WS-PACKET-ID WS-OUTCOME
         IF WS-OUTCOME = 0 AND WS-PACKET-ID = 101 AND WS-BODY-COUNT < 64 AND PK-LENGTH <= 32
             ADD 1 TO WS-BODY-COUNT
             SET ADDRESS OF B-AREA TO PK-ADDR
             MOVE PK-LENGTH TO WS-N
             CALL "TEST-HEX-OF" USING B-AREA WS-N WS-HEX
             MOVE WS-HEX(1:64) TO WS-BODY(WS-BODY-COUNT)
         END-IF
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
         PERFORM FIND-FRAME
*>       the body after the packet id: the entity id, entry 8 (serializer 12 DIRECTION) the facing, entry 9 (serializer 7 ITEM_STACK: count, item id, no added and no removed
*>       components; 00 when empty), entry 10 (serializer 1 VarInt) the rotation, the end marker 255
         MOVE SPACES TO WS-EXPECT-HEX
         MOVE 1 TO WS-HEX-PTR
         MOVE 101 TO WS-V
         PERFORM PUT-HEX-VARINT
         MOVE 0 TO WS-V
         IF WS-FOUND > 0
             MOVE EN-ID(WS-FOUND-ROW) TO WS-V
         END-IF
         PERFORM PUT-HEX-VARINT
         MOVE "080c" TO WS-EXPECT-HEX(WS-HEX-PTR:4)
         ADD 4 TO WS-HEX-PTR
         MOVE WS-F-FACING(WS-I) TO WS-V
         PERFORM PUT-HEX-VARINT
         MOVE "0907" TO WS-EXPECT-HEX(WS-HEX-PTR:4)
         ADD 4 TO WS-HEX-PTR
         IF WS-F-ITEM(WS-I) > 0
             MOVE 1 TO WS-V
             PERFORM PUT-HEX-VARINT
             MOVE WS-F-ITEM(WS-I) TO WS-V
             PERFORM PUT-HEX-VARINT
             MOVE 0 TO WS-V
             PERFORM PUT-HEX-VARINT
         END-IF
         MOVE 0 TO WS-V
         PERFORM PUT-HEX-VARINT
         MOVE "0a01" TO WS-EXPECT-HEX(WS-HEX-PTR:4)
         ADD 4 TO WS-HEX-PTR
         MOVE WS-F-ROT(WS-I) TO WS-V
         PERFORM PUT-HEX-VARINT
         MOVE "ff" TO WS-EXPECT-HEX(WS-HEX-PTR:2)
         MOVE 0 TO WS-N
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-BODY-COUNT
             IF WS-BODY(WS-J) = WS-EXPECT-HEX
                 ADD 1 TO WS-N
             END-IF
         END-PERFORM
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0213 frame save: " FUNCTION TRIM(WS-WHEN) " Alice, joining, is sent Set Entity Data of " FUNCTION TRIM(WS-F-NAME(WS-I))
             " once: " FUNCTION TRIM(WS-EXPECT-HEX) DELIMITED BY SIZE INTO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE WS-N TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
*>   A painting (21 Appendix A): entry 8 the direction, entry 9 (serializer 34, a Holder) the variant's registry id + 1. CHECK-PAINTINGS left the painting's row in WS-P-ROW.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 2
         MOVE SPACES TO WS-EXPECT-HEX
         MOVE 1 TO WS-HEX-PTR
         MOVE 101 TO WS-V
         PERFORM PUT-HEX-VARINT
         MOVE 0 TO WS-V
         IF WS-P-ROW(WS-I) > 0
             MOVE EN-ID(WS-P-ROW(WS-I)) TO WS-V
         END-IF
         PERFORM PUT-HEX-VARINT
         MOVE "080c" TO WS-EXPECT-HEX(WS-HEX-PTR:4)
         ADD 4 TO WS-HEX-PTR
         MOVE WS-P-FACING(WS-I) TO WS-V
         PERFORM PUT-HEX-VARINT
         MOVE "0922" TO WS-EXPECT-HEX(WS-HEX-PTR:4)
         ADD 4 TO WS-HEX-PTR
         COMPUTE WS-V = WS-P-VID(WS-I) + 1
         PERFORM PUT-HEX-VARINT
         MOVE "ff" TO WS-EXPECT-HEX(WS-HEX-PTR:2)
         MOVE 0 TO WS-N
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-BODY-COUNT
             IF WS-BODY(WS-J) = WS-EXPECT-HEX
                 ADD 1 TO WS-N
             END-IF
         END-PERFORM
         MOVE SPACES TO TL-CASE
         STRING "acceptance CC-0213 frame save: " FUNCTION TRIM(WS-WHEN) " Alice, joining, is sent Set Entity Data of " FUNCTION TRIM(WS-P-NAME(WS-I))
             " once: " FUNCTION TRIM(WS-EXPECT-HEX) DELIMITED BY SIZE INTO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE WS-N TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     END-PERFORM
     .

 FIND-SHIP.
*>   The first valid end city start of the outer End whose layout has a ship below y 122, and the cell of its Elytra marker: the template cell (6, 5, 7) turned by the ship's
*>   rotation about its position (36-8 section 9.4, as test_struct_36_8_elytra finds it); the frame faces the rotation of south.
     MOVE CW-SEED TO WS-SEED
     MOVE 0 TO WS-SET WS-SHIP
     PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > SD-SET-COUNT
         IF SS-KEY(WS-S) = WS-SET-KEY
             MOVE WS-S TO WS-SET
         END-IF
     END-PERFORM
     IF WS-SET = 0
         EXIT PARAGRAPH
     END-IF
     PERFORM VARYING WS-SX FROM 60 BY 1 UNTIL WS-SX > 400 OR WS-SHIP > 0
         PERFORM VARYING WS-SZ FROM -100 BY 1 UNTIL WS-SZ > 100 OR WS-SHIP > 0
             CALL "STRUCT-IS-CHUNK" USING WS-SET WS-SEED WS-SX WS-SZ WS-FLAG
             IF WS-FLAG = 1
                 CALL "ENDCITY-FIND-POINT" USING WS-SEED WS-SX WS-SZ WS-X WS-Y WS-Z WS-VALID
                 IF WS-VALID = 1 AND EC-SHIP = 1
                     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EC-COUNT
                         IF EP-NAME(WS-I) = "ship" AND EP-Y(WS-I) + 5 < 127
                             MOVE WS-I TO WS-SHIP
                         END-IF
                     END-PERFORM
                 END-IF
             END-IF
         END-PERFORM
     END-PERFORM
     IF WS-SHIP = 0
         EXIT PARAGRAPH
     END-IF
     EVALUATE EP-ROT(WS-SHIP)
         WHEN 0
             COMPUTE WS-MX = EP-X(WS-SHIP) + WS-LX
             COMPUTE WS-MZ = EP-Z(WS-SHIP) + WS-LZ
             MOVE 3 TO WS-FACE
         WHEN 1
             COMPUTE WS-MX = EP-X(WS-SHIP) - WS-LZ
             COMPUTE WS-MZ = EP-Z(WS-SHIP) + WS-LX
             MOVE 4 TO WS-FACE
         WHEN 2
             COMPUTE WS-MX = EP-X(WS-SHIP) - WS-LX
             COMPUTE WS-MZ = EP-Z(WS-SHIP) - WS-LZ
             MOVE 2 TO WS-FACE
         WHEN OTHER
             COMPUTE WS-MX = EP-X(WS-SHIP) + WS-LZ
             COMPUTE WS-MZ = EP-Z(WS-SHIP) - WS-LX
             MOVE 5 TO WS-FACE
     END-EVALUATE
     COMPUTE WS-MY = EP-Y(WS-SHIP) + 5
     .
 END PROGRAM ACC-CC0213-FRAME-SAVE.

 COPY CORETEST.
 COPY PORTALTEST.
