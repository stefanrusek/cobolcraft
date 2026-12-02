*> The client's moving blocks (specs/003-vanilla-movement/contracts/moving-blocks.md sections 1, 2 and 4; data-model section 6):
*> an overlay of records (MB-BLOCK of CLSTATE.cpy, CTMOVING.cpy members) over the replica, not drawn (CC-0063). Rules:
*> docs/protocol/30-redstone-3-pistons.md sections 3.2, 6, 7.2, 7.4, 7.6 and 10.1; 31-block-entities-1 sections 13.2 and 13.3.
*>   MB-STATE-OF USING key (PIC X(40)), pairs (PIC X(80), "name=value,name=value"), state out     a state of the open set
*>   MB-FIND USING CLIENT-STATE, x, y, z, index out                the record of a cell (0 none)
*>   MB-RECORD-AT USING CLIENT-STATE, x, y, z, MV-RECORD out, found out
*>   MB-PUT USING CLIENT-STATE, MV-RECORD                          the record of its cell is this one
*>   MB-UPDATE USING CLIENT-STATE, x, y, z                         a server block update wrote the cell (7.4)
*>   MB-FORGET USING CLIENT-STATE, chunk x, chunk z; MB-CLEAR USING CLIENT-STATE     a chunk's or the dimension's unload
*>   MB-CHUNK USING CLIENT-STATE, chunk x, chunk z, count, heads, data     the moving piston entries of a chunk's list (7.6)
*>   MB-PISTON-EVENT USING CLIENT-STATE, x, y, z, type, data       the Block Event of a piston (3.2, the client branch)
*>   MB-MOVE-BLOCKS USING CLIENT-STATE, x, y, z, facing, extending, sticky, ok out    moveBlocks on the replica (6)
*>   MB-FINAL USING CLIENT-STATE, x, y, z                          finalTick of the piston record of a cell (7.4)
*>   MB-LID-EVENT USING CLIENT-STATE, x, y, z, parameter           Block Event 1 of a shulker box (13.3)
*>   MB-TICK USING CLIENT-STATE                                    the block entity phase: one tick of every record
*> Not built: the sounds, the item drops and the break effect of a move on the client (10.1): CC-0123.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-STATE-OF.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-KEY                 PIC X(112).
 01 WS-BLOCK               BINARY-LONG.
 01 WS-ROW                 PIC X(819).
 01 WS-STATUS              BINARY-LONG.
 01 WS-FIRST               BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-MATCH               BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-PTR                 BINARY-LONG.
 01 WS-TOKEN               PIC X(80).
 01 WS-WANT-COUNT          BINARY-LONG.
 01 WS-WANT.
    05 WS-W OCCURS 8 TIMES.
       10 WS-W-NAME        PIC X(24).
       10 WS-W-VALUE       PIC X(32).
 01 WS-PROPS.
    05 WS-P-COUNT          BINARY-LONG.
    05 WS-P-ENTRY OCCURS 16 TIMES.
       10 WS-P-NAME        PIC X(24).
       10 WS-P-VALUE       PIC X(32).
 LINKAGE SECTION.
 01 L-KEY                  PIC X(40).
 01 L-PAIRS                PIC X(80).
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-KEY L-PAIRS L-STATE.
     MOVE 0 TO L-STATE
     MOVE SPACES TO WS-KEY
     MOVE L-KEY TO WS-KEY
     CALL "CONTENT-BLOCK-BY-KEY" USING WS-KEY WS-BLOCK WS-ROW WS-STATUS
     IF WS-STATUS NOT = CT-OK
         GOBACK
     END-IF
     MOVE 0 TO WS-WANT-COUNT
     MOVE 1 TO WS-PTR
     PERFORM UNTIL WS-PTR > 80 OR WS-WANT-COUNT >= 8
         MOVE SPACES TO WS-TOKEN
         UNSTRING L-PAIRS DELIMITED BY "," INTO WS-TOKEN WITH POINTER WS-PTR
         IF WS-TOKEN NOT = SPACES
             ADD 1 TO WS-WANT-COUNT
             MOVE SPACES TO WS-W-NAME(WS-WANT-COUNT) WS-W-VALUE(WS-WANT-COUNT)
             UNSTRING WS-TOKEN DELIMITED BY "=" INTO WS-W-NAME(WS-WANT-COUNT) WS-W-VALUE(WS-WANT-COUNT)
         END-IF
     END-PERFORM
     IF WS-WANT-COUNT = 0
         CALL "CONTENT-STATE-DEFAULT" USING WS-BLOCK L-STATE WS-STATUS
         GOBACK
     END-IF
     MOVE WS-ROW TO CT-BLOCK-ROW
     COMPUTE WS-FIRST = FUNCTION NUMVAL(CT-BR-FIRST-STATE)
     COMPUTE WS-COUNT = FUNCTION NUMVAL(CT-BR-STATE-COUNT)
     PERFORM VARYING WS-S FROM WS-FIRST BY 1 UNTIL WS-S >= WS-FIRST + WS-COUNT OR L-STATE NOT = 0
         CALL "CONTENT-STATE-PROPS" USING WS-S WS-PROPS WS-STATUS
         MOVE 1 TO WS-MATCH
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-WANT-COUNT
             MOVE 0 TO WS-HIT
             PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-P-COUNT
                 IF WS-P-NAME(WS-J) = WS-W-NAME(WS-I) AND WS-P-VALUE(WS-J) = WS-W-VALUE(WS-I)
                     MOVE 1 TO WS-HIT
                 END-IF
             END-PERFORM
             IF WS-HIT = 0
                 MOVE 0 TO WS-MATCH
             END-IF
         END-PERFORM
         IF WS-MATCH = 1
             MOVE WS-S TO L-STATE
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MB-STATE-OF.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-FIND.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-INDEX                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-INDEX.
     MOVE 0 TO L-INDEX
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MB-MAX OR L-INDEX > 0
         IF MB-USED(WS-I) = 1 AND MB-X(WS-I) = L-X AND MB-Y(WS-I) = L-Y AND MB-Z(WS-I) = L-Z
             MOVE WS-I TO L-INDEX
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MB-FIND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-RECORD-AT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 COPY CTMOVING.
 01 L-FOUND                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z MV-RECORD L-FOUND.
     MOVE 0 TO L-FOUND
     CALL "MB-FIND" USING CLIENT-STATE L-X L-Y L-Z WS-I
     IF WS-I > 0
         MOVE MB-REC(WS-I) TO MV-RECORD
         MOVE 1 TO L-FOUND
     END-IF
     GOBACK.
 END PROGRAM MB-RECORD-AT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-PUT.
*> The record takes the slot of its cell's record, else a free slot; with every slot used it is not kept.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 COPY CTMOVING.
 PROCEDURE DIVISION USING CLIENT-STATE MV-RECORD.
     CALL "MB-FIND" USING CLIENT-STATE MV-X MV-Y MV-Z WS-AT
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MB-MAX OR WS-AT > 0
         IF MB-USED(WS-I) = 0
             MOVE WS-I TO WS-AT
         END-IF
     END-PERFORM
     IF WS-AT > 0
         MOVE 1 TO MB-USED(WS-AT)
         MOVE 0 TO MB-DEATH(WS-AT)
         MOVE MV-RECORD TO MB-REC(WS-AT)
     END-IF
     GOBACK.
 END PROGRAM MB-PUT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-UPDATE.
*> A server block update wrote the cell (30 part 3 section 7.4: the moving block's cell is overwritten, the entity is removed
*> and, the cell no longer being a moving piston, nothing more is written): the cell's piston record ends. A lid record ends
*> when the cell no longer holds a shulker box.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z.
     CALL "MB-FIND" USING CLIENT-STATE L-X L-Y L-Z WS-I
     IF WS-I = 0
         GOBACK
     END-IF
     IF MB-KIND(WS-I) = 2
         CALL "WORLD-CELL" USING CLIENT-STATE L-X L-Y L-Z WS-STATE WS-SKY WS-BLK
         IF WS-STATE > 0 AND WS-STATE < ST-COUNT AND SB-READY = 1
             IF SB-IS(ST-BLOCK(WS-STATE + 1) + 1) = 1
                 MOVE WS-STATE TO MB-MOVED(WS-I)
                 GOBACK
             END-IF
         END-IF
     END-IF
     MOVE 0 TO MB-USED(WS-I)
     GOBACK.
 END PROGRAM MB-UPDATE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-FORGET.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-CX L-CZ.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MB-MAX
         IF MB-USED(WS-I) = 1
             COMPUTE WS-CX = FUNCTION INTEGER(MB-X(WS-I) / 16)
             COMPUTE WS-CZ = FUNCTION INTEGER(MB-Z(WS-I) / 16)
             IF WS-CX = L-CX AND WS-CZ = L-CZ
                 MOVE 0 TO MB-USED(WS-I)
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MB-FORGET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-CLEAR.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MB-MAX
         MOVE 0 TO MB-USED(WS-I)
     END-PERFORM
     GOBACK.
 END PROGRAM MB-CLEAR.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-CHUNK.
*> USING CLIENT-STATE, chunk x, chunk z, entry count, heads (5 BINARY-LONG an entry: local x, y, local z, type, data length), data
*> (the tags back to back, the network form of a compound): every entry of type 11 (piston) with a tag starts a record (30
*> part 3 section 7.6): blockState a block name (its default state) or a compound of id and properties, facing a byte,
*> progress a float (the previous progress too), extending and source bytes; a key that is absent has its default.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 COPY CTMOVING.
 01 WS-READY               BINARY-LONG VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-E                   BINARY-LONG.
 01 WS-AT                  BINARY-LONG.
 01 WS-OFFSET              BINARY-LONG.
 01 WS-LENGTH              BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-TEN                 BINARY-LONG VALUE 10.
 01 WS-TYPE                BINARY-LONG.
 01 WS-ROOT                BINARY-LONG.
 01 WS-PATH                PIC X(32).
 01 WS-PATH-LENGTH         BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-TEXT                PIC X(64).
 01 WS-TEXT-CAP            BINARY-LONG VALUE 64.
 01 WS-TEXT-LENGTH         BINARY-LONG.
 01 WS-KEY                 PIC X(40).
 01 WS-PAIRS               PIC X(80).
 01 WS-PTR                 BINARY-LONG.
 01 WS-NAME                PIC X(24).
 01 WS-NAME-CAP            BINARY-LONG VALUE 24.
 01 WS-NAME-LENGTH         BINARY-LONG.
 01 WS-ETYPE               BINARY-LONG.
 01 WS-FIRST               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-CX                   BINARY-LONG.
 01 L-CZ                   BINARY-LONG.
 01 L-COUNT                BINARY-LONG.
 01 L-HEADS.
    05 L-HEAD              BINARY-LONG OCCURS 2560 TIMES.
 01 L-DATA                 PIC X(262144).
 PROCEDURE DIVISION USING CLIENT-STATE L-CX L-CZ L-COUNT L-HEADS L-DATA.
     IF WS-READY = 0
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         MOVE 1 TO WS-READY
     END-IF
     MOVE 0 TO WS-OFFSET
     PERFORM VARYING WS-E FROM 0 BY 1 UNTIL WS-E >= L-COUNT
         COMPUTE WS-AT = WS-E * 5
         MOVE L-HEAD(WS-AT + 5) TO WS-LENGTH
         IF L-HEAD(WS-AT + 4) = 11 AND WS-LENGTH > 0 AND WS-LENGTH <= 4096
             INITIALIZE MV-RECORD
             MOVE MV-KIND-PISTON TO MV-KIND
             COMPUTE MV-X = L-CX * 16 + L-HEAD(WS-AT + 1)
             MOVE L-HEAD(WS-AT + 2) TO MV-Y
             COMPUTE MV-Z = L-CZ * 16 + L-HEAD(WS-AT + 3)
             CALL "PB-RESET" USING PB-BUFFER
             CALL "PB-APPEND-BYTES" USING PB-BUFFER L-DATA(WS-OFFSET + 1:WS-LENGTH) WS-LENGTH
             MOVE 0 TO PB-POS
             CALL "NBT-READ-ROOT" USING PB-BUFFER WS-ZERO WS-TYPE
             MOVE PB-POS TO WS-ROOT
             IF WS-TYPE = 10 AND PB-ERROR = 0
                 MOVE "facing" TO WS-PATH
                 MOVE 6 TO WS-PATH-LENGTH
                 CALL "NBT-READ-FIND" USING PB-BUFFER WS-TEN WS-PATH WS-PATH-LENGTH WS-TYPE
                 IF WS-TYPE = 1
                     CALL "PB-GET-BYTE" USING PB-BUFFER WS-BYTE
                     COMPUTE MV-FACING = FUNCTION MOD(FUNCTION ABS(WS-BYTE), 6)
                 END-IF
                 MOVE WS-ROOT TO PB-POS
                 MOVE "progress" TO WS-PATH
                 MOVE 8 TO WS-PATH-LENGTH
                 CALL "NBT-READ-FIND" USING PB-BUFFER WS-TEN WS-PATH WS-PATH-LENGTH WS-TYPE
                 IF WS-TYPE = 5
                     CALL "PB-GET-FLOAT" USING PB-BUFFER MV-PROGRESS
                     MOVE MV-PROGRESS TO MV-PROGRESS-OLD
                 END-IF
                 MOVE WS-ROOT TO PB-POS
                 MOVE "extending" TO WS-PATH
                 MOVE 9 TO WS-PATH-LENGTH
                 CALL "NBT-READ-FIND" USING PB-BUFFER WS-TEN WS-PATH WS-PATH-LENGTH WS-TYPE
                 IF WS-TYPE = 1
                     CALL "PB-GET-BYTE" USING PB-BUFFER WS-BYTE
                     IF WS-BYTE NOT = 0
                         MOVE 1 TO MV-EXTENDING
                     END-IF
                 END-IF
                 MOVE WS-ROOT TO PB-POS
                 MOVE "source" TO WS-PATH
                 MOVE 6 TO WS-PATH-LENGTH
                 CALL "NBT-READ-FIND" USING PB-BUFFER WS-TEN WS-PATH WS-PATH-LENGTH WS-TYPE
                 IF WS-TYPE = 1
                     CALL "PB-GET-BYTE" USING PB-BUFFER WS-BYTE
                     IF WS-BYTE NOT = 0
                         MOVE 1 TO MV-SOURCE
                     END-IF
                 END-IF
*>               blockState: a string, or a compound of id and properties.
                 MOVE SPACES TO WS-KEY WS-PAIRS
                 MOVE WS-ROOT TO PB-POS
                 MOVE "blockState" TO WS-PATH
                 MOVE 10 TO WS-PATH-LENGTH
                 CALL "NBT-READ-FIND" USING PB-BUFFER WS-TEN WS-PATH WS-PATH-LENGTH WS-TYPE
                 IF WS-TYPE = 8
                     MOVE SPACES TO WS-TEXT
                     CALL "NBT-READ-STRING" USING PB-BUFFER WS-TEXT WS-TEXT-CAP WS-TEXT-LENGTH
                     MOVE WS-TEXT TO WS-KEY
                 END-IF
                 IF WS-TYPE = 10
                     MOVE WS-ROOT TO PB-POS
                     MOVE "blockState.id" TO WS-PATH
                     MOVE 13 TO WS-PATH-LENGTH
                     CALL "NBT-READ-FIND" USING PB-BUFFER WS-TEN WS-PATH WS-PATH-LENGTH WS-TYPE
                     IF WS-TYPE = 8
                         MOVE SPACES TO WS-TEXT
                         CALL "NBT-READ-STRING" USING PB-BUFFER WS-TEXT WS-TEXT-CAP WS-TEXT-LENGTH
                         MOVE WS-TEXT TO WS-KEY
                     END-IF
                     MOVE WS-ROOT TO PB-POS
                     MOVE "blockState.properties" TO WS-PATH
                     MOVE 21 TO WS-PATH-LENGTH
                     CALL "NBT-READ-FIND" USING PB-BUFFER WS-TEN WS-PATH WS-PATH-LENGTH WS-TYPE
                     IF WS-TYPE = 10
                         MOVE 1 TO WS-PTR
                         MOVE 1 TO WS-FIRST
                         MOVE 1 TO WS-ETYPE
                         PERFORM UNTIL WS-ETYPE = 0 OR PB-ERROR = 1
                             MOVE SPACES TO WS-NAME
                             CALL "NBT-READ-COMPOUND-NEXT" USING PB-BUFFER WS-ETYPE WS-NAME WS-NAME-CAP WS-NAME-LENGTH
                             IF WS-ETYPE = 8
                                 MOVE SPACES TO WS-TEXT
                                 CALL "NBT-READ-STRING" USING PB-BUFFER WS-TEXT WS-TEXT-CAP WS-TEXT-LENGTH
                                 IF WS-FIRST = 0
                                     STRING "," DELIMITED BY SIZE INTO WS-PAIRS WITH POINTER WS-PTR
                                 END-IF
                                 MOVE 0 TO WS-FIRST
                                 STRING WS-NAME DELIMITED BY SPACE "=" DELIMITED BY SIZE WS-TEXT DELIMITED BY SPACE
                                     INTO WS-PAIRS WITH POINTER WS-PTR
                             END-IF
                             IF WS-ETYPE NOT = 0 AND WS-ETYPE NOT = 8
                                 CALL "NBT-READ-SKIP" USING PB-BUFFER WS-ETYPE
                             END-IF
                         END-PERFORM
                     END-IF
                 END-IF
                 IF WS-KEY NOT = SPACES
                     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS MV-STATE
                 END-IF
                 CALL "MB-PUT" USING CLIENT-STATE MV-RECORD
             END-IF
         END-IF
         ADD WS-LENGTH TO WS-OFFSET
     END-PERFORM
     GOBACK.
 END PROGRAM MB-CHUNK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-FINAL.
*> finalTick of the piston record of a cell on the client (30 part 3 section 7.4): the record is removed; a cell that is still
*> a moving piston becomes air for a source piston's record, else the moved state.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-I                   BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 01 WS-NEW                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z.
     CALL "MB-FIND" USING CLIENT-STATE L-X L-Y L-Z WS-I
     IF WS-I = 0
         GOBACK
     END-IF
     IF MB-KIND(WS-I) NOT = 1
         GOBACK
     END-IF
     MOVE 0 TO MB-USED(WS-I)
     CALL "WORLD-CELL" USING CLIENT-STATE L-X L-Y L-Z WS-STATE WS-SKY WS-BLK
     IF WS-STATE > 0 AND WS-STATE < ST-COUNT
         IF ST-BLOCK-NAME(ST-BLOCK(WS-STATE + 1) + 1) = "moving_piston"
             MOVE MB-MOVED(WS-I) TO WS-NEW
             IF MB-SOURCE(WS-I) = 1
                 MOVE 0 TO WS-NEW
             END-IF
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE L-X L-Y L-Z WS-NEW
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MB-FINAL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-MOVE-BLOCKS.
*> moveBlocks on the replica (30 part 3 section 6; 10.1: with the client's own copy of the world): the head of a retraction is
*> removed, the structure is resolved (PST-RESOLVE over the replica's world access), the destroyed cells become air, the
*> pushed blocks move far end first into moving piston cells with their records, an extension gets the head's moving block,
*> the vacated cells become air. ok 0: the resolver failed and nothing was changed.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMWORLD.
 COPY CTMOVING.
 COPY PSTATE.
 01 WS-DIRS                PIC X(30) VALUE "down up   northsouthwest east ".
 01 WS-DIR-TABLE REDEFINES WS-DIRS.
    05 WS-DIR-NAME         PIC X(5) OCCURS 6 TIMES.
 01 WS-KEY                 PIC X(40).
 01 WS-PAIRS               PIC X(80).
 01 WS-DX                  BINARY-LONG.
 01 WS-DY                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-MX                  BINARY-LONG.
 01 WS-MY                  BINARY-LONG.
 01 WS-MZ                  BINARY-LONG.
 01 WS-HX                  BINARY-LONG.
 01 WS-HY                  BINARY-LONG.
 01 WS-HZ                  BINARY-LONG.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-MOVE-DIR            BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 01 WS-MOVING              BINARY-LONG.
 01 WS-MOVING-HEAD         BINARY-LONG.
 01 WS-HEAD                BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-I                   BINARY-LONG.
 01 WS-J                   BINARY-LONG.
 01 WS-NPUSH               BINARY-LONG.
 01 WS-NDEST               BINARY-LONG.
 01 WS-LISTS.
    05 WS-P OCCURS 64 TIMES.
       10 WS-P-X           BINARY-LONG.
       10 WS-P-Y           BINARY-LONG.
       10 WS-P-Z           BINARY-LONG.
       10 WS-P-STATE       BINARY-LONG.
       10 WS-P-LIVE        BINARY-LONG.
    05 WS-D OCCURS 64 TIMES.
       10 WS-D-X           BINARY-LONG.
       10 WS-D-Y           BINARY-LONG.
       10 WS-D-Z           BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-FACING               BINARY-LONG.
 01 L-EXT                  BINARY-LONG.
 01 L-STICKY               BINARY-LONG.
 01 L-OK                   BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-FACING L-EXT L-STICKY L-OK.
     MOVE 0 TO L-OK
     CALL "PST-DIRECTION" USING L-FACING WS-DX WS-DY WS-DZ
     COMPUTE WS-HX = L-X + WS-DX
     COMPUTE WS-HY = L-Y + WS-DY
     COMPUTE WS-HZ = L-Z + WS-DZ
     IF L-EXT = 0
         CALL "WORLD-CELL" USING CLIENT-STATE WS-HX WS-HY WS-HZ WS-STATE WS-SKY WS-BLK
         IF WS-STATE > 0 AND WS-STATE < ST-COUNT
             IF ST-BLOCK-NAME(ST-BLOCK(WS-STATE + 1) + 1) = "piston_head"
                 CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-HX WS-HY WS-HZ WS-AIR
             END-IF
         END-IF
     END-IF
     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
     CALL "PST-RESOLVE" USING MW-WORLD L-X L-Y L-Z L-FACING L-EXT L-OK
     IF L-OK = 0
         GOBACK
     END-IF
     MOVE PS-NPUSH TO WS-NPUSH
     MOVE PS-NDEST TO WS-NDEST
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-NPUSH
         MOVE PS-P-X(WS-I) TO WS-P-X(WS-I)
         MOVE PS-P-Y(WS-I) TO WS-P-Y(WS-I)
         MOVE PS-P-Z(WS-I) TO WS-P-Z(WS-I)
         CALL "WORLD-CELL" USING CLIENT-STATE WS-P-X(WS-I) WS-P-Y(WS-I) WS-P-Z(WS-I) WS-P-STATE(WS-I) WS-SKY WS-BLK
         MOVE 1 TO WS-P-LIVE(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-NDEST
         MOVE PS-D-X(WS-I) TO WS-D-X(WS-I)
         MOVE PS-D-Y(WS-I) TO WS-D-Y(WS-I)
         MOVE PS-D-Z(WS-I) TO WS-D-Z(WS-I)
     END-PERFORM
     MOVE L-FACING TO WS-MOVE-DIR
     IF L-EXT = 0
         COMPUTE WS-MOVE-DIR = L-FACING + 1 - 2 * FUNCTION MOD(L-FACING, 2)
     END-IF
     CALL "PST-DIRECTION" USING WS-MOVE-DIR WS-MX WS-MY WS-MZ
*>   The moving piston states of the facing: type normal for a pushed block, the piston's type for the head.
     MOVE "moving_piston" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     STRING "facing=" DELIMITED BY SIZE WS-DIR-NAME(L-FACING + 1) DELIMITED BY SPACE ",type=normal" DELIMITED BY SIZE INTO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-MOVING
     MOVE WS-MOVING TO WS-MOVING-HEAD
     MOVE "piston_head" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     STRING "facing=" DELIMITED BY SIZE WS-DIR-NAME(L-FACING + 1) DELIMITED BY SPACE ",short=false,type=normal" DELIMITED BY SIZE
         INTO WS-PAIRS
     IF L-STICKY = 1
         MOVE SPACES TO WS-PAIRS
         STRING "facing=" DELIMITED BY SIZE WS-DIR-NAME(L-FACING + 1) DELIMITED BY SPACE ",short=false,type=sticky" DELIMITED BY SIZE
             INTO WS-PAIRS
     END-IF
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-HEAD
     IF L-STICKY = 1
         MOVE "moving_piston" TO WS-KEY
         MOVE SPACES TO WS-PAIRS
         STRING "facing=" DELIMITED BY SIZE WS-DIR-NAME(L-FACING + 1) DELIMITED BY SPACE ",type=sticky" DELIMITED BY SIZE
             INTO WS-PAIRS
         CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-MOVING-HEAD
     END-IF
*>   destroy, last entry first (step 5)
     PERFORM VARYING WS-I FROM WS-NDEST BY -1 UNTIL WS-I < 1
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-D-X(WS-I) WS-D-Y(WS-I) WS-D-Z(WS-I) WS-AIR
     END-PERFORM
*>   push, the block farthest from the piston first (step 6)
     PERFORM VARYING WS-I FROM WS-NPUSH BY -1 UNTIL WS-I < 1
         COMPUTE WS-NX = WS-P-X(WS-I) + WS-MX
         COMPUTE WS-NY = WS-P-Y(WS-I) + WS-MY
         COMPUTE WS-NZ = WS-P-Z(WS-I) + WS-MZ
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-NPUSH
             IF WS-P-X(WS-J) = WS-NX AND WS-P-Y(WS-J) = WS-NY AND WS-P-Z(WS-J) = WS-NZ
                 MOVE 0 TO WS-P-LIVE(WS-J)
             END-IF
         END-PERFORM
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-NX WS-NY WS-NZ WS-MOVING
         INITIALIZE MV-RECORD
         MOVE MV-KIND-PISTON TO MV-KIND
         MOVE WS-NX TO MV-X
         MOVE WS-NY TO MV-Y
         MOVE WS-NZ TO MV-Z
         MOVE WS-P-STATE(WS-I) TO MV-STATE
         MOVE L-FACING TO MV-FACING
         MOVE L-EXT TO MV-EXTENDING
         CALL "MB-PUT" USING CLIENT-STATE MV-RECORD
     END-PERFORM
*>   the head (step 7)
     IF L-EXT = 1
         PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-NPUSH
             IF WS-P-X(WS-J) = WS-HX AND WS-P-Y(WS-J) = WS-HY AND WS-P-Z(WS-J) = WS-HZ
                 MOVE 0 TO WS-P-LIVE(WS-J)
             END-IF
         END-PERFORM
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-HX WS-HY WS-HZ WS-MOVING-HEAD
         INITIALIZE MV-RECORD
         MOVE MV-KIND-PISTON TO MV-KIND
         MOVE WS-HX TO MV-X
         MOVE WS-HY TO MV-Y
         MOVE WS-HZ TO MV-Z
         MOVE WS-HEAD TO MV-STATE
         MOVE L-FACING TO MV-FACING
         MOVE 1 TO MV-EXTENDING MV-SOURCE
         CALL "MB-PUT" USING CLIENT-STATE MV-RECORD
     END-IF
*>   the vacated cells (step 8)
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-NPUSH
         IF WS-P-LIVE(WS-I) = 1
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-P-X(WS-I) WS-P-Y(WS-I) WS-P-Z(WS-I) WS-AIR
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MB-MOVE-BLOCKS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-PISTON-EVENT.
*> The Block Event of a piston on the client (30 part 3 section 3.2 with the power re-check and both cancel rules skipped,
*> 10.1): the cell must hold a piston or sticky piston of the replica; its facing is read from the state. Type 0 extends
*> (MB-MOVE-BLOCKS, then the base is extended). Types 1 and 2 contract: a half-built head ahead is finished, the base becomes
*> a moving piston with the record of the retracted piston (facing of data & 7), and a sticky piston finishes a block still
*> moving out two ahead, or pulls a pushable block there (type 1), or removes the head; a plain piston removes the head.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMWORLD.
 COPY CTMOVING.
 COPY CTBSHAPE.
 01 WS-DIRS                PIC X(30) VALUE "down up   northsouthwest east ".
 01 WS-DIR-TABLE REDEFINES WS-DIRS.
    05 WS-DIR-NAME         PIC X(5) OCCURS 6 TIMES.
 01 WS-KEY                 PIC X(40).
 01 WS-PAIRS               PIC X(80).
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-STICKY              BINARY-LONG.
 01 WS-FACING              BINARY-LONG.
 01 WS-BACK                BINARY-LONG.
 01 WS-DATA-FACING         BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-OK                  BINARY-LONG.
 01 WS-NEW                 BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DY                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-HX                  BINARY-LONG.
 01 WS-HY                  BINARY-LONG.
 01 WS-HZ                  BINARY-LONG.
 01 WS-TX                  BINARY-LONG.
 01 WS-TY                  BINARY-LONG.
 01 WS-TZ                  BINARY-LONG.
 01 WS-S2                  BINARY-LONG.
 01 WS-K2                  BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-FOUND-MOVING        BINARY-LONG.
 01 WS-PUSHABLE            BINARY-LONG.
 01 WS-PULL                BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-TYPE                 BINARY-LONG.
 01 L-DATA                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-TYPE L-DATA.
     CALL "WORLD-CELL" USING CLIENT-STATE L-X L-Y L-Z WS-STATE WS-SKY WS-BLK
     CALL "PST-BLOCK-KIND" USING WS-STATE WS-KIND
     IF WS-KIND NOT = 3 AND WS-KIND NOT = 4
         GOBACK
     END-IF
     MOVE 0 TO WS-STICKY
     MOVE "piston" TO WS-KEY
     IF WS-KIND = 4
         MOVE 1 TO WS-STICKY
         MOVE "sticky_piston" TO WS-KEY
     END-IF
     CALL "SHULKER-FACING" USING WS-STATE WS-FACING
     CALL "PST-DIRECTION" USING WS-FACING WS-DX WS-DY WS-DZ
     COMPUTE WS-HX = L-X + WS-DX
     COMPUTE WS-HY = L-Y + WS-DY
     COMPUTE WS-HZ = L-Z + WS-DZ
     IF L-TYPE = 0
         CALL "MB-MOVE-BLOCKS" USING CLIENT-STATE L-X L-Y L-Z WS-FACING WS-ONE WS-STICKY WS-OK
         IF WS-OK = 1
             MOVE SPACES TO WS-PAIRS
             STRING "extended=true,facing=" DELIMITED BY SIZE WS-DIR-NAME(WS-FACING + 1) DELIMITED BY SPACE INTO WS-PAIRS
             CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-NEW
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE L-X L-Y L-Z WS-NEW
         END-IF
         GOBACK
     END-IF
     IF L-TYPE NOT = 1 AND L-TYPE NOT = 2
         GOBACK
     END-IF
*>   1. a half-built head ahead is finished at once.
     CALL "MB-FINAL" USING CLIENT-STATE WS-HX WS-HY WS-HZ
*>   2. the base becomes a moving piston with the record of the retracted piston.
     COMPUTE WS-DATA-FACING = FUNCTION MOD(L-DATA, 8)
     COMPUTE WS-DATA-FACING = FUNCTION MOD(WS-DATA-FACING, 6)
     INITIALIZE MV-RECORD
     MOVE MV-KIND-PISTON TO MV-KIND
     MOVE L-X TO MV-X
     MOVE L-Y TO MV-Y
     MOVE L-Z TO MV-Z
     MOVE SPACES TO WS-PAIRS
     STRING "extended=false,facing=" DELIMITED BY SIZE WS-DIR-NAME(WS-DATA-FACING + 1) DELIMITED BY SPACE INTO WS-PAIRS
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS MV-STATE
     MOVE WS-FACING TO MV-FACING
     MOVE 1 TO MV-SOURCE
     MOVE "moving_piston" TO WS-KEY
     MOVE SPACES TO WS-PAIRS
     IF WS-STICKY = 1
         STRING "facing=" DELIMITED BY SIZE WS-DIR-NAME(WS-FACING + 1) DELIMITED BY SPACE ",type=sticky" DELIMITED BY SIZE INTO WS-PAIRS
     ELSE
         STRING "facing=" DELIMITED BY SIZE WS-DIR-NAME(WS-FACING + 1) DELIMITED BY SPACE ",type=normal" DELIMITED BY SIZE INTO WS-PAIRS
     END-IF
     CALL "MB-STATE-OF" USING WS-KEY WS-PAIRS WS-NEW
     CALL "WORLD-BLOCK-SET" USING CLIENT-STATE L-X L-Y L-Z WS-NEW
     CALL "MB-PUT" USING CLIENT-STATE MV-RECORD
     IF WS-STICKY = 0
         CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-HX WS-HY WS-HZ WS-AIR
         GOBACK
     END-IF
*>   4. the sticky piston: the cell two ahead.
     COMPUTE WS-TX = L-X + 2 * WS-DX
     COMPUTE WS-TY = L-Y + 2 * WS-DY
     COMPUTE WS-TZ = L-Z + 2 * WS-DZ
     CALL "WORLD-CELL" USING CLIENT-STATE WS-TX WS-TY WS-TZ WS-S2 WS-SKY WS-BLK
     MOVE 0 TO WS-FOUND-MOVING
     CALL "MB-FIND" USING CLIENT-STATE WS-TX WS-TY WS-TZ WS-I
     IF WS-I > 0
         IF MB-KIND(WS-I) = 1 AND MB-FACING(WS-I) = WS-FACING AND MB-EXTENDING(WS-I) = 1
             CALL "MB-FINAL" USING CLIENT-STATE WS-TX WS-TY WS-TZ
             MOVE 1 TO WS-FOUND-MOVING
         END-IF
     END-IF
     IF WS-FOUND-MOVING = 0
         MOVE 0 TO WS-PULL
         IF L-TYPE = 1 AND WS-S2 NOT = 0
             COMPUTE WS-BACK = WS-FACING + 1 - 2 * FUNCTION MOD(WS-FACING, 2)
             CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
             CALL "PST-PUSHABLE" USING MW-WORLD WS-TX WS-TY WS-TZ WS-BACK WS-ZERO WS-FACING WS-PUSHABLE
             CALL "PST-BLOCK-KIND" USING WS-S2 WS-K2
             IF WS-PUSHABLE = 1 AND WS-S2 < BSH-MAX-STATES
                 IF BSH-PUSH(WS-S2 + 1) = 0 OR WS-K2 = 3 OR WS-K2 = 4
                     MOVE 1 TO WS-PULL
                 END-IF
             END-IF
         END-IF
         IF WS-PULL = 1
             CALL "MB-MOVE-BLOCKS" USING CLIENT-STATE L-X L-Y L-Z WS-FACING WS-ZERO WS-STICKY WS-OK
         ELSE
             CALL "WORLD-BLOCK-SET" USING CLIENT-STATE WS-HX WS-HY WS-HZ WS-AIR
         END-IF
     END-IF
     GOBACK.
 END PROGRAM MB-PISTON-EVENT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-LID-EVENT.
*> USING CLIENT-STATE, x, y, z, parameter: Block Event 1 of a shulker box whose cell holds one (31 part 1 section 13.3
*> triggerEvent): the open count is the parameter; 0 makes the lid closing, 1 opening, 2 or more changes neither. The lid's
*> record is made when the cell has none (closed at progress 0).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTMOVING.
 01 WS-FOUND               BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-PARAM                BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-X L-Y L-Z L-PARAM.
     CALL "MB-RECORD-AT" USING CLIENT-STATE L-X L-Y L-Z MV-RECORD WS-FOUND
     IF WS-FOUND = 0 OR MV-KIND NOT = MV-KIND-SHULKER
         CALL "WORLD-CELL" USING CLIENT-STATE L-X L-Y L-Z WS-STATE WS-SKY WS-BLK
         INITIALIZE MV-RECORD
         MOVE MV-KIND-SHULKER TO MV-KIND
         MOVE L-X TO MV-X
         MOVE L-Y TO MV-Y
         MOVE L-Z TO MV-Z
         MOVE WS-STATE TO MV-STATE
         CALL "SHULKER-FACING" USING WS-STATE MV-FACING
     END-IF
     MOVE L-PARAM TO MV-OPEN-COUNT
     IF L-PARAM = 0
         MOVE 3 TO MV-STATUS
     END-IF
     IF L-PARAM = 1
         MOVE 1 TO MV-STATUS
     END-IF
     CALL "MB-PUT" USING CLIENT-STATE MV-RECORD
     GOBACK.
 END PROGRAM MB-LID-EVENT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. MB-TICK.
*> USING CLIENT-STATE: the block entity phase of a client tick, after the player's tick (59 section 2.1): one tick of every
*> record. A moving piston (30 part 3 section 7.2): while its progress is below 1 the player is pushed (MOTION-PISTON) and the
*> progress rises by 0.5 (MOVING-TICK); at 1 the record lingers five ticks and then removes itself and places the moved state
*> in a cell that is still a moving piston. A lid (31 part 1 section 13.2): MOVING-TICK; on a tick of the opening status the
*> player is pushed (MOTION-SHULKER); a lid that is closed ends its record. The player is pushed only while it is in play,
*> positioned and no passenger.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CLCONST.
 COPY CTMWORLD.
 COPY CTMOVING.
 01 WS-I                   BINARY-LONG.
 01 WS-ENDED               BINARY-LONG.
 01 WS-NOTICE              BINARY-LONG.
 01 WS-OPENING             BINARY-LONG.
 01 WS-PUSH                BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 01 WS-SKY                 BINARY-LONG.
 01 WS-BLK                 BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 PROCEDURE DIVISION USING CLIENT-STATE.
     MOVE 0 TO WS-PUSH
     IF PL-POSITIONED = 1 AND PL-LOADED = 1 AND PL-VEHICLE < 0
         MOVE 1 TO WS-PUSH
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > MB-MAX
         IF MB-USED(WS-I) = 1
             MOVE MB-REC(WS-I) TO MV-RECORD
             IF MV-KIND = MV-KIND-PISTON
                 IF MV-PROGRESS < 1
                     IF WS-PUSH = 1
                         CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
                         CALL "MOTION-PISTON" USING PL-MOTION MW-WORLD MV-RECORD
                     END-IF
                     CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
                     MOVE MV-RECORD TO MB-REC(WS-I)
                 ELSE
                     MOVE MV-PROGRESS TO MB-PROGRESS-OLD(WS-I)
                     IF MB-DEATH(WS-I) < 5
                         ADD 1 TO MB-DEATH(WS-I)
                     ELSE
                         MOVE 0 TO MB-USED(WS-I)
                         CALL "WORLD-CELL" USING CLIENT-STATE MV-X MV-Y MV-Z WS-STATE WS-SKY WS-BLK
                         IF WS-STATE > 0 AND WS-STATE < ST-COUNT
                             IF ST-BLOCK-NAME(ST-BLOCK(WS-STATE + 1) + 1) = "moving_piston"
                                 CALL "WORLD-BLOCK-SET" USING CLIENT-STATE MV-X MV-Y MV-Z MV-STATE
                             END-IF
                         END-IF
                     END-IF
                 END-IF
             ELSE
                 MOVE 0 TO WS-OPENING
                 IF MV-STATUS = 1
                     MOVE 1 TO WS-OPENING
                 END-IF
                 CALL "MOVING-TICK" USING MV-RECORD WS-ENDED WS-NOTICE
                 MOVE MV-RECORD TO MB-REC(WS-I)
                 IF WS-OPENING = 1 AND WS-PUSH = 1
                     CALL "PHYS-WORLD-FILL" USING CLIENT-STATE MW-WORLD
                     CALL "MOTION-SHULKER" USING PL-MOTION MW-WORLD MV-RECORD
                 END-IF
                 IF MV-STATUS = 0
                     MOVE 0 TO MB-USED(WS-I)
                 END-IF
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM MB-TICK.
