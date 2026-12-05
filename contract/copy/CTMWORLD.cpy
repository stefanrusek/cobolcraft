*> The world access of the motion engine (specs/003-vanilla-movement/contracts/motion-engine.md section 2 and
*> moving-blocks.md section 2). The record MW-WORLD; a caller that keeps several renames it with REPLACING.
*>   MW-CELL-PROGRAM    the caller's cell program, called with: handle, block x, y, z (BINARY-LONG), state out, loaded out
*>                      (BINARY-LONG; an unloaded cell answers loaded 0). It is defined in the source file of the program
*>                      that takes its pointer.
*>   MW-HANDLE          a number the caller understands (a dimension row on the server).
*>   MW-MIN-Y, MW-HEIGHT  the dimension's minimum y and height in blocks.
*>   MW-FAST-LAVA       1 in a dimension where lava flows fast (29a section 8.3).
*>   MW-MOVING-PROGRAM  the caller's moving-block program, called with: handle, block x, y, z, a CTMOVING record out, found
*>                      out (BINARY-LONG); NULL when the caller has no moving blocks.
*>   MW-CONTEXT         the collision context (the layout of BSX-CONTEXT, CTBSCTX.cpy, with the prefix MWC-), refreshed by the engine from the motion state at each query.
 01 MW-WORLD.
    05 MW-CELL-PROGRAM        PROGRAM-POINTER.
    05 MW-HANDLE              BINARY-LONG.
    05 MW-MIN-Y               BINARY-LONG.
    05 MW-HEIGHT              BINARY-LONG.
    05 MW-FAST-LAVA           BINARY-LONG.
    05 MW-MOVING-PROGRAM      PROGRAM-POINTER.
    COPY CTBSCTX REPLACING ==01 BSX-CONTEXT== BY ==05 MW-CONTEXT== LEADING ==BSX-== BY ==MWC-==.
