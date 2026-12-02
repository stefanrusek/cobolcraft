*> The combat rules wired into the play path (docs/protocol/17 sections 4.1 to 4.7 and 5.1; US14): the Attack packet with a standard-set tool, the hurt
*> pipeline of a player victim (hurt window, armor, toughness, Resistance, Protection) and the durability of the weapon and of the worn armor. The
*> formulas are the programs of tools-combat.cob, tools-armor.cob and tools-durability.cob; the enchantment numbers are parsed from the registry rows
*> (ench-load.cob).
*>   COMBAT-ENCHANT-SUM USING item stack handle, component key (PIC X(48)), ENCH-CTX, start (ten-thousandths), result out: folds the component over
*>     every enchantment of the stack (each level above 0 of the enchantment registry)
*>   COMBAT-ARMOR-STATS USING player row, ENCH-CTX, armor out (points), toughness out (thousandths), knockback resistance out (thousandths),
*>     protection out (ten-thousandths of points): the worn armor of the row (MN-EQUIP slots 1 to 4)
*>   COMBAT-EQUIP-HURT USING player row, equipment slot 1 to 4, amount: hurtAndBreak of a worn armor piece (Unbreaking, break at max_damage),
*>     Container Set Slot of the container slot (8 - slot + ... : boots 8, leggings 7, chestplate 6, helmet 5)
*>   HEALTH-HURT USING player row, amount (thousandths), cause (RULES.cpy CAUSE-*), source entity id (0 none), attacker player row (0 none), result out
*>     (0 ignored, 1 a fresh hit, 2 only the excess over lastHurt): the damage rules of 4.4 and 4.7 in thousandths of a point (HEALTH-DAMAGE is
*>     this program over whole points). Armor, Resistance and Protection apply to CAUSE-PLAYER; the other causes bypass armor (17 section 4.12)
*>   COMBAT-ATTACK USING attacker player row, target entity row: the attack of 4.2 for the standard set: the attack strength scale, the base
*>     damage of the held item, the damage enchantments, critical hit, hurt of a player target (or HEALTH-MOB-DAMAGE for any other entity row),
*>     knockback, and the durability of the held tool. Called by HEALTH-ATTACK when the open content set is not the cobolcraft set
*>   COMBAT-TICKER-RESET USING player row: the attack strength ticker restarts (a changed held slot)

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-TICKER-RESET.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTOOLS.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     MOVE PL-ENTITY-ID(L-ROW) TO TS-OWNER(L-ROW)
     COMPUTE TS-LAST-ATTACK(L-ROW) = CW-TICKS + 1
     GOBACK.
 END PROGRAM COMBAT-TICKER-RESET.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-ENCHANT-SUM.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CONTENT.
 01 WS-REGISTRY            PIC X(112) VALUE "enchantment".
 01 WS-COUNT               BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-VALUE               BINARY-LONG.
 01 WS-NEXT                BINARY-LONG.
 01 WS-FOLD-STATUS         BINARY-LONG.
 LINKAGE SECTION.
 COPY ENCHCTX REPLACING LEADING ==EC-== BY ==LC-==.
 01 L-HANDLE               BINARY-LONG.
 01 L-COMPONENT            PIC X(48).
 01 L-START                BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-HANDLE L-COMPONENT ENCH-CTX L-START L-RESULT.
     MOVE L-START TO L-RESULT
     IF L-HANDLE = 0
         GOBACK
     END-IF
     CALL "CONTENT-REGISTRY-COUNT" USING WS-REGISTRY WS-COUNT WS-STATUS
     MOVE L-START TO WS-VALUE
     PERFORM VARYING WS-ID FROM 0 BY 1 UNTIL WS-ID >= WS-COUNT
         CALL "SP-ENCHANT-LEVEL" USING L-HANDLE WS-ID WS-LEVEL
         IF WS-LEVEL > 0
             CALL "ENCH-FOLD" USING WS-ID L-COMPONENT WS-LEVEL ENCH-CTX WS-VALUE WS-NEXT WS-FOLD-STATUS
             MOVE WS-NEXT TO WS-VALUE
         END-IF
     END-PERFORM
     MOVE WS-VALUE TO L-RESULT
     GOBACK.
 END PROGRAM COMBAT-ENCHANT-SUM.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-ARMOR-STATS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CMENU.
 COPY CITEMS.
 01 WS-WORN.
    05 WS-WORN-KEY         PIC X(48) OCCURS 5 TIMES.
 01 WS-SLOT                BINARY-LONG.
 01 WS-ITEM                BINARY-LONG.
 01 WS-TENTHS-T            BINARY-LONG.
 01 WS-TENTHS-K            BINARY-LONG.
 01 WS-COMPONENT           PIC X(48) VALUE "minecraft:damage_protection".
 01 WS-NEXT                BINARY-LONG.
 LINKAGE SECTION.
 COPY ENCHCTX REPLACING LEADING ==EC-== BY ==LC-==.
 01 L-ROW                  BINARY-LONG.
 01 L-ARMOR                BINARY-LONG.
 01 L-TOUGHNESS            BINARY-LONG.
 01 L-KNOCKBACK            BINARY-LONG.
 01 L-PROTECTION           BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW ENCH-CTX L-ARMOR L-TOUGHNESS L-KNOCKBACK L-PROTECTION.
     MOVE 0 TO L-ARMOR L-TOUGHNESS L-KNOCKBACK L-PROTECTION
     MOVE SPACES TO WS-WORN
     PERFORM VARYING WS-SLOT FROM 1 BY 1 UNTIL WS-SLOT > 4
         MOVE MN-EQUIP-ITEM(L-ROW, WS-SLOT) TO WS-ITEM
         IF MN-EQUIP-COUNT(L-ROW, WS-SLOT) > 0 AND WS-ITEM > 0 AND WS-ITEM < IT-COUNT
             MOVE IT-KEY(WS-ITEM + 1) TO WS-WORN-KEY(WS-SLOT)
             CALL "COMBAT-ENCHANT-SUM" USING MN-EQUIP-VAR(L-ROW, WS-SLOT) WS-COMPONENT ENCH-CTX L-PROTECTION WS-NEXT
             MOVE WS-NEXT TO L-PROTECTION
         END-IF
     END-PERFORM
     CALL "TOOL-ARMOR-TOTAL" USING WS-WORN L-ARMOR WS-TENTHS-T WS-TENTHS-K
     COMPUTE L-TOUGHNESS = WS-TENTHS-T * 100
     COMPUTE L-KNOCKBACK = WS-TENTHS-K * 100
     GOBACK.
 END PROGRAM COMBAT-ARMOR-STATS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-EQUIP-HURT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CMENU.
 01 WS-HANDLE              BINARY-LONG.
 01 WS-DAMAGE              BINARY-LONG.
 01 WS-MAX                 BINARY-LONG.
 01 WS-NEW                 BINARY-LONG.
 01 WS-NEXT                BINARY-LONG.
 01 WS-BROKE               BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-ID                  BINARY-LONG.
 01 WS-LEFT                BINARY-LONG.
 01 WS-ARMOR               BINARY-LONG VALUE 1.
 01 WS-KEY                 PIC X(112) VALUE "minecraft:unbreaking".
 01 WS-MENU-SLOT           BINARY-LONG.
 01 WS-CREATIVE            BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-SLOT                 BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-SLOT L-AMOUNT.
     IF MN-EQUIP-COUNT(L-ROW, L-SLOT) = 0
         GOBACK
     END-IF
     MOVE MN-EQUIP-VAR(L-ROW, L-SLOT) TO WS-HANDLE
     CALL "SP-GET-MAX-DAMAGE" USING MN-EQUIP-ITEM(L-ROW, L-SLOT) WS-HANDLE WS-MAX
     IF WS-MAX = 0
         GOBACK
     END-IF
     CALL "TOOL-ENCHANT-ID" USING WS-KEY WS-ID
     MOVE 0 TO WS-LEVEL
     IF WS-ID >= 0
         CALL "SP-ENCHANT-LEVEL" USING WS-HANDLE WS-ID WS-LEVEL
     END-IF
     CALL "TOOL-UNBREAKING-APPLY" USING L-AMOUNT WS-LEVEL WS-ARMOR WS-LEFT
     CALL "SP-GET-DAMAGE" USING MN-EQUIP-ITEM(L-ROW, L-SLOT) WS-HANDLE WS-DAMAGE
     MOVE PL-MODE(L-ROW) TO WS-CREATIVE
     CALL "TOOL-DAMAGE-STACK" USING WS-DAMAGE WS-MAX WS-LEFT WS-CREATIVE WS-NEW WS-BROKE WS-NEXT
     IF WS-NEW NOT = WS-DAMAGE
         CALL "SP-SET-DAMAGE" USING WS-HANDLE WS-NEW
         MOVE WS-HANDLE TO MN-EQUIP-VAR(L-ROW, L-SLOT)
     END-IF
     IF WS-BROKE = 1
         MOVE 0 TO MN-EQUIP-COUNT(L-ROW, L-SLOT) MN-EQUIP-VAR(L-ROW, L-SLOT)
     END-IF
     IF MN-WINDOW(L-ROW) = 0
         COMPUTE WS-MENU-SLOT = 9 - L-SLOT
         IF L-SLOT = 5
             MOVE 45 TO WS-MENU-SLOT
         END-IF
         CALL "MENU-SLOT-SEND" USING PL-CONN(L-ROW) WS-MENU-SLOT
     END-IF
     GOBACK.
 END PROGRAM COMBAT-EQUIP-HURT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-TS-CHECK.
*> USING player row: the tool state entry of the row belongs to the player in it (a row another player took over starts empty).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTOOLS.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     IF TS-OWNER(L-ROW) NOT = PL-ENTITY-ID(L-ROW)
         MOVE PL-ENTITY-ID(L-ROW) TO TS-OWNER(L-ROW)
         MOVE 0 TO TS-LAST-ATTACK(L-ROW) TS-LAST-HURT(L-ROW) TS-BLOCK-START(L-ROW) TS-BLOCK-HAND(L-ROW)
             TS-SHIELD-COOLDOWN(L-ROW) TS-USE-START(L-ROW) TS-USE-ITEM(L-ROW) TS-GLIDE-TICKS(L-ROW) TS-GLIDE-LAST-X(L-ROW) TS-GLIDE-LAST-Y(L-ROW) TS-GLIDE-LAST-Z(L-ROW) TS-SPIN-TICKS(L-ROW) TS-CLICK-TICK(L-ROW)
             TS-HORN-COOLDOWN(L-ROW) TS-HORN-USE-START(L-ROW) TS-HORN-USE-HAND(L-ROW) TS-LIVING-SENT(L-ROW)
     END-IF
     GOBACK.
 END PROGRAM COMBAT-TS-CHECK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-BLOCK-RAISE.
*> USING player row, hand (0 the held slot, 1 the off-hand): Use Item with a shield (17 section 3.6): the shield is raised unless it is on its
*> disable cooldown or already up; it blocks from the 5th tick of use. Raising it is LivingEntity.startUsingItem: item_interact_start at the player (30-8 14.3.8).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTOOLS.
 01 WS-EV-START            PIC X(32) VALUE "item_interact_start".
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-HAND                 BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-HAND.
     CALL "COMBAT-TS-CHECK" USING L-ROW
     IF TS-BLOCK-START(L-ROW) = 0 AND CW-TICKS + 1 >= TS-SHIELD-COOLDOWN(L-ROW)
         COMPUTE TS-BLOCK-START(L-ROW) = CW-TICKS + 1
         MOVE L-HAND TO TS-BLOCK-HAND(L-ROW)
         CALL "GAME-EVENT-AT" USING WS-EV-START PL-ENTITY-ROW(L-ROW)
     END-IF
     GOBACK.
 END PROGRAM COMBAT-BLOCK-RAISE.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-BLOCK-LOWER.
*> USING player row: Player Action release (the use ends): the shield is down. A shield that was up ends its use: LivingEntity.stopUsingItem, item_interact_finish at the player (30-8 14.3.8).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTOOLS.
 01 WS-EV-FINISH           PIC X(32) VALUE "item_interact_finish".
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW.
     CALL "COMBAT-TS-CHECK" USING L-ROW
     IF TS-BLOCK-START(L-ROW) > 0
         CALL "GAME-EVENT-AT" USING WS-EV-FINISH PL-ENTITY-ROW(L-ROW)
     END-IF
     MOVE 0 TO TS-BLOCK-START(L-ROW)
     GOBACK.
 END PROGRAM COMBAT-BLOCK-LOWER.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-SHIELD-POS.
*> USING victim player row, attacker x and z (FLOAT-LONG), amount in and out (thousandths), blocked out: 17 section 3.6 for an attacker at that position. A raised shield (5 ticks of use) with the attacker
*> in front of it (angle at most 90 degrees) blocks the whole hit: the amount becomes 0, the shield wears floor(1 + damage) from 3.0 on, and a hit
*> with an axe disables the shield for 100 ticks. The hit does no further damage (no window, no knockback).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CMENU.
 COPY CTOOLS.
 01 WS-KEY                 PIC X(48).
 01 WS-LEN                 BINARY-LONG.
 01 WS-USED                BINARY-LONG.
 01 WS-BLOCKING            BINARY-LONG.
 01 WS-YAW                 BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-HAS                 BINARY-LONG VALUE 1.
 01 WS-INSIDE              BINARY-LONG.
 01 WS-BYPASSED            BINARY-LONG VALUE 0.
 01 WS-PIERCING            BINARY-LONG VALUE 0.
 01 WS-BLOCKED             BINARY-LONG.
 01 WS-REMAINING           BINARY-LONG.
 01 WS-WEAR                BINARY-LONG.
 01 WS-PUSH                BINARY-LONG.
 01 WS-BROKE               BINARY-LONG.
 01 WS-DISABLE-SECONDS     BINARY-LONG VALUE 5000.
 01 WS-DISABLE-SCALE       BINARY-LONG VALUE 1000.
 01 WS-COOLDOWN            BINARY-LONG.
 01 WS-SLOT5               BINARY-LONG VALUE 5.
 LINKAGE SECTION.
 01 L-VICTIM               BINARY-LONG.
 01 L-AX                   FLOAT-LONG.
 01 L-AZ                   FLOAT-LONG.
 01 L-AMOUNT               BINARY-LONG.
 01 L-BLOCKED              BINARY-LONG.
 PROCEDURE DIVISION USING L-VICTIM L-AX L-AZ L-AMOUNT L-BLOCKED.
     MOVE 0 TO L-BLOCKED
     CALL "COMBAT-TS-CHECK" USING L-VICTIM
     IF TS-BLOCK-START(L-VICTIM) = 0
         GOBACK
     END-IF
     MOVE SPACES TO WS-KEY
     IF TS-BLOCK-HAND(L-VICTIM) = 0
         IF PL-SLOT-COUNT(L-VICTIM, PL-HELD(L-VICTIM) + 1) > 0
             CALL "TOOLUSE-KEY" USING PL-SLOT-ITEM(L-VICTIM, PL-HELD(L-VICTIM) + 1) WS-KEY
         END-IF
     ELSE
         IF MN-EQUIP-COUNT(L-VICTIM, 5) > 0
             CALL "TOOLUSE-KEY" USING MN-EQUIP-ITEM(L-VICTIM, 5) WS-KEY
         END-IF
     END-IF
     IF WS-KEY NOT = "shield"
         MOVE 0 TO TS-BLOCK-START(L-VICTIM)
         GOBACK
     END-IF
     COMPUTE WS-USED = CW-TICKS + 1 - TS-BLOCK-START(L-VICTIM)
     CALL "TOOL-SHIELD-BLOCKING" USING WS-USED WS-BLOCKING
     COMPUTE WS-YAW ROUNDED = PL-YAW(L-VICTIM)
     COMPUTE WS-DX ROUNDED = (L-AX - PL-X(L-VICTIM)) * 1000
     COMPUTE WS-DZ ROUNDED = (L-AZ - PL-Z(L-VICTIM)) * 1000
     CALL "TOOL-SHIELD-ANGLE" USING WS-HAS WS-YAW WS-DX WS-DZ WS-INSIDE
     CALL "TOOL-SHIELD-RESOLVE" USING L-AMOUNT WS-BYPASSED WS-PIERCING WS-BLOCKING WS-INSIDE WS-BLOCKED WS-REMAINING
         WS-WEAR WS-PUSH
     IF WS-BLOCKED = 0
         GOBACK
     END-IF
     MOVE WS-REMAINING TO L-AMOUNT
     MOVE 1 TO L-BLOCKED
     IF WS-WEAR > 0
         IF TS-BLOCK-HAND(L-VICTIM) = 0
             CALL "TOOL-HURT-STACK" USING PL-CONN(L-VICTIM) PL-HELD(L-VICTIM) WS-WEAR WS-BROKE
         ELSE
             CALL "COMBAT-EQUIP-HURT" USING L-VICTIM WS-SLOT5 WS-WEAR
         END-IF
     END-IF
     GOBACK.
 END PROGRAM COMBAT-SHIELD-POS.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-SHIELD.
*> USING victim player row, attacker player row, amount in and out (thousandths): 17 section 3.6 (COMBAT-SHIELD-POS for the block); a blocking hit with an axe disables the shield for 100 ticks.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CTOOLS.
 01 WS-KEY                 PIC X(48).
 01 WS-LEN                 BINARY-LONG.
 01 WS-BLOCKED             BINARY-LONG.
 01 WS-DISABLE-SECONDS     BINARY-LONG VALUE 5000.
 01 WS-DISABLE-SCALE       BINARY-LONG VALUE 1000.
 01 WS-COOLDOWN            BINARY-LONG.
 LINKAGE SECTION.
 01 L-VICTIM               BINARY-LONG.
 01 L-ATTACKER             BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 PROCEDURE DIVISION USING L-VICTIM L-ATTACKER L-AMOUNT.
     CALL "COMBAT-SHIELD-POS" USING L-VICTIM PL-X(L-ATTACKER) PL-Z(L-ATTACKER) L-AMOUNT WS-BLOCKED
     IF WS-BLOCKED = 0
         GOBACK
     END-IF
     MOVE SPACES TO WS-KEY
     IF PL-SLOT-COUNT(L-ATTACKER, PL-HELD(L-ATTACKER) + 1) > 0
         CALL "TOOLUSE-KEY" USING PL-SLOT-ITEM(L-ATTACKER, PL-HELD(L-ATTACKER) + 1) WS-KEY
     END-IF
     COMPUTE WS-LEN = FUNCTION LENGTH(FUNCTION TRIM(WS-KEY))
     IF WS-LEN >= 4
         IF WS-KEY(WS-LEN - 3:4) = "_axe" AND NOT (WS-LEN >= 8 AND WS-KEY(WS-LEN - 7:8) = "_pickaxe")
             CALL "TOOL-SHIELD-DISABLE" USING WS-DISABLE-SECONDS WS-DISABLE-SCALE WS-COOLDOWN
             COMPUTE TS-SHIELD-COOLDOWN(L-VICTIM) = CW-TICKS + 1 + WS-COOLDOWN
             MOVE 0 TO TS-BLOCK-START(L-VICTIM)
         END-IF
     END-IF
     GOBACK.
 END PROGRAM COMBAT-SHIELD.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-TOTEM.
*> USING player row, cause: LivingEntity.checkTotemDeathProtection (17 section 4.10) for a player whose health ran out (HEALTH-HURT calls it before the death): a totem_of_undying in either hand
*> (the main hand first) that the damage may not bypass (void and /kill bypass invulnerability) shrinks by 1 (TOOL-TOTEM-USE; creative cannot be hurt but by the bypassing void, so the
*> keep rule never applies here), health becomes 1.0, all effects go, Regeneration II 900, Absorption II 100 and Fire Resistance I 800 are applied (TOOL-TOTEM-EFFECT), Entity Event 35 goes
*> to the player and the viewers and item_interact_finish is posted at the player (30-8 14.3.8: "after a totem triggered"). The item_used statistic and the advancement trigger are not kept.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CMENU.
 COPY RULES.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-KEY                 PIC X(48).
 01 WS-MAIN                BINARY-LONG.
 01 WS-OFF                 BINARY-LONG.
 01 WS-CREATIVE            BINARY-LONG VALUE 0.
 01 WS-BYPASS              BINARY-LONG.
 01 WS-SAVED               BINARY-LONG.
 01 WS-HAND                BINARY-LONG.
 01 WS-HEALTH              BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-WHERE               BINARY-LONG.
 01 WS-INDEX               BINARY-LONG.
 01 WS-AMP                 BINARY-LONG.
 01 WS-DUR                 BINARY-LONG.
 01 WS-EFFECT              BINARY-LONG.
 01 WS-EFFECT-IDS.
    05 FILLER              BINARY-LONG VALUE 9.
    05 FILLER              BINARY-LONG VALUE 21.
    05 FILLER              BINARY-LONG VALUE 11.
 01 WS-EFFECT-ID REDEFINES WS-EFFECT-IDS.
    05 WS-EID              BINARY-LONG OCCURS 3 TIMES.
 01 WS-FLAGS               BINARY-LONG VALUE 6.
 01 WS-EVENT               BINARY-LONG.
 01 WS-EV-FINISH           PIC X(32) VALUE "item_interact_finish".
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-CAUSE                BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-CAUSE.
     MOVE 0 TO WS-MAIN WS-OFF WS-BYPASS
     COMPUTE WS-SLOT = PL-HELD(L-ROW) + 1
     IF PL-SLOT-COUNT(L-ROW, WS-SLOT) > 0
         CALL "TOOLUSE-KEY" USING PL-SLOT-ITEM(L-ROW, WS-SLOT) WS-KEY
         IF WS-KEY = "totem_of_undying"
             MOVE 1 TO WS-MAIN
         END-IF
     END-IF
     IF MN-EQUIP-COUNT(L-ROW, 5) > 0
         CALL "TOOLUSE-KEY" USING MN-EQUIP-ITEM(L-ROW, 5) WS-KEY
         IF WS-KEY = "totem_of_undying"
             MOVE 1 TO WS-OFF
         END-IF
     END-IF
     IF L-CAUSE = CAUSE-VOID OR L-CAUSE = CAUSE-COMMAND
         MOVE 1 TO WS-BYPASS
     END-IF
     CALL "TOOL-TOTEM-USE" USING WS-MAIN WS-OFF WS-CREATIVE WS-BYPASS WS-SAVED WS-HAND WS-HEALTH
     IF WS-SAVED = 0
         GOBACK
     END-IF
     EVALUATE WS-HAND
         WHEN 1
             MOVE 2 TO WS-WHERE
             CALL "RANGED-TAKE-AMMO" USING L-ROW WS-WHERE WS-SLOT
         WHEN OTHER
             MOVE 1 TO WS-WHERE
             CALL "RANGED-TAKE-AMMO" USING L-ROW WS-WHERE WS-SLOT
     END-EVALUATE
     COMPUTE PL-HEALTH(L-ROW) = WS-HEALTH / 1000
     CALL "EFFECT-CLEAR-ALL" USING L-ROW
     PERFORM VARYING WS-INDEX FROM 1 BY 1 UNTIL WS-INDEX > 3
         CALL "TOOL-TOTEM-EFFECT" USING WS-INDEX WS-KEY WS-AMP WS-DUR
         MOVE WS-EID(WS-INDEX) TO WS-EFFECT
         CALL "EFFECT-ADD" USING L-ROW WS-EFFECT WS-AMP WS-DUR WS-FLAGS
     END-PERFORM
     CALL "TOOL-TOTEM-EVENT" USING WS-EVENT
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "ENTITY-EVENT-BUILD" USING PL-ENTITY-ID(L-ROW) WS-EVENT PB-BUFFER
     CALL "CORE-SEND" USING PL-CONN(L-ROW) PB-BUFFER
     CALL "HEALTH-VIEWERS-SEND" USING PL-ENTITY-ROW(L-ROW) PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     CALL "GAME-EVENT-AT" USING WS-EV-FINISH PL-ENTITY-ROW(L-ROW)
     GOBACK.
 END PROGRAM COMBAT-TOTEM.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. HEALTH-HURT.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CMENU.
 COPY RULES.
 COPY PROTO.
 COPY CTOOLS.
 COPY ENCHCTX.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-EVENT-DAMAGE        PIC X(32) VALUE "entity_damage".
 01 WS-ROW                 BINARY-LONG.
 01 WS-SOURCE              BINARY-LONG.
 01 WS-CAUSE               BINARY-LONG.
 01 WS-ATTACKER            BINARY-LONG.
 01 WS-APPLY               BINARY-LONG.
 01 WS-FRESH               BINARY-LONG.
 01 WS-TAKEN               BINARY-LONG.
 01 WS-EXHAUST             FLOAT-LONG.
 01 WS-ARMOR               BINARY-LONG.
 01 WS-TOUGHNESS           BINARY-LONG.
 01 WS-KNOCKBACK           BINARY-LONG.
 01 WS-PROTECTION          BINARY-LONG.
 01 WS-POINTS              BINARY-LONG.
 01 WS-RESISTANCE          BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-RESISTANCE-ID       BINARY-LONG VALUE 10.
 01 WS-DIFFICULTY          BINARY-LONG VALUE 0.
 01 WS-SCALES              BINARY-LONG VALUE 0.
 01 WS-BLOCKED             BINARY-LONG VALUE 0.
 01 WS-BYPASS-ARMOR        BINARY-LONG VALUE 0.
 01 WS-BYPASS-RESIST       BINARY-LONG VALUE 0.
 01 WS-BYPASS-EFFECTS      BINARY-LONG VALUE 0.
 01 WS-ABSORPTION          BINARY-LONG VALUE 0.
 01 WS-NEW-ABSORPTION      BINARY-LONG.
 01 WS-WEAR                BINARY-LONG.
 01 WS-SLOT                BINARY-LONG.
 01 WS-IN                  BINARY-LONG.
 01 WS-LOST                BINARY-LONG.
 01 WS-DTYPE               BINARY-LONG.
 01 WS-HANDLE              BINARY-LONG.
 01 WS-WEAPON              PIC X(64).
 01 WS-RULE-BLOCKED        BINARY-LONG.
 01 WS-MOB                 BINARY-LONG.
 01 WS-N                   BINARY-LONG.
 01 WS-AX                  FLOAT-LONG.
 01 WS-AZ                  FLOAT-LONG.
 01 WS-SHIELDED            BINARY-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-AMOUNT               BINARY-LONG.
 01 L-CAUSE                BINARY-LONG.
 01 L-SOURCE               BINARY-LONG.
 01 L-ATTACKER             BINARY-LONG.
 01 L-RESULT               BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-AMOUNT L-CAUSE L-SOURCE L-ATTACKER L-RESULT.
     MOVE 0 TO L-RESULT
     MOVE L-ROW TO WS-ROW
     IF PL-STATE(WS-ROW) NOT = PS-ALIVE
         GOBACK
     END-IF
*>   Creative players are hurt by the void too (bypasses_invulnerability, 17 section 4.12); every other mode but survival is not hurt.
     IF PL-MODE(WS-ROW) NOT = 0 AND NOT (PL-MODE(WS-ROW) = 1 AND L-CAUSE = CAUSE-VOID)
         GOBACK
     END-IF
     CALL "HURT-RULE-BLOCKED" USING L-CAUSE L-ATTACKER WS-RULE-BLOCKED
     IF WS-RULE-BLOCKED = 1
         GOBACK
     END-IF
     CALL "COMBAT-TS-CHECK" USING WS-ROW
     MOVE L-AMOUNT TO WS-IN
     IF L-CAUSE = CAUSE-PLAYER AND L-ATTACKER > 0
         CALL "COMBAT-SHIELD" USING WS-ROW L-ATTACKER WS-IN
         IF WS-IN <= 0
             GOBACK
         END-IF
     END-IF
*>   A mob's melee hit (the source is the mob's entity id) meets a raised shield the same way (17 section 3.6); a ravager whose hit is blocked may be stunned (20 section 13.6).
     IF L-CAUSE = CAUSE-MOB AND L-SOURCE > 0
         MOVE 0 TO WS-MOB
         PERFORM VARYING WS-N FROM 1 BY 1 UNTIL WS-N > EN-COUNT OR WS-MOB > 0
             IF EN-USED(WS-N) = 1 AND EN-ID(WS-N) = L-SOURCE AND EN-PLAYER(WS-N) = 0
                 MOVE WS-N TO WS-MOB
             END-IF
         END-PERFORM
         IF WS-MOB > 0
             MOVE EN-X(WS-MOB) TO WS-AX
             MOVE EN-Z(WS-MOB) TO WS-AZ
             CALL "COMBAT-SHIELD-POS" USING WS-ROW WS-AX WS-AZ WS-IN WS-SHIELDED
             IF WS-SHIELDED = 1
                 CALL "RAVAGER-BLOCKED" USING WS-MOB WS-ROW
                 IF WS-IN <= 0
                     GOBACK
                 END-IF
             END-IF
         END-IF
     END-IF
     IF PL-HURT-COOLDOWN(WS-ROW) > RULE-HURT-FRESH AND WS-IN <= TS-LAST-HURT(WS-ROW)
         GOBACK
     END-IF
     MOVE L-CAUSE TO WS-CAUSE
     MOVE L-ATTACKER TO WS-ATTACKER
     MOVE 0 TO WS-SOURCE
     IF L-SOURCE > 0
         COMPUTE WS-SOURCE = L-SOURCE + 1
     END-IF
     MOVE 1 TO WS-FRESH
     MOVE WS-IN TO WS-APPLY
     IF PL-HURT-COOLDOWN(WS-ROW) > RULE-HURT-FRESH
         MOVE 0 TO WS-FRESH
         COMPUTE WS-APPLY = WS-IN - TS-LAST-HURT(WS-ROW)
     END-IF
     MOVE WS-IN TO TS-LAST-HURT(WS-ROW)
     COMPUTE PL-LAST-HURT(WS-ROW) = WS-IN / 1000
     MOVE WS-APPLY TO WS-TAKEN
     IF WS-CAUSE = CAUSE-PLAYER OR WS-CAUSE = CAUSE-MOB OR WS-CAUSE = CAUSE-EXPLOSION OR WS-CAUSE = CAUSE-ARROW
             OR WS-CAUSE = CAUSE-MAGIC OR WS-CAUSE = CAUSE-INDIRECT-MAGIC OR WS-CAUSE = CAUSE-SONIC-BOOM OR WS-CAUSE = CAUSE-WIND-CHARGE
         MOVE 1 TO EC-DIRECT
         EVALUATE WS-CAUSE
             WHEN CAUSE-WIND-CHARGE
                 MOVE "wind_charge" TO EC-DAMAGE-KEY
             WHEN CAUSE-MAGIC
                 MOVE "magic" TO EC-DAMAGE-KEY
             WHEN CAUSE-INDIRECT-MAGIC
                 MOVE "indirect_magic" TO EC-DAMAGE-KEY
             WHEN CAUSE-SONIC-BOOM
                 MOVE "sonic_boom" TO EC-DAMAGE-KEY
             WHEN CAUSE-MOB
                 MOVE "mob_attack" TO EC-DAMAGE-KEY
             WHEN CAUSE-EXPLOSION
                 MOVE "explosion" TO EC-DAMAGE-KEY
             WHEN CAUSE-ARROW
                 MOVE "arrow" TO EC-DAMAGE-KEY
             WHEN OTHER
                 MOVE "player_attack" TO EC-DAMAGE-KEY
         END-EVALUATE
         MOVE -1 TO EC-VICTIM-ID
         MOVE "player" TO EC-VICTIM-KEY
         CALL "COMBAT-ARMOR-STATS" USING WS-ROW ENCH-CTX WS-ARMOR WS-TOUGHNESS WS-KNOCKBACK WS-PROTECTION
         COMPUTE WS-POINTS = WS-PROTECTION / 10000
*>       Magic, indirect magic and the sonic boom are in the tag bypasses_armor; the sonic boom is also in bypasses_enchantments (20 sections 13.3.1 and 15.3). Resistance applies to all three.
         MOVE 0 TO WS-BYPASS-ARMOR
         IF WS-CAUSE = CAUSE-MAGIC OR WS-CAUSE = CAUSE-INDIRECT-MAGIC OR WS-CAUSE = CAUSE-SONIC-BOOM
             MOVE 1 TO WS-BYPASS-ARMOR
         END-IF
         IF WS-CAUSE = CAUSE-SONIC-BOOM
             MOVE 0 TO WS-POINTS
         END-IF
         CALL "EFFECT-LEVEL" USING WS-ROW WS-RESISTANCE-ID WS-LEVEL WS-TICKS
         COMPUTE WS-RESISTANCE = WS-LEVEL - 1
         IF WS-ARMOR > 0 OR WS-POINTS > 0 OR WS-RESISTANCE >= 0
             CALL "TOOL-HURT-PIPELINE" USING WS-APPLY WS-DIFFICULTY WS-SCALES WS-BLOCKED WS-ARMOR WS-TOUGHNESS WS-BYPASS-ARMOR
                 WS-RESISTANCE WS-BYPASS-RESIST WS-BYPASS-EFFECTS WS-POINTS WS-ABSORPTION WS-TAKEN WS-NEW-ABSORPTION WS-WEAR
             IF WS-ARMOR > 0
                 PERFORM VARYING WS-SLOT FROM 1 BY 1 UNTIL WS-SLOT > 4
                     CALL "COMBAT-EQUIP-HURT" USING WS-ROW WS-SLOT WS-WEAR
                 END-PERFORM
             END-IF
         END-IF
     END-IF
     MOVE 1 TO L-RESULT
     IF WS-FRESH = 0
         MOVE 2 TO L-RESULT
     END-IF
     IF L-ATTACKER > 0 AND WS-CAUSE = CAUSE-PLAYER
         MOVE PL-NAME(L-ATTACKER) TO PL-CREDIT-NAME(WS-ROW)
         MOVE PL-NAME-LENGTH(L-ATTACKER) TO PL-CREDIT-LENGTH(WS-ROW)
         MOVE CW-TICKS TO PL-CREDIT-TICK(WS-ROW)
         MOVE PL-SLOT-VAR(L-ATTACKER, PL-HELD(L-ATTACKER) + 1) TO WS-HANDLE
         CALL "SP-GET-NAME" USING WS-HANDLE WS-WEAPON PL-KILLER-ITEM-LENGTH(WS-ROW)
         MOVE WS-WEAPON TO PL-KILLER-ITEM(WS-ROW)
     END-IF
     MOVE 0 TO WS-EXHAUST
     IF WS-CAUSE <= CAUSE-COUNT
         COMPUTE WS-EXHAUST = RULE-CAUSE-EXHAUST(WS-CAUSE) / 1000
     END-IF
     CALL "HUNGER-EXHAUST" USING WS-ROW WS-EXHAUST
     COMPUTE PL-HEALTH(WS-ROW) = FUNCTION MAX(0, PL-HEALTH(WS-ROW) - WS-TAKEN / 1000)
*>   Player.actuallyHurt fires the game event entity_damage with the hurt entity as the source (17 section 4); a hit that is entirely absorbed (nothing left after armor, enchantments and absorption) posts none (30-8 14.3.2).
     IF PL-ENTITY-ROW(WS-ROW) > 0 AND WS-TAKEN > 0
         CALL "GAME-EVENT-AT" USING WS-EVENT-DAMAGE PL-ENTITY-ROW(WS-ROW)
     END-IF
     IF L-ATTACKER > 0 AND WS-CAUSE = CAUSE-PLAYER
         COMPUTE WS-LOST = WS-TAKEN / 1000
         CALL "PARTICLE-HIT-PLAYER" USING WS-ROW WS-LOST
     END-IF
     IF WS-FRESH = 1
         MOVE RULE-HURT-WINDOW TO PL-HURT-COOLDOWN(WS-ROW)
         CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
         CALL "DAMAGE-TYPE-ID" USING WS-CAUSE WS-DTYPE
         CALL "DAMAGE-EVENT-BUILD" USING PL-ENTITY-ID(WS-ROW) WS-DTYPE WS-SOURCE
             PB-BUFFER
         CALL "CORE-SEND" USING PL-CONN(WS-ROW) PB-BUFFER
         CALL "HEALTH-VIEWERS-SEND" USING PL-ENTITY-ROW(WS-ROW) PB-BUFFER
         CALL "PB-RESET" USING PB-BUFFER
         CALL "HURT-ANIMATION-BUILD" USING PL-ENTITY-ID(WS-ROW) PB-BUFFER
         CALL "CORE-SEND" USING PL-CONN(WS-ROW) PB-BUFFER
         CALL "HEALTH-VIEWERS-SEND" USING PL-ENTITY-ROW(WS-ROW) PB-BUFFER
         CALL "PB-FREE" USING PB-BUFFER
     END-IF
     IF PL-HEALTH(WS-ROW) <= 0
         CALL "COMBAT-TOTEM" USING WS-ROW WS-CAUSE
     END-IF
     CALL "HEALTH-SEND" USING WS-ROW
     IF PL-HEALTH(WS-ROW) <= 0
         CALL "HEALTH-DIE" USING WS-ROW WS-CAUSE WS-ATTACKER
     END-IF
     GOBACK.
 END PROGRAM HEALTH-HURT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-MOTION-SEND.
*> USING player row, vx, vy, vz (thousandths of a block per tick): Set Entity Motion 0x67 to the player.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY PROTO.
 01 WS-CAPACITY            BINARY-LONG VALUE 64.
 01 WS-PACKET-ID           BINARY-LONG VALUE 103.
 01 WS-X                   FLOAT-LONG.
 01 WS-Y                   FLOAT-LONG.
 01 WS-Z                   FLOAT-LONG.
 LINKAGE SECTION.
 01 L-ROW                  BINARY-LONG.
 01 L-VX                   BINARY-LONG.
 01 L-VY                   BINARY-LONG.
 01 L-VZ                   BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-VX L-VY L-VZ.
     COMPUTE WS-X = L-VX / 1000
     COMPUTE WS-Y = L-VY / 1000
     COMPUTE WS-Z = L-VZ / 1000
     CALL "PB-INIT" USING PB-BUFFER WS-CAPACITY
     CALL "PB-PUT-VARINT" USING PB-BUFFER WS-PACKET-ID
     CALL "PB-PUT-VARINT" USING PB-BUFFER PL-ENTITY-ID(L-ROW)
     CALL "PB-PUT-LPVEC3" USING PB-BUFFER WS-X WS-Y WS-Z
     CALL "CORE-SEND" USING PL-CONN(L-ROW) PB-BUFFER
     CALL "PB-FREE" USING PB-BUFFER
     GOBACK.
 END PROGRAM COMBAT-MOTION-SEND.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-KNOCKBACK-HIT.
*> USING victim player row, attacker player row, extra knockback K (thousandths, 0 none), sprint: the knockback of a fresh hit (17 section 4.6): the
*> default 0.4 away from the attacker, then K along the attacker's facing; the velocity before is taken as 0 (the core keeps no player velocity); the
*> victim is sent the resulting Set Entity Motion.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-STRENGTH            BINARY-LONG VALUE 400.
 01 WS-RESIST              BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-VX                  BINARY-LONG VALUE 0.
 01 WS-VY                  BINARY-LONG VALUE 0.
 01 WS-VZ                  BINARY-LONG VALUE 0.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-GROUND              BINARY-LONG.
 01 WS-YAW                 FLOAT-LONG.
 01 WS-RAD                 FLOAT-LONG.
 01 WS-PI                  FLOAT-LONG VALUE 3.14159265358979.
 01 WS-ARMOR               BINARY-LONG.
 01 WS-TOUGH               BINARY-LONG.
 01 WS-PROT                BINARY-LONG.
 COPY ENCHCTX.
 LINKAGE SECTION.
 01 L-VICTIM               BINARY-LONG.
 01 L-ATTACKER             BINARY-LONG.
 01 L-K                    BINARY-LONG.
 PROCEDURE DIVISION USING L-VICTIM L-ATTACKER L-K.
     MOVE 0 TO WS-VX WS-VY WS-VZ
     MOVE PL-ON-GROUND(L-VICTIM) TO WS-GROUND
     MOVE 0 TO EC-DIRECT
     MOVE SPACES TO EC-DAMAGE-KEY EC-VICTIM-KEY
     MOVE -1 TO EC-VICTIM-ID
     CALL "COMBAT-ARMOR-STATS" USING L-VICTIM ENCH-CTX WS-ARMOR WS-TOUGH WS-RESIST WS-PROT
     COMPUTE WS-DX ROUNDED = (PL-X(L-ATTACKER) - PL-X(L-VICTIM)) * 1000
     COMPUTE WS-DZ ROUNDED = (PL-Z(L-ATTACKER) - PL-Z(L-VICTIM)) * 1000
     CALL "TOOL-KNOCKBACK" USING WS-STRENGTH WS-RESIST WS-DX WS-DZ WS-VX WS-VY WS-VZ WS-GROUND WS-NX WS-NY WS-NZ WS-STATUS
     MOVE WS-NX TO WS-VX
     MOVE WS-NY TO WS-VY
     MOVE WS-NZ TO WS-VZ
     IF L-K > 0
         MOVE PL-YAW(L-ATTACKER) TO WS-YAW
         COMPUTE WS-RAD = WS-YAW * WS-PI / 180
         COMPUTE WS-DX ROUNDED = FUNCTION SIN(WS-RAD) * 1000
         COMPUTE WS-DZ ROUNDED = 0 - FUNCTION COS(WS-RAD) * 1000
         CALL "TOOL-KNOCKBACK" USING L-K WS-RESIST WS-DX WS-DZ WS-VX WS-VY WS-VZ WS-GROUND WS-NX WS-NY WS-NZ WS-STATUS
         MOVE WS-NX TO WS-VX
         MOVE WS-NY TO WS-VY
         MOVE WS-NZ TO WS-VZ
     END-IF
     CALL "COMBAT-MOTION-SEND" USING L-VICTIM WS-VX WS-VY WS-VZ
     GOBACK.
 END PROGRAM COMBAT-KNOCKBACK-HIT.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-POINT-KNOCKBACK.
*> USING victim player row, source x, source z (FLOAT-LONG): the default knockback of a fresh hit by a damage source with a position and no attacker player (17 section 4.6 and 4.2 step 9): 0.4 away from
*> the point (the direction is the point minus the victim), the velocity before taken as 0 (the core keeps no player velocity); a victim exactly on the point gets a random direction (the vector
*> (nextDouble - nextDouble) x 0.01 each until it is long enough). The victim is sent the resulting Set Entity Motion.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-STRENGTH            BINARY-LONG VALUE 400.
 01 WS-RESIST              BINARY-LONG.
 01 WS-DX                  BINARY-LONG.
 01 WS-DZ                  BINARY-LONG.
 01 WS-VX                  BINARY-LONG VALUE 0.
 01 WS-VY                  BINARY-LONG VALUE 0.
 01 WS-VZ                  BINARY-LONG VALUE 0.
 01 WS-NX                  BINARY-LONG.
 01 WS-NY                  BINARY-LONG.
 01 WS-NZ                  BINARY-LONG.
 01 WS-STATUS              BINARY-LONG.
 01 WS-GROUND              BINARY-LONG.
 01 WS-ARMOR               BINARY-LONG.
 01 WS-TOUGH               BINARY-LONG.
 01 WS-PROT                BINARY-LONG.
 01 WS-SALT                BINARY-LONG VALUE 104.
 01 WS-B21                 BINARY-LONG VALUE 21.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 COPY ENCHCTX.
 LINKAGE SECTION.
 01 L-VICTIM               BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 PROCEDURE DIVISION USING L-VICTIM L-X L-Z.
     MOVE PL-ON-GROUND(L-VICTIM) TO WS-GROUND
     MOVE 0 TO EC-DIRECT
     MOVE SPACES TO EC-DAMAGE-KEY EC-VICTIM-KEY
     MOVE -1 TO EC-VICTIM-ID
     CALL "COMBAT-ARMOR-STATS" USING L-VICTIM ENCH-CTX WS-ARMOR WS-TOUGH WS-RESIST WS-PROT
     COMPUTE WS-DX ROUNDED = (L-X - PL-X(L-VICTIM)) * 1000
     COMPUTE WS-DZ ROUNDED = (L-Z - PL-Z(L-VICTIM)) * 1000
     CALL "TOOL-KNOCKBACK" USING WS-STRENGTH WS-RESIST WS-DX WS-DZ WS-VX WS-VY WS-VZ WS-GROUND WS-NX WS-NY WS-NZ WS-STATUS
     IF WS-STATUS = 2
         PERFORM UNTIL WS-DX * WS-DX + WS-DZ * WS-DZ >= 10
             CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-A
             CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-B
             COMPUTE WS-DX = WS-A - WS-B
             CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-A
             CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-B
             COMPUTE WS-DZ = WS-A - WS-B
         END-PERFORM
         CALL "TOOL-KNOCKBACK" USING WS-STRENGTH WS-RESIST WS-DX WS-DZ WS-VX WS-VY WS-VZ WS-GROUND WS-NX WS-NY WS-NZ WS-STATUS
     END-IF
     CALL "COMBAT-MOTION-SEND" USING L-VICTIM WS-NX WS-NY WS-NZ
     GOBACK.
 END PROGRAM COMBAT-POINT-KNOCKBACK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-POINT-KNOCKBACK-MOB.
*> USING mob entity row, source x, source z (FLOAT-LONG): the default knockback of a fresh hit by a damage source with a position and no attacker player, on a mob (17 section 4.6): its motion is halved
*> and 0.4 away from the point added horizontally (a mob exactly on the point gets a random direction), a mob on the ground also rises (min(0.4, speed / 2 + 0.4)). The mob's knockback
*> resistance is not applied (no attribute table of it is kept, as in COMBAT-MOB-KNOCKBACK).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-SALT                BINARY-LONG VALUE 105.
 01 WS-B21                 BINARY-LONG VALUE 21.
 01 WS-A                   BINARY-LONG.
 01 WS-B                   BINARY-LONG.
 LINKAGE SECTION.
 01 L-MOB                  BINARY-LONG.
 01 L-X                    FLOAT-LONG.
 01 L-Z                    FLOAT-LONG.
 PROCEDURE DIVISION USING L-MOB L-X L-Z.
     COMPUTE WS-DX = EN-X(L-MOB) - L-X
     COMPUTE WS-DZ = EN-Z(L-MOB) - L-Z
     COMPUTE WS-LEN = FUNCTION SQRT(WS-DX * WS-DX + WS-DZ * WS-DZ)
     PERFORM UNTIL WS-LEN * WS-LEN >= 0.00001
         CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-A
         CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-B
         COMPUTE WS-DX = (WS-A - WS-B) / 1000
         CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-A
         CALL "XP-RANDOM" USING WS-SALT WS-B21 WS-B
         COMPUTE WS-DZ = (WS-A - WS-B) / 1000
         COMPUTE WS-LEN = FUNCTION SQRT(WS-DX * WS-DX + WS-DZ * WS-DZ)
     END-PERFORM
     COMPUTE EN-VX(L-MOB) = EN-VX(L-MOB) / 2 + WS-DX / WS-LEN * 0.4
     COMPUTE EN-VZ(L-MOB) = EN-VZ(L-MOB) / 2 + WS-DZ / WS-LEN * 0.4
     IF EN-ON-GROUND(L-MOB) = 1
         COMPUTE EN-VY(L-MOB) = FUNCTION MIN(0.4, EN-VY(L-MOB) / 2 + 0.4)
     END-IF
     GOBACK.
 END PROGRAM COMBAT-POINT-KNOCKBACK-MOB.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-SWEEP.
*> USING attacker player row, target entity row, scaled weapon damage (thousandths), enchantment damage E (thousandths), attack strength scale
*> (thousandths), weapon stack handle: 17 section 4.3. Every living entity of the target's dimension other than the attacker and the target that
*> is within 3 blocks of the target and inside the target's box inflated by 1.0 horizontally (the box widths come from the entity type table) is
*> hurt for (1.0 + Sweeping Edge ratio x damage + E) x scale, a player through HEALTH-HURT, any other row through HEALTH-MOB-DAMAGE.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CITEMS.
 COPY RULES.
 01 WS-ID-KEY              PIC X(112) VALUE "minecraft:sweeping_edge".
 01 WS-ID                  BINARY-LONG.
 01 WS-LEVEL               BINARY-LONG.
 01 WS-RATIO               BINARY-LONG.
 01 WS-SWEEP               BINARY-LONG.
 01 WS-AMOUNT              BINARY-LONG.
 01 WS-E                   BINARY-LONG.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DY                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-HALF-T              FLOAT-LONG.
 01 WS-HALF-V              FLOAT-LONG.
 01 WS-D2                  BINARY-LONG.
 01 WS-HIT                 BINARY-LONG.
 01 WS-NO1                BINARY-LONG VALUE 0.
 01 WS-NO2                BINARY-LONG VALUE 0.
 01 WS-NO3                BINARY-LONG VALUE 0.
 01 WS-NO4                BINARY-LONG VALUE 0.
 01 WS-TYPE-T              BINARY-LONG.
 01 WS-TYPE-V              BINARY-LONG.
 01 WS-VICTIM              BINARY-LONG.
 01 WS-RESULT              BINARY-LONG.
 01 WS-CAUSE               BINARY-LONG.
 LINKAGE SECTION.
 COPY COREAPI.
 01 L-ROW                  BINARY-LONG.
 01 L-ENTITY               BINARY-LONG.
 01 L-SCALED               BINARY-LONG.
 01 L-ENCHANT              BINARY-LONG.
 01 L-SCALE                BINARY-LONG.
 01 L-HANDLE               BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-ENTITY L-SCALED L-ENCHANT L-SCALE L-HANDLE.
     SET ADDRESS OF CORE-SETTINGS TO ADDRESS OF CW-SETTINGS
     CALL "TOOL-ENCHANT-ID" USING WS-ID-KEY WS-ID
     MOVE 0 TO WS-LEVEL
     IF WS-ID >= 0
         CALL "SP-ENCHANT-LEVEL" USING L-HANDLE WS-ID WS-LEVEL
     END-IF
     CALL "TOOL-SWEEPING-RATIO" USING WS-LEVEL WS-RATIO
     CALL "TOOL-SWEEP-DAMAGE" USING L-SCALED WS-RATIO WS-SWEEP
     COMPUTE WS-AMOUNT = (WS-SWEEP + L-ENCHANT) * L-SCALE / 1000
     COMPUTE WS-TYPE-T = EN-TYPE(L-ENTITY) + 1
     COMPUTE WS-HALF-T = ET-WIDTH-MILLI(WS-TYPE-T) / 2000
     PERFORM VARYING WS-VICTIM FROM 1 BY 1 UNTIL WS-VICTIM > EN-COUNT
         COMPUTE WS-TYPE-V = EN-TYPE(WS-VICTIM) + 1
         COMPUTE WS-HALF-V = ET-WIDTH-MILLI(WS-TYPE-V) / 2000
         COMPUTE WS-DX = EN-X(WS-VICTIM) - EN-X(L-ENTITY)
         COMPUTE WS-DY = EN-Y(WS-VICTIM) - EN-Y(L-ENTITY)
         COMPUTE WS-DZ = EN-Z(WS-VICTIM) - EN-Z(L-ENTITY)
         COMPUTE WS-D2 = (WS-DX * WS-DX + WS-DY * WS-DY + WS-DZ * WS-DZ) * 1000
         MOVE 1 TO WS-HIT
         IF EN-USED(WS-VICTIM) = 0 OR WS-VICTIM = L-ENTITY OR WS-VICTIM = PL-ENTITY-ROW(L-ROW)
                 OR EN-DIM(WS-VICTIM) NOT = EN-DIM(L-ENTITY) OR EN-TYPE(WS-VICTIM) = CR-LOOSE-ITEM
                 OR FUNCTION ABS(WS-DX) > WS-HALF-T + 1 + WS-HALF-V OR FUNCTION ABS(WS-DZ) > WS-HALF-T + 1 + WS-HALF-V
             MOVE 0 TO WS-HIT
         END-IF
         IF WS-HIT = 1
             CALL "TOOL-SWEEP-VICTIM" USING WS-NO1 WS-NO2 WS-NO3 WS-NO4 WS-D2 WS-HIT
         END-IF
         IF WS-HIT = 1
             MOVE CAUSE-PLAYER TO WS-CAUSE
             IF EN-PLAYER(WS-VICTIM) > 0
                 IF CS-PLAYER-COMBAT = 1
                     CALL "HEALTH-HURT" USING EN-PLAYER(WS-VICTIM) WS-AMOUNT WS-CAUSE PL-ENTITY-ID(L-ROW) L-ROW WS-RESULT
                 END-IF
             ELSE
                 COMPUTE WS-E ROUNDED = FUNCTION MAX(1, WS-AMOUNT / 1000)
                 CALL "HEALTH-MOB-DAMAGE" USING WS-VICTIM WS-E WS-CAUSE L-ROW
             END-IF
         END-IF
     END-PERFORM
     GOBACK.
 END PROGRAM COMBAT-SWEEP.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-MOB-KNOCKBACK.
*> USING mob entity row, attacker player row, extra knockback K (thousandths, 0 none): the knockback of a fresh hit on a mob (17 section 4.6): the mob's motion is
*> halved and 0.4 away from the attacker is added horizontally (the line from the attacker to the mob; the attacker's facing when they stand on one
*> spot), then K along the attacker's facing; a mob on the ground also rises (vertical speed min(0.4, speed / 2 + 0.4)). The motion decays in the mob's step
*> (EN-VX, EN-VZ, EN-VY of core/copy/CORESTATE.cpy). Every strength is multiplied by (1 - the species' knockback_resistance) first (4.6 step 1, M187-RESIST: iron
*> golem 1.0, hoglin 0.6, nautilus 0.3) and a strength of 0 or less stops the knockback, so an iron golem is not pushed or thrown up at all (lane buggolem, T42901).
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 01 WS-DX                  FLOAT-LONG.
 01 WS-DZ                  FLOAT-LONG.
 01 WS-LEN                 FLOAT-LONG.
 01 WS-YAW                 FLOAT-LONG.
 01 WS-RAD                 FLOAT-LONG.
 01 WS-PI                  FLOAT-LONG VALUE 3.14159265358979.
 01 WS-KEY                 PIC X(24).
 01 WS-RESIST              BINARY-LONG.
 01 WS-FACTOR              FLOAT-LONG.
 01 WS-BASE                FLOAT-LONG.
 01 WS-EXTRA               FLOAT-LONG.
 LINKAGE SECTION.
 01 L-MOB                  BINARY-LONG.
 01 L-ATTACKER             BINARY-LONG.
 01 L-K                    BINARY-LONG.
 PROCEDURE DIVISION USING L-MOB L-ATTACKER L-K.
     CALL "MOB-SPECIES-KEY" USING L-MOB WS-KEY
     CALL "M187-RESIST" USING WS-KEY WS-RESIST
     IF WS-RESIST >= 1000
         GOBACK
     END-IF
     COMPUTE WS-FACTOR = (1000 - WS-RESIST) / 1000
     COMPUTE WS-BASE = 0.4 * WS-FACTOR
     COMPUTE WS-EXTRA = L-K / 1000 * WS-FACTOR
     MOVE PL-YAW(L-ATTACKER) TO WS-YAW
     COMPUTE WS-RAD = WS-YAW * WS-PI / 180
     COMPUTE WS-DX = EN-X(L-MOB) - PL-X(L-ATTACKER)
     COMPUTE WS-DZ = EN-Z(L-MOB) - PL-Z(L-ATTACKER)
     COMPUTE WS-LEN = FUNCTION SQRT(WS-DX * WS-DX + WS-DZ * WS-DZ)
     IF WS-LEN < 0.0001
         COMPUTE WS-DX = 0 - FUNCTION SIN(WS-RAD)
         COMPUTE WS-DZ = FUNCTION COS(WS-RAD)
         MOVE 1 TO WS-LEN
     END-IF
     COMPUTE EN-VX(L-MOB) = EN-VX(L-MOB) / 2 + WS-DX / WS-LEN * WS-BASE
     COMPUTE EN-VZ(L-MOB) = EN-VZ(L-MOB) / 2 + WS-DZ / WS-LEN * WS-BASE
     IF L-K > 0
         COMPUTE EN-VX(L-MOB) = EN-VX(L-MOB) - FUNCTION SIN(WS-RAD) * WS-EXTRA
         COMPUTE EN-VZ(L-MOB) = EN-VZ(L-MOB) + FUNCTION COS(WS-RAD) * WS-EXTRA
     END-IF
     IF EN-ON-GROUND(L-MOB) = 1
         COMPUTE EN-VY(L-MOB) = FUNCTION MIN(0.4, EN-VY(L-MOB) / 2 + WS-BASE)
     END-IF
     GOBACK.
 END PROGRAM COMBAT-MOB-KNOCKBACK.

 IDENTIFICATION DIVISION.
 PROGRAM-ID. COMBAT-ATTACK.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 COPY CORESTATE.
 COPY CITEMS.
 COPY RULES.
 COPY CTOOLS.
 COPY ENCHCTX.
 01 WS-ITEM                BINARY-LONG.
 01 WS-HANDLE              BINARY-LONG.
 01 WS-KEY                 PIC X(48).
 01 WS-SHORT               PIC X(48).
 01 WS-LEN                 BINARY-LONG.
 01 WS-FOUND               BINARY-LONG.
 01 WS-DURABILITY          BINARY-LONG.
 01 WS-DAMAGE10K           BINARY-LONG.
 01 WS-SPEED10K            BINARY-LONG.
 01 WS-COOLDOWN            BINARY-LONG.
 01 WS-MINING              BINARY-LONG.
 01 WS-MODIFIER            BINARY-LONG.
 01 WS-HASTE               BINARY-LONG.
 01 WS-FATIGUE             BINARY-LONG.
 01 WS-STRENGTH            BINARY-LONG.
 01 WS-WEAKNESS            BINARY-LONG.
 01 WS-BLIND               BINARY-LONG.
 01 WS-TICKS               BINARY-LONG.
 01 WS-EFFICIENCY          BINARY-LONG.
 01 WS-WATER               BINARY-LONG.
 01 WS-SPEED               BINARY-LONG.
 01 WS-DELAY               BINARY-LONG.
 01 WS-TICKER              BINARY-LONG.
 01 WS-A                   BINARY-LONG VALUE 500.
 01 WS-SCALE               BINARY-LONG.
 01 WS-BONUS               BINARY-LONG.
 01 WS-BASE                BINARY-LONG.
 01 WS-START               BINARY-LONG.
 01 WS-SUM                 BINARY-LONG.
 01 WS-ENCHANT             BINARY-LONG.
 01 WS-TOTAL               BINARY-LONG.
 01 WS-CRIT                BINARY-LONG.
 01 WS-SPRINT-KB           BINARY-LONG.
 01 WS-FULL                BINARY-LONG.
 01 WS-SPRINTING           BINARY-LONG.
 01 WS-FALL                BINARY-LONG.
 01 WS-GROUND              BINARY-LONG.
 01 WS-ZERO                BINARY-LONG VALUE 0.
 01 WS-CLIMB               BINARY-LONG VALUE 0.
 01 WS-PASSENGER           BINARY-LONG VALUE 0.
 01 WS-ONE                 BINARY-LONG VALUE 1.
 01 WS-TARGET              BINARY-LONG.
 01 WS-CAUSE               BINARY-LONG.
 01 WS-RESULT              BINARY-LONG.
 01 WS-COST                BINARY-LONG.
 01 WS-BROKE               BINARY-LONG.
 01 WS-K                   BINARY-LONG.
 01 WS-KB-LEVEL            BINARY-LONG.
 01 WS-MOB-AMOUNT          BINARY-LONG.
 01 WS-HEALTH-BEFORE       BINARY-LONG.
 01 WS-COMPONENT           PIC X(48).
 01 WS-FALLM               BINARY-LONG.
 01 WS-SMASH               BINARY-LONG.
 01 WS-DENSITY             BINARY-LONG.
 01 WS-ENCH-ID             BINARY-LONG.
 01 WS-ENCH-KEY            PIC X(112).
 01 WS-SCALED              BINARY-LONG.
 01 WS-SWORD               BINARY-LONG.
 01 WS-SWEEP               BINARY-LONG.
 01 WS-FX-TARGET           BINARY-LONG.
 01 WS-FX-HURT             BINARY-LONG.
 01 WS-FX-CRIT             BINARY-LONG VALUE 1.
 01 WS-FX-MAGIC            BINARY-LONG VALUE 2.
 01 WS-SPEED-NOW           BINARY-LONG VALUE 0.
 01 WS-MOVEMENT            BINARY-LONG VALUE 1000.
 01 WS-HASTE-ID            BINARY-LONG VALUE 2.
 01 WS-FATIGUE-ID          BINARY-LONG VALUE 3.
 01 WS-STRENGTH-ID         BINARY-LONG VALUE 4.
 01 WS-BLIND-ID            BINARY-LONG VALUE 14.
 01 WS-WEAKNESS-ID         BINARY-LONG VALUE 17.
 LINKAGE SECTION.
 COPY COREAPI.
 01 L-ROW                  BINARY-LONG.
 01 L-ENTITY               BINARY-LONG.
 PROCEDURE DIVISION USING L-ROW L-ENTITY.
     SET ADDRESS OF CORE-SETTINGS TO ADDRESS OF CW-SETTINGS
     MOVE EN-PLAYER(L-ENTITY) TO WS-TARGET
     IF WS-TARGET > 0 AND CS-PLAYER-COMBAT NOT = 1
         GOBACK
     END-IF
     CALL "COMBAT-TS-CHECK" USING L-ROW
*>   The held item: its key and the stats of its attack_damage and attack_speed components (no such item: the bare hand, 1.0 and speed 4.0).
     MOVE 0 TO WS-ITEM WS-HANDLE
     IF PL-SLOT-COUNT(L-ROW, PL-HELD(L-ROW) + 1) > 0
         MOVE PL-SLOT-ITEM(L-ROW, PL-HELD(L-ROW) + 1) TO WS-ITEM
         MOVE PL-SLOT-VAR(L-ROW, PL-HELD(L-ROW) + 1) TO WS-HANDLE
     END-IF
     MOVE SPACES TO WS-KEY
     MOVE 0 TO WS-FOUND WS-LEN
     IF WS-ITEM > 0 AND WS-ITEM < IT-COUNT
         MOVE IT-KEY(WS-ITEM + 1) TO WS-KEY
         CALL "TOOL-ITEM-STATS" USING WS-KEY WS-FOUND WS-DURABILITY WS-DAMAGE10K WS-SPEED10K WS-COOLDOWN WS-MINING
     END-IF
     IF WS-FOUND = 0
         MOVE 10000 TO WS-DAMAGE10K
         MOVE 40000 TO WS-SPEED10K
     END-IF
     MOVE WS-KEY TO WS-SHORT
     COMPUTE WS-LEN = FUNCTION LENGTH(FUNCTION TRIM(WS-SHORT))
     COMPUTE WS-MODIFIER = (WS-SPEED10K - 40000) / 10
     CALL "EFFECT-LEVEL" USING L-ROW WS-HASTE-ID WS-HASTE WS-TICKS
     CALL "EFFECT-LEVEL" USING L-ROW WS-FATIGUE-ID WS-FATIGUE WS-TICKS
     CALL "EFFECT-LEVEL" USING L-ROW WS-STRENGTH-ID WS-STRENGTH WS-TICKS
     CALL "EFFECT-LEVEL" USING L-ROW WS-WEAKNESS-ID WS-WEAKNESS WS-TICKS
     CALL "EFFECT-LEVEL" USING L-ROW WS-BLIND-ID WS-BLIND WS-TICKS
     IF WS-BLIND > 0
         MOVE 1 TO WS-BLIND
     END-IF
     CALL "TOOL-ATTACK-SPEED" USING WS-MODIFIER WS-HASTE WS-FATIGUE WS-SPEED
     CALL "TOOL-ATTACK-DELAY" USING WS-SPEED WS-DELAY
     IF TS-LAST-ATTACK(L-ROW) = 0
         MOVE 1000 TO WS-TICKER
     ELSE
         COMPUTE WS-TICKER = CW-TICKS + 1 - TS-LAST-ATTACK(L-ROW)
     END-IF
     CALL "TOOL-ATTACK-SCALE" USING WS-TICKER WS-A WS-DELAY WS-SCALE
*>   The attack resets the ticker whether or not the hit lands (17 section 4.2 step 7).
     COMPUTE TS-LAST-ATTACK(L-ROW) = CW-TICKS + 1
     COMPUTE WS-BONUS = WS-DAMAGE10K / 10 - 1000
     CALL "TOOL-ATTACK-ATTR" USING WS-BONUS WS-STRENGTH WS-WEAKNESS WS-BASE
*>   The damage enchantments of the held stack (28 section 6; the registry rows) before the scale factor.
     MOVE 1 TO EC-DIRECT
     MOVE "player_attack" TO EC-DAMAGE-KEY
     MOVE EN-TYPE(L-ENTITY) TO EC-VICTIM-ID
     MOVE SPACES TO EC-VICTIM-KEY
     IF WS-TARGET > 0
         MOVE "player" TO EC-VICTIM-KEY
     END-IF
     MOVE "minecraft:damage" TO WS-COMPONENT
     COMPUTE WS-START = WS-BASE * 10
     CALL "COMBAT-ENCHANT-SUM" USING WS-HANDLE WS-COMPONENT ENCH-CTX WS-START WS-SUM
     COMPUTE WS-ENCHANT = FUNCTION MAX(0, (WS-SUM - WS-START) / 10)
     MOVE PL-SPRINTING(L-ROW) TO WS-SPRINTING
     MOVE 0 TO WS-FALL
     MOVE PL-ON-GROUND(L-ROW) TO WS-GROUND
     IF PL-ON-GROUND(L-ROW) = 0 AND PL-FALL-START(L-ROW) > PL-Y(L-ROW)
         MOVE 1 TO WS-FALL
     END-IF
     CALL "TOOL-BREAK-MODS" USING L-ROW WS-EFFICIENCY WS-HASTE WS-FATIGUE WS-WATER
     MOVE 0 TO WS-BONUS WS-SMASH WS-FALLM
     IF PL-ON-GROUND(L-ROW) = 0 AND PL-FALL-START(L-ROW) > PL-Y(L-ROW)
         COMPUTE WS-FALLM = (PL-FALL-START(L-ROW) - PL-Y(L-ROW)) * 1000
     END-IF
     IF WS-SHORT = "mace"
         CALL "TOOL-MACE-CAN-SMASH" USING WS-FALLM WS-ZERO WS-SMASH
         MOVE "minecraft:density" TO WS-ENCH-KEY
         CALL "TOOL-ENCHANT-ID" USING WS-ENCH-KEY WS-ENCH-ID
         CALL "SP-ENCHANT-LEVEL" USING WS-HANDLE WS-ENCH-ID WS-DENSITY
         IF WS-SMASH = 1
             CALL "TOOL-MACE-BONUS" USING WS-FALLM WS-DENSITY WS-BONUS
         END-IF
     END-IF
     CALL "TOOL-ATTACK-CALC" USING WS-BASE WS-ENCHANT WS-SCALE WS-SPRINTING WS-FALL WS-GROUND WS-CLIMB WS-WATER WS-BLIND
         WS-PASSENGER WS-ONE WS-BONUS WS-TOTAL WS-CRIT WS-SPRINT-KB WS-FULL
     IF WS-TOTAL <= 0
         GOBACK
     END-IF
     COMPUTE WS-SCALED = WS-BASE * (200 + 800 * WS-SCALE * WS-SCALE / 1000000) / 1000 + WS-BONUS
     MOVE 0 TO WS-RESULT
*>   The target's entity id is kept for the attack effects (17 section 4.2a): the hurt may remove the target.
     MOVE EN-ID(L-ENTITY) TO WS-FX-TARGET
     MOVE 1 TO WS-FX-HURT
     IF WS-TARGET = 0
         MOVE CAUSE-PLAYER TO WS-CAUSE
         COMPUTE WS-MOB-AMOUNT ROUNDED = FUNCTION MAX(1, WS-TOTAL / 1000)
         MOVE EN-HEALTH(L-ENTITY) TO WS-HEALTH-BEFORE
         CALL "HEALTH-MOB-DAMAGE" USING L-ENTITY WS-MOB-AMOUNT WS-CAUSE L-ROW
         MOVE 1 TO WS-RESULT
*>       A mob that lost no health and is still there was not hurt: no critical hit effect.
         IF EN-ID(L-ENTITY) = WS-FX-TARGET AND EN-HEALTH(L-ENTITY) >= WS-HEALTH-BEFORE
             MOVE 0 TO WS-FX-HURT
         END-IF
*>       A fresh hit pushes the mob (17 section 4.6): the health fell and the hurt window was just opened.
         IF EN-HEALTH(L-ENTITY) < WS-HEALTH-BEFORE AND EN-HEALTH(L-ENTITY) > 0
             MOVE "minecraft:knockback" TO WS-COMPONENT
             MOVE 0 TO WS-START
             CALL "COMBAT-ENCHANT-SUM" USING WS-HANDLE WS-COMPONENT ENCH-CTX WS-START WS-SUM
             COMPUTE WS-KB-LEVEL = WS-SUM / 10000
             CALL "TOOL-ATTACK-KNOCKBACK" USING WS-ZERO WS-KB-LEVEL WS-SPRINT-KB WS-K
             CALL "COMBAT-MOB-KNOCKBACK" USING L-ENTITY L-ROW WS-K
         END-IF
     ELSE
         CALL "HEALTH-HURT" USING WS-TARGET WS-TOTAL CAUSE-PLAYER PL-ENTITY-ID(L-ROW) L-ROW WS-RESULT
     END-IF
     IF WS-RESULT = 0
         GOBACK
     END-IF
*>   Fire Aspect of the held item sets the victim alight (28 ignite: 4 seconds a level).
     CALL "COMBAT-FIRE-ASPECT" USING L-ROW L-ENTITY WS-TARGET WS-HANDLE
*>   Knockback of a fresh hit on a player: 0.4 away from the attacker, then (attack_knockback + Knockback level) / 2, plus 0.5 sprinting.
     IF WS-TARGET > 0 AND WS-RESULT = 1 AND PL-STATE(WS-TARGET) = PS-ALIVE
         MOVE "minecraft:knockback" TO WS-COMPONENT
         MOVE 0 TO WS-START
         CALL "COMBAT-ENCHANT-SUM" USING WS-HANDLE WS-COMPONENT ENCH-CTX WS-START WS-SUM
         COMPUTE WS-KB-LEVEL = WS-SUM / 10000
         CALL "TOOL-ATTACK-KNOCKBACK" USING WS-ZERO WS-KB-LEVEL WS-SPRINT-KB WS-K
         CALL "COMBAT-KNOCKBACK-HIT" USING WS-TARGET L-ROW WS-K
     END-IF
*>   The held tool wears (5.1): item_damage_per_attack 1 for a sword, mace, trident or spear, 2 for a pickaxe, axe, shovel or hoe.
*>   A smash ends the fall (17 section 4.8); a charged ground sword hit that is no crit and no sprint hit sweeps (4.3).
     IF WS-SMASH = 1
         MOVE PL-Y(L-ROW) TO PL-FALL-START(L-ROW)
     END-IF
     MOVE 0 TO WS-SWORD
     IF WS-LEN >= 6
         IF WS-SHORT(WS-LEN - 5:6) = "_sword"
             MOVE 1 TO WS-SWORD
         END-IF
     END-IF
     CALL "TOOL-SWEEP-CHECK" USING WS-FULL WS-CRIT WS-SPRINT-KB WS-GROUND WS-SPEED-NOW WS-MOVEMENT WS-SWORD WS-SWEEP
     IF WS-SWEEP = 1
         CALL "COMBAT-SWEEP" USING L-ROW L-ENTITY WS-SCALED WS-ENCHANT WS-SCALE WS-HANDLE
*>       One sweep_attack particle per sweep attack, after the victims (17 section 4.2a (b)).
         CALL "ATTACK-SWEEP-PARTICLE" USING L-ROW
     END-IF
*>   The critical hit and the magic critical hit of a hit that hurt (17 section 4.2a (c) rows 1 and 3): Animate with the target's id.
     IF WS-FX-HURT = 1 AND WS-CRIT = 1
         CALL "ATTACK-ANIMATE" USING L-ROW WS-FX-TARGET WS-FX-CRIT
     END-IF
     IF WS-FX-HURT = 1 AND WS-ENCHANT > 0 AND WS-SCALE > 0
         CALL "ATTACK-ANIMATE" USING L-ROW WS-FX-TARGET WS-FX-MAGIC
     END-IF
     MOVE 0 TO WS-COST
     COMPUTE WS-LEN = FUNCTION LENGTH(FUNCTION TRIM(WS-SHORT))
     IF WS-SHORT = "mace" OR "trident"
         MOVE 1 TO WS-COST
     END-IF
     IF WS-LEN >= 6
         IF WS-SHORT(WS-LEN - 5:6) = "_sword" OR "_spear"
             MOVE 1 TO WS-COST
         END-IF
     END-IF
     IF WS-LEN >= 4
         IF WS-SHORT(WS-LEN - 3:4) = "_axe" OR "_hoe"
             MOVE 2 TO WS-COST
         END-IF
     END-IF
     IF WS-LEN >= 7
         IF WS-SHORT(WS-LEN - 6:7) = "_shovel"
             MOVE 2 TO WS-COST
         END-IF
     END-IF
     IF WS-COST > 0
         CALL "TOOL-HURT-STACK" USING PL-CONN(L-ROW) PL-HELD(L-ROW) WS-COST WS-BROKE
     END-IF
     GOBACK.
 END PROGRAM COMBAT-ATTACK.
