*> Health, damage, death and respawn (US7; standin-content §10; data-model §6;
*> docs/protocol/09-cobolcraft-profile.md §3.3 Health rows, §3.2 row 0x7C death message; 05a, 05b,
*> 05c).
*>
*> Health is kept in PL-HEALTH (0 to 20, 17 section 4.10). Only survival players are hurt: a player in
*> creative takes no damage from any cause and keeps the health it had (US7-6, US7 edge case), and
*> only survival players are sent Set Health.
*>
*> Damage (HEALTH-DAMAGE, 17 section 4.7): an alive survival player is hurt by a hit when its
*> invulnerable time (PL-HURT-COOLDOWN) is at most 10: it loses the amount (never below 0), lastHurt
*> (PL-LAST-HURT) is the amount and the time becomes 20; the player and every player that has its
*> entity are sent Damage Event (the cause's damage type, §10.3; source ids = attacker entity id +
*> 1, or 0 without an attacker) and Hurt Animation. While the time is above 10 a hit of at most
*> lastHurt is ignored and a stronger one loses only the excess (no events, no new window). Every
*> accepted hit adds the damage type's exhaustion (RULES.cpy) and the player is sent Set Health. At
*> 0 the player dies (HEALTH-DIE). Fall damage is applied by MOVE-PLAYER (core/src/movement.cob).
*>
*> Attack (HEALTH-ATTACK, 05c 0x01, §10.4): from an alive attacker, on an alive player of the same
*> dimension (not the attacker) or a mob of that dimension, whose collision box is within 4.0
*> blocks of the attacker's eye point (feet + (0, 1.6, 0)) at its nearest point; it does the held
*> item's attack damage (ITEMS.cpy IT-ATTACK, the bare hand 1), to a player only when
*> `player-combat` is on. A ground item, an unknown entity or a target out of reach is not hit.
*>
*> Mob damage (HEALTH-MOB-DAMAGE, 17 section 4.7, US9-4, §14.6): a mob takes the same hurt window
*> (EN-HURT, EN-LAST-HURT) as a player; on a fresh hit it loses the amount (never below 0); its viewers are sent Damage Event (the
*> cause's damage type: player_attack for a player's hit, hail for hail; source id = attacker entity
*> id + 1, or 0 without an attacker) and Hurt Animation; a mob that can flee (MOBS.cpy MB-FLEE-MILLI
*> above 0: the sodgrazer) flees from an attacker for 40 ticks (§12.3); at 0 health it is defeated
*> (MOB-DEFEAT, core/src/mobs.cob).
*>
*> Recovery (HEALTH-TICK, step 4 of §9.5): every tick the hurt window of each alive player
*> decreases, then the hunger rules run (HUNGER-TICK, core/src/hunger.cob: eating, the FoodData tick
*> with natural regeneration and starvation, 17 section 4.9); last, hail (WEATHER-HAIL-PLAYER,
*> core/src/weather.cob, §14.6). A hit adds 0.1 exhaustion to the attacker (17 section 4.9).
*>
*> Death (HEALTH-DIE, §10.6): the player is dead (PS-DEAD, PL-DEATH-CAUSE); a survival break in
*> progress ends, eating stops and the sprinting flag and starvation count are cleared; the player is sent Player Combat Kill and every player in play, in any dimension,
*> System Chat with the death message (§10.7, a `translate` component with literal arguments);
*> every non-empty inventory slot s (ascending) becomes a ground item of its whole stack at the feet
*> + (0, 0.5, 0) with motion (((s mod 6) x 2 - 5) x 0.02, 0.2, (((s div 6) mod 6) x 2 - 5) x 0.02)
*> and pickup delay 30, and the emptied inventory is sent (Container Set Content). The dimension,
*> position and game mode stay as they are until respawn. A player who left while dead is dead again
*> on the next join and is sent Player Combat Kill after the join sequence (HEALTH-DEATH-SCREEN,
*> core/src/players.cob keeps the death).
*>
*> Respawn (HEALTH-RESPAWN, Client Command 0x0C action 0 from a dead player): health 20, food 20,
*> saturation 5.0, exhaustion 0, every counter 0, the world spawn point and yaw in cobolcraft:main; game mode, held
*> slot and inventory unchanged. The player is sent Respawn (data to keep 0x00), Player Abilities and
*> the arrival part of the join sequence (PLAY-ARRIVE); its entity moves to the spawn point for the
*> others and the player is sent the entities it now sees.
*>
*> Entry points:
*>   HEALTH-DAMAGE USING player row, amount, cause (RULES.cpy CAUSE-*), attacker entity id (0 none),
*>     attacker player row (0 none)                       (BINARY-LONG each)
*>   HEALTH-DIE USING player row, cause, attacker player row (0 none)
*>   HEALTH-ATTACK USING connection id, PLAY-SERVERBOUND  Attack
*>   HEALTH-SONIC-BOOM USING player row, amount, warden tracker row, result out                  the warden's sonic boom on a player
*>   HEALTH-MAGIC-HIT USING player row, amount, owner mob tracker row (0 none), result out    an evoker fang's bite on a player (magic / indirect_magic)
*>   HEALTH-MOB-DAMAGE USING mob tracker row, amount, cause, attacker player row (0 none)
*>     (BINARY-LONG each)
*>   HEALTH-RESPAWN USING connection id, PLAY-SERVERBOUND Client Command
*>   HEALTH-TICK                                          the per-tick rules (CORE-TICK)
*>   HEALTH-SEND USING player row                         Set Health to the player
*>   HEALTH-DEATH-SCREEN USING player row                 Player Combat Kill of its death
*>   HEALTH-VIEWERS-SEND USING entity row, PB-BUFFER      to every player that has the entity
*> Builders (append id + body to the caller's PB-BUFFER; DEATH-TEXT-BUILD fills a PB-TEXT):
*>   SET-HEALTH-BUILD USING health (FLOAT-SHORT), food (BINARY-LONG), saturation (FLOAT-SHORT), PB-BUFFER
*>   DAMAGE-EVENT-BUILD USING entity id, damage type, source id, PB-BUFFER
*>   HURT-ANIMATION-BUILD USING entity id, PB-BUFFER
*>   COMBAT-KILL-BUILD USING entity id, PB-TEXT, PB-BUFFER
*>   DEATH-TEXT-BUILD USING cause, victim name (PIC X(16)), length, attacker name, length, PB-TEXT

 IDENTIFICATION DIVISION.
 PROGRAM-ID. SET-HEALTH-BUILD.
*> USING health (FLOAT-SHORT), food (BINARY-LONG), saturation (FLOAT-SHORT), PB-BUFFER: Set Health
*> 0x6A (05b; 09 §3.3): Float health, VarInt food, Float saturation.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-PACKET-ID           BINARY-LONG VALUE 106.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-HEALTH               FLOAT-SHORT.
 01 L-FOOD                 BINARY-LONG.
 01 L-SATURATION           FLOAT-SHORT.
 PROCEDURE DIVISION USING L-HEALTH L-FOOD L-SATURATION PB-BUFFER.
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-FLOAT" USING PB-BUFFER L-HEALTH
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-FOOD
     CALL "PB-PUT-FLOAT" USING PB-BUFFER L-SATURATION
     GOBACK.
 END PROGRAM SET-HEALTH-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DAMAGE-EVENT-BUILD.
*> USING entity id, damage type id, source id (BINARY-LONG), PB-BUFFER: Damage Event 0x19 (05a;
*> 09 §3.3): entity id, damage type, source cause id and source direct id (both the source id),
*> source position absent.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-PACKET-ID           BINARY-LONG VALUE 25.
 01 WS-ABSENT              BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-ENTITY-ID            BINARY-LONG.
 01 L-TYPE                 BINARY-LONG.
 01 L-SOURCE               BINARY-LONG.
 PROCEDURE DIVISION USING L-ENTITY-ID L-TYPE L-SOURCE PB-BUFFER.
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ENTITY-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-TYPE
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-SOURCE
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-SOURCE
     CALL "PB-PUT-BOOL" USING PB-BUFFER WS-ABSENT
     GOBACK.
 END PROGRAM DAMAGE-EVENT-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HURT-ANIMATION-BUILD.
*> USING entity id (BINARY-LONG), PB-BUFFER: Hurt Animation 0x2B (05a; 09 §3.3): entity id, yaw 0.0.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-PACKET-ID           BINARY-LONG VALUE 43.
 01 WS-YAW                 FLOAT-SHORT VALUE 0.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-ENTITY-ID            BINARY-LONG.
 PROCEDURE DIVISION USING L-ENTITY-ID PB-BUFFER.
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ENTITY-ID
     CALL "PB-PUT-FLOAT" USING PB-BUFFER WS-YAW
     GOBACK.
 END PROGRAM HURT-ANIMATION-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-KILL-BUILD.
*> USING entity id (BINARY-LONG), PB-TEXT, PB-BUFFER: Player Combat Kill 0x45 (05a; 09 §3.3): the
*> dead player's entity id and the death message as network NBT (09 §1).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-PACKET-ID           BINARY-LONG VALUE 69.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-ENTITY-ID            BINARY-LONG.
 PROCEDURE DIVISION USING L-ENTITY-ID PB-TEXT PB-BUFFER.
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER L-ENTITY-ID
     CALL "PB-PUT-TEXT" USING PB-BUFFER PB-TEXT
     GOBACK.
 END PROGRAM COMBAT-KILL-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DEATH-TEXT-BUILD.
*> USING cause (BINARY-LONG, RULES.cpy CAUSE-*), victim name (PIC X(16)), its length, attacker name
*> (PIC X(16)), its length, PB-TEXT out: the cause's death message of MESSAGES.cpy, a `translate`
*> component whose arguments are the victim's and the attacker's names as the message lists them. A cobolcraft set uses the DTH- table, a standard
*> set the vanilla keys of the DTS- table (17 section 4.13.2: death.attack.<message_id>; the .player and .item variants need a kill credit and a weapon
*> name, which the core does not track yet).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY MESSAGES.
 COPY CONTENT.
 01 WS-I                   BINARY-LONG.
 01 WS-KIND                BINARY-LONG.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-CAUSE                BINARY-LONG.
 01 L-VICTIM               PIC X(16).
 01 L-VICTIM-LENGTH        BINARY-LONG.
 01 L-ATTACKER             PIC X(16).
 01 L-ATTACKER-LENGTH      BINARY-LONG.
 PROCEDURE DIVISION USING L-CAUSE L-VICTIM L-VICTIM-LENGTH L-ATTACKER L-ATTACKER-LENGTH PB-TEXT.
     INITIALIZE PB-TEXT
     MOVE PB-TEXT-TRANSLATE TO PB-TX-KIND
     IF CT-SET-TYPE = CT-TYPE-COBOLCRAFT
         MOVE DTH-KEY(L-CAUSE) TO PB-TX-VALUE
         MOVE DTH-KEY-LENGTH(L-CAUSE) TO PB-TX-LENGTH
         MOVE DTH-ARG-COUNT(L-CAUSE) TO PB-TX-ARG-COUNT
     ELSE
         MOVE DTS-KEY(L-CAUSE) TO PB-TX-VALUE
         MOVE DTS-KEY-LENGTH(L-CAUSE) TO PB-TX-LENGTH
         MOVE DTS-ARG-COUNT(L-CAUSE) TO PB-TX-ARG-COUNT
     END-IF
     PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > PB-TX-ARG-COUNT
         IF CT-SET-TYPE = CT-TYPE-COBOLCRAFT
             MOVE DTH-ARG-KIND(L-CAUSE, WS-I) TO WS-KIND
         ELSE
             MOVE DTS-ARG-KIND(L-CAUSE, WS-I) TO WS-KIND
         END-IF
         IF WS-KIND = MSG-ARG-VICTIM
             MOVE L-VICTIM TO PB-TX-ARG-VALUE(WS-I)
             MOVE L-VICTIM-LENGTH TO PB-TX-ARG-LENGTH(WS-I)
         ELSE
             MOVE L-ATTACKER TO PB-TX-ARG-VALUE(WS-I)
             MOVE L-ATTACKER-LENGTH TO PB-TX-ARG-LENGTH(WS-I)
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM DEATH-TEXT-BUILD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DEATH-TEXT-STD.
*> USING player row, cause (RULES.cpy CAUSE-*), PB-TEXT out: the death message of a player in a standard world (17 section 4.13.2 and 4.13.3). A kill by a
*> player or a mob (CAUSE-PLAYER, CAUSE-MOB) is death.attack.player or death.attack.mob with the victim and PL-KILLER-NAME, the .item form
*> with the held item's custom name in brackets as third argument when PL-KILLER-ITEM is set. Every other cause has no entity: it takes the .player form
*> with the kill credit (PL-CREDIT-NAME, valid while CW-TICKS - PL-CREDIT-TICK is at most 100) as second argument, else the plain key with the victim only. A
*> fall of more than 5 blocks (PL-FALL-DISTANCE, thousandths) is death.fell.accident.generic, or death.fell.assist with the credit; a fall of at most 5 is
*> death.attack.fall, or death.attack.fall.player with the credit. The fall location variants (ladder, vines, water) are not modelled.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 01 WS-CREDIT              PIC 9.
 01 WS-KEY                 PIC X(40).
 01 WS-LENGTH              BINARY-LONG.
 01 WS-ARGS                BINARY-LONG.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-ROW                  BINARY-LONG.
 01 L-CAUSE                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-CAUSE PB-TEXT.
     MOVE 0 TO WS-CREDIT
     IF PL-CREDIT-LENGTH(L-ROW) > 0 AND CW-TICKS - PL-CREDIT-TICK(L-ROW) <= 100
         MOVE 1 TO WS-CREDIT
     END-IF
     MOVE SPACES TO WS-KEY
     MOVE 1 TO WS-ARGS
     EVALUATE L-CAUSE
         WHEN CAUSE-PLAYER
             MOVE "death.attack.player" TO WS-KEY
             MOVE 2 TO WS-ARGS
         WHEN CAUSE-MOB
         WHEN CAUSE-WIND-CHARGE
             MOVE "death.attack.mob" TO WS-KEY
             MOVE 2 TO WS-ARGS
         WHEN CAUSE-FALL
             IF PL-FALL-DISTANCE(L-ROW) > 5000
                 IF WS-CREDIT = 1
                     MOVE "death.fell.assist" TO WS-KEY
                     MOVE 2 TO WS-ARGS
                 ELSE
                     MOVE "death.fell.accident.generic" TO WS-KEY
                 END-IF
             ELSE
                 IF WS-CREDIT = 1
                     MOVE "death.attack.fall.player" TO WS-KEY
                     MOVE 2 TO WS-ARGS
                 ELSE
                     MOVE "death.attack.fall" TO WS-KEY
                 END-IF
             END-IF
         WHEN CAUSE-ARROW
*>           death.attack.arrow: the victim and the shooter (PL-KILLER-NAME set by the arrow)
             MOVE "death.attack.arrow" TO WS-KEY
             MOVE 2 TO WS-ARGS
         WHEN CAUSE-INDIRECT-MAGIC
*>           death.attack.indirectMagic: the victim and the caster (PL-KILLER-NAME set by HEALTH-MAGIC-HIT)
             MOVE "death.attack.indirectMagic" TO WS-KEY
             MOVE 2 TO WS-ARGS
         WHEN CAUSE-SONIC-BOOM
*>           death.attack.sonic_boom: the victim and the warden (PL-KILLER-NAME set by HEALTH-SONIC-BOOM)
             MOVE "death.attack.sonic_boom" TO WS-KEY
             MOVE 2 TO WS-ARGS
         WHEN CAUSE-EXPLOSION
*>           death.attack.explosion; with an attacker (a creeper: PL-KILLER-NAME set by the blast) death.attack.explosion.player
             MOVE "death.attack.explosion" TO WS-KEY
             IF PL-KILLER-LENGTH(L-ROW) > 0 OR WS-CREDIT = 1
                 STRING FUNCTION TRIM(WS-KEY) ".player" DELIMITED BY SIZE INTO WS-KEY
                 MOVE 2 TO WS-ARGS
             END-IF
         WHEN OTHER
             EVALUATE L-CAUSE
                 WHEN CAUSE-STARVATION
                     MOVE "death.attack.starve" TO WS-KEY
                 WHEN CAUSE-DROWN
                     MOVE "death.attack.drown" TO WS-KEY
                 WHEN CAUSE-COMMAND
                     MOVE "death.attack.genericKill" TO WS-KEY
                 WHEN CAUSE-VOID
                     MOVE "death.attack.outOfWorld" TO WS-KEY
                 WHEN CAUSE-ON-FIRE
                     MOVE "death.attack.onFire" TO WS-KEY
                 WHEN CAUSE-LAVA
                     MOVE "death.attack.lava" TO WS-KEY
                 WHEN CAUSE-IN-FIRE
                     MOVE "death.attack.inFire" TO WS-KEY
                 WHEN CAUSE-MAGIC
                     MOVE "death.attack.magic" TO WS-KEY
                 WHEN OTHER
                     MOVE "death.attack.generic" TO WS-KEY
             END-EVALUATE
             IF WS-CREDIT = 1
                 STRING FUNCTION TRIM(WS-KEY) ".player" DELIMITED BY SIZE INTO WS-KEY
                 MOVE 2 TO WS-ARGS
             END-IF
     END-EVALUATE
     IF (L-CAUSE = CAUSE-PLAYER OR L-CAUSE = CAUSE-MOB) AND PL-KILLER-ITEM-LENGTH(L-ROW) > 0
         STRING FUNCTION TRIM(WS-KEY) ".item" DELIMITED BY SIZE INTO WS-KEY
         MOVE 3 TO WS-ARGS
     END-IF
     INITIALIZE PB-TEXT
     MOVE PB-TEXT-TRANSLATE TO PB-TX-KIND
     MOVE WS-KEY TO PB-TX-VALUE
     MOVE FUNCTION LENGTH(FUNCTION TRIM(WS-KEY)) TO PB-TX-LENGTH
     MOVE WS-ARGS TO PB-TX-ARG-COUNT
     MOVE PL-NAME(L-ROW) TO PB-TX-ARG-VALUE(1)
     MOVE PL-NAME-LENGTH(L-ROW) TO PB-TX-ARG-LENGTH(1)
     IF WS-ARGS > 1
         IF L-CAUSE = CAUSE-PLAYER OR L-CAUSE = CAUSE-MOB OR L-CAUSE = CAUSE-ARROW OR L-CAUSE = CAUSE-INDIRECT-MAGIC
                 OR L-CAUSE = CAUSE-SONIC-BOOM OR L-CAUSE = CAUSE-WIND-CHARGE
                 OR (L-CAUSE = CAUSE-EXPLOSION AND PL-KILLER-LENGTH(L-ROW) > 0)
             MOVE PL-KILLER-NAME(L-ROW) TO PB-TX-ARG-VALUE(2)
             MOVE PL-KILLER-LENGTH(L-ROW) TO PB-TX-ARG-LENGTH(2)
         ELSE
             MOVE PL-CREDIT-NAME(L-ROW) TO PB-TX-ARG-VALUE(2)
             MOVE PL-CREDIT-LENGTH(L-ROW) TO PB-TX-ARG-LENGTH(2)
         END-IF
     END-IF
     IF WS-ARGS = 3
         MOVE SPACES TO PB-TX-ARG-VALUE(3)
         STRING "[" PL-KILLER-ITEM(L-ROW)(1:PL-KILLER-ITEM-LENGTH(L-ROW)) "]" DELIMITED BY SIZE
             INTO PB-TX-ARG-VALUE(3)
         COMPUTE PB-TX-ARG-LENGTH(3) = PL-KILLER-ITEM-LENGTH(L-ROW) + 2
     END-IF
     GOBACK.
 END PROGRAM DEATH-TEXT-STD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-VIEWERS-SEND.
*> USING entity row (BINARY-LONG), PB-BUFFER: sends the packet to every player whose client has the
*> entity (CORE-VIEWS).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-PLAYER              BINARY-LONG.
 LINKAGE SECTION.
 COPY PROTO.
 01 L-ENTITY               BINARY-LONG.
 PROCEDURE DIVISION USING L-ENTITY PB-BUFFER.
     PERFORM VARYING WS-PLAYER FROM 1 BY 1 UNTIL WS-PLAYER > CORE-MAX-PLAYERS
         IF PL-USED(WS-PLAYER) = 1 AND VW-SEEN(WS-PLAYER)(L-ENTITY:1) = "1"
             CALL "CORE-SEND" USING PL-CONN(WS-PLAYER) PB-BUFFER
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM HEALTH-VIEWERS-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-SEND.
*> USING player row (BINARY-LONG): Set Health of the player's health, food and saturation to the player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 32.
 01 WS-SATURATION          FLOAT-SHORT.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE PL-SATURATION(L-ROW) TO WS-SATURATION
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "SET-HEALTH-BUILD" USING PL-HEALTH(L-ROW) PL-FOOD(L-ROW) WS-SATURATION PB-BUFFER
     CALL "CORE-SEND" USING PL-CONN(L-ROW) PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM HEALTH-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-DEATH-SCREEN.
*> USING player row (BINARY-LONG) of a dead player: Player Combat Kill with the message of its death
*> (PL-DEATH-CAUSE, PL-KILLER-*) to the player; it opens the death screen with that cause line.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CONTENT.
 COPY RULES.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 256.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
*>   The causes only the fire adds (on_fire, lava, in_fire: 002-lane-fire) have no row of the DTS table: a standard set names them by DEATH-TEXT-STD.
     IF CT-SET-TYPE NOT = CT-TYPE-COBOLCRAFT AND PL-DEATH-CAUSE(L-ROW) > CAUSE-COUNT
         CALL "DEATH-TEXT-STD" USING L-ROW PL-DEATH-CAUSE(L-ROW) PB-TEXT
     ELSE
         CALL "DEATH-TEXT-BUILD" USING PL-DEATH-CAUSE(L-ROW) PL-NAME(L-ROW) PL-NAME-LENGTH(L-ROW)
             PL-KILLER-NAME(L-ROW) PL-KILLER-LENGTH(L-ROW) PB-TEXT
     END-IF
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "COMBAT-KILL-BUILD" USING PL-ENTITY-ID(L-ROW) PB-TEXT PB-BUFFER
     CALL "CORE-SEND" USING PL-CONN(L-ROW) PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM HEALTH-DEATH-SCREEN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-DIE.
*> USING player row, cause, attacker player row (0 = none) (BINARY-LONG each): the player dies (see
*> above); the death message is also queued as a console line (CONSOLE-TEXT, US13-3).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CONTENT.
 COPY CMENU.
 COPY RULES.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 256.
 01 WS-ROW                 BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-S                   BINARY-LONG.
 01 WS-ITEM                BINARY-LONG.
 01 WS-COUNT               BINARY-LONG.
 01 WS-VAR                 BINARY-LONG.
 01 WS-THROW               BINARY-LONG VALUE 1.
 01 WS-KEEP-RULE           PIC X(40) VALUE "keep_inventory".
 01 WS-KEEP-INVENTORY      BINARY-DOUBLE.
 01 WS-EVENT-DIE           PIC X(32) VALUE "entity_die".
 01 WS-SHOW-RULE           PIC X(40) VALUE "show_death_messages".
 01 WS-SHOW-MESSAGES       BINARY-DOUBLE.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-CAUSE                BINARY-LONG.
 01 L-ATTACKER             BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-CAUSE L-ATTACKER.
     MOVE L-ROW TO WS-ROW
     CALL "EFFECT-CLEAR-ALL" USING WS-ROW
     MOVE PS-DEAD TO PL-STATE(WS-ROW)
*>   LivingEntity.die: the game event entity_die at the entity before its loot (18 section 2).
     IF PL-ENTITY-ROW(WS-ROW) > 0
         CALL "GAME-EVENT-AT" USING WS-EVENT-DIE PL-ENTITY-ROW(WS-ROW)
     END-IF
*>   The last death location of the spawn info of Login and Respawn (57-client-closures-3 section 11): the dimension and block position of the death.
     MOVE 1 TO PL-DEATH-HAS(WS-ROW)
     MOVE PL-DIM(WS-ROW) TO PL-DEATH-DIM(WS-ROW)
     COMPUTE PL-DEATH-X(WS-ROW) = FUNCTION INTEGER(PL-X(WS-ROW))
     COMPUTE PL-DEATH-Y(WS-ROW) = FUNCTION INTEGER(PL-Y(WS-ROW))
     COMPUTE PL-DEATH-Z(WS-ROW) = FUNCTION INTEGER(PL-Z(WS-ROW))
*>   Player.die clears the fire (17 section 4.13.1; 44 section 4.3): the flames go out for the viewers too.
     IF PL-ENTITY-ROW(WS-ROW) > 0
         MOVE 0 TO EN-BURN(PL-ENTITY-ROW(WS-ROW))
         CALL "PLAYER-FIRE-SYNC" USING WS-ROW
     END-IF
     MOVE 0 TO PL-REST(WS-ROW)
     MOVE L-CAUSE TO PL-DEATH-CAUSE(WS-ROW)
     CALL "PLAYER-DEATH-SPOT" USING WS-ROW
     IF L-CAUSE NOT = CAUSE-MOB AND L-CAUSE NOT = CAUSE-EXPLOSION AND L-CAUSE NOT = CAUSE-ARROW
         MOVE SPACES TO PL-KILLER-NAME(WS-ROW)
         MOVE 0 TO PL-KILLER-LENGTH(WS-ROW)
     END-IF
     IF L-ATTACKER > 0
         MOVE PL-NAME(L-ATTACKER) TO PL-KILLER-NAME(WS-ROW)
         MOVE PL-NAME-LENGTH(L-ATTACKER) TO PL-KILLER-LENGTH(WS-ROW)
     END-IF
     CALL "BLOCK-BREAK-END" USING WS-ROW
     CALL "HUNGER-CANCEL" USING WS-ROW
     MOVE 0 TO PL-SPRINTING(WS-ROW)
     CALL "HEALTH-DEATH-SCREEN" USING WS-ROW
*>   show_death_messages (33 section 6): the chat broadcast and the console line only with the rule on.
     CALL "BR-RULE-GET" USING WS-SHOW-RULE WS-SHOW-MESSAGES
     IF WS-SHOW-MESSAGES NOT = 0
         IF CT-SET-TYPE = CT-TYPE-COBOLCRAFT
             CALL "DEATH-TEXT-BUILD" USING PL-DEATH-CAUSE(WS-ROW) PL-NAME(WS-ROW) PL-NAME-LENGTH(WS-ROW)
                 PL-KILLER-NAME(WS-ROW) PL-KILLER-LENGTH(WS-ROW) PB-TEXT
         ELSE
             CALL "DEATH-TEXT-STD" USING WS-ROW PL-DEATH-CAUSE(WS-ROW) PB-TEXT
         END-IF
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         CALL "SYSTEM-CHAT-BUILD" USING PB-TEXT PB-BUFFER
         PERFORM VARYING WS-ID FROM 1 BY 1 UNTIL WS-ID > CORE-MAX-CONNS
             IF CN-USED(WS-ID) = 1 AND CN-PHASE(WS-ID) = PH-PLAY AND CN-PLAYER(WS-ID) > 0
                 CALL "CORE-SEND" USING WS-ID PB-BUFFER
             END-IF
         END-PERFORM
         CALL "PB-FREE" USING PB-BUFFER
         CALL "CONSOLE-TEXT" USING PB-TEXT
     END-IF
*>   Inventory.dropAll (41 section 2.4): every non-empty slot (main 0 to 35, armor and off-hand 36 to 40) in index order is
*>   dropped with the circle motion of the player's own random source, pickup delay 40, no thrower; the patch handle goes with it.
*>   keep_inventory (33 section 6): no drop and no experience loss; the respawned player keeps both.
     CALL "BR-RULE-GET" USING WS-KEEP-RULE WS-KEEP-INVENTORY
     IF WS-KEEP-INVENTORY = 0
         PERFORM VARYING WS-S FROM 0 BY 1 UNTIL WS-S > 40
             MOVE 0 TO WS-COUNT
             IF WS-S < 36
                 MOVE PL-SLOT-ITEM(WS-ROW, WS-S + 1) TO WS-ITEM
                 MOVE PL-SLOT-COUNT(WS-ROW, WS-S + 1) TO WS-COUNT
                 MOVE PL-SLOT-VAR(WS-ROW, WS-S + 1) TO WS-VAR
                 MOVE 0 TO PL-SLOT-ITEM(WS-ROW, WS-S + 1) PL-SLOT-COUNT(WS-ROW, WS-S + 1) PL-SLOT-VAR(WS-ROW, WS-S + 1)
             ELSE
                 MOVE MN-EQUIP-ITEM(WS-ROW, WS-S - 35) TO WS-ITEM
                 MOVE MN-EQUIP-COUNT(WS-ROW, WS-S - 35) TO WS-COUNT
                 MOVE MN-EQUIP-VAR(WS-ROW, WS-S - 35) TO WS-VAR
                 MOVE 0 TO MN-EQUIP-ITEM(WS-ROW, WS-S - 35) MN-EQUIP-COUNT(WS-ROW, WS-S - 35)
                     MN-EQUIP-VAR(WS-ROW, WS-S - 35)
             END-IF
             IF WS-COUNT > 0
                 CALL "GI-DEATH-DROP" USING WS-ROW WS-ITEM WS-COUNT WS-VAR
             END-IF
         END-PERFORM
         CALL "XP-DEATH" USING WS-ROW
     END-IF
     CALL "MENU-RELEASE" USING WS-ROW WS-THROW
     COMPUTE PL-STATE-ID(WS-ROW) = FUNCTION MOD(PL-STATE-ID(WS-ROW) + 1, 32768)
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PLAY-CONTENT-BUILD" USING WS-ROW PB-BUFFER
     CALL "CORE-SEND" USING PL-CONN(WS-ROW) PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM HEALTH-DIE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-DAMAGE.
*> USING player row, amount, cause, attacker entity id (0 = none), attacker player row (0 = none)
*> (BINARY-LONG each): the damage rules above, in whole points: HEALTH-HURT (combat.cob) over thousandths.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 WS-MILLI               BINARY-LONG.
 01 WS-RESULT              BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 01 L-CAUSE                BINARY-LONG.
 01 L-SOURCE               BINARY-LONG.
 01 L-ATTACKER             BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-AMOUNT L-CAUSE L-SOURCE L-ATTACKER.
     COMPUTE WS-MILLI = L-AMOUNT * 1000
     CALL "HEALTH-HURT" USING L-ROW WS-MILLI L-CAUSE L-SOURCE L-ATTACKER WS-RESULT
     GOBACK.
 END PROGRAM HEALTH-DAMAGE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. DAMAGE-TYPE-ID.
*> USING cause (BINARY-LONG, RULES.cpy CAUSE-*), damage type id out (BINARY-LONG): the id of the cause's damage type in the open content set. The
*> cobolcraft set numbers its types in RULES.cpy. A standard (or debug) set has the vanilla damage_type registry, a synchronized registry whose ids are
*> the entries' positions (17 section 4.13.4): the cause's type is found there by key (fall, mob_attack for the abend and mob causes, player_attack,
*> starve, generic for hail, generic_kill for the command, drown). Where the open set's registry has no such entry the RULES.cpy id is kept.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 COPY RULES.
 01 WS-REGISTRY            PIC X(112) VALUE "minecraft:damage_type".
 01 WS-WANTED              PIC X(112).
 01 WS-COUNT               BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-I                   BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-KEY                 PIC X(112).
 01 WS-KEY-LENGTH          BINARY-LONG.
 01 WS-PAYLOAD             PIC X(4096).
 01 WS-CAPACITY            BINARY-LONG VALUE 4096.
 01 WS-LENGTH              BINARY-LONG.
 LINKAGE SECTION.
 01 L-CAUSE                BINARY-LONG.
 01 L-ID                   BINARY-LONG.
 PROCEDURE DIVISION USING L-CAUSE L-ID.
     IF L-CAUSE > CAUSE-COUNT
         MOVE 0 TO L-ID
     ELSE
         MOVE RULE-CAUSE-TYPE(L-CAUSE) TO L-ID
     END-IF
     IF CT-SET-TYPE = CT-TYPE-COBOLCRAFT
         GOBACK
     END-IF
     MOVE SPACES TO WS-WANTED
     EVALUATE L-CAUSE
         WHEN CAUSE-FALL
             MOVE "minecraft:fall" TO WS-WANTED
         WHEN CAUSE-ABEND
             MOVE "minecraft:mob_attack" TO WS-WANTED
         WHEN CAUSE-MOB
             MOVE "minecraft:mob_attack" TO WS-WANTED
         WHEN CAUSE-PLAYER
             MOVE "minecraft:player_attack" TO WS-WANTED
         WHEN CAUSE-STARVATION
             MOVE "minecraft:starve" TO WS-WANTED
         WHEN CAUSE-COMMAND
             MOVE "minecraft:generic_kill" TO WS-WANTED
         WHEN CAUSE-DROWN
             MOVE "minecraft:drown" TO WS-WANTED
         WHEN CAUSE-EXPLOSION
             MOVE "minecraft:explosion" TO WS-WANTED
         WHEN CAUSE-ARROW
             MOVE "minecraft:arrow" TO WS-WANTED
         WHEN CAUSE-ON-FIRE
             MOVE "minecraft:on_fire" TO WS-WANTED
         WHEN CAUSE-IN-FIRE
             MOVE "minecraft:in_fire" TO WS-WANTED
         WHEN CAUSE-LAVA
             MOVE "minecraft:lava" TO WS-WANTED
         WHEN CAUSE-IN-WALL
             MOVE "minecraft:in_wall" TO WS-WANTED
         WHEN CAUSE-CRAMMING
             MOVE "minecraft:cramming" TO WS-WANTED
         WHEN CAUSE-VOID
             MOVE "minecraft:out_of_world" TO WS-WANTED
         WHEN CAUSE-FREEZE
             MOVE "minecraft:freeze" TO WS-WANTED
         WHEN CAUSE-CACTUS
             MOVE "minecraft:cactus" TO WS-WANTED
         WHEN CAUSE-HOT-FLOOR
             MOVE "minecraft:hot_floor" TO WS-WANTED
         WHEN CAUSE-BERRY
             MOVE "minecraft:sweet_berry_bush" TO WS-WANTED
         WHEN CAUSE-MAGIC
             MOVE "minecraft:magic" TO WS-WANTED
         WHEN CAUSE-INDIRECT-MAGIC
             MOVE "minecraft:indirect_magic" TO WS-WANTED
         WHEN CAUSE-WITHER
             MOVE "minecraft:wither" TO WS-WANTED
         WHEN CAUSE-SULFUR-HOT
             MOVE "minecraft:sulfur_cube_hot" TO WS-WANTED
         WHEN CAUSE-SONIC-BOOM
             MOVE "minecraft:sonic_boom" TO WS-WANTED
         WHEN CAUSE-WIND-CHARGE
             MOVE "minecraft:wind_charge" TO WS-WANTED
         WHEN OTHER
             MOVE "minecraft:generic" TO WS-WANTED
     END-EVALUATE
     CALL "CONTENT-REGISTRY-COUNT" USING WS-REGISTRY WS-COUNT WS-STATUS
     MOVE 0 TO WS-FOUND
     PERFORM VARYING WS-I FROM 0 BY 1 UNTIL WS-I >= WS-COUNT OR WS-FOUND = 1
         CALL "CONTENT-REGISTRY-ENTRY" USING WS-REGISTRY WS-I WS-KEY WS-KEY-LENGTH WS-PAYLOAD
             WS-CAPACITY WS-LENGTH WS-STATUS
         IF WS-KEY = WS-WANTED
             MOVE WS-I TO L-ID
             MOVE 1 TO WS-FOUND
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM DAMAGE-TYPE-ID.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-MOB-HIT.
*> USING player row, amount (BINARY-LONG points), mob tracker row: a mob's melee hit on a player (20 section 3.1: the difficulty scaling of a damage
*> source that scales with difficulty: Peaceful 0, Easy min(d / 2 + 1, d), Normal d, Hard 3d / 2; the difficulty is BW-DIFFICULTY of the commands).
*> The killer name for the death message is the mob's display name (STDMOB-NAME); the hurt itself is HEALTH-HURT with CAUSE-MOB (armor and Resistance
*> apply, the damage type is mob_attack, the source entity is the mob).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 COPY BRWORLD.
 01 WS-MILLI               BINARY-LONG.
 01 WS-HALF                BINARY-LONG.
 01 WS-FULL                BINARY-LONG.
 01 WS-RESULT              BINARY-LONG.
 01 WS-NO-ATTACKER         BINARY-LONG VALUE 0.
 01 WS-VX                  BINARY-LONG.
 01 WS-VY                  BINARY-LONG.
 01 WS-VZ                  BINARY-LONG.
 01 WS-DEFAULT-KB          FLOAT-LONG VALUE 0.4000000059604645.
 01 WS-KX                  FLOAT-LONG.
 01 WS-KZ                  FLOAT-LONG.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 01 L-MOB                  BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER L-AMOUNT L-MOB.
     CALL "BR-WORLD-READY"
     COMPUTE WS-FULL = L-AMOUNT * 1000
     COMPUTE WS-HALF = L-AMOUNT * 500 + 1000
     EVALUATE BW-DIFFICULTY
         WHEN 0
             GOBACK
         WHEN 1
             COMPUTE WS-MILLI = FUNCTION MIN(WS-HALF, WS-FULL)
         WHEN 2
             MOVE WS-FULL TO WS-MILLI
         WHEN OTHER
             COMPUTE WS-MILLI = L-AMOUNT * 1500
     END-EVALUATE
     CALL "STDMOB-NAME" USING EN-TYPE(L-MOB) PL-KILLER-NAME(L-PLAYER) PL-KILLER-LENGTH(L-PLAYER)
     MOVE 0 TO PL-KILLER-ITEM-LENGTH(L-PLAYER)
     MOVE PL-KILLER-NAME(L-PLAYER) TO PL-CREDIT-NAME(L-PLAYER)
     MOVE PL-KILLER-LENGTH(L-PLAYER) TO PL-CREDIT-LENGTH(L-PLAYER)
     MOVE CW-TICKS TO PL-CREDIT-TICK(L-PLAYER)
     CALL "HEALTH-HURT" USING L-PLAYER WS-MILLI CAUSE-MOB EN-ID(L-MOB) WS-NO-ATTACKER WS-RESULT
*>   The default knockback of a fresh hit that was not fully blocked (17 section 4.4 step 9, 4.6): away from the mob, on the server velocity.
     IF WS-RESULT = 1
         COMPUTE WS-KX = EN-X(L-MOB) - PL-X(L-PLAYER)
         COMPUTE WS-KZ = EN-Z(L-MOB) - PL-Z(L-PLAYER)
         CALL "PLAYER-PUSH" USING L-PLAYER WS-DEFAULT-KB WS-KX WS-KZ WS-ONE
     END-IF
     CALL "MOB-ATTACK-EVENT" USING L-MOB
     CALL "HOGLIN-HIT" USING L-PLAYER L-MOB WS-VX WS-VY WS-VZ
     GOBACK.
 END PROGRAM HEALTH-MOB-HIT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-MAGIC-HIT.
*> USING player row, amount (BINARY-LONG points), owner mob tracker row (0 = none), result out (HEALTH-HURT's: 0 not hurt): the bite of an evoker fang on a player (20 section 13.3.1). Without an owner the damage source is
*> `magic` (no causing entity, so no difficulty scaling: the amount as it is), with one it is `indirect_magic` caused by the owner and scaled by the difficulty like a mob's hit (Peaceful 0, Easy
*> min(d / 2 + 1, d), Normal d, Hard 3d / 2). Both bypass armor (only player, mob, explosion and arrow hits go through the armor pipeline of HEALTH-HURT) and shields.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 COPY BRWORLD.
 01 WS-MILLI               BINARY-LONG.
 01 WS-HALF                BINARY-LONG.
 01 WS-FULL                BINARY-LONG.
 01 WS-NO-ATTACKER         BINARY-LONG VALUE 0.
 01 WS-SOURCE              BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 01 L-OWNER                BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER L-AMOUNT L-OWNER L-RESULT.
     MOVE 0 TO L-RESULT
     IF L-OWNER = 0
         COMPUTE WS-MILLI = L-AMOUNT * 1000
         CALL "HEALTH-HURT" USING L-PLAYER WS-MILLI CAUSE-MAGIC WS-SOURCE WS-NO-ATTACKER L-RESULT
         GOBACK
     END-IF
     CALL "BR-WORLD-READY"
     COMPUTE WS-FULL = L-AMOUNT * 1000
     COMPUTE WS-HALF = L-AMOUNT * 500 + 1000
     EVALUATE BW-DIFFICULTY
         WHEN 0
             GOBACK
         WHEN 1
             COMPUTE WS-MILLI = FUNCTION MIN(WS-HALF, WS-FULL)
         WHEN 2
             MOVE WS-FULL TO WS-MILLI
         WHEN OTHER
             COMPUTE WS-MILLI = L-AMOUNT * 1500
     END-EVALUATE
     CALL "STDMOB-NAME" USING EN-TYPE(L-OWNER) PL-KILLER-NAME(L-PLAYER) PL-KILLER-LENGTH(L-PLAYER)
     MOVE 0 TO PL-KILLER-ITEM-LENGTH(L-PLAYER)
     MOVE PL-KILLER-NAME(L-PLAYER) TO PL-CREDIT-NAME(L-PLAYER)
     MOVE PL-KILLER-LENGTH(L-PLAYER) TO PL-CREDIT-LENGTH(L-PLAYER)
     MOVE CW-TICKS TO PL-CREDIT-TICK(L-PLAYER)
     CALL "HEALTH-HURT" USING L-PLAYER WS-MILLI CAUSE-INDIRECT-MAGIC EN-ID(L-OWNER) WS-NO-ATTACKER L-RESULT
     GOBACK.
 END PROGRAM HEALTH-MAGIC-HIT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-SONIC-BOOM.
*> USING player row, amount (BINARY-LONG points), warden tracker row, result out (HEALTH-HURT's: 0 not hurt): the sonic boom on a player (20 section 15.3). The damage type scales with
*> difficulty always (Peaceful 0, Easy min(d / 2 + 1, d), Normal d, Hard 3d / 2) and bypasses armor and enchantments but not Resistance (HEALTH-HURT, CAUSE-SONIC-BOOM); the warden is the source.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 COPY BRWORLD.
 01 WS-MILLI               BINARY-LONG.
 01 WS-HALF                BINARY-LONG.
 01 WS-FULL                BINARY-LONG.
 01 WS-NO-ATTACKER         BINARY-LONG VALUE 0.
 LINKAGE SECTION.
 01 L-PLAYER               BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 01 L-WARDEN               BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-PLAYER L-AMOUNT L-WARDEN L-RESULT.
     MOVE 0 TO L-RESULT
     CALL "BR-WORLD-READY"
     COMPUTE WS-FULL = L-AMOUNT * 1000
     COMPUTE WS-HALF = L-AMOUNT * 500 + 1000
     EVALUATE BW-DIFFICULTY
         WHEN 0
             GOBACK
         WHEN 1
             COMPUTE WS-MILLI = FUNCTION MIN(WS-HALF, WS-FULL)
         WHEN 2
             MOVE WS-FULL TO WS-MILLI
         WHEN OTHER
             COMPUTE WS-MILLI = L-AMOUNT * 1500
     END-EVALUATE
     CALL "STDMOB-NAME" USING EN-TYPE(L-WARDEN) PL-KILLER-NAME(L-PLAYER) PL-KILLER-LENGTH(L-PLAYER)
     MOVE 0 TO PL-KILLER-ITEM-LENGTH(L-PLAYER)
     MOVE PL-KILLER-NAME(L-PLAYER) TO PL-CREDIT-NAME(L-PLAYER)
     MOVE PL-KILLER-LENGTH(L-PLAYER) TO PL-CREDIT-LENGTH(L-PLAYER)
     MOVE CW-TICKS TO PL-CREDIT-TICK(L-PLAYER)
     CALL "HEALTH-HURT" USING L-PLAYER WS-MILLI CAUSE-SONIC-BOOM EN-ID(L-WARDEN) WS-NO-ATTACKER L-RESULT
     GOBACK.
 END PROGRAM HEALTH-SONIC-BOOM.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-MOB-DAMAGE.
*> USING mob tracker row, amount, cause (RULES.cpy CAUSE-*), attacker player row (0 = none)
*> (BINARY-LONG each): the mob damage rules above.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 COPY MOBS.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-ROW                 BINARY-LONG.
 01 WS-SOURCE              BINARY-LONG.
 01 WS-BY-PLAYER           BINARY-LONG.
 01 WS-APPLY               BINARY-LONG.
 01 WS-M                   BINARY-LONG.
 01 WS-DTYPE               BINARY-LONG.
 01 WS-DMG                 BINARY-LONG.
 01 WS-LIKED               BINARY-LONG.
 01 WS-ABSORBED            BINARY-LONG.
 01 WS-KILLER              BINARY-LONG.
 01 WS-WITHER              BINARY-LONG.
 01 WS-EVENT-DAMAGE        PIC X(32) VALUE "entity_damage".
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 01 L-CAUSE                BINARY-LONG.
 01 L-ATTACKER             BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-AMOUNT L-CAUSE L-ATTACKER.
     MOVE L-ROW TO WS-ROW
     MOVE L-AMOUNT TO WS-DMG
     MOVE 0 TO WS-KILLER
     IF L-CAUSE = CAUSE-PLAYER
         MOVE L-ATTACKER TO WS-KILLER
     END-IF
     CALL "WITHER-HURT" USING WS-ROW WS-DMG L-CAUSE WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
     CALL "DRAGON-HURT" USING WS-ROW WS-DMG L-CAUSE L-ATTACKER WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
     CALL "ENDER-HURT" USING WS-ROW L-CAUSE WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
     CALL "SULFUR-HURT" USING WS-ROW L-CAUSE WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
*>   A digging or emerging warden is invulnerable except to damage that bypasses invulnerability (20 section 15).
     CALL "WARDEN-INVULNERABLE" USING WS-ROW L-CAUSE WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
*>   A trap horse is invulnerable for the 60 ticks after the skeleton trap sprang (19 section 3.6).
     CALL "SKELETON-IMMUNE" USING WS-ROW L-CAUSE WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
*>   A creaking bound to a heart takes no damage itself: the hit is the heart's creakingHurt (20 section 17, 31 section 6.6).
     CALL "CREAKING-REDIRECT" USING WS-ROW L-CAUSE WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
     CALL "MINECART-HURT" USING WS-ROW WS-DMG L-ATTACKER WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
     IF EN-BT-KIND(WS-ROW) > 0
         CALL "BOAT-HURT" USING WS-ROW WS-DMG L-ATTACKER
         GOBACK
     END-IF
     CALL "SHULKER-HURT" USING WS-ROW L-CAUSE WS-WITHER
     IF WS-WITHER = 1
         GOBACK
     END-IF
     IF EN-HEALTH(WS-ROW) = 0
         CALL "STDMOB-INDEX" USING EN-TYPE(WS-ROW) WS-M
         IF WS-M > 0
             GOBACK
         END-IF
     END-IF
*>   The liked player of an allay cannot hurt it (19 section 15).
     CALL "ALLAY-LIKES" USING WS-ROW L-ATTACKER WS-LIKED
     IF WS-LIKED = 1
         GOBACK
     END-IF
     CALL "WOLF-HURT" USING WS-ROW
     CALL "AXOLOTL-HURT" USING WS-ROW WS-DMG L-CAUSE
     CALL "GUARDIAN-THORNS" USING WS-ROW L-CAUSE L-ATTACKER
     CALL "BAT-HURT" USING WS-ROW
     CALL "CG-HURT" USING WS-ROW
     IF L-ATTACKER > 0
         MOVE L-ATTACKER TO EN-KILLER(WS-ROW)
         MOVE 100 TO EN-KILLER-AGE(WS-ROW)
         CALL "NETHER-HURT" USING WS-ROW L-ATTACKER
         CALL "WARDEN-HURT" USING WS-ROW L-ATTACKER
         CALL "ARMADILLO-HURT" USING WS-ROW L-ATTACKER
         CALL "PANDA-HURT" USING WS-ROW L-ATTACKER
         CALL "GOLEM-HURT" USING WS-ROW L-ATTACKER
     END-IF
     MOVE 0 TO WS-BY-PLAYER
     IF L-ATTACKER > 0
         MOVE 1 TO WS-BY-PLAYER
     END-IF
     CALL "PIGLIN-HURT" USING WS-ROW WS-BY-PLAYER
*>   Wolf armour absorbs the hit instead of the wolf (19 section 6.1).
     CALL "WOLF-ARMOR-ABSORB" USING WS-ROW WS-DMG WS-ABSORBED
     IF WS-ABSORBED = 1
         GOBACK
     END-IF
*>   A scared armadillo takes (amount - 1) / 2 (19 section 13).
     CALL "ARMADILLO-REDUCE" USING WS-ROW WS-DMG
     IF EN-HURT(WS-ROW) > RULE-HURT-FRESH
         IF WS-DMG > EN-LAST-HURT(WS-ROW)
             COMPUTE WS-APPLY = WS-DMG - EN-LAST-HURT(WS-ROW)
             MOVE WS-DMG TO EN-LAST-HURT(WS-ROW)
             CALL "MOB-HEALTH-LOSE" USING WS-ROW WS-APPLY L-CAUSE
             IF WS-APPLY > 0
                 CALL "GAME-EVENT-AT" USING WS-EVENT-DAMAGE WS-ROW
             END-IF
             IF EN-HEALTH(WS-ROW) = 0
                 CALL "RAID-RAIDER-DIED" USING WS-ROW WS-KILLER
                 CALL "MOB-DEFEAT" USING WS-ROW
             END-IF
         END-IF
         GOBACK
     END-IF
     CALL "MOB-HEALTH-LOSE" USING WS-ROW WS-DMG L-CAUSE
*>   LivingEntity.actuallyHurt: the game event entity_damage with the hurt entity as the source (18 section 2).
     IF WS-DMG > 0
         CALL "GAME-EVENT-AT" USING WS-EVENT-DAMAGE WS-ROW
     END-IF
     IF L-ATTACKER > 0 AND L-CAUSE = CAUSE-PLAYER
         CALL "PARTICLE-HIT-MOB" USING WS-ROW WS-DMG
     END-IF
*>   A squid hurt by an attacker squirts ink (42-7 section 1.4.1).
     CALL "AQUA-INK" USING WS-ROW L-ATTACKER
*>   A nautilus or zombie nautilus hurt by a player is angry at it for 400 ticks (NautilusAi.setAngerTarget, 44-7 section 10.5).
     CALL "NAUTILUS-HURT" USING WS-ROW L-ATTACKER
     MOVE WS-DMG TO EN-LAST-HURT(WS-ROW)
     MOVE RULE-HURT-WINDOW TO EN-HURT(WS-ROW)
     CALL "VL-HURT-BY" USING WS-ROW L-ATTACKER
     MOVE 0 TO WS-SOURCE
     IF L-ATTACKER > 0
         COMPUTE WS-SOURCE = PL-ENTITY-ID(L-ATTACKER) + 1
         CALL "M187-HIT" USING WS-ROW L-ATTACKER
     END-IF
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "DAMAGE-TYPE-ID" USING L-CAUSE WS-DTYPE
     CALL "DAMAGE-EVENT-BUILD" USING EN-ID(WS-ROW) WS-DTYPE WS-SOURCE
         PB-BUFFER
     CALL "HEALTH-VIEWERS-SEND" USING WS-ROW PB-BUFFER
     CALL "PB-RESET" USING PB-BUFFER
     CALL "HURT-ANIMATION-BUILD" USING EN-ID(WS-ROW) PB-BUFFER
     CALL "HEALTH-VIEWERS-SEND" USING WS-ROW PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     CALL "MOB-INDEX" USING EN-TYPE(WS-ROW) WS-M
     MOVE 0 TO WS-APPLY
     IF WS-M > 0
         MOVE MB-FLEE-MILLI(WS-M) TO WS-APPLY
     ELSE
         CALL "STDMOB-PANIC" USING EN-TYPE(WS-ROW) WS-APPLY
     END-IF
     CALL "POLAR-BEAR-PANIC" USING WS-ROW WS-APPLY
     IF L-ATTACKER > 0 AND WS-APPLY > 0
         MOVE MOB-FLEE-TICKS TO EN-FLEE(WS-ROW)
         MOVE L-ATTACKER TO EN-FLEE-PLAYER(WS-ROW)
         MOVE PL-ENTITY-ID(L-ATTACKER) TO EN-FLEE-ID(WS-ROW)
         MOVE PL-X(L-ATTACKER) TO EN-FLEE-X(WS-ROW)
         MOVE PL-Z(L-ATTACKER) TO EN-FLEE-Z(WS-ROW)
     END-IF
     CALL "STDMOB-REINFORCE" USING WS-ROW L-ATTACKER
     CALL "STDMOB-SILVERFISH-HURT" USING WS-ROW L-ATTACKER
     CALL "STDMOB-SILVERFISH-MAGIC" USING WS-ROW L-CAUSE
     IF EN-HEALTH(WS-ROW) = 0
         CALL "RAID-RAIDER-DIED" USING WS-ROW WS-KILLER
         CALL "MOB-DEFEAT" USING WS-ROW
     END-IF
     GOBACK.
 END PROGRAM HEALTH-MOB-DAMAGE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-ATTACK.
*> USING connection id, PLAY-SERVERBOUND (a decoded Attack 0x01): the attack rules above.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 COPY CITEMS.
 COPY CONTENT.
 01 WS-ROW                 BINARY-LONG.
 01 WS-TARGET              BINARY-LONG.
 01 WS-ENTITY              BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-TYPE                BINARY-LONG.
 01 WS-ITEM                BINARY-LONG.
 01 WS-AMOUNT              BINARY-LONG.
 01 WS-CAUSE               BINARY-LONG.
 01 WS-EX                  FLOAT-LONG.
 01 WS-EY                  FLOAT-LONG.
 01 WS-EYE-HEIGHT          FLOAT-LONG.
 01 WS-EZ                  FLOAT-LONG.
 01 WS-TX                  FLOAT-LONG.
 01 WS-TY                  FLOAT-LONG.
 01 WS-TZ                  FLOAT-LONG.
 01 WS-HALF                FLOAT-LONG.
 01 WS-HEIGHT              FLOAT-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-REACH               FLOAT-LONG.
 01 WS-EXHAUST             FLOAT-LONG.
 01 WS-REDIRECTED          BINARY-LONG.
 01 WS-PICK-KIND           BINARY-LONG.
 01 WS-PIERCING            BINARY-LONG.
 01 WS-IGNORED             BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-LEN                 BINARY-LONG.
 LINKAGE SECTION.
 COPY COREAPI.
 COPY PLAYPKT.
 01 L-ID                   BINARY-LONG.
 PROCEDURE DIVISION USING L-ID PLAY-SERVERBOUND.
     SET ADDRESS OF CORE-SETTINGS TO ADDRESS OF CW-SETTINGS
     MOVE CN-PLAYER(L-ID) TO WS-ROW
     IF PL-STATE(WS-ROW) NOT = PS-ALIVE
         GOBACK
     END-IF
*>   handleAttack returns at once for a spear in the main hand (17 section 3.12): the jab is Player Action STAB (ranged-spear.cob).
     MOVE 0 TO WS-PIERCING
     IF CT-SET-TYPE NOT = CT-TYPE-COBOLCRAFT AND PL-SLOT-COUNT(WS-ROW, PL-HELD(WS-ROW) + 1) > 0
         MOVE IT-KEY(PL-SLOT-ITEM(WS-ROW, PL-HELD(WS-ROW) + 1) + 1) TO WS-KEY
         COMPUTE WS-LEN = FUNCTION LENGTH(FUNCTION TRIM(WS-KEY))
         IF WS-LEN >= 6
             IF WS-KEY(WS-LEN - 5:6) = "_spear"
                 MOVE 1 TO WS-PIERCING
             END-IF
         END-IF
     END-IF
     CALL "TOOL-SPEAR-ATTACK-IGNORED" USING WS-PIERCING WS-IGNORED
     IF WS-IGNORED = 1
         GOBACK
     END-IF
     MOVE 0 TO WS-ENTITY
     PERFORM VARYING WS-E FROM 1 BY 1 UNTIL WS-E > EN-COUNT OR WS-ENTITY > 0
         IF EN-USED(WS-E) = 1 AND EN-ID(WS-E) = PSB-TARGET
             MOVE WS-E TO WS-ENTITY
         END-IF
     END-PERFORM
     IF WS-ENTITY = 0
         GOBACK
     END-IF
     MOVE EN-PLAYER(WS-ENTITY) TO WS-TARGET
     IF EN-TYPE(WS-ENTITY) = CR-LOOSE-ITEM OR WS-TARGET = WS-ROW
             OR EN-DIM(WS-ENTITY) NOT = PL-DIM(WS-ROW)
         GOBACK
     END-IF
     IF WS-TARGET > 0 AND PL-STATE(WS-TARGET) NOT = PS-ALIVE
         GOBACK
     END-IF
*>   Nearest point of the target's box to the eye point, then the distance to it.
     COMPUTE WS-TYPE = EN-TYPE(WS-ENTITY) + 1
     COMPUTE WS-HALF = ET-WIDTH-MILLI(WS-TYPE) / 2000
     COMPUTE WS-HEIGHT = ET-HEIGHT-MILLI(WS-TYPE) / 1000
*>   A redirectable projectile (a wind charge, a breeze's charge or a fireball: tag redirectable_projectile) has the pick radius 1.0: its box is inflated by it (44 part 8 section 6.1).
     CALL "PROJ-PICK-RADIUS" USING WS-ENTITY WS-PICK-KIND
     COMPUTE WS-HALF = WS-HALF + WS-PICK-KIND
     COMPUTE WS-HEIGHT = WS-HEIGHT + 2 * WS-PICK-KIND
     MOVE PL-X(WS-ROW) TO WS-EX
     CALL "POSE-EYE" USING WS-ROW WS-EYE-HEIGHT
     COMPUTE WS-EY = PL-Y(WS-ROW) + WS-EYE-HEIGHT
     MOVE PL-Z(WS-ROW) TO WS-EZ
     MOVE EN-X(WS-ENTITY) TO WS-TX
     MOVE EN-Y(WS-ENTITY) TO WS-TY
     MOVE EN-Z(WS-ENTITY) TO WS-TZ
     COMPUTE WS-TY = WS-TY - WS-PICK-KIND
     COMPUTE WS-DX = WS-EX - FUNCTION MAX(WS-TX - WS-HALF, FUNCTION MIN(WS-EX, WS-TX + WS-HALF))
     COMPUTE WS-DY = WS-EY - FUNCTION MAX(WS-TY, FUNCTION MIN(WS-EY, WS-TY + WS-HEIGHT))
     COMPUTE WS-DZ = WS-EZ - FUNCTION MAX(WS-TZ - WS-HALF, FUNCTION MIN(WS-EZ, WS-TZ + WS-HALF))
     COMPUTE WS-REACH = RULE-ATTACK-REACH-MILLI / 1000
     IF WS-DX * WS-DX + WS-DY * WS-DY + WS-DZ * WS-DZ > WS-REACH * WS-REACH
         GOBACK
     END-IF
     COMPUTE WS-EXHAUST = RULE-EXHAUST-ATTACK-MILLI / 1000
     CALL "HUNGER-EXHAUST" USING WS-ROW WS-EXHAUST
*>   A large fireball is redirected onto the player's aim (44 part 8 section 6.3, thrown-44f.cob).
     CALL "PROJ-REDIRECT" USING WS-ROW WS-ENTITY WS-REDIRECTED
     IF WS-REDIRECTED = 1
         GOBACK
     END-IF
     CALL "DECOR-ATTACK" USING WS-ROW WS-ENTITY WS-REDIRECTED
     IF WS-REDIRECTED = 1
         GOBACK
     END-IF
*>   The standard set: the tool rules of 17 section 4 (combat.cob COMBAT-ATTACK); the cobolcraft set keeps its stand-in damage below.
     IF CT-SET-TYPE NOT = CT-TYPE-COBOLCRAFT
         CALL "COMBAT-ATTACK" USING WS-ROW WS-ENTITY
         GOBACK
     END-IF
     MOVE 0 TO WS-ITEM
     IF PL-SLOT-COUNT(WS-ROW, PL-HELD(WS-ROW) + 1) > 0
         MOVE PL-SLOT-ITEM(WS-ROW, PL-HELD(WS-ROW) + 1) TO WS-ITEM
     END-IF
     MOVE IT-ATTACK(WS-ITEM + 1) TO WS-AMOUNT
     IF WS-TARGET = 0
         MOVE CAUSE-PLAYER TO WS-CAUSE
         CALL "HEALTH-MOB-DAMAGE" USING WS-ENTITY WS-AMOUNT WS-CAUSE WS-ROW
         GOBACK
     END-IF
     IF CS-PLAYER-COMBAT NOT = 1
         GOBACK
     END-IF
     MOVE CAUSE-PLAYER TO WS-CAUSE
     CALL "HEALTH-DAMAGE" USING WS-TARGET WS-AMOUNT WS-CAUSE PL-ENTITY-ID(WS-ROW) WS-ROW
     GOBACK.
 END PROGRAM HEALTH-ATTACK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-RESPAWN.
*> USING connection id, PLAY-SERVERBOUND (a decoded Client Command 0x0C): action 0 PERFORM_RESPAWN
*> from a dead player respawns it (see above); anything else does nothing.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PLMOTION.
 COPY RULES.
 COPY DIMENSIONS.
 COPY BRWORLD.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 128.
 01 WS-ROW                 BINARY-LONG.
 01 WS-KEEP                BINARY-LONG VALUE 0.
 01 WS-ON-GROUND           BINARY-LONG VALUE 1.
 01 WS-CREDITS             BINARY-LONG.
 01 WS-BX                  BINARY-LONG.
 01 WS-BY                  BINARY-LONG.
 01 WS-BZ                  BINARY-LONG.
 01 WS-BED-STATE           BINARY-LONG.
 01 WS-IS-BED              BINARY-LONG.
 LINKAGE SECTION.
 COPY PLAYPKT.
 01 L-ID                   BINARY-LONG.
 PROCEDURE DIVISION USING L-ID PLAY-SERVERBOUND.
     MOVE CN-PLAYER(L-ID) TO WS-ROW
     IF PSB-ACTION = 0
         CALL "END-CREDITS-RESPAWN" USING L-ID WS-CREDITS
     END-IF
     IF PSB-ACTION NOT = 0 OR PL-STATE(WS-ROW) NOT = PS-DEAD
         GOBACK
     END-IF
     CALL "MENU-FORCE-CLOSE" USING WS-ROW
     MOVE PS-ALIVE TO PL-STATE(WS-ROW)
     MOVE RULE-MAX-HEALTH TO PL-HEALTH(WS-ROW)
     MOVE RULE-MAX-FOOD TO PL-FOOD(WS-ROW)
     MOVE RULE-MAX-AIR TO PL-AIR(WS-ROW)
     MOVE RULE-START-SATURATION TO PL-SATURATION(WS-ROW)
     MOVE 0 TO PL-EXHAUSTION(WS-ROW) PL-HURT-COOLDOWN(WS-ROW) PL-RECOVER-TICKS(WS-ROW)
         PL-DEATH-CAUSE(WS-ROW) PL-KILLER-LENGTH(WS-ROW) PL-SPRINTING(WS-ROW)
         PL-EATING-ITEM(WS-ROW) PL-FLYING(WS-ROW) PL-LAST-HURT(WS-ROW)
     MOVE SPACES TO PL-KILLER-NAME(WS-ROW)
     CALL "BR-WORLD-READY"
*>   A bed spawn point holds only while a bed is still in its cell (33 section 5.2); a broken one is forgotten.
     IF BW-SPAWN-SET(WS-ROW) = 1 AND BW-SPAWN-BED(WS-ROW) = 1
         COMPUTE WS-BX = FUNCTION INTEGER(BW-SPAWN-X(WS-ROW))
         MOVE BW-SPAWN-Y(WS-ROW) TO WS-BY
         COMPUTE WS-BZ = FUNCTION INTEGER(BW-SPAWN-Z(WS-ROW))
         CALL "WORLD-GET-BLOCK" USING BW-SPAWN-DIM(WS-ROW) WS-BX WS-BY WS-BZ WS-BED-STATE
         CALL "WORLDSIM-BED-KEY" USING WS-BED-STATE WS-IS-BED
         IF WS-IS-BED = 0
             MOVE 0 TO BW-SPAWN-SET(WS-ROW) BW-SPAWN-BED(WS-ROW)
         END-IF
     END-IF
     IF BW-SPAWN-SET(WS-ROW) = 1
         MOVE BW-SPAWN-DIM(WS-ROW) TO PL-DIM(WS-ROW)
         MOVE BW-SPAWN-X(WS-ROW) TO PL-X(WS-ROW)
         MOVE BW-SPAWN-Y(WS-ROW) TO PL-Y(WS-ROW)
         MOVE 0 TO PM-FALL-DISTANCE(WS-ROW)
         IF BW-SPAWN-BED(WS-ROW) = 1
             COMPUTE PL-Y(WS-ROW) = BW-SPAWN-Y(WS-ROW) + 0.5625
             MOVE 0 TO PM-FALL-DISTANCE(WS-ROW)
         END-IF
         MOVE BW-SPAWN-Z(WS-ROW) TO PL-Z(WS-ROW)
         MOVE BW-SPAWN-YAW(WS-ROW) TO PL-YAW(WS-ROW)
         MOVE BW-SPAWN-PITCH(WS-ROW) TO PL-PITCH(WS-ROW)
     ELSE
         MOVE CW-DIM(1) TO PL-DIM(WS-ROW)
         MOVE CW-SPAWN-X TO PL-X(WS-ROW)
         MOVE CW-SPAWN-Y TO PL-Y(WS-ROW)
         MOVE 0 TO PM-FALL-DISTANCE(WS-ROW)
         MOVE CW-SPAWN-Z TO PL-Z(WS-ROW)
         MOVE CW-SPAWN-YAW TO PL-YAW(WS-ROW)
         MOVE 0 TO PL-PITCH(WS-ROW)
     END-IF
     MOVE 1 TO PL-ON-GROUND(WS-ROW)
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PLAY-RESPAWN-ROW" USING WS-ROW PL-DIM(WS-ROW) PL-MODE(WS-ROW) WS-KEEP PB-BUFFER
     CALL "CORE-SEND" USING L-ID PB-BUFFER
     CALL "PB-RESET" USING PB-BUFFER
     CALL "PLAY-ABILITIES-BUILD" USING PL-MODE(WS-ROW) PL-FLYING(WS-ROW) PB-BUFFER
     CALL "CORE-SEND" USING L-ID PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     CALL "PLAY-ARRIVE" USING L-ID
     CALL "CMD-TREE-SEND" USING WS-ROW
     CALL "ENTITY-VIEWER-FORGET" USING WS-ROW
     MOVE PL-DIM(WS-ROW) TO EN-DIM(PL-ENTITY-ROW(WS-ROW))
     CALL "ENTITY-MOVE" USING PL-ENTITY-ROW(WS-ROW) PL-X(WS-ROW) PL-Y(WS-ROW) PL-Z(WS-ROW)
         PL-YAW(WS-ROW) PL-PITCH(WS-ROW) WS-ON-GROUND
     CALL "ENTITY-VIEWER-REFRESH" USING WS-ROW
     GOBACK.
 END PROGRAM HEALTH-RESPAWN.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-TICK.
*> No parameters; called once per tick (step 4 of standin §9.5): the hurt cooldown and recovery
*> rules above, for every alive player (each player's rules touch only that player).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY RULES.
 01 WS-ROW                 BINARY-LONG.
 PROCEDURE DIVISION.
     PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > CORE-MAX-PLAYERS
         IF PL-USED(WS-ROW) = 1 AND PL-STATE(WS-ROW) = PS-ALIVE
             IF PL-HURT-COOLDOWN(WS-ROW) > 0
                 SUBTRACT 1 FROM PL-HURT-COOLDOWN(WS-ROW)
             END-IF
             CALL "HUNGER-TICK" USING WS-ROW
         END-IF
         IF PL-USED(WS-ROW) = 1 AND PL-STATE(WS-ROW) = PS-ALIVE
             CALL "WEATHER-HAIL-PLAYER" USING WS-ROW
             CALL "BREATH-TICK" USING WS-ROW
             CALL "PLAYER-FIRE-TICK" USING WS-ROW
             CALL "BRUSH-TICK" USING WS-ROW
         END-IF
     END-PERFORM
     CALL "EFFECTS-TICK"
     GOBACK.
 END PROGRAM HEALTH-TICK.
