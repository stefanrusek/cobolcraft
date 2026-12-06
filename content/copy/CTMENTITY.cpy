*> The entity colliders of the motion engine (docs/protocol/59 section 8.5; CC-0134; motion-entities.cob): the boxes of the solid entities (boats, 8.5.2)
*> that the next moves and fit tests of one world access take as colliders beside the blocks. ME-HANDLE is the MW-HANDLE (CTMWORLD.cpy) of the world access
*> they belong to: the engine uses them only for a world access with that handle. ME-B: min x, y, z, max x, y, z in blocks.
 78 ME-MAX                   VALUE 32.
 01 ME-COLLIDERS EXTERNAL.
    05 ME-HANDLE             BINARY-LONG.
    05 ME-COUNT              BINARY-LONG.
    05 ME-BOX OCCURS 32 TIMES.
       10 ME-B               FLOAT-LONG OCCURS 6 TIMES.
