*> Implementation test (CC-0163, CC-0048): a standard mob's step ends once a step of its own removed its row. A bee that enters its hive
*> (44 part 4 section 15) and a piglin that zombifies outside the Nether (21 section 5.5) leave the entity table in the middle of
*> STDMOB-STEP; the rest of the step (the physics step reads the world by EN-DIM) must not run on the cleared row (dimension 0).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-MOB-STEP-GONE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY CONTENT.
 COPY BRWORLD.
 COPY STDMOBS.
 COPY BESTATE.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-ZTYPE               BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-X0                  BINARY-LONG.
 01 WS-Z0                  BINARY-LONG.
 01 WS-RX                  BINARY-LONG.
 01 WS-RY                  BINARY-LONG.
 01 WS-RZ                  BINARY-LONG.
 01 WS-FLOOR               BINARY-LONG VALUE 40.
 01 WS-SIZE                BINARY-LONG VALUE 48.
 01 WS-STONE               BINARY-LONG VALUE 1.
 01 WS-HIVE                BINARY-LONG.
 01 WS-BE                  BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 PROCEDURE DIVISION.
     CALL "MS-TEST-OPEN" USING WS-PLAYER
     MOVE "N" TO TL-MODE
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     COMPUTE WS-X0 = FUNCTION INTEGER(PL-X(WS-PLAYER)) - 24
     COMPUTE WS-Z0 = FUNCTION INTEGER(PL-Z(WS-PLAYER)) - 24
     CALL "MS-TEST-FLOOR" USING WS-DIM WS-X0 WS-Z0 WS-SIZE WS-FLOOR WS-STONE
     COMPUTE PL-X(WS-PLAYER) = WS-X0 + 2.5
     COMPUTE PL-Y(WS-PLAYER) = WS-FLOOR + 1
     COMPUTE PL-Z(WS-PLAYER) = WS-Z0 + 2.5
     MOVE 6000 TO CW-TIME

*>   A bee with nectar beside its hive (the hive remembered, nobody inside): its step takes it into the hive.
     MOVE "minecraft:beehive" TO WS-KEY
     CALL "MS-TEST-STATE" USING WS-KEY WS-HIVE
     COMPUTE WS-RX = WS-X0 + 32
     COMPUTE WS-RY = WS-FLOOR + 3
     COMPUTE WS-RZ = WS-Z0 + 24
     CALL "WORLD-SET-BLOCK" USING WS-DIM WS-RX WS-RY WS-RZ WS-HIVE
     CALL "BE-FIND" USING WS-DIM WS-RX WS-RY WS-RZ WS-BE
     MOVE 0 TO BE-XI(WS-BE, 5)
     MOVE "minecraft:bee" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     COMPUTE WS-X = WS-RX - 1
     COMPUTE WS-Y = WS-FLOOR + 3
     COMPUTE WS-Z = WS-RZ + 0.5
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-X WS-Y WS-Z WS-YAW WS-A
     MOVE 0 TO EN-BEE-STUNG(WS-A) EN-BEE-CD(WS-A) EN-BEE-POLL(WS-A) EN-BEE-STAY(WS-A) EN-TARGET(WS-A)
     MOVE 5 TO EN-BEE-VAL(WS-A)
     MOVE 1 TO EN-BEE-NECTAR(WS-A) EN-BEE-HV-ON(WS-A)
     MOVE WS-RX TO EN-BEE-HV-X(WS-A)
     MOVE WS-RY TO EN-BEE-HV-Y(WS-A)
     MOVE WS-RZ TO EN-BEE-HV-Z(WS-A)
     ADD 1 TO CW-TIME
     CALL "MOB-STEP" USING WS-A
     MOVE "CC-0163 a bee's step that takes it into its hive ends there: the row is free and the hive holds the bee" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 0 * 10 + 1
     COMPUTE TL-OBSERVED-N = EN-USED(WS-A) * 10 + BE-XI(WS-BE, 5)
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   A piglin in the overworld whose zombification counter is at 300: its step converts it.
     MOVE "minecraft:piglin" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE "minecraft:zombified_piglin" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-ZTYPE WS-ENTITY-ROW WS-STATUS
     COMPUTE WS-X = WS-X0 + 20.5
     COMPUTE WS-Y = WS-FLOOR + 1
     COMPUTE WS-Z = WS-Z0 + 20.5
     CALL "MOB-SPAWN" USING WS-DIM WS-TYPE WS-X WS-Y WS-Z WS-YAW WS-A
     MOVE 0 TO EN-PIG-IMMUNE(WS-A)
     MOVE 300 TO EN-ZOMBIFY(WS-A)
     ADD 1 TO CW-TIME
     CALL "MOB-STEP" USING WS-A
     MOVE 0 TO WS-N
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-TYPE(WS-I) = WS-ZTYPE
             ADD 1 TO WS-N
         END-IF
     END-PERFORM
     MOVE "CC-0163 a piglin's step that zombifies it ends there: its row is free and one zombified piglin stands in its place" TO TL-CASE
     COMPUTE TL-EXPECTED-N = 0 * 10 + 1
     COMPUTE TL-OBSERVED-N = EN-USED(WS-A) * 10 + WS-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.
 END PROGRAM TEST-MOB-STEP-GONE.
 COPY CORETEST.
 COPY MOBSPTEST.
