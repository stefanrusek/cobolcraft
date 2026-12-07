*> Per-dimension chunk cache and block access (data-model §2, §3; CORESTATE.cpy CORE-CHUNKS,
*> CELLS.cpy). Dimensions are rows of DIMENSIONS.cpy. Chunk coordinates are block >> 4 (floor
*> division by 16); a chunk is generated on first access (WORLD-CHUNK-LOAD) and lit when it is first
*> asked for whole (WORLD-CHUNK; the light engine, L32-LIGHT-ROW of light-32g.cob) by the dimension's generator (WORLDGEN-DIM-CHUNK).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-RESET.
*> No parameters: the light engine forgets its columns (L32-CACHE-RESET) and the memory of every cached chunk is freed (called by CORE-WORLD-OPEN when a world was
*> already open; CORE-WORLD-OPEN then empties CORE-CHUNKS).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-ROW                 BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "L32-CACHE-RESET"
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > CK-COUNT
         IF CK-USED(WS-ROW) = 1
             FREE CK-ADDR(WS-ROW)
             MOVE 0 TO CK-USED(WS-ROW)
         END-IF
     END-PERFORM
     CALL "BE-RESET"
*>   the end gateway entities are the open world's (CC-0200)
     CALL "END-GATEWAY-RESET"
     CALL "GEN-QUEUE-RESET"
     GOBACK.
 END PROGRAM WORLD-RESET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-FIND.
*> USING dim, chunk x, chunk z, row out (BINARY-LONG): the cache row of that chunk, 0 when it is not
*> loaded. Bucket = (73 * chunk x + 1031 * chunk z + 7 * dim) mod 4096, + 1.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-HASH                BINARY-DOUBLE.
*> The row the last successful find returned, for the next find of the same chunk (a mob's pathing asks for the one chunk thousands of times a tick): taken only while
*> that row is in use and holds that chunk, so a chunk released since, or its row taken by another chunk, is found by the chain as before.
 01 WS-LAST-DIM            BINARY-LONG VALUE 0.
 01 WS-LAST-CX             BINARY-LONG VALUE 0.
 01 WS-LAST-CZ             BINARY-LONG VALUE 0.
 01 WS-LAST-ROW            BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-ROW.
     IF WS-LAST-ROW > 0 AND L-CX = WS-LAST-CX AND L-CZ = WS-LAST-CZ AND L-DIM = WS-LAST-DIM
         IF CK-USED(WS-LAST-ROW) = 1 AND CK-X(WS-LAST-ROW) = L-CX AND CK-Z(WS-LAST-ROW) = L-CZ
                 AND CK-DIM(WS-LAST-ROW) = L-DIM
             MOVE WS-LAST-ROW TO L-ROW
             GOBACK
         END-IF
     END-IF
     COMPUTE WS-HASH = FUNCTION MOD(73 * L-CX + 1031 * L-CZ + 7 * L-DIM, CORE-MAX-CHUNKS) + 1
     MOVE CK-BUCKET(WS-HASH) TO L-ROW
     PERFORM UNTIL L-ROW = 0
         IF CK-X(L-ROW) = L-CX AND CK-Z(L-ROW) = L-CZ AND CK-DIM(L-ROW) = L-DIM
             MOVE L-DIM TO WS-LAST-DIM
             MOVE L-CX TO WS-LAST-CX
             MOVE L-CZ TO WS-LAST-CZ
             MOVE L-ROW TO WS-LAST-ROW
             GOBACK
         END-IF
         MOVE CK-NEXT(L-ROW) TO L-ROW
     END-PERFORM
     GOBACK.
 END PROGRAM WORLD-FIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-CACHE-ROW-NEW.
*> USING dim, chunk x, chunk z (a chunk that is not cached), row out (BINARY-LONG): a new cache row for the chunk with zeroed chunk bytes, in its hash chain. The row is the one above the
*> high-water mark CK-COUNT, else the first unused row; a full cache (CORE-MAX-CHUNKS chunks loaded) is fatal.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-HASH                BINARY-DOUBLE.
 01 WS-BYTES               BINARY-LONG VALUE 304640.
 01 WS-FATAL               PIC X(40) VALUE Z"chunk cache: 4096 chunks loaded".
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-ROW.
     IF CK-COUNT < CORE-MAX-CHUNKS
         ADD 1 TO CK-COUNT
         MOVE CK-COUNT TO L-ROW
     ELSE
         MOVE 1 TO L-ROW
         PERFORM UNTIL L-ROW > CORE-MAX-CHUNKS OR CK-USED(L-ROW) = 0
             ADD 1 TO L-ROW
         END-PERFORM
         IF L-ROW > CORE-MAX-CHUNKS
             CALL STATIC "cc_fatal" USING BY REFERENCE WS-FATAL
         END-IF
     END-IF
     INITIALIZE CK-ENTRY(L-ROW)
     MOVE 1 TO CK-USED(L-ROW)
     MOVE L-DIM TO CK-DIM(L-ROW)
     MOVE L-CX TO CK-X(L-ROW)
     MOVE L-CZ TO CK-Z(L-ROW)
     COMPUTE WS-HASH = FUNCTION MOD(73 * L-CX + 1031 * L-CZ + 7 * L-DIM, CORE-MAX-CHUNKS) + 1
     MOVE CK-BUCKET(WS-HASH) TO CK-NEXT(L-ROW)
     MOVE L-ROW TO CK-BUCKET(WS-HASH)
     ALLOCATE WS-BYTES CHARACTERS INITIALIZED RETURNING CK-ADDR(L-ROW)
     GOBACK.
 END PROGRAM WORLD-CACHE-ROW-NEW.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-CHUNK-LOAD-MODE.
*> USING dim, chunk x, chunk z (a chunk that is not cached), mode (BINARY-LONG), row out (BINARY-LONG): the work of WORLD-CHUNK-LOAD (mode 0) and of
*> WORLD-CHUNK-LOAD-SAVED (mode 1: a chunk that the region file does not hold, or that does not read, is not generated: its row is released and the row out is 0).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CELLS.
 COPY GENOVER.
 COPY GENBE.
 COPY GENENT.
 01 WS-MARKER-Y            BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-EDIT-X              PIC -(9)9.
 01 WS-EDIT-Z              PIC -(9)9.
 01 WS-LINE                PIC X(160).
 01 WS-LINE-LENGTH         BINARY-LONG.
 01 WS-KEY-LENGTH          BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-MODE                 BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-MODE L-ROW.
     CALL "WORLD-CACHE-ROW-NEW" USING L-DIM L-CX L-CZ L-ROW
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(L-ROW)
     MOVE DM-KEY-LENGTH(L-DIM) TO WS-KEY-LENGTH
     MOVE 0 TO GO-COUNT GO-LOST GB-COUNT GB-LOST GE-COUNT GE-LOST GE-BOX-COUNT GE-BOX-LOST
     CALL "PERSIST-CHUNK-LOAD" USING L-ROW WS-FOUND
     IF L-MODE = 1 AND WS-FOUND = 0
         CALL "WORLD-CHUNK-RELEASE" USING L-ROW
         MOVE 0 TO L-ROW
         GOBACK
     END-IF
     IF WS-FOUND = 2
         MOVE L-CX TO WS-EDIT-X
         MOVE L-CZ TO WS-EDIT-Z
         MOVE SPACES TO WS-LINE
         STRING "chunk " FUNCTION TRIM(WS-EDIT-X) " " FUNCTION TRIM(WS-EDIT-Z) " in "
             DM-KEY(L-DIM)(1:WS-KEY-LENGTH) " holds content of another world type and was not loaded"
             DELIMITED BY SIZE INTO WS-LINE
         MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-LINE)) TO WS-LINE-LENGTH
         CALL "CORE-LOG" USING WS-LINE WS-LINE-LENGTH
     END-IF
     IF WS-FOUND = 1
         CALL "PORTAL-POI-SCAN" USING L-ROW
     END-IF
     IF WS-FOUND = 0
         CALL "WORLDGEN-DIM-CHUNK" USING L-DIM L-CX L-CZ CE-CHUNK WS-MARKER-Y
         MOVE 1 TO CK-FRESH(L-ROW)
*>       The light sources the generator wrote (the marker, torches, lava, glowstone...) are counted by section: the light engine scans only those sections (lane bugtorch T30020).
         CALL "CHUNK-COUNT-SOURCES" USING L-ROW
     END-IF
     IF DM-GENERATOR(L-DIM) NOT = DIM-GEN-STANDARD
         CALL "WORLD-FILL-BIOMES" USING L-ROW
     END-IF
     CALL "BR-COUNT-ROW" USING L-ROW
*>   the overflow of the neighbours waiting for this chunk is written into it, and what this chunk's features wrote outside it goes to theirs (gen-overflow.cob)
     CALL "OV-TAKE" USING L-ROW
     CALL "OV-ROUTE" USING L-DIM
*>   the entities the chunk's entities/ payload stores enter the table, once (18 section 6.11.3; entity-chunks.cob): before the structures' entities, so the position
*>   guard of GENT-APPLY sees them
     CALL "ENTITY-CHUNK-RESTORE" USING L-DIM L-CX L-CZ
*>   the block entities the structures of this chunk asked for (gen-be.cob)
     CALL "GBE-APPLY" USING L-DIM L-ROW
*>   the entities the structures of this chunk asked for, made once on this thread (gen-ent.cob)
     CALL "GENT-APPLY" USING L-DIM L-ROW
*>   the water and lava the generators wrote as sources flow: a fluid tick for each cell that can spread (fluid-post.cob, 36-1 6.5 placeBlock, 10 section 9)
     IF WS-FOUND = 0
         CALL "CHUNK-FLUID-POST" USING L-ROW WS-TICKS
     END-IF
     GOBACK.
 END PROGRAM WORLD-CHUNK-LOAD-MODE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-CHUNK-LOAD.
*> USING dim, chunk x, chunk z, row out (BINARY-LONG): the cache row of that chunk, read from the
*> dimension's region file when it is there (PERSIST-CHUNK-LOAD), else generated; not lit. A new row is the one above the high-water mark CK-COUNT, else the
*> first unused row; a full cache (CORE-MAX-CHUNKS chunks loaded) is fatal.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-MODE                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-ROW.
     CALL "WORLD-FIND" USING L-DIM L-CX L-CZ L-ROW
     IF L-ROW > 0
         GOBACK
     END-IF
     CALL "WORLD-CHUNK-LOAD-MODE" USING L-DIM L-CX L-CZ WS-MODE L-ROW
     GOBACK.
 END PROGRAM WORLD-CHUNK-LOAD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-CHUNK-LOAD-SAVED.
*> USING dim, chunk x, chunk z, row out (BINARY-LONG): the cache row of that chunk when it is loaded already or the dimension's region file holds it and it reads
*> (everything WORLD-CHUNK-LOAD does with a chunk read from the save); 0 when the save does not hold it: nothing is generated (GEN-QUEUE-SAVED, CC-0205).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-MODE                BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-ROW.
     CALL "WORLD-FIND" USING L-DIM L-CX L-CZ L-ROW
     IF L-ROW > 0
         GOBACK
     END-IF
     CALL "WORLD-CHUNK-LOAD-MODE" USING L-DIM L-CX L-CZ WS-MODE L-ROW
     GOBACK.
 END PROGRAM WORLD-CHUNK-LOAD-SAVED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-FILL-BIOMES.
*> USING row (BINARY-LONG) of a cached chunk: fills its biome cells (CELLS.cpy: one byte per 4 x 4 x 4 cell)
*> from the dimension's generator biomes (WORLDGEN-DIM-BIOMES), the same for every cell Y.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CELLS.
 01 WS-COLUMNS.
    05 WS-COLUMN           BINARY-LONG OCCURS 16 TIMES.
 01 WS-SECTIONS            BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(L-ROW)
     CALL "WORLDGEN-DIM-BIOMES" USING CK-DIM(L-ROW) CK-X(L-ROW) CK-Z(L-ROW) WS-COLUMNS
     COMPUTE WS-SECTIONS = DM-HEIGHT(CK-DIM(L-ROW)) / 16
     PERFORM VARYING WS-S FROM 0 BY 1 UNTIL WS-S >= WS-SECTIONS
         PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 63
             COMPUTE WS-CELL = WS-S * 64 + WS-I + 1
             MOVE WS-COLUMN(FUNCTION MOD(WS-I, 16) + 1) TO CE-BIOME(WS-CELL)
         END-PERFORM
     END-PERFORM
     GOBACK.
 END PROGRAM WORLD-FILL-BIOMES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-CHUNK-RELEASE.
*> USING row (BINARY-LONG) of a loaded chunk: the light engine forgets its column (L32-ROW-RELEASED), the row leaves its hash chain, its memory is freed and
*> it is unused again (CHUNKS-UNLOAD; a later WORLD-CHUNK-LOAD may reuse it).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-HASH                BINARY-DOUBLE.
 01 WS-ROW                 BINARY-LONG.
 01 WS-PREV                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE L-ROW TO WS-ROW
     CALL "L32-ROW-RELEASED" USING WS-ROW
     COMPUTE WS-HASH = FUNCTION MOD(73 * CK-X(WS-ROW) + 1031 * CK-Z(WS-ROW) + 7 * CK-DIM(WS-ROW),
         CORE-MAX-CHUNKS) + 1
     IF CK-BUCKET(WS-HASH) = WS-ROW
         MOVE CK-NEXT(WS-ROW) TO CK-BUCKET(WS-HASH)
     ELSE
         MOVE CK-BUCKET(WS-HASH) TO WS-PREV
         PERFORM UNTIL CK-NEXT(WS-PREV) = WS-ROW
             MOVE CK-NEXT(WS-PREV) TO WS-PREV
         END-PERFORM
         MOVE CK-NEXT(WS-ROW) TO CK-NEXT(WS-PREV)
     END-IF
     CALL "BE-CHUNK-DROP" USING CK-DIM(WS-ROW) CK-X(WS-ROW) CK-Z(WS-ROW)
     FREE CK-ADDR(WS-ROW)
     MOVE 0 TO CK-USED(WS-ROW) CK-NEXT(WS-ROW)
     GOBACK.
 END PROGRAM WORLD-CHUNK-RELEASE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-CHUNK.
*> USING dim, chunk x, chunk z, row out (BINARY-LONG): the cache row of that chunk, generated and lit
*> on first access by the light engine of docs/protocol/32-light-engine.md (L32-LIGHT-ROW). Before a chunk is
*> lit its eight neighbour chunks are generated (WORLD-CHUNK-PEEK: never for a dimension the time-sliced queue
*> or the workers generate) and left unlit; they get their light on their own first access (operator decision
*> of 2026-11-29, CC-0068).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-NEAR                BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-CX L-CZ L-ROW.
     CALL "WORLD-CHUNK-LOAD" USING L-DIM L-CX L-CZ L-ROW
     IF CK-LIT(L-ROW) = 0
         PERFORM VARYING WS-DZ FROM -1 BY 1 UNTIL WS-DZ > 1
             PERFORM VARYING WS-DX FROM -1 BY 1 UNTIL WS-DX > 1
                 IF WS-DX NOT = 0 OR WS-DZ NOT = 0
                     COMPUTE WS-CX = L-CX + WS-DX
                     COMPUTE WS-CZ = L-CZ + WS-DZ
                     CALL "WORLD-CHUNK-PEEK" USING L-DIM WS-CX WS-CZ WS-NEAR
                 END-IF
             END-PERFORM
         END-PERFORM
         CALL "L32-LIGHT-ROW" USING L-ROW
     END-IF
     GOBACK.
 END PROGRAM WORLD-CHUNK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-GET-BLOCK.
*> USING dim, x, y, z, state out (BINARY-LONG; world block position): the block state there; 0 (void)
*> outside the dimension's height range. Loads (generates) the chunk without lighting it, unless the generation workers will make it (void then).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CELLS.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-REM                 BINARY-LONG.
 01 WS-DEFER               BINARY-LONG.
*> The chunk of the last read (a mob's pathing reads the cells round it, thousands of times a tick): while a position is inside it and its row is in use and holds
*> that chunk, the cell is read at once, with table reads and additions in place of the chunk arithmetic and the lookup (the same cell as the slow way reads).
 01 WS-LAST-ROW            BINARY-LONG VALUE 0.
 01 WS-LAST-DIM            BINARY-LONG VALUE 0.
 01 WS-LAST-CX             BINARY-LONG VALUE 0.
 01 WS-LAST-CZ             BINARY-LONG VALUE 0.
 01 WS-LAST-X0             BINARY-LONG VALUE 0.
 01 WS-LAST-X1             BINARY-LONG VALUE 0.
 01 WS-LAST-Z0             BINARY-LONG VALUE 0.
 01 WS-LAST-Z1             BINARY-LONG VALUE 0.
 01 WS-MIN-Y               BINARY-LONG.
 01 WS-TOP-Y               BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-TABLES-READY        BINARY-LONG VALUE 0.
 01 WS-Y-TABLE.
    05 WS-Y256             BINARY-LONG OCCURS 400 TIMES.
 01 WS-Z-TABLE.
    05 WS-Z16              BINARY-LONG OCCURS 16 TIMES.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-STATE.
     MOVE 0 TO L-STATE
     MOVE DM-MIN-Y(L-DIM) TO WS-MIN-Y
     MOVE WS-MIN-Y TO WS-TOP-Y
     ADD DM-HEIGHT(L-DIM) TO WS-TOP-Y
     IF L-Y < WS-MIN-Y OR L-Y >= WS-TOP-Y
         GOBACK
     END-IF
     IF WS-TABLES-READY = 0
         PERFORM VARYING WS-CELL FROM 0 BY 1 UNTIL WS-CELL > 399
             COMPUTE WS-Y256(WS-CELL + 1) = WS-CELL * 256
         END-PERFORM
         PERFORM VARYING WS-CELL FROM 0 BY 1 UNTIL WS-CELL > 15
             COMPUTE WS-Z16(WS-CELL + 1) = WS-CELL * 16
         END-PERFORM
         MOVE 1 TO WS-TABLES-READY
     END-IF
     IF WS-LAST-ROW > 0 AND L-DIM = WS-LAST-DIM AND L-X >= WS-LAST-X0 AND L-X <= WS-LAST-X1
             AND L-Z >= WS-LAST-Z0 AND L-Z <= WS-LAST-Z1
         IF CK-USED(WS-LAST-ROW) = 1 AND CK-X(WS-LAST-ROW) = WS-LAST-CX AND CK-Z(WS-LAST-ROW) = WS-LAST-CZ
                 AND CK-DIM(WS-LAST-ROW) = L-DIM
             SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-LAST-ROW)
             MOVE L-Y TO WS-CELL
             SUBTRACT WS-MIN-Y FROM WS-CELL
             MOVE WS-Y256(WS-CELL + 1) TO WS-CELL
             MOVE L-Z TO WS-CZ
             SUBTRACT WS-LAST-Z0 FROM WS-CZ
             ADD WS-Z16(WS-CZ + 1) TO WS-CELL
             ADD L-X TO WS-CELL
             SUBTRACT WS-LAST-X0 FROM WS-CELL
             ADD 1 TO WS-CELL
             MOVE CE-STATE(WS-CELL) TO L-STATE
             GOBACK
         END-IF
     END-IF
     DIVIDE L-X BY 16 GIVING WS-CX REMAINDER WS-REM
     IF WS-REM < 0
         SUBTRACT 1 FROM WS-CX
     END-IF
     DIVIDE L-Z BY 16 GIVING WS-CZ REMAINDER WS-REM
     IF WS-REM < 0
         SUBTRACT 1 FROM WS-CZ
     END-IF
     CALL "WORLD-FIND" USING L-DIM WS-CX WS-CZ WS-ROW
     IF WS-ROW = 0
*>       a chunk the generation workers will make is not made here: the read is void and the chunk is queued (WORLD-GET-DEFER)
         CALL "WORLD-GET-DEFER" USING L-DIM WS-CX WS-CZ WS-DEFER
         IF WS-DEFER = 1
             GOBACK
         END-IF
*>       a loaded chunk is the row WORLD-FIND just gave (WORLD-CHUNK-LOAD would look it up a second time to answer the same row)
         CALL "WORLD-CHUNK-LOAD" USING L-DIM WS-CX WS-CZ WS-ROW
     END-IF
     MOVE WS-ROW TO WS-LAST-ROW
     MOVE L-DIM TO WS-LAST-DIM
     MOVE WS-CX TO WS-LAST-CX
     MOVE WS-CZ TO WS-LAST-CZ
     COMPUTE WS-LAST-X0 = WS-CX * 16
     COMPUTE WS-LAST-X1 = WS-LAST-X0 + 15
     COMPUTE WS-LAST-Z0 = WS-CZ * 16
     COMPUTE WS-LAST-Z1 = WS-LAST-Z0 + 15
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW)
     MOVE CE-STATE((L-Y - DM-MIN-Y(L-DIM)) * 256 + (L-Z - WS-CZ * 16) * 16 + L-X - WS-CX * 16 + 1)
         TO L-STATE
     GOBACK.
 END PROGRAM WORLD-GET-BLOCK.
 
 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-PEEK-BLOCK.
*> USING dim, x, y, z, state out (BINARY-LONG; world block position): the block state there when the chunk is loaded, 0 (void) when it is not or the
*> position is outside the dimension's height range; never loads or generates a chunk (a per-tick read next to a player must not make a chunk ahead of
*> the generation queue).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CELLS.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-REM                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-STATE.
     MOVE 0 TO L-STATE
     IF L-Y < DM-MIN-Y(L-DIM) OR L-Y >= DM-MIN-Y(L-DIM) + DM-HEIGHT(L-DIM)
         GOBACK
     END-IF
     DIVIDE L-X BY 16 GIVING WS-CX REMAINDER WS-REM
     IF WS-REM < 0
         SUBTRACT 1 FROM WS-CX
     END-IF
     DIVIDE L-Z BY 16 GIVING WS-CZ REMAINDER WS-REM
     IF WS-REM < 0
         SUBTRACT 1 FROM WS-CZ
     END-IF
     CALL "WORLD-FIND" USING L-DIM WS-CX WS-CZ WS-ROW
     IF WS-ROW > 0
         SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW)
         MOVE CE-STATE((L-Y - DM-MIN-Y(L-DIM)) * 256 + (L-Z - WS-CZ * 16) * 16 + L-X - WS-CX * 16 + 1)
             TO L-STATE
     END-IF
     GOBACK.
 END PROGRAM WORLD-PEEK-BLOCK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-SET-BLOCK.
*> USING dim, x, y, z, state (BINARY-LONG; world block position): sets the block state there. Outside
*> the dimension's height range, or when the cell already holds that state, nothing happens.
*> Otherwise the chunk is loaded and lit first, its changed flag is set, its per-section light source
*> counts follow, and the light engine is told the change with the state the cell held before (LIGHT-CELL-CHANGED, docs/protocol/32-light-engine.md 8.1; inside a
*> LIGHT-BATCH-BEGIN / -END pair the change is queued and the engine runs once at the end).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CBLOCKS.
 COPY CELLS.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-SECTION             BINARY-LONG.
 01 WS-OLD                 BINARY-LONG.
 01 WS-CELL-Y              BINARY-LONG.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-STATE.
     IF L-Y < DM-MIN-Y(L-DIM) OR L-Y >= DM-MIN-Y(L-DIM) + DM-HEIGHT(L-DIM)
         GOBACK
     END-IF
     COMPUTE WS-CX = (L-X - FUNCTION MOD(L-X, 16)) / 16
     COMPUTE WS-CZ = (L-Z - FUNCTION MOD(L-Z, 16)) / 16
     CALL "WORLD-CHUNK" USING L-DIM WS-CX WS-CZ WS-ROW
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW)
     COMPUTE WS-CELL = (L-Y - DM-MIN-Y(L-DIM)) * 256 + (L-Z - WS-CZ * 16) * 16
         + L-X - WS-CX * 16 + 1
     MOVE CE-STATE(WS-CELL) TO WS-OLD
     IF WS-OLD = L-STATE
         GOBACK
     END-IF
     MOVE L-STATE TO CE-STATE(WS-CELL)
     MOVE 1 TO CK-CHANGED(WS-ROW)
     COMPUTE WS-SECTION = (WS-CELL - 1) / 4096 + 1
     IF CB-S-LIGHT(WS-OLD + 1) > 0
         SUBTRACT 1 FROM CK-SOURCES(WS-ROW, WS-SECTION)
     END-IF
     IF CB-S-LIGHT(L-STATE + 1) > 0
         ADD 1 TO CK-SOURCES(WS-ROW, WS-SECTION)
     END-IF
     CALL "BR-ADJUST" USING WS-ROW WS-SECTION WS-OLD L-STATE
     COMPUTE WS-CELL-Y = L-Y - DM-MIN-Y(L-DIM)
     CALL "LIGHT-CELL-CHANGED" USING WS-ROW L-X WS-CELL-Y L-Z WS-OLD
     CALL "BE-BLOCK-SET" USING L-DIM L-X L-Y L-Z WS-OLD L-STATE
     CALL "Q3-POI-HOOK" USING L-DIM L-X L-Y L-Z WS-OLD L-STATE
     GOBACK.
 END PROGRAM WORLD-SET-BLOCK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-COLUMN-TOPS.
*> USING row (BINARY-LONG), tops out (table of 256 BINARY-LONG, entry z * 16 + x + 1): the cell Y of
*> each column's topmost non-void block, -1 for a column that is void throughout. Whole void layers
*> above the highest block are skipped with one comparison each.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CELLS.
 01 WS-TOP                 BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-TOPS.
    05 L-TOP               BINARY-LONG OCCURS 256 TIMES.
 PROCEDURE DIVISION USING L-ROW L-TOPS.
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(L-ROW)
     COMPUTE WS-TOP = DM-HEIGHT(CK-DIM(L-ROW)) - 1
     PERFORM UNTIL WS-TOP < 0
         COMPUTE WS-BYTE = WS-TOP * 512 + 1
         IF CE-STATES(WS-BYTE:512) NOT = LOW-VALUES
             EXIT PERFORM
         END-IF
         SUBTRACT 1 FROM WS-TOP
     END-PERFORM
     PERFORM VARYING WS-C FROM 1 BY 1 UNTIL WS-C > 256
         MOVE WS-TOP TO WS-Y
         PERFORM UNTIL WS-Y < 0
             IF CE-STATE(WS-Y * 256 + WS-C) NOT = 0
                 EXIT PERFORM
             END-IF
             SUBTRACT 1 FROM WS-Y
         END-PERFORM
         MOVE WS-Y TO L-TOP(WS-C)
     END-PERFORM
     GOBACK.
 END PROGRAM WORLD-COLUMN-TOPS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. WORLD-TIME-TICK.
*> No parameters; called once per tick after CW-TICKS is raised (US3-6). The time of day advances by
*> the clock's rate (WORLDSIM-CLOCK-STEP, 33 section 3.2; 1 per tick by default) and wraps from 23999 to 0 (RULE-DAY-LENGTH). Every CORE-TIME-TICKS ticks (once a
*> second, 09 §3.2 Set Time row) every player whose join has been sent gets Set Time.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 COPY PROTO.
 01 WS-READY               PIC 9 VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-PLAYER              BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "WORLDSIM-CLOCK-STEP"
     IF FUNCTION MOD(CW-TICKS, CORE-TIME-TICKS) NOT = 0
         GOBACK
     END-IF
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PLAY-TIME-RATE-BUILD" USING CW-TIME PB-BUFFER
     PERFORM VARYING WS-PLAYER FROM 1 BY 1 UNTIL WS-PLAYER > CORE-MAX-PLAYERS
         IF PL-USED(WS-PLAYER) = 1 AND PL-ENTITY-ROW(WS-PLAYER) > 0
             CALL "CORE-SEND" USING PL-CONN(WS-PLAYER) PB-BUFFER
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM WORLD-TIME-TICK.
