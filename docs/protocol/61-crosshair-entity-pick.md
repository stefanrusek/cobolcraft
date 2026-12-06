# 61. The crosshair entity pick: which entity is aimed at, pickable entities, hanging-entity boxes, and the attack and use clicks

| Item | Value |
|---|---|
| Covers | Tickets CC-0208 and CC-0212 (a player aims at an item frame and hits or uses it). Four questions: (Q1) how the client decides which entity is under the crosshair: ray, reaches, search volume, filter, per-entity box and margin, the eye-inside rule, the choice between candidates, the final distance checks; (Q2) which entities are pickable, as one rule with the complete list of overrides and a table over all 161 entity types; (Q3) the bounding box of an item frame, a glow item frame and a painting per facing, where the entity position lies, what position the Add Entity packet carries and how the client derives the box; (Q4) what the client sends when the crosshair entity is attacked or used, in which order, and how the Interact location is computed |
| Source artifact | `minecraft-26.3-client.jar`, SHA-256 `4508d006323f24fa02876310c192d739af56516eb259000ac50f0909a68c9a2d` (the artifact already recorded in [README.md](README.md); version 26.3, protocol 777) |
| Method | Static reading of the shipped bytecode (`javap -c -p -constants`) and of one tag file inside the jar, with no execution. Every value was read in this round. Statements that were not read are marked "(inferred)" or "(recalled, not verified)" and are listed in the Open questions |
| Siblings | 17 §1.3 (`attack_range`), §1.5 (attributes) and §4.1 (server handling of Attack); 26 §10.8.1 (`looking_at`, whose helper is described here in §2.9); 44-8 (vehicles and projectiles); 44-9 §4, §5 and §7 (armor stand, block-attached entities, interaction); 45-8 and 45-9 (entity NBT); 05a 0x01 (Add Entity); 05c 0x01 (Attack), 0x1A (Interact), 0x2E (Punch), 0x36 (Set Carried Item), 0x3F (Spectator Action); 13 §2.2 (the attack key and block breaking); 58 §2 (the use key) |
| Corrections made by this round | 44-9 §5.2 to §5.4 were verified and are correct; a pointer line was added to 44-9 §5.2. 45-9 Open question 15 is closed (the sentence in 45-9 §14.3 and the list entry were edited). One statement of 44-8 §7.1 (the abstract arrow row "`isPickable` while it is not in the ground") is incomplete; it is corrected here in §4.4 and not edited there |

Class, method and field names in backticks say where a fact was read. They are not the design. Coordinates are world coordinates in blocks; x grows east, y up, z south. A box is written `[minX, minY, minZ] to [maxX, maxY, maxZ]`. "Squared distance" is the sum of the three squared coordinate differences. All positions and distances are 64-bit floats unless a step says float32.

## Contents

1. [Summary](#1-summary)
2. [The pick](#2-the-pick)
3. [The ray against a box](#3-the-ray-against-a-box)
4. [Pickable entities](#4-pickable-entities)
5. [Item frame, glow item frame and painting boxes](#5-item-frame-glow-item-frame-and-painting-boxes)
6. [The attack click and the use click on an entity](#6-the-attack-click-and-the-use-click-on-an-entity)
7. [Worked examples](#7-worked-examples)
8. [Validation](#8-validation)
9. [Open questions](#9-open-questions)

## 1. Summary

- The client computes one **crosshair result** per frame and once more per client tick. The result is one of three kinds: ENTITY (an entity and a hit point), BLOCK (a block hit) or MISS. Clicks act on the stored result; they do not cast a new ray.
- The ray starts at the camera entity's eye and runs along its view vector. Its length is the larger of the two reach attributes of the local player (blocks 4.5, entities 3.0 by default; 5.0 and 5.0 in creative mode). A block hit shortens the ray for the entity search to the block hit point, so an entity behind a block face is never picked.
- Candidates are the entities whose bounding box overlaps a search box around the ray and whose pickable predicate is true. Each candidate's box, inflated by its pick radius (0 for everything except the redirectable projectiles, which use 1.0), is tested against the ray. The nearest entry point wins, with the special rules of §2.6 for an eye inside a box and for the picker's own vehicle.
- An entity hit farther than the entity reach turns the whole result into MISS; it does not fall back to the block behind it.
- Pickable is a property of the entity class, false by default (§4). Item frames, glow item frames and paintings are always pickable with pick radius 0, so the tested box is exactly the bounding box of §5.
- The bounding box of a hanging entity is derived from its block position and facing on both sides (§5). The Add Entity packet carries the **block position** as integers, not the box centre; the client recomputes the box and moves the entity position to the box centre.
- A left click on an entity sends Attack and then Punch. A right click sends one Interact packet per hand tried, carrying the hit point relative to the entity position, the hand and the sneak flag. There is no separate swing packet from the client in this version; the swing of a use click is local, and the server informs the other players (§6).

## 2. The pick

### 2.1 When it runs and what it stores

The pick is started by `Minecraft.pick`, which only checks the three conditions below, delegates to the local player (`LocalPlayer.raycastHitResult`, §2.3) and stores the result. It runs:

1. once per rendered frame, after the client level and the game renderer have been updated for the frame, with the frame's partial tick (the game-time partial tick of the delta tracker);
2. once per client tick, right after the game mode's tick, with partial tick 1.0.

It does nothing when there is no camera entity, no level or no local player. It stores two things: the crosshair result and the **crosshair entity** (the entity of an ENTITY result, otherwise none). The crosshair entity is also what name-tag rules use (34-1 §7.2).

The **picker** is the camera entity (the local player, or the entity a spectator is watching). The reaches and the held item are always those of the local player.

### 2.2 Inputs

| Input | Value |
|---|---|
| Eye `E` | The picker's interpolated position plus its eye height: each coordinate is the linear interpolation between the previous tick's position and the current position by the partial tick, and the current eye height (float32, widened) is added to y (`Entity.getEyePosition(float)`). Eye heights per pose: 53 |
| View vector `V` | From the picker's view pitch and view yaw at the partial tick (pitch: linear interpolation of previous and current pitch; yaw: rotational interpolation of previous and current yaw; at partial tick 1.0 both are the current values). With `p = pitch x 0.017453292` and `q = -yaw x 0.017453292` (float32 products): `V = (sin q x cos p, -sin p, cos q x cos p)`, the two products in float32, each component then widened. Sine and cosine are the table functions of 10 §16. For a living entity that is not the local player the yaw is the head yaw |
| Block reach `Rb` | The local player's `block_interaction_range` attribute value (17 §1.5: base 4.5) |
| Entity reach `Re` | The local player's `entity_interaction_range` attribute value (17 §1.5: base 3.0) |
| Creative mode | The server adds two transient modifiers to a creative player and removes them when the player leaves creative mode: `creative_mode_block_range`, amount 0.5, operation add value, on `block_interaction_range`; `creative_mode_entity_range`, amount 2.0, operation add value, on `entity_interaction_range` (`ServerPlayer.updatePlayerAttributes`). Both attributes are synchronized to the client (18 §1.3), so the client's reaches become 5.0 and 5.0 |

### 2.3 Two paths

The choice between the two paths is made in `LocalPlayer.raycastHitResult` (partial tick, picker). It first looks at the local player's **active item**: nothing for a spectator; the item being used while an item is in use; otherwise the main-hand item.

- If the active item has an `attack_range` component (17 §1.3; spears), the attack-range path of §2.8 runs first. Its result is kept when it is an ENTITY result or a BLOCK hit that survives the block-reach filter of §2.7 step 5; when it is absent or MISS, the standard path runs.
- Otherwise the standard path of §2.4 to §2.7 runs.

### 2.4 Standard path: the block ray

The standard path (§2.4, the search box of §2.5 and steps 1 to 3 of §2.7) is the static method `LocalPlayer.pick` (picker, block reach, entity reach, partial tick). The candidate search and the choice of §2.5 and §2.6 are the helper `ProjectileUtil.getEntityHitResult` that it calls.

Let `L = max(Rb, Re)`. A block ray is cast from `E` to `E + V x L` with the outline shapes of blocks and with fluids ignored (`Entity.pick(L, partialTick, false)`; the block ray itself is 51 §1.8.3). Its result has a location `B`: the hit point for a hit, the ray end `E + V x L` for a miss. Let `D2 = |B - E|^2`.

- On a block hit the entity search is limited to the block hit: the limit `M2 = D2` and the ray length `L' = sqrt(D2)`.
- On a block miss `M2 = L^2` and `L' = L`.

The entity ray is the segment from `E` to `End = E + V x L'`.

### 2.5 Standard path: candidates

The **search box** (built in `LocalPlayer.pick`) is the picker's bounding box, extended along `V x L'` (each axis: the minimum is lowered by a negative component, the maximum is raised by a positive component) and then grown by 1.0 on all six sides.

A candidate is every entity of the client level for which all of these hold:

1. it is not the picker itself;
2. its bounding box overlaps the search box (strict overlap on all three axes: a box that only touches does not count);
3. its pickable predicate is true (§4; the filter is `EntitySelector.CAN_BE_PICKED`, which is exactly the entity's pickable predicate and nothing else).

The parts of an ender dragon are not stored as entities of the level; they are added to the candidates by a second pass over the level's dragon parts with the same three tests, plus: a part is skipped when its parent dragon is the picker.

There is no separate spectator test in the filter. A spectator player is excluded because the player's pickable predicate is false for a spectator (§4.2).

### 2.6 Standard path: the choice between candidates

Each candidate has a **test box**: its bounding box grown on all six sides by its pick radius (§4; 0 for all entities except the redirectable projectiles).

The search keeps a running choice (none at first), a hit location and a running limit `best`, which starts at `M2`. The candidates are visited in the order the level's entity lookup yields them (Open question 1). For each candidate:

- **Eye inside the test box** (containment is half-open: `min <= coordinate < max` on each axis):
  - If the entity can be picked from inside (true for every entity except a `sulfur_cube` that carries a body item, §4.2), it becomes the choice, the hit location is the eye position `E` (the ray entry point when the box test of §3 yields one, which it normally does not for an inside point), and `best` becomes 0.
  - Otherwise the candidate is skipped; it cannot be picked through its far wall either.
- **Eye outside the test box:** the segment `E` to `End` is tested against the test box (§3). With no entry point the candidate is skipped. With an entry point `P` and `d2 = |P - E|^2`, the candidate is considered only when `d2 < best` or `best` is exactly 0. A considered candidate is then handled by the vehicle rule:
  - if its root vehicle is the same as the picker's root vehicle (the root vehicle of an entity is the bottom of its riding chain, the entity itself when it rides nothing): it becomes the choice, with hit location `P`, only when `best` is exactly 0, and `best` stays 0 (otherwise it is skipped);
  - otherwise it becomes the choice, with hit location `P`, and `best = d2`.

Consequences an implementation must reproduce:

1. With no eye-inside candidate, the choice is the candidate with the smallest `d2` below `M2`; of two candidates with equal `d2` the first visited wins.
2. The picker's own mount, its passengers and its fellow passengers are never chosen by the outside rule, because `best` is not 0 in the ordinary case.
3. Once an eye-inside candidate has set `best` to 0, **every** later candidate with an entry point is considered: one that shares the picker's root vehicle replaces the choice (hit location its entry point `P`) and leaves `best` at 0; any other replaces the choice and sets `best` to its own `d2`, after which the ordinary nearest rule applies again. So an eye-inside pick survives only when no later-visited candidate is entered by the ray. The outcome depends on the visit order (Open question 1).
4. The eye-inside rule does not look at the vehicle: a picker whose eye is inside the box of its own vehicle picks that vehicle.
5. `best` is also 0 from the start when the block hit lies at the eye itself (`M2 = 0`).

### 2.7 Standard path: the final checks

Steps 1 to 3 are the end of `LocalPlayer.pick`. The reach filter used in steps 2, 3 and 5, with the MISS of step 4, is the static method `LocalPlayer.filterHitResult` (result, eye, reach).

1. If there is a choice and the squared distance from `E` to its hit location is **strictly less** than `D2` (§2.4), the candidate result is the ENTITY result (entity, hit location). An eye-inside pick has squared distance 0.
2. The ENTITY result is then filtered with the entity reach: if the squared distance from `E` to the hit location is strictly less than `Re^2` the result is ENTITY. Otherwise the result is **MISS** (step 4). The block found in §2.4 is not used in this case.
3. If step 1 did not give an entity, the block ray's result is filtered with the block reach: a result whose location is strictly closer than `Rb` is kept (BLOCK, or the ray's own MISS); otherwise it becomes MISS (step 4).
4. A MISS made by a filter is a block-miss result whose location is the rejected location `X`, whose direction is the direction nearest to `X - E` and whose block position is the block containing `X`.
5. The same filter (location strictly closer than the given reach, else the MISS of step 4) is what §2.3 applies with `Rb` to a BLOCK result of the attack-range path.

Why both reaches matter: with the default reaches (4.5 and 3.0) the ray is 4.5 long, so a block is found up to 4.5 away and limits the entity search, but an entity is accepted only below 3.0. An entity between 3.0 and the block behind it gives MISS, and the block behind it cannot be clicked through the entity (§7 example E2).

### 2.8 The attack-range path

Only for an active item with an `attack_range` component. Read in outline (`AttackRange.getClosesetHit`, `ProjectileUtil.getHitEntitiesAlong`); the many-hit helper it uses was not read line by line, and the operand order of the two comparisons below is (inferred) (Open question 2).

- Direction: the picker's head look angle (not interpolated by the partial tick). Start: the picker's current eye position (not interpolated) moved along the direction by the component's effective minimum range. End: the eye position moved along the direction by the effective maximum range plus `max(0, known movement of the picker . direction)`. Effective ranges take the creative or survival fields by the picker's creative state (17 §1.3).
- A block ray (outline shapes, no fluids, world border included) runs from the eye to the end. When it hits and the hit is closer to the eye than the start point is, the result is that BLOCK hit.
- Otherwise entity hits are collected along the start-to-end segment, limited by the block hit, with the pickable filter and the component's `hitbox_margin` as the box margin. When the collection is empty the block ray's result is returned (a hit or a miss).
- From a non-empty collection the hit whose location is nearest to the interpolated eye `E` is the ENTITY result.

### 2.9 The other helper of the same name

The helper of §2.5 to §2.6 (`ProjectileUtil.getEntityHitResult` with a picker, a segment, a search box, a filter and a squared limit) has one caller in the client, the pick.

A second helper with the same name (level, excluded entity, segment, search box, filter, margin) serves projectiles (44-8 §6.1) and the `looking_at` predicate of 26 §10.8.1, which calls it with margin 0.0 (read in `PlayerPredicate`). This closes the "internals were not read" note of 26 §10.8.1. It differs from the pick's helper: the margin is one number added on all six sides of every candidate's bounding box (the pick radius is not used), there is no eye-inside rule (a candidate whose box holds the segment start has no entry point by §3 and is skipped), there is no vehicle rule, and the candidate with the smallest squared distance from the segment start to its entry point wins (the first visited of equal ones).

## 3. The ray against a box

The test of a segment from `A` to `B` against a box (`AABB.clip`) finds the first point where the segment **enters** the box through one of its faces. With `d = B - A` and a parameter limit `t_best` that starts at 1.0:

1. For each axis, in the order x, y, z: when the component of `d` on the axis is greater than `1.0E-7` the candidate face is the box's minimum face on that axis; when it is less than `-1.0E-7` it is the maximum face; otherwise the axis has no candidate face.
2. For a candidate face at coordinate `f` on axis `a`: `t = (f - A[a]) / d[a]`; the point `A + t x d` is accepted when `0 < t < t_best` and its two other coordinates each lie strictly between `min - 1.0E-7` and `max + 1.0E-7` of the box. An accepted face sets `t_best = t`.
3. With no accepted face there is no entry point. Otherwise the entry point is `A + t_best x d`.

Properties: a segment that starts inside the box has no entry point (its candidate faces lie behind the start); a segment that ends before the box has none (`t >= 1`); a face is entered only from outside. The entry point lies on the box surface, so for a thin box hit face-on the hit distance is the distance to the near face.

Containment of a point (`AABB.contains`) is `min <= coordinate < max` on each axis. Overlap of two boxes (`AABB.intersects`) is strict on each axis: `minA < maxB` and `maxA > minB`. The squared distance from a point to a box (`AABB.distanceToSqr`, used in §6.2) is the sum over the axes of `max(min - coordinate, coordinate - max, 0)^2`.

## 4. Pickable entities

### 4.1 The base rule

Three predicates of the entity class decide the pick. Their defaults in the base class `Entity`:

| Predicate | Default | Used by |
|---|---|---|
| Pickable (`isPickable`) | **false** | the candidate filter of §2.5; "can be hit by a projectile" is by default "alive and pickable" |
| Pick radius (`getPickRadius`) | **0.0** | the test box of §2.6 |
| Can be picked from inside (`canBePickedFromInside`) | **true** | the eye-inside rule of §2.6 |

"Removed" below is the entity's removal state: an entity is alive exactly while it is not removed (base rule), so on a client "not removed" holds for every entity that is still in the level.

### 4.2 Every override in the 26.3 class hierarchy

These are all the classes under `net.minecraft.world.entity` that declare one of the three predicates (found by listing the declared methods of every class of the package tree). A class not listed inherits from its nearest listed ancestor, or the base default.

| Class | Pickable | Pick radius | Other |
|---|---|---|---|
| `Entity` (base) | false | 0.0 | from inside: true |
| `LivingEntity` | not removed | (base) | |
| `Player` (extends `Avatar`, which extends `LivingEntity`) | not a spectator and the living rule | (base) | |
| `ArmorStand` (living) | the living rule and not a marker stand (44-9 §4.1) | (base) | |
| `EnderDragon` (a mob) | **false** | (base) | its parts are picked instead |
| `EnderDragonPart` (not a registered type; the dragon's parts) | true | (base) | |
| `SulfurCube` (a mob) | (living rule) | (base) | from inside: only while it has **no** body item |
| `BlockAttachedEntity` | true | (base) | |
| `Interaction` | true | (base) | not hit by projectiles |
| `EndCrystal` | true | (base) | |
| `AbstractBoat` | not removed | (base) | |
| `AbstractMinecart` | not removed | (base) | |
| `PrimedTnt` | not removed | (base) | |
| `FallingBlockEntity` | not removed | (base) | |
| `Projectile` | the entity type is in the tag `redirectable_projectile` | 1.0 when pickable, else 0.0 | |
| `AbstractArrow` (a projectile) | the projectile rule and not in the ground | (projectile rule) | |
| `ShulkerBullet` (a projectile) | true | (projectile rule: 1.0, since it is pickable) | |

The tag `minecraft:redirectable_projectile` (`data/minecraft/tags/entity_type/redirectable_projectile.json`) has three entries in this jar: `fireball`, `wind_charge`, `breeze_wind_charge`. A data pack can change it.

### 4.3 The 161 entity types by rule

The registry of entity types has 161 entries (21 §2). Each type's class was read from the factory of its registration (`EntityTypes`); the rule is that of its nearest ancestor in §4.2.

| Rule | Entity types |
|---|---|
| **Living rule** (pickable while not removed; radius 0): 90 types | `allay`, `armadillo`, `axolotl`, `bat`, `bee`, `blaze`, `bogged`, `breeze`, `camel`, `camel_husk`, `cat`, `cave_spider`, `chicken`, `cod`, `copper_golem`, `cow`, `creaking`, `creeper`, `dolphin`, `donkey`, `drowned`, `elder_guardian`, `enderman`, `endermite`, `evoker`, `fox`, `frog`, `ghast`, `giant`, `glow_squid`, `goat`, `guardian`, `happy_ghast`, `hoglin`, `horse`, `husk`, `illusioner`, `iron_golem`, `llama`, `magma_cube`, `mannequin`, `mooshroom`, `mule`, `nautilus`, `ocelot`, `panda`, `parched`, `parrot`, `phantom`, `pig`, `piglin`, `piglin_brute`, `pillager`, `polar_bear`, `pufferfish`, `rabbit`, `ravager`, `salmon`, `sheep`, `shulker`, `silverfish`, `skeleton`, `skeleton_horse`, `slime`, `sniffer`, `snow_golem`, `spider`, `squid`, `stray`, `strider`, `sulfur_cube` (not from inside while it has a body item), `tadpole`, `trader_llama`, `tropical_fish`, `turtle`, `vex`, `villager`, `vindicator`, `wandering_trader`, `warden`, `witch`, `wither`, `wither_skeleton`, `wolf`, `zoglin`, `zombie`, `zombie_horse`, `zombie_nautilus`, `zombie_villager`, `zombified_piglin` |
| **Player rule** (not a spectator, not removed): 1 | `player` |
| **Armor stand rule** (not removed and not a marker): 1 | `armor_stand` |
| **Never** (the dragon; its parts are always pickable): 1 | `ender_dragon` |
| **Always** (block-attached): 5 | `item_frame`, `glow_item_frame`, `painting`, `leash_knot`, `cushion` |
| **Always**: 2 | `interaction`, `end_crystal` |
| **Not removed** (boats and rafts): 22 | `acacia_boat`, `acacia_chest_boat`, `bamboo_raft`, `bamboo_chest_raft`, `birch_boat`, `birch_chest_boat`, `cherry_boat`, `cherry_chest_boat`, `dark_oak_boat`, `dark_oak_chest_boat`, `jungle_boat`, `jungle_chest_boat`, `mangrove_boat`, `mangrove_chest_boat`, `oak_boat`, `oak_chest_boat`, `pale_oak_boat`, `pale_oak_chest_boat`, `poplar_boat`, `poplar_chest_boat`, `spruce_boat`, `spruce_chest_boat` |
| **Not removed** (minecarts): 7 | `minecart`, `chest_minecart`, `command_block_minecart`, `furnace_minecart`, `hopper_minecart`, `spawner_minecart`, `tnt_minecart` |
| **Not removed**: 2 | `tnt`, `falling_block` |
| **Always, radius 1.0**: 1 | `shulker_bullet` |
| **Projectile rule** (pickable only when the type is in `redirectable_projectile`; radius 1.0 when pickable): 15 | In the tag as shipped, so pickable with radius 1.0: `fireball`, `wind_charge`, `breeze_wind_charge`. Not in the tag as shipped, so not pickable: `dragon_fireball`, `egg`, `ender_pearl`, `experience_bottle`, `firework_rocket`, `fishing_bobber`, `lingering_potion`, `llama_spit`, `small_fireball`, `snowball`, `splash_potion`, `wither_skull` |
| **Arrow rule** (the projectile rule and not in the ground): 3 | `arrow`, `spectral_arrow`, `trident`. None is in the tag as shipped, so none is pickable |
| **Base default** (never): 11 | `area_effect_cloud`, `block_display`, `item_display`, `text_display`, `evoker_fangs`, `experience_orb`, `eye_of_ender`, `item`, `lightning_bolt`, `marker`, `ominous_item_spawner` |

The counts add up to 161 (90 + 1 + 1 + 1 + 5 + 2 + 22 + 7 + 2 + 1 + 15 + 3 + 11).

### 4.4 Cross-check with earlier documents

| Earlier statement | Result |
|---|---|
| 44-8 §2: pickable while not removed, boats and minecarts alike | confirmed |
| 44-8 §4.1 (shared `AbstractMinecart` row) | confirmed |
| 44-8 §6.1 (`Projectile`): pickable only for types in `redirectable_projectile`; pick radius 1.0 when pickable else 0 | confirmed |
| 44-8 §7.1 (abstract arrow table): "`isAttackable` false; `isPickable` while it is not in the ground" | **incomplete**. Read here: an abstract arrow is attackable exactly when its type is in `redirectable_projectile`, and pickable when its type is in that tag **and** it is not in the ground. With the shipped tag both are false for all three arrow types |
| 44-9 §4.1: armor stand pickable = living default and not marker | confirmed |
| 44-9 §5.1: block-attached entities pickable | confirmed |
| 44-9 §7 and 45-8 (interaction): pickable, not hit by projectiles | confirmed |
| 21 §6.2 (shulker bullet) | the bullet is always pickable; through the projectile rule its pick radius is 1.0 |

## 5. Item frame, glow item frame and painting boxes

### 5.1 Verification of 44-9 §5.2 to §5.4

The following statements of 44-9 were re-read in this round (`HangingEntity.recalculateBoundingBox`, `ItemFrame.createBoundingBox`, `Painting.calculateBoundingBox`, `Painting.offsetForPaintingSize`, `BlockAttachedEntity.setPos`) and are **correct as written**:

- the box is computed from the entity's block position `pos` and its facing, and the entity position is then set to the centre of that box;
- item frame: centre = centre of block `pos` moved by `-0.46875` along the facing; extent `0.0625` on the facing's axis and `0.75` on the two other axes (`1.0` instead of `0.75` while the frame holds an item with a map id); the same rule for all six facings;
- painting: centre = centre of block `pos` moved by `-0.46875` along the facing, then by `0.5` along the facing's counter-clockwise neighbour when the variant width is even (0 when odd), then by `0.5` upward when the variant height is even (0 when odd); extent `0.0625` on the facing's axis, the variant width on the other horizontal axis and the variant height on y;
- a call that sets the entity position to (x, y, z) sets `pos` to the block containing (x, y, z) and recomputes the box.

Constants used: facing steps DOWN (0, -1, 0), UP (0, 1, 0), NORTH (0, 0, -1), SOUTH (0, 0, 1), WEST (-1, 0, 0), EAST (1, 0, 0); counter-clockwise neighbours NORTH to WEST, WEST to SOUTH, SOUTH to EAST, EAST to NORTH; 3D ids DOWN 0, UP 1, NORTH 2, SOUTH 3, WEST 4, EAST 5; 2D ids SOUTH 0, WEST 1, NORTH 2, EAST 3. A box "of size (sx, sy, sz) around a centre" spans centre minus half the size to centre plus half the size on each axis. The glow item frame uses the item frame's rule unchanged.

The facing is the direction the front of the entity looks. The supporting block is the neighbour of `pos` against the facing, and the box lies inside `pos` flat against that neighbour.

### 5.2 Item frame and glow item frame at block (0, 0, 0)

For a frame at another block add the block coordinates. The entity position is the box centre.

Without a map:

| Facing | Box minimum | Box maximum | Entity position | Supporting block |
|---|---|---|---|---|
| DOWN | 0.125, 0.9375, 0.125 | 0.875, 1, 0.875 | 0.5, 0.96875, 0.5 | (0, 1, 0) |
| UP | 0.125, 0, 0.125 | 0.875, 0.0625, 0.875 | 0.5, 0.03125, 0.5 | (0, -1, 0) |
| NORTH | 0.125, 0.125, 0.9375 | 0.875, 0.875, 1 | 0.5, 0.5, 0.96875 | (0, 0, 1) |
| SOUTH | 0.125, 0.125, 0 | 0.875, 0.875, 0.0625 | 0.5, 0.5, 0.03125 | (0, 0, -1) |
| WEST | 0.9375, 0.125, 0.125 | 1, 0.875, 0.875 | 0.96875, 0.5, 0.5 | (1, 0, 0) |
| EAST | 0, 0.125, 0.125 | 0.0625, 0.875, 0.875 | 0.03125, 0.5, 0.5 | (-1, 0, 0) |

While the frame holds an item with a map id (`MAP_ID` component present) the two in-plane extents are 1.0 and the box covers the whole face; the entity position is unchanged:

| Facing | Box minimum | Box maximum |
|---|---|---|
| DOWN | 0, 0.9375, 0 | 1, 1, 1 |
| UP | 0, 0, 0 | 1, 0.0625, 1 |
| NORTH | 0, 0, 0.9375 | 1, 1, 1 |
| SOUTH | 0, 0, 0 | 1, 1, 0.0625 |
| WEST | 0.9375, 0, 0 | 1, 1, 1 |
| EAST | 0, 0, 0 | 0.0625, 1, 1 |

The box is recomputed whenever the frame's item changes (on the server when the item is set, on the client when metadata entry 9 arrives), so putting a map in or taking it out changes the box at once.

Rotation that goes with the facing (44-9 §5.3): horizontal facings have pitch 0 and yaw `2D id x 90` (SOUTH 0, WEST 90, NORTH 180, EAST 270); UP has pitch -90 and yaw 0; DOWN has pitch 90 and yaw 0.

### 5.3 Painting at block (0, 0, 0)

Width and height are the variant's `width` and `height` in blocks. The entity position is the box centre.

| Size (w x h) | Facing | Box minimum | Box maximum | Entity position |
|---|---|---|---|---|
| 1 x 1 | NORTH | 0, 0, 0.9375 | 1, 1, 1 | 0.5, 0.5, 0.96875 |
| 1 x 1 | SOUTH | 0, 0, 0 | 1, 1, 0.0625 | 0.5, 0.5, 0.03125 |
| 1 x 1 | WEST | 0.9375, 0, 0 | 1, 1, 1 | 0.96875, 0.5, 0.5 |
| 1 x 1 | EAST | 0, 0, 0 | 0.0625, 1, 1 | 0.03125, 0.5, 0.5 |
| 2 x 1 | NORTH | -1, 0, 0.9375 | 1, 1, 1 | 0, 0.5, 0.96875 |
| 2 x 1 | SOUTH | 0, 0, 0 | 2, 1, 0.0625 | 1, 0.5, 0.03125 |
| 2 x 1 | WEST | 0.9375, 0, 0 | 1, 1, 2 | 0.96875, 0.5, 1 |
| 2 x 1 | EAST | 0, 0, -1 | 0.0625, 1, 1 | 0.03125, 0.5, 0 |
| 1 x 2 | NORTH | 0, 0, 0.9375 | 1, 2, 1 | 0.5, 1, 0.96875 |
| 1 x 2 | SOUTH | 0, 0, 0 | 1, 2, 0.0625 | 0.5, 1, 0.03125 |
| 1 x 2 | WEST | 0.9375, 0, 0 | 1, 2, 1 | 0.96875, 1, 0.5 |
| 1 x 2 | EAST | 0, 0, 0 | 0.0625, 2, 1 | 0.03125, 1, 0.5 |
| 4 x 4 | NORTH | -2, -1, 0.9375 | 2, 3, 1 | 0, 1, 0.96875 |
| 4 x 4 | SOUTH | -1, -1, 0 | 3, 3, 0.0625 | 1, 1, 0.03125 |
| 4 x 4 | WEST | 0.9375, -1, -1 | 1, 3, 3 | 0.96875, 1, 1 |
| 4 x 4 | EAST | 0, -1, -2 | 0.0625, 3, 2 | 0.03125, 1, 0 |

For an even width or height the entity position lies on a block boundary, so the block containing the entity position is **not** `pos` (2 x 1 SOUTH: the position x is 1.0, which is block x = 1, while `pos` x = 0). The block position therefore has to be carried separately and must never be re-derived from the box centre of a painting. For an item frame the block containing the entity position is always `pos`.

### 5.4 What the Add Entity packet carries and what the client does

**Server to client (`ItemFrame.getAddEntityPacket`, `Painting.getAddEntityPacket`; the glow item frame inherits the item frame's).** The Add Entity packet (05a 0x01) of an item frame, a glow item frame and a painting is built with:

| Field | Value |
|---|---|
| X, Y, Z | the **block position** `pos` as three integers converted to doubles (for a frame in block (10, 64, 20): 10.0, 64.0, 20.0). Not the box centre |
| Pitch, Yaw | the entity's pitch and yaw (§5.2 for frames; a painting has pitch 0 and yaw `2D id x 90`) |
| Head yaw | the entity's head yaw (the base value; not used by the client for these types) |
| Data | the facing's **3D id** (0 to 5), also for a painting |
| Movement | the entity's velocity (zero for these types) |

**Client on Add Entity (`Entity.recreateFromPacket`, then the override in `ItemFrame` and `Painting`).** In order:

1. The packet position becomes the base of the position delta codec and the entity is placed at the packet position with the packet rotation. Placing a block-attached entity at (x, y, z) sets `pos` to the block containing (x, y, z), which is the sent block position, and recomputes the box with the facing the entity has at that moment (the metadata default, SOUTH; for a painting also the default variant, the first entry of the painting variant registry, 21 §8.9.1).
2. The entity id, UUID and velocity are taken from the packet.
3. The facing is set to the direction with the 3D id in Data (decoded as `abs(Data mod 6)`, 45-9 §6.1). Setting the facing sets the rotation of §5.2 and recomputes the box from `pos` and the new facing; the entity position becomes the box centre. An item frame also resets the base of its position delta codec to the new centre every time its box is recomputed.

After step 3 the client's box and entity position are those of §5.2 or §5.3 for the default (no map; default variant) state.

**Client on Set Entity Data (05b 0x65).** Each received entry triggers a recomputation where it matters:

| Entry | Effect on the box |
|---|---|
| 8, facing (all hanging entities) | the facing is set again from the metadata value (same effect as step 3: rotation, box, position) |
| 9, item (item frame, glow item frame) | the box is recomputed (0.75 or 1.0 in-plane extent by the map rule of §5.2) |
| 9, variant (painting) | the box is recomputed with the variant's width and height |

So the final client box is a function of (`pos`, facing, map or variant) only, exactly as on the server. The generic box rule "registry width by height, centred on x and z, from y upward" is never used for these three types, and the 0.5 x 0.5 dimensions of their registry entries (21 §2) do not describe their boxes.

**Later position updates.** Any packet or call that places the entity at a position goes through the same rule: `pos` becomes the block containing the given position and the box and entity position are recomputed. A painting's tracking position (the position the server's tracker compares and sends) is the lower corner of `pos`, not the box centre, which keeps the rule consistent for even sizes (§5.3). An item frame's tracking position is its entity position (the box centre), whose containing block is `pos`. Neither type sends periodic position updates (21 §2: no update interval, no delta tracking).

## 6. The attack click and the use click on an entity

Both clicks read the stored crosshair result of §2. Only the ENTITY branch is described in full; the BLOCK and MISS branches are named where the order depends on them (13 §2.2 and 58 §2 own them).

Packets named here: Attack (05c 0x01: entity id), Interact (05c 0x1A: entity id, hand, location, secondary action flag), Punch (05c 0x2E: no fields), Set Carried Item (05c 0x36), Spectator Action (05c 0x3F), Use Item (05c 0x43). In this version the Interact packet has a single form: there is no separate "interact" and "interact at" pair, and the client has no serverbound swing packet.

### 6.1 The attack click (`Minecraft.startAttack`)

Gates, in order; the first that applies ends the click with nothing sent:

1. the miss cooldown is running (`missTime > 0`, 13 §2.2);
2. the local player's hands are busy (`LocalPlayer.isHandsBusy`; where the flag is set was not read in this round);
3. the game mode is spectator: the client sends Spectator Action with the crosshair entity's id when the result is ENTITY, or with no entity otherwise, and the click ends (no Attack, no Punch);
4. the main-hand item is not enabled by the level's feature flags;
5. the main-hand item cannot attack yet (`cannotAttackWithItem(stack, 0)`: its `minimum_attack_charge`, 17 §1.3);
6. the main-hand item has a `piercing_weapon` component: the piercing attack runs instead and the click ends (not covered here).

Then, for an ENTITY result:

1. If the main-hand item has an `attack_range` component, the hit location must be in range: the distance from the player's current eye position to the hit location must be at least `effective minimum range - hitbox_margin` and at most `effective maximum range + hitbox_margin`. When it is not, step 2 is skipped (step 3 still runs). An item without the component has no such test.
2. The attack (`MultiPlayerGameMode.attack`), in order:
   a. if the selected hotbar slot differs from the one last sent, Set Carried Item is sent with the new slot;
   b. **Attack** is sent with the entity's network id;
   c. the local player's own attack routine runs on the target as a prediction (17 §4.2). Its first step is the attack gate: nothing happens when the target is not attackable, or when the target's "skip attack interaction" hook returns true. For a block-attached entity that hook, on the client, returns true when the level forbids the player to interact at `pos`, and otherwise returns the result of a simulated hurt with a player-attack damage of amount 0 (44-9 §5.1);
   d. the attack strength ticker is reset;
   e. for a player with instant build (creative) the block-break delay is set to 5 (13 §2.2).
3. The local player swings the main hand with the main-hand item's attack swing animation (local only), and then **Punch** is sent.

So the order on the wire for a left click on an entity is: [Set Carried Item when the slot changed], Attack, Punch. A left click on a block or on nothing also ends with the local swing and Punch (after the block-break start or the miss handling); Punch is what tells the server that the arm was swung. The server's handling of Punch (`handlePunch`): reset the idle timer, swing the player's main hand with the main-hand item's attack animation, which sends Swing Animation (05b 0x7B) to the players tracking the sender and not to the sender, and reset the attack strength ticker. The server's handling of Attack is 17 §4.1.

Interaction entities and marker armor stands: the Attack packet is sent for any ENTITY result; whether the attack does anything is decided by the gate of step 2c and by the server (44-9 §7 for `interaction`).

### 6.2 The use click (`Minecraft.startUseItem`)

Gates, in order: nothing happens while a block is being destroyed; the right-click delay is set to 4 ticks; nothing happens while the hands are busy.

Then the hands are tried in the order **main hand, off hand**. For each hand:

1. If the item in that hand is not enabled by the level's feature flags the whole click ends.
2. For an ENTITY result:
   a. if the entity's block position is outside the world border the whole click ends;
   b. the entity must be within the entity interaction range with margin 0: the squared distance from the player's current eye position to the entity's bounding box (§3) must be strictly less than `Re^2`; a removed entity fails. On failure the Interact step is skipped and the click continues at step 3;
   c. the interaction (`MultiPlayerGameMode.interact`): Set Carried Item when the selected slot changed; then **Interact** is sent with
      - entity id: the entity's network id,
      - hand: the hand being tried (0 main, 1 off),
      - location: the crosshair hit location minus the entity position (x, y, z), a vector **relative to the entity position** (for a hanging entity the box centre, §5), encoded as LpVec3 (00 §4.6),
      - secondary action: the local player's sneak (shift key) state;
   d. after sending, a spectator's result is PASS; otherwise the client runs the interaction locally as a prediction (`Player.interactOn`: the entity's own interact rule first; when that does not consume the click, the hand has an item and the entity is living, the item's rule for living entities);
   e. if the local result is a success: when its swing source is "predicted" the local player swings that hand with the item's interact swing animation (local only); the whole click ends. Results by constant: `SUCCESS` has swing source predicted, `SUCCESS_SERVER` has swing source server-only, `CONSUME` has none; all three count as success here;
   f. any other local result (PASS, FAIL, try-with-empty-hand) continues at step 3.
3. If the hand's item stack is not empty, the plain item use runs for that hand (`MultiPlayerGameMode.useItem`, which sends Use Item; 58 §2). A success there swings as in 2e when predicted, and ends the whole click.
4. Otherwise the next hand is tried.

Consequences:

- One right click on an entity sends at most two Interact packets (main hand, then off hand), and the second is sent only when the client's local prediction for the main hand was not a success and the main-hand item use (if any) was not a success either.
- When the local prediction for the main hand is not a success and the main hand holds an item, a Use Item packet for the main hand goes out between the two Interact packets.
- For an item frame (44-9 §5.3, client rule): the local result is PASS for a fixed frame, SUCCESS when the frame holds an item or the hand holds one, else PASS. So a right click with anything in the main hand, or on a frame that holds an item, sends exactly one Interact (main hand) and swings the main hand locally. A right click with two empty hands on an empty frame sends Interact for the main hand and then for the off hand, with no swing.
- For a painting the entity's interact rule is the base rule (PASS on the client), so both hands are tried.

**Server side (`handleInteract`), in order:** ignored until the client has finished loading; the idle timer is reset; the player's sneak state is set from the packet's secondary action flag (53 §10); ignored when the entity (or dragon part) with that id does not exist or its block position is outside the world border; ignored unless the entity's bounding box is within the entity interaction range plus 3.0 (same box distance as step 2b, with `Re + 3.0`); ignored when the item in the packet's hand is not enabled; then the player's interaction runs with the entity, the hand and the packet's location. On a success: the `player_interacted_with_entity` trigger fires (with a copy of the hand's stack taken before the interaction when the result was an item interaction, else with an empty stack); and when the result asks for a swing (swing source not none) the server swings the hand with the stack's interact animation and resets the attack strength: for swing source "predicted" the Swing Animation packet goes to the other tracking players only, for "server-only" it goes to the tracking players and to the sender.

The location is passed to the entity's interact rule. The item frame's rule does not use it (44-9 §5.3); the armor stand's does (44-9 §4.3).

## 7. Worked examples

All examples use exact arithmetic for the view vector (yaw 180 gives V = (0, 0, -1), and so on); the table sine and cosine of 10 §16 differ from these values by rounding only. Unless stated the player is in survival mode with default attributes (`Rb` = 4.5, `Re` = 3.0), holds nothing, rides nothing, and no other entity is near.

**Setting S.** A stone block at (0, 0, -1). An item frame without a map in block (0, 0, 0) facing SOUTH: box [0.125, 0.125, 0] to [0.875, 0.875, 0.0625], entity position (0.5, 0.5, 0.03125) (§5.2). The stone block's south face is the plane z = 0.

**E1. Straight on, in reach.** Eye (0.5, 0.5, 2.5), yaw 180, pitch 0, V = (0, 0, -1). `L` = 4.5. The block ray hits the stone face at (0.5, 0.5, 0): `D2` = 6.25, `L'` = 2.5, `End` = (0.5, 0.5, 0). The frame is a candidate (pickable, box inside the search box). Test box = bounding box (radius 0). The ray enters through the box's maximum z face (the z component of the direction is negative): `t` = (0.0625 - 2.5) / (-2.5) = 0.975, point (0.5, 0.5, 0.0625), `d2` = 2.4375^2 = 5.94140625 < 6.25. Final checks: 5.94140625 < `D2`; 5.94140625 < 9. **Result: ENTITY, the frame, hit location (0.5, 0.5, 0.0625), distance 2.4375.**

**E2. Straight on, out of entity reach.** Eye (0.5, 0.5, 3.5), same direction. Block hit at distance 3.5 (`D2` = 12.25). Frame entry at distance 3.4375, `d2` = 11.81640625 < 12.25, so the frame is the choice. Entity reach filter: 11.81640625 is not below 9. **Result: MISS** (location (0.5, 0.5, 0.0625), direction NORTH, block position (0, 0, 0)). The stone block is not targeted. In creative mode (`Re` = 5.0, `Rb` = 5.0): 11.81640625 < 25, **result ENTITY**.

**E3. Beside the frame.** Eye (0.9, 0.5, 2.5), same direction. The ray's x = 0.9 is outside the frame's x extent (0.875 + 1.0E-7), so there is no entry point. Block hit at (0.9, 0.5, 0), distance 2.5 < 4.5. **Result: BLOCK**, the stone block, face SOUTH. With a map in the frame the box covers x from 0 to 1 and the result is ENTITY at distance 2.4375.

**E4. Frame on a floor.** A frame in block (0, 0, 0) facing UP (supporting block (0, -1, 0)): box [0.125, 0, 0.125] to [0.875, 0.0625, 0.875], entity position (0.5, 0.03125, 0.5). Eye (0.5, 2.0, 0.5), pitch 90 (straight down), V = (0, -1, 0). Block hit on the floor at y = 0, distance 2.0, `D2` = 4. Frame entry through the maximum y face at (0.5, 0.0625, 0.5), distance 1.9375, `d2` = 3.75390625 < 4 and < 9. **Result: ENTITY**, distance 1.9375.

**E5. Frame facing WEST seen from the west.** Frame in block (0, 0, 0) facing WEST (supporting block (1, 0, 0)): box [0.9375, 0.125, 0.125] to [1, 0.875, 0.875], entity position (0.96875, 0.5, 0.5). Eye (-2.0, 0.62, 0.5), yaw -90, pitch 0, V = (1, 0, 0). Block hit on the west face of block (1, 0, 0) at x = 1, distance 3.0, `D2` = 9. Frame entry through the minimum x face at (0.9375, 0.62, 0.5), distance 2.9375, `d2` = 8.62890625 < 9 (both the block limit and `Re^2`). **Result: ENTITY**. Interact location for a use click: (0.9375 - 0.96875, 0.62 - 0.5, 0.5 - 0.5) = (-0.03125, 0.12, 0).

**E6. Two entities in line.** A pig's box is entered at distance 1.5 and a frame behind it at 2.4; neither shares a vehicle with the player. Whatever the visit order, the pig is the result: visited first, it sets `best` = 2.25 and the frame (5.76) is not considered; visited second, 2.25 < 5.76 replaces the frame.

**E7. The player's own mount.** The player rides a horse and looks down so that the ray enters the horse's box at distance 0.9, with a block hit at distance 2.0. The horse shares the player's root vehicle and `best` is 4.0, not 0, so the horse is not chosen. **Result: BLOCK.**

**E8. Eye inside a box.** The player's eye is inside the box of a boat it does not ride, and a zombie stands 2.0 ahead. If the boat is visited after the zombie: the zombie sets `best` = 4.0; the boat, eye inside, becomes the choice with location = eye and `best` = 0. Result ENTITY, the boat, at distance 0. If the boat is visited first: the boat becomes the choice with `best` = 0; the zombie is then considered because `best` is 0, replaces the boat and sets `best` = 4.0. Result ENTITY, the zombie. (Consequence 3 of §2.6; Open question 1.)

**E9. Attack click in E1.** Left click with the same slot as last sent: packets, in order: Attack (entity id of the frame), Punch. Locally: the attack prediction on the frame, attack strength reset, main-hand swing.

**E10. Use click in E1 holding a stick in the main hand, not sneaking, frame empty.** Hit location (0.5, 0.5, 0.0625), entity position (0.5, 0.5, 0.03125). Range test: the eye (0.5, 0.5, 2.5) is 2.4375 from the box, 5.94140625 < 9. Packets: Interact (entity id, hand 0, location (0, 0, 0.03125), secondary action false). Local result SUCCESS (the hand holds an item), swing source predicted: local main-hand swing, click ends. No Interact for the off hand, no Use Item.

**E11. Use click in E1 with both hands empty on an empty frame.** Interact (hand 0, location (0, 0, 0.03125), false); local result PASS; the main hand is empty so no Use Item; Interact (hand 1, same location, false); local result PASS; nothing more. No swing.

**E12. Add Entity for a frame.** A glow item frame in block (10, 64, 20) facing EAST. Add Entity: X = 10.0, Y = 64.0, Z = 20.0, pitch 0, yaw 270, Data = 5. Client: `pos` = (10, 64, 20); after the facing is set the box is [10, 64.125, 20.125] to [10.0625, 64.875, 20.875] and the entity position is (10.03125, 64.5, 20.5).

**E13. Add Entity for a painting.** A 2 x 1 painting in block (10, 64, 20) facing SOUTH. Add Entity: X = 10.0, Y = 64.0, Z = 20.0, pitch 0, yaw 0, Data = 3. After the facing is set and metadata entry 9 (the variant) has arrived: box [10, 64, 20] to [12, 65, 20.0625], entity position (11.0, 64.5, 20.03125) (the saved position of 45-9 §14.3).

## 8. Validation

Assertions a test suite can make from this document:

1. Pick: E1 gives ENTITY at distance 2.4375; E2 gives MISS in survival and ENTITY in creative; E3 gives BLOCK without a map and ENTITY with one; E4 and E5 give ENTITY at 1.9375 and 2.9375.
2. An entity whose entry point is not strictly closer than the block hit point is not picked; an entity at or beyond the entity reach gives MISS, never the block behind it.
3. With no eye-inside candidate the nearest entry point wins and the result does not depend on the visit order (E6). The picker's vehicle and fellow passengers are not picked from outside (E7).
4. The box test of §3: a segment starting inside a box has no entry point; a ray along z = constant at x = 0.875 + 2.0E-7 misses a box whose maximum x is 0.875, and at x = 0.875 + 0.5E-7 it hits.
5. Pickable per type equals the table of §4.3: 11 base-default types and the 15 non-tag projectiles and arrows are never candidates; the dragon is not, its parts are; a spectator player and a marker armor stand are not.
6. The pick radius is 1.0 for `fireball`, `wind_charge`, `breeze_wind_charge` and `shulker_bullet` and 0 for every other type with the shipped tag.
7. Boxes: the 12 rows of §5.2 and the 16 rows of §5.3; a frame's box changes between the two tables of §5.2 when a map item is set or removed.
8. Add Entity of a frame or painting carries integer block coordinates and the facing's 3D id (E12, E13); a client fed that packet and metadata entries 8 and 9 holds the box and position of §5.
9. Left click on an entity: Attack then Punch, and no other packet when the slot is unchanged (E9). Right click: the packet sequences of E10 and E11; the Interact location equals hit location minus entity position.
10. A spectator's left click sends only Spectator Action.

## 9. Open questions

1. **Candidate visit order.** The order in which the level's entity lookup yields the candidates (by entity section, then by the section's storage order) was not read. It decides the result only in the cases of §2.6 consequence 3 (an eye-inside candidate together with another candidate on the ray) and for exactly equal entry distances.
2. **The attack-range path (§2.8).** `ProjectileUtil.getManyEntityHitResult` (how the collection is built, how the margin and the two boolean arguments are used, how the block hit limits it) was not read line by line; §2.8 is an outline. It applies only while the active item has an `attack_range` component.
3. **The piercing attack** (`MultiPlayerGameMode.piercingAttack`) taken by the attack click for an item with a `piercing_weapon` component was not read.
4. **Where the hands-busy flag is set** (`LocalPlayer.handsBusy`, gate of §6.1 and §6.2) was not read in this round.
5. **The local attack prediction on a non-living target** beyond the attack gate (§6.1 step 2c) is 17 §4.2; what the simulated hurt of a block-attached entity does on the client (`hurtOrSimulate` with a client level, `hurtClient`) was read only as far as 44-9 §5.1 states it.
6. **Head yaw in Add Entity** for hanging entities (§5.4): the value sent is the entity's head yaw as the base class reports it; which value that is for a hanging entity was not traced (the client does not use it for these types).
