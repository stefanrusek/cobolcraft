*> Acceptance test, CC-0155 (operator report of 2026-12-03, singleplayer: "boats are ghosty when you load a world with boats. If I'm in the boat I am under the boat
*> when I return. These boats can't be mounted, and when you left click on them they disappear."). Through the real save and load path, the way the client's quit-world
*> control leaves a world (CORE-STOP, then the connection closed) and opens it again (CORE-WORLD-OPEN with the request cobolcraft), in a superflat world (the flat layout
*> of 07 section 9) and in a standard world (the 26.3 layout of 07 section 10):
*>   - a boat of a saved world is a boat again: one hit of an empty hand in survival leaves it with damage 10 (44-8 section 2: damage += amount x 10, destroyed above
*>     40) and Interact boards it (44-8 section 3.9);
*>   - a player who left while riding alone has the boat in the player file as RootVehicle and not in the chunk (45-1 sections 7.2, 7.4 and 14.7), and on return the boat
*>     is loaded and the player rides it (45-3 section 3.3 and section 7 step 8), on the seat of 44-8 section 3.6, with Set Passengers to its client;
*>   - a rider who leaves a boat with two players leaves it to the other; a rider who leaves alone takes the boat along (45-3 section 3.3) and gets it back on return;
*>   - the same holds for a vehicle that is a mob: a tamed, saddled horse with its lone rider.
*> Needs the generated packs (CC_GENERATED_DIR, default /tmp/cc-test/generated): without them the test passes as skipped.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0155-BOAT-RELOAD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY PROTO.
 COPY ENKEEP.
 COPY KKEEP.
 01 WS-SNBT                PIC X(1024).
 01 WS-SUFFIX              PIC X(128).
 01 WS-FILE-PATH           PIC X(1100).
 01 WS-FILE-LENGTH         BINARY-LONG.
 01 WS-KNOWN               BINARY-LONG.
 01 WS-ATTACH-INTS.
    05 WS-ATTACH-INT       BINARY-LONG OCCURS 4 TIMES.
 01 WS-DIR                 PIC X(1024).
 01 WS-VC-NOTED            BINARY-LONG.
 01 WS-VC-DIM              BINARY-LONG.
 01 WS-VC-X                BINARY-LONG.
 01 WS-VC-Z                BINARY-LONG.
 01 WS-VC-ROW              BINARY-LONG.
 01 WS-ENV                 PIC X(1024).
 01 WS-FILE                PIC X(1100).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-ALICE               PIC X(16) VALUE "Alice".
 01 WS-ALICE-LENGTH        BINARY-LONG VALUE 5.
 01 WS-BOB                 PIC X(16) VALUE "Bob".
 01 WS-BOB-LENGTH          BINARY-LONG VALUE 3.
 01 WS-CONN                BINARY-LONG.
 01 WS-CONN2               BINARY-LONG.
 01 WS-P                   BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-TYPE                PIC X(10).
 01 WS-WORLD               PIC X(64) VALUE Z"build/core-test-world".
 01 WS-REASON              PIC X(40) VALUE Z"cobolcraft.disconnect.host_closed".
 01 WS-CREATED             BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-FX                  BINARY-LONG.
 01 WS-FY                  BINARY-LONG.
 01 WS-FZ                  BINARY-LONG.
 01 WS-SIZE                BINARY-LONG VALUE 16.
 01 WS-FKIND               BINARY-LONG VALUE 1.
 01 WS-KEY                 PIC X(112).
 01 WS-PX                  FLOAT-LONG.
 01 WS-PY                  FLOAT-LONG.
 01 WS-PZ                  FLOAT-LONG.
 01 WS-YAW                 FLOAT-LONG VALUE 0.
 01 WS-B                   BINARY-LONG.
 01 WS-BOATS               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-U1                  PIC X(16).
 01 WS-PLAYER-UUID         PIC X(16).
 01 WS-UUID-TEXT           PIC X(36).
 01 WS-TICKS               BINARY-LONG.
 01 WS-HAND                BINARY-LONG VALUE 0.
 01 WS-NO-SNEAK            BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-SET-PASSENGERS      BINARY-LONG VALUE 109.
 01 WS-FOUND               BINARY-LONG.
 01 WS-V1                  BINARY-LONG.
 01 WS-V2                  BINARY-LONG.
 01 WS-V3                  BINARY-LONG.
 01 WS-PATH                PIC X(256).
 01 WS-NBT-PATH            PIC X(128).
 01 WS-ROOT                BINARY-LONG.
 01 WS-TEXT                PIC X(8192).
 01 WS-HORSE-TYPE           BINARY-LONG.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-MOB-YAW             FLOAT-SHORT VALUE 0.
 01 WS-STARTED             BINARY-LONG.
 01 WS-CASE                PIC X(200).
 01 WS-E                   BINARY-LONG.
 01 WS-O                   BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-DIR
     ELSE
         MOVE WS-ENV TO WS-DIR
     END-IF
     MOVE SPACES TO WS-FILE
     STRING FUNCTION TRIM(WS-DIR TRAILING) "/vanilla-data/pack.mcmeta" X"00" DELIMITED BY SIZE INTO WS-FILE
     CALL "CBL_CHECK_FILE_EXIST" USING WS-FILE WS-FILE-INFO
     MOVE "N" TO TL-MODE
     IF RETURN-CODE NOT = 0
         MOVE "acceptance CC-0155 no generated packs here, skipped" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 1 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     MOVE "superflat" TO WS-TYPE
     PERFORM RUN-SCENARIO
     MOVE "standard" TO WS-TYPE
     PERFORM RUN-SCENARIO
     STOP RUN.

 RUN-SCENARIO.
*>   A new world, a survival player on a stone floor, an oak boat on the floor 1.5 to the side.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE WS-TYPE TO CS-WORLD-TYPE
     MOVE WS-DIR TO CS-GENERATED-DIR
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE 0 TO CS-HOSTILE-MOBS
     MOVE "12345" TO CS-SEED-TEXT
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     MOVE 16001 TO CW-TIME
     CALL "TEST-JOIN" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     MOVE PL-UUID(WS-P) TO WS-PLAYER-UUID
     MOVE PL-DIM(WS-P) TO WS-DIM
     COMPUTE WS-FX = FUNCTION INTEGER(PL-X(WS-P)) - 8
     COMPUTE WS-FZ = FUNCTION INTEGER(PL-Z(WS-P)) - 8
     COMPUTE WS-FY = FUNCTION INTEGER(PL-Y(WS-P)) - 1
     CALL "MS-TEST-FLOOR" USING WS-DIM WS-FX WS-FZ WS-SIZE WS-FY WS-FKIND
     MOVE "minecraft:oak_boat" TO WS-KEY
     COMPUTE WS-PX = PL-X(WS-P) + 1.5
     COMPUTE WS-PY = WS-FY + 1
     MOVE PL-Z(WS-P) TO WS-PZ
     CALL "BOAT-SPAWN" USING WS-DIM WS-PX WS-PY WS-PZ WS-YAW WS-KEY WS-B
     MOVE EN-UUID(WS-B) TO WS-U1
     MOVE 5 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS

*>   Saved with nobody in the boat, opened again.
     PERFORM LEAVE-AND-REOPEN
     PERFORM FIND-BOAT
     MOVE "a boat nobody rides is in the world again after the world is saved and opened" TO WS-CASE
     MOVE 1 TO WS-E
     MOVE WS-BOATS TO WS-O
     PERFORM CHECK-N
     CALL "TEST-JOIN" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     MOVE 20 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS

     MOVE "44-8 2: one hit of an empty hand in survival leaves the loaded boat in the world with damage 10" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         CALL "TEST-ATTACK" USING WS-CONN EN-ID(WS-B)
         PERFORM FIND-BOAT
         IF WS-B > 0
             COMPUTE WS-O = WS-BOATS * 1000 + EN-BT-DAMAGE(WS-B)
         END-IF
     END-IF
     MOVE 1010 TO WS-E
     PERFORM CHECK-N

     MOVE "44-8 3.9: Interact on the loaded boat boards it (the boat has the rider, the player the vehicle)" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         CALL "TEST-INTERACT" USING WS-CONN EN-ID(WS-B) WS-HAND WS-NO-SNEAK
         PERFORM FIND-BOAT
         IF WS-B > 0
             IF EN-RIDER(WS-B) = WS-P AND EN-VEHICLE(PL-ENTITY-ROW(WS-P)) = WS-B
                 MOVE 1 TO WS-O
             END-IF
         END-IF
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N
     MOVE 2 TO WS-TICKS
     CALL "TEST-TICKS" USING WS-TICKS

*>   Saved while the player rides alone, opened again.
     PERFORM LEAVE-AND-REOPEN
     PERFORM FIND-BOAT
     MOVE "45-1 7.2: the boat of a lone rider is not among the world's entities when the world opens" TO WS-CASE
     MOVE 0 TO WS-E
     MOVE WS-BOATS TO WS-O
     PERFORM CHECK-N

     MOVE "45-3 3.3: the rider's file holds RootVehicle with the boat as its Entity" TO WS-CASE
     CALL "PERSIST-UUID-TEXT" USING WS-PLAYER-UUID WS-UUID-TEXT
     MOVE SPACES TO WS-PATH
     IF CW-LAYOUT = 1
         STRING "build/core-test-world/players/data/" WS-UUID-TEXT ".dat" DELIMITED BY SIZE INTO WS-PATH
     ELSE
         STRING "build/core-test-world/players/" WS-UUID-TEXT ".dat" DELIMITED BY SIZE INTO WS-PATH
     END-IF
     CALL "TEST-NBT-FILE" USING WS-PATH PB-BUFFER WS-ROOT
     MOVE "RootVehicle.Entity.id" TO WS-NBT-PATH
     CALL "TEST-NBT-GET" USING PB-BUFFER WS-ROOT WS-NBT-PATH WS-TEXT
     MOVE "T" TO TL-MODE
     PERFORM NAME-CASE
     MOVE "minecraft:oak_boat" TO TL-EXPECTED
     MOVE WS-TEXT TO TL-OBSERVED
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "N" TO TL-MODE

     CALL "TEST-JOIN-UNDRAINED" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     CALL "TEST-DRAIN-PACKET" USING WS-CONN WS-SET-PASSENGERS PB-BUFFER WS-FOUND
     PERFORM FIND-BOAT
     MOVE "45-3 7 step 8: the player who left riding rides the boat again after the join (one boat, rider and vehicle linked)" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         IF WS-BOATS = 1 AND EN-RIDER(WS-B) = WS-P AND EN-VEHICLE(PL-ENTITY-ROW(WS-P)) = WS-B AND EN-BT-KIND(WS-B) = 1
             MOVE 1 TO WS-O
         END-IF
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N

     MOVE "44-8 3.6: the returned rider is on the seat (feet 0.1875 - 0.6 over the boat's y, at its x and z), not below it" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         COMPUTE WS-O ROUNDED = (PL-Y(WS-P) - EN-Y(WS-B)) * 10000
         IF FUNCTION ABS(PL-X(WS-P) - EN-X(WS-B)) > 0.0001 OR FUNCTION ABS(PL-Z(WS-P) - EN-Z(WS-B)) > 0.0001
             MOVE 999999 TO WS-O
         END-IF
     END-IF
     MOVE -4125 TO WS-E
     PERFORM CHECK-N

     MOVE "44-8 16.1: the join sends the rider's client Set Passengers of the boat with the rider's entity id" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-FOUND = 1 AND WS-B > 0
*>       the packet as TEST-DRAIN-PACKET hands it over: its id first
         MOVE 0 TO PB-POS
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-V1
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-V1
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-V2
         CALL "PB-GET-VARINT" USING PB-BUFFER WS-V3
         IF WS-V1 = EN-ID(WS-B) AND WS-V2 = 1 AND WS-V3 = PL-ENTITY-ID(WS-P)
             MOVE 1 TO WS-O
         END-IF
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N

*>   Two players in the boat: the first leaves, the boat stays with the second.
     CALL "TEST-JOIN" USING WS-BOB WS-BOB-LENGTH WS-CONN2
     MOVE CN-PLAYER(WS-CONN2) TO WS-Q
     MOVE 0 TO WS-O
     IF WS-B > 0
         CALL "TEST-INTERACT" USING WS-CONN2 EN-ID(WS-B) WS-HAND WS-NO-SNEAK
         CALL "CORE-CONN-CLOSED" USING WS-CONN
         PERFORM FIND-BOAT
         IF WS-B > 0
             IF WS-BOATS = 1 AND EN-RIDER(WS-B) = WS-Q AND EN-RIDER2(WS-B) = 0 AND EN-VEHICLE(PL-ENTITY-ROW(WS-Q)) = WS-B
                 MOVE 1 TO WS-O
             END-IF
         END-IF
     END-IF
     MOVE "45-3 3.3: a rider who leaves a boat with two players stops riding; the boat stays with the other player" TO WS-CASE
     MOVE 1 TO WS-E
     PERFORM CHECK-N

     CALL "CORE-CONN-CLOSED" USING WS-CONN2
     PERFORM FIND-BOAT
     MOVE "45-3 3.3: the boat of a lone rider who leaves is removed from the world with the player" TO WS-CASE
     MOVE 0 TO WS-E
     MOVE WS-BOATS TO WS-O
     PERFORM CHECK-N

     CALL "TEST-JOIN" USING WS-BOB WS-BOB-LENGTH WS-CONN2
     MOVE CN-PLAYER(WS-CONN2) TO WS-Q
     PERFORM FIND-BOAT
     MOVE "45-3 3.3: the lone rider who comes back in the same session rides the boat again (one boat)" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         IF WS-BOATS = 1 AND EN-RIDER(WS-B) = WS-Q AND EN-VEHICLE(PL-ENTITY-ROW(WS-Q)) = WS-B
             MOVE 1 TO WS-O
         END-IF
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N
     CALL "CORE-CONN-CLOSED" USING WS-CONN2

*>   A vehicle that is a mob: a tamed, saddled horse with its lone rider.
     CALL "TEST-JOIN" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     MOVE "minecraft:horse" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-HORSE-TYPE WS-ENTITY-ROW WS-STATUS
     COMPUTE WS-PX = PL-X(WS-P) - 2.5
     CALL "MOB-SPAWN" USING WS-DIM WS-HORSE-TYPE WS-PX WS-PY WS-PZ WS-MOB-YAW WS-B
     MOVE 1 TO EN-TAMED(WS-B) EN-SADDLE(WS-B)
     MOVE EN-UUID(WS-B) TO WS-U1
     CALL "MOB-RIDE-START" USING WS-P WS-B WS-STARTED
     PERFORM LEAVE-AND-REOPEN
     PERFORM FIND-BOAT
     MOVE "45-1 7.2: the horse of a lone rider is not among the world's entities when the world opens" TO WS-CASE
     COMPUTE WS-E = 1 - WS-STARTED
     MOVE WS-BOATS TO WS-O
     PERFORM CHECK-N
     CALL "TEST-JOIN" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     PERFORM FIND-BOAT
     MOVE "45-3 7 step 8: the player who left riding a horse rides it again after the join (one horse, tamed and saddled as it was)" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         IF WS-BOATS = 1 AND EN-RIDER(WS-B) = WS-P AND EN-VEHICLE(PL-ENTITY-ROW(WS-P)) = WS-B AND EN-TAMED(WS-B) = 1 AND EN-SADDLE(WS-B) = 1
             MOVE 1 TO WS-O
         END-IF
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N
*>   the rider gets off (the horse stays in the world), then leaves
     IF WS-O = 1
         CALL "MOB-RIDE-STOP" USING WS-B
     END-IF
     CALL "CORE-CONN-CLOSED" USING WS-CONN

*>   The limit of the stored RootVehicle (1024 bytes, tickets/CC-0159): a boat whose save is longer (one tag of 895 characters among its Tags) stays in its chunk,
*>   so nothing of it is lost; its rider comes back without riding.
     CALL "TEST-JOIN" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     MOVE "minecraft:oak_boat" TO WS-KEY
     COMPUTE WS-PX = PL-X(WS-P) + 1.5
     CALL "BOAT-SPAWN" USING WS-DIM WS-PX WS-PY WS-PZ WS-YAW WS-KEY WS-B
     MOVE EN-UUID(WS-B) TO WS-U1
     MOVE 1 TO EK-TAG-COUNT(WS-B)
     MOVE 897 TO EK-TAG-LEN(WS-B)
     MOVE ALL "a" TO EK-TAG-RAW(WS-B)
     MOVE X"037F" TO EK-TAG-RAW(WS-B)(1:2)
     CALL "BOAT-USE" USING WS-P WS-B WS-STARTED
     PERFORM LEAVE-AND-REOPEN
     PERFORM FIND-BOAT
     MOVE "CC-0159: a ridden boat whose save does not fit the stored RootVehicle is among the world's entities when the world opens" TO WS-CASE
     MOVE 1 TO WS-E
     MOVE WS-BOATS TO WS-O
     PERFORM CHECK-N
     CALL "TEST-JOIN" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     PERFORM FIND-BOAT
     MOVE "CC-0159: that boat is one boat with its tag after the join, a boat that can be boarded; its rider does not ride it" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         IF WS-BOATS = 1 AND EN-RIDER(WS-B) = 0 AND EN-VEHICLE(PL-ENTITY-ROW(WS-P)) = 0 AND EK-TAG-LEN(WS-B) = 897
             CALL "BOAT-USE" USING WS-P WS-B WS-O
         END-IF
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N
*>   that boat leaves the world before the next case
     IF WS-O = 1
         CALL "MOB-RIDE-STOP" USING WS-B
         CALL "ENTITY-REMOVE" USING WS-B
     END-IF
     CALL "CORE-CONN-CLOSED" USING WS-CONN

*>   Two players in a boat: the second leaves, the boat stays with the first.
     CALL "TEST-JOIN" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     MOVE "minecraft:oak_boat" TO WS-KEY
     COMPUTE WS-PX = PL-X(WS-P) + 3.5
     CALL "BOAT-SPAWN" USING WS-DIM WS-PX WS-PY WS-PZ WS-YAW WS-KEY WS-B
     MOVE EN-UUID(WS-B) TO WS-U1
     CALL "BOAT-USE" USING WS-P WS-B WS-STARTED
     CALL "TEST-JOIN" USING WS-BOB WS-BOB-LENGTH WS-CONN2
     MOVE CN-PLAYER(WS-CONN2) TO WS-Q
*>   Bob comes back in the boat he left in: he gets off it, then boards Alice's
     MOVE EN-VEHICLE(PL-ENTITY-ROW(WS-Q)) TO WS-I
     IF WS-I > 0
         CALL "MOB-RIDE-STOP" USING WS-I
         CALL "ENTITY-REMOVE" USING WS-I
     END-IF
     MOVE PL-X(WS-P) TO PL-X(WS-Q)
     MOVE PL-Y(WS-P) TO PL-Y(WS-Q)
     MOVE PL-Z(WS-P) TO PL-Z(WS-Q)
     CALL "BOAT-USE" USING WS-Q WS-B WS-STARTED
     CALL "CORE-CONN-CLOSED" USING WS-CONN2
     PERFORM FIND-BOAT
     MOVE "45-3 3.3: the second rider of a boat with two players leaves; the boat stays with the first, who rides it alone" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         IF WS-BOATS = 1 AND WS-STARTED = 1 AND EN-RIDER(WS-B) = WS-P AND EN-RIDER2(WS-B) = 0 AND EN-VEHICLE(PL-ENTITY-ROW(WS-P)) = WS-B
             MOVE 1 TO WS-O
         END-IF
         CALL "MOB-RIDE-STOP" USING WS-B
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N
     CALL "CORE-CONN-CLOSED" USING WS-CONN

*>   A player file with a RootVehicle that this core did not write (a key the core does not know beside Attach and Entity): the boat is loaded and ridden.
     MOVE 1 TO WS-ATTACH-INT(1)
     MOVE 2 TO WS-ATTACH-INT(2)
     MOVE 3 TO WS-ATTACH-INT(3)
     MOVE 4 TO WS-ATTACH-INT(4)
     CALL "ENTITY-UUID-BYTES" USING WS-ATTACH-INTS WS-U1
     MOVE SPACES TO WS-SNBT
     STRING '{RootVehicle:{Other:1b,Attach:[I;1,2,3,4],Entity:{id:"minecraft:oak_boat",UUID:[I;1,2,3,4],'
         'Pos:[8.5d,70.0d,8.5d],Motion:[0.0d,0.0d,0.0d],Rotation:[0.0f,0.0f]}}}' DELIMITED BY SIZE INTO WS-SNBT
     PERFORM FILE-AND-JOIN
     MOVE "45-3 7 step 8: the RootVehicle of a player file is loaded on the join and the player rides the boat Attach names" TO WS-CASE
     MOVE 0 TO WS-O
     IF WS-B > 0
         IF WS-BOATS = 1 AND EN-RIDER(WS-B) = WS-P AND EN-VEHICLE(PL-ENTITY-ROW(WS-P)) = WS-B AND EN-BT-KIND(WS-B) = 1
             MOVE 1 TO WS-O
         END-IF
         CALL "MOB-RIDE-STOP" USING WS-B
         CALL "ENTITY-REMOVE" USING WS-B
     END-IF
     MOVE 1 TO WS-E
     PERFORM CHECK-N
     CALL "CORE-CONN-CLOSED" USING WS-CONN
*>   Attach names no entity of the RootVehicle: the loaded boat is discarded and the player rides nothing.
     MOVE SPACES TO WS-SNBT
     STRING '{RootVehicle:{Attach:[I;9,9,9,9],Entity:{id:"minecraft:oak_boat",UUID:[I;1,2,3,4],'
         'Pos:[8.5d,70.0d,8.5d],Motion:[0.0d,0.0d,0.0d],Rotation:[0.0f,0.0f]}}}' DELIMITED BY SIZE INTO WS-SNBT
     PERFORM FILE-AND-JOIN
     MOVE "45-3 7 step 8: a RootVehicle whose Attach names none of its entities leaves no boat and no riding (boats*10 + vehicle row of the player)" TO WS-CASE
     COMPUTE WS-O = WS-BOATS * 10 + EN-VEHICLE(PL-ENTITY-ROW(WS-P))
     MOVE 0 TO WS-E
     PERFORM CHECK-N
     MOVE "45-3 7 step 8: the RootVehicle is spent by the join (kept length of the known row)" TO WS-CASE
     MOVE KK-ROOT-LEN(WS-KNOWN) TO WS-O
     MOVE 0 TO WS-E
     PERFORM CHECK-N
     CALL "CORE-CONN-CLOSED" USING WS-CONN.

*> Alice (out of the world) gets the player file of WS-SNBT, then joins: WS-P her row, WS-B / WS-BOATS the boat of WS-U1.
 FILE-AND-JOIN.
     CALL "PLAYER-SNBT" USING WS-SNBT PB-BUFFER
     CALL "PERSIST-UUID-TEXT" USING WS-PLAYER-UUID WS-UUID-TEXT
     MOVE SPACES TO WS-SUFFIX
     IF CW-LAYOUT = 1
         STRING "/players/data/" WS-UUID-TEXT ".dat" DELIMITED BY SIZE INTO WS-SUFFIX
     ELSE
         STRING "/players/" WS-UUID-TEXT ".dat" DELIMITED BY SIZE INTO WS-SUFFIX
     END-IF
     CALL "PERSIST-PATH" USING WS-SUFFIX WS-FILE-PATH WS-FILE-LENGTH
     CALL "PERSIST-WRITE-FILE" USING WS-FILE-PATH WS-FILE-LENGTH PB-BUFFER
     CALL "PLAYER-DAT-READ" USING WS-PLAYER-UUID WS-KNOWN
     CALL "TEST-JOIN" USING WS-ALICE WS-ALICE-LENGTH WS-CONN
     MOVE CN-PLAYER(WS-CONN) TO WS-P
     PERFORM FIND-BOAT.

*> The quit-world control of the client (SP-QUIT: CORE-STOP saves with the player in play, then the connection closes), then the world opened as the client opens a saved one.
 LEAVE-AND-REOPEN.
*>   the chunk of the vehicle (WS-U1) before the stop: loaded after the open, so its stored entities enter the table (CC-0219, 18 section 6.11.3)
     PERFORM FIND-BOAT
     MOVE 0 TO WS-VC-NOTED
     IF WS-B > 0
         MOVE 1 TO WS-VC-NOTED
         MOVE EN-DIM(WS-B) TO WS-VC-DIM
         COMPUTE WS-VC-X = FUNCTION INTEGER(EN-X(WS-B) / 16)
         COMPUTE WS-VC-Z = FUNCTION INTEGER(EN-Z(WS-B) / 16)
     END-IF
     CALL "CORE-STOP" USING WS-REASON
     CALL "CORE-CONN-CLOSED" USING WS-CONN
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE "cobolcraft" TO CS-WORLD-TYPE
     MOVE WS-DIR TO CS-GENERATED-DIR
     MOVE 0 TO CS-DEFAULT-MODE
     MOVE 2 TO CS-VIEW-DISTANCE
     MOVE 0 TO CS-HOSTILE-MOBS
     CALL "CORE-WORLD-OPEN" USING WS-WORLD CORE-SETTINGS WS-CREATED
     IF WS-VC-NOTED = 1
         CALL "WORLD-CHUNK-LOAD" USING WS-VC-DIM WS-VC-X WS-VC-Z WS-VC-ROW
     END-IF.

*> WS-B: the tracker row with the boat's UUID (0 none); WS-BOATS: how many rows have it.
 FIND-BOAT.
     MOVE 0 TO WS-B WS-BOATS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-UUID(WS-I) = WS-U1
             MOVE WS-I TO WS-B
             ADD 1 TO WS-BOATS
         END-IF
     END-PERFORM.

 NAME-CASE.
     MOVE SPACES TO TL-CASE
     STRING "acceptance CC-0155 " FUNCTION TRIM(WS-CASE) " (" FUNCTION TRIM(WS-TYPE) ")" DELIMITED BY SIZE INTO TL-CASE.

 CHECK-N.
     PERFORM NAME-CASE
     MOVE WS-E TO TL-EXPECTED-N
     MOVE WS-O TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.
 END PROGRAM ACC-CC0155-BOAT-RELOAD.
 COPY CORETEST.
 COPY MOBSPTEST.
 COPY ENTSNBT.
