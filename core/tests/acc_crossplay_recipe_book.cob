*> Real-data cross-play acceptance test (CC-0217; operator report 2026-12-05: a vanilla 26.3 client that joined a hosted world
*> was disconnected with "Failed to decode packet 'clientbound/minecraft:recipe_book_add'", the packet ending before an
*> entry it announced): with the generated data pack (CC_GENERATED_DIR; skipped, as a pass, when it holds no vanilla-data) a
*> player who knows every recipe gets a Recipe Book Add (05b 0x4B) whose Entries count equals the entries the packet holds,
*> and whose bytes are exactly that many RecipeBookAddEntry values followed by the Replace Boolean (05b 0x4B and the
*> RecipeDisplayEntry, RecipeDisplay and SlotDisplay composite types), read with the strict decoder PB-GET-RECIPE-ENTRY.
*> Each recipe display the book lists is also encoded on its own: none may be refused by PB-PUT-RECIPE-ENTRY.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CROSSPLAY-RECIPE-BOOK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CTRECIPE.
 COPY RECBOOK.
 COPY PROTO.
 COPY PROTO REPLACING LEADING ==PB-== BY ==PK-==.
 01 WS-DIR                 PIC X(1024).
 01 WS-ENV                 PIC X(1024).
 01 WS-FILE                PIC X(1100).
 01 WS-FILE-INFO           PIC X(16).
 01 WS-NAME                PIC X(16) VALUE "Alice".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-PROW                BINARY-LONG.
 01 WS-TEXT                PIC X(4096).
 01 WS-K                   BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG VALUE 0.
 01 WS-BUILT               BINARY-LONG.
 01 WS-REFUSED             BINARY-LONG.
 01 WS-FIRST-REFUSED       PIC X(112).
 01 WS-REPLACE             BINARY-LONG VALUE 1.
 01 WS-TOTAL               BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-PACKET-ID           BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-READ                BINARY-LONG.
 01 WS-BOOL                BINARY-LONG.
 01 WS-END-OK              BINARY-LONG.
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     MOVE SPACES TO WS-ENV
     ACCEPT WS-ENV FROM ENVIRONMENT "CC_GENERATED_DIR"
     IF WS-ENV = SPACES
         MOVE "/tmp/cc-test/generated" TO WS-DIR
     ELSE
         MOVE WS-ENV TO WS-DIR
     END-IF
     MOVE SPACES TO WS-FILE
     STRING FUNCTION TRIM(WS-DIR TRAILING) "/vanilla-data/pack.mcmeta" X"00" DELIMITED BY SIZE INTO WS-FILE
     CALL "CBL_CHECK_FILE_EXIST" USING WS-FILE WS-FILE-INFO
     IF RETURN-CODE NOT = 0
         MOVE "acceptance crossplay recipe book no generated packs here, skipped" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 1 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE "standard" TO CS-WORLD-TYPE
     MOVE WS-DIR TO CS-GENERATED-DIR
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-JOIN-UNDRAINED" USING WS-NAME WS-NAME-LENGTH WS-ALICE
     CALL "TEST-DRAIN-CRAFT" USING WS-ALICE WS-TEXT
     MOVE CN-PLAYER(WS-ALICE) TO WS-PROW
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > RC-COUNT
         MOVE 1 TO RB-KNOWN(WS-PROW, WS-K)
     END-PERFORM

*>   Every display on its own.
     MOVE 0 TO WS-REFUSED
     MOVE SPACES TO WS-FIRST-REFUSED
     CALL "PB-INIT" USING PK-BUFFER WS-CAPACITY
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > RC-COUNT
         CALL "RECIPE-DISPLAY-COUNT" USING WS-K WS-N
         PERFORM VARYING WS-D FROM 0 BY 1 UNTIL WS-D >= WS-N
             CALL "RECIPE-ENTRY-BUILD" USING WS-K WS-D WS-FLAGS PB-RECIPE-ENTRY PB-SLOT-DISPLAY-TABLE WS-BUILT
             IF WS-BUILT = 1
                 CALL "PB-RESET" USING PK-BUFFER
                 CALL "PB-PUT-RECIPE-ENTRY" USING PK-BUFFER PB-RECIPE-ENTRY PB-SLOT-DISPLAY-TABLE
                 IF PK-ERROR = 1
                     ADD 1 TO WS-REFUSED
                     IF WS-FIRST-REFUSED = SPACES
                         MOVE RR-KEY(WS-K) TO WS-FIRST-REFUSED
                     END-IF
                 END-IF
             END-IF
         END-PERFORM
     END-PERFORM
     CALL "PB-FREE" USING PK-BUFFER
     MOVE SPACES TO TL-CASE
     STRING "acceptance crossplay recipe book given every recipe known when each display is encoded on its own then"
         " none is refused (first refused: " FUNCTION TRIM(WS-FIRST-REFUSED) ")" DELIMITED BY SIZE INTO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-REFUSED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT

*>   The whole packet, read back strictly.
     CALL "PB-INIT" USING PK-BUFFER WS-CAPACITY
     CALL "RECBOOK-BUILD" USING WS-PROW WS-REPLACE PK-BUFFER WS-TOTAL
     MOVE 0 TO PK-POS PK-ERROR
     CALL "PB-GET-VARINT" USING PK-BUFFER WS-PACKET-ID
     CALL "PB-GET-VARINT" USING PK-BUFFER WS-COUNT
     MOVE 0 TO WS-READ
     PERFORM UNTIL WS-READ >= WS-COUNT OR PK-ERROR = 1
         CALL "PB-GET-RECIPE-ENTRY" USING PK-BUFFER PB-RECIPE-ENTRY PB-SLOT-DISPLAY-TABLE
         IF PK-ERROR = 0
             ADD 1 TO WS-READ
         END-IF
     END-PERFORM
     CALL "PB-GET-BOOL" USING PK-BUFFER WS-BOOL
     MOVE 0 TO WS-END-OK
     IF PK-ERROR = 0 AND PK-POS = PK-LENGTH AND WS-BOOL = 1
         MOVE 1 TO WS-END-OK
     END-IF
     MOVE "acceptance crossplay recipe book given every recipe known when Recipe Book Add is built then it is packet 0x4B"
         TO TL-CASE
     MOVE 75 TO TL-EXPECTED-N
     MOVE WS-PACKET-ID TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO TL-CASE
     STRING "acceptance crossplay recipe book given every recipe known when Recipe Book Add is read strictly then every announced e"
         "ntry is there" DELIMITED BY SIZE INTO TL-CASE
     MOVE WS-COUNT TO TL-EXPECTED-N
     MOVE WS-READ TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO TL-CASE
     STRING "acceptance crossplay recipe book given every recipe known when Recipe Book Add is read strictly then Replace true ends"
         " the packet exactly" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-END-OK TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO TL-CASE
     STRING "acceptance crossplay recipe book given every recipe known when Recipe Book Add is built then it lists more than 1000 d"
         "isplays" DELIMITED BY SIZE INTO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-COUNT > 1000
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "PB-FREE" USING PK-BUFFER
     STOP RUN.
 END PROGRAM ACC-CROSSPLAY-RECIPE-BOOK.
 COPY CORETEST.
