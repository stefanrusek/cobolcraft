*> The tally of the heights of a section mesh's level reflecting quads (CC-0071, the planar water mirror; mirror.cob MIRROR-TALLY,
*> MIRROR-TALLY-BEST; filled by MESH-SECTION): up to four heights (in the section, 0 to 16) and how many quads lie at each.
 01 WS-MIRROR-TALLY.
    05 MT-COUNT            BINARY-LONG VALUE 0.
    05 MT-ENTRY OCCURS 4 TIMES.
       10 MT-Y             FLOAT-SHORT.
       10 MT-N             BINARY-LONG.
