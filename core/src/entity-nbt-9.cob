*> Entity NBT, part 9 (docs/protocol/45-entity-nbt-9-bosses-and-decorations.md section 11; lane 002-lane-p49k, T24580): the armor stand.
*>   ARMORSTAND9-NBT-WRITE USING row, PB-BUFFER   after the LivingEntity keys: Invisible, Small, ShowArms, DisabledSlots, NoBasePlate (all 0: the core's armor stand has no such state) and
*>        an empty Pose compound (every limb at its default; whether a default limb is written is Open question 12 of the document, the empty form is the one chosen)
*> An armor stand is a LivingEntity and no Mob: ENTITY-IS-LIVING answers 2 for it and the writer leaves out the Mob keys. Not modelled: Marker, the limb poses, the equipment slots, the ender
*> dragon entity keys (DragonPhase, DragonDeathTime, sitting_damage_received: the fight is in end-38f.cob, the phase is not stored), the wither, leash knot, cushion,
*> mannequin (no entity state in the core), custom boss events.
*>   HANGING9-NBT-WRITE USING row, PB-BUFFER   (CC-0213; 45-9 sections 6.2, 7.1 and 8.1) the keys of an item frame or glow item frame (PJ-KIND 12, decor-44b.cob): block_pos, Item (only when
*>        the frame holds one: id, count 1 and the components compound the item was read with, EK-ITEM-COMP-RAW), ItemRotation, ItemDropChance (1.0: the core has no drop chance field),
*>        Facing (the 3D id, PJ-I1), Invisible (PJ-I6), Fixed (PJ-I5); of a painting (PJ-KIND 13): facing (the 2D id of PJ-I1), block_pos (the cell HANGING-CENTRE started from) and
*>        variant (the id of the painting_variant registry entry PJ-I4). Any other row: nothing.
*>   HANGING9-BLOCK-POS USING row, direction (3D id), width, height, x, y, z out (BINARY-LONG): the block position of a hanging entity, the inverse of HANGING-CENTRE (decor-44b.cob):
*>        the cell of the position moved back by 0.5 along the counter-clockwise direction for an even width and 0.5 down for an even height.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. ARMORSTAND9-NBT-WRITE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WN                     PIC X(32).
 01 WL                     BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 COPY PROTO.
 PROCEDURE DIVISION USING L-ROW PB-BUFFER.
     MOVE "Invisible" TO WN MOVE 9 TO WL
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-ZERO
     MOVE "Small" TO WN MOVE 5 TO WL
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-ZERO
     MOVE "ShowArms" TO WN MOVE 8 TO WL
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-ZERO
     MOVE "DisabledSlots" TO WN MOVE 13 TO WL
     CALL "NBT-WRITE-INT" USING PB-BUFFER WN WL WS-ZERO
     MOVE "NoBasePlate" TO WN MOVE 11 TO WL
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-ZERO
     MOVE "Pose" TO WN MOVE 4 TO WL
     CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WN WL
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     GOBACK.
 END PROGRAM ARMORSTAND9-NBT-WRITE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HANGING9-BLOCK-POS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-DIR                  BINARY-LONG.
 01 L-WIDTH                BINARY-LONG.
 01 L-HEIGHT               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-DIR L-WIDTH L-HEIGHT L-X L-Y L-Z.
     MOVE EN-X(L-ROW) TO WS-X
     MOVE EN-Y(L-ROW) TO WS-Y
     MOVE EN-Z(L-ROW) TO WS-Z
*>   The counter-clockwise direction of north is west, of south east, of west south, of east north (44 part 9 section 5.4).
     IF FUNCTION MOD(L-WIDTH, 2) = 0
         EVALUATE L-DIR
             WHEN 2
                 ADD 0.5 TO WS-X
             WHEN 3
                 SUBTRACT 0.5 FROM WS-X
             WHEN 4
                 SUBTRACT 0.5 FROM WS-Z
             WHEN OTHER
                 ADD 0.5 TO WS-Z
         END-EVALUATE
     END-IF
     IF FUNCTION MOD(L-HEIGHT, 2) = 0
         SUBTRACT 0.5 FROM WS-Y
     END-IF
     COMPUTE L-X = FUNCTION INTEGER(WS-X)
     COMPUTE L-Y = FUNCTION INTEGER(WS-Y)
     COMPUTE L-Z = FUNCTION INTEGER(WS-Z)
     GOBACK.
 END PROGRAM HANGING9-BLOCK-POS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HANGING9-NBT-WRITE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROJSTATE.
 COPY CITEMS.
 COPY ENKEEP.
 01 WN                     PIC X(32).
 01 WL                     BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-THREE               BINARY-LONG VALUE 3.
 01 WS-T-COMPOUND          BINARY-LONG VALUE 10.
 01 WS-CHANCE              FLOAT-SHORT VALUE 1.0.
 01 WS-NS-KEY              PIC X(64).
 01 WS-NS-LENGTH           BINARY-LONG.
 01 WS-DIR                 BINARY-LONG.
 01 WS-WIDTH               BINARY-LONG.
 01 WS-HEIGHT              BINARY-LONG.
 01 WS-FACING-2D           BINARY-LONG.
 01 WS-CELL.
    05 WS-CELL-INT         BINARY-LONG OCCURS 3 TIMES.
 01 WS-CELL-X              BINARY-LONG.
 01 WS-CELL-Y              BINARY-LONG.
 01 WS-CELL-Z              BINARY-LONG.
 01 WS-VKEY                PIC X(64).
 01 WS-VLENGTH             BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 COPY PROTO.
 PROCEDURE DIVISION USING L-ROW PB-BUFFER.
     CALL "PJ-FIND" USING EN-ID(L-ROW) WS-SLOT
     MOVE 0 TO WS-KIND
     IF WS-SLOT > 0
         MOVE PJ-KIND(WS-SLOT) TO WS-KIND
     END-IF
     IF WS-KIND NOT = 12 AND WS-KIND NOT = 13
         GOBACK
     END-IF
     MOVE PJ-I1(WS-SLOT) TO WS-DIR
     IF WS-KIND = 13
*>       The painting writes facing first (45-9 section 8.1): SOUTH 0, WEST 1, NORTH 2, EAST 3.
         EVALUATE WS-DIR
             WHEN 3
                 MOVE 0 TO WS-FACING-2D
             WHEN 4
                 MOVE 1 TO WS-FACING-2D
             WHEN 2
                 MOVE 2 TO WS-FACING-2D
             WHEN OTHER
                 MOVE 3 TO WS-FACING-2D
         END-EVALUATE
         MOVE "facing" TO WN MOVE 6 TO WL
         CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-FACING-2D
         MOVE PJ-I2(WS-SLOT) TO WS-WIDTH
         MOVE PJ-I3(WS-SLOT) TO WS-HEIGHT
     ELSE
         MOVE 1 TO WS-WIDTH WS-HEIGHT
     END-IF
     CALL "HANGING9-BLOCK-POS" USING L-ROW WS-DIR WS-WIDTH WS-HEIGHT WS-CELL-X WS-CELL-Y WS-CELL-Z
     MOVE WS-CELL-X TO WS-CELL-INT(1)
     MOVE WS-CELL-Y TO WS-CELL-INT(2)
     MOVE WS-CELL-Z TO WS-CELL-INT(3)
     MOVE "block_pos" TO WN MOVE 9 TO WL
     CALL "NBT-WRITE-INT-ARRAY" USING PB-BUFFER WN WL WS-THREE WS-CELL
     IF WS-KIND = 13
         CALL "PAINTING-VARIANT-KEY" USING PJ-I4(WS-SLOT) WS-VKEY WS-VLENGTH
         IF WS-VLENGTH > 0
             MOVE "variant" TO WN MOVE 7 TO WL
             CALL "NBT-WRITE-STRING" USING PB-BUFFER WN WL WS-VKEY WS-VLENGTH
         END-IF
         GOBACK
     END-IF
     IF PJ-I2(WS-SLOT) > 0
         MOVE "Item" TO WN MOVE 4 TO WL
         CALL "NBT-WRITE-COMPOUND-BEGIN" USING PB-BUFFER WN WL
         MOVE "id" TO WN MOVE 2 TO WL
         COMPUTE WS-KIND = PJ-I2(WS-SLOT) + 1
         CALL "PERSIST-NAMESPACED" USING IT-KEY(WS-KIND) IT-KEY-LENGTH(WS-KIND) WS-NS-KEY WS-NS-LENGTH
         CALL "NBT-WRITE-STRING" USING PB-BUFFER WN WL WS-NS-KEY WS-NS-LENGTH
         MOVE "count" TO WN MOVE 5 TO WL
         CALL "NBT-WRITE-INT" USING PB-BUFFER WN WL WS-ONE
         IF EK-ITEM-COMP-LEN(L-ROW) > 0
             MOVE "components" TO WN MOVE 10 TO WL
             CALL "NBT-WRITE-HEADER" USING PB-BUFFER WS-T-COMPOUND WN WL
             CALL "PB-APPEND-BYTES" USING PB-BUFFER EK-ITEM-COMP-RAW(L-ROW) EK-ITEM-COMP-LEN(L-ROW)
         END-IF
         CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     END-IF
     MOVE "ItemRotation" TO WN MOVE 12 TO WL
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL PJ-I3(WS-SLOT)
     MOVE "ItemDropChance" TO WN MOVE 14 TO WL
     CALL "NBT-WRITE-FLOAT" USING PB-BUFFER WN WL WS-CHANCE
     MOVE "Facing" TO WN MOVE 6 TO WL
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL WS-DIR
     MOVE "Invisible" TO WN MOVE 9 TO WL
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL PJ-I6(WS-SLOT)
     MOVE "Fixed" TO WN MOVE 5 TO WL
     CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL PJ-I5(WS-SLOT)
     GOBACK.
 END PROGRAM HANGING9-NBT-WRITE.
