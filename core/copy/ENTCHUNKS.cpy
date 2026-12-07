*> The chunks whose entities are in the entity table (core/src/entity-chunks.cob; docs/protocol 18 section 6.11.3, CC-0219). EXTERNAL, emptied by CORE-WORLD-OPEN.
*> A chunk enters the set when it is loaded (its stored entities/ payload, if any, entered the table then: ENTITY-CHUNK-RESTORE); from then on the table is what
*> the chunk holds, and a save writes its payload from the table. It leaves the set when it is more than the view distance + 2 chunks from every player of its
*> dimension (ENTITY-CHUNKS-UNLOAD): its entities are written to its payload and leave the table. EC-STORED is 1 when the chunk's payload exists in its region file
*> (it was read or written), so a chunk without entities and without a payload writes none. EC-DUE is 1 when a player's chunk cache center moved since the last
*> unload pass (CHUNKS-UNLOAD sets it; the pass runs in the next tick, after the entity and block entity passes, as the entity manager's tick does).
 78 EC-MAX               VALUE 16384.
 01 ENT-CHUNKS EXTERNAL.
    05 EC-COUNT             BINARY-LONG.
    05 EC-DUE               BINARY-LONG.
    05 EC-ENTRY OCCURS 16384 TIMES.
       10 EC-DIM            BINARY-LONG.
       10 EC-X              BINARY-LONG.
       10 EC-Z              BINARY-LONG.
       10 EC-STORED         BINARY-LONG.
