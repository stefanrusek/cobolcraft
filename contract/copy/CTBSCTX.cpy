*> The collision context of an entity (specs/003-vanilla-movement/contracts/block-movement.md section 2; 59 section 10.6):
*> what BSH-COLL-AT (content/src/block-movement.cob) needs beside the block state to answer a shape that depends on the
*> entity. A 01 record; CTMWORLD.cpy carries one as a level-05 group (MW-CONTEXT, members MWC-).
*>   BSX-FEET-Y         the entity's feet height at the query.
*>   BSX-FALL-DISTANCE  the entity's fall distance in blocks.
*>   BSX-DESCENDING     1 while shift is held.
*>   BSX-SNOW-WALKER    1 when leather boots are worn.
*>   BSX-NOCLIP         the direction of a piston move in progress (0 down, 1 up, 2 north, 3 south, 4 west, 5 east), else -1
*>                      (30 part 3 section 7.5).
 01 BSX-CONTEXT.
    10 BSX-FEET-Y          FLOAT-LONG.
    10 BSX-FALL-DISTANCE   FLOAT-LONG.
    10 BSX-DESCENDING      BINARY-LONG.
    10 BSX-SNOW-WALKER     BINARY-LONG.
    10 BSX-NOCLIP          BINARY-LONG.
