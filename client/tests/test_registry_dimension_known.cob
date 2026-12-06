*> Implementation test of REGISTRY-READ for dimension_type entries sent without data (a standard world: the
*> server names the vanilla entries of the known pack and sends no NBT, docs/protocol/04 section 3.2): the
*> client takes the height range and sky light of the vanilla dimension types (overworld and overworld_caves
*> min_y -64, height 384; the_nether and the_end min_y 0, height 256; sky light on except the nether). Before
*> this the entries stayed 0 high, DIMENSION-ENTER gave the replica 0 sections, no chunk was kept and the
*> player fell forever. An entry that carries data keeps the data's values.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-REGISTRY-DIMENSION-KNOWN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLSTATE.
 COPY CLCONST.
 COPY PROTO.
 COPY TESTLIB.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-NAME                PIC X(64).
 01 WS-LEN                 BINARY-LONG.
 01 WS-NEG2                BINARY-LONG VALUE -2.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-SIX                 BINARY-LONG VALUE 6.
 01 WS-TEXT                PIC X(16).
 01 WS-TEXT-LENGTH         BINARY-LONG.
 01 WS-INT                 BINARY-LONG.
 01 WS-FLOAT               FLOAT-SHORT.
 01 WS-A1                  PIC 9.99.
 01 WS-A2                  PIC 9.99.
 01 WS-A3                  PIC 9.99.
 01 WS-A4                  PIC 9.99.
 01 WS-A5                  PIC 9.99.
 01 WS-KEY                 PIC X(32).
 01 WS-KEY-LENGTH          BINARY-LONG.
 01 WS-IDX                 BINARY-LONG.
 01 WS-E1                  PIC -(5)9.
 01 WS-E2                  PIC -(5)9.
 01 WS-E3                  PIC -(5)9.
 PROCEDURE DIVISION.
     CALL "CL-INIT" USING CLIENT-STATE
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     MOVE "minecraft:dimension_type" TO WS-NAME
     MOVE 24 TO WS-LEN
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-NAME WS-LEN
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-SIX
     MOVE "minecraft:overworld" TO WS-NAME
     MOVE 19 TO WS-LEN
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-NAME WS-LEN
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ZERO
     MOVE "minecraft:the_nether" TO WS-NAME
     MOVE 20 TO WS-LEN
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-NAME WS-LEN
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ZERO
     MOVE "minecraft:the_end" TO WS-NAME
     MOVE 17 TO WS-LEN
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-NAME WS-LEN
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ZERO
     MOVE "cobolcraft:surface" TO WS-NAME
     MOVE 18 TO WS-LEN
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-NAME WS-LEN
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ONE
     MOVE SPACE TO WS-KEY
     CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WS-KEY WS-NEG2
     MOVE "min_y" TO WS-KEY
     MOVE 5 TO WS-KEY-LENGTH
     MOVE 16 TO WS-INT
     CALL "NBT-WRITE-INT" USING PB-BUFFER WS-KEY WS-KEY-LENGTH WS-INT
     MOVE "height" TO WS-KEY
     MOVE 6 TO WS-KEY-LENGTH
     MOVE 32 TO WS-INT
     CALL "NBT-WRITE-INT" USING PB-BUFFER WS-KEY WS-KEY-LENGTH WS-INT
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
*>   Two entries with a cardinal_light (04 section dimension_type: default or nether).
     MOVE "cobolcraft:hot" TO WS-NAME
     MOVE 14 TO WS-LEN
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-NAME WS-LEN
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ONE
     MOVE SPACE TO WS-KEY
     CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WS-KEY WS-NEG2
     MOVE "cardinal_light" TO WS-KEY
     MOVE 14 TO WS-KEY-LENGTH
     MOVE "nether" TO WS-TEXT
     MOVE 6 TO WS-TEXT-LENGTH
     CALL "NBT-WRITE-STRING" USING PB-BUFFER WS-KEY WS-KEY-LENGTH WS-TEXT WS-TEXT-LENGTH
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     MOVE "minecraft:the_nether" TO WS-NAME
     MOVE 20 TO WS-LEN
     CALL "PB-PUT-IDENTIFIER" USING PB-BUFFER WS-NAME WS-LEN
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ONE
     MOVE SPACE TO WS-KEY
     CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WS-KEY WS-NEG2
     MOVE "cardinal_light" TO WS-KEY
     MOVE 14 TO WS-KEY-LENGTH
     MOVE "default" TO WS-TEXT
     MOVE 7 TO WS-TEXT-LENGTH
     CALL "NBT-WRITE-STRING" USING PB-BUFFER WS-KEY WS-KEY-LENGTH WS-TEXT WS-TEXT-LENGTH
     MOVE "ambient_light" TO WS-KEY
     MOVE 13 TO WS-KEY-LENGTH
     MOVE 0.5 TO WS-FLOAT
     CALL "NBT-WRITE-FLOAT" USING PB-BUFFER WS-KEY WS-KEY-LENGTH WS-FLOAT
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     MOVE 0 TO PB-POS
     CALL "REGISTRY-READ" USING CLIENT-STATE PB-BUFFER

     MOVE "registry dimension known: overworld without data is -64 / 384 with sky light" TO TL-CASE
     MOVE "T" TO TL-MODE
     MOVE "-64 384 1" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 1 TO WS-IDX
     PERFORM SHOW
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "registry dimension known: the nether without data is 0 / 256 without sky light" TO TL-CASE
     MOVE "0 256 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 2 TO WS-IDX
     PERFORM SHOW
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "registry dimension known: the end without data is 0 / 256 with sky light" TO TL-CASE
     MOVE "0 256 1" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 3 TO WS-IDX
     PERFORM SHOW
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "registry dimension known: an entry with data keeps its own values" TO TL-CASE
     MOVE "16 32 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     MOVE 4 TO WS-IDX
     PERFORM SHOW
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   cardinal_light (CC-0067 FR-001; 04 section dimension_type, 37 part 1 table of the three vanilla types): 0 default, 1 nether.
     MOVE "registry dimension cardinal: known overworld 0, known nether 1, known end 0, data without the key 0, data nether 1, data default on the nether name 0"
         TO TL-CASE
     MOVE "0 1 0 0 1 0" TO TL-EXPECTED
     MOVE SPACES TO TL-OBSERVED
     STRING RG-DIM-CARDINAL(1) " " RG-DIM-CARDINAL(2) " " RG-DIM-CARDINAL(3) " " RG-DIM-CARDINAL(4) " " RG-DIM-CARDINAL(5) " "
         RG-DIM-CARDINAL(6) DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   ambient_light (04 section dimension_type; 12 section 3.1: overworld 0.0, nether 0.1, end 0.25): the water overlay's brightness (57-1 section 1.6a).
     MOVE "registry dimension ambient: known overworld 0.00, known nether 0.10, known end 0.25, data without the key 0.00, data 0.50 on the nether name 0.50"
         TO TL-CASE
     MOVE "0.00 0.10 0.25 0.00 0.50" TO TL-EXPECTED
     COMPUTE WS-A1 ROUNDED = RG-DIM-AMBIENT(1)
     COMPUTE WS-A2 ROUNDED = RG-DIM-AMBIENT(2)
     COMPUTE WS-A3 ROUNDED = RG-DIM-AMBIENT(3)
     COMPUTE WS-A4 ROUNDED = RG-DIM-AMBIENT(4)
     COMPUTE WS-A5 ROUNDED = RG-DIM-AMBIENT(6)
     MOVE SPACES TO TL-OBSERVED
     STRING WS-A1 " " WS-A2 " " WS-A3 " " WS-A4 " " WS-A5 DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "registry dimension ambient: entering a dimension of type 3 (index 2, the end) takes 0.25, of type 1 0.00" TO TL-CASE
     MOVE "0.25 0.00" TO TL-EXPECTED
     MOVE 2 TO PL-DIM-TYPE
     CALL "DIMENSION-ENTER" USING CLIENT-STATE
     COMPUTE WS-A1 ROUNDED = PL-AMBIENT
     MOVE 0 TO PL-DIM-TYPE
     CALL "DIMENSION-ENTER" USING CLIENT-STATE
     COMPUTE WS-A2 ROUNDED = PL-AMBIENT
     MOVE SPACES TO TL-OBSERVED
     STRING WS-A1 " " WS-A2 DELIMITED BY SIZE INTO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

     MOVE "registry dimension cardinal: entering a dimension of type 5 (index 4) takes the nether table, of type 1 the default one"
         TO TL-CASE
     MOVE "1 0" TO TL-EXPECTED
     MOVE 4 TO PL-DIM-TYPE
     CALL "DIMENSION-ENTER" USING CLIENT-STATE
     MOVE SPACES TO TL-OBSERVED
     MOVE PL-CARDINAL TO TL-OBSERVED(1:1)
     MOVE 0 TO PL-DIM-TYPE
     CALL "DIMENSION-ENTER" USING CLIENT-STATE
     MOVE PL-CARDINAL TO TL-OBSERVED(3:1)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 SHOW.
     MOVE RG-DIM-MIN-Y(WS-IDX) TO WS-E1
     MOVE RG-DIM-HEIGHT(WS-IDX) TO WS-E2
     MOVE RG-DIM-HAS-SKY(WS-IDX) TO WS-E3
     MOVE SPACES TO TL-OBSERVED
     STRING FUNCTION TRIM(WS-E1) " " FUNCTION TRIM(WS-E2) " " FUNCTION TRIM(WS-E3)
         DELIMITED BY SIZE INTO TL-OBSERVED.
 END PROGRAM TEST-REGISTRY-DIMENSION-KNOWN.
 COPY CLTEST.
