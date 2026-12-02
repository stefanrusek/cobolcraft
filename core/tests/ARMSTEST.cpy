*> Helper of the arm pose tests (acc_cc0117_bow_flags, acc_cc0118_zombie_arms): COPY it after the test program.
*>
*>   ARMS-EVENTS USING connection id, entity id, tick label (BINARY-LONG; below 0: no label), arrow entity type, log (PIC X(400), appended): drains the
*>   connection and appends, for the entity, one word per fact in packet order: "A<0|1>" the aggressive bit (4) of the mob flags (Set Entity Data
*>   index 15, BYTE), "L<value>" the living entity flags (index 8, BYTE: 1 using an item with the main hand), "E<slot>=<item>" a pair of Set Equipment,
*>   "S<hand><type>/<duration>" Swing Animation, and "arrow" for Add Entity of the arrow type (any entity id). With a label the word starts with it.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ARMS-EVENTS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==PK-==.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-THRESHOLD           BINARY-LONG VALUE -1.
 01 WS-PACKET-ID           BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-MORE                BINARY-LONG.
 01 WS-UUID                PIC X(16).
 01 WS-WORD                PIC X(40).
 01 WS-E1                  PIC -(8)9.
 01 WS-E2                  PIC -(8)9.
 01 WS-E3                  PIC -(8)9.
 01 WS-PTR                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-CONN                 BINARY-LONG.
 01 L-ENTITY               BINARY-LONG.
 01 L-TICK                 BINARY-LONG.
 01 L-ARROW                BINARY-LONG.
 01 L-LOG                  PIC X(400).
 PROCEDURE DIVISION USING L-CONN L-ENTITY L-TICK L-ARROW L-LOG.
     COMPUTE WS-PTR = FUNCTION LENGTH(FUNCTION TRIM(L-LOG)) + 1
     IF L-LOG = SPACES
         MOVE 1 TO WS-PTR
     END-IF
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-INIT" USING PK-BUFFER WS-CAPACITY
     CALL "TEST-DRAIN" USING L-CONN PB-BUFFER WS-CLOSE
     MOVE 0 TO WS-OUTCOME
     PERFORM UNTIL WS-OUTCOME NOT = 0
         CALL "PB-RESET" USING PK-BUFFER
         CALL "TEST-NEXT-PACKET" USING PB-BUFFER PK-BUFFER WS-THRESHOLD WS-PACKET-ID WS-OUTCOME
         IF WS-OUTCOME = 0
             EVALUATE WS-PACKET-ID
                 WHEN 1
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-A
                     CALL "PB-GET-UUID" USING PK-BUFFER WS-UUID
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-B
                     IF WS-B = L-ARROW
                         MOVE "arrow" TO WS-WORD
                         PERFORM ADD-WORD
                     END-IF
                 WHEN 101
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-A
                     MOVE 1 TO WS-MORE
                     PERFORM UNTIL WS-MORE = 0
                         CALL "PB-GET-UBYTE" USING PK-BUFFER WS-B
                         MOVE -1 TO WS-C
                         IF WS-B NOT = 255
                             CALL "PB-GET-VARINT" USING PK-BUFFER WS-C
                         END-IF
                         IF WS-C = 0
                             CALL "PB-GET-UBYTE" USING PK-BUFFER WS-D
                             IF WS-A = L-ENTITY AND WS-B = 15
                                 COMPUTE WS-D = FUNCTION MOD(FUNCTION INTEGER(WS-D / 4), 2)
                                 MOVE WS-D TO WS-E1
                                 MOVE SPACES TO WS-WORD
                                 STRING "A" FUNCTION TRIM(WS-E1) DELIMITED BY SIZE INTO WS-WORD
                                 PERFORM ADD-WORD
                             END-IF
                             IF WS-A = L-ENTITY AND WS-B = 8
                                 MOVE WS-D TO WS-E1
                                 MOVE SPACES TO WS-WORD
                                 STRING "L" FUNCTION TRIM(WS-E1) DELIMITED BY SIZE INTO WS-WORD
                                 PERFORM ADD-WORD
                             END-IF
                         ELSE
                             MOVE 0 TO WS-MORE
                         END-IF
                     END-PERFORM
                 WHEN 104
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-A
                     MOVE 1 TO WS-MORE
                     PERFORM UNTIL WS-MORE = 0
                         CALL "PB-GET-UBYTE" USING PK-BUFFER WS-B
                         MOVE 0 TO WS-MORE
                         IF WS-B >= 128
                             MOVE 1 TO WS-MORE
                             SUBTRACT 128 FROM WS-B
                         END-IF
                         INITIALIZE PK-ITEMSTACK-X
                         CALL "PB-GET-ITEM-STACK" USING PK-BUFFER PK-ITEMSTACK-X
                         IF WS-A = L-ENTITY
                             MOVE WS-B TO WS-E1
                             MOVE PK-ISX-ITEM TO WS-E2
                             MOVE SPACES TO WS-WORD
                             STRING "E" FUNCTION TRIM(WS-E1) "=" FUNCTION TRIM(WS-E2) DELIMITED BY SIZE INTO WS-WORD
                             PERFORM ADD-WORD
                         END-IF
                     END-PERFORM
                 WHEN 123
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-A
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-B
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-C
                     CALL "PB-GET-VARINT" USING PK-BUFFER WS-D
                     IF WS-A = L-ENTITY
                         MOVE WS-B TO WS-E1
                         MOVE WS-C TO WS-E2
                         MOVE WS-D TO WS-E3
                         MOVE SPACES TO WS-WORD
                         STRING "S" FUNCTION TRIM(WS-E1) FUNCTION TRIM(WS-E2) "/" FUNCTION TRIM(WS-E3) DELIMITED BY SIZE INTO WS-WORD
                         PERFORM ADD-WORD
                     END-IF
             END-EVALUATE
         END-IF
     END-PERFORM
     CALL "PB-FREE" USING PB-BUFFER
     CALL "PB-FREE" USING PK-BUFFER
     GOBACK.
 ADD-WORD.
     IF WS-PTR > 1
         STRING " " DELIMITED BY SIZE INTO L-LOG POINTER WS-PTR
     END-IF
     IF L-TICK >= 0
         MOVE L-TICK TO WS-E3
         STRING FUNCTION TRIM(WS-E3) DELIMITED BY SIZE INTO L-LOG POINTER WS-PTR
     END-IF
     STRING FUNCTION TRIM(WS-WORD) DELIMITED BY SIZE INTO L-LOG POINTER WS-PTR.
 END PROGRAM ARMS-EVENTS.
