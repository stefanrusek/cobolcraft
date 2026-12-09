*> The end crystal (docs/protocol/21 section 6.3, 44 part 9 section 11.1; lane 002-lane-mobsb6, T9013), PJ-KIND 16: PJ-I1 show bottom (1 default), PJ-I2 permanently invulnerable. The row has EN-HEALTH 1.
*>   CRYSTAL-SPAWN USING dim, x, y, z (FLOAT-LONG, the bottom centre), show bottom, row out
*>   CRYSTAL-FIRE USING row, dragon fight level (0 or 1): in a dragon fight level a fire block is set in the crystal's cell when it holds air
*>   CRYSTAL-HURT USING row, attacker is the dragon, damage is an explosion, attacker player row, done out: ignored when the dragon hits it or it is invulnerable; otherwise the crystal is removed and, unless
*>     the damage already is an explosion, explodes with power 6.0 (blocks are destroyed)
*>   CRYSTAL-BLASTED USING row (an end crystal row): the hurt by an explosion's damage (EXPLODE-RUN, CC-0226; 21 section 6.3 with 20 section 6.2): ignored when it is
*>     permanently invulnerable, otherwise the crystal is removed without an explosion of its own (the damage already is one, so blasts do not chain), then the dragon's
*>     crystal-destroyed hook with no destroyer (the nearest player; the explosion's attacker is not known here, attribution stays a gap). Its own program, not CRYSTAL-HURT:
*>     CRYSTAL-HURT calls EXPLODE-RUN, and a program that is not RECURSIVE cannot be entered again.
*>   CRYSTAL-PLACE USING player row, clicked x, y, z (BINARY-LONG), placed out: EndCrystalItem.useOn (11.1): obsidian or bedrock below, air above, the 2 high cell free of solid blocks; one item is used
*>   CRYSTAL-DATA-BUILD USING entity id, show bottom, PB-BUFFER: Set Entity Data 0x65 with the one entry 9 (DATA_SHOW_BOTTOM, BOOLEAN; 21 Appendix A), sent to a viewer after Add Entity when
*>     the flag is off (ENTITY-EXTRA-NEEDED / ENTITY-EXTRA-DATA, entity-extra.cob; CC-0196)
*>   CRYSTAL-ROW-IS USING tracker row (0 allowed), is a crystal out (1 or 0)
*>   CRYSTAL-ON-PATH USING arrow row, x, y, z (FLOAT-LONG, the sample point), crystal row out (0 none): the crystal an arrow or a thrown trident hits there (CC-0221). The crystal is
*>     pickable (61 section 4) and so passes the projectile base rule (44 part 8 section 6.1): its box, inflated by the arrow's margin max(0, min(0.3, (tick - 2) / 20)) (7.3), holds
*>     the point; a crystal whose real box holds the arrow's start of the tick is not hit (getManyEntityHitResult with "include an entity whose box contains the start" false);
*>     a trident that has dealt its damage hits nothing.
*>   CRYSTAL-NBT-WRITE USING row, PB-BUFFER: the crystal's own key ShowBottom (45-8 end_crystal: a Byte, always written; beam_target is left out, the core has no beam target) when the row is
*>     an end crystal; a saved crystal comes back as an end crystal through the entity loader (ENTITY-NBT-ONE, CRYSTAL-SPAWN with its ShowBottom; CC-0223).
*> Gaps: the crystal tick (nothing calls CRYSTAL-FIRE: whether the level has a dragon fight is the End dimension, the call is not wired into the tick), the beam target (metadata 8, healing the dragon),
*> EnderDragonFight.onCrystalDestroyed and the dragon fight respawn (tryRespawn) which need the dragon (T9014 PARTIAL), entity collision of the placement box, the attacker attribution of the
*> explosion, creative attackers, the metadata 8, and the respawn pillars' permanent invulnerability is only the flag.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-SPAWN.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROJSTATE.
 01 WS-KEY                 PIC X(112) VALUE "minecraft:end_crystal".
 01 WS-KIND                BINARY-LONG VALUE 16.
 01 WS-ZERO                FLOAT-LONG VALUE 0.
 01 WS-ZERO2               FLOAT-LONG VALUE 0.
 01 WS-ZERO3               FLOAT-LONG VALUE 0.
 01 WS-NONE                BINARY-LONG VALUE 0.
 01 WS-SLOT                BINARY-LONG.
 01 WS-INDEX-9             BINARY-LONG VALUE 9.
 01 WS-BOOLEAN             BINARY-LONG VALUE 8.
 LINKAGE SECTION.
 01 L-DIM                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-BOTTOM               BINARY-LONG.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-DIM L-X L-Y L-Z L-BOTTOM L-ROW.
     CALL "THROWN-SPAWN" USING WS-KIND WS-KEY L-DIM L-X L-Y L-Z WS-ZERO WS-ZERO2 WS-ZERO3 WS-NONE L-ROW
     IF L-ROW > 0
         MOVE 1 TO EN-HEALTH(L-ROW)
         CALL "PJ-FIND" USING EN-ID(L-ROW) WS-SLOT
         MOVE L-BOTTOM TO PJ-I1(WS-SLOT)
*>       The viewers the row got when it was tracked have Add Entity only: a crystal without the base tells them entry 9 false (CC-0196).
         IF L-BOTTOM = 0
             CALL "AQUA-META-SEND" USING L-ROW WS-INDEX-9 WS-BOOLEAN WS-NONE
         END-IF
     END-IF
     GOBACK.
 END PROGRAM CRYSTAL-SPAWN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-FIRE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-KEY                 PIC X(112) VALUE "fire".
 01 WS-PAIRS               PIC X(160) VALUE SPACES.
 01 WS-FIRE                BINARY-LONG.
 01 WS-CX                  BINARY-LONG.
 01 WS-CY                  BINARY-LONG.
 01 WS-CZ                  BINARY-LONG.
 01 WS-STATE               BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-FIGHT                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-FIGHT.
     IF L-FIGHT = 1
         COMPUTE WS-CX = FUNCTION INTEGER(EN-X(L-ROW))
         COMPUTE WS-CY = FUNCTION INTEGER(EN-Y(L-ROW))
         COMPUTE WS-CZ = FUNCTION INTEGER(EN-Z(L-ROW))
         CALL "WORLD-GET-BLOCK" USING EN-DIM(L-ROW) WS-CX WS-CY WS-CZ WS-STATE
         IF WS-STATE = 0
             CALL "BLOCKS-STATE-OF" USING WS-KEY WS-PAIRS WS-FIRE
             CALL "BLOCK-CHANGE" USING EN-DIM(L-ROW) WS-CX WS-CY WS-CZ WS-FIRE
         END-IF
     END-IF
     GOBACK.
 END PROGRAM CRYSTAL-FIRE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-HURT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-NO-FIRE             BINARY-LONG VALUE 0.
 01 WS-NO-SOURCE           BINARY-LONG VALUE 0.
 COPY CORESTATE.
 COPY PROJSTATE.
 01 WS-SLOT                BINARY-LONG.
 01 WS-DIM                 BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-POWER               FLOAT-LONG VALUE 6.0.
 01 WS-DESTROY             BINARY-LONG VALUE 1.
 01 WS-ATTACKER            BINARY-LONG VALUE 0.
 01 WS-ID                  BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-DRAGON               BINARY-LONG.
 01 L-EXPLOSION            BINARY-LONG.
 01 L-PLAYER               BINARY-LONG.
 01 L-DONE                 BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-DRAGON L-EXPLOSION L-PLAYER L-DONE.
     MOVE 0 TO L-DONE
     CALL "PJ-FIND" USING EN-ID(L-ROW) WS-SLOT
     IF WS-SLOT = 0 OR PJ-I2(WS-SLOT) = 1 OR L-DRAGON = 1
         GOBACK
     END-IF
     MOVE 1 TO L-DONE
     MOVE EN-DIM(L-ROW) TO WS-DIM
     MOVE EN-X(L-ROW) TO WS-X
     MOVE EN-Y(L-ROW) TO WS-Y
     MOVE EN-Z(L-ROW) TO WS-Z
     MOVE L-PLAYER TO WS-ATTACKER
     MOVE EN-ID(L-ROW) TO WS-ID
     CALL "PJ-DROP" USING L-ROW
     IF L-EXPLOSION = 0
*>       the explosion's source is a tracker row (an entity it leaves out); the attacker is a player row, so it is not passed (attribution is a gap; CC-0223)
         CALL "EXPLODE-RUN" USING WS-DIM WS-X WS-Y WS-Z WS-POWER WS-DESTROY WS-NO-SOURCE WS-NO-FIRE
     END-IF
     CALL "DRAGON-CRYSTAL-DESTROYED" USING WS-ID WS-ATTACKER WS-X WS-Y WS-Z
     GOBACK.
 END PROGRAM CRYSTAL-HURT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-BLASTED.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROJSTATE.
 01 WS-SLOT                BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-ATTACKER            BINARY-LONG VALUE 0.
 01 WS-ID                  BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "PJ-FIND" USING EN-ID(L-ROW) WS-SLOT
     IF PJ-I2(WS-SLOT) = 1
         GOBACK
     END-IF
     MOVE EN-X(L-ROW) TO WS-X
     MOVE EN-Y(L-ROW) TO WS-Y
     MOVE EN-Z(L-ROW) TO WS-Z
     MOVE EN-ID(L-ROW) TO WS-ID
     CALL "PJ-DROP" USING L-ROW
     CALL "DRAGON-CRYSTAL-DESTROYED" USING WS-ID WS-ATTACKER WS-X WS-Y WS-Z
     GOBACK.
 END PROGRAM CRYSTAL-BLASTED.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-PLACE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CBLOCKS.
 01 WS-STATE               BINARY-LONG.
 01 WS-PATH                PIC X(48).
 01 WS-Y1                  BINARY-LONG.
 01 WS-Y2                  BINARY-LONG.
 01 WS-S1                  BINARY-LONG.
 01 WS-S2                  BINARY-LONG.
 01 WS-SOLID               BINARY-LONG.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 01 WS-NO                  BINARY-LONG VALUE 0.
 01 WS-ROW                 BINARY-LONG.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 01 L-X                    BINARY-LONG.
 01 L-Y                    BINARY-LONG.
 01 L-Z                    BINARY-LONG.
 01 L-PLACED               BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER L-X L-Y L-Z L-PLACED.
     MOVE 0 TO L-PLACED
     CALL "WORLD-GET-BLOCK" USING PL-DIM(L-PLAYER) L-X L-Y L-Z WS-STATE
     MOVE CB-KEY(CB-S-BLOCK(WS-STATE + 1) + 1) TO WS-PATH
     IF WS-PATH NOT = "obsidian" AND WS-PATH NOT = "bedrock"
         GOBACK
     END-IF
     COMPUTE WS-Y1 = L-Y + 1
     COMPUTE WS-Y2 = L-Y + 2
     CALL "WORLD-GET-BLOCK" USING PL-DIM(L-PLAYER) L-X WS-Y1 L-Z WS-S1
     CALL "WORLD-GET-BLOCK" USING PL-DIM(L-PLAYER) L-X WS-Y2 L-Z WS-S2
     IF WS-S1 NOT = 0
         GOBACK
     END-IF
     CALL "GI-SOLID-CELL" USING PL-DIM(L-PLAYER) L-X WS-Y2 L-Z WS-SOLID
     IF WS-SOLID = 1
         GOBACK
     END-IF
     COMPUTE WS-X = L-X + 0.5
     MOVE WS-Y1 TO WS-Y
     COMPUTE WS-Z = L-Z + 0.5
     CALL "CRYSTAL-SPAWN" USING PL-DIM(L-PLAYER) WS-X WS-Y WS-Z WS-NO WS-ROW
     IF WS-ROW > 0
         CALL "MOB-TAKE" USING L-PLAYER
         MOVE 1 TO L-PLACED
         CALL "FIGHT-RESPAWN-TRY" USING PL-DIM(L-PLAYER)
     END-IF
     GOBACK.
 END PROGRAM CRYSTAL-PLACE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-DATA-BUILD.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY PROTO REPLACING LEADING ==PB-== BY ==MD-==.
 01 WS-PACKET-ID           BINARY-LONG VALUE 101.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-ENTITY-ID            BINARY-LONG.
 01 L-BOTTOM               BINARY-LONG.
 PROCEDURE DIVISION USING L-ENTITY-ID L-BOTTOM PB-BUFFER.
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ENTITY-ID
     INITIALIZE MD-METADATA-ENTRY
     MOVE 9 TO MD-MD-INDEX
     MOVE MD-MDS-BOOLEAN TO MD-MD-SERIALIZER
     MOVE L-BOTTOM TO MD-MD-INT
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER MD-METADATA-ENTRY
     MOVE MD-MD-END TO MD-MD-INDEX
     CALL "PB-PUT-ENTITY-METADATA" USING PB-BUFFER MD-METADATA-ENTRY
     GOBACK.
 END PROGRAM CRYSTAL-DATA-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-ROW-IS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROJSTATE.
 01 WS-SLOT                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-IS                   BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-IS.
     MOVE 0 TO L-IS
     IF L-ROW > 0
         CALL "PJ-FIND" USING EN-ID(L-ROW) WS-SLOT
         IF WS-SLOT > 0
             IF PJ-KIND(WS-SLOT) = 16
                 MOVE 1 TO L-IS
             END-IF
         END-IF
     END-IF
     GOBACK.
 END PROGRAM CRYSTAL-ROW-IS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-ON-PATH.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CITEMS.
 COPY PROJSTATE.
 01 WS-MARGIN              FLOAT-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-W                   FLOAT-LONG.
 01 WS-H                   FLOAT-LONG.
 01 WS-INSIDE              BINARY-LONG.
 LINKAGE SECTION.
 01 L-ARROW                BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Y                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 01 L-CRYSTAL              BINARY-LONG.
 PROCEDURE DIVISION USING L-ARROW L-X L-Y L-Z L-CRYSTAL.
     MOVE 0 TO L-CRYSTAL
     IF EN-IS-TRIDENT(L-ARROW) = 1 AND EN-TR-DEALT(L-ARROW) = 1
         GOBACK
     END-IF
     COMPUTE WS-MARGIN = FUNCTION MAX(0, FUNCTION MIN(0.3, (EN-COOLDOWN(L-ARROW) - 2) / 20))
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PJ-MAX OR L-CRYSTAL > 0
         IF PJ-ENT(WS-I) > 0 AND PJ-KIND(WS-I) = 16
             MOVE 0 TO WS-E
             PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > EN-COUNT OR WS-E > 0
                 IF EN-USED(WS-K) = 1 AND EN-ID(WS-K) = PJ-ENT(WS-I) AND EN-DIM(WS-K) = EN-DIM(L-ARROW)
                     MOVE WS-K TO WS-E
                 END-IF
             END-PERFORM
             IF WS-E > 0
                 COMPUTE WS-W = ET-WIDTH-MILLI(EN-TYPE(WS-E) + 1) / 2000
                 COMPUTE WS-H = ET-HEIGHT-MILLI(EN-TYPE(WS-E) + 1) / 1000
                 MOVE 0 TO WS-INSIDE
                 IF FUNCTION ABS(EN-X(L-ARROW) - EN-X(WS-E)) < WS-W AND FUNCTION ABS(EN-Z(L-ARROW) - EN-Z(WS-E)) < WS-W
                         AND EN-Y(L-ARROW) > EN-Y(WS-E) AND EN-Y(L-ARROW) < EN-Y(WS-E) + WS-H
                     MOVE 1 TO WS-INSIDE
                 END-IF
                 IF WS-INSIDE = 0 AND FUNCTION ABS(L-X - EN-X(WS-E)) <= WS-W + WS-MARGIN AND FUNCTION ABS(L-Z - EN-Z(WS-E)) <= WS-W + WS-MARGIN
                         AND L-Y >= EN-Y(WS-E) - WS-MARGIN AND L-Y <= EN-Y(WS-E) + WS-H + WS-MARGIN
                     MOVE WS-E TO L-CRYSTAL
                 END-IF
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM CRYSTAL-ON-PATH.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRYSTAL-NBT-WRITE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROJSTATE.
 01 WN                     PIC X(32).
 01 WL                     BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 COPY PROTO.
 PROCEDURE DIVISION USING L-ROW PB-BUFFER.
     CALL "PJ-FIND" USING EN-ID(L-ROW) WS-SLOT
     IF WS-SLOT = 0
         GOBACK
     END-IF
     IF PJ-KIND(WS-SLOT) = 16
         MOVE "ShowBottom" TO WN MOVE 10 TO WL
         CALL "NBT-WRITE-BYTE" USING PB-BUFFER WN WL PJ-I1(WS-SLOT)
     END-IF
     GOBACK.
 END PROGRAM CRYSTAL-NBT-WRITE.
