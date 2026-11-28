*> Batched block changes (core/src/light-wire.cob LIGHT-BATCH-*): while LB-DEPTH > 0, WORLD-SET-BLOCK queues each block change with the light engine
*> (L32-BLOCK-NOTED) and notes the chunk row it changed a block in (LB-ROW, LB-COUNT of them) and the number of changes queued (LB-CHANGES); the outermost
*> LIGHT-BATCH-END runs the engine once (LIGHT-BATCH-FLUSH). With 64 rows or 1024 changes kept, the queued work is run before the next change is noted.
 01 LIGHT-BATCH EXTERNAL.
    05 LB-DEPTH               BINARY-LONG.
    05 LB-COUNT               BINARY-LONG.
    05 LB-ROW                 BINARY-LONG OCCURS 64 TIMES.
    05 LB-CHANGES             BINARY-LONG.
