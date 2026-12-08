*> Acceptance test of CC-0224 and CC-0223 (docs/protocol/45-entity-nbt-9 sections 2, 2.4, 3.1 and 3.3, 38 section 9.1 item 7, 21 sections 6.3 and 6.4.5, 45-8 end_crystal,
*> 35-7 end spike crystal, 18 section 6.11.3). The End of a standard world keeps exactly one dragon: the fight records its dragon by UUID (dragon_uuid), and a dragon that comes
*> back with its chunk (a new network id, the same UUID) is the dragon of the fight again, after the player left the End and came back and after the world was saved and opened
*> again, twice each; the boss bar tracks it. The tower crystals come back as end crystals (not as a second copy beside a crystal of a chunk generated again), and an arrow that
*> destroys one leaves no crystal there that the dragon could be healed by (CC-0223). Needs the generated packs.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. ACC-CC0224-DRAGON-RELOAD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY TESTLIB.
 COPY CORESTATE.
 COPY COREAPI.
 COPY DIMENSIONS.
 COPY NETHERDIM.
 COPY ENDFIGHT.
 COPY DRAGSTATE.
 COPY FIGHTRT.
 COPY PROJSTATE.
 01 WS-SKIP                BINARY-LONG.
 01 WS-FOLDER              PIC X(64) VALUE "build/core-test-dragonreload".
 01 WS-FOLDER-Z            PIC X(64) VALUE Z"build/core-test-dragonreload".
 01 WS-CREATED             BINARY-LONG.
 01 WS-NAME-A              PIC X(16) VALUE "Alice".
 01 WS-LENGTH-A            BINARY-LONG VALUE 5.
 01 WS-ALICE               BINARY-LONG.
 01 WS-ROW-A               BINARY-LONG.
 01 WS-X                   BINARY-LONG.
 01 WS-Y                   BINARY-LONG.
 01 WS-Z                   BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-STATE               BINARY-LONG.
 01 WS-PORTAL              BINARY-LONG.
 01 WS-AIR                 BINARY-LONG VALUE 0.
 01 WS-P                   BINARY-LONG.
 01 WS-TOP                 BINARY-LONG.
 01 WS-A                   BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-TWO                 BINARY-LONG VALUE 2.
 01 WS-THREE               BINARY-LONG VALUE 3.
 01 WS-FIVE                BINARY-LONG VALUE 5.
 01 WS-TWENTY              BINARY-LONG VALUE 20.
 01 WS-FORTY               BINARY-LONG VALUE 40.
 01 WS-HUNDRED             BINARY-LONG VALUE 100.
 01 WS-FX                  FLOAT-LONG.
 01 WS-FY                  FLOAT-LONG.
 01 WS-FZ                  FLOAT-LONG.
 01 WS-WHEN                PIC X(48).
 01 WS-CASE                PIC X(240).
 01 WS-DRAGONS             BINARY-LONG.
 01 WS-ROW                 BINARY-LONG.
 01 WS-LINKED              BINARY-LONG.
 01 WS-FIGHT-UUID          PIC X(16).
 01 WS-FIGHT-INTS.
    05 WS-FIGHT-INT        BINARY-LONG OCCURS 4 TIMES.
 01 WS-CRYSTALS0           BINARY-LONG.
 01 WS-CRYSTALS            BINARY-LONG.
 01 WS-PLAIN               BINARY-LONG.
 01 WS-DOUBLES             BINARY-LONG.
 01 WS-C                   BINARY-LONG.
 01 WS-C-ID                BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-SX                  FLOAT-LONG.
 01 WS-SY                  FLOAT-LONG.
 01 WS-SZ                  FLOAT-LONG.
 01 WS-BEST                FLOAT-LONG.
 01 WS-D2                  FLOAT-LONG.
 01 WS-LEFT                BINARY-LONG.
 01 WS-HEALED-BY           BINARY-LONG.
 01 WS-ITEM-KEY            PIC X(48).
 PROCEDURE DIVISION.
     MOVE "N" TO TL-MODE
     CALL "PT-OPEN-IN" USING WS-SKIP WS-FOLDER
     IF WS-SKIP = 1
         MOVE "acceptance CC-0224 dragon reload: the generated packs are found (set CC_GENERATED_DIR to the folder that holds vanilla-data)" TO TL-CASE
         MOVE 1 TO TL-EXPECTED-N
         MOVE 0 TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         STOP RUN
     END-IF
*>   the settings the world is opened with again (PT-OPEN-IN opened it with the same), and the real End generator (the portal tests keep the placeholder island)
     CALL "PT-SETTINGS" USING WS-SKIP CORE-SETTINGS
     MOVE 0 TO ND-PLACEHOLDER
     MOVE "end_portal" TO WS-KEY
     CALL "PT-STATE" USING WS-KEY WS-PAIRS WS-PORTAL
     CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
     MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
*>   The podium column (0, 0): the podium centre is one below its surface.
     MOVE 0 TO WS-TOP
     MOVE 0 TO WS-X MOVE 0 TO WS-Z
     PERFORM VARYING WS-Y FROM 255 BY -1 UNTIL WS-Y < 0 OR WS-TOP > 0
         CALL "WORLD-GET-BLOCK" USING DIM-STANDARD-END WS-X WS-Y WS-Z WS-STATE
         IF WS-STATE NOT = 0
             COMPUTE WS-TOP = WS-Y + 1
         END-IF
     END-PERFORM
     COMPUTE WS-P = WS-TOP - 1
*>   Alice travels through an end portal block of the overworld and stands on the central island.
     MOVE 10 TO WS-X MOVE 100 TO WS-Y MOVE 10 TO WS-Z
     CALL "WORLD-SET-BLOCK" USING DIM-STANDARD-OVERWORLD WS-X WS-Y WS-Z WS-PORTAL
     MOVE 10.5 TO PL-X(WS-ROW-A)
     MOVE 100.0 TO PL-Y(WS-ROW-A)
     MOVE 10.5 TO PL-Z(WS-ROW-A)
     CALL "TEST-TICKS" USING WS-TWO
     MOVE "acceptance CC-0224 Given Alice travelled to the End of a standard world (row 5)" TO TL-CASE
     MOVE 5 TO TL-EXPECTED-N
     MOVE PL-DIM(WS-ROW-A) TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE 24.5 TO PL-X(WS-ROW-A)
     COMPUTE PL-Y(WS-ROW-A) = WS-P + 2
     MOVE 0.5 TO PL-Z(WS-ROW-A)
     CALL "CHUNKS-FOLLOW" USING WS-ALICE
     CALL "TEST-TICKS" USING WS-FORTY
     MOVE "a new End" TO WS-WHEN
     CALL "DR-CRYSTALS" USING WS-CRYSTALS0 WS-PLAIN WS-DOUBLES
     MOVE "acceptance CC-0224 Given the towers of the new End around Alice hold end crystals" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-CRYSTALS0 > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     PERFORM CHECK-WORLD

*>   Alice leaves the End (its chunks and their entities leave the table) and comes back, twice.
     PERFORM 2 TIMES
         PERFORM PIN-DRAGON
         MOVE DIM-STANDARD-OVERWORLD TO WS-A
         MOVE 10.5 TO WS-FX
         MOVE 101.0 TO WS-FY
         MOVE 10.5 TO WS-FZ
         CALL "DIM-SWITCH" USING WS-ROW-A WS-A WS-FX WS-FY WS-FZ
*>       she walks on in the overworld: her chunk cache center moves, and the End's chunks, far from every player of the End, are stored
         MOVE 42.5 TO PL-X(WS-ROW-A)
         CALL "CHUNKS-FOLLOW" USING WS-ALICE
         CALL "TEST-TICKS" USING WS-FIVE
         CALL "DR-COUNT" USING WS-DRAGONS
         MOVE "acceptance CC-0224 Given Alice left the End, its dragon left the entity table with its chunk" TO TL-CASE
         MOVE 0 TO TL-EXPECTED-N
         MOVE WS-DRAGONS TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         PERFORM RETURN-ALICE
         CALL "TEST-TICKS" USING WS-HUNDRED
         MOVE "Alice left and re-entered the End" TO WS-WHEN
         PERFORM CHECK-WORLD
     END-PERFORM

*>   The world is saved, left and opened again, twice; Alice joins in the End where she stood.
     PERFORM 2 TIMES
         PERFORM PIN-DRAGON
         CALL "CORE-SAVE"
         CALL "CORE-CONN-CLOSED" USING WS-ALICE
         CALL "CORE-WORLD-OPEN" USING WS-FOLDER-Z CORE-SETTINGS WS-CREATED
         CALL "TEST-JOIN" USING WS-NAME-A WS-LENGTH-A WS-ALICE
         MOVE CN-PLAYER(WS-ALICE) TO WS-ROW-A
         MOVE "acceptance CC-0224 Given the world was saved and opened again, Alice joins in the End (row 5)" TO TL-CASE
         MOVE 5 TO TL-EXPECTED-N
         MOVE PL-DIM(WS-ROW-A) TO TL-OBSERVED-N
         CALL "TEST-ASSERT" USING TESTLIB-ASSERT
         CALL "TEST-TICKS" USING WS-HUNDRED
         MOVE "the world was saved and opened again" TO WS-WHEN
         PERFORM CHECK-WORLD
     END-PERFORM

*>   CC-0223: Alice shoots the tower crystal nearest to her with a bow from three blocks (the cage bars in the way taken out), while the dragon is healed by it.
     MOVE 0 TO WS-C
     MOVE 1.0E+30 TO WS-BEST
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PJ-MAX
         IF PJ-ENT(WS-I) > 0 AND PJ-KIND(WS-I) = 16
             PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > EN-COUNT
                 IF EN-USED(WS-K) = 1 AND EN-ID(WS-K) = PJ-ENT(WS-I) AND EN-DIM(WS-K) = DIM-STANDARD-END
                     COMPUTE WS-D2 = (EN-X(WS-K) - PL-X(WS-ROW-A)) ** 2 + (EN-Z(WS-K) - PL-Z(WS-ROW-A)) ** 2
                     IF WS-D2 < WS-BEST
                         MOVE WS-D2 TO WS-BEST
                         MOVE WS-K TO WS-C
                     END-IF
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0223 Given a tower crystal of the reopened End near Alice is an end crystal of the fight's level" TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-C > 0
         MOVE 1 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     IF WS-C = 0
         STOP RUN
     END-IF
     MOVE EN-ID(WS-C) TO WS-C-ID
     MOVE EN-X(WS-C) TO WS-SX
     MOVE EN-Y(WS-C) TO WS-SY
     MOVE EN-Z(WS-C) TO WS-SZ
     COMPUTE WS-CX = FUNCTION INTEGER(WS-SX)
     COMPUTE WS-CY = FUNCTION INTEGER(WS-SY)
     COMPUTE WS-CZ = FUNCTION INTEGER(WS-SZ)
     PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I > 2
         COMPUTE WS-Y = WS-CY + WS-I
         COMPUTE WS-Z = WS-CZ - 2
         CALL "WORLD-SET-BLOCK" USING DIM-STANDARD-END WS-CX WS-Y WS-Z WS-AIR
         COMPUTE WS-Z = WS-CZ - 3
         CALL "WORLD-SET-BLOCK" USING DIM-STANDARD-END WS-CX WS-Y WS-Z WS-AIR
     END-PERFORM
     MOVE 1 TO PL-MODE(WS-ROW-A)
     COMPUTE PL-X(WS-ROW-A) = WS-CX + 0.5
     MOVE WS-SY TO PL-Y(WS-ROW-A)
     COMPUTE PL-Z(WS-ROW-A) = WS-CZ - 2.5
     MOVE 0 TO PL-YAW(WS-ROW-A) PL-PITCH(WS-ROW-A)
     CALL "CHUNKS-FOLLOW" USING WS-ALICE
     CALL "RT-CLEAR-SLOTS" USING WS-ROW-A
     MOVE "bow" TO WS-ITEM-KEY
     CALL "RT-GIVE1" USING WS-ROW-A WS-ITEM-KEY WS-ONE
     CALL "TEST-USE-ITEM" USING WS-ALICE
     PERFORM 20 TIMES
         PERFORM HEAL-FROM-CRYSTAL
         CALL "TEST-TICKS" USING WS-ONE
     END-PERFORM
     MOVE "acceptance CC-0223 Given the dragon beside the crystal is healed by it" TO TL-CASE
     MOVE WS-C-ID TO TL-EXPECTED-N
     MOVE DG-CRYSTAL TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "RT-RELEASE" USING WS-ALICE
*>   The arrow flies, hits and the crystal explodes; then 40 ticks with the dragon kept beside the place, its crystal scan running.
     MOVE 0 TO WS-HEALED-BY
     PERFORM 40 TIMES
         PERFORM KEEP-DRAGON-THERE
         CALL "TEST-TICKS" USING WS-ONE
         PERFORM CRYSTALS-AT-SPOT
         IF DG-CRYSTAL > 0
             PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > EN-COUNT
                 IF EN-USED(WS-K) = 1 AND EN-ID(WS-K) = DG-CRYSTAL
                     IF FUNCTION ABS(EN-X(WS-K) - WS-SX) < 1 AND FUNCTION ABS(EN-Z(WS-K) - WS-SZ) < 1
                         ADD 1 TO WS-HEALED-BY
                     END-IF
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
     MOVE "acceptance CC-0223 When Alice's arrow hits the crystal Then no end crystal is left where it stood (no crystal entity of any kind within a block)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-LEFT TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE "acceptance CC-0223 Then the dragon is no longer healed by a crystal at that place (ticks its nearest crystal stood there)" TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     MOVE WS-HEALED-BY TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     STOP RUN.

*> The dragon, the fight and the crystals after WS-WHEN.
 CHECK-WORLD.
     CALL "DR-COUNT" USING WS-DRAGONS
     MOVE SPACES TO WS-CASE
     STRING "acceptance CC-0224 When " DELIMITED BY SIZE WS-WHEN DELIMITED BY "  " " Then exactly one ender dragon exists" DELIMITED BY SIZE INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-DRAGONS TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "END-FIGHT-IO" USING WS-THREE END-FIGHT
     CALL "DRAGON-ROW" USING WS-ROW
     MOVE 0 TO WS-LINKED
     IF WS-ROW > 0 AND EF-HAS-UUID = 1 AND DG-FIGHT = 1
         PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 4
             MOVE EF-UUID(WS-K) TO WS-FIGHT-INT(WS-K)
         END-PERFORM
         CALL "ENTITY-UUID-BYTES" USING WS-FIGHT-INTS WS-FIGHT-UUID
         IF EN-UUID(WS-ROW) = WS-FIGHT-UUID
             MOVE 1 TO WS-LINKED
         END-IF
     END-IF
     MOVE SPACES TO WS-CASE
     STRING "acceptance CC-0224 When " DELIMITED BY SIZE WS-WHEN DELIMITED BY "  " " Then it is the fight's dragon (its UUID is the fight's dragon_uuid)" DELIMITED BY SIZE
         INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE 1 TO TL-EXPECTED-N
     MOVE WS-LINKED TO TL-OBSERVED-N
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     MOVE SPACES TO WS-CASE
     STRING "acceptance CC-0224 When " DELIMITED BY SIZE WS-WHEN DELIMITED BY "  " " Then the one boss bar is shown to Alice and tracks that dragon's health" DELIMITED BY SIZE
         INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE 111 TO TL-EXPECTED-N
     MOVE 0 TO TL-OBSERVED-N
     IF WS-ROW > 0
         IF FR-PROG = FUNCTION INTEGER(DG-HP * 1000 / 200)
             MOVE 1 TO TL-OBSERVED-N
         END-IF
     END-IF
     COMPUTE TL-OBSERVED-N = TL-OBSERVED-N + FR-BAR * 100 + FR-BAR-N * 10
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT
     CALL "DR-CRYSTALS" USING WS-CRYSTALS WS-PLAIN WS-DOUBLES
     MOVE SPACES TO WS-CASE
     STRING "acceptance CC-0224 When " DELIMITED BY SIZE WS-WHEN DELIMITED BY "  " " Then tower crystals stand, each an end crystal, none doubled" DELIMITED BY SIZE
         INTO WS-CASE
     MOVE WS-CASE TO TL-CASE
     MOVE 0 TO TL-EXPECTED-N
     COMPUTE TL-OBSERVED-N = WS-PLAIN * 100 + WS-DOUBLES
     IF WS-CRYSTALS = 0
         ADD 10000 TO TL-OBSERVED-N
     END-IF
     CALL "TEST-ASSERT" USING TESTLIB-ASSERT.

*> The dragon is kept over the podium before the End is left or saved, so it stays in the chunks round Alice (the core has no arena ticket).
 PIN-DRAGON.
     CALL "DRAGON-ROW" USING WS-ROW
     IF WS-ROW > 0
         MOVE 0.5 TO EN-X(WS-ROW)
         MOVE 128.0 TO EN-Y(WS-ROW)
         MOVE 0.5 TO EN-Z(WS-ROW)
     END-IF.

*> The dragon six blocks above the crystal, its health below the maximum: the nearest crystal is the one Alice aims at.
 HEAL-FROM-CRYSTAL.
     PERFORM KEEP-DRAGON-THERE
     MOVE 150 TO DG-HP
     MOVE WS-C-ID TO DG-CRYSTAL.

 KEEP-DRAGON-THERE.
     CALL "DRAGON-ROW" USING WS-ROW
     IF WS-ROW > 0
         MOVE WS-SX TO EN-X(WS-ROW)
         COMPUTE EN-Y(WS-ROW) = WS-SY + 6
         MOVE WS-SZ TO EN-Z(WS-ROW)
     END-IF.

*> WS-LEFT: the entities of type end_crystal within a block of the crystal's place.
 CRYSTALS-AT-SPOT.
     CALL "DR-CRYSTAL-TYPE" USING WS-A
     MOVE 0 TO WS-LEFT
     PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > EN-COUNT
         IF EN-USED(WS-K) = 1 AND EN-TYPE(WS-K) = WS-A AND EN-DIM(WS-K) = DIM-STANDARD-END
             IF FUNCTION ABS(EN-X(WS-K) - WS-SX) < 1 AND FUNCTION ABS(EN-Z(WS-K) - WS-SZ) < 1 AND FUNCTION ABS(EN-Y(WS-K) - WS-SY) < 1
                 ADD 1 TO WS-LEFT
             END-IF
         END-IF
     END-PERFORM.

*> Alice is in the End again, on the island's side.
 RETURN-ALICE.
     MOVE DIM-STANDARD-END TO WS-A
     MOVE 24.5 TO WS-FX
     COMPUTE WS-FY = WS-P + 2
     MOVE 0.5 TO WS-FZ
     CALL "DIM-SWITCH" USING WS-ROW-A WS-A WS-FX WS-FY WS-FZ.
 END PROGRAM ACC-CC0224-DRAGON-RELOAD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DR-COUNT.
*> USING count out: the entities of type minecraft:ender_dragon in the tracker.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-KEY                 PIC X(112) VALUE "minecraft:ender_dragon".
 01 WS-TYPE                BINARY-LONG.
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-COUNT                BINARY-LONG.
 PROCEDURE DIVISION USING L-COUNT.
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY WS-TYPE WS-ENTITY-ROW WS-STATUS
     MOVE 0 TO L-COUNT
     PERFORM VARYING WS-E FROM 1 BY 1 UNTIL WS-E > EN-COUNT
         IF EN-USED(WS-E) = 1 AND EN-TYPE(WS-E) = WS-TYPE
             ADD 1 TO L-COUNT
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM DR-COUNT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DR-CRYSTAL-TYPE.
*> USING type out: the entity type id of minecraft:end_crystal.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-KEY                 PIC X(112) VALUE "minecraft:end_crystal".
 01 WS-ENTITY-ROW          PIC X(66).
 01 WS-STATUS              BINARY-LONG.
 LINKAGE SECTION.
 01 L-TYPE                 BINARY-LONG.
 PROCEDURE DIVISION USING L-TYPE.
     CALL "CONTENT-ENTITY-BY-KEY" USING WS-KEY L-TYPE WS-ENTITY-ROW WS-STATUS
     GOBACK.
 END PROGRAM DR-CRYSTAL-TYPE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DR-CRYSTALS.
*> USING count out, plain out, doubles out: the entities of type minecraft:end_crystal in the End; those of them that are no end crystal of the core (no PJ kind 16 entry);
*> the pairs of them closer than a quarter block to each other.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROJSTATE.
 COPY DIMENSIONS.
 01 WS-TYPE                BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-F                   BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 LINKAGE SECTION.
 01 L-COUNT                BINARY-LONG.
 01 L-PLAIN                BINARY-LONG.
 01 L-DOUBLES              BINARY-LONG.
 PROCEDURE DIVISION USING L-COUNT L-PLAIN L-DOUBLES.
     CALL "DR-CRYSTAL-TYPE" USING WS-TYPE
     MOVE 0 TO L-COUNT L-PLAIN L-DOUBLES
     PERFORM VARYING WS-E FROM 1 BY 1 UNTIL WS-E > EN-COUNT
         IF EN-USED(WS-E) = 1 AND EN-TYPE(WS-E) = WS-TYPE AND EN-DIM(WS-E) = DIM-STANDARD-END
             ADD 1 TO L-COUNT
             CALL "PJ-FIND" USING EN-ID(WS-E) WS-SLOT
             IF WS-SLOT = 0
                 ADD 1 TO L-PLAIN
             ELSE
                 IF PJ-KIND(WS-SLOT) NOT = 16
                     ADD 1 TO L-PLAIN
                 END-IF
             END-IF
             PERFORM VARYING WS-F FROM 1 BY 1 UNTIL WS-F >= WS-E
                 IF EN-USED(WS-F) = 1 AND EN-TYPE(WS-F) = WS-TYPE AND EN-DIM(WS-F) = DIM-STANDARD-END
                     IF FUNCTION ABS(EN-X(WS-E) - EN-X(WS-F)) < 0.25 AND FUNCTION ABS(EN-Z(WS-E) - EN-Z(WS-F)) < 0.25
                             AND FUNCTION ABS(EN-Y(WS-E) - EN-Y(WS-F)) < 1
                         ADD 1 TO L-DOUBLES
                     END-IF
                 END-IF
             END-PERFORM
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM DR-CRYSTALS.

 COPY CORETEST.
 COPY PORTALTEST.
 COPY RANGEDTEST.
