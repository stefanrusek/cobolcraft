*> What the engine is started for (core/src/light-32g.cob): the registry epoch its states come from; WN-VALID 0 until the first call. The engine's columns are the cache rows of every
*> dimension, and its geometry and the lowest light section of each storage (6.8) are those of one dimension row at a time (EN-DIM): WN-D keeps, for each dimension row, the working
*> and published lowest light section of both storages while the engine serves another dimension (L32-DIM-SWITCH).
 01 L32-WINDOW EXTERNAL.
    05 WN-VALID                BINARY-LONG.
    05 WN-EPOCH                BINARY-LONG.
    05 WN-D                    OCCURS 5 TIMES.
       10 WN-D-LOWEST          BINARY-LONG OCCURS 2 TIMES.
       10 WN-D-VLOWEST         BINARY-LONG OCCURS 2 TIMES.
