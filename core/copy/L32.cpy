*> The state of the light engine of docs/protocol/32-light-engine.md (core/src/light-32*.cob, programs L32-*): one EXTERNAL record.
*> An engine column is a row of the chunk cache (CORESTATE.cpy CK-ENTRY, 1 to 4096) of dimension row EN-DIM, for as long as the engine holds it: EN-OWN-U / -D / -X / -Z name the
*> chunk the column was made for and EN-CADDR its chunk bytes (L32-CLAIM-CHUNK makes a column, L32-DROP-COLUMN forgets it, L32-COLUMN finds it; a chunk without a column reads as
*> unloaded). The engine keeps no copy of the blocks: a cell's state is CE-STATE of the row.
*> Engine state ids 0 (air) and 1 (bedrock, the state of an unloaded cell) are presets; the registry's block state s is engine state s + EN-STBASE (2 once the registry is loaded)
*> (EN-ST index id + 1, loaded by L32-LOAD-REGISTRY) except the air states (EN-ISAIR index s + 1), which are engine state 0 (L32-ENGINE-STATE).
*> A column has EN-NS block sections (section Y EN-MINSEC upwards; default 4 sections from 0, at most 24) and EN-NL = EN-NS + 2 light sections
*> (section Y EN-LOWL = EN-MINSEC - 1 upwards), section id = (c - 1) * 26 + (section Y - EN-LOWL) + 1 and non-air count index (c - 1) * 24 + block section + 1 (fixed strides; L32-SET-DIMENSION sets the geometry).
*> EN-PAST-INIT is 1 for a chunk whose generation status is at or after INITIALIZE_LIGHT (8.1). Layer 1 is the block-light storage and layer 2 the sky-light storage (section 6), each with its own state bytes, working map,
*> published map and queued layers (a layer is 2048 bytes of nibbles; the working layer of a section is that section of the row's light array, LY-WA).
 01 L32-ENGINE EXTERNAL.
    05 EN-SKY-ON               BINARY-LONG.
    05 EN-NS                   BINARY-LONG.
    05 EN-MINSEC               BINARY-LONG.
    05 EN-NL                   BINARY-LONG.
    05 EN-LOWL                 BINARY-LONG.
    05 EN-MINY                 BINARY-LONG.
    05 EN-DIM                  BINARY-LONG.
    05 EN-STBASE               BINARY-LONG.
    05 EN-AIRSTATE             BINARY-LONG.
    05 EN-MAXCOL               BINARY-LONG.
    05 EN-CADDR                USAGE POINTER OCCURS 4096 TIMES.
*>  L32-LOCATE's tables and memo: EN-TL16 the low four bits of a byte (the local coordinate of a coordinate's low byte), EN-T256 and EN-T16 the multiples of 256 and 16,
*>  EN-SYTAB the section index (from the lowest light section) of a Y offset from the bottom of it, EN-LOWY / EN-NLY the Y of the bottom of the light sections and their height,
*>  EN-M-* the last chunk column found (valid until a column is made or dropped), EN-M-BASE the section id of its lowest light section.
    05 EN-TL16                 BINARY-LONG OCCURS 256 TIMES.
    05 EN-T256                 BINARY-LONG OCCURS 16 TIMES.
    05 EN-T16                  BINARY-LONG OCCURS 16 TIMES.
    05 EN-SYTAB                BINARY-LONG OCCURS 416 TIMES.
    05 EN-LOWY                 BINARY-LONG.
    05 EN-NLY                  BINARY-LONG.
    05 EN-M-VALID              BINARY-LONG.
    05 EN-M-OX                 BINARY-LONG.
    05 EN-M-OZ                 BINARY-LONG.
    05 EN-M-COL                BINARY-LONG.
    05 EN-M-BASE               BINARY-LONG.
*>  The tables of the propagation loops (L32-PROP-INC, L32-PROP-DEC, L32-RUN-UPDATES; filled by L32-INIT), so that a neighbour inside the cell's own section and a level need no call:
*>  EN-NB per nibble index 0 to 4095 (entry index + 1): the byte of the layer (1 up), 1 for the high nibble, EN-NB-INNER 1 for a cell on no face of its section, EN-NB-IN(d) 1
*>  when the neighbour in direction d (ordinal + 1) lies in the same section; EN-NV per byte value: its two nibbles, the value with one nibble cleared, and the byte itself;
*>  EN-DR per direction: dx, dy, dz, the step of the nibble index and the queue bit (16 << ordinal) of the opposite direction; EN-COLBASE the section id of a column's lowest
*>  light section less 1; EN-T4096 the cell number less the nibble index of a block section's first cell (block section 1 up).
    05 EN-NB                   OCCURS 4096 TIMES.
       10 EN-NB-BYTE           BINARY-LONG.
       10 EN-NB-ODD            BINARY-LONG.
       10 EN-NB-INNER          BINARY-LONG.
       10 EN-NB-IN             BINARY-LONG OCCURS 6 TIMES.
    05 EN-NV                   OCCURS 256 TIMES.
       10 EN-NV-LOW            BINARY-LONG.
       10 EN-NV-HIGH           BINARY-LONG.
       10 EN-NV-KEEPL          BINARY-LONG.
       10 EN-NV-KEEPH          BINARY-LONG.
       10 EN-NV-CHAR           PIC X.
       10 FILLER               PIC X(3).
    05 EN-DR                   OCCURS 6 TIMES.
       10 EN-DR-DX             BINARY-LONG.
       10 EN-DR-DY             BINARY-LONG.
       10 EN-DR-DZ             BINARY-LONG.
       10 EN-DR-STEP           BINARY-LONG.
       10 EN-DR-OPPBIT         BINARY-LONG.
    05 EN-COLBASE              BINARY-LONG OCCURS 4096 TIMES.
    05 EN-T4096                BINARY-LONG OCCURS 24 TIMES.
    05 EN-OWN-U                BINARY-LONG OCCURS 4096 TIMES.
    05 EN-OWN-D                BINARY-LONG OCCURS 4096 TIMES.
    05 EN-OWN-X                BINARY-LONG OCCURS 4096 TIMES.
    05 EN-OWN-Z                BINARY-LONG OCCURS 4096 TIMES.
    05 EN-STATES.
       10 EN-ST                OCCURS 40002 TIMES.
          15 EN-EMIT           BINARY-LONG.
          15 EN-DAMP           BINARY-LONG.
          15 EN-OCC            BINARY-LONG.
          15 EN-USE            BINARY-LONG.
          15 EN-FACE           BINARY-LONG OCCURS 6 TIMES.
    05 EN-AIRS.
       10 EN-ISAIR             BINARY-CHAR UNSIGNED OCCURS 40000 TIMES.
    05 EN-AVAIL                BINARY-LONG OCCURS 4096 TIMES.
    05 EN-PAST-INIT            BINARY-LONG OCCURS 4096 TIMES.
    05 EN-LIGHT-CORRECT        BINARY-LONG OCCURS 4096 TIMES.
    05 EN-EMPTYNOTE            BINARY-LONG OCCURS 106496 TIMES.
    05 EN-TK-N                 BINARY-LONG.
    05 EN-TK                   OCCURS 4096 TIMES.
       10 TK-PHASE             BINARY-LONG.
       10 TK-KIND              BINARY-LONG.
       10 TK-A                 BINARY-LONG.
       10 TK-B                 BINARY-LONG.
       10 TK-C                 BINARY-LONG.
       10 TK-D                 BINARY-LONG.
       10 TK-E                 BINARY-LONG.
    05 EN-CT-N                 BINARY-LONG.
    05 EN-CT                   OCCURS 2048 TIMES.
       10 CT-KIND              BINARY-LONG.
       10 CT-CX                BINARY-LONG.
       10 CT-CZ                BINARY-LONG.
    05 EN-NONAIR               BINARY-LONG OCCURS 98304 TIMES.
    05 EN-LOW                  OCCURS 4096 TIMES.
       10 EN-LS                BINARY-LONG OCCURS 256 TIMES.
    05 EN-DIRTY                BINARY-LONG OCCURS 106496 TIMES.
*> What the last runs changed and L32-STORE-TOUCHED has not yet followed up (light-32g.cob): EN-SP-S(layer, section id) 1 for a section whose working layer or stored status a run
*> changed (set by L32-STORAGE-FINISH), EN-SP-COL the EN-SP-N columns that hold such a section (each once, EN-SP-C 1).
    05 EN-SP-AREA.
       10 EN-SP-N              BINARY-LONG.
       10 EN-SP-COL            BINARY-LONG OCCURS 4096 TIMES.
       10 EN-SP-C              BINARY-CHAR UNSIGNED OCCURS 4096 TIMES.
       10 EN-SP                OCCURS 2 TIMES.
          15 EN-SP-S           BINARY-CHAR UNSIGNED OCCURS 106496 TIMES.
*> The columns a storage's next L32-STORAGE-FINISH has to look at (each once, EN-TC-F 1): a column is noted (L32-TOUCH) whenever one of its sections is marked changed (LY-CH),
*> affected (LY-AF) or pending removal (LY-PR), gets queued data (LY-QP) or gets a working layer (LY-WP), so the end of a run follows the sections touched, not the chunks loaded.
    05 EN-TC                   OCCURS 2 TIMES.
       10 EN-TC-N              BINARY-LONG.
       10 EN-TC-COL            BINARY-LONG OCCURS 4096 TIMES.
       10 EN-TC-F              BINARY-LONG OCCURS 4096 TIMES.
    05 EN-LY                   OCCURS 2 TIMES.
       10 LY-STATE             BINARY-LONG OCCURS 106496 TIMES.
       10 LY-WP                BINARY-LONG OCCURS 106496 TIMES.
       10 LY-VP                BINARY-LONG OCCURS 106496 TIMES.
       10 LY-QP                BINARY-LONG OCCURS 106496 TIMES.
       10 LY-PR                BINARY-LONG OCCURS 106496 TIMES.
       10 LY-CH                BINARY-LONG OCCURS 106496 TIMES.
       10 LY-AF                BINARY-LONG OCCURS 106496 TIMES.
       10 LY-ON                BINARY-LONG OCCURS 4096 TIMES.
       10 LY-RETAIN            BINARY-LONG OCCURS 4096 TIMES.
       10 LY-TOP               BINARY-LONG OCCURS 4096 TIMES.
       10 LY-TOPSET            BINARY-LONG OCCURS 4096 TIMES.
       10 LY-NOTIFY            BINARY-LONG OCCURS 106496 TIMES.
       10 LY-VTOP              BINARY-LONG OCCURS 4096 TIMES.
       10 LY-VTOPSET           BINARY-LONG OCCURS 4096 TIMES.
       10 LY-VLOWEST           BINARY-LONG.
       10 LY-INCONS            BINARY-LONG.
       10 LY-LOWEST            BINARY-LONG.
       10 LY-WA                USAGE POINTER OCCURS 106496 TIMES.
       10 LY-VA                USAGE POINTER OCCURS 106496 TIMES.
       10 LY-QA                USAGE POINTER OCCURS 106496 TIMES.
    05 EN-QU                   OCCURS 2 TIMES.
       10 QU-CK-N              BINARY-LONG.
       10 QU-CK                OCCURS 4096 TIMES.
          15 QU-CKX            BINARY-LONG.
          15 QU-CKY            BINARY-LONG.
          15 QU-CKZ            BINARY-LONG.
       10 QU-INC-HEAD          BINARY-LONG.
       10 QU-INC-TAIL          BINARY-LONG.
       10 QU-INC               OCCURS 50000 TIMES.
          15 QU-INC-X          BINARY-LONG.
          15 QU-INC-Y          BINARY-LONG.
          15 QU-INC-Z          BINARY-LONG.
          15 QU-INC-E          BINARY-LONG.
       10 QU-DEC-HEAD          BINARY-LONG.
       10 QU-DEC-TAIL          BINARY-LONG.
       10 QU-DEC               OCCURS 50000 TIMES.
          15 QU-DEC-X          BINARY-LONG.
          15 QU-DEC-Y          BINARY-LONG.
          15 QU-DEC-Z          BINARY-LONG.
          15 QU-DEC-E          BINARY-LONG.
*> Views of one layer (2048 bytes of nibbles) through its pointer: LY-WA the working layer (a light section of the chunk's cache row), LY-VA the published copy and LY-QA a queued
*> layer (both allocated when first needed, freed by L32-DROP-COLUMN).
 01 LW-LAYER BASED.
    05 LW-D                    PIC X(2048).
    05 LW-BYTES REDEFINES LW-D.
       10 LW-B                 BINARY-CHAR UNSIGNED OCCURS 2048 TIMES.
    05 LW-CHARS REDEFINES LW-D.
       10 LW-C                 PIC X OCCURS 2048 TIMES.
 01 LV-LAYER BASED.
    05 LV-D                    PIC X(2048).
 01 LQ-LAYER BASED.
    05 LQ-D                    PIC X(2048).
    05 LQ-BYTES REDEFINES LQ-D.
       10 LQ-B                 BINARY-CHAR UNSIGNED OCCURS 2048 TIMES.
