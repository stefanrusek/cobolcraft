*> Live pistons, part 4: the pushing of entities (docs/protocol/30-redstone-3-pistons.md section 8; PistonMovingBlockEntity.moveCollidedEntities, moveEntityByPiston, fixEntityWithinPistonBase).
*> The server pushes the entities of the tracker (mobs, ground items, carts, boats...); a player is not pushed here: its position belongs to its client, which runs the same arithmetic for the local player (10.1).
*> Approximations (open): the world collision of a pushed entity is the overlap test of its box (ENTITY-BOX-HITS) with the largest free distance found by 24 halvings and no step up; the collision shape
*> of a moving block of another piston is not looked at (a pushed entity may overlap one); the on-ground flag keeps its value; the honey block's sticking (8.2) and the stuck-speed multiplier of 8.3 are not done;
*> an armor stand that is a marker is not told from an armor stand.
*>   PST-PUSH-ENTITIES USING block entity index         moveCollidedEntities for the tick of PST-MBE-TICK that raises the progress (called before the progress changes)
*>   PST-PUSH-ONE USING MV-RECORD (CTMOVING.cpy), tracker row   one entity: the slime launch, the push and, for a retracting source, the fix of an entity in the base cell; the geometry is MOVING-PUSH (content/src/moving-blocks.cob)
*>   PST-PUSH-MOVE USING tracker row, amount, direction moveEntityByPiston: the per tick accumulators (at most 0.51 a block per axis and tick), the world collision, ENTITY-MOVE
*>   PST-PUSH-BOX USING tracker row, box out            the collision box of an entity: min x y z, max x y z
*>   BE-MOVING-RECORD USING block entity index, kind, MV-RECORD out   the moving block record of a block entity

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-PUSH-BOX.
*> USING tracker row, box out (6 FLOAT-LONG: min x, y, z, max x, y, z): the box of the entity's type (ET-WIDTH-MILLI, ET-HEIGHT-MILLI) at its position.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CITEMS.
 LOCAL-STORAGE SECTION.
 01 LS-TYPE                BINARY-LONG.
 01 LS-HALF                FLOAT-LONG.
 01 LS-HEIGHT              FLOAT-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-BOX.
    05 L-B                 FLOAT-LONG OCCURS 6 TIMES.
 PROCEDURE DIVISION USING L-ROW L-BOX.
     MOVE EN-TYPE(L-ROW) TO LS-TYPE
     COMPUTE LS-HALF = ET-WIDTH-MILLI(LS-TYPE + 1) / 2000
     COMPUTE LS-HEIGHT = ET-HEIGHT-MILLI(LS-TYPE + 1) / 1000
     COMPUTE L-B(1) = EN-X(L-ROW) - LS-HALF
     MOVE EN-Y(L-ROW) TO L-B(2)
     COMPUTE L-B(3) = EN-Z(L-ROW) - LS-HALF
     COMPUTE L-B(4) = EN-X(L-ROW) + LS-HALF
     COMPUTE L-B(5) = EN-Y(L-ROW) + LS-HEIGHT
     COMPUTE L-B(6) = EN-Z(L-ROW) + LS-HALF
     GOBACK.
 END PROGRAM PST-PUSH-BOX.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-PUSH-MOVE.
*> USING tracker row, amount (FLOAT-LONG, positive), direction (0 down, 1 up, 2 north, 3 south, 4 west, 5 east): moveEntityByPiston (8.3) without the noclip direction (the moving blocks are not collided with). limitPistonMovement:
*> the accumulator of the axis (reset when the game time differs from the one stored) takes the movement and stays within -0.51 to 0.51; the change of the accumulator is the allowed movement, and one of at most
*> 9.999999747378752e-6 is dropped. The entity then moves as far as the blocks allow and ENTITY-MOVE tells its viewers.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-AX-STR              PIC X(6) VALUE "223311".
 01 WS-AX-TAB REDEFINES WS-AX-STR.
    05 WS-AX               PIC 9 OCCURS 6 TIMES.
 01 WS-DELTAS.
    05 WS-DE OCCURS 1024 TIMES.
       10 WS-DE-TIME       BINARY-DOUBLE.
       10 WS-DE-ACC        FLOAT-LONG OCCURS 3 TIMES.
 LOCAL-STORAGE SECTION.
 01 LS-AXIS                BINARY-LONG.
 01 LS-SIGN                BINARY-LONG.
 01 LS-ACC                 FLOAT-LONG.
 01 LS-RAW                 FLOAT-LONG.
 01 LS-NEW                 FLOAT-LONG.
 01 LS-ALLOWED             FLOAT-LONG.
 01 LS-POS                 FLOAT-LONG OCCURS 3 TIMES.
 01 LS-TRY                 FLOAT-LONG OCCURS 3 TIMES.
 01 LS-QX                  FLOAT-LONG.
 01 LS-QY                  FLOAT-LONG.
 01 LS-QZ                  FLOAT-LONG.
 01 LS-LO                  FLOAT-LONG.
 01 LS-HI                  FLOAT-LONG.
 01 LS-MID                 FLOAT-LONG.
 01 LS-I                   BINARY-LONG.
 01 LS-HIT                 BINARY-LONG.
 01 LS-TOP                 BINARY-LONG.
 01 LS-YAW                 FLOAT-SHORT.
 01 LS-PITCH               FLOAT-SHORT.
 01 LS-GROUND              BINARY-LONG.
 01 LS-DIM                 BINARY-LONG.
 01 LS-TYPE                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-AMOUNT               FLOAT-LONG.
 01 L-DIR                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-AMOUNT L-DIR.
     IF WS-DE-TIME(L-ROW) NOT = CW-TICKS
         MOVE CW-TICKS TO WS-DE-TIME(L-ROW)
         MOVE 0 TO WS-DE-ACC(L-ROW, 1) WS-DE-ACC(L-ROW, 2) WS-DE-ACC(L-ROW, 3)
     END-IF
     MOVE WS-AX(L-DIR + 1) TO LS-AXIS
     COMPUTE LS-SIGN = 2 * FUNCTION MOD(L-DIR, 2) - 1
     MOVE WS-DE-ACC(L-ROW, LS-AXIS) TO LS-ACC
     COMPUTE LS-RAW = LS-ACC + LS-SIGN * L-AMOUNT
     COMPUTE LS-NEW = FUNCTION MAX(-0.51, FUNCTION MIN(0.51, LS-RAW))
     COMPUTE LS-ALLOWED = LS-NEW - LS-ACC
     MOVE LS-NEW TO WS-DE-ACC(L-ROW, LS-AXIS)
     IF FUNCTION ABS(LS-ALLOWED) > 0.000009999999747378752
         MOVE EN-DIM(L-ROW) TO LS-DIM
         MOVE EN-TYPE(L-ROW) TO LS-TYPE
         MOVE EN-X(L-ROW) TO LS-POS(1) LS-TRY(1)
         MOVE EN-Y(L-ROW) TO LS-POS(2) LS-TRY(2)
         MOVE EN-Z(L-ROW) TO LS-POS(3) LS-TRY(3)
         COMPUTE LS-TRY(LS-AXIS) = LS-POS(LS-AXIS) + LS-ALLOWED
         MOVE LS-TRY(1) TO LS-QX
         MOVE LS-TRY(2) TO LS-QY
         MOVE LS-TRY(3) TO LS-QZ
         CALL "ENTITY-BOX-HITS" USING LS-DIM LS-TYPE LS-QX LS-QY LS-QZ LS-HIT LS-TOP
         IF LS-HIT = 1
             MOVE 0 TO LS-LO
             MOVE LS-ALLOWED TO LS-HI
             PERFORM VARYING LS-I FROM 1 BY 1 UNTIL LS-I > 24
                 COMPUTE LS-MID = (LS-LO + LS-HI) / 2
                 COMPUTE LS-TRY(LS-AXIS) = LS-POS(LS-AXIS) + LS-MID
                 MOVE LS-TRY(1) TO LS-QX
                 MOVE LS-TRY(2) TO LS-QY
                 MOVE LS-TRY(3) TO LS-QZ
                 CALL "ENTITY-BOX-HITS" USING LS-DIM LS-TYPE LS-QX LS-QY LS-QZ LS-HIT LS-TOP
                 IF LS-HIT = 1
                     MOVE LS-MID TO LS-HI
                 ELSE
                     MOVE LS-MID TO LS-LO
                 END-IF
             END-PERFORM
             COMPUTE LS-TRY(LS-AXIS) = LS-POS(LS-AXIS) + LS-LO
         END-IF
         MOVE EN-YAW(L-ROW) TO LS-YAW
         MOVE EN-PITCH(L-ROW) TO LS-PITCH
         MOVE EN-ON-GROUND(L-ROW) TO LS-GROUND
         MOVE LS-TRY(1) TO LS-QX
         MOVE LS-TRY(2) TO LS-QY
         MOVE LS-TRY(3) TO LS-QZ
         CALL "ENTITY-MOVE" USING L-ROW LS-QX LS-QY LS-QZ LS-YAW LS-PITCH LS-GROUND
     END-IF
     GOBACK.
 END PROGRAM PST-PUSH-MOVE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-PUSH-ONE.
*> USING MV-RECORD (CTMOVING.cpy), tracker row: 8.1 steps 5.1 to 5.6 for one entity. An entity that the piston skips (the keys of Entity.getPistonPushReaction IGNORE_ENTITY, 5.2) is left alone.
*> MOVING-PUSH gives the direction and distance of the push and whether a slime block launches the entity: the component of the motion along the movement axis becomes 1 or -1 (a ground item has all
*> three components; of another entity only the vertical EN-VY is a motion). A retracting source piston then pushes an entity still in its cell back out of the cell (step 2 of MOVING-PUSH, 8.4).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CITEMS.
 01 WS-AX-STR              PIC X(6) VALUE "223311".
 01 WS-AX-TAB REDEFINES WS-AX-STR.
    05 WS-AX               PIC 9 OCCURS 6 TIMES.
 LOCAL-STORAGE SECTION.
 01 LS-KEY                 PIC X(48).
 01 LS-BARE                PIC X(48).
 01 LS-EBOX.
    05 LS-E                FLOAT-LONG OCCURS 6 TIMES.
 01 LS-TYPE                BINARY-LONG.
 01 LS-STEP                BINARY-LONG.
 01 LS-DIR                 BINARY-LONG.
 01 LS-PUSH                FLOAT-LONG.
 01 LS-SLIME               BINARY-LONG.
 01 LS-MA                  BINARY-LONG.
 01 LS-V                   FLOAT-LONG.
 LINKAGE SECTION.
 COPY CTMOVING.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING MV-RECORD L-ROW.
     MOVE EN-TYPE(L-ROW) TO LS-TYPE
     MOVE ET-KEY(LS-TYPE + 1) TO LS-KEY
     CALL "KEY-BARE" USING LS-KEY LS-BARE
     IF LS-BARE = "area_effect_cloud" OR LS-BARE = "interaction" OR LS-BARE = "ominous_item_spawner" OR LS-BARE = "marker"
             OR LS-BARE = "block_display" OR LS-BARE = "item_display" OR LS-BARE = "text_display"
         GOBACK
     END-IF
     CALL "PST-PUSH-BOX" USING L-ROW LS-EBOX
     MOVE 1 TO LS-STEP
     CALL "MOVING-PUSH" USING MV-RECORD LS-STEP LS-EBOX LS-DIR LS-PUSH LS-SLIME
     IF LS-SLIME = 1
         MOVE WS-AX(LS-DIR + 1) TO LS-MA
         COMPUTE LS-V = 2 * FUNCTION MOD(LS-DIR, 2) - 1
         EVALUATE TRUE
             WHEN LS-MA = 2
                 MOVE LS-V TO EN-VY(L-ROW)
             WHEN LS-MA = 1 AND EN-TYPE(L-ROW) = CR-LOOSE-ITEM
                 MOVE LS-V TO EN-VX(L-ROW)
             WHEN LS-MA = 3 AND EN-TYPE(L-ROW) = CR-LOOSE-ITEM
                 MOVE LS-V TO EN-VZ(L-ROW)
         END-EVALUATE
     END-IF
     IF LS-PUSH > 0
         CALL "PST-PUSH-MOVE" USING L-ROW LS-PUSH LS-DIR
         IF MV-EXTENDING = 0 AND MV-SOURCE = 1
             CALL "PST-PUSH-BOX" USING L-ROW LS-EBOX
             MOVE 2 TO LS-STEP
             CALL "MOVING-PUSH" USING MV-RECORD LS-STEP LS-EBOX LS-DIR LS-PUSH LS-SLIME
             IF LS-PUSH > 0
                 CALL "PST-PUSH-MOVE" USING L-ROW LS-PUSH LS-DIR
             END-IF
         END-IF
     END-IF
     GOBACK.
 END PROGRAM PST-PUSH-ONE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. PST-PUSH-ENTITIES RECURSIVE.
*> USING block entity index: moveCollidedEntities (8.1) for the moving block entity, before its progress rises by 0.5. The moving block record of the entity (CTMOVING.cpy) goes to PST-PUSH-ONE
*> for each entity of the level but players (spectators included, which the level does not offer to the piston); MOVING-PUSH leaves an entity outside the searched box alone.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY BESTATE.
 LOCAL-STORAGE SECTION.
 COPY CTMOVING.
 01 LS-ROW                 BINARY-LONG.
 01 LS-KIND-X              BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 01 L-INDEX                BINARY-LONG.
 PROCEDURE DIVISION USING L-INDEX.
     CALL "BE-MOVING-RECORD" USING L-INDEX LS-KIND-X MV-RECORD
     PERFORM VARYING LS-ROW FROM 1 BY 1 UNTIL LS-ROW > EN-COUNT
         IF EN-USED(LS-ROW) = 1 AND EN-DIM(LS-ROW) = MV-HANDLE AND EN-PLAYER(LS-ROW) = 0
             CALL "PST-PUSH-ONE" USING MV-RECORD LS-ROW
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM PST-PUSH-ENTITIES.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. BE-MOVING-RECORD.
*> USING block entity index, kind (BINARY-LONG: 1 moving piston, 2 shulker lid), MV-RECORD out (CTMOVING.cpy): the moving block record of the block entity: its level and cell, and of a moving
*> piston the moved state, the piston's facing, extending, source and the progress pair, of a lid the status, the progress pair and the open count (state and facing 0).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY BESTATE.
 LINKAGE SECTION.
 01 L-INDEX                BINARY-LONG.
 01 L-KIND                 BINARY-LONG.
 COPY CTMOVING.
 PROCEDURE DIVISION USING L-INDEX L-KIND MV-RECORD.
     INITIALIZE MV-RECORD
     MOVE L-KIND TO MV-KIND
     MOVE BE-DIM(L-INDEX) TO MV-HANDLE
     MOVE BE-X(L-INDEX) TO MV-X
     MOVE BE-Y(L-INDEX) TO MV-Y
     MOVE BE-Z(L-INDEX) TO MV-Z
     MOVE BE-PROGRESS(L-INDEX) TO MV-PROGRESS
     MOVE BE-PROGRESS-OLD(L-INDEX) TO MV-PROGRESS-OLD
     IF L-KIND = MV-KIND-PISTON
         MOVE BE-XI(L-INDEX, 1) TO MV-STATE
         MOVE BE-XI(L-INDEX, 2) TO MV-FACING
         MOVE BE-XI(L-INDEX, 3) TO MV-EXTENDING
         MOVE BE-XI(L-INDEX, 4) TO MV-SOURCE
     ELSE
         MOVE BE-STATUS(L-INDEX) TO MV-STATUS
         MOVE BE-OPEN-COUNT(L-INDEX) TO MV-OPEN-COUNT
     END-IF
     GOBACK.
 END PROGRAM BE-MOVING-RECORD.
