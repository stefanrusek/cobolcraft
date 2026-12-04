*> The light engine of docs/protocol/32-light-engine.md, sections 4 and 5.1 (T0686, T0688): the update cycle and the block-light rules (the
*> propagation programs L32-PROP-INC and L32-PROP-DEC serve both layers; layer 1 is block light, layer 2 sky light, core/copy/L32.cpy).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-CHECK-BLOCK.
*> USING layer, x, y, z: checkBlock: adds the position to the set of positions to check (a position already in the set is not added twice) (4).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 01 WS-I                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 LINKAGE SECTION.
 01 L-K                    BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING L-K L-X L-Y L-Z.
     MOVE 0 TO WS-FOUND
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > QU-CK-N(L-K)
         IF QU-CKX(L-K, WS-I) = L-X AND QU-CKY(L-K, WS-I) = L-Y AND QU-CKZ(L-K, WS-I) = L-Z
             MOVE 1 TO WS-FOUND
         END-IF
     END-PERFORM
     IF WS-FOUND = 0
         ADD 1 TO QU-CK-N(L-K)
         MOVE L-X TO QU-CKX(L-K, QU-CK-N(L-K))
         MOVE L-Y TO QU-CKY(L-K, QU-CK-N(L-K))
         MOVE L-Z TO QU-CKZ(L-K, QU-CK-N(L-K))
     END-IF
     GOBACK.
 END PROGRAM L32-CHECK-BLOCK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-HAS-WORK.
*> USING layer; gives hasLightWork: the storage has inconsistencies, the check set is not empty or either queue is not empty (4).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 LINKAGE SECTION.
 01 L-K                    BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING L-K L-FLAG.
     MOVE 0 TO L-FLAG
     IF LY-INCONS(L-K) = 1 OR QU-CK-N(L-K) > 0 OR QU-INC-HEAD(L-K) <= QU-INC-TAIL(L-K)
             OR QU-DEC-HEAD(L-K) <= QU-DEC-TAIL(L-K)
         MOVE 1 TO L-FLAG
     END-IF
     GOBACK.
 END PROGRAM L32-HAS-WORK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-PUSH-INC.
*> USING layer, x, y, z, entry: appends a pair to the increase queue (3, 4); a full table (50000) first moves the pairs still waiting to the front.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-K                    BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-ENTRY                BINARY-LONG.
 PROCEDURE DIVISION USING L-K L-X L-Y L-Z L-ENTRY.
     MOVE L-K TO WS-K
     IF QU-INC-TAIL(WS-K) = 50000 AND QU-INC-HEAD(WS-K) > 1
         PERFORM VARYING WS-I FROM QU-INC-HEAD(WS-K) BY 1 UNTIL WS-I > QU-INC-TAIL(WS-K)
             COMPUTE WS-J = WS-I - QU-INC-HEAD(WS-K) + 1
             MOVE QU-INC(WS-K, WS-I) TO QU-INC(WS-K, WS-J)
         END-PERFORM
         COMPUTE QU-INC-TAIL(WS-K) = QU-INC-TAIL(WS-K) - QU-INC-HEAD(WS-K) + 1
         MOVE 1 TO QU-INC-HEAD(WS-K)
     END-IF
     ADD 1 TO QU-INC-TAIL(WS-K)
     MOVE QU-INC-TAIL(WS-K) TO WS-J
     MOVE L-X TO QU-INC-X(WS-K, WS-J)
     MOVE L-Y TO QU-INC-Y(WS-K, WS-J)
     MOVE L-Z TO QU-INC-Z(WS-K, WS-J)
     MOVE L-ENTRY TO QU-INC-E(WS-K, WS-J)
     GOBACK.
 END PROGRAM L32-PUSH-INC.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-PUSH-DEC.
*> USING layer, x, y, z, entry: appends a pair to the decrease queue (3, 4); a full table (50000) first moves the pairs still waiting to the front.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-K                    BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-ENTRY                BINARY-LONG.
 PROCEDURE DIVISION USING L-K L-X L-Y L-Z L-ENTRY.
     MOVE L-K TO WS-K
     IF QU-DEC-TAIL(WS-K) = 50000 AND QU-DEC-HEAD(WS-K) > 1
         PERFORM VARYING WS-I FROM QU-DEC-HEAD(WS-K) BY 1 UNTIL WS-I > QU-DEC-TAIL(WS-K)
             COMPUTE WS-J = WS-I - QU-DEC-HEAD(WS-K) + 1
             MOVE QU-DEC(WS-K, WS-I) TO QU-DEC(WS-K, WS-J)
         END-PERFORM
         COMPUTE QU-DEC-TAIL(WS-K) = QU-DEC-TAIL(WS-K) - QU-DEC-HEAD(WS-K) + 1
         MOVE 1 TO QU-DEC-HEAD(WS-K)
     END-IF
     ADD 1 TO QU-DEC-TAIL(WS-K)
     MOVE QU-DEC-TAIL(WS-K) TO WS-J
     MOVE L-X TO QU-DEC-X(WS-K, WS-J)
     MOVE L-Y TO QU-DEC-Y(WS-K, WS-J)
     MOVE L-Z TO QU-DEC-Z(WS-K, WS-J)
     MOVE L-ENTRY TO QU-DEC-E(WS-K, WS-J)
     GOBACK.
 END PROGRAM L32-PUSH-DEC.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-QUEUE-ENTRY.
*> USING layer, queue (1 increase, 2 decrease), position 1 up (0 for the count only); gives the queue length, then x, y, z and entry of the pair.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 01 WS-AT                  BINARY-LONG.
 LINKAGE SECTION.
 01 L-K                    BINARY-LONG.
 01 L-WHICH                BINARY-LONG.
 01 L-I                    BINARY-LONG.
 01 L-COUNT                BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-ENTRY                BINARY-LONG.
 PROCEDURE DIVISION USING L-K L-WHICH L-I L-COUNT L-X L-Y L-Z L-ENTRY.
     MOVE 0 TO L-X L-Y L-Z L-ENTRY
     IF L-WHICH = 1
         COMPUTE L-COUNT = QU-INC-TAIL(L-K) - QU-INC-HEAD(L-K) + 1
         COMPUTE WS-AT = QU-INC-HEAD(L-K) + L-I - 1
         IF L-I > 0
             MOVE QU-INC-X(L-K, WS-AT) TO L-X
             MOVE QU-INC-Y(L-K, WS-AT) TO L-Y
             MOVE QU-INC-Z(L-K, WS-AT) TO L-Z
             MOVE QU-INC-E(L-K, WS-AT) TO L-ENTRY
         END-IF
     ELSE
         COMPUTE L-COUNT = QU-DEC-TAIL(L-K) - QU-DEC-HEAD(L-K) + 1
         COMPUTE WS-AT = QU-DEC-HEAD(L-K) + L-I - 1
         IF L-I > 0
             MOVE QU-DEC-X(L-K, WS-AT) TO L-X
             MOVE QU-DEC-Y(L-K, WS-AT) TO L-Y
             MOVE QU-DEC-Z(L-K, WS-AT) TO L-Z
             MOVE QU-DEC-E(L-K, WS-AT) TO L-ENTRY
         END-IF
     END-IF
     GOBACK.
 END PROGRAM L32-QUEUE-ENTRY.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-EMISSION.
*> USING x, y, z; gives getEmission of the block engine: the state's emission when it is above 0 and the cell's chunk column has light
*> enabled, else 0 (5.1).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 01 WS-STATE               BINARY-LONG.
 01 WS-COL                 BINARY-LONG.
 01 WS-SID                 BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-EMISSION             BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z L-EMISSION.
     CALL "L32-STATE-AT" USING L-X L-Y L-Z WS-STATE
     MOVE EN-EMIT(WS-STATE + 1) TO L-EMISSION
     IF L-EMISSION > 0
         CALL "L32-LOCATE" USING L-X L-Y L-Z WS-COL WS-SID WS-INDEX
         IF LY-ON(1, WS-COL) = 0
             MOVE 0 TO L-EMISSION
         END-IF
     END-IF
     GOBACK.
 END PROGRAM L32-EMISSION.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-BLOCK-CHECK.
*> USING x, y, z: BlockLightEngine.checkNode (5.1): nothing when the section stores no light; e = emission, s = stored level; e < s stores 0
*> and queues decreaseAllDirections(s), else queues PULL_LIGHT_IN_ENTRY; e > 0 queues increaseLightFromEmission(e, isEmptyShape).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-LAYER               BINARY-LONG VALUE 1.
 01 WS-STORES              BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-KIND                BINARY-LONG.
 01 WS-ENTRY               BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-EMPTY               BINARY-LONG.
 01 WS-DIR                 BINARY-LONG VALUE 0.
 01 WS-PULL                BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING L-X L-Y L-Z.
     CALL "L32-STORES" USING WS-LAYER L-X L-Y L-Z WS-STORES
     IF WS-STORES = 1
         CALL "L32-EMISSION" USING L-X L-Y L-Z WS-E
         CALL "L32-GET-STORED" USING WS-LAYER L-X L-Y L-Z WS-S
         IF WS-E < WS-S
             CALL "L32-SET-STORED" USING WS-LAYER L-X L-Y L-Z WS-ZERO
             MOVE 1 TO WS-KIND
             CALL "L32-ENTRY" USING WS-KIND WS-S WS-ZERO WS-DIR WS-ENTRY
         ELSE
             CALL "L32-ENTRY-CONST" USING WS-PULL WS-ENTRY
         END-IF
         CALL "L32-PUSH-DEC" USING WS-LAYER L-X L-Y L-Z WS-ENTRY
         IF WS-E > 0
             CALL "L32-STATE-AT" USING L-X L-Y L-Z WS-STATE
             CALL "L32-IS-EMPTY-SHAPE" USING WS-STATE WS-EMPTY
             MOVE 3 TO WS-KIND
             CALL "L32-ENTRY" USING WS-KIND WS-E WS-EMPTY WS-DIR WS-ENTRY
             CALL "L32-PUSH-INC" USING WS-LAYER L-X L-Y L-Z WS-ENTRY
         END-IF
     END-IF
     GOBACK.
 END PROGRAM L32-BLOCK-CHECK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-PROP-INC.
*> USING layer, x, y, z, entry, level (the stored level of the cell at dequeue), then the cell's column, section id and nibble index (L32-LOCATE): propagateIncrease (5.1):
*> for each direction of the entry whose neighbour stores light, is lower than level - 1 and than level - opacity, and is not occluded by the shapes (the source state is
*> air when the entry has the from-empty-shape flag), store the new level and queue increaseSkipOneDirection (when above 1).
*> A neighbour inside the cell's own section is addressed by a step of the nibble index, its level and state are read here, and a level is written here for a cell on no
*> face of its section (core/copy/L32.cpy EN-NB, EN-NV, EN-DR); every other case goes through the programs of the storage (L32-LOCATE, L32-STATE-AT, L32-SET-STORED).
*> Two shapes that are both empty never occlude (2.1), so L32-OCCLUDES is asked only when one of them is not.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 COPY CELLS.
 01 WS-INIT                BINARY-LONG VALUE 0.
*> The parts of every queue entry 0 to 4095 (L32-ENTRY-DECODE), filled on the first call: the from level, 1 per direction (ordinal + 1) the entry names, the from-empty-shape flag.
 01 WS-ED-TABLE.
    05 WS-ED               OCCURS 4096 TIMES.
       10 WS-ED-FROM       BINARY-LONG.
       10 WS-ED-EMPTY      BINARY-LONG.
       10 WS-ED-BIT        BINARY-LONG OCCURS 6 TIMES.
 01 WS-II                  BINARY-LONG.
 01 WS-JJ                  BINARY-LONG.
 01 WS-VV                  BINARY-LONG.
 01 WS-BR                  BINARY-LONG.
 01 WS-BITS                BINARY-LONG.
 01 WS-EMISSION            BINARY-LONG.
 01 WS-FROM-EMPTY          BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-D0                  BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-S-PARTS.
    05 WS-S-LOW            BINARY-SHORT UNSIGNED VALUE 0.
    05 FILLER              BINARY-SHORT UNSIGNED VALUE 0.
 01 WS-S REDEFINES WS-S-PARTS BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-EN                  BINARY-LONG.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-NCOL                BINARY-LONG.
 01 WS-NSID                BINARY-LONG.
 01 WS-NIDX                BINARY-LONG.
 01 WS-REL                 BINARY-LONG.
 01 WS-TOPREL              BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-STORES              BINARY-LONG.
 01 WS-NS                  BINARY-LONG.
 01 WS-NSTATE              BINARY-LONG.
 01 WS-EMPTY               BINARY-LONG.
 01 WS-ENTRY               BINARY-LONG.
 01 WS-KE                  BINARY-LONG.
*> Constants as items: a MOVE of a literal to a binary item goes through the run time's general move, a MOVE of an item is a copy.
 01 WS-C0                  BINARY-LONG VALUE 0.
 01 WS-C1                  BINARY-LONG VALUE 1.
 01 WS-CCOL                BINARY-LONG.
 01 WS-CSID                BINARY-LONG.
 01 WS-CIDX                BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-LIM                 BINARY-LONG.
 01 WS-OPACITY             BINARY-LONG.
 01 WS-NEW                 BINARY-LONG.
 01 WS-READY               BINARY-LONG.
 01 WS-SOURCE              BINARY-LONG.
 01 WS-SRC-EMPTY           BINARY-LONG.
 01 WS-OCCLUDED            BINARY-LONG.
 01 WS-INCREASE            BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 01 L-K                    BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-ENTRY                BINARY-LONG.
 01 L-LEVEL                BINARY-LONG.
 01 L-COL                  BINARY-LONG.
 01 L-SID                  BINARY-LONG.
 01 L-INDEX                BINARY-LONG.
 PROCEDURE DIVISION USING L-K L-X L-Y L-Z L-ENTRY L-LEVEL L-COL L-SID L-INDEX.
     IF WS-INIT = 0
         MOVE 1 TO WS-INIT
         PERFORM VARYING WS-II FROM 0 BY 1 UNTIL WS-II > 4095
             CALL "L32-ENTRY-DECODE" USING WS-II WS-ED-FROM(WS-II + 1) WS-BITS WS-ED-EMPTY(WS-II + 1) WS-EMISSION
             MOVE WS-BITS TO WS-VV
             PERFORM VARYING WS-JJ FROM 1 BY 1 UNTIL WS-JJ > 6
                 DIVIDE WS-VV BY 2 GIVING WS-VV REMAINDER WS-BR
                 MOVE WS-BR TO WS-ED-BIT(WS-II + 1, WS-JJ)
             END-PERFORM
         END-PERFORM
     END-IF
     MOVE L-K TO WS-K
     MOVE L-ENTRY TO WS-EN
     ADD 1 TO WS-EN
     MOVE L-COL TO WS-CCOL
     MOVE L-SID TO WS-CSID
     MOVE L-INDEX TO WS-CIDX
     MOVE L-LEVEL TO WS-LEVEL
     MOVE WS-C0 TO WS-READY WS-KE
     IF WS-K = 2 AND WS-CIDX < 256
         CALL "L32-EMPTY-BELOW" USING L-X L-Y L-Z WS-KE
     END-IF
     MOVE WS-ED-EMPTY(WS-EN) TO WS-FROM-EMPTY
     MOVE WS-LEVEL TO WS-LIM
     SUBTRACT 1 FROM WS-LIM
     MOVE EN-NS TO WS-TOPREL
     ADD 1 TO WS-TOPREL
     MOVE WS-C1 TO WS-D
     PERFORM UNTIL WS-D > 6
         IF WS-ED-BIT(WS-EN, WS-D) = 1
             MOVE L-X TO WS-NX
             MOVE EN-DR-DX(WS-D) TO WS-T
             ADD WS-T TO WS-NX
             MOVE L-Y TO WS-NY
             MOVE EN-DR-DY(WS-D) TO WS-T
             ADD WS-T TO WS-NY
             MOVE L-Z TO WS-NZ
             MOVE EN-DR-DZ(WS-D) TO WS-T
             ADD WS-T TO WS-NZ
             IF WS-CSID > 0 AND EN-NB-IN(WS-CIDX + 1, WS-D) = 1
                 MOVE WS-CCOL TO WS-NCOL
                 MOVE WS-CSID TO WS-NSID
                 MOVE WS-CIDX TO WS-NIDX
                 MOVE EN-DR-STEP(WS-D) TO WS-T
                 ADD WS-T TO WS-NIDX
             ELSE
                 CALL "L32-LOCATE" USING WS-NX WS-NY WS-NZ WS-NCOL WS-NSID WS-NIDX
             END-IF
             MOVE WS-C0 TO WS-STORES
             IF WS-NSID > 0
                 MOVE LY-WP(WS-K, WS-NSID) TO WS-STORES
             END-IF
             IF WS-STORES = 1
                 SET ADDRESS OF LW-LAYER TO LY-WA(WS-K, WS-NSID)
                 MOVE EN-NB-BYTE(WS-NIDX + 1) TO WS-Q
                 IF EN-NB-ODD(WS-NIDX + 1) = 0
                     MOVE EN-NV-LOW(LW-B(WS-Q) + 1) TO WS-NS
                 ELSE
                     MOVE EN-NV-HIGH(LW-B(WS-Q) + 1) TO WS-NS
                 END-IF
                 IF WS-LIM > WS-NS
                     MOVE WS-NSID TO WS-REL
                     MOVE EN-COLBASE(WS-NCOL) TO WS-T
                     SUBTRACT WS-T FROM WS-REL
                     IF EN-AVAIL(WS-NCOL) = 1 AND WS-REL >= 2 AND WS-REL <= WS-TOPREL
                         SET ADDRESS OF CE-CHUNK TO EN-CADDR(WS-NCOL)
                         MOVE EN-T4096(WS-REL - 1) TO WS-CELL
                         ADD WS-NIDX TO WS-CELL
                         MOVE CE-STATE(WS-CELL) TO WS-S-LOW
                         MOVE WS-C0 TO WS-NSTATE
                         IF EN-ISAIR(WS-S + 1) = 0
                             MOVE WS-S TO WS-NSTATE
                             ADD EN-STBASE TO WS-NSTATE
                         END-IF
                     ELSE
                         CALL "L32-STATE-AT" USING WS-NX WS-NY WS-NZ WS-NSTATE
                     END-IF
                     MOVE EN-DAMP(WS-NSTATE + 1) TO WS-OPACITY
                     IF WS-OPACITY < 1
                         MOVE WS-C1 TO WS-OPACITY
                     END-IF
                     MOVE WS-LEVEL TO WS-NEW
                     SUBTRACT WS-OPACITY FROM WS-NEW
                     IF WS-NEW > WS-NS
                         IF WS-READY = 0
                             MOVE WS-C0 TO WS-SOURCE
                             IF WS-FROM-EMPTY = 0
                                 CALL "L32-STATE-AT" USING L-X L-Y L-Z WS-SOURCE
                             END-IF
                             CALL "L32-IS-EMPTY-SHAPE" USING WS-SOURCE WS-SRC-EMPTY
                             MOVE WS-C1 TO WS-READY
                         END-IF
                         MOVE WS-C1 TO WS-EMPTY
                         IF EN-OCC(WS-NSTATE + 1) NOT = 0 AND EN-USE(WS-NSTATE + 1) NOT = 0
                             MOVE WS-C0 TO WS-EMPTY
                         END-IF
                         MOVE WS-C0 TO WS-OCCLUDED
                         IF WS-EMPTY = 0 OR WS-SRC-EMPTY = 0
                             MOVE WS-D TO WS-D0
                             SUBTRACT 1 FROM WS-D0
                             CALL "L32-OCCLUDES" USING WS-SOURCE WS-NSTATE WS-D0 WS-OCCLUDED
                         END-IF
                         IF WS-OCCLUDED = 0
                             IF EN-NB-INNER(WS-NIDX + 1) = 1
                                 IF EN-NB-ODD(WS-NIDX + 1) = 0
                                     MOVE EN-NV-KEEPH(LW-B(WS-Q) + 1) TO WS-V
                                     ADD WS-NEW TO WS-V
                                 ELSE
                                     MOVE EN-NV-KEEPL(LW-B(WS-Q) + 1) TO WS-V
                                     MOVE EN-T16(WS-NEW + 1) TO WS-T
                                     ADD WS-T TO WS-V
                                 END-IF
                                 MOVE EN-NV-CHAR(WS-V + 1) TO LW-C(WS-Q)
                                 MOVE WS-C1 TO LY-CH(WS-K, WS-NSID)
                                 MOVE WS-C1 TO LY-AF(WS-K, WS-NSID)
                                 IF EN-TC-F(WS-K, WS-NCOL) = 0
                                     CALL "L32-TOUCH" USING WS-K WS-NSID
                                 END-IF
                             ELSE
                                 CALL "L32-SET-STORED" USING WS-K WS-NX WS-NY WS-NZ WS-NEW
                             END-IF
                             IF WS-NEW > 1
                                 MOVE WS-NEW TO WS-ENTRY
                                 ADD 1008 TO WS-ENTRY
                                 MOVE EN-DR-OPPBIT(WS-D) TO WS-T
                                 SUBTRACT WS-T FROM WS-ENTRY
                                 IF WS-EMPTY = 1
                                     ADD 1024 TO WS-ENTRY
                                 END-IF
                                 CALL "L32-PUSH-INC" USING WS-K WS-NX WS-NY WS-NZ WS-ENTRY
                             END-IF
                             IF WS-K = 2 AND WS-KE > 0
                                 MOVE WS-D TO WS-D0
                                 SUBTRACT 1 FROM WS-D0
                                 CALL "L32-FROM-EMPTY" USING WS-NX WS-NY WS-NZ WS-D0 WS-NEW WS-INCREASE WS-KE
                             END-IF
                         END-IF
                     END-IF
                 END-IF
             END-IF
         END-IF
         ADD 1 TO WS-D
     END-PERFORM
     GOBACK.
 END PROGRAM L32-PROP-INC.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-PROP-DEC.
*> USING layer, x, y, z, entry: propagateDecrease (5.1): for each direction of the entry whose neighbour stores light and is lit: a neighbour with level
*> <= from - 1 was lit from here: store 0, queue a decrease when its emission is below its level and an increase from emission when above 0; a brighter
*> neighbour queues increaseOnlyOneDirection back toward this cell. The sky layer has no emission.
*> Neighbours, levels and states are reached as in L32-PROP-INC; a neighbour whose state emits asks L32-EMISSION (the column's light may be off).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 COPY CELLS.
 01 WS-INIT                BINARY-LONG VALUE 0.
*> The parts of every queue entry 0 to 4095 (L32-ENTRY-DECODE), filled on the first call: the from level, 1 per direction (ordinal + 1) the entry names, the from-empty-shape flag.
 01 WS-ED-TABLE.
    05 WS-ED               OCCURS 4096 TIMES.
       10 WS-ED-FROM       BINARY-LONG.
       10 WS-ED-EMPTY      BINARY-LONG.
       10 WS-ED-BIT        BINARY-LONG OCCURS 6 TIMES.
 01 WS-II                  BINARY-LONG.
 01 WS-JJ                  BINARY-LONG.
 01 WS-VV                  BINARY-LONG.
 01 WS-BR                  BINARY-LONG.
 01 WS-BITS                BINARY-LONG.
 01 WS-EMISSION            BINARY-LONG.
 01 WS-FROM-EMPTY          BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-D0                  BINARY-LONG.
 01 WS-T                   BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-V                   BINARY-LONG.
 01 WS-S-PARTS.
    05 WS-S-LOW            BINARY-SHORT UNSIGNED VALUE 0.
    05 FILLER              BINARY-SHORT UNSIGNED VALUE 0.
 01 WS-S REDEFINES WS-S-PARTS BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-EN                  BINARY-LONG.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-NCOL                BINARY-LONG.
 01 WS-NSID                BINARY-LONG.
 01 WS-NIDX                BINARY-LONG.
 01 WS-REL                 BINARY-LONG.
 01 WS-TOPREL              BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-STORES              BINARY-LONG.
 01 WS-NS                  BINARY-LONG.
 01 WS-NSTATE              BINARY-LONG.
 01 WS-EMPTY               BINARY-LONG.
 01 WS-ENTRY               BINARY-LONG.
 01 WS-KE                  BINARY-LONG.
*> Constants as items: a MOVE of a literal to a binary item goes through the run time's general move, a MOVE of an item is a copy.
 01 WS-C0                  BINARY-LONG VALUE 0.
 01 WS-C1                  BINARY-LONG VALUE 1.
 01 WS-CCOL                BINARY-LONG.
 01 WS-CSID                BINARY-LONG.
 01 WS-CIDX                BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-LIMIT               BINARY-LONG.
 01 WS-KIND                BINARY-LONG VALUE 3.
 01 WS-DECREASE            BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-K                    BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-ENTRY                BINARY-LONG.
 PROCEDURE DIVISION USING L-K L-X L-Y L-Z L-ENTRY.
     IF WS-INIT = 0
         MOVE 1 TO WS-INIT
         PERFORM VARYING WS-II FROM 0 BY 1 UNTIL WS-II > 4095
             CALL "L32-ENTRY-DECODE" USING WS-II WS-ED-FROM(WS-II + 1) WS-BITS WS-ED-EMPTY(WS-II + 1) WS-EMISSION
             MOVE WS-BITS TO WS-VV
             PERFORM VARYING WS-JJ FROM 1 BY 1 UNTIL WS-JJ > 6
                 DIVIDE WS-VV BY 2 GIVING WS-VV REMAINDER WS-BR
                 MOVE WS-BR TO WS-ED-BIT(WS-II + 1, WS-JJ)
             END-PERFORM
         END-PERFORM
     END-IF
     MOVE L-K TO WS-K
     MOVE L-ENTRY TO WS-EN
     ADD 1 TO WS-EN
     MOVE WS-ED-FROM(WS-EN) TO WS-LIMIT
     SUBTRACT 1 FROM WS-LIMIT
     CALL "L32-LOCATE" USING L-X L-Y L-Z WS-CCOL WS-CSID WS-CIDX
     MOVE WS-C0 TO WS-KE
     IF WS-K = 2 AND WS-CIDX < 256
         CALL "L32-EMPTY-BELOW" USING L-X L-Y L-Z WS-KE
     END-IF
     MOVE EN-NS TO WS-TOPREL
     ADD 1 TO WS-TOPREL
     MOVE WS-C1 TO WS-D
     PERFORM UNTIL WS-D > 6
         IF WS-ED-BIT(WS-EN, WS-D) = 1
             MOVE L-X TO WS-NX
             MOVE EN-DR-DX(WS-D) TO WS-T
             ADD WS-T TO WS-NX
             MOVE L-Y TO WS-NY
             MOVE EN-DR-DY(WS-D) TO WS-T
             ADD WS-T TO WS-NY
             MOVE L-Z TO WS-NZ
             MOVE EN-DR-DZ(WS-D) TO WS-T
             ADD WS-T TO WS-NZ
             IF WS-CSID > 0 AND EN-NB-IN(WS-CIDX + 1, WS-D) = 1
                 MOVE WS-CCOL TO WS-NCOL
                 MOVE WS-CSID TO WS-NSID
                 MOVE WS-CIDX TO WS-NIDX
                 MOVE EN-DR-STEP(WS-D) TO WS-T
                 ADD WS-T TO WS-NIDX
             ELSE
                 CALL "L32-LOCATE" USING WS-NX WS-NY WS-NZ WS-NCOL WS-NSID WS-NIDX
             END-IF
             MOVE WS-C0 TO WS-STORES
             IF WS-NSID > 0
                 MOVE LY-WP(WS-K, WS-NSID) TO WS-STORES
             END-IF
             MOVE WS-C0 TO WS-NS
             IF WS-STORES = 1
                 SET ADDRESS OF LW-LAYER TO LY-WA(WS-K, WS-NSID)
                 MOVE EN-NB-BYTE(WS-NIDX + 1) TO WS-Q
                 IF EN-NB-ODD(WS-NIDX + 1) = 0
                     MOVE EN-NV-LOW(LW-B(WS-Q) + 1) TO WS-NS
                 ELSE
                     MOVE EN-NV-HIGH(LW-B(WS-Q) + 1) TO WS-NS
                 END-IF
             END-IF
             IF WS-NS > 0
                 IF WS-NS <= WS-LIMIT
                     MOVE WS-C0 TO WS-E
                     IF WS-K = 1
                         MOVE WS-NSID TO WS-REL
                         MOVE EN-COLBASE(WS-NCOL) TO WS-T
                         SUBTRACT WS-T FROM WS-REL
                         IF EN-AVAIL(WS-NCOL) = 1 AND WS-REL >= 2 AND WS-REL <= WS-TOPREL
                             SET ADDRESS OF CE-CHUNK TO EN-CADDR(WS-NCOL)
                             MOVE EN-T4096(WS-REL - 1) TO WS-CELL
                             ADD WS-NIDX TO WS-CELL
                             MOVE CE-STATE(WS-CELL) TO WS-S-LOW
                             MOVE WS-C0 TO WS-NSTATE
                             IF EN-ISAIR(WS-S + 1) = 0
                                 MOVE WS-S TO WS-NSTATE
                                 ADD EN-STBASE TO WS-NSTATE
                             END-IF
                         ELSE
                             CALL "L32-STATE-AT" USING WS-NX WS-NY WS-NZ WS-NSTATE
                         END-IF
                         MOVE EN-EMIT(WS-NSTATE + 1) TO WS-E
                         IF WS-E > 0
                             CALL "L32-EMISSION" USING WS-NX WS-NY WS-NZ WS-E
                         END-IF
                     END-IF
                     IF EN-NB-INNER(WS-NIDX + 1) = 1
                         IF EN-NB-ODD(WS-NIDX + 1) = 0
                             MOVE EN-NV-KEEPH(LW-B(WS-Q) + 1) TO WS-V
                         ELSE
                             MOVE EN-NV-KEEPL(LW-B(WS-Q) + 1) TO WS-V
                         END-IF
                         MOVE EN-NV-CHAR(WS-V + 1) TO LW-C(WS-Q)
                         MOVE WS-C1 TO LY-CH(WS-K, WS-NSID)
                         MOVE WS-C1 TO LY-AF(WS-K, WS-NSID)
                         IF EN-TC-F(WS-K, WS-NCOL) = 0
                             CALL "L32-TOUCH" USING WS-K WS-NSID
                         END-IF
                     ELSE
                         CALL "L32-SET-STORED" USING WS-K WS-NX WS-NY WS-NZ WS-C0
                     END-IF
                     IF WS-E < WS-NS
                         MOVE WS-NS TO WS-ENTRY
                         ADD 1008 TO WS-ENTRY
                         MOVE EN-DR-OPPBIT(WS-D) TO WS-T
                         SUBTRACT WS-T FROM WS-ENTRY
                         CALL "L32-PUSH-DEC" USING WS-K WS-NX WS-NY WS-NZ WS-ENTRY
                     END-IF
                     IF WS-E > 0
                         CALL "L32-IS-EMPTY-SHAPE" USING WS-NSTATE WS-EMPTY
                         CALL "L32-ENTRY" USING WS-KIND WS-E WS-EMPTY WS-C0 WS-ENTRY
                         CALL "L32-PUSH-INC" USING WS-K WS-NX WS-NY WS-NZ WS-ENTRY
                     END-IF
                     IF WS-K = 2 AND WS-KE > 0
                         MOVE WS-D TO WS-D0
                         SUBTRACT 1 FROM WS-D0
                         CALL "L32-FROM-EMPTY" USING WS-NX WS-NY WS-NZ WS-D0 WS-NS WS-DECREASE WS-KE
                     END-IF
                 ELSE
                     MOVE WS-NS TO WS-ENTRY
                     MOVE EN-DR-OPPBIT(WS-D) TO WS-T
                     ADD WS-T TO WS-ENTRY
                     CALL "L32-PUSH-INC" USING WS-K WS-NX WS-NY WS-NZ WS-ENTRY
                 END-IF
             END-IF
         END-IF
         ADD 1 TO WS-D
     END-PERFORM
     GOBACK.
 END PROGRAM L32-PROP-DEC.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-RUN-UPDATES.
*> USING layer; gives the number of queue pairs processed: runLightUpdates (4): checkNode for every position of the check set, then the set is
*> cleared; the decrease queue is drained, then the increase queue (an emission entry first raises the stored level to its from level; the entry
*> is processed only when the stored level equals the from level); then markNewInconsistencies and swapSectionMap (6.3, 6.4).
*> The from level of an entry is its low four bits (EN-TL16 of its low byte) and an entry from emission is 2048 or more (3); the stored level is read here from the
*> working layer of the cell's section (core/copy/L32.cpy EN-NB, EN-NV).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 01 WS-I                   BINARY-LONG.
 01 WS-H                   BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-E-R REDEFINES WS-E.
    05 WS-EB               BINARY-CHAR UNSIGNED.
 01 WS-FROM                BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-STORES              BINARY-LONG.
 01 WS-COL                 BINARY-LONG.
 01 WS-SID                 BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-Q                   BINARY-LONG.
 01 WS-C0                  BINARY-LONG VALUE 0.
 01 WS-K                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-K                    BINARY-LONG.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-K L-COUNT.
     MOVE L-K TO WS-K
     MOVE 0 TO L-COUNT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > QU-CK-N(WS-K)
         MOVE QU-CKX(WS-K, WS-I) TO WS-X
         MOVE QU-CKY(WS-K, WS-I) TO WS-Y
         MOVE QU-CKZ(WS-K, WS-I) TO WS-Z
         IF WS-K = 1
             CALL "L32-BLOCK-CHECK" USING WS-X WS-Y WS-Z
         ELSE
             CALL "L32-SKY-CHECK" USING WS-X WS-Y WS-Z
         END-IF
     END-PERFORM
     MOVE 0 TO QU-CK-N(WS-K)
     PERFORM UNTIL QU-DEC-HEAD(WS-K) > QU-DEC-TAIL(WS-K)
         MOVE QU-DEC-HEAD(WS-K) TO WS-H
         MOVE QU-DEC-X(WS-K, WS-H) TO WS-X
         MOVE QU-DEC-Y(WS-K, WS-H) TO WS-Y
         MOVE QU-DEC-Z(WS-K, WS-H) TO WS-Z
         MOVE QU-DEC-E(WS-K, WS-H) TO WS-E
         ADD 1 TO QU-DEC-HEAD(WS-K)
         ADD 1 TO L-COUNT
         CALL "L32-PROP-DEC" USING WS-K WS-X WS-Y WS-Z WS-E
     END-PERFORM
     MOVE 1 TO QU-DEC-HEAD(WS-K)
     MOVE 0 TO QU-DEC-TAIL(WS-K)
     PERFORM UNTIL QU-INC-HEAD(WS-K) > QU-INC-TAIL(WS-K)
         MOVE QU-INC-HEAD(WS-K) TO WS-H
         MOVE QU-INC-X(WS-K, WS-H) TO WS-X
         MOVE QU-INC-Y(WS-K, WS-H) TO WS-Y
         MOVE QU-INC-Z(WS-K, WS-H) TO WS-Z
         MOVE QU-INC-E(WS-K, WS-H) TO WS-E
         ADD 1 TO QU-INC-HEAD(WS-K)
         ADD 1 TO L-COUNT
         MOVE EN-TL16(WS-EB + 1) TO WS-FROM
         CALL "L32-LOCATE" USING WS-X WS-Y WS-Z WS-COL WS-SID WS-INDEX
         MOVE WS-C0 TO WS-LEVEL WS-STORES
         IF WS-SID > 0
             MOVE LY-WP(WS-K, WS-SID) TO WS-STORES
         END-IF
         IF WS-STORES = 1
             SET ADDRESS OF LW-LAYER TO LY-WA(WS-K, WS-SID)
             MOVE EN-NB-BYTE(WS-INDEX + 1) TO WS-Q
             IF EN-NB-ODD(WS-INDEX + 1) = 0
                 MOVE EN-NV-LOW(LW-B(WS-Q) + 1) TO WS-LEVEL
             ELSE
                 MOVE EN-NV-HIGH(LW-B(WS-Q) + 1) TO WS-LEVEL
             END-IF
         END-IF
         IF WS-E >= 2048 AND WS-LEVEL < WS-FROM AND WS-STORES = 1
             CALL "L32-SET-STORED" USING WS-K WS-X WS-Y WS-Z WS-FROM
             MOVE WS-FROM TO WS-LEVEL
         END-IF
         IF WS-LEVEL = WS-FROM
             CALL "L32-PROP-INC" USING WS-K WS-X WS-Y WS-Z WS-E WS-LEVEL WS-COL WS-SID WS-INDEX
         END-IF
     END-PERFORM
     MOVE 1 TO QU-INC-HEAD(WS-K)
     MOVE 0 TO QU-INC-TAIL(WS-K)
     CALL "L32-STORAGE-FINISH" USING WS-K
     GOBACK.
 END PROGRAM L32-RUN-UPDATES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. L32-CHUNK-START-BLOCK.
*> USING chunk x, chunk z: BlockLightEngine.propagateLightSources (5.1): enables light for the column, then queues increaseLightFromEmission for every
*> cell whose state emits (emission /= 0), in storage index order (lowest section, Y, then Z, then X ascending).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY L32.
 COPY CELLS.
 01 WS-COL                 BINARY-LONG.
 01 WS-BASE                BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-SEC                 BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-REST                BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-LAYER               BINARY-LONG VALUE 1.
 01 WS-KIND                BINARY-LONG VALUE 3.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-EMPTY               BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-ENTRY               BINARY-LONG.
 LINKAGE SECTION.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-CX L-CZ.
     CALL "L32-COLUMN" USING L-CX L-CZ WS-COL
     IF WS-COL = 0
         GOBACK
     END-IF
     MOVE 1 TO LY-ON(1, WS-COL)
     SET ADDRESS OF CE-CHUNK TO EN-CADDR(WS-COL)
     PERFORM VARYING WS-S FROM 0 BY 1 UNTIL WS-S >= EN-NS
         COMPUTE WS-SEC = (WS-COL - 1) * 24 + WS-S + 1
         IF EN-NONAIR(WS-SEC) > 0
             PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 4096
                 COMPUTE WS-I = WS-S * 4096 + WS-J
                 MOVE CE-STATE(WS-I) TO WS-ID
                 IF EN-ISAIR(WS-ID + 1) = 1
                     MOVE 0 TO WS-ID
                 ELSE
                     ADD EN-STBASE TO WS-ID
                 END-IF
                 MOVE EN-EMIT(WS-ID + 1) TO WS-E
                 IF WS-E NOT = 0
                     COMPUTE WS-Y = (WS-I - 1) / 256
                     COMPUTE WS-REST = WS-I - 1 - WS-Y * 256
                     ADD EN-MINY TO WS-Y
                     COMPUTE WS-Z = WS-REST / 16
                     COMPUTE WS-X = L-CX * 16 + WS-REST - WS-Z * 16
                     COMPUTE WS-Z = L-CZ * 16 + WS-Z
                     CALL "L32-IS-EMPTY-SHAPE" USING WS-ID WS-EMPTY
                     CALL "L32-ENTRY" USING WS-KIND WS-E WS-EMPTY WS-NONE WS-ENTRY
                     CALL "L32-PUSH-INC" USING WS-LAYER WS-X WS-Y WS-Z WS-ENTRY
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM L32-CHUNK-START-BLOCK.
