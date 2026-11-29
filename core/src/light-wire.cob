*> The light the server sends after a block change and the batching of block changes (CC-0068). The levels are those of the light engine of
*> docs/protocol/32-light-engine.md (core/src/light-32*.cob), which keeps them in the light arrays of the chunk cache rows (CELLS.cpy).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-UPDATE-BUILD.
*> USING row (BINARY-LONG) of a lit cached chunk, changed sections (PIC X(16): position s + 1 is "1"
*> when block section s changed), PB-BUFFER: Light Update 0x31 (05a: VarInt chunk x, VarInt chunk z,
*> LightData; 09 §3.4 rule 3). Only the changed sections carry light, each with both kinds: an
*> all-zero layer sets its bit in the empty mask, any other layer is an array (rule 2); every other
*> light section index has no bit in any mask. A dimension without sky light (DIM-LIGHT-BLOCK-ONLY,
*> standin §15.3) sets no sky light bit at all.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CELLS.
 01 WS-PACKET-ID           BINARY-LONG VALUE 49.
 01 WS-LIGHTS              BINARY-LONG.
 01 WS-SECTIONS            BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-BASE                BINARY-LONG.
 01 WS-CELL                BINARY-LONG.
 01 WS-BYTE                BINARY-LONG.
 01 WS-SKY-STATES.
    05 WS-SKY-STATE        BINARY-LONG OCCURS 26 TIMES.
 01 WS-BLOCK-STATES.
    05 WS-BLOCK-STATE      BINARY-LONG OCCURS 26 TIMES.
 01 WS-SKY-ARRAYS.
    05 WS-SKY-ARRAY-X      PIC X(2048) OCCURS 26 TIMES.
 01 WS-BLOCK-ARRAYS.
    05 WS-BLOCK-ARRAY-X    PIC X(2048) OCCURS 26 TIMES.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-ROW                  BINARY-LONG.
 01 L-CHANGED              PIC X(24).
 PROCEDURE DIVISION USING L-ROW L-CHANGED PB-BUFFER.
     SET ADDRESS OF CE-CHUNK TO CK-ADDR(L-ROW)
     COMPUTE WS-SECTIONS = DM-HEIGHT(CK-DIM(L-ROW)) / 16
     COMPUTE WS-LIGHTS = WS-SECTIONS + 2
     INITIALIZE WS-SKY-STATES WS-BLOCK-STATES
     PERFORM VARYING WS-S FROM 0 BY 1 UNTIL WS-S >= WS-SECTIONS
         IF L-CHANGED(WS-S + 1:1) = "1"
             COMPUTE WS-BASE = WS-S * 4096
             MOVE 1 TO WS-BLOCK-STATE(WS-S + 2)
             IF DM-LIGHT-POLICY(CK-DIM(L-ROW)) NOT = DIM-LIGHT-BLOCK-ONLY
                 MOVE 1 TO WS-SKY-STATE(WS-S + 2)
             END-IF
             COMPUTE WS-BYTE = (WS-S + 1) * 2048 + 1
             IF CE-SKYS(WS-BYTE:2048) NOT = LOW-VALUES
                 MOVE 2 TO WS-SKY-STATE(WS-S + 2)
                 MOVE CE-SKYS(WS-BYTE:2048) TO WS-SKY-ARRAY-X(WS-S + 2)
             END-IF
             IF CE-BLOCK-LIGHTS(WS-BYTE:2048) NOT = LOW-VALUES
                 MOVE 2 TO WS-BLOCK-STATE(WS-S + 2)
                 MOVE CE-BLOCK-LIGHTS(WS-BYTE:2048) TO WS-BLOCK-ARRAY-X(WS-S + 2)
             END-IF
         END-IF
     END-PERFORM
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER CK-X(L-ROW)
     CALL "PB-PUT-VARINT" USING PB-BUFFER CK-Z(L-ROW)
     CALL "LIGHT-ENCODE" USING PB-BUFFER WS-LIGHTS WS-SKY-STATES WS-SKY-ARRAYS WS-BLOCK-STATES
         WS-BLOCK-ARRAYS
     GOBACK.
 END PROGRAM LIGHT-UPDATE-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-SET-BLOCK.
*> USING dimension row, x, y, z, state (BINARY-LONG): sets the block (WORLD-SET-BLOCK, which
*> tells the light engine) and sends the light that changed (09 §3.4 rule 3):
*> the light of every lit chunk of the 3 x 3 neighbourhood is kept before the change; afterwards each
*> of them whose sky or block light differs in some section gets one Light Update with those
*> sections, to the players who see that chunk (VIEWERS-SEND).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY DIMENSIONS.
 COPY CELLS.
 COPY PROTO.
 01 WS-READY               PIC 9 VALUE 0.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-BASE                BINARY-LONG.
 01 WS-OFF                 BINARY-LONG.
 01 WS-SECTIONS            BINARY-LONG.
 01 WS-ANY                 PIC 9.
 01 WS-CHANGED             PIC X(24).
 01 WS-ROWS.
    05 WS-ROW              BINARY-LONG OCCURS 9 TIMES.
 01 WS-SNAPS.
    05 WS-SNAP             PIC X(106496) OCCURS 9 TIMES.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-STATE                BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-STATE.
     COMPUTE WS-CX = (L-X - FUNCTION MOD(L-X, 16)) / 16
     COMPUTE WS-CZ = (L-Z - FUNCTION MOD(L-Z, 16)) / 16
     MOVE 0 TO WS-K
     PERFORM VARYING WS-DZ FROM -1 BY 1 UNTIL WS-DZ > 1
         PERFORM VARYING WS-DX FROM -1 BY 1 UNTIL WS-DX > 1
             ADD 1 TO WS-K
             COMPUTE WS-X = WS-CX + WS-DX
             COMPUTE WS-Z = WS-CZ + WS-DZ
             CALL "WORLD-FIND" USING L-DIM WS-X WS-Z WS-ROW(WS-K)
             IF WS-ROW(WS-K) > 0
                 IF CK-LIT(WS-ROW(WS-K)) = 1
                     SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW(WS-K))
                     MOVE CE-CHUNK(196609:106496) TO WS-SNAP(WS-K)
                 ELSE
                     MOVE 0 TO WS-ROW(WS-K)
                 END-IF
             END-IF
         END-PERFORM
     END-PERFORM
     CALL "WORLD-SET-BLOCK" USING L-DIM L-X L-Y L-Z L-STATE
     COMPUTE WS-SECTIONS = DM-HEIGHT(L-DIM) / 16
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 9
*>       a chunk the change left unlit (the engine started again for a changed block table and has not lit it yet) holds no light to send
         IF WS-ROW(WS-K) > 0
             IF CK-LIT(WS-ROW(WS-K)) = 0
                 MOVE 0 TO WS-ROW(WS-K)
             END-IF
         END-IF
         IF WS-ROW(WS-K) > 0
             SET ADDRESS OF CE-CHUNK TO CK-ADDR(WS-ROW(WS-K))
             MOVE ALL "0" TO WS-CHANGED
             MOVE 0 TO WS-ANY
             PERFORM VARYING WS-S FROM 0 BY 1 UNTIL WS-S >= WS-SECTIONS
                 COMPUTE WS-BASE = (WS-S + 1) * 2048
                 COMPUTE WS-OFF = 53248 + WS-BASE + 1
                 IF CE-SKYS(WS-BASE + 1:2048) NOT = WS-SNAP(WS-K)(WS-BASE + 1:2048)
                         OR CE-BLOCK-LIGHTS(WS-BASE + 1:2048)
                         NOT = WS-SNAP(WS-K)(WS-OFF:2048)
                     MOVE "1" TO WS-CHANGED(WS-S + 1:1)
                     MOVE 1 TO WS-ANY
                 END-IF
             END-PERFORM
             IF WS-ANY = 1
                 IF WS-READY = 0
                     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
                     MOVE 1 TO WS-READY
                 END-IF
                 CALL "PB-RESET" USING PB-BUFFER
                 CALL "LIGHT-UPDATE-BUILD" USING WS-ROW(WS-K) WS-CHANGED PB-BUFFER
                 CALL "VIEWERS-SEND" USING L-DIM CK-X(WS-ROW(WS-K)) CK-Z(WS-ROW(WS-K)) WS-NONE
                     PB-BUFFER
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM LIGHT-SET-BLOCK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-BATCH-BEGIN.
*> No arguments: from now on WORLD-SET-BLOCK queues its block changes with the light engine without running it (LIGHT-BATCH-END runs it); nests.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY LIGHTBATCH.
 PROCEDURE DIVISION.
     ADD 1 TO LB-DEPTH
     GOBACK.
 END PROGRAM LIGHT-BATCH-BEGIN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-BATCH-NOTE.
*> USING row, world x, cell y, world z and the state the cell held before (BINARY-LONG) of a block change in a batch: the change is queued with the light engine
*> (L32-BLOCK-NOTED: the checks of 32 section 8.1 wait in the engine's check set). A chunk the engine holds no column for is left alone; otherwise the chunk row is
*> remembered (once) for LIGHT-BATCH-FLUSH. When 64 rows or 1024 changes are already kept, the queued work is run first (LIGHT-BATCH-FLUSH).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY LIGHTBATCH.
 01 WS-I                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-NOTED               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-OLD                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-OLD.
     MOVE 0 TO WS-FOUND
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > LB-COUNT
         IF LB-ROW(WS-I) = L-ROW
             MOVE 1 TO WS-FOUND
         END-IF
     END-PERFORM
     IF (WS-FOUND = 0 AND LB-COUNT >= 64) OR LB-CHANGES >= 1024
         CALL "LIGHT-BATCH-FLUSH"
         MOVE 0 TO WS-FOUND
     END-IF
     CALL "L32-BLOCK-NOTED" USING L-ROW L-X L-Y L-Z L-OLD WS-NOTED
     IF WS-NOTED = 1
         IF WS-FOUND = 0
             ADD 1 TO LB-COUNT
             MOVE L-ROW TO LB-ROW(LB-COUNT)
         END-IF
         ADD 1 TO LB-CHANGES
     END-IF
     GOBACK.
 END PROGRAM LIGHT-BATCH-NOTE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-CELL-CHANGED.
*> USING row, world x, cell y (world y minus the dimension's lowest Y), world z and the state the cell held before (BINARY-LONG), after the cell of a cached chunk
*> was written: the light engine is told the change (32 section 8.1). Inside a LIGHT-BATCH-BEGIN / -END pair the change is queued and the engine runs once at the
*> end (LIGHT-BATCH-NOTE); otherwise it runs now (L32-BLOCK-CHANGED).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY LIGHTBATCH.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-OLD                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-X L-Y L-Z L-OLD.
     IF LB-DEPTH > 0
         CALL "LIGHT-BATCH-NOTE" USING L-ROW L-X L-Y L-Z L-OLD
     ELSE
         CALL "L32-BLOCK-CHANGED" USING L-ROW L-X L-Y L-Z L-OLD
     END-IF
     GOBACK.
 END PROGRAM LIGHT-CELL-CHANGED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-BATCH-FLUSH.
*> No arguments: the light engine runs the block changes queued by LIGHT-BATCH-NOTE once (L32-RUN-BOTH), the remembered rows get the levels of their sections
*> without a layer (L32-ROW-STORE), and the notes are dropped.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY LIGHTBATCH.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE LB-COUNT TO WS-N
     MOVE 0 TO LB-CHANGES LB-COUNT
     IF WS-N > 0
         CALL "L32-RUN-BOTH" USING WS-A
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         CALL "L32-ROW-STORE" USING LB-ROW(WS-I)
     END-PERFORM
     GOBACK.
 END PROGRAM LIGHT-BATCH-FLUSH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. LIGHT-BATCH-END.
*> No arguments: closes a batch; when the outermost one closes, the light engine runs once for every change noted (LIGHT-BATCH-FLUSH).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY LIGHTBATCH.
 PROCEDURE DIVISION.
     SUBTRACT 1 FROM LB-DEPTH
     IF LB-DEPTH = 0
         CALL "LIGHT-BATCH-FLUSH"
     END-IF
     GOBACK.
 END PROGRAM LIGHT-BATCH-END.
