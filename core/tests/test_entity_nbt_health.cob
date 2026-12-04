*> Implementation test of the health of a mob read from entity data (CC-0209; docs/protocol/45-entity-nbt-2-living-entity-mob-animal.md section 2.1, the Health row: an absent
*> Health is the entity's maximum health at the moment of loading). ENTITY-NBT-ONE (core/src/entity-data.cob) reads a compound {id, Pos} with and without a Health key: a shulker
*> without one has 30 (21 section 6.2: MAX_HEALTH 30), a zombie 20 (20 section 1: the attribute default), a witch 26 (20 section 11); a Health key keeps its value, 0 included. The
*> same through the worldgen entity channel (GENT-ADD-MOB, GENT-APPLY: the compound holds id and PersistenceRequired only): the shulker has 30 and is still there, with the same
*> entity id and health, after 60 ticks (a mob with health 0 is removed after 20, core/src/stdmobs.cob), and the chunk whose requests made it is marked changed. The same through /summon with an NBT argument that has no Health (the summoned mob and a passenger of its Passengers list), and through
*> the entity storage (ENTITY-NBT-WRITE writes Health always, 45-2 section 2.1, so a saved value is read back).
 IDENTIFICATION DIVISION.
 PROGRAM-ID. TEST-ENTITY-NBT-HEALTH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY CONTENT.
 COPY GENENT.
 COPY BRWORLD.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 65536.
 01 WS-NAME                PIC X(16) VALUE "Opal".
 01 WS-NAME-LENGTH         BINARY-LONG VALUE 4.
 01 WS-CONN                BINARY-LONG.
 01 WS-PLAYER              BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-CHUNK-ROW           BINARY-LONG.
 01 WS-KEPT                PIC X(32768).
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-ID                  PIC X(32).
 01 WS-ID-LENGTH           BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-I                   BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-PASS                BINARY-LONG.
 01 WS-WITH-HEALTH         BINARY-LONG.
 01 WS-HEALTH              FLOAT-SHORT.
 01 WS-OFFSET              BINARY-LONG VALUE 0.
 01 WS-K-ID                PIC X(2) VALUE "id".
 01 WS-K-ID-LENGTH         BINARY-LONG VALUE 2.
 01 WS-K-HEALTH            PIC X(6) VALUE "Health".
 01 WS-K-HEALTH-LENGTH     BINARY-LONG VALUE 6.
 01 WS-K-POS               PIC X(3) VALUE "Pos".
 01 WS-K-POS-LENGTH        BINARY-LONG VALUE 3.
 01 WS-T-DOUBLE            BINARY-LONG VALUE 6.
 01 WS-THREE               BINARY-LONG VALUE 3.
 01 WS-ELEMENT             BINARY-LONG VALUE -1.
 01 WS-FIRST-ID            BINARY-LONG.
 01 WS-ENTITY-ID           BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-START-TICK          BINARY-DOUBLE.
 01 WS-LINE                PIC X(768).
 01 WS-TEXT                PIC X(4096).
 01 WS-CX                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-OUTCOME             BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-CLOSE               BINARY-LONG.
 01 WS-RIDER-TYPE          BINARY-LONG.
 01 WS-ZOMBIE-ROW          BINARY-LONG.
 PROCEDURE DIVISION.
     CALL "TEST-SETTINGS" USING CORE-SETTINGS
     MOVE 2 TO CS-VIEW-DISTANCE
     CALL "TEST-OPEN-WORLD" USING CORE-SETTINGS
     CALL "TEST-STANDARD-TABLES"
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "TEST-JOIN-OP" USING WS-NAME WS-NAME-LENGTH WS-CONN
     MOVE 999999999 TO CN-KA-DEADLINE(WS-CONN)
     MOVE CN-PLAYER(WS-CONN) TO WS-PLAYER
     MOVE PL-DIM(WS-PLAYER) TO WS-DIM
     MOVE 2 TO BW-DIFFICULTY
     MOVE "N" TO TL-MODE

*>   ENTITY-NBT-ONE, no Health key: the type's maximum health
     MOVE "minecraft:shulker" TO WS-ID
     MOVE 0 TO WS-WITH-HEALTH
     PERFORM READ-ONE
     MOVE "test entity nbt health: a shulker read without a Health key has 30 (45-2 2.1, 21 6.2)" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH
     MOVE "minecraft:zombie" TO WS-ID
     PERFORM READ-ONE
     MOVE "test entity nbt health: a zombie read without a Health key has 20" TO TL-CASE
     MOVE 20 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH
     MOVE "minecraft:witch" TO WS-ID
     PERFORM READ-ONE
     MOVE "test entity nbt health: a witch read without a Health key has 26 (20 section 11)" TO TL-CASE
     MOVE 26 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH

*>   ENTITY-NBT-ONE, a Health key: that value
     MOVE "minecraft:shulker" TO WS-ID
     MOVE 1 TO WS-WITH-HEALTH
     MOVE 7 TO WS-HEALTH
     PERFORM READ-ONE
     MOVE "test entity nbt health: a shulker read with Health 7 has 7" TO TL-CASE
     MOVE 7 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH
     MOVE "minecraft:zombie" TO WS-ID
     MOVE 0 TO WS-HEALTH
     PERFORM READ-ONE
     MOVE "test entity nbt health: a zombie read with Health 0 has 0 (the key decides, not the value)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH

*>   the worldgen entity channel: the compound of GENT-ADD-MOB holds id and PersistenceRequired only
     MOVE 0 TO GEL-COUNT GEL-LOST GE-COUNT GE-LOST
     COMPUTE WS-X = FUNCTION INTEGER(PL-X(WS-PLAYER)) + 4.5
     MOVE PL-Y(WS-PLAYER) TO WS-Y
     COMPUTE WS-Z = FUNCTION INTEGER(PL-Z(WS-PLAYER)) + 8.5
     MOVE "minecraft:shulker" TO WS-ID
     CALL "GENT-ADD-MOB" USING WS-X WS-Y WS-Z WS-ID WS-ZERO
     MOVE GEN-ENT-LEVEL TO GEN-ENT
     MOVE 0 TO GEL-COUNT
     MOVE CW-NEXT-ENTITY-ID TO WS-FIRST-ID
     COMPUTE WS-CX = FUNCTION INTEGER(WS-X / 16)
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-Z / 16)
     CALL "WORLD-FIND" USING WS-DIM WS-CX WS-CZ WS-CHUNK-ROW
     MOVE 0 TO CK-CHANGED(WS-CHUNK-ROW)
     MOVE GEN-ENT TO WS-KEPT
     CALL "GENT-APPLY" USING WS-DIM WS-CHUNK-ROW
     MOVE "test entity nbt health: the chunk whose requests made a mob is marked changed (it is stored when released, not generated again)" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE CK-CHANGED(WS-CHUNK-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
*>   the same requests again make nothing (a mob stands there) and mark nothing
     MOVE 0 TO CK-CHANGED(WS-CHUNK-ROW)
     MOVE WS-KEPT TO GEN-ENT
     CALL "GENT-APPLY" USING WS-DIM WS-CHUNK-ROW
     MOVE "test entity nbt health: requests that make no entity leave the chunk unmarked" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE CK-CHANGED(WS-CHUNK-ROW) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0 AND EN-ID(WS-I) >= WS-FIRST-ID
             MOVE WS-I TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "test entity nbt health: a shulker of the worldgen entity channel was made" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test entity nbt health: the shulker of the worldgen entity channel has 30" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH
     MOVE EN-ID(WS-ROW) TO WS-ENTITY-ID
     MOVE CW-TICKS TO WS-START-TICK
     MOVE 1 TO WS-TICKS
     PERFORM UNTIL CW-TICKS >= WS-START-TICK + 60
         CALL "TEST-TICKS" USING WS-TICKS
         CALL "PB-RESET" USING PB-BUFFER
         CALL "TEST-DRAIN" USING WS-CONN PB-BUFFER WS-CLOSE
     END-PERFORM
     PERFORM FIND-BY-ID
     MOVE "test entity nbt health: 60 ticks later the shulker of the worldgen entity channel is still there" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-FOUND TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "test entity nbt health: and still has 30" TO TL-CASE
     MOVE 30 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH

*>   /summon with an NBT argument that has no Health (16 section 5.8: the entity loader)
     MOVE "minecraft:zombie" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE CW-NEXT-ENTITY-ID TO WS-FIRST-ID
     MOVE "summon minecraft:zombie ~2 ~ ~2 {PersistenceRequired:1b}" TO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0 AND EN-ID(WS-I) >= WS-FIRST-ID AND EN-TYPE(WS-I) = WS-TYPE
             MOVE WS-I TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "test entity nbt health: a zombie summoned with an NBT argument that has no Health has 20" TO TL-CASE
     MOVE 20 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH

*>   a passenger of the summoned mob's Passengers list is read by the same loader (45-1 section 7.3): the skeleton has 20 (20 section 5: max health 20)
     MOVE "minecraft:skeleton" TO WS-KEY
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-RIDER-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE CW-NEXT-ENTITY-ID TO WS-FIRST-ID
     MOVE "summon minecraft:spider ~4 ~ ~2 {Passengers:[{id:'minecraft:skeleton'}]}" TO WS-LINE
     CALL "TEST-RUN" USING WS-CONN WS-LINE WS-TEXT
     MOVE WS-ROW TO WS-ZOMBIE-ROW
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0 AND EN-ID(WS-I) >= WS-FIRST-ID AND EN-TYPE(WS-I) = WS-RIDER-TYPE
             MOVE WS-I TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "test entity nbt health: the skeleton of a summoned spider's Passengers list, without a Health key, has 20" TO TL-CASE
     MOVE 20 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH
     MOVE WS-ZOMBIE-ROW TO WS-ROW

*>   the entity storage: Health is written always and read back
     MOVE 0 TO WS-FOUND
     IF WS-ROW > 0
         MOVE 11 TO EN-HEALTH(WS-ROW)
         COMPUTE WS-CX = FUNCTION INTEGER(EN-X(WS-ROW) / 16)
         COMPUTE WS-CZ = FUNCTION INTEGER(EN-Z(WS-ROW) / 16)
         CALL "PB-RESET" USING PB-BUFFER
         CALL "ENTITY-NBT-WRITE" USING WS-DIM WS-CX WS-CZ PB-BUFFER
         PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
             IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0
                 CALL "ENTITY-REMOVE" USING WS-I
             END-IF
         END-PERFORM
         MOVE 0 TO PB-POS
         CALL "ENTITY-NBT-READ" USING WS-DIM PB-BUFFER WS-OUTCOME
     END-IF
     MOVE 0 TO WS-ROW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-PLAYER(WS-I) = 0 AND EN-TYPE(WS-I) = WS-TYPE
             MOVE WS-I TO WS-ROW
         END-IF
     END-PERFORM
     MOVE "test entity nbt health: a zombie saved with health 11 is read back from the entity storage with 11" TO TL-CASE
     MOVE 11 TO TL-EXPECTED-N
     PERFORM ASSERT-HEALTH
     STOP RUN.

*> The compound {id: WS-ID, Health: WS-HEALTH (when WS-WITH-HEALTH is 1), Pos: a place of its own near the player} is read by ENTITY-NBT-ONE; WS-ROW is the row it made.
 READ-ONE.
     ADD 2 TO WS-OFFSET
     COMPUTE WS-X = FUNCTION INTEGER(PL-X(WS-PLAYER)) + WS-OFFSET + 0.5
     MOVE PL-Y(WS-PLAYER) TO WS-Y
     COMPUTE WS-Z = FUNCTION INTEGER(PL-Z(WS-PLAYER)) + 4.5
     COMPUTE WS-ID-LENGTH = FUNCTION LENGTH(FUNCTION TRIM(WS-ID))
     CALL "PB-RESET" USING PB-BUFFER
     CALL "NBT-WRITE-STRING" USING PB-BUFFER WS-K-ID WS-K-ID-LENGTH WS-ID WS-ID-LENGTH
     IF WS-WITH-HEALTH = 1
         CALL "NBT-WRITE-FLOAT" USING PB-BUFFER WS-K-HEALTH WS-K-HEALTH-LENGTH WS-HEALTH
     END-IF
     CALL "NBT-WRITE-LIST-BEGIN" USING PB-BUFFER WS-K-POS WS-K-POS-LENGTH WS-T-DOUBLE WS-THREE
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WS-K-POS WS-ELEMENT WS-X
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WS-K-POS WS-ELEMENT WS-Y
     CALL "NBT-WRITE-DOUBLE" USING PB-BUFFER WS-K-POS WS-ELEMENT WS-Z
     CALL "NBT-WRITE-COMPOUND-END" USING PB-BUFFER
     MOVE 0 TO PB-POS
     MOVE 0 TO WS-ROW
     CALL "ENTITY-NBT-ONE" USING WS-DIM PB-BUFFER WS-ROW WS-PASS.

*> TL-CASE and TL-EXPECTED-N are set: the health of row WS-ROW (-1 when there is no row).
 ASSERT-HEALTH.
     MOVE -1 TO TL-OBSERVED-N
     IF WS-ROW > 0
         MOVE EN-HEALTH(WS-ROW) TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> WS-FOUND 1 and WS-ROW the row of the entity with id WS-ENTITY-ID, else 0 and 0.
 FIND-BY-ID.
     MOVE 0 TO WS-FOUND WS-ROW
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > EN-COUNT
         IF EN-USED(WS-I) = 1 AND EN-ID(WS-I) = WS-ENTITY-ID
             MOVE 1 TO WS-FOUND
             MOVE WS-I TO WS-ROW
         END-IF
     END-PERFORM.
 END PROGRAM TEST-ENTITY-NBT-HEALTH.

 COPY CORETEST.
 COPY CMDTEST.
