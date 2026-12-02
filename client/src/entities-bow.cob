*> Whether an item is a bow (CC-0117; docs/protocol/34-entity-models-2-humanoids-zombies-skeletons-piglins.md section 5.4: `isHoldingBow`, the main-hand stack is a bow).

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ENTITY-HOLDS-BOW.
*> USING CLIENT-STATE, item (an equipment slot of the replica: the item registry id, 0 empty), flag out: 1 for the item minecraft:bow, else 0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-NS                  PIC X(16).
 01 WS-PATH                PIC X(40).
 01 WS-MAX                 BINARY-LONG.
 01 WS-BLOCK               BINARY-LONG.
 01 WS-TOOL                PIC X.
 01 WS-FOOD                BINARY-LONG.
 01 WS-KNOWN               BINARY-LONG.
 LINKAGE SECTION.
 COPY CLSTATE.
 01 L-ITEM                 BINARY-LONG.
 01 L-FLAG                 BINARY-LONG.
 PROCEDURE DIVISION USING CLIENT-STATE L-ITEM L-FLAG.
     MOVE 0 TO L-FLAG
     IF L-ITEM > 0
         CALL "CL-ITEM-INFO" USING CLIENT-STATE L-ITEM WS-NS WS-PATH WS-MAX WS-BLOCK WS-TOOL WS-FOOD WS-KNOWN
         IF WS-KNOWN = 1 AND WS-NS = "minecraft" AND WS-PATH = "bow"
             MOVE 1 TO L-FLAG
         END-IF
     END-IF
     GOBACK.
 END PROGRAM ENTITY-HOLDS-BOW.
