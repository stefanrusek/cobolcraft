*> The recipe book of the players (docs/protocol/27-recipes-and-unlocks.md sections 4 and 5.9; docs/protocol/13 section 3.8;
*> docs/protocol/05b 0x4B and 0x4D): what a player knows (RECBOOK.cpy, the operations of recipes-27.cob), when a recipe becomes
*> known, the packets that tell the client, and Place Recipe.
*>
*> A recipe of RC-STORE with no unlock criteria is known from the join (the cobolcraft built-ins, core 5.7 "Unlock"). Any other
*> recipe becomes known when one criterion of its recipe advancement holds (27 5.9: the criteria are one OR group): a "tick"
*> criterion at the join, an "inventory_changed" criterion when every item predicate of it is held by some inventory slot. The
*> check runs at the join and whenever the inventory differs from the one the last check ran over (CRAFT-REFRESH-ALL, after
*> every packet and tick). The known set, the highlight set and the
*> settings of a returning player come from KX-BOOK-FETCH (core/src/player-state.cob) after the built-in recipes.
*>
*> Entry points:
*>   RECBOOK-JOIN USING player row            an empty book, the recipes known from the start and the unlocks of the first
*>                                            tick, then Recipe Book Settings and Recipe Book Add (replace) to the player
*>   RECBOOK-SEND USING player row, replace   Recipe Book Add: replace 1 holds every known recipe (notification 0,
*>                                            highlight as unseen), replace 0 the recipes unlocked since the last send
*>                                            (notification as the recipe says, highlight), nothing when there are none
*>   RECIPE-UNLOCK-CHECK USING player row     unlocks by the criteria above (RECBOOK-ADD)
*>   RECIPE-ENTRY-BUILD USING recipe row, display index, flags, PB-RECIPE-ENTRY, PB-SLOT-DISPLAY-TABLE, built out
*>   CRAFT-REFRESH-ALL                        the check and the send for each player whose inventory changed
*>   RECIPE-PLACE USING connection id, PLAY-SERVERBOUND   Place Recipe

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECIPE-ING-NODE.
*> USING ingredient (PIC X(800)), PB-SLOT-DISPLAY-TABLE, node out: appends the SlotDisplay of an ingredient (an item, a
*> "#" tag, several of them as a composite, nothing as empty) and returns its node number.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-TOKEN               PIC X(112).
 01 WS-KEY                 PIC X(112).
 01 WS-ROW                 PIC X(270).
 01 WS-ID                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-POINTER             BINARY-LONG.
 01 WS-END                 BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-NODE                BINARY-LONG.
 01 WS-LIST.
    05 WS-L                BINARY-LONG OCCURS 8 TIMES.
 01 WS-I                   BINARY-LONG.
 01 WS-LIMIT               BINARY-LONG.
 01 WS-TRIMMED             PIC X(800).
 LINKAGE SECTION.
 01 L-INGREDIENT           PIC X(800).
 COPY PROTO.
 01 L-NODE                 BINARY-LONG.
 PROCEDURE DIVISION USING L-INGREDIENT PB-SLOT-DISPLAY-TABLE L-NODE.
     MOVE 0 TO WS-N
*>   Three nodes stay free for the fuel, the result and the station.
     COMPUTE WS-LIMIT = PB-SDT-MAX-NODES - 3
     COMPUTE WS-END = FUNCTION LENGTH(FUNCTION TRIM(L-INGREDIENT TRAILING))
     MOVE 1 TO WS-POINTER
     IF L-INGREDIENT = SPACES
         MOVE 0 TO WS-END
     END-IF
*>   Several keys make a composite, whose node comes before its children (05b SlotDisplay is written parent first, and
*>   PB-PUT-SLOT-DISPLAY-NODE refuses a child numbered before its parent).
     MOVE 0 TO WS-NODE WS-I
     MOVE FUNCTION TRIM(L-INGREDIENT) TO WS-TRIMMED
     INSPECT WS-TRIMMED(1:FUNCTION MAX(1, FUNCTION LENGTH(FUNCTION TRIM(L-INGREDIENT)))) TALLYING WS-I FOR ALL SPACE
     IF WS-I > 0 AND PB-SDT-COUNT < WS-LIMIT
         ADD 1 TO PB-SDT-COUNT
         MOVE PB-SDT-COUNT TO WS-NODE
         INITIALIZE PB-SDT-NODE(WS-NODE)
     END-IF
     PERFORM UNTIL WS-POINTER > WS-END OR WS-N >= 8
         MOVE SPACES TO WS-TOKEN
         UNSTRING L-INGREDIENT DELIMITED BY ALL SPACE INTO WS-TOKEN WITH POINTER WS-POINTER
         IF PB-SDT-COUNT < WS-LIMIT AND WS-TOKEN NOT = SPACES
             ADD 1 TO PB-SDT-COUNT
             ADD 1 TO WS-N
             MOVE PB-SDT-COUNT TO WS-L(WS-N)
             INITIALIZE PB-SDT-NODE(PB-SDT-COUNT)
             IF WS-TOKEN(1:1) = "#"
                 MOVE PB-SDX-TAG TO PB-SDN-TYPE(PB-SDT-COUNT)
                 MOVE WS-TOKEN(2:63) TO PB-SDN-TAG(PB-SDT-COUNT)
                 COMPUTE PB-SDN-TAG-LENGTH(PB-SDT-COUNT)
                     = FUNCTION LENGTH(FUNCTION TRIM(PB-SDN-TAG(PB-SDT-COUNT) TRAILING))
             ELSE
                 MOVE WS-TOKEN TO WS-KEY
                 CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-ID WS-ROW WS-STATUS
                 MOVE PB-SDX-ITEM TO PB-SDN-TYPE(PB-SDT-COUNT)
                 MOVE WS-ID TO PB-SDN-ITEM(PB-SDT-COUNT)
             END-IF
         END-IF
     END-PERFORM
     EVALUATE TRUE
         WHEN WS-N = 1
             MOVE WS-L(1) TO L-NODE
         WHEN WS-N = 0
             IF PB-SDT-COUNT < WS-LIMIT
                 ADD 1 TO PB-SDT-COUNT
                 INITIALIZE PB-SDT-NODE(PB-SDT-COUNT)
                 MOVE PB-SDX-EMPTY TO PB-SDN-TYPE(PB-SDT-COUNT)
                 MOVE PB-SDT-COUNT TO L-NODE
             ELSE
                 MOVE 1 TO L-NODE
             END-IF
         WHEN OTHER
             MOVE PB-SDX-COMPOSITE TO PB-SDN-TYPE(WS-NODE)
             MOVE WS-N TO PB-SDN-LIST-COUNT(WS-NODE)
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
                 MOVE WS-L(WS-I) TO PB-SDN-LIST(WS-NODE, WS-I)
             END-PERFORM
             MOVE WS-NODE TO L-NODE
     END-EVALUATE
     GOBACK.
 END PROGRAM RECIPE-ING-NODE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECIPE-ENTRY-BUILD.
*> USING recipe row, display index (0 to count - 1), flags (PB-RE-FLAG-*), PB-RECIPE-ENTRY out, PB-SLOT-DISPLAY-TABLE out,
*> built out (1, or 0 for a recipe family the book has no display for): the RecipeDisplayEntry of one display of a recipe
*> (27 4.2): shaped and shapeless crafting, transmute (a shapeless display per material count), the cooking family
*> (furnace display) and stonecutting. The requirements are present when every ingredient is one plain item.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTRECIPE.
 COPY CONTENT.
 01 WS-KEY                 PIC X(112).
 01 WS-ROW                 PIC X(270).
 01 WS-STATUS              BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-PLAIN               BINARY-LONG.
 01 WS-ALL-PLAIN           BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-MATERIALS           BINARY-LONG.
 01 WS-NODE                BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-SERIALIZER          BINARY-LONG.
 01 WS-CATEGORY-NAME       PIC X(24).
 01 WS-CATEGORY            BINARY-LONG.
 01 WS-GROUP               BINARY-LONG.
 01 WS-ING                 PIC X(800).
 LINKAGE SECTION.
 01 L-RECIPE               BINARY-LONG.
 01 L-INDEX                BINARY-LONG.
 01 L-FLAGS                BINARY-LONG.
 COPY PROTO.
 01 L-BUILT                BINARY-LONG.
 PROCEDURE DIVISION USING L-RECIPE L-INDEX L-FLAGS PB-RECIPE-ENTRY PB-SLOT-DISPLAY-TABLE L-BUILT.
     MOVE 0 TO L-BUILT
     MOVE RR-SERIALIZER(L-RECIPE) TO WS-SERIALIZER
     IF NOT (WS-SERIALIZER = 0 OR WS-SERIALIZER = 1 OR WS-SERIALIZER = 4
             OR (WS-SERIALIZER >= 14 AND WS-SERIALIZER <= 18))
         GOBACK
     END-IF
     INITIALIZE PB-RECIPE-ENTRY PB-SLOT-DISPLAY-TABLE
     CALL "RECIPE-DISPLAY-FIRST" USING L-RECIPE PB-RE-DISPLAY-ID
     ADD L-INDEX TO PB-RE-DISPLAY-ID
     MOVE 0 TO PB-RE-INGREDIENT-COUNT PB-RE-REQ-COUNT PB-RE-REQ-PRESENT
     MOVE 1 TO WS-ALL-PLAIN
     EVALUATE TRUE
         WHEN WS-SERIALIZER = 0
             MOVE PB-RT-SHAPED TO PB-RE-TYPE
             MOVE RR-WIDTH(L-RECIPE) TO PB-RE-WIDTH
             MOVE RR-HEIGHT(L-RECIPE) TO PB-RE-HEIGHT
             COMPUTE WS-N = RR-WIDTH(L-RECIPE) * RR-HEIGHT(L-RECIPE)
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N OR WS-I > 9
                 ADD 1 TO PB-RE-INGREDIENT-COUNT
                 MOVE RR-ING(L-RECIPE, WS-I) TO WS-ING
                 CALL "RECIPE-ING-NODE" USING WS-ING PB-SLOT-DISPLAY-TABLE WS-NODE
                 MOVE WS-NODE TO PB-RE-INGREDIENT(WS-I)
                 CALL "RECIPE-ADD-REQ" USING WS-ING PB-RECIPE-ENTRY WS-ALL-PLAIN
             END-PERFORM
         WHEN WS-SERIALIZER = 1
             MOVE PB-RT-SHAPELESS TO PB-RE-TYPE
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RR-ING-COUNT(L-RECIPE) OR WS-I > 9
                 ADD 1 TO PB-RE-INGREDIENT-COUNT
                 MOVE RR-ING(L-RECIPE, WS-I) TO WS-ING
                 CALL "RECIPE-ING-NODE" USING WS-ING PB-SLOT-DISPLAY-TABLE WS-NODE
                 MOVE WS-NODE TO PB-RE-INGREDIENT(WS-I)
                 CALL "RECIPE-ADD-REQ" USING WS-ING PB-RECIPE-ENTRY WS-ALL-PLAIN
             END-PERFORM
         WHEN WS-SERIALIZER = 4
             MOVE PB-RT-SHAPELESS TO PB-RE-TYPE
             COMPUTE WS-MATERIALS = RR-MATERIAL-MIN(L-RECIPE) + L-INDEX
             COMPUTE PB-RE-INGREDIENT-COUNT = FUNCTION MIN(WS-MATERIALS + 1, 9)
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PB-RE-INGREDIENT-COUNT
                 IF WS-I = 1
                     MOVE RR-ING(L-RECIPE, 1) TO WS-ING
                 ELSE
                     MOVE RR-ING(L-RECIPE, 2) TO WS-ING
                 END-IF
                 CALL "RECIPE-ING-NODE" USING WS-ING PB-SLOT-DISPLAY-TABLE WS-NODE
                 MOVE WS-NODE TO PB-RE-INGREDIENT(WS-I)
                 CALL "RECIPE-ADD-REQ" USING WS-ING PB-RECIPE-ENTRY WS-ALL-PLAIN
             END-PERFORM
         WHEN WS-SERIALIZER >= 14 AND WS-SERIALIZER <= 17
             MOVE PB-RT-FURNACE TO PB-RE-TYPE
             MOVE RR-ING(L-RECIPE, 1) TO WS-ING
             CALL "RECIPE-ING-NODE" USING WS-ING PB-SLOT-DISPLAY-TABLE WS-NODE
             MOVE WS-NODE TO PB-RE-INGREDIENT(1)
             ADD 1 TO PB-SDT-COUNT
             MOVE PB-SDX-ANY-FUEL TO PB-SDN-TYPE(PB-SDT-COUNT)
             MOVE PB-SDT-COUNT TO PB-RE-INGREDIENT(2)
             MOVE RR-COOK-TIME(L-RECIPE) TO PB-RE-DURATION
             COMPUTE PB-RE-EXPERIENCE = RR-EXPERIENCE(L-RECIPE)
             MOVE 0 TO WS-ALL-PLAIN
         WHEN OTHER
             MOVE PB-RT-STONECUTTER TO PB-RE-TYPE
             MOVE RR-ING(L-RECIPE, 1) TO WS-ING
             CALL "RECIPE-ING-NODE" USING WS-ING PB-SLOT-DISPLAY-TABLE WS-NODE
             MOVE WS-NODE TO PB-RE-INGREDIENT(1)
             MOVE 0 TO WS-ALL-PLAIN
     END-EVALUATE
*>   The result as an item stack, the station empty.
     MOVE RR-RESULT-ID(L-RECIPE) TO WS-KEY
     IF WS-KEY = SPACES
         MOVE RR-ING(L-RECIPE, 1) TO WS-KEY
     END-IF
     CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-ID WS-ROW WS-STATUS
     ADD 1 TO PB-SDT-COUNT
     MOVE PB-SDX-ITEM-STACK TO PB-SDN-TYPE(PB-SDT-COUNT)
     MOVE WS-ID TO PB-SDN-ITEM(PB-SDT-COUNT)
     MOVE RR-RESULT-COUNT(L-RECIPE) TO PB-SDN-COUNT(PB-SDT-COUNT)
     IF WS-SERIALIZER = 4 AND RR-ADD-COUNT(L-RECIPE) = 1
         ADD WS-MATERIALS TO PB-SDN-COUNT(PB-SDT-COUNT)
     END-IF
     MOVE PB-SDT-COUNT TO PB-RE-RESULT
     ADD 1 TO PB-SDT-COUNT
     MOVE PB-SDX-EMPTY TO PB-SDN-TYPE(PB-SDT-COUNT)
     MOVE PB-SDT-COUNT TO PB-RE-STATION
     CALL "RECIPE-GROUP-NUMBER" USING L-RECIPE PB-RE-GROUP
     MOVE RR-CATEGORY(L-RECIPE) TO WS-CATEGORY-NAME
     CALL "RECIPE-BOOK-CATEGORY" USING WS-SERIALIZER WS-CATEGORY-NAME PB-RE-CATEGORY
     IF WS-ALL-PLAIN = 1 AND PB-RE-REQ-COUNT > 0
         MOVE 1 TO PB-RE-REQ-PRESENT
     END-IF
     MOVE L-FLAGS TO PB-RE-FLAGS
     MOVE 1 TO L-BUILT
     GOBACK.

 END PROGRAM RECIPE-ENTRY-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECIPE-ADD-REQ.
*> USING ingredient (PIC X(800)), PB-RECIPE-ENTRY, all plain (BINARY-LONG, set to 0 when this ingredient cannot be a
*> requirement): adds the ingredient to the requirements as the HolderSet of the book (T3663): one item key is the single item, two
*> to eight item keys are a list, one "#" tag is a tag; a tag mixed with items, more than eight items, an unknown item or a
*> tag longer than 64 bytes is not a requirement. An empty cell adds none.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-TOKEN               PIC X(112).
 01 WS-KEY                 PIC X(112).
 01 WS-ROW                 PIC X(270).
 01 WS-ID                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-POINTER             BINARY-LONG.
 01 WS-END                 BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-TAGS                BINARY-LONG.
 01 WS-BAD                 BINARY-LONG.
 01 WS-LIST.
    05 WS-L                BINARY-LONG OCCURS 9 TIMES.
 01 WS-I                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-INGREDIENT           PIC X(800).
 COPY PROTO.
 01 L-ALL-PLAIN            BINARY-LONG.
 PROCEDURE DIVISION USING L-INGREDIENT PB-RECIPE-ENTRY L-ALL-PLAIN.
     IF L-INGREDIENT = SPACES
         GOBACK
     END-IF
     MOVE 0 TO WS-N WS-TAGS WS-BAD
     MOVE 1 TO WS-POINTER
     COMPUTE WS-END = FUNCTION LENGTH(FUNCTION TRIM(L-INGREDIENT TRAILING))
     PERFORM UNTIL WS-POINTER > WS-END
         MOVE SPACES TO WS-TOKEN
         UNSTRING L-INGREDIENT DELIMITED BY ALL SPACE INTO WS-TOKEN WITH POINTER WS-POINTER
         IF WS-TOKEN NOT = SPACES
             ADD 1 TO WS-N
             IF WS-TOKEN(1:1) = "#"
                 ADD 1 TO WS-TAGS
                 MOVE WS-TOKEN(2:111) TO WS-KEY
             ELSE
                 MOVE WS-TOKEN TO WS-KEY
                 CALL "CONTENT-ITEM-BY-KEY" USING WS-KEY WS-ID WS-ROW WS-STATUS
                 IF WS-STATUS NOT = CT-OK
                     MOVE 1 TO WS-BAD
                 END-IF
                 IF WS-N <= 9
                     MOVE WS-ID TO WS-L(WS-N)
                 END-IF
             END-IF
         END-IF
     END-PERFORM
     IF PB-RE-REQ-COUNT >= 9 OR WS-BAD = 1 OR WS-N > PB-RE-REQ-MAX-LIST
             OR (WS-TAGS > 0 AND WS-N > 1) OR (WS-TAGS = 1 AND FUNCTION LENGTH(FUNCTION TRIM(WS-KEY TRAILING)) > 64)
         MOVE 0 TO L-ALL-PLAIN
         GOBACK
     END-IF
     ADD 1 TO PB-RE-REQ-COUNT
     EVALUATE TRUE
         WHEN WS-TAGS = 1
             MOVE WS-KEY TO PB-RE-REQ-TAG(PB-RE-REQ-COUNT)
             COMPUTE PB-RE-REQ-TAG-LENGTH(PB-RE-REQ-COUNT) = FUNCTION LENGTH(FUNCTION TRIM(WS-KEY TRAILING))
         WHEN WS-N = 1
             MOVE WS-L(1) TO PB-RE-REQ-ITEM(PB-RE-REQ-COUNT)
         WHEN OTHER
             MOVE WS-N TO PB-RE-REQ-N(PB-RE-REQ-COUNT)
             PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
                 MOVE WS-L(WS-I) TO PB-RE-REQ-LIST(PB-RE-REQ-COUNT, WS-I)
             END-PERFORM
     END-EVALUATE
     GOBACK.
 END PROGRAM RECIPE-ADD-REQ.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECBOOK-BUILD.
*> USING player row, replace (BINARY-LONG), PB-BUFFER (initialised, appended to), entries out: the Recipe Book Add (0x4B)
*> of RECBOOK-SEND, always built (an empty list when nothing is selected); the recipes sent are no longer pending. The
*> entries are encoded first into a buffer of their own and counted as they encode, so the Entries count is always the
*> number of entries the packet holds (05b 0x4B), even if PB-PUT-RECIPE-ENTRY refuses one (it then appends nothing).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CTRECIPE.
 COPY RECBOOK.
 COPY PROTO REPLACING LEADING ==PB-== BY ==WK-==.
 COPY PROTO REPLACING LEADING ==PB-== BY ==EN-==.
 01 WS-PACKET-ID           BINARY-LONG VALUE 75.
 01 WS-K                   BINARY-LONG.
 01 WS-D                   BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-FLAGS               BINARY-LONG.
 01 WS-BUILT               BINARY-LONG.
 01 WS-SEND                PIC 9.
 01 WS-REPLACE-FLAG        BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 B-ENTRIES              PIC X(1073741824) BASED.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-REPLACE              BINARY-LONG.
 COPY PROTO.
 01 L-TOTAL                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-REPLACE PB-BUFFER L-TOTAL.
     MOVE 0 TO L-TOTAL
     CALL "PB-INIT" USING EN-BUFFER WS-CAPACITY
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > RC-COUNT
         CALL "RECBOOK-SELECTED" USING L-ROW L-REPLACE WS-K WS-SEND
         IF WS-SEND = 1
             CALL "RECIPE-DISPLAY-COUNT" USING WS-K WS-N
             PERFORM VARYING WS-D FROM 0 BY 1 UNTIL WS-D >= WS-N
                 MOVE 0 TO WS-FLAGS
                 IF L-REPLACE = 1
                     IF RB-HIGHLIGHT(L-ROW, WS-K) = 1
                         MOVE PB-RE-FLAG-HIGHLIGHT TO WS-FLAGS
                     END-IF
                 ELSE
                     MOVE PB-RE-FLAG-HIGHLIGHT TO WS-FLAGS
                     IF RR-NOTIFY(WS-K) = 1
                         ADD PB-RE-FLAG-NOTIFY TO WS-FLAGS
                     END-IF
                 END-IF
                 CALL "RECIPE-ENTRY-BUILD" USING WS-K WS-D WS-FLAGS WK-RECIPE-ENTRY WK-SLOT-DISPLAY-TABLE
                     WS-BUILT
                 IF WS-BUILT = 1
                     MOVE 0 TO EN-ERROR
                     CALL "PB-PUT-RECIPE-ENTRY" USING EN-BUFFER WK-RECIPE-ENTRY WK-SLOT-DISPLAY-TABLE
                     COMPUTE L-TOTAL = L-TOTAL + 1 - EN-ERROR
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-TOTAL
     SET ADDRESS OF B-ENTRIES TO EN-ADDR
     CALL "PB-APPEND-BYTES" USING PB-BUFFER B-ENTRIES EN-LENGTH
     CALL "PB-FREE" USING EN-BUFFER
     MOVE L-REPLACE TO WS-REPLACE-FLAG
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-REPLACE-FLAG
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > RC-COUNT
         MOVE 0 TO RB-PENDING(L-ROW, WS-K)
     END-PERFORM
     GOBACK.
 END PROGRAM RECBOOK-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECBOOK-SELECTED.
*> USING player row, replace, recipe row, selected out (PIC 9): 1 when Recipe Book Add of that kind lists the recipe.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY RECBOOK.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-REPLACE              BINARY-LONG.
 01 L-RECIPE               BINARY-LONG.
 01 L-SELECTED             PIC 9.
 PROCEDURE DIVISION USING L-ROW L-REPLACE L-RECIPE L-SELECTED.
     IF L-REPLACE = 1
         MOVE RB-KNOWN(L-ROW, L-RECIPE) TO L-SELECTED
     ELSE
         MOVE RB-PENDING(L-ROW, L-RECIPE) TO L-SELECTED
     END-IF
     GOBACK.
 END PROGRAM RECBOOK-SELECTED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECBOOK-SEND.
*> USING player row, replace (BINARY-LONG): see the header.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 1048576.
 01 WS-TOTAL               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-REPLACE              BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-REPLACE.
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "RECBOOK-BUILD" USING L-ROW L-REPLACE PB-BUFFER WS-TOTAL
     IF L-REPLACE = 1 OR WS-TOTAL > 0
         CALL "CORE-SEND" USING PL-CONN(L-ROW) PB-BUFFER
     END-IF
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM RECBOOK-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECIPE-UNLOCK-CHECK.
*> USING player row: the unlock criteria of 27 5.9 over the player's inventory.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTRECIPE.
 COPY RECBOOK.
 01 WS-K                   BINARY-LONG.
 01 WS-U                   BINARY-LONG.
 01 WS-LAST                BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-POINTER             BINARY-LONG.
 01 WS-END                 BINARY-LONG.
 01 WS-PREDICATE           PIC X(800).
 01 WS-ALL                 BINARY-LONG.
 01 WS-ANY                 BINARY-LONG.
 01 WS-PASS                BINARY-LONG.
 01 WS-ADDED               BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > RC-COUNT
         IF RR-UNLOCK-N(WS-K) > 0 AND RB-KNOWN(L-ROW, WS-K) = 0 AND RR-SPECIAL(WS-K) = 0
             MOVE 0 TO WS-HIT
             COMPUTE WS-LAST = RR-UNLOCK-FIRST(WS-K) + RR-UNLOCK-N(WS-K) - 1
             PERFORM VARYING WS-U FROM RR-UNLOCK-FIRST(WS-K) BY 1 UNTIL WS-U > WS-LAST OR WS-HIT = 1
                 EVALUATE TRUE
*>                   The loader keeps the trigger as the data file wrote it ("minecraft:inventory_changed"); the built-in layer has no namespace.
                     WHEN RU-TRIGGER(WS-U) = "tick" OR RU-TRIGGER(WS-U) = "minecraft:tick"
                         MOVE 1 TO WS-HIT
                     WHEN RU-TRIGGER(WS-U) = "inventory_changed" OR RU-TRIGGER(WS-U) = "minecraft:inventory_changed"
                         CALL "RECIPE-PREDICATES-HOLD" USING L-ROW RU-ITEMS(WS-U) WS-HIT
                 END-EVALUATE
             END-PERFORM
             IF WS-HIT = 1
                 CALL "RECBOOK-ADD" USING L-ROW WS-K WS-ADDED
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM RECIPE-UNLOCK-CHECK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECIPE-PREDICATES-HOLD.
*> USING player row, predicates (PIC X(200), one per " & ", each item keys and "#" tags separated by spaces), hit out
*> (BINARY-LONG, set to 1 when every predicate is passed by some inventory slot, and left alone otherwise; no predicate
*> passes).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-S                   BINARY-LONG.
 01 WS-POINTER             BINARY-LONG.
 01 WS-END                 BINARY-LONG.
 01 WS-PREDICATE           PIC X(800).
 01 WS-ALL                 BINARY-LONG.
 01 WS-ANY                 BINARY-LONG.
 01 WS-PASS                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-ITEMS                PIC X(200).
 01 L-HIT                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-ITEMS L-HIT.
     MOVE 1 TO WS-ALL
     MOVE 0 TO WS-END
     IF L-ITEMS NOT = SPACES
         COMPUTE WS-END = FUNCTION LENGTH(FUNCTION TRIM(L-ITEMS TRAILING))
     END-IF
     MOVE 1 TO WS-POINTER
     PERFORM UNTIL WS-POINTER > WS-END OR WS-ALL = 0
         MOVE SPACES TO WS-PREDICATE
         UNSTRING L-ITEMS DELIMITED BY " & " INTO WS-PREDICATE WITH POINTER WS-POINTER
         MOVE 0 TO WS-ANY
         PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 36 OR WS-ANY = 1
             IF PL-SLOT-COUNT(L-ROW, WS-S) > 0
                 CALL "CRAFT-ING-TEST" USING PL-SLOT-ITEM(L-ROW, WS-S) WS-PREDICATE WS-PASS
                 MOVE WS-PASS TO WS-ANY
             END-IF
         END-PERFORM
         IF WS-ANY = 0
             MOVE 0 TO WS-ALL
         END-IF
     END-PERFORM
     IF WS-ALL = 1
         MOVE 1 TO L-HIT
     END-IF
     GOBACK.
 END PROGRAM RECIPE-PREDICATES-HOLD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECBOOK-JOIN.
*> USING player row: see the header.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTRECIPE.
 COPY RECBOOK.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 256.
 01 WS-PACKET-ID           BINARY-LONG VALUE 77.
 01 WS-K                   BINARY-LONG.
 01 WS-ADDED               BINARY-LONG.
 01 WS-REPLACE             BINARY-LONG VALUE 1.
 01 WS-T                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "RECBOOK-RESET" USING L-ROW
     MOVE 1 TO RB-SENT(L-ROW)
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > RC-COUNT
         IF RR-UNLOCK-N(WS-K) = 0
             CALL "RECBOOK-ADD" USING L-ROW WS-K WS-ADDED
             CALL "RECBOOK-SEEN" USING L-ROW WS-K
         END-IF
     END-PERFORM
     CALL "KX-BOOK-FETCH" USING L-ROW
     CALL "RECIPE-UNLOCK-CHECK" USING L-ROW
     MOVE PL-INVENTORY(L-ROW) TO RB-INVENTORY(L-ROW)
     INITIALIZE PB-RECIPE-BOOK-SETTINGS
     PERFORM VARYING WS-T FROM 1 BY 1 UNTIL WS-T > 4
         MOVE RB-OPEN(L-ROW, WS-T) TO PB-RBS-OPEN(WS-T)
         MOVE RB-FILTER(L-ROW, WS-T) TO PB-RBS-FILTERING(WS-T)
     END-PERFORM
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-RECIPE-BOOK-SETTINGS" USING PB-BUFFER PB-RECIPE-BOOK-SETTINGS
     CALL "CORE-SEND" USING PL-CONN(L-ROW) PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     CALL "RECBOOK-SEND" USING L-ROW WS-REPLACE
     GOBACK.
 END PROGRAM RECBOOK-JOIN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRAFT-REFRESH-ALL.
*> Runs the unlock check of every player whose inventory changed since the last check and sends what became known.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RECBOOK.
 01 WS-ROW                 BINARY-LONG.
 01 WS-NO-REPLACE          BINARY-LONG VALUE 0.
 01 WS-NEW                 BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > CORE-MAX-PLAYERS
         IF PL-USED(WS-ROW) = 1 AND RB-SENT(WS-ROW) = 1
                 AND PL-INVENTORY(WS-ROW) NOT = RB-INVENTORY(WS-ROW)
*>           Only an item the last check did not see can unlock a recipe (RECIPE-NEW-ITEM): no scan of the store otherwise.
             CALL "RECIPE-NEW-ITEM" USING WS-ROW WS-NEW
             MOVE PL-INVENTORY(WS-ROW) TO RB-INVENTORY(WS-ROW)
             IF WS-NEW = 1
                 CALL "RECIPE-UNLOCK-CHECK" USING WS-ROW
             END-IF
             CALL "RECBOOK-SEND" USING WS-ROW WS-NO-REPLACE
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM CRAFT-REFRESH-ALL.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. RECIPE-PLACE.
*> USING connection id, PLAY-SERVERBOUND (a decoded Place Recipe): 13 3.8 and 27 4.7. The grid goes back into the inventory
*> (nothing happens when it does not fit), then sets of the recipe are moved from the inventory into the grid: shapeless
*> recipes fill the cells in order, shaped recipes keep their pattern from the top left of the grid. One set, or with use
*> max items as many as the inventory supplies and the stacks allow. A recipe the inventory cannot supply for one set leaves
*> the grid emptied into the inventory and is answered with Place Ghost Recipe (RECIPE-GHOST, recipe-packets.cob). Without use
*> max items one set is placed, except when the grid already held the recipe's items: then one more set than the smallest
*> count in the grid (bounded by the ingredients' stack sizes, 13 3.8 item 4).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTRECIPE.
 COPY CITEMS.
 COPY CMENU.
 COPY RECBOOK.
 COPY PROTO.
 01 WS-ROW                 BINARY-LONG.
 01 WS-RC                  BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-KNOWN               BINARY-LONG.
 01 WS-GRID-W              BINARY-LONG.
 01 WS-CELLS               BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-LEFT                BINARY-LONG.
 01 WS-PASS                BINARY-LONG.
 01 WS-SAVED-INV           PIC X(288).
 01 WS-SET-INV             PIC X(288).
 01 WS-SAVED-VARS          PIC X(144).
 01 WS-SET-VARS            PIC X(144).
 01 WS-FIRST               BINARY-LONG VALUE 0.
 01 WS-LAST                BINARY-LONG VALUE 35.
 01 WS-GRID.
    05 WS-CELL OCCURS 9 TIMES.
       10 WS-CELL-ITEM     BINARY-LONG.
       10 WS-CELL-COUNT    BINARY-LONG.
       10 WS-CELL-VAR      BINARY-LONG.
 01 WS-SAVED-SET           PIC X(72).
 01 WS-SET-GRID.
    05 WS-SET-CELL OCCURS 9 TIMES.
       10 WS-SET-ITEM      BINARY-LONG.
       10 WS-SET-COUNT     BINARY-LONG.
 01 WS-TARGETS.
    05 WS-TARGET           BINARY-LONG OCCURS 9 TIMES.
 01 WS-INGS.
    05 WS-ING              PIC X(800) OCCURS 9 TIMES.
 01 WS-N                   BINARY-LONG.
 01 WS-OFF-C               BINARY-LONG.
 01 WS-OFF-R               BINARY-LONG.
 01 WS-R                   BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-SETS                BINARY-LONG.
 01 WS-OK                  BINARY-LONG.
 01 WS-MORE                BINARY-LONG.
 01 WS-LIMIT               BINARY-LONG.
 01 WS-MAX-SETS            BINARY-LONG VALUE 64.
 01 WS-OLD                 BINARY-LONG.
 01 WS-NEW                 BINARY-LONG.
 01 WS-CAPACITY            BINARY-LONG VALUE 2048.
 01 WS-TARGET-OFS.
    05 WS-TARGET-OF        BINARY-LONG OCCURS 9 TIMES.
 01 WS-SAME                BINARY-LONG.
 01 WS-SMALLEST            BINARY-LONG.
 01 WS-STACKCAP            BINARY-LONG.
 01 WS-WANT                BINARY-LONG.
 01 WS-ITEM-X              BINARY-LONG.
 01 WS-COUNT-X             BINARY-LONG.
 LINKAGE SECTION.
 COPY PLAYPKT.
 01 L-ID                   BINARY-LONG.
 PROCEDURE DIVISION USING L-ID PLAY-SERVERBOUND.
     MOVE CN-PLAYER(L-ID) TO WS-ROW
     IF WS-ROW = 0 OR PL-MODE(WS-ROW) = 3 OR PSB-CONTAINER NOT = MN-WINDOW(WS-ROW) OR MN-CSIZE(WS-ROW) > 0
         GOBACK
     END-IF
     CALL "RECIPE-DISPLAY-ROW" USING PSB-RECIPE WS-RC WS-INDEX
     IF WS-RC = 0
         GOBACK
     END-IF
     CALL "RECBOOK-CONTAINS" USING WS-ROW WS-RC WS-KNOWN
     IF WS-KNOWN = 0 OR (RR-SERIALIZER(WS-RC) NOT = 0 AND RR-SERIALIZER(WS-RC) NOT = 1)
         GOBACK
     END-IF
     IF MN-WINDOW(WS-ROW) = 0
         MOVE 2 TO WS-GRID-W
     ELSE
         MOVE 3 TO WS-GRID-W
     END-IF
     COMPUTE WS-CELLS = WS-GRID-W * WS-GRID-W
*>   The recipe as the grid cell each ingredient goes to (top-left aligned when at least half the grid, else centred).
     MOVE 0 TO WS-N
     IF RR-SERIALIZER(WS-RC) = 1
         IF RR-ING-COUNT(WS-RC) > WS-CELLS
             GOBACK
         END-IF
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > RR-ING-COUNT(WS-RC)
             ADD 1 TO WS-N
             MOVE RR-ING(WS-RC, WS-I) TO WS-ING(WS-N)
             MOVE WS-I TO WS-TARGET(WS-N)
         END-PERFORM
     ELSE
         IF RR-WIDTH(WS-RC) > WS-GRID-W OR RR-HEIGHT(WS-RC) > WS-GRID-W
             GOBACK
         END-IF
         MOVE 0 TO WS-OFF-C WS-OFF-R
         IF RR-WIDTH(WS-RC) * 2 < WS-GRID-W
             COMPUTE WS-OFF-C = (WS-GRID-W - RR-WIDTH(WS-RC)) / 2
         END-IF
         IF RR-HEIGHT(WS-RC) * 2 < WS-GRID-W
             COMPUTE WS-OFF-R = (WS-GRID-W - RR-HEIGHT(WS-RC)) / 2
         END-IF
         PERFORM VARYING WS-R FROM 0 BY 1 UNTIL WS-R >= RR-HEIGHT(WS-RC)
             PERFORM VARYING WS-C FROM 0 BY 1 UNTIL WS-C >= RR-WIDTH(WS-RC)
                 COMPUTE WS-I = WS-R * RR-WIDTH(WS-RC) + WS-C + 1
                 IF RR-ING(WS-RC, WS-I) NOT = SPACES
                     ADD 1 TO WS-N
                     MOVE RR-ING(WS-RC, WS-I) TO WS-ING(WS-N)
                     COMPUTE WS-TARGET(WS-N) = (WS-R + WS-OFF-R) * WS-GRID-W + WS-C + WS-OFF-C + 1
                 END-IF
             END-PERFORM
         END-PERFORM
     END-IF
*>   Does the grid already hold this recipe's items (every ingredient cell holds a matching item, no other cell holds any)?
*>   Then, without use max items, one more set than the smallest count goes in (13 3.8 item 4).
     MOVE 1 TO WS-SAME
     MOVE 64 TO WS-SMALLEST WS-STACKCAP
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 9
         MOVE 0 TO WS-TARGET-OF(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N
         MOVE WS-I TO WS-TARGET-OF(WS-TARGET(WS-I))
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-CELLS
         IF MN-WINDOW(WS-ROW) = 0
             MOVE MN-IGRID-ITEM(WS-ROW, WS-I) TO WS-ITEM-X
             MOVE MN-IGRID-COUNT(WS-ROW, WS-I) TO WS-COUNT-X
         ELSE
             MOVE MN-BGRID-ITEM(WS-ROW, WS-I) TO WS-ITEM-X
             MOVE MN-BGRID-COUNT(WS-ROW, WS-I) TO WS-COUNT-X
         END-IF
         IF WS-TARGET-OF(WS-I) = 0
             IF WS-COUNT-X > 0
                 MOVE 0 TO WS-SAME
             END-IF
         ELSE
             IF WS-COUNT-X <= 0
                 MOVE 0 TO WS-SAME
             ELSE
                 CALL "CRAFT-ING-TEST" USING WS-ITEM-X WS-ING(WS-TARGET-OF(WS-I)) WS-PASS
                 IF WS-PASS = 0
                     MOVE 0 TO WS-SAME
                 END-IF
                 MOVE FUNCTION MIN(WS-SMALLEST, WS-COUNT-X) TO WS-SMALLEST
                 MOVE FUNCTION MIN(WS-STACKCAP, IT-MAX-STACK(WS-ITEM-X + 1)) TO WS-STACKCAP
             END-IF
         END-IF
     END-PERFORM
     MOVE 1 TO WS-WANT
     IF WS-SAME = 1 AND PSB-USE-MAX = 0
         COMPUTE WS-WANT = FUNCTION MIN(WS-SMALLEST + 1, WS-STACKCAP)
     END-IF
*>   The grid back into the inventory (a stack with a component patch keeps it, and one in the inventory is not taken into the
*> grid): when it does not fit nothing happens.
     MOVE PL-INVENTORY(WS-ROW) TO WS-SAVED-INV
     MOVE PL-SLOT-VARS(WS-ROW) TO WS-SAVED-VARS
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 9
         MOVE 0 TO WS-CELL-ITEM(WS-I) WS-CELL-COUNT(WS-I) WS-CELL-VAR(WS-I)
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-CELLS
         IF MN-WINDOW(WS-ROW) = 0
             MOVE MN-IGRID-ITEM(WS-ROW, WS-I) TO WS-CELL-ITEM(WS-I)
             MOVE MN-IGRID-COUNT(WS-ROW, WS-I) TO WS-CELL-COUNT(WS-I)
             MOVE MN-IGRID-VAR(WS-ROW, WS-I) TO WS-CELL-VAR(WS-I)
         ELSE
             MOVE MN-BGRID-ITEM(WS-ROW, WS-I) TO WS-CELL-ITEM(WS-I)
             MOVE MN-BGRID-COUNT(WS-ROW, WS-I) TO WS-CELL-COUNT(WS-I)
             MOVE MN-BGRID-VAR(WS-ROW, WS-I) TO WS-CELL-VAR(WS-I)
         END-IF
         IF WS-CELL-COUNT(WS-I) > 0
             CALL "INV-ADD-RANGE-X" USING WS-ROW WS-CELL-ITEM(WS-I) WS-CELL-COUNT(WS-I) WS-FIRST WS-LAST WS-LEFT
                 WS-CELL-VAR(WS-I)
             IF WS-LEFT > 0
                 MOVE WS-SAVED-INV TO PL-INVENTORY(WS-ROW)
                 MOVE WS-SAVED-VARS TO PL-SLOT-VARS(WS-ROW)
                 GOBACK
             END-IF
         END-IF
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 9
         MOVE 0 TO WS-SET-ITEM(WS-I) WS-SET-COUNT(WS-I)
     END-PERFORM
*>   Sets of the recipe: one, or the most the inventory supplies with use max items.
     MOVE 0 TO WS-SETS
     MOVE 1 TO WS-MORE
     PERFORM UNTIL WS-MORE = 0
         MOVE PL-INVENTORY(WS-ROW) TO WS-SET-INV
         MOVE PL-SLOT-VARS(WS-ROW) TO WS-SET-VARS
         MOVE WS-SET-GRID TO WS-SAVED-SET
         MOVE 1 TO WS-OK
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-N OR WS-OK = 0
             MOVE WS-TARGET(WS-I) TO WS-C
             MOVE 0 TO WS-SLOT
             PERFORM VARYING WS-S FROM 1 BY 1 UNTIL WS-S > 36 OR WS-SLOT > 0
                 IF PL-SLOT-COUNT(WS-ROW, WS-S) > 0 AND PL-SLOT-VAR(WS-ROW, WS-S) = 0
                     IF WS-SET-COUNT(WS-C) > 0
                         IF PL-SLOT-ITEM(WS-ROW, WS-S) = WS-SET-ITEM(WS-C)
                             MOVE WS-S TO WS-SLOT
                         END-IF
                     ELSE
                         CALL "CRAFT-ING-TEST" USING PL-SLOT-ITEM(WS-ROW, WS-S) WS-ING(WS-I) WS-PASS
                         IF WS-PASS = 1
                             MOVE WS-S TO WS-SLOT
                         END-IF
                     END-IF
                 END-IF
             END-PERFORM
             IF WS-SLOT = 0
                 MOVE 0 TO WS-OK
             ELSE
                 MOVE PL-SLOT-ITEM(WS-ROW, WS-SLOT) TO WS-SET-ITEM(WS-C)
                 ADD 1 TO WS-SET-COUNT(WS-C)
                 COMPUTE WS-LIMIT = WS-SLOT - 1
                 MOVE 1 TO WS-PASS
                 CALL "INV-REMOVE" USING WS-ROW WS-LIMIT WS-PASS
                 IF WS-SET-COUNT(WS-C) > IT-MAX-STACK(WS-SET-ITEM(WS-C) + 1)
                     MOVE 0 TO WS-OK
                 END-IF
             END-IF
         END-PERFORM
         IF WS-OK = 1
             ADD 1 TO WS-SETS
             IF WS-SETS >= WS-MAX-SETS OR (PSB-USE-MAX = 0 AND WS-SETS >= WS-WANT)
                 MOVE 0 TO WS-MORE
             END-IF
         ELSE
*>           This set could not be taken: it is put back and the sets before it stay.
             MOVE WS-SET-INV TO PL-INVENTORY(WS-ROW)
             MOVE WS-SET-VARS TO PL-SLOT-VARS(WS-ROW)
             MOVE WS-SAVED-SET TO WS-SET-GRID
             MOVE 0 TO WS-MORE
         END-IF
     END-PERFORM
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-CELLS
         IF WS-SET-COUNT(WS-I) = 0
             MOVE 0 TO WS-SET-ITEM(WS-I)
         END-IF
         IF MN-WINDOW(WS-ROW) = 0
             MOVE WS-SET-ITEM(WS-I) TO MN-IGRID-ITEM(WS-ROW, WS-I)
             MOVE WS-SET-COUNT(WS-I) TO MN-IGRID-COUNT(WS-ROW, WS-I)
             MOVE 0 TO MN-IGRID-VAR(WS-ROW, WS-I)
         ELSE
             MOVE WS-SET-ITEM(WS-I) TO MN-BGRID-ITEM(WS-ROW, WS-I)
             MOVE WS-SET-COUNT(WS-I) TO MN-BGRID-COUNT(WS-ROW, WS-I)
             MOVE 0 TO MN-BGRID-VAR(WS-ROW, WS-I)
         END-IF
     END-PERFORM
     CALL "MENU-CRAFT-UPDATE" USING WS-ROW
     CALL "MENU-STATE-RAISE" USING WS-ROW WS-OLD WS-NEW
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PLAY-CONTENT-BUILD" USING WS-ROW PB-BUFFER
     CALL "CORE-SEND" USING L-ID PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
*>   No set could be taken: Place Ghost Recipe shows the recipe (27 4.7).
     IF WS-SETS = 0
         CALL "RECIPE-GHOST" USING L-ID PSB-CONTAINER WS-RC WS-INDEX
     END-IF
     GOBACK.
 END PROGRAM RECIPE-PLACE.
