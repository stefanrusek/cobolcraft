*> A moving block record (specs/003-vanilla-movement/contracts/moving-blocks.md section 1): a moving piston block
*> (30 part 3 section 7) or a shulker box lid (31 part 1 section 13). The record MV-RECORD; the caller
*> owns the records (the core in its block entity state, the client in its overlay).
*>   MV-KIND            1 moving piston, 2 shulker lid.
*>   MV-HANDLE, MV-X, MV-Y, MV-Z   the dimension handle and the cell.
*>   MV-STATE           piston: the moved block state; shulker: the box's state.
*>   MV-FACING          piston: the piston's facing; shulker: the box's facing (0 down, 1 up, 2 north, 3 south, 4 west, 5 east).
*>   MV-EXTENDING, MV-SOURCE   piston only (1 or 0).
*>   MV-PROGRESS, MV-PROGRESS-OLD   the progress and the previous progress, single precision.
*>   MV-STATUS          shulker only: 0 closed, 1 opening, 2 opened, 3 closing.
*>   MV-OPEN-COUNT      shulker only: the viewers that hold the box open.
 78 MV-KIND-PISTON            VALUE 1.
 78 MV-KIND-SHULKER           VALUE 2.
 01 MV-RECORD.
    05 MV-KIND                BINARY-LONG.
    05 MV-HANDLE              BINARY-LONG.
    05 MV-X                   BINARY-LONG.
    05 MV-Y                   BINARY-LONG.
    05 MV-Z                   BINARY-LONG.
    05 MV-STATE               BINARY-LONG.
    05 MV-FACING              BINARY-LONG.
    05 MV-EXTENDING           BINARY-LONG.
    05 MV-SOURCE              BINARY-LONG.
    05 MV-PROGRESS            FLOAT-SHORT.
    05 MV-PROGRESS-OLD        FLOAT-SHORT.
    05 MV-STATUS              BINARY-LONG.
    05 MV-OPEN-COUNT          BINARY-LONG.
