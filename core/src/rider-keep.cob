*> A player's vehicle across a save, a leave and a join (CC-0155; docs/protocol/45-entity-nbt-1 sections 7.2 to 7.4, 45-entity-nbt-3 sections 3.3 and 7 step 8,
*> 45-entity-nbt-8 section 4.1). A vehicle is a tracker row with EN-RIDER (a player row; EN-RIDER2 the second player), the rider's entity has EN-VEHICLE.
*> A vehicle with exactly one player passenger belongs to that player's file: its save compound is the player's RootVehicle (KK-ROOT-RAW of the known row, the
*> payload of the compound: Attach, Entity) and it is left out of the chunk's entity list.
*>   BOAT-LOAD USING dimension, x, y, z, yaw (FLOAT-SHORT), entity id (PIC X(64)), row out      a saved boat, raft or chest variant enters the world as a boat (row 0: no boat id)
*>   RIDER-KNOWN USING player row, known row out                                                 the CORE-KNOWN row of the player's UUID (0 none)
*>   RIDER-LONE USING player row, vehicle out, lone out                                          the row the player rides (0 none); lone 1 when it is a root with that one player
*>   RIDER-KEEP USING player row, known row                                                      RootVehicle of a lone rider into the known row; none for any other player in play
*>   RIDER-ROOT-WRITE USING known row, PB-BUFFER                                                 the RootVehicle key of a player file
*>   RIDER-IN-FILE USING tracker row, flag out                                                   1 when the row is saved as the RootVehicle of its one rider
*>   ENTITY-SAVED-HERE USING tracker row, dimension, chunk x, chunk z, flag out                  1 when the row is a top-level entry of that chunk's entity list
*>   RIDER-LEAVE USING player row                                                                a leaving player stops riding; a lone rider's vehicle leaves with it
*>   RIDER-RESTORE USING player row                                                              the RootVehicle of a player who has joined: loaded, and ridden
*> A RootVehicle longer than the 1024 bytes of KK-ROOT-RAW is not kept: that vehicle stays in the chunk and the rider returns without riding (tickets/CC-0159).
*> The vehicle of a player whose vehicle itself rides an entity is not a root: it stays in the chunk.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BOAT-LOAD.
*> The 22 boat types carry everything in the type (45-8 section 4.1: no key beyond the Entity layer), so a loaded boat is made as a placed one is (BOAT-SPAWN).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KEY                 PIC X(112).
 01 WS-N                   BINARY-LONG.
 01 WS-TAIL                PIC X(5).
 01 WS-YAW                 FLOAT-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-YAW                  FLOAT-SHORT.
 01 L-ID                   PIC X(64).
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-YAW L-ID L-ROW.
     MOVE 0 TO L-ROW
     COMPUTE WS-N = FUNCTION LENGTH(FUNCTION TRIM(L-ID))
     MOVE SPACES TO WS-TAIL
     IF WS-N >= 5
         MOVE L-ID(WS-N - 4:5) TO WS-TAIL
     END-IF
     IF WS-TAIL = "_boat" OR WS-TAIL = "_raft"
         MOVE L-ID TO WS-KEY
         MOVE L-YAW TO WS-YAW
         CALL "BOAT-SPAWN" USING L-DIM L-X L-Y L-Z WS-YAW WS-KEY L-ROW
     END-IF
     GOBACK.
 END PROGRAM BOAT-LOAD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDER-KNOWN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 01 L-KNOWN                BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER L-KNOWN.
     MOVE 0 TO L-KNOWN
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > KN-COUNT
         IF KN-UUID(WS-I) = PL-UUID(L-PLAYER)
             MOVE WS-I TO L-KNOWN
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM RIDER-KNOWN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDER-LONE.
*> 45-1 section 7.2: the vehicle tree moves into the player's file when the root vehicle has exactly one player passenger.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-PASSENGER           BINARY-LONG.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 01 L-VEHICLE              BINARY-LONG.
 01 L-LONE                 BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER L-VEHICLE L-LONE.
     MOVE 0 TO L-VEHICLE L-LONE
     IF PL-ENTITY-ROW(L-PLAYER) > 0
         MOVE EN-VEHICLE(PL-ENTITY-ROW(L-PLAYER)) TO L-VEHICLE
     END-IF
     IF L-VEHICLE > 0
         CALL "ENTITY-IS-PASSENGER" USING L-VEHICLE WS-PASSENGER
         IF WS-PASSENGER = 0 AND EN-RIDER(L-VEHICLE) = L-PLAYER AND EN-RIDER2(L-VEHICLE) = 0
             MOVE 1 TO L-LONE
         END-IF
     END-IF
     GOBACK.
 END PROGRAM RIDER-LONE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDER-KEEP.
*> USING player row, known row (PLAYER-REMEMBER: every save and the leave): RootVehicle = {Attach: the UUID of the entity the player rides, Entity: the save of the
*> root vehicle with its id and its Passengers, the player left out} (45-1 section 7.4) for a lone rider, when it fits; no RootVehicle for any other player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY KKEEP.
 COPY PROTO.
 01 WS-READY               PIC 9 VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WN                     PIC X(32).
 01 WL                     BINARY-LONG.
 01 WS-FOUR                BINARY-LONG VALUE 4.
 01 WS-UUID-INTS.
    05 WS-UUID-INT         BINARY-LONG OCCURS 4 TIMES.
 01 WS-VEHICLE             BINARY-LONG.
 01 WS-LONE                BINARY-LONG.
 01 WS-SIZE                BINARY-LONG.
 01 WS-POINTER             USAGE POINTER.
 01 B-BYTES                PIC X(1024) BASED.
*> the header of the compound the payload is written in: the tag type, the name length and the 11 bytes of "RootVehicle"
 78 WS-HEADER              VALUE 14.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 01 L-KNOWN                BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER L-KNOWN.
     MOVE 0 TO KK-ROOT-LEN(L-KNOWN)
     CALL "RIDER-LONE" USING L-PLAYER WS-VEHICLE WS-LONE
     IF WS-LONE = 1
         IF WS-READY = 0
             CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
             MOVE 1 TO WS-READY
         END-IF
         CALL "PB-RESET" USING PB-BUFFER
         MOVE "RootVehicle" TO WN MOVE 11 TO WL
         CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WN WL
         MOVE "Attach" TO WN MOVE 6 TO WL
         CALL "ENTITY-UUID-INTS" USING EN-UUID(WS-VEHICLE) WS-UUID-INTS
         CALL "NBT-WRITE-INT-ARRAY" USING PB-BUFFER WN WL WS-FOUR WS-UUID-INTS
         MOVE "Entity" TO WN MOVE 6 TO WL
         CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WN WL
         CALL "ENTITY-TREE-WRITE" USING WS-VEHICLE PB-BUFFER
         CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
         COMPUTE WS-SIZE = PB-LENGTH - WS-HEADER
         IF WS-SIZE <= 1024
             SET WS-POINTER TO PB-ADDR
             SET WS-POINTER UP BY WS-HEADER
             SET ADDRESS OF B-BYTES TO WS-POINTER
             MOVE B-BYTES(1:WS-SIZE) TO KK-ROOT-RAW(L-KNOWN)(1:WS-SIZE)
             MOVE WS-SIZE TO KK-ROOT-LEN(L-KNOWN)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM RIDER-KEEP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDER-ROOT-WRITE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY KKEEP.
 01 WN                     PIC X(32).
 01 WL                     BINARY-LONG.
 01 WS-T-COMPOUND          BINARY-LONG VALUE 10.
 LINKAGE SECTION.
 01 L-KNOWN                BINARY-LONG.
 COPY PROTO.
 PROCEDURE DIVISION USING L-KNOWN PB-BUFFER.
     IF KK-ROOT-LEN(L-KNOWN) > 0
         MOVE "RootVehicle" TO WN MOVE 11 TO WL
         CALL "NBT-WRITE-HEADER" USING PB-BUFFER WS-T-COMPOUND WN WL
         CALL "PB-APPEND-BYTES" USING PB-BUFFER KK-ROOT-RAW(L-KNOWN) KK-ROOT-LEN(L-KNOWN)
     END-IF
     GOBACK.
 END PROGRAM RIDER-ROOT-WRITE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDER-IN-FILE.
*> USING tracker row, flag out: 1 when the row is the vehicle of a lone rider whose RootVehicle holds it (RIDER-KEEP ran for every player in play before the
*> entities of a save are written, WORLD-SAVE): 45-1 section 7.2, such a vehicle is not saved with its chunk.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY KKEEP.
 01 WS-VEHICLE             BINARY-LONG.
 01 WS-LONE                BINARY-LONG.
 01 WS-KNOWN               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-FLAG.
     MOVE 0 TO L-FLAG
     IF EN-USED(L-ROW) = 1 AND EN-RIDER(L-ROW) > 0
         CALL "RIDER-LONE" USING EN-RIDER(L-ROW) WS-VEHICLE WS-LONE
         CALL "RIDER-KNOWN" USING EN-RIDER(L-ROW) WS-KNOWN
         IF WS-LONE = 1 AND WS-VEHICLE = L-ROW AND WS-KNOWN > 0
             IF KK-ROOT-LEN(WS-KNOWN) > 0
                 MOVE 1 TO L-FLAG
             END-IF
         END-IF
     END-IF
     GOBACK.
 END PROGRAM RIDER-IN-FILE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-SAVED-HERE.
*> USING tracker row, dimension row, chunk x, chunk z, flag out: 1 when the row is one of the top-level compounds of that chunk's Entities list (45-1 sections 7.1
*> and 7.2): an entity of the chunk that is no player, no passenger (it is saved inside its vehicle) and no vehicle saved in a player's file.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-PASSENGER           BINARY-LONG.
 01 WS-IN-FILE             BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-DIM L-CX L-CZ L-FLAG.
     MOVE 0 TO L-FLAG
     IF EN-USED(L-ROW) = 1 AND EN-PLAYER(L-ROW) = 0 AND EN-DIM(L-ROW) = L-DIM
             AND FUNCTION INTEGER(EN-X(L-ROW) / 16) = L-CX
             AND FUNCTION INTEGER(EN-Z(L-ROW) / 16) = L-CZ
         CALL "ENTITY-IS-PASSENGER" USING L-ROW WS-PASSENGER
         CALL "RIDER-IN-FILE" USING L-ROW WS-IN-FILE
         IF WS-PASSENGER = 0 AND WS-IN-FILE = 0
             MOVE 1 TO L-FLAG
         END-IF
     END-IF
     GOBACK.
 END PROGRAM ENTITY-SAVED-HERE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDER-LEAVE.
*> USING player row (PLAYER-LEAVE, after PLAYER-REMEMBER and before the player's entity goes; 45-3 section 3.3): a player who rides stops riding; when the root
*> vehicle had that one player passenger and is held by the player's RootVehicle, the vehicle and its passengers leave the world with the player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-VEHICLE             BINARY-LONG.
 01 WS-LONE                BINARY-LONG.
 01 WS-IN-FILE             BINARY-LONG.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER.
     MOVE L-PLAYER TO WS-PLAYER
     CALL "RIDER-LONE" USING WS-PLAYER WS-VEHICLE WS-LONE
     IF WS-VEHICLE > 0
         CALL "RIDER-IN-FILE" USING WS-VEHICLE WS-IN-FILE
         IF EN-RIDER2(WS-VEHICLE) = WS-PLAYER
             CALL "MOB-RIDE-LEAVE2" USING WS-VEHICLE
         ELSE
             CALL "MOB-RIDE-STOP" USING WS-VEHICLE
         END-IF
         IF WS-IN-FILE = 1
             CALL "ENTITY-TREE-REMOVE" USING WS-VEHICLE
         END-IF
     END-IF
     GOBACK.
 END PROGRAM RIDER-LEAVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-TREE-REMOVE.
*> USING tracker row: the entity and the mobs that ride it, one on the other, leave the world (the passengers first).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-CHAIN-TABLE.
    05 WS-CHAIN            BINARY-LONG OCCURS 8 TIMES.
 01 WS-DEPTH               BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "ENTITY-TREE-CHAIN" USING L-ROW WS-CHAIN-TABLE WS-DEPTH
     PERFORM VARYING WS-D FROM WS-DEPTH BY -1 UNTIL WS-D < 1
         CALL "ENTITY-REMOVE" USING WS-CHAIN(WS-D)
     END-PERFORM
     GOBACK.
 END PROGRAM ENTITY-TREE-REMOVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RIDER-RESTORE.
*> USING player row (PLAY-JOIN, once the player's entity is in the world: 45-3 section 7 step 8): the RootVehicle of the player's file (45-3 section 3.3). Its Entity
*> is loaded into the player's dimension with its passengers, keeping its UUID; the player rides the loaded entity whose UUID is Attach (forced: no boarding test,
*> no game event) and its client gets Set Passengers. When no loaded entity has that UUID the loaded root and its passengers are discarded. The RootVehicle is spent.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY KKEEP.
 COPY PROTO.
 01 WS-READY               PIC 9 VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 1024.
 01 WN                     PIC X(32).
 01 WL                     BINARY-LONG.
 01 WS-NAME-CAPACITY       BINARY-LONG VALUE 32.
 01 WS-TYPE                BINARY-LONG.
 01 WS-KNOWN               BINARY-LONG.
 01 WS-ROOT                BINARY-LONG.
 01 WS-TARGET              BINARY-LONG.
 01 WS-ATTACH-SET          BINARY-LONG.
 01 WS-KEPT                BINARY-LONG.
 01 WS-UUID-CAPACITY       BINARY-LONG VALUE 4.
 01 WS-UUID-COUNT          BINARY-LONG.
 01 WS-UUID-INTS.
    05 WS-UUID-INT         BINARY-LONG OCCURS 4 TIMES.
 01 WS-UUID                PIC X(16).
 01 WS-CHAIN-TABLE.
    05 WS-CHAIN            BINARY-LONG OCCURS 8 TIMES.
 01 WS-DEPTH               BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER.
     CALL "RIDER-KNOWN" USING L-PLAYER WS-KNOWN
     MOVE 0 TO WS-KEPT
     IF WS-KNOWN > 0
         MOVE KK-ROOT-LEN(WS-KNOWN) TO WS-KEPT
     END-IF
     IF WS-KEPT = 0
         GOBACK
     END-IF
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PB-APPEND-BYTES" USING PB-BUFFER KK-ROOT-RAW(WS-KNOWN) KK-ROOT-LEN(WS-KNOWN)
     MOVE 0 TO KK-ROOT-LEN(WS-KNOWN) WS-ROOT WS-TARGET WS-ATTACH-SET
     PERFORM UNTIL PB-ERROR = 1
         MOVE SPACES TO WN
         CALL "NBT-READ-COMPOUND-NEXT" USING PB-BUFFER WS-TYPE WN WS-NAME-CAPACITY WL
         IF WS-TYPE = 0
             EXIT PERFORM
         END-IF
         EVALUATE TRUE
             WHEN WN = "Attach" AND WS-TYPE = 11
                 CALL "NBT-READ-INT-ARRAY" USING PB-BUFFER WS-UUID-CAPACITY WS-UUID-COUNT WS-UUID-INTS
                 IF WS-UUID-COUNT = 4
                     MOVE 1 TO WS-ATTACH-SET
                     CALL "ENTITY-UUID-BYTES" USING WS-UUID-INTS WS-UUID
                 END-IF
             WHEN WN = "Entity" AND WS-TYPE = 10
                 CALL "ENTITY-NBT-TREE" USING PL-DIM(L-PLAYER) PB-BUFFER WS-ROOT
             WHEN OTHER
                 CALL "NBT-READ-SKIP" USING PB-BUFFER WS-TYPE
         END-EVALUATE
     END-PERFORM
     IF WS-ROOT = 0
         GOBACK
     END-IF
     CALL "ENTITY-TREE-CHAIN" USING WS-ROOT WS-CHAIN-TABLE WS-DEPTH
     PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > WS-DEPTH
         IF WS-ATTACH-SET = 1 AND EN-UUID(WS-CHAIN(WS-D)) = WS-UUID
             MOVE WS-CHAIN(WS-D) TO WS-TARGET
         END-IF
     END-PERFORM
     IF WS-TARGET = 0
         CALL "ENTITY-TREE-REMOVE" USING WS-ROOT
         GOBACK
     END-IF
     MOVE L-PLAYER TO EN-RIDER(WS-TARGET)
     MOVE WS-TARGET TO EN-VEHICLE(PL-ENTITY-ROW(L-PLAYER))
     CALL "MOB-RIDE-SYNC" USING WS-TARGET
     CALL "MOB-RIDE-SEND" USING WS-TARGET
     GOBACK.
 END PROGRAM RIDER-RESTORE.
