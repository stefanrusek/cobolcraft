*> Section meshing (research R4; data-model §13 per-face brightness; standin-content §1.1): MESH-SECTION
*> turns the cells of one 16-high section of a replica row into two vertex lists (44-byte vertices,
*> shim-abi §9: x y z u v brightness alpha sky r g b; positions relative to the section's lowest
*> corner): every baked quad of every block (BM-STATE) whose cull direction is not hidden by its
*> neighbour. A neighbour hides a face when its face toward it covers the whole face of the quad's state
*> (state-faces.cob: a full block covers every face, a bottom slab the lower half of a side only), or when it is the same block that fills the cube without occluding (ST-LIKE: lucite against lucite; leaves hide against any leaves block only while the cutoutLeaves option is off, CL-LEAVES-CULL and ST-LEAF; a door, a trapdoor or a fence
*> beside its like hides nothing). The face's light is its direction's factor (up 1.0, north and south 0.8,
*> east and west 0.6, down 0.5) and the light of the cell it looks into, carried apart as a lit vertex
*> (CC-0066; shim-abi section 9): the brightness float is 16 x block light + 4096 x sky light, the sky float
*> -(1 + shade + 256 x occlusion) with the shade in 255ths and the occlusion 255 (none); the shader combines them by the
*> lighting mode, so a change of daylight needs no new mesh. In the vanilla and vibrant modes (CL-LIGHT-MODE not 0; CC-0067) with the ao option on a block that
*> gives off no light is lit corner by corner instead: light and occlusion blended from the cells around each corner (MESH-SMOOTH,
*> mesher-smooth.cob; 12 sections 1.3 to 1.7). In every mode a block that gives off light has its emission as its least block light (1.4) and the
*> face table is that of the dimension type (1.1). The beta mode (CC-0069) is the vanilla mode without the smooth lighting: one light for the face, no
*> occlusion, whatever the ao option says. A change of the mode meshes every section again (OPTIONS-APPLY). The vertex tint is white,
*> except for a face with a tintindex whose block has a tint source (43 section 2: TINT-BLOCK-COLOR with
*> the block's name, ST-BLOCK-NAME, at the cell's position in the world; the biome blend of 43 section
*> 4): its colour as RGB multipliers. Faces whose sprite has partial alpha go to the translucent list.
*> MESH-DIRTY meshes the dirty sections nearest the player first, until the frame's time budget
*> (MB-BUDGET-US) is spent or the section count it is given is reached, and at least one. A section never meshed since its chunk was
*> loaded (WR-MESHED 0: a hole in the picture) goes before one only to be meshed again (the old mesh is still drawn), a section of only air
*> (WR-KIND 1) is done at once and takes no queue place and no budget, and while a never meshed section lies within CL-MESH-NEAR of the player
*> (MB-BOOSTED) the budget and the credit are twice the usual.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MESH-CLOCK.
*> USING CLIENT-STATE, microseconds out (BINARY-DOUBLE): the clock of the frame budget: the injected
*> MB-FAKE-NOW when MB-FAKE is 1 (tests), else the process CPU time (C clock(); the client is one
*> thread, so it is the time spent; CLOCKS_PER_SEC is 1000000).
 DATA DIVISION.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-US                   BINARY-DOUBLE.
 PROCEDURE DIVISION USING CLIENT-STATE L-US.
     IF MB-FAKE = 1
         MOVE MB-FAKE-NOW TO L-US
     ELSE
         CALL STATIC "clock" RETURNING L-US
     END-IF
     GOBACK.
 END PROGRAM MESH-CLOCK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MESH-DIRTY.
*> USING CLIENT-STATE, budget (sections at most, CL-MESH-CANDIDATES the most): see the header. MB-MESHED is the number meshed (the sections of
*> only air included).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-R                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-PCX                 BINARY-LONG.
 01 WS-PCZ                 BINARY-LONG.
 01 WS-PS                  BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-ROWKEY              BINARY-LONG.
 01 WS-LOWER               BINARY-LONG.
 01 WS-KEY                 BINARY-LONG.
 01 WS-DS                  BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-SCAN                BINARY-LONG.
 01 WS-BASE                BINARY-LONG.
 01 WS-REFILL              BINARY-LONG.
 01 WS-LIMIT-US            BINARY-LONG.
 01 WS-CAND.
    05 WS-C-KEY            BINARY-LONG OCCURS 16 TIMES.
    05 WS-C-ROW            BINARY-LONG OCCURS 16 TIMES.
    05 WS-C-SEC            BINARY-LONG OCCURS 16 TIMES.
 01 WS-T0                  BINARY-DOUBLE.
 01 WS-U0                  BINARY-DOUBLE.
 01 WS-T1                  BINARY-DOUBLE.
 01 B-CELLS                PIC X(196608) BASED.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-BUDGET               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-BUDGET.
     MOVE 0 TO MB-MESHED
*>   The sections a block change touched (WR-URGENT) come first, whatever the credit: the faces the change exposes are drawn this frame (a
*>   dense section takes 100 ms, and the credit it overspends keeps the frames after it from meshing: for seconds the player would look
*>   through the hole). At most CL-MESH-URGENT a frame; what they cost is taken off the credit, so the background work pays for it.
     MOVE 0 TO WS-N
     CALL "MESH-CLOCK" USING CLIENT-STATE WS-U0
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > WR-COUNT OR WS-N >= CL-MESH-URGENT
         IF WR-USED(WS-R) = 1
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > CL-MAX-SECTIONS OR WS-N >= CL-MESH-URGENT
                 IF WR-DIRTY(WS-R, WS-S) = 1 AND WR-URGENT(WS-R, WS-S) = 1
                     CALL "MESH-SECTION" USING CLIENT-STATE WS-R WS-S
                     ADD 1 TO WS-N
                     ADD 1 TO MB-MESHED
                     IF MB-FAKE = 1
                         ADD MB-FAKE-STEP TO MB-FAKE-NOW
                     END-IF
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
     IF WS-N > 0 AND MB-CREDIT-ON = 1
         CALL "MESH-CLOCK" USING CLIENT-STATE WS-T1
         COMPUTE MB-CREDIT = MB-CREDIT - (WS-T1 - WS-U0)
     END-IF
*>   With the credit on (the running client), a frame whose meshing ran long (one section of a dense chunk can take 100 ms) is paid back by
*>   frames that mesh nothing: the average is CL-MESH-CREDIT-US a frame (CL-MESH-BOOST-US while the last frame found a hole near the player), and
*>   the frame rate holds while the world loads.
     MOVE CL-MESH-CREDIT-US TO WS-REFILL
     IF MB-BOOSTED = 1
         MOVE CL-MESH-BOOST-US TO WS-REFILL
     END-IF
     IF MB-CREDIT-ON = 1
         ADD WS-REFILL TO MB-CREDIT
         IF MB-CREDIT > WS-REFILL
             MOVE WS-REFILL TO MB-CREDIT
         END-IF
         IF MB-CREDIT < 0
             MOVE 0 TO MB-LAST-US
             GOBACK
         END-IF
     END-IF
     CALL "MESH-CLOCK" USING CLIENT-STATE WS-T0
     MOVE FUNCTION MIN(L-BUDGET, CL-MESH-CANDIDATES) TO WS-K
     COMPUTE WS-PCX = FUNCTION INTEGER(PL-X / 16)
     COMPUTE WS-PCZ = FUNCTION INTEGER(PL-Z / 16)
     COMPUTE WS-PS = FUNCTION INTEGER((PL-Y - PL-MIN-Y) / 16) + 1
     MOVE 0 TO WS-N
*>   The WS-K dirty sections that hold blocks and come first (never meshed before meshed again, each nearest the player first, in units of 16
*>   blocks): the key is the squared distance, 100000000 more for a section already meshed. A row whose chunk is farther than every key of a full
*>   list is passed over, a dirty section whose lower bound (its chunk's distance and its class) is not below the worst of a full list is not
*>   looked at further. A dirty section of only air is meshed here and now.
     PERFORM VARYING WS-R FROM 1 BY 1 UNTIL WS-R > WR-COUNT
         IF WR-USED(WS-R) = 1
             COMPUTE WS-DX = WR-CX(WS-R) - WS-PCX
             COMPUTE WS-DZ = WR-CZ(WS-R) - WS-PCZ
             COMPUTE WS-ROWKEY = WS-DX * WS-DX + WS-DZ * WS-DZ
             MOVE 1 TO WS-SCAN
             IF WS-N >= WS-K
                 IF WS-ROWKEY >= WS-C-KEY(WS-N)
                     MOVE 0 TO WS-SCAN
                 END-IF
             END-IF
             IF WS-SCAN = 1
                 SET ADDRESS OF B-CELLS TO WR-ADDR(WS-R)
                 PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > CL-MAX-SECTIONS
                     IF WR-DIRTY(WS-R, WS-S) = 1
                         IF WR-KIND(WS-R, WS-S) = 0
                             COMPUTE WS-BASE = (WS-S - 1) * 8192
                             MOVE 2 TO WR-KIND(WS-R, WS-S)
                             IF B-CELLS(WS-BASE + 1:8192) = LOW-VALUES
                                 MOVE 1 TO WR-KIND(WS-R, WS-S)
                             END-IF
                         END-IF
                         IF WR-KIND(WS-R, WS-S) = 1
                             CALL "MESH-SECTION" USING CLIENT-STATE WS-R WS-S
                             ADD 1 TO MB-MESHED
                         ELSE
                             MOVE WS-ROWKEY TO WS-LOWER
                             IF WR-MESHED(WS-R, WS-S) = 1
                                 ADD 100000000 TO WS-LOWER
                             END-IF
                             MOVE 1 TO WS-J
                             IF WS-N >= WS-K
                                 IF WS-LOWER >= WS-C-KEY(WS-N)
                                     MOVE 0 TO WS-J
                                 END-IF
                             END-IF
                             IF WS-J = 1
                                 COMPUTE WS-DS = WS-S - WS-PS
                                 COMPUTE WS-KEY = WS-LOWER + WS-DS * WS-DS
                                 IF WS-N < WS-K
                                     ADD 1 TO WS-N
                                     MOVE WS-N TO WS-I
                                     MOVE 1 TO WS-J
                                 ELSE
                                     MOVE 0 TO WS-J
                                     IF WS-KEY < WS-C-KEY(WS-N)
                                         MOVE WS-N TO WS-I
                                         MOVE 1 TO WS-J
                                     END-IF
                                 END-IF
                                 IF WS-J = 1
                                     PERFORM UNTIL WS-I = 1
                                         COMPUTE WS-J = WS-I - 1
                                         IF WS-C-KEY(WS-J) <= WS-KEY
                                             EXIT PERFORM
                                         END-IF
                                         MOVE WS-C-KEY(WS-J) TO WS-C-KEY(WS-I)
                                         MOVE WS-C-ROW(WS-J) TO WS-C-ROW(WS-I)
                                         MOVE WS-C-SEC(WS-J) TO WS-C-SEC(WS-I)
                                         MOVE WS-J TO WS-I
                                     END-PERFORM
                                     MOVE WS-KEY TO WS-C-KEY(WS-I)
                                     MOVE WS-R TO WS-C-ROW(WS-I)
                                     MOVE WS-S TO WS-C-SEC(WS-I)
                                 END-IF
                             END-IF
                         END-IF
                     END-IF
                 END-PERFORM
             END-IF
         END-IF
     END-PERFORM
*>   A never meshed section near the player: a hole in the view, closed at twice the usual cost this frame and the next ones.
     MOVE 0 TO MB-BOOSTED MB-WAITING
     MOVE MB-BUDGET-US TO WS-LIMIT-US
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         IF WS-C-KEY(WS-I) < 100000000
             ADD 1 TO MB-WAITING
         END-IF
     END-PERFORM
     IF WS-N > 0
         IF WS-C-KEY(1) <= CL-MESH-NEAR
             MOVE 1 TO MB-BOOSTED
             COMPUTE WS-LIMIT-US = MB-BUDGET-US * 2
         END-IF
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         IF WS-I > 1
             CALL "MESH-CLOCK" USING CLIENT-STATE WS-T1
             IF WS-T1 - WS-T0 >= WS-LIMIT-US
                 EXIT PERFORM
             END-IF
         END-IF
         CALL "MESH-SECTION" USING CLIENT-STATE WS-C-ROW(WS-I) WS-C-SEC(WS-I)
         ADD 1 TO MB-MESHED
         IF MB-FAKE = 1
             ADD MB-FAKE-STEP TO MB-FAKE-NOW
         END-IF
     END-PERFORM
     CALL "MESH-CLOCK" USING CLIENT-STATE WS-T1
     COMPUTE MB-LAST-US = WS-T1 - WS-T0
     IF MB-CREDIT-ON = 1
         SUBTRACT MB-LAST-US FROM MB-CREDIT
     END-IF
     GOBACK.
 END PROGRAM MESH-DIRTY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MESH-SECTION.
*> USING CLIENT-STATE, row, section (1-based): replaces the section's meshes, marks them for upload. A
*> section of only air has no vertices and is done at once (MB-EMPTY counts it). A cell that is opaque with
*> six opaque neighbours (MESH-HIDDEN) has no visible face and is not looked at further.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CELLS.
 COPY CLTINTQ.
 COPY CLFLUID.
 01 WS-NEIGHBOURS.
    05 WS-NROW             BINARY-LONG OCCURS 4 TIMES.   *> west, east, north, south rows (0 none)
 01 WS-OPAQUE.
    05 WS-OV OCCURS 147456 TIMES.
       10 WS-OV-X          FLOAT-SHORT.
       10 WS-OV-Y          FLOAT-SHORT.
       10 WS-OV-Z          FLOAT-SHORT.
       10 WS-OV-U          FLOAT-SHORT.
       10 WS-OV-V          FLOAT-SHORT.
       10 WS-OV-B          FLOAT-SHORT.
       10 WS-OV-A          FLOAT-SHORT.
       10 WS-OV-S          FLOAT-SHORT.
       10 WS-OV-R          FLOAT-SHORT.
       10 WS-OV-G          FLOAT-SHORT.
       10 WS-OV-BL         FLOAT-SHORT.
 01 WS-TRANSLUCENT.
    05 WS-TV OCCURS 147456 TIMES.
       10 WS-TV-X          FLOAT-SHORT.
       10 WS-TV-Y          FLOAT-SHORT.
       10 WS-TV-Z          FLOAT-SHORT.
       10 WS-TV-U          FLOAT-SHORT.
       10 WS-TV-V          FLOAT-SHORT.
       10 WS-TV-B          FLOAT-SHORT.
       10 WS-TV-A          FLOAT-SHORT.
       10 WS-TV-S          FLOAT-SHORT.
       10 WS-TV-R          FLOAT-SHORT.
       10 WS-TV-G          FLOAT-SHORT.
       10 WS-TV-BL         FLOAT-SHORT.
 01 WS-OCOUNT              BINARY-LONG.
 01 WS-TCOUNT              BINARY-LONG.
 01 WS-DIRS.
    05 FILLER PIC X(3) VALUE "101".
    05 FILLER PIC X(3) VALUE "121".
    05 FILLER PIC X(3) VALUE "110".
    05 FILLER PIC X(3) VALUE "112".
    05 FILLER PIC X(3) VALUE "011".
    05 FILLER PIC X(3) VALUE "211".
 01 WS-DIR-TABLE REDEFINES WS-DIRS.
    05 WS-DIR OCCURS 6 TIMES.
       10 WS-DX            PIC 9.
       10 WS-DY            PIC 9.
       10 WS-DZ            PIC 9.
 01 WS-FACTORS.
    05 FILLER PIC 9V9 VALUE 0.5.
    05 FILLER PIC 9V9 VALUE 1.0.
    05 FILLER PIC 9V9 VALUE 0.8.
    05 FILLER PIC 9V9 VALUE 0.8.
    05 FILLER PIC 9V9 VALUE 0.6.
    05 FILLER PIC 9V9 VALUE 0.6.
 01 WS-FACTOR-TABLE REDEFINES WS-FACTORS.
    05 WS-FACTOR           PIC 9V9 OCCURS 6 TIMES.
 01 WS-BASE                BINARY-LONG.
 01 WS-LAST                BINARY-LONG.
 01 WS-SEC-Y               BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-LY                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-ROW-STATE           BINARY-LONG.
 01 WS-BM                  BINARY-LONG.
 01 WS-NO-STATE            BINARY-LONG VALUE 0.
 01 WS-Q                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-CULL-D              BINARY-LONG.
 01 WS-LIGHT-D             BINARY-LONG.
 01 WS-NB-AT               BINARY-LONG.
 01 WS-OWN-AT              BINARY-LONG.
 01 WS-COVER-AT            BINARY-LONG.
 01 WS-NSTATE              BINARY-LONG.
 01 WS-NSKY                BINARY-LONG.
 01 WS-NBLOCK              BINARY-LONG.
 01 WS-CULL                BINARY-LONG.
 01 WS-HIDDEN              BINARY-LONG.
 01 WS-SPRITE              BINARY-LONG.
 01 WS-BRIGHT              FLOAT-SHORT.
 01 WS-SHADE255            BINARY-LONG.
 01 WS-SKYTERM             FLOAT-SHORT.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-HEIGHT              BINARY-LONG.
 01 WS-BYTES               BINARY-LONG.
 01 WS-CORNERS.
    05 WS-CORNER-SET OCCURS 2 TIMES.                      *> 1 the diagonal of corners 1 and 3, 2 that of corners 2 and 4
       10 WS-CORNER        BINARY-LONG OCCURS 6 TIMES.
 01 WS-ORDER               BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
*> The smooth lighting of the vanilla and vibrant modes (CC-0067; mesher-smooth.cob): the nine rows around the row, and what MESH-SMOOTH gives a quad.
 01 WS-SMOOTH-ON           BINARY-LONG.
 01 WS-CARD-FOR            BINARY-LONG VALUE -1.         *> the face table WS-LSHADE holds (0 default, 1 nether)
 01 WS-CUBIC               BINARY-LONG.
 01 WS-ROWS9.
    05 WS-R9               BINARY-LONG OCCURS 9 TIMES.
    05 WS-MESHING          BINARY-LONG VALUE 0.          *> the number of this meshing (MESH-SMOOTH keeps the cells it read for one)
    05 WS-CARD             BINARY-LONG VALUE 0.          *> the face table of this meshing (12 section 1.1): 0 default, 1 nether
 01 WS-LIT.
    05 WS-LIT-VERTEX OCCURS 4 TIMES.
       10 WS-VB            FLOAT-SHORT.
       10 WS-VS            FLOAT-SHORT.
    05 WS-ALT              BINARY-LONG.
 01 WS-QUV.
    05 WS-QUV-C OCCURS 4 TIMES.
       10 WS-QU            FLOAT-SHORT.
       10 WS-QV            FLOAT-SHORT.
       10 WS-QX            FLOAT-SHORT.
       10 WS-QY            FLOAT-SHORT.
       10 WS-QZ            FLOAT-SHORT.
 01 WS-KP                  BINARY-LONG.
 01 WS-FONE                FLOAT-SHORT VALUE 1.
 COPY CLMIRROR.
 01 WS-FMARK               FLOAT-SHORT VALUE 0.99609375.   *> 255 / 256: alpha multiplier 1 with the reflecting mark (shim-abi section 9, CC-0071)
*> What the path of every quad reads in place of arithmetic (a COMPUTE, a literal moved to a binary item and a move between items of
*> different types each call the run-time library in this build; a table read and an ADD of plain items do not).
 01 WS-NIL                 BINARY-LONG VALUE 0.
 01 WS-FAST.
    05 WS-M16              BINARY-LONG OCCURS 16 TIMES.      *> k x 16 + 1 (index k + 1)
    05 WS-S6               BINARY-LONG OCCURS 65536 TIMES.   *> state x 6 (index state + 1)
    05 WS-CM               BINARY-LONG OCCURS 300 TIMES.     *> (class - 1) x ST-CMAX, for the ST-CMAX of WS-CM-FOR
    05 WS-CM-FOR           BINARY-LONG VALUE -1.
    05 FILLER OCCURS 6 TIMES.
       10 WS-LBS           FLOAT-SHORT OCCURS 256 TIMES.     *> the brightness float of one light for the face: block x 16 + sky + 1
 01 WS-XB                  BINARY-LONG.
 01 WS-YB                  BINARY-LONG.
 01 WS-ZB                  BINARY-LONG.
 01 WS-OWN-BASE            BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-QN                  BINARY-LONG.
 01 WS-TRANS               BINARY-LONG.
 01 WS-NB16                BINARY-SHORT UNSIGNED.
 01 WS-OWN16               BINARY-SHORT UNSIGNED.
 01 WS-FCL.                                                  *> one BM-FCORNER
    05 WS-FI               BINARY-LONG OCCURS 3 TIMES.
    05 WS-FAU              FLOAT-SHORT.
    05 WS-FAV              FLOAT-SHORT.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-POSITIONS.
    05 WS-POS              FLOAT-SHORT OCCURS 273 TIMES.   *> k / 16, k = 0 to 272 (index k + 1)
 01 WS-LIGHTS.
    05 WS-LIGHT-DIR OCCURS 6 TIMES.
       10 WS-LB            FLOAT-SHORT OCCURS 16 TIMES.     *> 16 x block light (the smooth units of 12 section 1.4)
       10 WS-LS            FLOAT-SHORT OCCURS 16 TIMES.     *> 4096 x sky light
       10 WS-LSHADE        FLOAT-SHORT.                     *> -(1 + the face shade in 255ths + 256 x 255): no occlusion yet
 01 WS-BLOCK-ID            BINARY-LONG.
 01 WS-NAME                PIC X(32).
 01 WS-TINT-INDEX          BINARY-LONG.
 01 WS-TINT-CACHE.
    05 WS-TC OCCURS 3 TIMES.
       10 WS-TC-DONE       BINARY-LONG.
       10 WS-TC-R          FLOAT-SHORT.
       10 WS-TC-G          FLOAT-SHORT.
       10 WS-TC-B          FLOAT-SHORT.
 01 WS-TR                  FLOAT-SHORT.
 01 WS-TG                  FLOAT-SHORT.
 01 WS-TB                  FLOAT-SHORT.
 01 WS-CH                  BINARY-DOUBLE.
 01 B-MESH                 PIC X(6488064) BASED.
 01 B-CELLS                PIC X(196608) BASED.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-S                    BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-S.
*>   The tables of sixteenths and of light (built once: float arithmetic is the cost of meshing).
     IF WS-READY = 0
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 272
             COMPUTE WS-POS(WS-K + 1) = WS-K / 16
         END-PERFORM
         PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 6
             PERFORM VARYING WS-C FROM 0 BY 1 UNTIL WS-C > 15
                 COMPUTE WS-LB(WS-D, WS-C + 1) = WS-C * 16
                 COMPUTE WS-LS(WS-D, WS-C + 1) = WS-C * 4096
             END-PERFORM
             PERFORM VARYING WS-C FROM 0 BY 1 UNTIL WS-C > 15
                 PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 15
                     COMPUTE WS-LBS(WS-D, WS-C * 16 + WS-K + 1) = WS-LB(WS-D, WS-C + 1) + WS-LS(WS-D, WS-K + 1)
                 END-PERFORM
             END-PERFORM
         END-PERFORM
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 15
             COMPUTE WS-M16(WS-K + 1) = WS-K * 16 + 1
         END-PERFORM
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 65535
             COMPUTE WS-S6(WS-K + 1) = WS-K * 6
         END-PERFORM
         MOVE 1 TO WS-READY
     END-IF
     MOVE 1 TO WS-CORNER(1, 1) WS-CORNER(1, 4) WS-CORNER(2, 6)
     MOVE 2 TO WS-CORNER(1, 2) WS-CORNER(2, 1) WS-CORNER(2, 4)
     MOVE 3 TO WS-CORNER(1, 3) WS-CORNER(1, 5) WS-CORNER(2, 2)
     MOVE 4 TO WS-CORNER(1, 6) WS-CORNER(2, 3) WS-CORNER(2, 5)
*>   The vanilla and vibrant modes: smooth lighting while the ao option is on (12 section 1.2). The beta mode (CC-0069) never has it: one
*>   light for the face. Every mode has the face table of the dimension type (1.1: the nether table has down and up 0.9).
     MOVE 0 TO WS-SMOOTH-ON
     IF CL-LIGHT-MODE NOT = 0
         MOVE CL-AO TO WS-SMOOTH-ON
     END-IF
     MOVE PL-CARDINAL TO WS-CARD
     IF WS-CARD NOT = WS-CARD-FOR
         PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 6
             COMPUTE WS-SHADE255 ROUNDED = WS-FACTOR(WS-D) * 255
             IF WS-CARD = 1 AND WS-D < 3
                 MOVE 230 TO WS-SHADE255
             END-IF
             COMPUTE WS-LSHADE(WS-D) = 0 - 65281 - WS-SHADE255
         END-PERFORM
         MOVE WS-CARD TO WS-CARD-FOR
     END-IF
     MOVE 0 TO WS-OCOUNT WS-TCOUNT
     MOVE 0 TO MT-COUNT
     CALL "STATE-TABLES-ENSURE" USING CLIENT-STATE
     IF WS-CM-FOR NOT = ST-CMAX
         PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 300
             COMPUTE WS-CM(WS-K) = (WS-K - 1) * ST-CMAX
         END-PERFORM
         MOVE ST-CMAX TO WS-CM-FOR
     END-IF
     CALL "MODEL-SLOT-OF" USING CLIENT-STATE WS-NO-STATE WS-BM
     MOVE PL-HEIGHT TO WS-HEIGHT
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(L-ROW)
     COMPUTE WS-BASE = (L-S - 1) * 4096
     MOVE 15 TO WS-LAST
     COMPUTE WS-SEC-Y = (L-S - 1) * 16
*>   A section of only air: no vertices, none of the neighbour work.
     SET ADDRESS OF B-CELLS TO ADDRESS OF CE-CHUNK
     IF B-CELLS(WS-BASE * 2 + 1:8192) = LOW-VALUES
         MOVE -1 TO WS-LAST
         ADD 1 TO MB-EMPTY
     ELSE
         COMPUTE WS-CX = WR-CX(L-ROW) - 1
         CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WR-CZ(L-ROW) WS-NROW(1)
         COMPUTE WS-CX = WR-CX(L-ROW) + 1
         CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WR-CZ(L-ROW) WS-NROW(2)
         COMPUTE WS-CZ = WR-CZ(L-ROW) - 1
         CALL "WORLD-ROW" USING CLIENT-STATE WR-CX(L-ROW) WS-CZ WS-NROW(3)
         COMPUTE WS-CZ = WR-CZ(L-ROW) + 1
         CALL "WORLD-ROW" USING CLIENT-STATE WR-CX(L-ROW) WS-CZ WS-NROW(4)
*>       The smooth lighting reads the cells diagonally beside the row too.
         IF WS-SMOOTH-ON = 1
             ADD 1 TO WS-MESHING
             MOVE WS-NROW(3) TO WS-R9(2)
             MOVE WS-NROW(1) TO WS-R9(4)
             MOVE L-ROW TO WS-R9(5)
             MOVE WS-NROW(2) TO WS-R9(6)
             MOVE WS-NROW(4) TO WS-R9(8)
             COMPUTE WS-CX = WR-CX(L-ROW) - 1
             COMPUTE WS-CZ = WR-CZ(L-ROW) - 1
             CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-R9(1)
             COMPUTE WS-CZ = WR-CZ(L-ROW) + 1
             CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-R9(7)
             COMPUTE WS-CX = WR-CX(L-ROW) + 1
             CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-R9(9)
             COMPUTE WS-CZ = WR-CZ(L-ROW) - 1
             CALL "WORLD-ROW" USING CLIENT-STATE WS-CX WS-CZ WS-R9(3)
         END-IF
     END-IF
     MOVE 0 TO WS-CELL
     PERFORM VARYING WS-LY FROM 0 BY 1 UNTIL WS-LY > WS-LAST
      PERFORM VARYING WS-Z FROM 0 BY 1 UNTIL WS-Z > WS-LAST
       PERFORM VARYING WS-X FROM WS-NIL BY 1 UNTIL WS-X > WS-LAST
         ADD 1 TO WS-CELL
         MOVE CE-STATE(WS-BASE + WS-CELL) TO WS-STATE
*>       The row of the state's baked quads: its own in the stand-in table, the one taken for it on first
*>       use in a standard world (MODEL-SLOT-OF); 0 when there is none (the cell draws nothing).
         MOVE WS-NIL TO WS-BM
         IF WS-STATE > 0
             IF BM-MODE = 1 AND WS-STATE < CL-MAX-BAKED
                 MOVE WS-STATE TO WS-BM
                     ADD 1 TO WS-BM
             END-IF
             IF BM-MODE = 2 AND WS-STATE < CL-MAX-STATES
                 MOVE BM-SLOT(WS-STATE + 1) TO WS-BM
                 IF WS-BM = 0
                     CALL "MODEL-SLOT-OF" USING CLIENT-STATE WS-STATE WS-BM
                 END-IF
             END-IF
         END-IF
*>       A cell of water or lava draws the fluid mesh (MESH-FLUID, 29a section 10); a liquid block has no baked model.
         IF WS-STATE > 0
             IF ST-FLUID(WS-STATE + 1) > 0
                 MOVE WS-SEC-Y TO WS-Y
                 ADD WS-LY TO WS-Y
                 CALL "MESH-FLUID" USING CLIENT-STATE L-ROW WS-X WS-Y WS-Z WS-LY WS-HEIGHT WS-STATE FLUID-OUT
                 PERFORM VARYING WS-Q FROM 1 BY 1 UNTIL WS-Q > FO-COUNT
*>                   A level reflecting quad counts for the height of the section's water (CC-0071, the planar mirror; mirror.cob).
                     IF FO-TRANSLUCENT(WS-Q) = 1 AND FO-Y(WS-Q, 1) = FO-Y(WS-Q, 2) AND FO-Y(WS-Q, 2) = FO-Y(WS-Q, 3) AND FO-Y(WS-Q, 3) = FO-Y(WS-Q, 4)
                         CALL "MIRROR-TALLY" USING WS-MIRROR-TALLY FO-Y(WS-Q, 1)
                     END-IF
                     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 6
                         MOVE WS-CORNER(1, WS-K) TO WS-C
                         IF FO-TRANSLUCENT(WS-Q) = 1
                             ADD 1 TO WS-TCOUNT
                             MOVE FO-X(WS-Q, WS-C) TO WS-TV-X(WS-TCOUNT)
                             MOVE FO-Y(WS-Q, WS-C) TO WS-TV-Y(WS-TCOUNT)
                             MOVE FO-Z(WS-Q, WS-C) TO WS-TV-Z(WS-TCOUNT)
                             MOVE FO-U(WS-Q, WS-C) TO WS-TV-U(WS-TCOUNT)
                             MOVE FO-V(WS-Q, WS-C) TO WS-TV-V(WS-TCOUNT)
                             MOVE FO-BRIGHT(WS-Q) TO WS-TV-B(WS-TCOUNT)
                             MOVE WS-FMARK TO WS-TV-A(WS-TCOUNT)
                             MOVE FO-SKY(WS-Q) TO WS-TV-S(WS-TCOUNT)
                             MOVE FO-R(WS-Q) TO WS-TV-R(WS-TCOUNT)
                             MOVE FO-G(WS-Q) TO WS-TV-G(WS-TCOUNT)
                             MOVE FO-B(WS-Q) TO WS-TV-BL(WS-TCOUNT)
                         ELSE
                             ADD 1 TO WS-OCOUNT
                             MOVE FO-X(WS-Q, WS-C) TO WS-OV-X(WS-OCOUNT)
                             MOVE FO-Y(WS-Q, WS-C) TO WS-OV-Y(WS-OCOUNT)
                             MOVE FO-Z(WS-Q, WS-C) TO WS-OV-Z(WS-OCOUNT)
                             MOVE FO-U(WS-Q, WS-C) TO WS-OV-U(WS-OCOUNT)
                             MOVE FO-V(WS-Q, WS-C) TO WS-OV-V(WS-OCOUNT)
                             MOVE FO-BRIGHT(WS-Q) TO WS-OV-B(WS-OCOUNT)
                             MOVE WS-FONE TO WS-OV-A(WS-OCOUNT)
                             MOVE FO-SKY(WS-Q) TO WS-OV-S(WS-OCOUNT)
                             MOVE FO-R(WS-Q) TO WS-OV-R(WS-OCOUNT)
                             MOVE FO-G(WS-Q) TO WS-OV-G(WS-OCOUNT)
                             MOVE FO-B(WS-Q) TO WS-OV-BL(WS-OCOUNT)
                         END-IF
                     END-PERFORM
                 END-PERFORM
                 IF ST-FLUID(WS-STATE + 1) < 3
                     MOVE 0 TO WS-BM
                 END-IF
             END-IF
         END-IF
         IF WS-BM > 0
             MOVE WS-SEC-Y TO WS-Y
             ADD WS-LY TO WS-Y
             MOVE WS-STATE TO WS-ROW-STATE
             ADD 1 TO WS-ROW-STATE
             MOVE WS-NIL TO WS-HIDDEN
             IF ST-OPAQUE(WS-ROW-STATE) = 1
                 CALL "MESH-HIDDEN" USING CLIENT-STATE L-ROW WS-NEIGHBOURS WS-HEIGHT WS-X WS-Y WS-Z
                     WS-HIDDEN
             END-IF
             IF WS-HIDDEN = 0
                 MOVE WS-NIL TO WS-TC-DONE(1)
                 MOVE WS-NIL TO WS-TC-DONE(2)
                 MOVE WS-NIL TO WS-TC-DONE(3)
                 MOVE WS-S6(WS-ROW-STATE) TO WS-OWN-BASE
                 MOVE WS-M16(WS-X + 1) TO WS-XB
                 MOVE WS-M16(WS-LY + 1) TO WS-YB
                 MOVE WS-M16(WS-Z + 1) TO WS-ZB
                 MOVE BM-QUAD-COUNT(WS-BM) TO WS-QN
                 PERFORM VARYING WS-Q FROM WS-ONE BY 1 UNTIL WS-Q > WS-QN
*>                   The cull neighbour.
                     MOVE BM-CULL(WS-BM, WS-Q) TO WS-CULL-D
                     MOVE WS-NIL TO WS-CULL
                     IF WS-CULL-D > 0
                         CALL "MESH-CELL" USING CLIENT-STATE L-ROW WS-NEIGHBOURS WS-HEIGHT WS-X
                             WS-Y WS-Z WS-CULL-D WS-NSTATE WS-NSKY WS-NBLOCK
*>                       The neighbour's face toward us hides ours when its class covers ours (state-faces.cob): table reads.
*>                       ST-COVER((the neighbour's class - 1) x ST-CMAX + our class), the places state x 6 + direction.
                         MOVE WS-S6(WS-NSTATE + 1) TO WS-NB-AT
                         ADD WS-CULL-D TO WS-NB-AT
                         MOVE WS-OWN-BASE TO WS-OWN-AT
                         ADD WS-CULL-D TO WS-OWN-AT
                         MOVE ST-NB(WS-NB-AT) TO WS-NB16
                         MOVE WS-CM(WS-NB16) TO WS-COVER-AT
                         MOVE ST-OWN(WS-OWN-AT) TO WS-OWN16
                         ADD WS-OWN16 TO WS-COVER-AT
                         IF ST-COVER(WS-COVER-AT) = 1
                             MOVE WS-ONE TO WS-CULL
                         END-IF
                         IF ST-LIKE(WS-ROW-STATE) = 1
                             IF ST-BLOCK(WS-NSTATE + 1) = ST-BLOCK(WS-ROW-STATE)
                                 MOVE WS-ONE TO WS-CULL
                             END-IF
                         END-IF
*>                       Leaves hide a face against any leaves block only with the cutoutLeaves option off (a flag test, ST-LEAF).
                         IF CL-LEAVES-CULL = 1 AND ST-LEAF(WS-ROW-STATE) = 1 AND ST-LEAF(WS-NSTATE + 1) = 1
                             MOVE WS-ONE TO WS-CULL
                         END-IF
                     END-IF
                     IF WS-CULL = 0
*>                       The light of the cell the face looks into (the cull neighbour when it is that cell); a quad that is not flat on
*>                       the border of its block (a torch, a plant, the top of a slab) of a block that is not a full cube takes the light
*>                       of its own cell (12 section 1.3 step 2: B = P unless faceCubic), so a torch under a block is not drawn from the
*>                       stone it looks into.
                         MOVE BM-SHADE(WS-BM, WS-Q) TO WS-D
                         MOVE WS-D TO WS-LIGHT-D
                         IF BM-OWNLIGHT(WS-BM, WS-Q) = 1 AND ST-OPAQUE(WS-ROW-STATE) = 0
                             MOVE DIR-NONE TO WS-LIGHT-D
                         END-IF
                         IF WS-LIGHT-D NOT = WS-CULL-D OR WS-CULL-D = DIR-NONE
                             CALL "MESH-CELL" USING CLIENT-STATE L-ROW WS-NEIGHBOURS WS-HEIGHT WS-X
                                 WS-Y WS-Z WS-LIGHT-D WS-NSTATE WS-NSKY WS-NBLOCK
                         END-IF
*>                       The vanilla and vibrant modes (CC-0067): a block that gives off no light is lit corner by corner (12 section 1.2 and
*>                       1.3, MESH-SMOOTH); one that gives off light takes the flat path of 1.6 with its emission as the least block light (1.4).
*>                       The beta mode (CC-0069) takes the flat path for every block.
                         MOVE WS-ONE TO WS-ORDER
                         IF WS-SMOOTH-ON = 1 AND ST-EMIT(WS-ROW-STATE) = 0 AND BM-NOAO(WS-BM) = 0
                             MOVE WS-ONE TO WS-CUBIC
                             IF WS-LIGHT-D = DIR-NONE
                                 SUBTRACT 1 FROM WS-CUBIC
                             END-IF
                             CALL "MESH-SMOOTH" USING CLIENT-STATE WS-ROWS9 WS-HEIGHT WS-X WS-Y WS-Z WS-D WS-CUBIC WS-BM WS-Q WS-LIT
                             ADD WS-ALT TO WS-ORDER
                         ELSE
                             IF ST-EMIT(WS-ROW-STATE) > WS-NBLOCK
                                 MOVE ST-EMIT(WS-ROW-STATE) TO WS-NBLOCK
                             END-IF
                             MOVE WS-M16(WS-NBLOCK + 1) TO WS-V
                             ADD WS-NSKY TO WS-V
                             MOVE WS-LBS(WS-D, WS-V) TO WS-BRIGHT
                             MOVE WS-LSHADE(WS-D) TO WS-SKYTERM
                             MOVE WS-BRIGHT TO WS-VB(1) WS-VB(2) WS-VB(3) WS-VB(4)
                             MOVE WS-SKYTERM TO WS-VS(1) WS-VS(2) WS-VS(3) WS-VS(4)
                         END-IF
                         MOVE BM-SPRITE(WS-BM, WS-Q) TO WS-SPRITE
*>                       The four corners: atlas coordinates baked, positions from the table of sixteenths
*>                       (a corner that is not on a sixteenth is added up).
                         PERFORM VARYING WS-C FROM WS-ONE BY 1 UNTIL WS-C > 4
                             MOVE BM-FCORNER(WS-BM, WS-Q, WS-C) TO WS-FCL
                             MOVE WS-FAU TO WS-QU(WS-C)
                             MOVE WS-FAV TO WS-QV(WS-C)
                             MOVE WS-FI(1) TO WS-KP
                             IF WS-KP >= 0
                                 ADD WS-XB TO WS-KP
                                 MOVE WS-POS(WS-KP) TO WS-QX(WS-C)
                             ELSE
                                 COMPUTE WS-QX(WS-C) = WS-X + BM-X(WS-BM, WS-Q, WS-C)
                             END-IF
                             MOVE WS-FI(2) TO WS-KP
                             IF WS-KP >= 0
                                 ADD WS-YB TO WS-KP
                                 MOVE WS-POS(WS-KP) TO WS-QY(WS-C)
                             ELSE
                                 COMPUTE WS-QY(WS-C) = WS-LY + BM-Y(WS-BM, WS-Q, WS-C)
                             END-IF
                             MOVE WS-FI(3) TO WS-KP
                             IF WS-KP >= 0
                                 ADD WS-ZB TO WS-KP
                                 MOVE WS-POS(WS-KP) TO WS-QZ(WS-C)
                             ELSE
                                 COMPUTE WS-QZ(WS-C) = WS-Z + BM-Z(WS-BM, WS-Q, WS-C)
                             END-IF
                         END-PERFORM
*>                       The tint of the face: white without a tintindex or a source.
                         MOVE WS-FONE TO WS-TR WS-TG WS-TB
                         MOVE BM-TINT(WS-BM, WS-Q) TO WS-TINT-INDEX
                         IF WS-TINT-INDEX >= 0 AND WS-TINT-INDEX <= 2
                             IF WS-TC-DONE(WS-TINT-INDEX + 1) = 0
                                 MOVE ST-BLOCK(WS-ROW-STATE) TO WS-BLOCK-ID
                                 MOVE SPACES TO WS-NAME
                                 IF WS-BLOCK-ID >= 0 AND WS-BLOCK-ID < 2048
                                     MOVE ST-BLOCK-NAME(WS-BLOCK-ID + 1) TO WS-NAME
                                 END-IF
*>                               The fluid renderer colours water with the water() source (43 section 2.1).
                                 IF WS-NAME = "water"
                                     MOVE "water_cauldron" TO WS-NAME
                                 END-IF
                                 MOVE WS-NAME TO TQ-NAME
                                 MOVE WS-TINT-INDEX TO TQ-INDEX
                                 MOVE 1 TO TQ-MODE
                                 MOVE 0 TO TQ-HALF TQ-POWER TQ-AGE
                                 COMPUTE TQ-X = WR-CX(L-ROW) * 16 + WS-X
                                 COMPUTE TQ-Y = WS-Y + PL-MIN-Y
                                 COMPUTE TQ-Z = WR-CZ(L-ROW) * 16 + WS-Z
                                 MOVE CL-TINT-RADIUS TO TQ-RADIUS
                                 MOVE 4294967295 TO TQ-COLOUR
                                 IF WS-NAME NOT = SPACES
                                     CALL "TINT-BLOCK-COLOR" USING CLIENT-STATE TINT-QUERY
                                 END-IF
                                 MOVE 1 TO WS-TC-R(WS-TINT-INDEX + 1) WS-TC-G(WS-TINT-INDEX + 1)
                                     WS-TC-B(WS-TINT-INDEX + 1)
*>                               A colour with no alpha (a colormap not loaded: all zero, 43 section 3.1)
*>                               is not applied.
                                 IF TQ-COLOUR >= 16777216
                                     COMPUTE WS-CH = FUNCTION MOD(TQ-COLOUR / 65536, 256)
                                     COMPUTE WS-TC-R(WS-TINT-INDEX + 1) = WS-CH / 255
                                     COMPUTE WS-CH = FUNCTION MOD(TQ-COLOUR / 256, 256)
                                     COMPUTE WS-TC-G(WS-TINT-INDEX + 1) = WS-CH / 255
                                     COMPUTE WS-CH = FUNCTION MOD(TQ-COLOUR, 256)
                                     COMPUTE WS-TC-B(WS-TINT-INDEX + 1) = WS-CH / 255
                                 END-IF
                                 MOVE 1 TO WS-TC-DONE(WS-TINT-INDEX + 1)
                             END-IF
                             MOVE WS-TC-R(WS-TINT-INDEX + 1) TO WS-TR
                             MOVE WS-TC-G(WS-TINT-INDEX + 1) TO WS-TG
                             MOVE WS-TC-B(WS-TINT-INDEX + 1) TO WS-TB
                         END-IF
                         MOVE WS-NIL TO WS-TRANS
                         IF AT-TRANSLUCENT(WS-SPRITE) = 1
                             MOVE WS-ONE TO WS-TRANS
                         END-IF
                         PERFORM VARYING WS-K FROM WS-ONE BY 1 UNTIL WS-K > 6
                             MOVE WS-CORNER(WS-ORDER, WS-K) TO WS-C
                             IF WS-TRANS = 1
                                 ADD 1 TO WS-TCOUNT
                                 MOVE WS-QX(WS-C) TO WS-TV-X(WS-TCOUNT)
                                 MOVE WS-QY(WS-C) TO WS-TV-Y(WS-TCOUNT)
                                 MOVE WS-QZ(WS-C) TO WS-TV-Z(WS-TCOUNT)
                                 MOVE WS-QU(WS-C) TO WS-TV-U(WS-TCOUNT)
                                 MOVE WS-QV(WS-C) TO WS-TV-V(WS-TCOUNT)
                                 MOVE WS-VB(WS-C) TO WS-TV-B(WS-TCOUNT)
                                 MOVE WS-FONE TO WS-TV-A(WS-TCOUNT)
                                 MOVE WS-VS(WS-C) TO WS-TV-S(WS-TCOUNT)
                                 MOVE WS-TR TO WS-TV-R(WS-TCOUNT)
                                 MOVE WS-TG TO WS-TV-G(WS-TCOUNT)
                                 MOVE WS-TB TO WS-TV-BL(WS-TCOUNT)
                             ELSE
                                 ADD 1 TO WS-OCOUNT
                                 MOVE WS-QX(WS-C) TO WS-OV-X(WS-OCOUNT)
                                 MOVE WS-QY(WS-C) TO WS-OV-Y(WS-OCOUNT)
                                 MOVE WS-QZ(WS-C) TO WS-OV-Z(WS-OCOUNT)
                                 MOVE WS-QU(WS-C) TO WS-OV-U(WS-OCOUNT)
                                 MOVE WS-QV(WS-C) TO WS-OV-V(WS-OCOUNT)
                                 MOVE WS-VB(WS-C) TO WS-OV-B(WS-OCOUNT)
                                 MOVE WS-FONE TO WS-OV-A(WS-OCOUNT)
                                 MOVE WS-VS(WS-C) TO WS-OV-S(WS-OCOUNT)
                                 MOVE WS-TR TO WS-OV-R(WS-OCOUNT)
                                 MOVE WS-TG TO WS-OV-G(WS-OCOUNT)
                                 MOVE WS-TB TO WS-OV-BL(WS-OCOUNT)
                             END-IF
                         END-PERFORM
                     END-IF
                 END-PERFORM
             END-IF
         END-IF
       END-PERFORM
      END-PERFORM
     END-PERFORM
*>   The new meshes replace the old ones.
     IF WR-OP-ADDR(L-ROW, L-S) NOT = NULL
         FREE WR-OP-ADDR(L-ROW, L-S)
     END-IF
     IF WR-TR-ADDR(L-ROW, L-S) NOT = NULL
         FREE WR-TR-ADDR(L-ROW, L-S)
     END-IF
     MOVE WS-OCOUNT TO WR-OP-COUNT(L-ROW, L-S)
     MOVE WS-TCOUNT TO WR-TR-COUNT(L-ROW, L-S)
     CALL "MIRROR-TALLY-BEST" USING WS-MIRROR-TALLY WR-WATER-Y(L-ROW, L-S) WR-WATER-N(L-ROW, L-S)
     COMPUTE WS-BYTES = FUNCTION MAX(WS-OCOUNT, 1) * 44
     ALLOCATE WS-BYTES CHARACTERS RETURNING WR-OP-ADDR(L-ROW, L-S)
     SET ADDRESS OF B-MESH TO WR-OP-ADDR(L-ROW, L-S)
     MOVE WS-OPAQUE(1:WS-BYTES) TO B-MESH(1:WS-BYTES)
     COMPUTE WS-BYTES = FUNCTION MAX(WS-TCOUNT, 1) * 44
     ALLOCATE WS-BYTES CHARACTERS RETURNING WR-TR-ADDR(L-ROW, L-S)
     SET ADDRESS OF B-MESH TO WR-TR-ADDR(L-ROW, L-S)
     MOVE WS-TRANSLUCENT(1:WS-BYTES) TO B-MESH(1:WS-BYTES)
     MOVE 0 TO WR-DIRTY(L-ROW, L-S)
     MOVE 0 TO WR-URGENT(L-ROW, L-S)
     MOVE 1 TO WR-UPLOAD(L-ROW, L-S)
     MOVE 1 TO WR-MESHED(L-ROW, L-S)
*>   The translucent quads are in the mesher's order (RENDER-LIST-BUILD sorts them for the eye; CC-0091).
     MOVE 0 TO WR-TR-SORTED(L-ROW, L-S)
     GOBACK.

 END PROGRAM MESH-SECTION.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MESH-HIDDEN.
*> USING CLIENT-STATE, row, neighbour rows (as MESH-CELL), height, x, y, z (in the row; y from the
*> dimension's bottom), hidden out (1 when the six neighbours of the cell are opaque): a neighbour inside
*> the row is read directly, the others through MESH-CELL.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CELLS.
 01 WS-DIRS.
    05 FILLER PIC X(3) VALUE "101".
    05 FILLER PIC X(3) VALUE "121".
    05 FILLER PIC X(3) VALUE "110".
    05 FILLER PIC X(3) VALUE "112".
    05 FILLER PIC X(3) VALUE "011".
    05 FILLER PIC X(3) VALUE "211".
 01 WS-DIR-TABLE REDEFINES WS-DIRS.
    05 WS-DIR OCCURS 6 TIMES.
       10 WS-DX            PIC 9.
       10 WS-DY            PIC 9.
       10 WS-DZ            PIC 9.
 01 WS-D                   BINARY-LONG.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-LIMIT               BINARY-LONG.
 01 WS-TABLES-READY        BINARY-LONG VALUE 0.
 01 WS-Y-TABLE.
    05 WS-Y256             BINARY-LONG OCCURS 400 TIMES.
 01 WS-Z-TABLE.
    05 WS-Z16              BINARY-LONG OCCURS 16 TIMES.
*> The six neighbours of a cell inside the row, as steps in CE-STATE.
 01 WS-STEPS.
    05 FILLER BINARY-LONG VALUE -1.
    05 FILLER BINARY-LONG VALUE 1.
    05 FILLER BINARY-LONG VALUE -16.
    05 FILLER BINARY-LONG VALUE 16.
    05 FILLER BINARY-LONG VALUE -256.
    05 FILLER BINARY-LONG VALUE 256.
 01 FILLER REDEFINES WS-STEPS.
    05 WS-STEP             BINARY-LONG OCCURS 6 TIMES.
 01 WS-V                   BINARY-LONG.
 01 WS-STATE16             BINARY-SHORT UNSIGNED.
 01 WS-NIL                 BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-NEIGHBOURS.
    05 L-NROW              BINARY-LONG OCCURS 4 TIMES.
 01 L-HEIGHT               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-HIDDEN               BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-NEIGHBOURS L-HEIGHT L-X L-Y L-Z L-HIDDEN.
     IF WS-TABLES-READY = 0
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 399
             COMPUTE WS-Y256(WS-K + 1) = WS-K * 256
         END-PERFORM
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 15
             COMPUTE WS-Z16(WS-K + 1) = WS-K * 16
         END-PERFORM
         MOVE 1 TO WS-TABLES-READY
     END-IF
     MOVE WS-ONE TO L-HIDDEN
     SET ADDRESS OF CE-CHUNK TO WR-ADDR(L-ROW)
     MOVE L-HEIGHT TO WS-LIMIT
     SUBTRACT 1 FROM WS-LIMIT
     MOVE L-X TO WS-NX
     MOVE L-Y TO WS-NY
     MOVE L-Z TO WS-NZ
*>   A cell inside the row (not on a side of it, not at the bottom or top): its six neighbours are cells of the row.
     IF WS-NX >= 1 AND WS-NX <= 14 AND WS-NZ >= 1 AND WS-NZ <= 14 AND WS-NY >= 1 AND WS-NY < WS-LIMIT
         MOVE WS-Y256(WS-NY + 1) TO WS-K
         MOVE WS-Z16(WS-NZ + 1) TO WS-V
         ADD WS-V TO WS-K
         ADD WS-NX TO WS-K
         ADD 1 TO WS-K
         PERFORM VARYING WS-D FROM WS-ONE BY 1 UNTIL WS-D > 6
             MOVE WS-STEP(WS-D) TO WS-V
             ADD WS-K TO WS-V
             MOVE CE-STATE(WS-V) TO WS-STATE16
             IF ST-OPAQUE(WS-STATE16 + 1) = 0
                 MOVE WS-NIL TO L-HIDDEN
                 GOBACK
             END-IF
         END-PERFORM
         GOBACK
     END-IF
     PERFORM VARYING WS-D FROM 1 BY 1 UNTIL WS-D > 6 OR L-HIDDEN = 0
         COMPUTE WS-NX = L-X + WS-DX(WS-D) - 1
         COMPUTE WS-NY = L-Y + WS-DY(WS-D) - 1
         COMPUTE WS-NZ = L-Z + WS-DZ(WS-D) - 1
         IF WS-NX >= 0 AND WS-NX <= 15 AND WS-NZ >= 0 AND WS-NZ <= 15
                 AND WS-NY >= 0 AND WS-NY < L-HEIGHT
             MOVE WS-Y256(WS-NY + 1) TO WS-K
             ADD WS-Z16(WS-NZ + 1) TO WS-K
             ADD WS-NX TO WS-K
             ADD 1 TO WS-K
             MOVE CE-STATE(WS-K) TO WS-STATE
         ELSE
             CALL "MESH-CELL" USING CLIENT-STATE L-ROW L-NEIGHBOURS L-HEIGHT L-X L-Y L-Z WS-D
                 WS-STATE WS-SKY WS-BLOCK
         END-IF
         IF ST-OPAQUE(WS-STATE + 1) = 0
             MOVE 0 TO L-HIDDEN
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MESH-HIDDEN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MESH-CELL.
*> USING CLIENT-STATE, row, neighbour rows (west, east, north, south; 0 = not loaded), height,
*> x, y, z (in the row), direction (DIR-*), state out, sky light out, block light out: the
*> neighbour cell in that direction. Beside the row it is read from the neighbouring row (none
*> loaded: void under full sky light); above the world void under full sky light, below it void and
*> dark. The light is read here (the 4-bit cells of LIGHT-GET) without a call: this runs for every
*> visible face.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CELLS.
 COPY CLCONST.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-HALF                BINARY-LONG.
 01 WS-ODD                 BINARY-LONG.
 01 WS-NIB                 BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-STATE16             BINARY-SHORT UNSIGNED.
 01 WS-BYTE8               BINARY-CHAR UNSIGNED.
 01 WS-NIL                 BINARY-LONG VALUE 0.
 01 WS-FULL                BINARY-LONG VALUE 15.
*> Tables of the index arithmetic and of the nibbles (made on the first call): each decimal COMPUTE or DIVIDE costs a hundred nanoseconds, a table read and an ADD
*> a few, and this runs for every neighbour of every visible face.
 01 WS-TABLES-READY        BINARY-LONG VALUE 0.
 01 WS-Y-TABLE.
    05 WS-Y256             BINARY-LONG OCCURS 400 TIMES.
    05 WS-Y128             BINARY-LONG OCCURS 400 TIMES.
 01 WS-Z-TABLE.
    05 WS-Z16              BINARY-LONG OCCURS 16 TIMES.
    05 WS-Z8               BINARY-LONG OCCURS 16 TIMES.
 01 WS-X-TABLE.
    05 WS-XH               BINARY-LONG OCCURS 16 TIMES.
    05 WS-XO               BINARY-LONG OCCURS 16 TIMES.
 01 WS-NIBBLES.
    05 WS-LOW              BINARY-LONG OCCURS 256 TIMES.
    05 WS-HIGH             BINARY-LONG OCCURS 256 TIMES.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ROW                  BINARY-LONG.
 01 L-NEIGHBOURS.
    05 L-NROW              BINARY-LONG OCCURS 4 TIMES.
 01 L-HEIGHT               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-D                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 01 L-SKY                  BINARY-LONG.
 01 L-BLOCK                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ROW L-NEIGHBOURS L-HEIGHT L-X L-Y L-Z L-D L-STATE
         L-SKY L-BLOCK.
     IF WS-TABLES-READY = 0
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 399
             COMPUTE WS-Y256(WS-K + 1) = WS-K * 256
             COMPUTE WS-Y128(WS-K + 1) = WS-K * 128
         END-PERFORM
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 15
             COMPUTE WS-Z16(WS-K + 1) = WS-K * 16
             COMPUTE WS-Z8(WS-K + 1) = WS-K * 8
             DIVIDE WS-K BY 2 GIVING WS-HALF REMAINDER WS-ODD
             MOVE WS-HALF TO WS-XH(WS-K + 1)
             MOVE WS-ODD TO WS-XO(WS-K + 1)
         END-PERFORM
         PERFORM VARYING WS-K FROM 0 BY 1 UNTIL WS-K > 255
             DIVIDE WS-K BY 16 GIVING WS-NIB REMAINDER WS-ODD
             MOVE WS-NIB TO WS-HIGH(WS-K + 1)
             MOVE WS-ODD TO WS-LOW(WS-K + 1)
         END-PERFORM
         MOVE 1 TO WS-TABLES-READY
     END-IF
     MOVE L-X TO WS-NX
     MOVE L-Y TO WS-NY
     MOVE L-Z TO WS-NZ
     EVALUATE L-D
         WHEN DIR-DOWN
             SUBTRACT 1 FROM WS-NY
         WHEN DIR-UP
             ADD 1 TO WS-NY
         WHEN DIR-NORTH
             SUBTRACT 1 FROM WS-NZ
         WHEN DIR-SOUTH
             ADD 1 TO WS-NZ
         WHEN DIR-WEST
             SUBTRACT 1 FROM WS-NX
         WHEN DIR-EAST
             ADD 1 TO WS-NX
     END-EVALUATE
     MOVE WS-NIL TO L-STATE
     MOVE WS-NIL TO L-BLOCK
     MOVE WS-FULL TO L-SKY
     MOVE L-ROW TO WS-ROW
     EVALUATE TRUE
         WHEN WS-NX < 0
             MOVE L-NROW(1) TO WS-ROW
             ADD 16 TO WS-NX
         WHEN WS-NX > 15
             MOVE L-NROW(2) TO WS-ROW
             SUBTRACT 16 FROM WS-NX
         WHEN WS-NZ < 0
             MOVE L-NROW(3) TO WS-ROW
             ADD 16 TO WS-NZ
         WHEN WS-NZ > 15
             MOVE L-NROW(4) TO WS-ROW
             SUBTRACT 16 FROM WS-NZ
     END-EVALUATE
     EVALUATE TRUE
         WHEN WS-NY < 0
             MOVE WS-NIL TO L-SKY
         WHEN WS-NY >= L-HEIGHT OR WS-ROW = 0
             CONTINUE
         WHEN OTHER
             SET ADDRESS OF CE-CHUNK TO WR-ADDR(WS-ROW)
             MOVE WS-Y256(WS-NY + 1) TO WS-K
             MOVE WS-Z16(WS-NZ + 1) TO WS-V
             ADD WS-V TO WS-K
             ADD WS-NX TO WS-K
             MOVE CE-STATE(WS-K + 1) TO WS-STATE16
             IF WS-STATE16 > 0
                 MOVE WS-STATE16 TO L-STATE
             END-IF
*>           The light byte holds two cells, the even one in the low nibble; the first light section
*>           (CE-LIGHT-BYTES bytes) is the one below the dimension.
             MOVE WS-Y128(WS-NY + 1) TO WS-HALF
             MOVE WS-Z8(WS-NZ + 1) TO WS-V
             ADD WS-V TO WS-HALF
             MOVE WS-XH(WS-NX + 1) TO WS-V
             ADD WS-V TO WS-HALF
             MOVE WS-XO(WS-NX + 1) TO WS-ODD
             ADD CE-LIGHT-BYTES TO WS-HALF
             MOVE CE-SKY(WS-HALF + 1) TO WS-BYTE8
             IF WS-ODD = 0
                 MOVE WS-LOW(WS-BYTE8 + 1) TO L-SKY
             ELSE
                 MOVE WS-HIGH(WS-BYTE8 + 1) TO L-SKY
             END-IF
             MOVE CE-BLOCK-LIGHT(WS-HALF + 1) TO WS-BYTE8
             IF WS-ODD = 0
                 MOVE WS-LOW(WS-BYTE8 + 1) TO L-BLOCK
             ELSE
                 MOVE WS-HIGH(WS-BYTE8 + 1) TO L-BLOCK
             END-IF
     END-EVALUATE
     GOBACK.
 END PROGRAM MESH-CELL.
