*> The position path of an interpolation request (entities-lerp.cob ENTITY-LERP-TO; docs/protocol/05a PositionPath, 44-8 section 15.5): LP-N entries (0 = no
*> path), the last one the end position; LP-STEPPED 1 = the stepped form (LP-T the tick offset of each entry), 0 = the linear form (one entry, LP-T unused).
 01 LERP-PATH.
    05 LP-N                BINARY-LONG.
    05 LP-STEPPED          BINARY-LONG.
    05 LP-E OCCURS 8 TIMES.
       10 LP-X             FLOAT-LONG.
       10 LP-Y             FLOAT-LONG.
       10 LP-Z             FLOAT-LONG.
       10 LP-T             BINARY-LONG.
