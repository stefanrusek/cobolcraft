*> Entities leave the entity table with their chunk and come back with it (docs/protocol 18 section 6.11.3, 6.11.1; CC-0219). The set of the chunks whose entities are
*> in the table is core/copy/ENTCHUNKS.cpy. A chunk that is loaded enters the set and the entities its entities/ payload holds enter the table (ENTITY-CHUNK-RESTORE,
*> from WORLD-CHUNK-LOAD-MODE). A chunk of the set that is more than the view distance + 2 chunks (Chebyshev, from the chunk cache center) from every player of its
*> dimension is HIDDEN (18 6.11.1 step 3): its entities that are saved at the chunk (ENTITY-SAVED-HERE), with their passengers, are written to its payload and leave
*> the table, and the chunk leaves the set (ENTITY-CHUNKS-UNLOAD, in the tick after a chunk cache center moved). A restored entity is a new entity of the table: it
*> gets a new network id; its UUID and its saved state are those of the payload (unsaved state, such as the idle counter, starts again).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EC-FIND.
*> USING dimension row, chunk x, chunk z, index out (BINARY-LONG): the chunk's entry of the set, 0 when it is not in the set.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENTCHUNKS.
 01 WS-I                   BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-AT                   BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-AT.
     MOVE L-DIM TO WS-DIM
     MOVE L-CX TO WS-CX
     MOVE L-CZ TO WS-CZ
     MOVE 0 TO L-AT
     PERFORM VARYING WS-I FROM EC-COUNT BY -1 UNTIL WS-I < 1
         IF EC-X(WS-I) = WS-CX AND EC-Z(WS-I) = WS-CZ AND EC-DIM(WS-I) = WS-DIM
             MOVE WS-I TO L-AT
             EXIT PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM EC-FIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EC-ROOM.
*> No parameters: a set that holds EC-MAX chunks is fatal (the chunk cache holds at most 4096 chunks, and the set those within the view distance + 2 of a player).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENTCHUNKS.
 01 WS-FATAL               PIC X(48) VALUE Z"entity chunks: 16384 chunks hold entities".
 PROCEDURE DIVISION.
     IF EC-COUNT >= EC-MAX
         CALL STATIC "cc_fatal" USING BY REFERENCE WS-FATAL
     END-IF
     GOBACK.
 END PROGRAM EC-ROOM.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-CHUNK-RESTORE.
*> USING dimension row, chunk x, chunk z (BINARY-LONG): when the chunk is not in the set, it enters it, and every entity of its entities/ payload enters the table
*> (ENTITY-NBT-READ; an entity whose UUID the table holds already is refused there, 45-1 section 6). Nothing when it is in the set.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY ENTCHUNKS.
 COPY PROTO.
 01 WS-READY               PIC 9 VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-ENTITIES            PIC X(8) VALUE "entities".
 01 WS-DIR                 PIC X(1024).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ.
     MOVE L-DIM TO WS-DIM
     MOVE L-CX TO WS-CX
     MOVE L-CZ TO WS-CZ
     CALL "EC-FIND" USING WS-DIM WS-CX WS-CZ WS-AT
     IF WS-AT > 0
         GOBACK
     END-IF
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "EC-ROOM"
     ADD 1 TO EC-COUNT
     MOVE EC-COUNT TO WS-AT
     MOVE WS-DIM TO EC-DIM(WS-AT)
     MOVE WS-CX TO EC-X(WS-AT)
     MOVE WS-CZ TO EC-Z(WS-AT)
     MOVE 0 TO EC-STORED(WS-AT)
     CALL "PERSIST-DIM-DIR" USING WS-DIM WS-ENTITIES WS-DIR WS-LENGTH
     CALL "PB-RESET" USING PB-BUFFER
     CALL "REGION-READ" USING WS-DIR WS-LENGTH WS-CX WS-CZ PB-BUFFER WS-OUTCOME
     IF WS-OUTCOME = 0
         MOVE 1 TO EC-STORED(WS-AT)
         CALL "ENTITY-NBT-READ" USING WS-DIM PB-BUFFER WS-OUTCOME
     END-IF
     GOBACK.
 END PROGRAM ENTITY-CHUNK-RESTORE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-CHUNK-WRITE.
*> USING set index (BINARY-LONG): the chunk's entities/ payload is written from the table (ENTITY-NBT-WRITE-MERGE: the entities saved at the chunk, then the entities
*> of the old payload the core cannot hold, 07 section 10.7). When that is no entity at all the chunk's entry is emptied instead (REGION-CLEAR: the game stores an
*> empty entry, not an empty Entities list, 07 section 10.6), and the chunk has no payload any more. The callers write a chunk only when the table holds an entity
*> there or the chunk has a payload. Only a world of the 26.3 layout (CW-LAYOUT 1) keeps the old payload's entities (07 section 10.7 item 3, the round trip of section 10);
*> in the CobolCraft layout (07 section 9.3) the payload is exactly what the table holds, and with nothing there the chunk reads as absent.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY ENTCHUNKS.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==WK-==.
 01 WS-READY               PIC 9 VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-ENTITIES            PIC X(8) VALUE "entities".
 01 WS-DIR                 PIC X(1024).
 01 WS-PATH                PIC X(1100).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-FRAMING             BINARY-LONG VALUE 1.
 01 WS-TYPE                BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-HERE                BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-UNKNOWN             BINARY-LONG.
 01 WS-POS                 BINARY-LONG.
 01 WS-SLICES.
    05 WS-SLICE OCCURS 256 TIMES.
       10 WS-SLICE-START   BINARY-LONG.
       10 WS-SLICE-END     BINARY-LONG.
 LINKAGE SECTION.
 01 L-AT                   BINARY-LONG.
 PROCEDURE DIVISION USING L-AT.
     MOVE L-AT TO WS-AT
     MOVE EC-DIM(WS-AT) TO WS-DIM
     MOVE EC-X(WS-AT) TO WS-CX
     MOVE EC-Z(WS-AT) TO WS-CZ
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         CALL "PB-INIT" USING WK-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PERSIST-DIM-DIR" USING WS-DIM WS-ENTITIES WS-DIR WS-LENGTH
     MOVE 0 TO WS-FOUND
     IF EC-STORED(WS-AT) = 1 AND CW-LAYOUT = 1
         CALL "PB-RESET" USING WK-BUFFER
         CALL "REGION-READ" USING WS-DIR WS-LENGTH WS-CX WS-CZ WK-BUFFER WS-OUTCOME
         IF WS-OUTCOME = 0
             CALL "NBT-READ-ROOT" USING WK-BUFFER WS-FRAMING WS-TYPE
             MOVE 1 TO WS-FOUND
         END-IF
     END-IF
     MOVE 0 TO WS-COUNT WS-UNKNOWN
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > EN-COUNT OR WS-COUNT > 0
         CALL "ENTITY-SAVED-HERE" USING WS-ROW WS-DIM WS-CX WS-CZ WS-HERE
         ADD WS-HERE TO WS-COUNT
     END-PERFORM
     IF WS-FOUND = 1
         MOVE WK-POS TO WS-POS
         CALL "ENTITY-UNKNOWN-SCAN" USING WK-BUFFER WS-SLICES WS-UNKNOWN
         MOVE WS-POS TO WK-POS
     END-IF
     MOVE WS-DIR TO WS-PATH
     IF WS-COUNT + WS-UNKNOWN = 0
         CALL "REGION-CLEAR" USING WS-DIR WS-LENGTH WS-CX WS-CZ WS-OUTCOME
         MOVE 0 TO EC-STORED(WS-AT)
     ELSE
         CALL "PB-RESET" USING PB-BUFFER
         CALL "ENTITY-NBT-WRITE-MERGE" USING WS-DIM WS-CX WS-CZ PB-BUFFER WK-BUFFER WS-FOUND
         CALL "REGION-WRITE" USING WS-DIR WS-LENGTH WS-CX WS-CZ PB-BUFFER WS-OUTCOME
         MOVE 1 TO EC-STORED(WS-AT)
     END-IF
     CALL "PERSIST-WRITE-CHECK" USING WS-OUTCOME WS-PATH WS-LENGTH
     GOBACK.
 END PROGRAM ENTITY-CHUNK-WRITE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-UNLOAD-TREE.
*> USING tracker row (an entity saved at its chunk): the entity and the mobs that ride it (ENTITY-TREE-CHAIN) leave the table, the top passenger first (Remove Entities
*> to the players who have them). They leave as unloaded entities (removal reason UNLOADED_TO_CHUNK): the riding links are cleared first, so no dismount is posted.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-DEPTH               BINARY-LONG.
 01 WS-CHAIN-TABLE.
    05 WS-CHAIN            BINARY-LONG OCCURS 8 TIMES.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE L-ROW TO WS-ROW
     CALL "ENTITY-TREE-CHAIN" USING WS-ROW WS-CHAIN-TABLE WS-DEPTH
     PERFORM VARYING WS-D FROM WS-DEPTH BY -1 UNTIL WS-D < 1
         MOVE WS-CHAIN(WS-D) TO WS-R
         MOVE 0 TO EN-MOUNT(WS-R) EN-MOUNT-ID(WS-R) EN-PASS(WS-R)
         CALL "ENTITY-REMOVE" USING WS-R
     END-PERFORM
     GOBACK.
 END PROGRAM ENTITY-UNLOAD-TREE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-CHUNK-STORE.
*> USING dimension row, chunk x, chunk z, has (BINARY-LONG; a HIDDEN chunk, has 1 when the table holds an entity saved at it): a chunk that is not in the set first
*> takes in its stored entities (ENTITY-CHUNK-RESTORE, so the payload written from the table keeps them); the payload is written (ENTITY-CHUNK-WRITE) when the chunk
*> has entities or a payload, its entities leave the table (ENTITY-UNLOAD-TREE) and it leaves the set (the last entry takes its place).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY ENTCHUNKS.
 01 WS-DIM                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-HAS                 BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-HERE                BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-HAS                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-HAS.
     MOVE L-DIM TO WS-DIM
     MOVE L-CX TO WS-CX
     MOVE L-CZ TO WS-CZ
     MOVE L-HAS TO WS-HAS
     CALL "ENTITY-CHUNK-RESTORE" USING WS-DIM WS-CX WS-CZ
     CALL "EC-FIND" USING WS-DIM WS-CX WS-CZ WS-AT
     IF WS-HAS = 1 OR EC-STORED(WS-AT) = 1
         CALL "ENTITY-CHUNK-WRITE" USING WS-AT
     END-IF
     IF WS-HAS = 1
         PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > EN-COUNT
             CALL "ENTITY-SAVED-HERE" USING WS-ROW WS-DIM WS-CX WS-CZ WS-HERE
             IF WS-HERE = 1
                 CALL "ENTITY-UNLOAD-TREE" USING WS-ROW
             END-IF
         END-PERFORM
     END-IF
     MOVE EC-ENTRY(EC-COUNT) TO EC-ENTRY(WS-AT)
     SUBTRACT 1 FROM EC-COUNT
     GOBACK.
 END PROGRAM ENTITY-CHUNK-STORE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. EC-FAR.
*> USING dimension row, chunk x, chunk z, far out (BINARY-LONG): 1 when the chunk is more than the view distance + 2 chunks (Chebyshev) from the chunk cache center of
*> every player in that dimension (18 6.11.1: loading level above 33, visibility HIDDEN), else 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-REACH               BINARY-LONG.
 LINKAGE SECTION.
 COPY COREAPI.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-FAR                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-FAR.
     SET ADDRESS OF CORE-SETTINGS TO ADDRESS OF CW-SETTINGS
     COMPUTE WS-REACH = CS-VIEW-DISTANCE + 2
     MOVE 1 TO L-FAR
     PERFORM VARYING WS-PLAYER FROM 1 BY 1 UNTIL WS-PLAYER > CORE-MAX-PLAYERS OR L-FAR = 0
         IF PL-USED(WS-PLAYER) = 1 AND PL-DIM(WS-PLAYER) = L-DIM
                 AND FUNCTION ABS(L-CX - PL-CENTER-X(WS-PLAYER)) <= WS-REACH
                 AND FUNCTION ABS(L-CZ - PL-CENTER-Z(WS-PLAYER)) <= WS-REACH
             MOVE 0 TO L-FAR
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM EC-FAR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-CHUNKS-UNLOAD.
*> No parameters (CORE-TICK, after the entity and block entity passes): when a chunk cache center moved since the last pass (EC-DUE), every HIDDEN chunk (EC-FAR)
*> where the table holds an entity saved at the chunk (in the set or not: an entity that went there) and every other HIDDEN chunk of the set is stored
*> (ENTITY-CHUNK-STORE); then every cached chunk near a player that is not in the set takes its stored entities back (ENTITY-CHUNK-RESTORE).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY ENTCHUNKS.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-HAS                 BINARY-LONG.
 01 WS-FAR                 BINARY-LONG.
 01 WS-HERE                BINARY-LONG.
 01 WS-SEEN                BINARY-LONG.
 01 WS-CAND-N              BINARY-LONG.
*> at most one candidate per row of the table and one per chunk of the set
 01 WS-CANDIDATES.
    05 WS-CAND OCCURS 17408 TIMES.
       10 WS-C-DIM         BINARY-LONG.
       10 WS-C-X           BINARY-LONG.
       10 WS-C-Z           BINARY-LONG.
       10 WS-C-HAS         BINARY-LONG.
 PROCEDURE DIVISION.
     IF EC-DUE = 0
         GOBACK
     END-IF
     MOVE 0 TO EC-DUE WS-CAND-N
     MOVE 1 TO WS-HAS
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > EN-COUNT
         IF EN-USED(WS-ROW) = 1 AND EN-PLAYER(WS-ROW) = 0 AND EN-DIM(WS-ROW) > 0
             MOVE EN-DIM(WS-ROW) TO WS-DIM
             COMPUTE WS-CX = FUNCTION INTEGER(EN-X(WS-ROW) / 16)
             COMPUTE WS-CZ = FUNCTION INTEGER(EN-Z(WS-ROW) / 16)
             CALL "EC-FAR" USING WS-DIM WS-CX WS-CZ WS-FAR
             IF WS-FAR = 1
                 CALL "ENTITY-SAVED-HERE" USING WS-ROW WS-DIM WS-CX WS-CZ WS-HERE
                 IF WS-HERE = 1
                     PERFORM ADD-CANDIDATE
                 END-IF
             END-IF
         END-IF
     END-PERFORM
     MOVE 0 TO WS-HAS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EC-COUNT
         MOVE EC-DIM(WS-I) TO WS-DIM
         MOVE EC-X(WS-I) TO WS-CX
         MOVE EC-Z(WS-I) TO WS-CZ
         CALL "EC-FAR" USING WS-DIM WS-CX WS-CZ WS-FAR
         IF WS-FAR = 1
             PERFORM ADD-CANDIDATE
         END-IF
     END-PERFORM
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > WS-CAND-N
         MOVE WS-C-DIM(WS-K) TO WS-DIM
         MOVE WS-C-X(WS-K) TO WS-CX
         MOVE WS-C-Z(WS-K) TO WS-CZ
         MOVE WS-C-HAS(WS-K) TO WS-HAS
         CALL "ENTITY-CHUNK-STORE" USING WS-DIM WS-CX WS-CZ WS-HAS
     END-PERFORM
*>   a chunk that stayed in the chunk cache while its entities were stored (its dimension was left, then entered again) takes them back once it is near a player again: its
*>   load does not run again (CC-0224)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > CK-COUNT
         IF CK-USED(WS-I) = 1
             MOVE CK-DIM(WS-I) TO WS-DIM
             MOVE CK-X(WS-I) TO WS-CX
             MOVE CK-Z(WS-I) TO WS-CZ
             CALL "EC-FAR" USING WS-DIM WS-CX WS-CZ WS-FAR
             IF WS-FAR = 0
                 CALL "ENTITY-CHUNK-RESTORE" USING WS-DIM WS-CX WS-CZ
             END-IF
         END-IF
     END-PERFORM
     GO TO MAIN-EXIT.

*> The chunk (WS-DIM, WS-CX, WS-CZ) with the flag WS-HAS joins the candidates unless it is one already.
 ADD-CANDIDATE.
     MOVE 0 TO WS-SEEN
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > WS-CAND-N OR WS-SEEN = 1
         IF WS-C-X(WS-K) = WS-CX AND WS-C-Z(WS-K) = WS-CZ AND WS-C-DIM(WS-K) = WS-DIM
             MOVE 1 TO WS-SEEN
         END-IF
     END-PERFORM
     IF WS-SEEN = 0
         ADD 1 TO WS-CAND-N
         MOVE WS-DIM TO WS-C-DIM(WS-CAND-N)
         MOVE WS-CX TO WS-C-X(WS-CAND-N)
         MOVE WS-CZ TO WS-C-Z(WS-CAND-N)
         MOVE WS-HAS TO WS-C-HAS(WS-CAND-N)
     END-IF.

 MAIN-EXIT.
     CONTINUE.
 END PROGRAM ENTITY-CHUNKS-UNLOAD.
