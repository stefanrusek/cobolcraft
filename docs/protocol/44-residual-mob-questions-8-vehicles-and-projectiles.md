# Residual mob questions, part 8: vehicles and projectiles

| Item | Value |
|---|---|
| Covers | Boats, rafts and chest boats (status, buoyancy, steering, passenger seats, bubble columns, damage); minecarts (the two movement behaviours and how one is chosen, rail physics, slope handling, every kind: plain, chest, hopper, furnace, TNT, spawner, command block); passenger attachment points of the player, the mannequin, boats, minecarts and the camel; the client-side smoothing of entity movement (section 15: the interpolation handlers of every entity type with the 161 update intervals, the packet handlers, the head, body, walk and swing animation values the renderer receives; 15.11: the body and head yaw of a mob on the server and on the client, the body rotation control, the look control, the two look goals, the head limits per mob and which yaw each packet carries); the local player as a passenger (section 16: what the client does with Set Passengers, the rider's tick and seat position, the steering inputs, the packets sent while riding, dismount on both sides, the clientbound Move Vehicle, the eye height); the projectile framework (ownership, shooting, hit detection, deflection, gravity and drag orders), arrows (piercing, knockback, pickup, despawn), wind charges, fireball motion, thrown-item physics, lingering potion clouds, and the cross-reference of every mob ranged attack |
| Closes | 21 Open question 14 (boats and minecarts); 18 Open question 1 (seats: boats, rafts, chest boats, player, mannequin, camel); 18 Open question 12 (projectiles); its own Open question 18 (vehicle interpolation) and 44-x2 Open question 14 (client smoothing of living entities), both by section 15, except the experimental minecart behaviour (Open question 21); its own Open question 17 (the `setInput` mapping and the Paddle Boat handler) by section 16 |
| Not here | `thunderHit` effects, item pickup and throw delays (21 Open question 13: other rounds); the area effect cloud application loop and decorations (part 9); explosion internals (20 section 6 and later rounds) |
| Source artifact | `minecraft-26.3-client.jar`, SHA-256 `4508d006323f24fa02876310c192d739af56516eb259000ac50f0909a68c9a2d` (already recorded in [README.md](README.md); version 26.3, protocol 777, data version 5023) |
| Method | Static reading of the shipped bytecode (`javap -c -p -constants`) of `net.minecraft.world.entity.vehicle.*`, `net.minecraft.world.entity.projectile.*`, `Entity`, `EntityTypes`, `Avatar`, `Camel`, `GameRules`, `FeatureFlags`, `DismountHelper`, `HopperBlockEntity`, `MinecartHopper`, `ThrownTrident`, `Mth`, `Breeze`, `WindCharge`, `BoatDispenseItemBehavior`, `FishingHook`, `AbstractThrownPotion`, `ThrownSplashPotion`, `LlamaSpit`, `BoatItem`, `MinecartItem`, `ArrowItem`, `TridentItem` and `AbstractContainerMenu`, and, for section 15, `InterpolationHandler`, `AbstractInterpolationHandler`, `LinearInterpolationHandler`, `SteppedInterpolationHandler` (with its `InterpolationData` and `Step`), `PositionAndRotation`, `PositionPath`, `ClientPacketListener`, `ClientLevel`, `RemotePlayer`, `LocalPlayer`, `Player`, `LivingEntity` (with `SwingState`), `WalkAnimationState`, `LivingEntityRenderer`, `AbstractMinecart`, `OldMinecartBehavior`, `MinecartBehavior`, `Shulker`, `AbstractArrow`, `Vec3` and the `EntityTypes` static initialiser, and a listing of `data/minecraft/datapacks/`, and, for section 16, the classes and methods named at its head (the riding code of `ClientPacketListener`, `ClientLevel`, `Minecraft`, `LocalPlayer`, `KeyboardInput`, `Input`, `Player`, `LivingEntity`, `Entity`, `EntityAttachments`, `Avatar`, `AbstractBoat`, `ServerPlayer`, `ServerLevel`, `ServerEntity`, `ServerGamePacketListenerImpl`, `Relative`, `ServerboundMoveVehiclePacket`), and, for section 16.10, `AbstractBoat.getDismountLocationForPassenger`, `Entity.getCollisionHorizontalEscapeVector`, `Entity.getDismountLocationForPassenger`, `BlockGetter.getBlockFloorHeight` (both overloads), `LevelReader.isWaterAt`, `BlockPos.containing`, `Vec3.upFromBottomCenterOf`, `LivingEntity` and `Player` (`getDismountPoses`, `getLocalBoundsForPose`, `getDimensions`), the pose table of `Avatar`, `Mth` (`sin`, `cos`, `sqrt`, `floor`, `SQRT_OF_TWO`) and the member lists of `Boat`, `Raft`, `ChestBoat`, `ChestRaft`, `AbstractChestBoat` and `VehicleEntity`, the fluid tag file `data/minecraft/tags/fluid/water.json`, `SlabBlock.getFluidState`, `Entity.getBbWidth`, and a search of every class of the jar for a declaration of `getDismountPoses`, with no execution. Every value was read; nothing was taken from memory without a read. Where a statement is an inference it says "(inferred)" |
| Status | Written by the reader for the gameplay story "all the standard mobs exist and have their standard behavior" in `tickets/CC-0001-client-polish.md`; GAP-31 of `docs/design/README.md` (RS26) |

Class names in backticks say where a fact was read; they are not the design. Tick = 1/20 s, distances in blocks, velocities in
blocks per tick unless stated. "Move" means the standard entity move with collision (`Entity.move`, 18 section 3). Angles in the
formulas are degrees unless written "rad". Tags and rules cited by name (`rails`, `can_turn_in_boats`, `deflects_projectiles`,
`redirectable_projectile`, `furnace_minecart_fuel`, `blocks_wind_charge_explosions`, game rules) are data or rule names: their
members come from the data pack (04 section 1, 21 section 3).

Nothing in this document is marked "(recalled, not verified)": values that were not read were left out and listed in the Open questions.

## Contents

1. [Cross-references and corrections to earlier documents](#1-cross-references-and-corrections-to-earlier-documents)
2. [The shared vehicle base](#2-the-shared-vehicle-base)
3. [Boats, rafts and chest boats](#3-boats-rafts-and-chest-boats)
4. [Minecarts](#4-minecarts)
5. [Passenger seats and attachment points](#5-passenger-seats-and-attachment-points)
6. [The projectile framework](#6-the-projectile-framework)
7. [Arrows (supplement to 17 section 3.9)](#7-arrows)
8. [Wind charges](#8-wind-charges)
9. [Fireballs and skulls: motion model](#9-fireballs-and-skulls-motion-model)
10. [Thrown items: physics, ender pearl, lingering potion](#10-thrown-items)
11. [Mob ranged attacks: where each one is specified](#11-mob-ranged-attacks)
12. [Worked examples](#12-worked-examples)
13. [Validation](#13-validation)
14. [Open questions](#14-open-questions)
15. [Client-side smoothing of entity movement](#15-client-side-smoothing-of-entity-movement-interpolation-handlers-head-body-walk-and-swing)
16. [The local player as a passenger](#16-the-local-player-as-a-passenger)

## 1. Cross-references and corrections to earlier documents

What other documents already specify and is not repeated here:

| Topic | Where |
|---|---|
| Entity sizes, tracking ranges, metadata indexes of boats, minecarts and projectiles | 18 section 1.1, 21 section 2 and Appendix A, 21 section 8.8 and 8.9 |
| Bow, crossbow, trident, fishing hook, ender pearl, snowball, egg, splash potion, firework rocket, spear, elytra | 17 sections 3.9 to 3.13, 3.15 |
| Eye of ender, experience bottle, llama spit, ominous item spawner, breeze wind charge explosion | 21 sections 8.12, 8.13, 8.14, 8.17, 8.18 |
| Ghast, blaze, shulker bullet, dragon fireball, wither skull behaviours | 21 sections 5.1, 5.2, 6.2, 6.4 (dragon fireball), 7.2 |
| Skeleton family bow goal and shot, pillager and piglin crossbow, drowned trident, witch potion, snow golem snowball, llama spit | 20 sections on those mobs, 19 (snow golem, llama) |
| Knockback arithmetic of `LivingEntity` (`knockback` function) and the projectile knockback direction | 18 section 7 (4.6 of 17) |
| Entity tracking packets (Add Entity, Set Entity Motion, Teleport) | 18 section 9, 05a, 05b |

Corrections and clarifications to earlier text:

1. **Arrow knockback** (`AbstractArrow.doKnockback`, read): 17 section 3.9 says the vertical component is added "when the horizontal
   speed is tiny". It is **always** 0.1. The rule is in section 7.4 below. Use this one.
2. **Piercing** (`AbstractArrow.onHitEntity` and `stepMoveAndHit`, read): the arrow is discarded on the **next** hit attempt after the
   ignore set holds `pierce + 1` entities, not at the moment the set fills (section 7.3). A pierce level of N therefore damages N + 1
   entities, and a further entity on the line discards the arrow without damage.
3. **A blocked arrow** (the hurt call returns false, for example a shield or invulnerability) bounces: it is deflected with
   `REVERSE` and a vector of 0.2 on each axis, the target's previous fire ticks are restored, and a nearly stopped arrow drops its
   item and disappears (section 7.3 step 9). 17 does not state this.
4. **Wither skull** (21 section 7.2): the inertia when not dangerous is 0.95 (the base value, read in `AbstractHurtingProjectile.getInertia`),
   the skull's hit explosion has radius 1.0, no fire, interaction MOB, after which the skull is discarded, and `isOnFire` is always false.
5. **Fishing hook** (10.1): the 0.15 particle ramp belongs to the waiting phase (`timeUntilLured`), not the approaching phase; the pull on retrieve uses the hook position; the hook is discarded beyond 32 blocks or without a rod in hand.
6. **Thrown potions** (10.2): block hits douse fire in a 6-position pattern before the common hit; water-bottle effects use the potion's own box while splash effects use the box moved to the hit location.

## 2. The shared vehicle base

`VehicleEntity` is the base of boats and minecarts. Fields: hurt time (metadata 8, int, default 0), hurt direction (metadata 9, int,
default 1), damage (metadata 10, float, default 0.0); the defaults 0, 1, 0.0 were read in `VehicleEntity.defineSynchedData`.

**Hurt on the client** (`hurtClient`): always returns true (the swing is accepted; nothing else happens).

**Hurt on the server** (`hurtServer(level, source, amount)`), in order:

1. If the entity is removed: return true. If it is invulnerable to the source (base invulnerability test, 18 section 7): return false.
2. `hurtDir = -hurtDir`; `hurtTime = 10`; mark the entity hurt (it is re-sent).
3. `damage += amount x 10`.
4. Game event `ENTITY_DAMAGE` with the attacking entity as the source.
5. `creative` = the attacker is a player with infinite materials (`abilities.instabuild`).
6. If (not `creative` and `damage > 40`) or `shouldSourceDestroy(source)`: **destroy**. The base `shouldSourceDestroy` returns false;
   only the TNT minecart overrides it (it returns the TNT-ignition test of 4.6, so a fire, explosion or burning-projectile source takes
   the destroy path even when `damage` is 40 or less). Otherwise, if `creative`: discard immediately (no drop).
7. Return true.

So a non-creative player destroys a boat or minecart when the accumulated damage exceeds 40: that is amounts summing past 4.0
(each hit adds 10 x amount), for example one hit of 5 or more, or two of 2.1 or more. `damage` decays by 1 per tick and `hurtTime` by 1 per tick (sections 3.2 and 4.2).

**Destroy** (`destroy(level, damageSource)` calls `destroy(level, dropItem)`): `kill(level)`; if the game rule `entity_drops` is false stop;
otherwise spawn the drop item (one item, named after the vehicle's custom name if it has one) at the vehicle's position. Container
variants additionally scatter their contents (sections 3.9 and 4.6). Boats drop the item their type supplies (the matching boat, raft, chest boat
or chest raft item); plain, spawner and (for `MinecartSpawner`) minecart kinds drop `minecart`; the other kinds drop their own item
(`chest_minecart`, `furnace_minecart`, `hopper_minecart`, `tnt_minecart`, `command_block_minecart`: read in each `getDropItem`).

**Explosions**: `ignoreExplosion(explosion)` is true when the explosion's indirect source is a `Mob` and the rule `mob_griefing` is false.

**`animateHurt(yaw)`** (client, run when the client is told the entity was hurt): `hurtDir = -hurtDir`, `hurtTime = 10`; boats then multiply `damage` by 11; minecarts do `damage += damage x 10`
(that is x 11 too).

`isPickable` is true while the entity is not removed (boats and minecarts alike). `VehicleEntity.getDimensionChangingDelay` returns **10** ticks (read; the base `Entity` value depends on the passengers and is not used by boats and minecarts), so boats and minecarts have a portal cooldown of 10, against 2 for projectiles (6.1).

## 3. Boats, rafts and chest boats

### 3.1 Constants and facts

| Item | Value |
|---|---|
| Classes | `Boat` and `ChestBoat` (wooden), `Raft` and `ChestRaft` (bamboo); the 22 entity types of 21 Appendix A. Chest variants extend `AbstractChestBoat` |
| Size | 1.375 x 0.5625, tracking range 10, update interval 3 (18 section 1.1) |
| Collision | `canBeCollidedWith` true, `isPushable` true; `canCollideWith(other)` (`canVehicleCollide`): true when the other entity is collidable or pushable and is not a passenger of the same vehicle. What this makes of a boat as a solid entity that players stand on (the collider query, every class that replaces the two methods, the state of a mover standing on a boat) is 59 section 8.5 |
| `blocksBuilding` | true |
| Passenger limit | `getMaxPassengers`: 2 for boats and rafts, 1 for chest boats and chest rafts |
| `canAddPassenger(e)` | passengers < max passengers **and** the boat's own eye position is not inside water (`isEyeInFluid(water)` false, tested on the boat) |
| Time to eject | `TIME_TO_EJECT` = 60 (ticks under water, see 3.3) |
| Paddle step | `PADDLE_SPEED` = 0.3926991 rad per tick (pi / 8); paddle sound crossing at 0.7853982 rad |
| Bubble time | 60 |
| Default gravity | `getDefaultGravity` = 0.04. The effective gravity `Entity.getGravity()` is final: 0 when the entity is marked no-gravity, else `getDefaultGravity()` (read) |
| Status enum order | `IN_WATER` (0), `UNDER_WATER` (1), `UNDER_FLOWING_WATER` (2), `ON_LAND` (3), `IN_AIR` (4) |
| Metadata | 21 Appendix A (hurt, hurt direction, damage, paddle left, paddle right, bubble time) |
| Persistence | the boat saves its leash data; chest boats also save the 27 slots and the optional loot table key with its seed |

### 3.2 Per-tick order (`AbstractBoat.tick`)

1. `oldStatus = status`; `status = getStatus()` (3.3).
2. If `status` is `UNDER_WATER` or `UNDER_FLOWING_WATER`: `outOfControlTicks += 1`; otherwise `outOfControlTicks = 0`.
3. On the server, if `outOfControlTicks >= 60`: eject all passengers.
4. `hurtTime` decreases by 1 while > 0; `damage` decreases by 1 while > 0.
5. Base vehicle tick (entity tick, effects, lerp).
6. If the local instance is **authoritative** (`isLocalInstanceAuthoritative`: on the server, true unless the controlling passenger's client is authoritative, that is, a player is steering; on the client, true for the steering player's own client):
   a. If the first passenger is not a player: `setPaddleState(false, false)`.
   b. `floatBoat()` (3.4).
   c. On the client: `controlBoat()` (3.5), then send Paddle Boat (05c, `ServerboundPaddleBoat`) with the two paddle booleans.
   d. `move(SELF, velocity)`.
   Otherwise (not authoritative): velocity = 0 and `deltaRotation = 0`.
7. Block effects (`applyEffectsFromBlocks()`; the method is invoked twice in a row, which has no extra effect).
8. `tickBubbleColumn()` (3.7).
9. Paddle animation (cosmetic, no gameplay effect): per side, while that paddle state is true the phase `paddlePositions[i]` advances by 0.3926991 per tick (reset to 0 when the state is false); when the phase crosses 0.7853982 (mod 2 pi) a paddle sound plays (`boat paddle water` for status ordinals 0 to 2, `boat paddle land` for `ON_LAND`, none for `IN_AIR`) at the boat position offset 1 block sideways along the view vector (side 0 and side 1 opposite), volume 1.0, pitch `0.8 + 0.4 x nextFloat`.
10. **Pushing and loading**: entities in the box of the boat inflated by (0.2, -0.01, 0.2) that satisfy `EntitySelector.pushableBy(boat)` are processed in list order. `canLoad` = server side and the controlling passenger is not a player. For each entity that is not already a passenger of the boat: if `canLoad` and the boat has fewer passengers than its maximum and the entity is not a passenger of something, and its width is less than the boat's width (`hasEnoughSpaceFor`: entity width < 1.375) and it is a `LivingEntity` and not in tag `cannot_be_pushed_onto_boats`: it **starts riding** the boat; otherwise the boat is pushed (`push(entity)`, below).

**Boat push rule** (`AbstractBoat.push(other)`): if `other` is itself a boat, the base push (18 section 3, entity-versus-entity push) happens only when `other.minY < boat.maxY`; for any other entity only when `other.minY <= boat.minY`. So entities standing above the boat's bottom do not push a boat.

### 3.3 Status (`getStatus`, `isUnderwater`, `checkInWater`, `getGroundFriction`)

Evaluated in this order; the first rule that applies wins.

1. **Under water** (`isUnderwater`): let `top = box.maxY + 0.001`. For every block cell in x floor(minX)..ceil(maxX) - 1, y floor(maxY)..ceil(top) - 1, z floor(minZ)..ceil(maxZ) - 1 that holds water (fluid tag `water`) and for which `top < cellY + fluidHeight`: if the fluid is a **source**, remember "under water"; if it is **flowing**, return `UNDER_FLOWING_WATER` immediately. After the scan, "under water" gives `UNDER_WATER`. If a status is returned here, `waterLevel = box.maxY`.
2. **In water** (`checkInWater`): scan the cells x floor(minX)..ceil(maxX) - 1, y floor(minY)..ceil(minY + 0.001) - 1, z likewise; for each water cell, `waterLevel = max(waterLevel, cellY + fluidHeight)` (starting from the negative largest double, -1.7976931348623157E308, read as the constant), and "in water" is set when `box.minY < cellY + fluidHeight`. If in water: `IN_WATER`.
3. **On land**: `friction = getGroundFriction()` (below). If `friction > 0`: `landFriction = friction`, status `ON_LAND`.
4. Otherwise `IN_AIR`.

**Ground friction** (average block friction under the boat): a thin slab `(minX, minY - 0.001, minZ) to (maxX, minY, maxZ)`. Iterate x from floor(minX) - 1 to ceil(maxX) (inclusive of the +1 margin: the loop bound is exclusive at `ceil(maxX) + 1`), z likewise, y from floor(minY) - 1 to ceil(maxY) (exclusive bound `ceil(maxY) + 1`). Let `edges` = (x is the first or last column ? 1 : 0) + (z is the first or last row ? 1 : 0). Skip the corner columns (`edges == 2`). When `edges > 0` also skip the lowest and highest y layers. For every remaining cell whose block is not a lily pad and whose collision shape, moved to the cell, intersects the slab: add the block's friction (`Block.getFriction`, block registry data) to a sum and count 1. The result is `sum / count` (an empty count gives NaN, which fails `> 0`, so the status is `IN_AIR`).

**`getWaterLevelAbove`** (used by 3.4): scan columns over x floor(minX)..ceil(maxX) - 1, z likewise, and y from floor(maxY) to ceil(maxY - lastYd) - 1; at each y take the largest water fluid height among the columns (`f`, starting from 0); the first y where `f < 1` returns `y + f`; if no y qualifies the result is `ceil(maxY - lastYd) + 1`, as a float. `lastYd` is the vertical velocity recorded in `checkFallDamage` (3.8).

### 3.4 Buoyancy and drag (`floatBoat`)

Local values at the start: `gravityTerm = -gravity` (that is -0.04), `buoyancy = 0`, `drag = 0.05`.

1. **Re-entry**: if `oldStatus == IN_AIR` and `status` is neither `IN_AIR` nor `ON_LAND` (the boat has just touched water from the air): `waterLevel = top y of the box (getY(1.0))`; compute `y' = getWaterLevelAbove() - height + 0.101`; if the boat's box moved to `y'` (x and z unchanged) has no collision, set the position to `y'`, multiply the velocity by (1, 0, 1) and set `lastYd = 0`. In both cases of the collision test the status is then set to `IN_WATER`. The re-entry branch ends `floatBoat`. On a re-entry tick therefore **no drag, no gravity term and no buoyancy are applied**: steps 2 to 4 do not run, the initial locals (including the 0.05 drag) are never used, and the only velocity change is the (1, 0, 1) multiply when the repositioned box is collision-free (the vertical velocity becomes 0 in that case; if the box collides, the velocity is untouched).
2. Otherwise (no re-entry) select by status:

| Status | `buoyancy` | `drag` | `gravityTerm` |
|---|---|---|---|
| `IN_WATER` | `(waterLevel - y) / height` | 0.9 | -0.04 |
| `UNDER_FLOWING_WATER` | 0 | 0.9 | -0.0007 |
| `UNDER_WATER` | 0.01 | 0.45 | -0.04 |
| `IN_AIR` | 0 | 0.9 | -0.04 |
| `ON_LAND` | 0 | `landFriction` | -0.04 |

   (For `ON_LAND` with a player steering, the field `landFriction` is halved **after** the drag was taken, so it does not change this tick's drag.)
3. Apply: `velocity = (vx x drag, vy + gravityTerm, vz x drag)`; `deltaRotation = deltaRotation x drag`.
4. If `buoyancy > 0`: `vy = (vy + buoyancy x (defaultGravity / 0.65)) x 0.75`, where `defaultGravity / 0.65 = 0.0615385`.

Consequences: in plain water the boat settles where `buoyancy = 0.65`, that is when the waterline is 0.65 x 0.5625 = 0.365625 above the boat's origin; fully submerged (`UNDER_WATER`) it rises by `0.01 x 0.0615385 = 0.000615` minus gravity 0.04, so it sinks slowly with drag 0.45 (and is ejected after 60 ticks); in air it falls with drag 0.9 on x and z.

### 3.5 Steering (`controlBoat`, runs on the steering player's client; the result reaches the server by Move Vehicle (05c))

Inputs `left`, `right`, `up`, `down` come from the steering player's input (`setInput`). If the boat has no passenger the method does nothing.

1. `f = 0`. If `left`: `deltaRotation -= 1`. If `right`: `deltaRotation += 1`.
2. If exactly one of `left`, `right` is held and neither `up` nor `down` is held: `f += 0.005` (turning on the spot nudges forward).
3. `yRot += deltaRotation`.
4. If `up`: `f += 0.04`. If `down`: `f -= 0.005`.
5. `velocity += (sin(-yRot x pi/180) x f, 0, cos(yRot x pi/180) x f)`.
6. Paddle state: left paddle = (`right` and not `left`) or `up`; right paddle = (`left` and not `right`) or `up` (read: `setPaddleState(left paddle, right paddle)` is called with exactly these two values; the animation is cosmetic).

The controlling passenger (`getControllingPassenger`) is the first passenger when it is a player; for any other first passenger the boat has no controller (the base rule).

### 3.6 Seats, rotation of passengers

**Attachment point** (`getPassengerAttachmentPoint`): the point is `Vec3(0, rideHeight, zOffset)` rotated about the vertical axis by `-yRot` (so a positive z offset is towards the bow). `zOffset` starts as `getSinglePassengerXOffset()`: 0.0 for boats and rafts, 0.15 for chest boats and chest rafts. If the boat has more than one passenger: the first passenger (index 0 in the passenger list) gets `+0.2`, the other gets `-0.6`; a passenger that is an `Animal` adds a further `+0.2`, but **only when there is more than one passenger**. With a single passenger there is no Animal bonus: a lone Animal sits at z = 0.0 on a boat or raft (0.15 on a chest boat or chest raft).

`rideHeight` (`rideHeight(dimensions)`): wooden boats and chest boats `height / 3` = 0.1875; rafts and chest rafts `height x 0.8888889` = 0.5.

**Passenger rotation** (`positionRider`, `clampRotation`, `onPassengerTurned`): passengers of an entity type in tag `can_turn_in_boats` are left alone. For the others, each tick: when the passenger's instance is authoritative, passenger yaw and head yaw increase by the boat's `deltaRotation`; then, authoritative or not, `clampRotation(passenger)` (16.2 gives the order within the rider's tick):

1. `bodyYaw = boat.yRot`, except that an `Animal` passenger when the boat is full (passengers == max) gets `boat.yRot + 90` when its entity id is even and `+ 270` when odd (sitting sideways).
2. The passenger's body yaw is set to `bodyYaw`. A `Mob` passenger also gets its yaw set to `bodyYaw` and its head clamped to the body, and the method returns `wrapDegrees(bodyYaw - passenger.yRot)`.
3. Any other passenger (a player): `delta = wrapDegrees(passenger.yRot - bodyYaw)`, clamped to -105..105; the passenger's yaw becomes `passenger.yRot + clamped - delta`; the method returns `clamped - delta`.

`onPassengerTurned(e)` adds the returned value to `e.yRotO` (so the camera does not jump).

### 3.7 Bubble columns

`onAboveBubbleColumn(down, pos)` (called by the bubble column block, server only): sets `isAboveBubbleColumn = true`, remembers the direction (`down` true for a drag column), and if `bubbleTime` is 0 sets it to 60. If the boat is not under water, with probability 1/100 (`nextInt(100) == 0`) a swim splash sound (volume 1.0, pitch `0.8 + 0.4 x nextFloat`), a splash particle at `(x + nextFloat, y + 0.7, z + nextFloat)` and a `SPLASH` game event (source = the controlling passenger) are produced.

`tickBubbleColumn` each tick:
- **Client**: if `bubbleTime > 0`, `bubbleMultiplier += 0.05`, else `-= 0.1`; clamp to 0..1; `bubbleAngleO = bubbleAngle`; `bubbleAngle = 10 x sin(0.5 x tickCount) x bubbleMultiplier` (rendering only).
- **Server**: if not `isAboveBubbleColumn`: `bubbleTime = 0`. Else if `bubbleTime > 0`: decrement it; with `k = 60 - bubbleTime - 1` (computed after the decrement): when `k > 0` and `bubbleTime == 0` the column acts: `bubbleTime = 0`; if the column drags (down): eject all passengers and broadcast Entity Event 71; otherwise broadcast Entity Event 72; then `handleBubbleColumnEffect(down)`. Finally `isAboveBubbleColumn = false`.
- `handleBubbleColumnEffect(down)` (also run by clients on events 71 and 72 when the client simulates the boat): velocity `+= (0, -0.7, 0)` when down, else `vy = 0.6` (x and z kept).

So a boat above a bubble column waits 60 ticks (about 3 s) and is then launched upward (vy = 0.6) or pulled down with its passengers ejected.

### 3.8 Fall damage and fluids

`checkFallDamage(dy, onGround, state, pos)`: records `lastYd = velocity.y`; a boat that is a passenger does nothing else; on the ground the fall distance is reset; otherwise if the block below the boat's block position holds no water and `dy < 0`, the fall distance is reduced by `dy` (grows). (Boats take no fall damage by themselves in this class; the base class handles what a landing does, 18.)
`modifyPassengerFluidInteractionBox(box)` (passenger inside fluid test): when the boat is under water the passenger's box is unchanged; else if the boat's top is not below the passenger box's top the box is dropped (null); otherwise the box is clipped to start at `max(box.minY, boat.maxY)`.

### 3.9 Interaction, leash, chest boats

- **`interact(player, hand, hit)`**: first the base vehicle interaction (leash handling); if it returns anything but PASS that is the result. Otherwise: when the player is not using secondary use and `outOfControlTicks < 60`: on the server `player.startRiding(boat)` decides success (SUCCESS); on the client SUCCESS is returned optimistically. Else PASS.
- **Chest boats** (`AbstractChestBoat.interact`): base interaction first; then if the boat can take a passenger and the player is **not** using secondary use, the result is PASS and the base riding rule applies (the player boards); otherwise `interactWithContainerVehicle(player)` opens the 27-slot chest menu (3 rows of 9, menu type `generic_9x3`; menu layout is GAP-19, 13 and later documents) and, if it consumed the action on the server, the `CONTAINER_OPEN` game event is emitted and nearby piglins are angered (`PiglinAi.angerNearbyPiglins`, 21 Open question 4). Container size 27.
- **Destroy of a chest boat**: `destroy` drops the boat item then calls `chestVehicleDestroyed` (the contents scatter; with a loot table key set and not yet generated the loot is generated first, as for the player-opened chest). `remove(reason)`: on the server, when the removal reason destroys, the contents are dropped (`Containers.dropContents`). A leashed boat drops its leash on removal.
- **Leash geometry** (`AbstractBoat`, read): boats support the quad leash; `getLeashOffset` is `(0, 0.88 x height, 0.64 x width)`; `getQuadLeashOffsets` is built from the four numbers `(0, 0.64, 0.382, 0.88)` (the shared quad-leash helper's argument order; the helper itself was not read).
- **Dismount** (`getDismountLocationForPassenger(passenger)`): the full rule, its helpers and a worked example are in 16.10. In short: a point is taken beside the boat in the direction the passenger looks; when the cell under it holds water, or no pose fits there, the passenger is put on top of the boat. (An earlier wording of this bullet said the water test reads the cell at the top of the boat's box; it reads the cell **below** that one, 16.10.2 step 3.)

### 3.10 Items and spawning

**Boat item** (`BoatItem.use`): a fluid-including pick ray from the player's eye (`ClipContext.Fluid.ANY`); a miss gives PASS. Any pickable entity (selector `CAN_BE_PICKED`) in the player's box expanded 5 blocks along the view vector and inflated by 1 whose box (inflated by its pick radius) contains the eye position makes it PASS. On a block hit: create the boat of the item's type at the hit location (`SPAWN_ITEM_USE`, default stack configuration applied), set its yaw to the player's yaw; FAIL if the boat's box collides with anything; on the server add the entity, emit `ENTITY_PLACE` at the hit location, and consume 1 item (survival); award the item-used statistic; SUCCESS. Other hit types give PASS. Villager boat trades are in 19 section 24. 

**Boat dispenser** (`BoatDispenseItemBehavior.execute`, read): with `d = 0.5625 + typeWidth / 2` (type width 1.375, so `d` = 1.25), the spawn point is `(centre.x + stepX x d, centre.y + stepY x 1.125, centre.z + stepZ x d)` of the dispenser, `(stepX, stepY, stepZ)` being its facing. A vertical offset `o` is chosen from the cell in front: water in it gives `o = 1.0`; else if it is air and the cell below it holds water, `o = 0.0`; otherwise the default dispense behaviour runs (the item is thrown out as an item entity) and nothing else happens. A boat of the item's type is created (`DISPENSER` spawn reason), placed at `(x, y + o, z)`, default stack configuration applied, yaw = the facing's yaw, added to the level, and 1 item is consumed. The sound is level event 1000 with data 0.

**Minecart item** (`MinecartItem.useOn`): the clicked block must be in tag `rails` (else FAIL). The cart is created at `(x + 0.5, y + 0.0625 + 0.5 if the rail shape is a slope else 0, z + 0.5)` of the clicked block (for a `BaseRailBlock` its shape; other rail-tag blocks count as `north_south`). With the experimental minecart behaviour active the placement fails (FAIL) if any minecart already overlaps the new cart's box. On the server the cart is added, `ENTITY_PLACE` is emitted at the rail position (context: the player and the block below), and 1 item is consumed; SUCCESS.

### 3.11 Minecart dispenser (`MinecartDispenseItemBehavior.execute`)

Let `(stepX, stepY, stepZ)` be the dispenser's facing and `centre` the dispenser block centre.

1. Spawn point: `x = centre.x + stepX x 1.125`, `z = centre.z + stepZ x 1.125`, `y = floor(centre.y) + stepY` (the 1.125 factor applies to x and z only).
2. Rail shape of a cell: the `BaseRailBlock` shape property when the block is a `BaseRailBlock`, otherwise `north_south`.
3. Vertical offset `d`, chosen from the cell in front of the dispenser (the dispenser position moved one step along the facing):
   - the front cell is in tag `rails`: `d = 0.6` if its rail shape is a slope, else `d = 0.1`;
   - else, if the front cell is air and the cell below it is in tag `rails`: `d = -0.9` when the dispenser faces DOWN or the rail below is not a slope, and `d = -0.4` when the rail below is a slope;
   - every other case: the default dispense behaviour runs (the item is thrown out as an item entity) and nothing else happens.
4. The cart is created by `AbstractMinecart.createMinecart` at `(x, y + d, z)` for the behaviour's entity type, spawn reason `DISPENSER`, no stack and no player; when it exists it is added to the level and 1 item is shrunk.
5. The sound is level event 1000 with data 0 at the dispenser position.

## 4. Minecarts

### 4.1 Kinds and shared constants

| Kind (entity) | Class | Drop item | Default display block | Notes |
|---|---|---|---|---|
| `minecart` | `Minecart` | `minecart` | per item (none) | rideable |
| `chest_minecart` | `MinecartChest` | `chest_minecart` | chest | 27 slots |
| `hopper_minecart` | `MinecartHopper` | `hopper_minecart` | hopper, display offset 1 | 5 slots |
| `furnace_minecart` | `MinecartFurnace` | `furnace_minecart` | furnace facing north, `lit` = has fuel | pushes |
| `tnt_minecart` | `MinecartTNT` | `tnt_minecart` | `tnt` | explodes |
| `spawner_minecart` | `MinecartSpawner` | `minecart` | `spawner` | `BaseSpawner` |
| `command_block_minecart` | `MinecartCommandBlock` | `command_block_minecart` | command block | |

Shared (`AbstractMinecart`): size 0.98 x 0.7, tracking range 8, update interval 3, `blocksBuilding` true, `isPushable` true, `isPickable` while not removed;
`isRideable` is true only for the plain minecart. Metadata: 21 Appendix A (custom display block, display offset, plus kind fields). NBT: the custom display block state and display offset, and `flipped` (default false).
Water slowdown factor 0.95 (`WATER_SLOWDOWN_FACTOR`). Gravity `getDefaultGravity` = 0.005 when in water, else 0.04.
Block speed factor (`getBlockSpeedFactor`): 1.0 while the block at the cart is in tag `rails`, else the base entity value (soul sand and honey apply off the rails).
The cart's **air drag** when off the rails and not on the ground is 0.95 (`getAirDrag`).

### 4.2 Per-tick order (`AbstractMinecart.tick`)

1. `hurtTime` and `damage` decay by 1 per tick while > 0 (as boats).
2. `checkBelowWorld`, `computeSpeed` (the speed estimate used by `getKnownMovement`), `handlePortal`.
3. `behavior.tick()` (4.4 for the old behaviour, 4.5 for the new).
4. `updateFluidInteraction()` (the base fluid push).
5. If in lava: `lavaIgnite()`, `lavaHurt()` (18 section 2.5) and `fallDistance x= 0.5`.
6. `firstTick = false`.

### 4.3 Which behaviour runs: `MinecartBehavior` selection

`AbstractMinecart.useExperimentalMovement(level)` is true when the level's enabled feature flags contain `minecart_improvements`
(`FeatureFlags.MINECART_IMPROVEMENTS`). The constructor creates `NewMinecartBehavior` in that case and `OldMinecartBehavior` otherwise.

- The **default feature set** is the `vanilla` flag only (`FeatureFlags.DEFAULT_FLAGS`); `minecart_improvements` is a separate flag whose data pack is the built-in experimental pack `data/minecraft/datapacks/minecart_improvements` (the artifact ships only its `pack.mcmeta`; the flag, not data files, switches the code).
  **The standard world type therefore runs `OldMinecartBehavior`** unless a world enables that experimental pack.
- `NewMinecartBehavior` is gated by the same flag; the game rule `max_minecart_speed` (integer, default **8**, minimum 1, maximum 1000, category MISC) exists only when the flag is enabled.
- Interpolation: with the old behaviour the entity uses the linear interpolation handler (client lerp); with the new behaviour no entity-level interpolation is used (the new behaviour interpolates itself over 3 ticks, `POS_ROT_LERP_TICKS`).
- The two behaviours share `AbstractMinecart` (tick, kinds, push). They differ in how a cart is moved along a rail (4.4 and 4.5).

An implementation for the standard world type needs 4.4 only; 4.5 is specified for completeness of the experimental pack (and as the target if a later decision enables it).

### 4.4 `OldMinecartBehavior` (the default)

Constants: `MINECART_RIDABLE_THRESHOLD` 0.01; `MAX_SPEED_ON_LAND` 0.4; `MAX_SPEED_IN_WATER` 0.2; `ABSOLUTE_MAX_SPEED` 0.4; slope acceleration base 1/128 = 0.0078125; powered-rail boost 0.06; start-from-rest push 0.02; stationary nudge 0.001; brake 0.5 with stop below 0.03.

**Per server tick** (`OldMinecartBehavior.tick`; the client only advances rotations and interpolation):

1. `applyGravity()` (the entity gravity of 4.1, applied to vy).
2. `blockPos = getCurrentBlockPosOrRailBelow()`: the cart's block, or the block below it when the cart's block is not a rail and the one below is in tag `rails`; (the experimental variant of this function uses y - 0.1 - 1e-5, 4.5).
3. `onRails = BaseRailBlock.isRail(state at blockPos)`.
4. If `onRails`: `moveAlongTrack` (below); if the rail is an **activator rail**: `activateMinecart(level, x, y, z, powered)` (kind specific, 4.6).
   Else: `comeOffTrack` (below).
5. `applyEffectsFromBlocks()`; `xRot = 0`.
6. **Yaw**: `dx = xo - x`, `dz = zo - z` (previous position minus current). If `dx^2 + dz^2 > 0.001`: `yRot = atan2(dz, dx) x 180 / pi`, plus 180 when `flipped`. Then `d = wrapDegrees(yRot - yRotO)`: if `d < -170` or `d >= 170` (the cart reversed direction): `yRot += 180` and `flipped = not flipped`. `xRot` and `yRot` are reduced mod 360.
7. `pushAndPickupEntities()` (4.4.3).

**`comeOffTrack`** (not on a rail): `m = maxSpeed(level)` (0.4, or 0.2 in water); `vx` and `vz` are clamped to `[-m, m]`; if on the ground `velocity x= 0.5`; `move(SELF, velocity)`; if not on the ground `velocity x= airDrag` (0.95). So a derailed cart slides with friction 0.5 per tick on the ground.

#### 4.4.1 `moveAlongTrack` (on a rail)

Inputs: the rail block state at `blockPos`, the cart position `(px, py, pz)`.

1. `fallDistance = 0`. `oldRailPos = railPoint(px, py, pz)` (4.4.2, may be null). Set `y = blockPos.y`.
2. `powered` = the rail is a `powered_rail` with `powered = true`; `brake` = the rail is a `powered_rail` with `powered = false`. (Plain rails, detector rails, activator rails: neither.)
3. `slope = 0.0078125`, times 0.2 when the cart is in water.
4. **Slope pull**: for the four ascending shapes, the cart accelerates down the slope and `y` is raised by 1: `ascending_east`: `vx -= slope`; `ascending_west`: `vx += slope`; `ascending_north`: `vz += slope`; `ascending_south`: `vz -= slope`. Other shapes: no change, `y` unchanged.
5. **Align velocity with the rail**: the two exits of the shape (table 4.4.4) give `(dx, dz) = second - first` (horizontal parts), `len = sqrt(dx^2 + dz^2)`. If `vx x dx + vz x dz < 0` the pair is negated. `speed = min(2.0, horizontalSpeed)`. The velocity becomes `(speed x dx / len, vy, speed x dz / len)` (the cart keeps its speed but follows the rail direction; going into a bend it takes the rail's direction).
6. **Player input start**: if the first passenger is a player (a `ServerPlayer`) whose last client move intent vector (`getLastClientMoveIntent`, the movement input, not normalised; the first-passenger test is for a player and the intent is only available from a `ServerPlayer`) has non-zero length, and the cart's horizontal speed squared is below 0.01: `velocity += (intent.x x 0.001, 0, intent.z x 0.001)` and `brake = false` (the cart does not brake and can be nudged from rest by the rider pressing movement keys).
7. **Brake**: if `brake`: with `h` = horizontal speed: if `h < 0.03` the velocity becomes zero, else `velocity x= (0.5, 0, 0.5)`.
8. **Snap to the rail**: let `p1 = (blockX + 0.5 + first.x x 0.5, blockZ + 0.5 + first.z x 0.5)` and `p2` likewise with `second`; `(ex, ez) = p2 - p1`. The parameter `t`: if `ex == 0`: `t = pz - blockZ`; else if `ez == 0`: `t = px - blockX`; else `t = ((px - p1x) x ex + (pz - p1z) x ez) x 2`. New `px = p1x + ex x t`, `pz = p1z + ez x t` (the cart is projected onto the rail line). `setPos(px, y, pz)`.
9. **Move**: `f = 0.75` if the cart has a passenger else `1.0`; `m = maxSpeed`. `move(SELF, (clamp(f x vx, -m, m), 0, clamp(f x vz, -m, m)))` where `v` is the velocity read after step 7 (a loaded cart moves at 0.75 of its stored speed).
10. **Slope Y correction**: if `first.y != 0` and the cart's block offset from `blockPos` equals `(first.x, first.z)` (it is in the block just beyond the low end), `setPos(x, y + first.y, z)` (so y - 1 at the foot of the slope); else if `second.y != 0` and the offset equals `(second.x, second.z)`, `setPos(x, y + second.y, z)`.
11. **Natural slowdown**: `velocity = applyNaturalSlowdown(velocity)` (kind specific; base: `velocity x (factor, 0, factor)` with `factor` 0.997 when the cart carries a passenger, else 0.96, **so the vertical velocity is zeroed**, then the whole vector `x 0.95` more when in water (float 0.95, 0.949999988); 4.6 for the kinds).
12. **Height along the rail**: `newRailPos = railPoint(x, y, z)`. If both it and `oldRailPos` exist: `dy = (oldRailPos.y - newRailPos.y) x 0.05`; with `h` = horizontal speed > 0: `velocity x= ((h + dy) / h, 1, (h + dy) / h)` (going up a slope loses speed, down gains). Then `setPos(x, newRailPos.y, z)`.
13. **Next-block redirect**: if `floor(x) != blockX` or `floor(z) != blockZ` (the cart crossed into the next block): with `h` = horizontal speed, `velocity = (h x (floor(x) - blockX), vy, h x (floor(z) - blockZ))` (all horizontal speed is redirected along the axis of the step).
14. **Powered rail push**: if `powered`: `h` = horizontal speed; if `h > 0.01`: `velocity += (vx / h x 0.06, 0, vz / h x 0.06)`. Else (nearly stopped): take `(vx, vz)`; for an `east_west` rail: if the block to the west is a redstone conductor (`isRedstoneConductor`) `vx = 0.02`, else if the block to the east is `vx = -0.02`; for a `north_south` rail: north conductor `vz = 0.02`, else south conductor `vz = -0.02`; other shapes: stop the method here; finally `velocity = (vx, vy, vz)`. (So a stopped cart on a powered rail starts away from an adjacent solid block.)

The stored velocity is **not** clamped by the move limit of step 9; with a powered rail the stored speed can rise above the move limit (step 5 caps it at 2.0). Worked example 12.4.

#### 4.4.2 `railPoint(x, y, z)` (`getPos`)

Used for the height along a rail. `(bx, by, bz)` = floor of the arguments; if the block `(bx, by - 1, bz)` is in tag `rails`, `by -= 1`. If the block at `(bx, by, bz)` is a rail: with the shape's exits `first`, `second`: `p1 = (bx + 0.5 + first.x x 0.5, by + 0.0625 + first.y x 0.5, bz + 0.5 + first.z x 0.5)` and `p2` likewise; `(ex, ey, ez) = (p2.x - p1.x, (p2.y - p1.y) x 2, p2.z - p1.z)`; `t` as in step 8 of 4.4.1 (`ex == 0`: `z - bz`; `ez == 0`: `x - bx`; else the dot product form x 2). The result is `(p1.x + ex x t, p1.y + ey x t, p1.z + ez x t)`, then `+1` to y when `ey < 0` and `+0.5` when `ey > 0`. Rails sit 0.0625 above the block's floor. If the cell is not a rail the result is null.

#### 4.4.3 Pushing and picking up (`pushAndPickupEntities`)

Box = the cart's box inflated by (0.2, 0, 0.2).
- If the cart `isRideable` (plain minecart) and its horizontal speed squared >= 0.01: for every entity in the box accepted by `EntitySelector.pushableBy(cart)`: if the entity is **not** a player, **not** an iron golem, **not** a minecart, and the cart has no passenger and the entity is not riding: it **boards** the cart (`startRiding`). Otherwise the entity is pushed (`entity.push(cart)`).
- Otherwise (not rideable, or slow): every entity in the box (any entity) that is not already a passenger of the cart, is pushable and is a minecart is pushed by the cart.
- The function returns false (it is only used by the new behaviour's logic).

#### 4.4.4 Rail shapes: exits and slopes

Each shape has two **exits**, vectors from the block centre: `W (-1, 0, 0)`, `E (1, 0, 0)`, `N (0, 0, -1)`, `S (0, 0, 1)`, and `x-below` meaning the same vector with y = -1 (the low end of a slope).

| Shape | First exit | Second exit | Slope pull in 4.4.1 step 4 |
|---|---|---|---|
| `north_south` | N | S | none |
| `east_west` | W | E | none |
| `ascending_east` | W below | E | `vx -= 1/128` |
| `ascending_west` | W | E below | `vx += 1/128` |
| `ascending_north` | N | S below | `vz += 1/128` |
| `ascending_south` | N below | S | `vz -= 1/128` |
| `south_east` | S | E | none |
| `south_west` | S | W | none |
| `north_west` | N | W | none |
| `north_east` | N | E | none |

Because the lower end of an `ascending_*` shape is the one named by "below" (the high end is the direction in the name), the pull points away from the named direction (down the hill).

#### 4.4.5 Redstone helper

`getRedstoneDirection(pos)` (used by the new behaviour's boost, 4.5): zero vector unless the block is a powered `powered_rail`; for `east_west`: `(+1, 0, 0)` when the west neighbour is a redstone conductor, `(-1, 0, 0)` when the east one is; for `north_south`: `(0, 0, +1)` for north, `(0, 0, -1)` for south; otherwise zero.

### 4.5 `NewMinecartBehavior` (experimental pack only)

Constants: `POS_ROT_LERP_TICKS` 3; `ON_RAIL_Y_OFFSET` 0.1; `OPPOSING_SLOPES_REST_AT_SPEED_THRESHOLD` 0.005.

- **Max speed**: `max_minecart_speed` (default 8) x (0.5 in water, else 1) / 20, that is 0.4 per tick by default, 0.2 in water.
- **Slowdown factor** (`getSlowdownFactor`): 0.997 with a passenger, **0.975** without (old: 0.96).
- **Rail position**: the cart's `getCurrentBlockPosOrRailBelow` samples the block at `y - 0.1 - 1e-5`; if that block is in `rails`, the cart is on that rail.
- **`moveAlongTrack`** loops while the iteration says to continue and the cart is alive. Each iteration: take the block and rail shape at the cart; if the on-rail flag changed, set it and `adjustToRails`. If on a rail: reset the fall distance, record the old position and rotation; activator rail callbacks as in the old behaviour; compute the new velocity with `calculateTrackSpeed` (below); update `movementLeft` (in the first iteration `movementLeft` = horizontal speed of the new velocity; later it adds `new horizontal speed - old horizontal speed`); then `movementLeft = stepAlongTrack(blockPos, shape, movementLeft)`. If not on a rail: `comeOffTrack` and `movementLeft = 0`. After the loop the position delta sets the rotation (yaw from the horizontal movement `180 - atan2(dz, dx)` in degrees, plus 180 when flipped; pitch `90 - atan2(horizontalDistance, dy)` degrees, times -1 when flipped; 0 while on the ground and off rails; when the horizontal movement is below 1e-5 and not on rails the pitch relaxes towards 0 by factor 0.2) and a movement step (position, velocity, rotations, `min(length, maxSpeed)`) is recorded for interpolation.
- **`calculateTrackSpeed`** (applied in order, each at most once per `moveAlongTrack` call except the slowdown which is first iteration only):
  1. **Slope** (once): acceleration `a = max(0.0078125, horizontalSpeed x 0.02)`, x 0.2 in water; for `ascending_east`: `vx -= a`; `ascending_west`: `vx += a`; `ascending_north`: `vz += a`; `ascending_south`: `vz -= a`.
  2. **Player input** (first iteration): as step 6 of 4.4.1 but the intent is normalised and the nudge is `normalize((ix, 0, iz)) x 0.001`, added when the cart's horizontal speed squared is below 0.01.
  3. **Halt**: on a `powered_rail` that is **not** powered: speed below 0.03 gives zero, else `velocity x 0.5`. (Any other block returns the velocity unchanged.)
  4. **Slowdown** (first iteration): `velocity = applyNaturalSlowdown(velocity)`; if its length is above zero it is rescaled to `min(length, maxSpeed)`.
  5. **Boost** (once): only on a **powered** `powered_rail`: if the speed is above 0.01 the speed is increased by 0.06 (same direction); else, from rest, `redstoneDirection x (speed + 0.2)` (zero direction: unchanged).
- **`stepAlongTrack(pos, shape, movementLeft)`**: returns 0 when `movementLeft < 1e-5` (the unused distance otherwise). It chooses the exit that the horizontal velocity points towards (the exit whose half-vector has the larger dot product with the velocity), makes the target point `blockBottomCentre + exit x 0.5 (horizontal) + (0, 0.1, 0) + normalise(exit) x 1e-5`, adds `+1` in y for a slope exit when the cart is not descending, rescales the velocity so that its horizontal part matches the direction to the target, advances up to `movementLeft` (the step length is multiplied by sqrt(2) when the rail's two exits differ in height (`first.y != second.y`, a slope; the factor is `Mth.SQRT_OF_TWO`), see Open question 1) and moves the cart with `move(SELF, delta)`. After the move it checks the block entered: on a slope, if the cart came to rest at a V shape (`restAtVShape`: speed squared below 0.005, the new rail is a slope the cart is not descending while the old one descended) the velocity is zeroed and 0 is returned; the cart is lifted to the slope surface when it sank below it; and if the cart barely moved (distance below 1e-5 while the intended distance was larger) the velocity becomes zero and 0 is returned.
- **Pushing** (`pushAndPickupEntities`): `pickupEntities(box inflated (0.2, 0, 0.2))` (boarding rule of 4.4.3 for a rideable cart without a passenger; returns true when an entity boarded); if the cart had a horizontal or vertical collision this tick, `pushEntities(box inflated by 1e-7)` (pushes players, golems, passengers and non-rider entities; for non-rideable carts pushes other minecarts). The result is `pickedUp and not pushed`.
- **Cart-versus-cart push** (`pushOtherMinecart`) uses the cart's own velocity instead of the position difference: see 4.6.

### 4.6 Entity collisions, kinds and activator rails

**Entity versus cart push** (`AbstractMinecart.push(entity)`, server only; returns at once on the client, when either entity has `noPhysics`, or when the cart is a vehicle of that entity):

1. `(dx, dz)` = entity position minus cart position (horizontal). `d2 = dx^2 + dz^2`. If `d2 < 0.0001` nothing happens.
2. `d = sqrt(d2)`; `dx /= d`; `dz /= d`; `s = min(1 / d, 1)`; `dx x= s`, `dz x= s`; then `dx x= 0.1`, `dz x= 0.1` and `dx x= 0.5`, `dz x= 0.5` (total factor 0.05 x s).
3. If the entity is a minecart: `pushOtherMinecart(other, dx, dz)` (below). Otherwise: the cart gets `push(-dx, 0, -dz)` and the entity gets `push(dx / 4, 0, dz / 4)`.

**`pushOtherMinecart(other, dx, dz)`** (called on the cart that is being pushed): `a = (old behaviour) (other.x - x, other.z - z)` or `(new behaviour) this cart's own horizontal velocity`; `n = normalize((a.x, 0, a.z))`; `r = normalize((cos(yRot), 0, sin(yRot)))`; `align = |n . r|`. If `align < 0.8` and the old behaviour is active: return (carts at an angle do not interact). Let `mine` = this cart's velocity and `theirs` = the other cart's velocity:
- other is a furnace cart and this is not: `mine x= (0.2, 1, 0.2)`; `this.push(theirs.x - dx, 0, theirs.z - dz)`; `theirs x= (0.95, 1, 0.95)`.
- this is a furnace cart and the other is not: `theirs x= (0.2, 1, 0.2)`; `other.push(mine.x + dx, 0, mine.z + dz)`; `mine x= (0.95, 1, 0.95)`.
- otherwise: `avg = ((theirs.x + mine.x) / 2, (theirs.z + mine.z) / 2)`; `mine x= (0.2, 1, 0.2)`; `this.push(avg.x - dx, 0, avg.z - dz)`; `theirs x= (0.2, 1, 0.2)`; `other.push(avg.x + dx, 0, avg.z + dz)`.

**Activator rail**: `activateMinecart(level, x, y, z, powered)`: base does nothing. Per kind:
- `minecart` (plain): when powered: eject passengers if any; if `hurtTime == 0`: `hurtDir = -hurtDir`, `hurtTime = 10`, `damage = 50`, mark hurt (this shakes a cart without damaging it; damage 50 will exceed 40 on the next hit and break it).
- `hopper_minecart`: `enabled = not powered` (an activator rail that is **powered** disables the hopper).
- `tnt_minecart`: when powered and `fuse < 0`: `primeFuse(null)`.
- `command_block_minecart`: when powered and `tickCount - lastActivated >= 4`: run the command block (`performCommand`), then `lastActivated = tickCount`.
- others: nothing.

**Plain minecart** (`Minecart.interact(player)`): if the player is not using secondary use and the cart has no passenger: `playerRotationOffset = rotationOffset`; on the server `player.startRiding(cart)` gives SUCCESS_SERVER, otherwise CONSUME (client prediction); else PASS. `Minecart.tick` (client only) accumulates `rotationOffset` for the rider's camera when the cart moved more than 0.01 (`rotationOffset += (yaw change mod 360)`, kept below 360); with the new behaviour a rider that rotates with minecarts (client option) has its yaw adjusted by the lerped offset difference.

**Chest minecart and hopper minecart** (`AbstractMinecartContainer`): container with item list; the constructor allocates 36 entries, the sizes are **27 (chest)** and **5 (hopper)** (`getContainerSize` in the subclasses; the list length 36 of the abstract base is larger than any use, (inferred) it only matters for save format: save/read use the container size). `interact` = `interactWithContainerVehicle` (opens the menu: `generic_9x3` for the chest, the hopper menu (5 slots) for the hopper; the hopper menu is `HopperMenu`); destroy scatters the contents (and a loot table key, when set and ungenerated, is rolled as for chests); `remove` with a destroying reason drops the contents.
- **Slowdown of container carts**: `f = 0.98`; when no loot table is set (the cart is not an unopened loot cart), `f += (15 - redstoneSignal) x 0.001` where `redstoneSignal` is the comparator output of the container (`AbstractContainerMenu.getRedstoneSignalFromContainer`, below); when in water `f x= 0.95`; the velocity is multiplied by `(f, 0, f)` (this replaces the base factors 0.96 and 0.997). `getRedstoneSignalFromContainer(container)` (read): 0 for a null container; otherwise the sum over non-empty slots of `count / container max stack size for that stack`, divided by the container size, mapped to 0..15 with `Mth.lerpDiscrete(f, 0, 15)`, read: `lerpDiscrete(f, a, b) = a + floor(f x (b - a - 1)) + (1 if f > 0 else 0)`, so for (0, 15) the signal is `floor(14 f) + 1` for any container holding at least one item and 0 for an empty one (one item in a 27-slot chest gives signal 1; a full container gives 15). The slowdown factor is `f = 0.98 + (15 - signal) x 0.001` (on the float 0.98 and 0.001): a full cart (signal 15) slows at 0.98 per tick, an empty one at 0.995, and the values between are `0.98 + (15 - (floor(14 x fill) + 1)) x 0.001`.
- **Hopper minecart** `tick`: `consumedItemThisFrame = false`; base tick; `tryConsumeItems`. `makeStepAlongTrack` also calls `tryConsumeItems` after each step. `tryConsumeItems` (server, alive, enabled, not yet consumed this frame): `suckInItems()`: first `HopperBlockEntity.suckInItems(level, cart)` (rules below; the cart is not grid aligned and its hopper position is `(x, y + 0.5, z)`), and if that did nothing, the first `ItemEntity` that is alive in the cart's box inflated by (0.25, 0, 0.25) and accepted by `HopperBlockEntity.addItem(container, item)`. On success `consumedItemThisFrame = true` and `setChanged()`. Saved field `Enabled` (default true). 
**Hopper pull rules** (`HopperBlockEntity.suckInItems`, `addItem`, read; the block entity's own tick, cooldown 8 and pushing are not part of this document):

1. Source cell = the block containing `(levelX, levelY + 1, levelZ)`. A container is the block's `WorldlyContainerHolder` container, else its block entity when that is a container (a chest block joins double chests), else, when the block gives none, a random one of the container entities (selector `CONTAINER_ENTITY_SELECTOR`) in the 1 x 1 x 1 box centred on that point.
2. If a container exists: for each slot of the source (the face `DOWN` slot list for a sided container, else all slots in order), `tryTakeInItemFromSlot`: skip empty slots and slots the source refuses (`canTakeItem` and, for sided containers, `canTakeItemThroughFace`); remove **one** item and try to insert it into the hopper; on full success the source is marked changed and the pull succeeds (stop); otherwise the item is put back (when the slot had exactly 1 item the original stack is set back). One item moves per call.
3. If no container exists: when the hopper is grid aligned and the source cell has a full-block collision shape and is not in tag `does_not_block_hoppers`, nothing is taken (not the case for the cart); otherwise every living `ItemEntity` in the pickup box is tried in list order with `addItem(container, entity)`. The pickup box is `SUCK_AABB` (a column of width 1 spanning heights 11/16 to 2 above its base, i.e. x and z 1 wide, y from 0.6875 to 2.0) moved so its base corner is at `(levelX - 0.5, levelY - 0.5, levelZ - 0.5)`.
4. `addItem(container, entity)`: copy the entity stack, insert it with no source and no face; if nothing is left the entity's stack is emptied and it is discarded (return true), else the entity keeps the remainder (return false).
5. Insertion (`addItem(source, dest, stack, face)`): iterate the destination slots (the face's slot list for a sided container, else 0 to size - 1) while the stack is non-empty, calling `tryMoveInItem`: the slot must accept the item (`canPlaceItem` and, for sided containers, `canPlaceItemThroughFace`); an empty slot takes the whole stack; a non-empty slot merges when its count is <= its max stack size and the two stacks have the same item and components, moving `min(max - count, stack count)`.

**Furnace minecart**: fuel ticks `fuel` (int, saved as short `Fuel`), vector `push` (saved as `PushX`, `PushZ`, default zero); constants `FUEL_TICKS_PER_ITEM` 3600, `MAX_FUEL_TICKS` 32000.
- `interact(player, hand)`: `addFuel(player.position, held stack)`; if it returned true the stack shrinks by 1 (survival); the result is always SUCCESS.
- `addFuel(playerPos, stack)`: the stack must be in the item tag `furnace_minecart_fuel` (data) and `fuel + 3600 <= 32000`; then `fuel += 3600`. If `fuel > 0` afterwards, `push = horizontal(cart position - playerPos)` (the cart is pushed away from the player). Returns true when fuel was added (false leaves everything unchanged and the stack is kept).
- `tick` (server): if `fuel > 0`: `fuel -= 1`; if `fuel <= 0`: `push = 0`; the synced flag `hasFuel` (metadata 13) is `fuel > 0`; a client smoke particle with probability 1/4 per tick while it has fuel.
- `getMaxSpeed`: `base x 0.5` on land, `base x 0.75` in water, where `base` is the behaviour's max speed (0.4 / 0.2 for the old behaviour: 0.2 on land, 0.15 in water).
- `applyNaturalSlowdown(v)`: if `push.lengthSqr > 1e-7`: `push = newPushAlong(v)` and `w = v x (0.8, 0, 0.8) + push`, then `w x= 0.1` when in water; else (no push) `w = v x (0.98, 0, 0.98)`; the result then goes through the base slowdown. `newPushAlong(v)`: if `push.horizontalSqr > 1e-4` and `v.horizontalSqr > 1e-3`: `normalize(projectionOf push onto v) x |push|`; else `push` unchanged. The cart therefore pulls itself along the rail in the direction it was pushed, losing nothing to friction while fuelled.

**TNT minecart**: fields `fuse` (-1 = not primed), `explosionPowerBase` (4.0, NBT `explosion_power`), `explosionSpeedFactor` (1.0, NBT `explosion_speed_factor`), `ignitionSource`. NBT: both floats are clamped to 0..128 when loaded and are saved only when they differ from the defaults 4.0 and 1.0; `fuse` is always saved (default -1).
- `tick`: if `fuse > 0`: `fuse -= 1` and a smoke particle at `(x, y + 0.5, z)`; else if `fuse == 0`: `explode(ignitionSource, horizontalSpeedSqr)`. Independently: with a horizontal collision and horizontal speed squared `>= 0.01`: `explode(ignitionSource, horizontalSpeedSqr)`.
- `primeFuse(source)`: if the `tnt_explodes` rule is false, nothing. Else, in order: `fuse = 80`; on the server, when a source is given and `ignitionSource` is still null, `ignitionSource` becomes an explosion damage source built from the cart and the source's entity; Entity Event 70 is broadcast (clients prime their copy on it); then, if the cart is not silent, the `tnt_primed` sound plays with the blocks sound source, volume 1.0, pitch 1.0 at the cart position.
- `hurtServer`: if the direct entity of the damage is an `AbstractArrow` that is on fire: `explode(explosion source (the attacker), arrowVelocity.lengthSqr)`; then the base hurt.
- `shouldSourceDestroy(source)` is overridden to return `damageSourceIgnitesTnt(source)`, so an igniting source reaches `destroy` even when the accumulated damage is 40 or less (section 2 step 6). `damageSourceIgnitesTnt`: if the direct entity of the source is a `Projectile`, the result is exactly that projectile's `isOnFire` (the fire and explosion damage-type tags are **not** consulted); otherwise the result is true when the damage type is in the tag `is_fire` or the tag `is_explosion`.
- `destroy(level, source)` (breaking by damage): if the source ignites TNT (`damageSourceIgnitesTnt`, above) **or** the cart's horizontal speed squared is `>= 0.01`: when `fuse < 0` prime it and set `fuse = nextInt(20) + nextInt(20)` (a short random fuse, 0 to 38); the cart is not destroyed. Otherwise the cart is destroyed and drops `tnt_minecart` normally.
- `causeFallDamage(distance, ...)`: if `distance >= 3.0`: `v = distance / 10`; `explode(ignitionSource, v x v)`; then the base fall damage.
- `explode(source, speedSqr)` (server, only when `tnt_explodes` is true): `s = min(sqrt(speedSqr), 5.0)`; radius `= explosionPowerBase + explosionSpeedFactor x nextDouble() x 1.5 x s`; explosion at the cart's position, no fire, interaction `TNT`, damage source `source`; then the cart is discarded. When `tnt_explodes` is false the cart is only discarded if it is primed.

**Spawner minecart**: owns a `BaseSpawner` (the block spawner's logic); the server ticks it each tick (`serverTick`), clients tick the particles (`clientTick`); Entity Events are forwarded to the spawner (`onEventTriggered`); NBT is the spawner's. Display block `spawner`. Its spawn logic is the spawner block's (Open question 12).

**Command block minecart**: its command block data (`Command`, `LastOutput`, `TrackOutput`, `SuccessCount` in the command block base) is stored in metadata 13 and 14 (21 Appendix A). Interaction: a player that cannot use game master blocks gets PASS; otherwise on the client the command block screen opens (`openMinecartCommandBlock`) and SUCCESS is returned. Execution: only by an activator rail (above).

**Dismount** (`AbstractMinecart.getDismountLocationForPassenger`, read):

1. `direction` = the cart's motion direction. If its axis is vertical, use the base vehicle dismount location and stop.
2. Otherwise take the side offsets `DismountHelper.offsetsForDirection(direction)` (the table is in **DismountHelper** below) around the cart's block position.
3. For each dismount pose of the passenger in order (`getDismountPoses`): `halfWidth = min(pose width, 1) / 2`. For each pose height in order (`POSE_DISMOUNT_HEIGHTS`: standing and crouching 0, 1, -1; swimming 0, 1) and for each offset: the cell is the cart's block plus (dx, height, dz); `floor` = the block floor height of that cell (`getBlockFloorHeight` over `nonClimbableShape`); skip when `isBlockFloorValid(floor)` is false. Otherwise the passenger box (x and z from -halfWidth to +halfWidth, y from 0 to the pose height) is moved to `upFromBottomCenterOf(cell, floor)`; if `canDismountTo` accepts it, the passenger takes that pose and the point is returned.
4. If nothing fits: the point (block x, cart box maxY, block z) is used to choose a pose only: for each pose in order, `ceiling = findCeilingFrom(pos, ceil(maxY - posY + pose height))`; the first pose with `maxY + pose height <= ceiling` is set. The returned location is then the base vehicle dismount location.

**DismountHelper** (read, `DismountHelper`):

- `offsetsForDirection(d)`: let `a` = `d` turned clockwise, `b` = the opposite of `a`, `c` = the opposite of `d`; the eight (dx, dz) offsets, in this order, are `a`, `b`, `c + a`, `c + b`, `d + a`, `d + b`, `c`, `d` (each term is the horizontal unit step of that direction; sums add components).
- `isBlockFloorValid(h)`: true when `h` is finite and `h < 1`.
- `canDismountTo(world, entity, box)`: true when every block collision shape intersecting the box is empty and the box is inside the world border. The overload taking a point and a pose moves the entity's local box for that pose to the point first.
- `nonClimbableShape(pos)`: an empty shape when the block is in tag `climbable` or is an open trapdoor, else the block's collision shape.
- `findCeilingFrom(pos, n, shapeAt)`: for k = 0 to n - 1 going up from `pos`, the first cell whose shape is non-empty returns `pos.y + k + shape minimum y`; if none, positive infinity.
- `findSafeDismountLocation(type, world, pos, checkDangerous)` (used by other vehicles): null if `checkDangerous` and the block is dangerous for the type; the floor height is read over the shape of the block below (`nonClimbableShape`); null when `isBlockFloorValid` fails, or when `checkDangerous` and the floor height is <= 0 and the block below is dangerous; the point is `upFromBottomCenterOf(pos, floor)`; null if the type's box there collides; for the `player` type null when the block or the block above is in tag `invalid_spawn_inside`; null outside the world border; else the point.
- The helpers named above and not defined here are defined in 16.10: the block floor height (`getBlockFloorHeight`, both forms) in 16.10.3, `upFromBottomCenterOf` in 16.10.4, the dismount poses and their boxes in 16.10.5.

**Hurt and drops**: section 2. A minecart with a passenger being hurt behaves the same.

## 5. Passenger seats and attachment points

An entity's seat on a vehicle is the vehicle's **passenger attachment point** for it (`getPassengerAttachmentPoint(passenger, dimensions, ageScale)`) combined with the passenger's **vehicle attachment** (`vehicleAttachment` of the passenger's entity type, a point relative to the passenger's feet that is put on the seat). The passenger's feet therefore sit at `vehiclePosition + seat - passengerVehicleAttachment` (18 section 1.1.1 gives the formula and the table for types that declare attachments).

| Entity | Read value |
|---|---|
| Player (`player` type) | `vehicleAttachment` = `Avatar.DEFAULT_VEHICLE_ATTACHMENT` = `(0, 0.6, 0)`. Standing dimensions 0.6 x 1.8, eye height 1.62 |
| Mannequin | the same `Avatar.DEFAULT_VEHICLE_ATTACHMENT` = `(0, 0.6, 0)`, dimensions 0.6 x 1.8, eye 1.62 |
| Boat, raft (2 seats) | section 3.6: `(0, 0.1875 or 0.5, +0.2 first / -0.6 second; with two passengers an Animal gets +0.2 more; a lone passenger sits at 0.0, no Animal bonus)` rotated by -yRot |
| Chest boat, chest raft (1 seat) | `(0, 0.1875 or 0.5, 0.15)` rotated by -yRot (never an Animal bonus: at most one passenger) |
| Minecart (all kinds) | the builder's passenger attachment (18 section 1.1.1: y 0.1875 for the minecart kinds), except that a `Villager` or `WanderingTrader` passenger uses the **lowered** attachment `(0, 0, 0)` (`LOWERED_PASSENGER_ATTACHMENT`) |
| Camel and camel husk | computed per seat, below (Animal +0.2 applies to both seats when there are two or more passengers). The entity type declares no passenger attachments; maximum passengers: `canAddPassenger` allows a passenger while `passengers.size() <= 2` (read), that is up to **3** passengers (the seat code gives index 0 the front seat and every index above 0 the rear seat; no separate max-passenger override exists in `Camel`, and `CamelHusk` overrides none of these, read) |

**Camel seat** (`Camel.getPassengerAttachmentPoint`): `index = max(0, passengers.indexOf(passenger))`; `first = (index == 0)`; `z = 0.5`; when there is more than one passenger: if not `first`, `z = -0.7`; then, for **either** seat, if the passenger is an `Animal`, `z += 0.2` (the Animal test follows the first/non-first choice inside the same more-than-one-passenger branch; read in bytecode). So with two or more passengers an Animal in the front seat sits at 0.7 and an Animal in a rear seat at -0.5; a non-Animal sits at 0.5 or -0.7; a single passenger (Animal or not) sits at 0.5 with no bonus. The point is `(0, y, z x ageScale)` rotated by `-yRot`. `y` = 0.01 when the camel is removed, else `bodyAnchorY(first, 0.0, dimensions, ageScale)` (read in `getBodyAnchorAnimationYOffset`), defined with `scale = ageScale` (baby 0.6, adult 1.0) by:

- `h = dimensions.height - (baby ? 0.09375 : 0.375)` (the dimensions are those of the current pose, so they are lower while sitting); `s = 1.43 x scale`; `d1 = s - 0.2 x scale`; `d2 = s - d1 = 0.2 x scale`.
- Not in a pose transition: `y = h`, plus `d2` when the camel is sitting.
- In a pose transition (`LAST_POSE_CHANGE_TICK` within 40 ticks of sitting down or 52 ticks of standing up): total `T = 40` (sitting down) or `52` (standing up); split point `P` and fraction `k` depend on the seat: sitting down: `P = 28`, `k = 0.5` (front seat) or `0.1` (rear seat); standing up: `P = 24` (front) or `32` (rear), `k = 0.6` (front) or `0.35` (rear). Let `t = clamp(poseTime + partialTick, 0, T)`, `firstPhase = t < P`, `u = firstPhase ? t / P : (t - P) / (T - P)`, `mid = s - k x d1`. Sitting down: `y = h + lerp(u, firstPhase ? s : mid, firstPhase ? mid : d2)`. Standing up: `y = h + lerp(u, firstPhase ? (d2 - s) : (d2 - mid), firstPhase ? (d2 - mid) : 0)`.

The seat height thus animates by up to 1.43 blocks during sitting and standing (`SITTING_HEIGHT_DIFFERENCE` 1.43; `SITDOWN_DURATION_TICKS` 40, `STANDUP_DURATION_TICKS` 52). The server uses partialTick 0.

**Camel leash offset** (`Camel.getLeashOffset(partialTick)`): the point `(0, bodyAnchorY(first = true, partialTick, current-pose dimensions, ageScale) - 0.2 x ageScale, width x 0.56)` with the current-pose width; it is not rotated here.

**Camel pose clock** (`Camel`, read): metadata `LAST_POSE_CHANGE_TICK` (long, saved `LastPoseTick`, default 0). Sitting is the sign: the camel `isCamelSitting` when the value is negative. `poseTime = gameTime - |value|`. `isInPoseTransition` = `poseTime < 40` while sitting, `< 52` while standing. `sitDown()` (no-op if already sitting): sit sound, pose SITTING, `ENTITY_ACTION` game event, value = `-gameTime`. `standUp()` (no-op if standing): stand sound, pose STANDING, game event, value = `+gameTime`. `standUpInstantly()` and finalizeSpawn set STANDING and the value `max(0, gameTime - 52 - 1)` (a finished stand). Reading a saved negative value also sets the SITTING pose. `tick`: dashing ends when `dashCooldown < 50` and the camel is on the ground, in liquid or a passenger; `dashCooldown` counts down by 1 and plays the dash-ready sound at 0; while refusing to move the head is clamped to the body; a sitting camel in water stands up instantly.

**Camel travel** (`Camel.travel`, `tickRidden`, read; the base horse travel is not repeated): `refuseToMove` = sitting or in a pose transition. `travel`: if `refuseToMove` and on the ground, the velocity x and z are zeroed (y kept) and the input x and z are zeroed, then the horse travel runs. While refusing to move the ridden input is zero and the ridden rotation is the camel's own. After the base ridden tick, a rider whose forward input is positive makes a sitting camel not in transition stand up. Ridden speed = movement speed attribute (0.09 base for the camel) + 0.1 while the rider sprints and the jump cooldown is 0. `canSprint` true; `canJump` false while refusing to move; `onPlayerJump` is ignored unless saddled, `dashCooldown <= 0` and on the ground. Attributes read: max health 32, movement speed 0.09, jump strength 0.42, step height 1.5.

**Camel dash** (`executeRidersJump(power, input)`, `Camel`): `horizontal = normalize(look x (1, 0, 1)) x 22.2222 x power x movementSpeed x blockSpeedFactor`; `vertical = 1.4285 x power x jumpPower` where `jumpPower` is the camel's jump strength; `velocity += (horizontal.x, vertical, horizontal.z)`; `dashCooldown = 55`; `dashing = true`; sync. Other constants: `RUNNING_SPEED_BONUS` 0.1, `DASH_MINIMUM_DURATION_TICKS` 5, `IDLE_MINIMAL_DURATION_TICKS` 80, `MAX_HEAD_Y_ROT` 30, baby scale 0.6. The camel's brain is in 19; the entity travel framework is 18 section 3.2 (camel travel: above).

## 6. The projectile framework

### 6.1 `Projectile` base

Fields: `owner` (an entity reference stored by UUID, saved as `Owner`), `leftOwner` (saved `LeftOwner`), `hasBeenShot` (saved `HasBeenShot`), `leftOwnerChecked`, `lastDeflectedBy`. `isPickable` is true only for entity types in tag `redirectable_projectile`; `getPickRadius` = 1.0 when pickable else 0. `getDimensionChangingDelay` = 2. `getMoveSimulationType` = server and client both simulate. `hurtServer` of a plain projectile marks it hurt (unless invulnerable) and returns false.

**Tick** (`Projectile.tick`, called at the end of each subclass tick): if `hasBeenShot` is false: game event `PROJECTILE_SHOOT` (source = owner) and `hasBeenShot = true`. Then `checkLeftOwner`, then the base entity tick, then `leftOwnerChecked = false`.
**`checkLeftOwner`**: while `leftOwner` is false and not yet checked this tick: `leftOwner = isOutsideOwnerCollisionRange()`; mark checked. `isOutsideOwnerCollisionRange`: true when there is no owner; else build the box `projectile.box expandTowards velocity, inflated by 1`; the owner's whole vehicle tree (root vehicle and all its passengers) is tested: the projectile has left the owner's range when **none** of those entities that can be picked (`EntitySelector.CAN_BE_PICKED`) has a box intersecting it. This is what lets a projectile spawn inside its shooter without hitting it.
**`canHitEntity(e)`**: false unless `e.canBeHitByProjectile()` (the entity is alive and pickable); when the projectile still has an owner that has **not** left (`!leftOwner`) the owner's vehicle companions are excluded: `e` is hit-able only if it is not a passenger of the same vehicle as the owner (`isPassengerOfSameVehicle`); true otherwise.
**`mayInteract` / `mayBreak(level, pos)`**: server checks used by blocks hit by projectiles (the owner's permission test); `canBreakBlockInAdventureMode` per the owner.

**Shooting** (`getMovementToShoot(dx, dy, dz, power, uncertainty)`): `v = normalize((dx, dy, dz)) + (triangle(0, 0.0172275 x uncertainty), triangle(0, ...), triangle(0, ...))` (three independent draws, in x, y, z order, `RandomSource.triangle(centre 0, spread)`), then `x power`. `shoot(...)`: velocity = that vector; `needsSync = true`; `yRot = atan2(vx, vz) x 57.2957763671875`, `xRot = atan2(vy, horizontalLength) x 57.2957763671875`; `yRotO = yRot`, `xRotO = xRot`. (The arrow's `shoot` additionally resets `life = 0`.)
**`shootFromRotation(shooter, xRot, yRot, zRot, power, uncertainty)`**: direction `(-sin(yRot) x cos(xRot), -sin(xRot + zRot), cos(yRot) x cos(xRot))` (angles in radians; `zRot` is the extra pitch offset), `shoot` with it, then the shooter's known movement `(mx, my, mz)` is added to the velocity with `my` replaced by 0 when the shooter is on the ground (17 section 3.9 states the same rule).

**Spawn helpers** (`spawnProjectileFromRotation`, `spawnProjectileUsingShoot`, `spawnProjectile`): create the entity at the shooter (the owner, with the owner set and `applyOnProjectileSpawned` for weapon enchantment effects such as Flame), add it to the level.

### 6.2 Hit detection (`ProjectileUtil.getHitResultOnMoveVector`)

Used by every projectile except the arrow (the arrow's own steps are in 7.2). Inputs: the entity's position `P`, velocity `V`, a predicate (`canHitEntity`), clip type (default `COLLIDER`), and `margin = computeMargin(entity) = max(0, min(0.3, (tickCount - 2) / 20))` (it grows from 0 at tick 2 to 0.3 at tick 8, so a freshly shot projectile does not hit things that are barely touching it).

1. `end = P + V`. Block clip: `clipIncludingBorder` from `P` to `end` with the clip type and no fluids (the world border counts as a hit). If it hits, `end` = the hit location.
2. Entity search: candidates in the projectile's box expanded towards `V` and inflated by 1, filtered by the predicate. For each, its box inflated by `margin` is clipped against the segment `P` to `end`; the candidate with the smallest squared distance from `P` wins. (The other overload used by arrows also inflates by the entity's `getPickRadius()`; if the segment starts inside the box the entity counts only when `canBePickedFromInside`.)
3. If an entity was found it is the result; otherwise the block result (or a miss).

### 6.3 Deflection (`ProjectileDeflection`)

`deflect(deflection, deflector, newOwner, byAttack, vector)` on the server: runs the deflection function (`deflection.deflect(projectile, deflector, random, vector)`), sets the owner to `newOwner`, and calls `onDeflection(byAttack)`. Four deflections:

| Name | Effect (`vector` = s) |
|---|---|
| `NONE` | nothing |
| `REVERSE` | `velocity x= (-0.5 x s.x, -0.5 x s.y, -0.5 x s.z)` componentwise; `yRot += 170 + nextFloat x 20` (a turn of 170 to 190 degrees), `yRotO += the same`; `needsSync` |
| `AIM_DEFLECT` | if a deflector exists: `velocity = deflector.lookAngle x s` (componentwise); `needsSync` |
| `MOMENTUM_DEFLECT` | if a deflector exists: `velocity = normalize(deflector.knownSpeed) x s`; `needsSync` |

With the usual `s = (1, 1, 1)` `REVERSE` halves the speed and reverses it. A trident uses `s = (0.02, 0.2, 0.02)` (17 section 3.10): speed x 0.01 per horizontal axis and x 0.1 vertical, so it drops and stops.

`hitTargetOrDeflectSelf(hit)`:
- Entity hit: `deflection = entity.deflection(projectile)`: the default entity returns `REVERSE` when its type is in tag `deflects_projectiles`, else `NONE`; the **breeze** overrides: wind charges (`wind_charge`, `breeze_wind_charge`) are not deflected (`NONE`), other projectiles get the breeze's own deflection when it is in the tag. The breeze's own deflection plays the breeze deflect sound at the breeze (its sound source) with volume 1.0 and pitch 1.0, then applies `REVERSE` with the same arguments. Among all entity classes only `Entity` (the base rule) and `Breeze` override `deflection()` (searched over the whole entity package); the player only calls `AIM_DEFLECT` when attacking a projectile (6.3 `onHit`). If the deflection is not `NONE` and the entity is not `lastDeflectedBy` the projectile's current deflector: `deflect(deflection, entity, owner, false, 1.0)`; on success `lastDeflectedBy = entity`. Return the deflection (the hit is **not** processed when it is not `NONE`).
- Block hit: if it is a world border hit and the projectile `shouldBounceOnWorldBorder` (arrows only): `REVERSE` with s = 0.2. If it is a block hit and the block is air, `NONE` (no hit: this guards border and chunk glitches).
- Otherwise `onHit(hit)` runs and `NONE` is returned.

**`onHit(hit)`** (base): for an entity hit: if the entity's type is in tag `redirectable_projectile` and it is a `Projectile` (fireball, wind charge): `onRedirectProjectile(thatProjectile)` (it is `AIM_DEFLECT`ed onto the shooter's aim: `deflect(AIM_DEFLECT, this.getOwner(), this.owner, byAttack = true, 1.0)`), then `onHitEntity`, then game event `PROJECTILE_LAND` at the hit location. For a block hit: `onHitBlock` (the block's `onProjectileHit` callback: used by target blocks, bells, chorus flower, and similar, which are block behaviour, 28 in the design map), then `PROJECTILE_LAND` at the block.

### 6.4 `AbstractHurtingProjectile` (fireballs, wind charges, skulls): constant-thrust motion

Field `accelerationPower` (double, saved as `acceleration_power`, default **0.1** when the field is absent; wind charges set 0).

- **Construction with a direction** (`new X(level, owner, movement, ...)`, the ghast, blaze, dragon, wither and player constructors): position = the owner's position, owner set, rotation = the owner's rotation; then `velocity = normalize(movement) x accelerationPower`. The fireball therefore **starts slowly** (0.1 per tick) and speeds up; mob code sets the final position afterwards (21 sections 5.1, 5.2, 7.2).
- **Tick order** (`AbstractHurtingProjectile.tick`): (1) `applyInertia()`; (2) server: discard the projectile if its owner is removed or the chunk at its position is not loaded (`hasChunkAt` false) (an ownerless projectile only checks the chunk); (3) hit test `getHitResultOnMoveVector` with the clip type `COLLIDER` (the velocity read **after** step 1); (4) `end` = hit location when something was hit, else `P + V`; (5) `rotateTowardsMovement(0.2)` (yaw and pitch ease towards the velocity direction by factor 0.2: yaw = `atan2(vz, vx) x 57.2958 + 90`, pitch = `atan2(horizontalSpeed, vy) x 57.2958 - 90`, with the previous angles first unwrapped into +-180 of the current ones); (6) `setPos(end)`; (7) `applyEffectsFromBlocks()`; (8) `Projectile.tick()` (shoot event, left-owner check, entity tick); (9) if `shouldBurn()` (default true): `igniteForSeconds(1)` (the fireball burns, which lights the entity it hits only through its own `onHit`); (10) if the hit was not a miss and the projectile is alive: `hitTargetOrDeflectSelf(hit)`; (11) a client-side trail particle (cosmetic).
- **`applyInertia`**: `v = (v + normalize(v) x accelerationPower) x inertia`, where `inertia` = 0.95 normally and **0.8** when the projectile is in water (`getLiquidInertia`; while in water 4 bubble particles per tick appear along the path). The terminal speed is `accelerationPower x inertia / (1 - inertia)` = 1.9 in air and 0.4 in water for the default 0.1.
- **Collision rules**: `canHitEntity` = the base rule and the target must not have `noPhysics`. `hurtServer` returns false (fireballs cannot be damaged through the hurt path: the player's attack redirects them via `redirectable_projectile` pickability, 6.3).
- **`onDeflection(byAttack)`**: `accelerationPower = 0.1` when the deflection came from an attack, else `accelerationPower x= 0.5`.
- Rendering distance: 64 x the box size x 4 (units of squared distance: `(size x 4 x 64)^2`; a NaN size counts as 4).

### 6.5 `ThrowableProjectile` (snowball, egg, ender pearl, potions, experience bottle)

- Gravity default 0.03 per tick (`getDefaultGravity`); potions 0.05; experience bottle 0.07 (21 section 8.13); air drag 0.99 (`getAirDrag`), water drag 0.8 (with 4 bubble particles at `position - velocity x 0.25`).
- **Tick order**: (1) on the first tick, bubble columns the projectile starts inside are applied (`handleFirstTickBubbleColumn`: the column's `onInsideBubbleColumn` for every bubble-column cell the box overlaps); (2) `applyGravity()` (`vy -= gravity`); (3) `applyInertia()` (velocity x drag); (4) the hit test `getHitResultOnMoveVector` (velocity read after steps 2 and 3); (5) `setPos(hit location or P + V)`; (6) `updateRotation()` (`lerpRotation(old, atan2(...) x 57.2958)` with factor 0.2); (7) `applyEffectsFromBlocks()`; (8) `Projectile.tick()`; (9) if the hit is not a miss and the projectile is alive: `hitTargetOrDeflectSelf`.
- `canUsePortal(true)`: thrown projectiles pass through portals. Rendering: not rendered within 3.5 blocks of the camera in its first ticks (`MIN_CAMERA_DISTANCE_SQUARED` 12.25).
- `ThrowableItemProjectile` holds the item in metadata 8 (copied with count 1) and spawns at `(x, eyeY - 0.1, z)` of the thrower with the thrower as owner.

### 6.6 Bubble columns for projectiles

`Projectile.onAboveBubbleColumn(down, pos)`: `vy += (down ? -0.03 : 0.1)` and bubble particles; `onInsideBubbleColumn(down)`: `vy += (down ? -0.03 : 0.06)` and the fall distance resets. (Arrows override both, read in `AbstractArrow`: while the arrow is in the ground each does nothing; otherwise each calls the base projectile version above, so the arrow values are exactly these: above a column `vy += -0.03` (down) or `+0.1` (up) plus bubble particles; inside a column `vy += -0.03` (down) or `+0.06` (up) plus the fall-distance reset.)

## 7. Arrows

This supplements 17 section 3.9 (damage formula, crit, tipped and spectral effects, pickup modes). Everything below was read in `AbstractArrow`, `Arrow` and `SpectralArrow`.

### 7.1 State and constants

| Item | Value |
|---|---|
| `ARROW_BASE_DAMAGE` | 2.0 (field `baseDamage`, saved `damage`) |
| Gravity (`getDefaultGravity`) | 0.05 |
| Drag | air 0.99 (`getAirDrag`, applied after the move when not in water); water 0.6 for `arrow`/`spectral_arrow` (`getWaterInertia`) and 0.99 for the trident; the water drag is applied **before** the move |
| `SHAKE_TIME` | 7 ticks (cosmetic wobble after sticking) |
| Despawn | `life` increments each tick while stuck and the arrow is discarded at **1200** |
| Metadata | 8 flags (bit 1 critical, bit 2 no physics), 9 pierce level (byte), 10 in ground; tipped arrow 11 effect colour (int, -1 for none) (21 Appendix A) |
| Saved fields | `life`, `shake`, `inGround`, `crit`, `pierce_level`, `damage`, the owner, the pickup mode, the stack, the weapon stack, `inGroundTime`, the in-ground block state, the sound event (read in `addAdditionalSaveData`; key names are in 07's NBT notes for entities, not repeated) |
| `isAttackable` | false; `isPickable` while it is not in the ground; `shouldBounceOnWorldBorder` true |

**Spawning**: constructed at `(x, eyeY - 0.1, z)` of the shooter (the shooter is the owner); the pickup stack is a copy of the ammo item; item components are applied (`applyComponentsFromItemStack`); an `intangible_projectile` component on the stack (17 component table) removes it and sets the pickup mode to `CREATIVE_ONLY`; if a weapon stack is given (it must be non-empty) it is copied into `firedFromWeapon` and the pierce level is set from `EnchantmentHelper.getPiercingCount` when it is positive (17 section 6.3, Piercing).

**`setBaseDamageFromMob(power)`** (skeletons and similar, 20 bow goal): `baseDamage = power x 2.0 + triangle(difficultyId x 0.11, 0.57425)` where `difficultyId` is peaceful 0, easy 1, normal 2, hard 3.

### 7.2 Tick (`AbstractArrow.tick`)

`physics = not noPhysics`.

1. **Embedded spawn check**: if the block at the arrow's block position is not air and `physics`, and its collision shape is not empty: for each box of the shape moved into the cell: if the box contains the arrow's position, the velocity becomes zero and `inGround = true`.
2. `shakeTime` decreases by 1 while > 0. If in water or rain: `clearFire`.
3. **In the ground and physics**: server: if the stored block state `lastState` differs from the current block state at the position and `shouldFall()` then `startFalling()`; else `tickDespawn()` (life + 1; discard at 1200). `inGroundTime += 1`. If alive, `applyEffectsFromBlocks()`. On the server the shared on-fire flag is synced to `remainingFireTicks > 0`. The tick ends here (no motion).
   - `shouldFall()` = in the ground and the box point at the position inflated by 0.06 has no collision (the block it was stuck in is gone).
   - `startFalling()`: `inGround = false`; `velocity x= (nextFloat x 0.2, nextFloat x 0.2, nextFloat x 0.2)` (independent draws, x then y then z); `life = 0`.
4. Not in the ground: `inGroundTime = 0`. If in water: `velocity x= waterInertia` and bubbles appear.
5. Particles (critical, bubbles) are cosmetic and omitted.
6. **Rotation** from the velocity: `yRot = atan2(vx, vz)` (or `atan2(-vx, -vz)` when `noPhysics`) and `xRot = atan2(vy, horizontalSpeed)` (degrees), each eased with `lerpRotation` (0.2 towards the target after unwrapping).
7. `checkLeftOwner()`.
8. **Movement**: if physics: `hit = clipIncludingBorder(P, P + V, COLLIDER, no fluid)`; `stepMoveAndHit(hit)` (7.3). Else `setPos(P + V)` and `applyEffectsFromBlocks()`.
9. If not in water: `velocity x= airDrag` (0.99).
10. If physics and not in the ground: `applyGravity()` (`vy -= 0.05`).
11. `Projectile.tick()`.

So the order for a flying arrow in air is: move (full velocity), then drag 0.99, then gravity 0.05.

### 7.3 `stepMoveAndHit` and hitting entities

Loop (restarts only for piercing arrows, see step 8):

1. If the arrow is not alive, stop.
2. `hits` = all entities along the segment from the current position to the block hit location (or the end of the move when there was no block hit), found by the 8-argument `getManyEntityHitResult` (level, arrow, start, end, box, `canHitEntity` filter, false, false) in the box `arrow.box expandTowards velocity, inflated by 1`, sorted by squared distance from the position. That overload supplies `margin = max(0, min(0.3, (tickCount - 2) / 20))` and clip type `COLLIDER`; the two trailing booleans (false, false) are "include an entity whose box already contains the start" and "report the real-box clip point". For each candidate entity passing the filter:
   a. if the segment crosses the entity's unexpanded box, add a hit at the entry point;
   b. otherwise, if `margin > 0`: clip the box inflated by `margin` against the segment (skip the entity on a miss); take its entry point `E`; cast a block ray (clip type `COLLIDER`, no fluids, world border included) from `E` to the entity box centre; clip the real box from `E` to the block hit location (or to the centre when the ray hit nothing); add a hit only if that clip succeeds. With the second boolean false (the arrow's case) the reported location is `E`, the entry point of the inflated box; with it true it would be the real-box clip point;
   c. with margin 0 case b is skipped.
   So an arrow in ticks 0 to 2 hits only entities its path really crosses, and grazing hits are accepted from tick 3 (margin 0.05) up to 0.3 at tick 8 and later. (The first boolean, when true, adds an entity whose box contains the start; the arrow passes false.)
3. Take the first (nearest) hit, or none. The new position is the nearest entity hit location if there is one, else the block hit location (or the end of the move).
4. `setPos(newPosition)`; `applyEffectsFromBlocks(from, to)`; handle a portal the arrow passes (`handlePortal` when inside a portal this tick).
5. If `hits` is empty: if the arrow is alive and the block result is not a miss: `hitTargetOrDeflectSelf(blockHit)` (6.3; the arrow's `onHitBlock` runs, 7.5) and `needsSync = true`; stop.
6. Otherwise (entities hit), if alive and not `noPhysics`: `hitTargetsOrDeflectSelf(hits)`: for each hit in order: `hitTargetOrDeflectSelf(hit)` (6.3: a deflecting entity such as a breeze returns its deflection and the arrow turns; otherwise `onHitEntity` runs); stop iterating when the arrow is no longer alive or a deflection other than `NONE` happened. `needsSync = true`.
7. If the pierce level is 0 stop.
8. If the arrow pierces and the result was `NONE` (no deflection) loop again from step 1 with the position updated (the next entities along the line, excluding those already in the ignore set); a deflection ends the loop.

`canHitEntity(e)` for arrows (adds to the base rule of 6.1): a **player** target is not hit when the shooter is a player who may not harm that player (`canHarmPlayer`: team and pvp rules, 18); entities whose id is in the **ignore set** (`piercingIgnoreEntityIds`, a set that exists only for piercing arrows) are skipped.

**`onHitEntity(hit)`** (server side steps; numbered in order):

1. `speed = |velocity|` (blocks per tick, as a float). `base = baseDamage`; the damage source is `arrow(owner)` (the arrow's own source when ownerless). If the arrow has a weapon stack and the level is a server level: `base = EnchantmentHelper.modifyDamage(level, weapon, target, source, base)` (Power and the like, 17 section 6.3).
2. `damage = ceil(clamp(speed x base, 0, 2147483647))` as an int.
3. **Piercing** (`pierceLevel > 0`): lazily create the ignore set (capacity 5) and the "pierced and killed" list. If `ignoreSet.size < pierceLevel + 1` add the target's id; **otherwise discard the arrow and stop** (no damage). So a level-N arrow damages N + 1 entities and is discarded by the following hit attempt.
4. **Critical**: if the arrow is critical: `damage = min(damage + nextInt(damage / 2 + 2), 2147483647)` (integer division, `RandomSource.nextInt(bound)`, exclusive bound; added as a long and capped).
5. If the shooter is a living entity: its `lastHurtMob` = the target. Remember the target's `remainingFireTicks`. If the arrow is on fire: `target.igniteForSeconds(5)` (only if not fire immune: `igniteForSeconds` applies that rule).
6. `target.hurtOrSimulate(source, damage)`.
7. **If the hurt succeeded and the target is a `LivingEntity`**: on the server, for non-piercing arrows (pierce level 0), the target's stuck-arrow count (`arrowCount`, shown as arrows in the model) increases by 1; `doKnockback(target, source)` (7.4); on the server the post-attack enchantment effects run (`doPostAttackEffectsWithItemSource`); `doPostHurtEffects(target)` (tipped: the potion effects with the arrow's duration scale and the arrow as the effect source; spectral: Glowing, 17 section 3.9); if the target is a `Player` and the shooter is a `ServerPlayer` that is not the target and the arrow is not silent: send the shooter Game Event `play_arrow_hit_sound` (0x27, value 0.0, 05b). If the target died and the arrow pierces, add it to the "pierced and killed" list. On the server, if the shooter is a `ServerPlayer`: the `killed_by_arrow` criterion triggers with the list of killed entities and the weapon (for a piercing arrow with a list; for a plain arrow with the target when it is no longer alive).
8. Play the arrow's hit sound (`entity.arrow.hit` by default, the trident sets its own) at volume 1.0, pitch `1.2 / (nextFloat x 0.2 + 0.9)`. If the arrow does not pierce (`pierceLevel <= 0`): discard it.
9. **If the hurt failed** (shield, invulnerability, immune entity): if the target `projectileReceivesSideEffectsOnHit(false)`: restore its previous `remainingFireTicks`; deflect the arrow with `REVERSE` and s = 0.2 (`deflect(REVERSE, target, owner, false, 0.2)`, so the arrow flies back at about 10 percent of its speed and turns around); on the server, if the arrow's velocity squared is below 1e-7 (it has nearly stopped): when the pickup mode is `ALLOWED` drop the pickup item at the arrow's position with an offset of 0.1, then discard the arrow.

### 7.4 Knockback (`doKnockback`)

`k` = the weapon's knockback: `EnchantmentHelper.modifyKnockback(level, weapon, target, source, 0)` when the arrow has a weapon stack on a server level (Punch adds per level, 17 section 6.3), else 0. If `k > 0`: `resist = max(0, 1 - target.knockback_resistance)`; `dir = normalize(velocity x (1, 0, 1)) x k x 0.6 x resist`; if `dir.lengthSqr > 0`: `target.push(dir.x, 0.1, dir.z)` (an impulse added to the target's velocity: x and z from `dir`, **y + 0.1**). With no Punch no extra knockback is applied by the arrow itself (the normal hurt knockback of `LivingEntity.hurtServer`, 18 section 7, already applied when the damage landed).

### 7.5 Hitting a block and bubble columns

`onHitBlock(hit)`:

1. `lastState = the block state at the hit`; the base `onHitBlock` (the block's `onProjectileHit`).
2. On the server, if the arrow has a weapon: enchantment on-hit-block effects with the position clamped inside the block and the shooter (17 section 6.3).
3. `step = signum(velocity)` (each component -1, 0 or 1) scaled by 0.05; `position -= step` (the arrow is pulled back 0.05 along its direction so it does not sit inside the block).
4. `velocity = 0`.
5. Sound: the arrow's hit-ground sound (`entity.arrow.hit` by default; the trident has `item.trident.hit_ground`), volume 1.0, pitch `1.2 / (nextFloat x 0.2 + 0.9)`.
6. `inGround = true`; `shakeTime = 7`; `crit = false`; `pierceLevel = 0`; the sound event is reset to `entity.arrow.hit`; the ignore set and the pierced list are cleared.

`onAboveBubbleColumn(down, pos)` / `onInsideBubbleColumn(down)` on an arrow do nothing while it is in the ground and otherwise use the base projectile values of 6.6 (read). `isPushedByFluid` is true only while not in the ground. `move(...)`: any move that is not the arrow's own (`MoverType.SELF`) and leaves it in the air above no collision calls `startFalling` (for example a piston moving the block it is stuck in).

### 7.6 Pickup (`playerTouch`, `tryPickup`)

**Touch range (read, `Player.aiStep`).** Every tick, for a player with health above 0 who is not a spectator, the server collects all entities whose bounding box intersects the player's bounding box inflated by **1.0 horizontally (x and z) and 0.5 vertically** (`Level.getEntities(player, box)`); when the player is a passenger of a vehicle that is not removed, the box is instead the union of the player's and the vehicle's boxes inflated by **1.0 horizontally and 0.0 vertically**. Experience orbs are set aside; every other non-removed entity gets `playerTouch(player)` immediately, in the order the lookup returned them; then one orb, chosen with `Util.getRandom` on the player's random, gets `playerTouch`. The arrow is touched whenever its own box (0.5 by 0.5) overlaps that region, so a stuck arrow is collected from slightly more than one block away horizontally and half a block vertically.

Server only. The arrow can be picked up when it is in the ground or `noPhysics`, and `shakeTime <= 0`. Then `tryPickup(player)`: mode `DISALLOWED`: false; `ALLOWED`: `player.getInventory().add(copy of pickup stack)` (true when the whole stack fits); `CREATIVE_ONLY`: true only if the player has infinite materials. On success: `player.take(arrow, 1)` (Take Item Entity animation, 05b 0x7F) and the arrow is discarded. **Mode assignment**: the arrow constructor sets `DISALLOWED`; an `intangible_projectile` component on the stack sets `CREATIVE_ONLY` (7.1). `setOwner` then chooses by owner type: a `Player` owner while the mode is still `DISALLOWED` gives `ALLOWED`; an `OminousItemSpawner` owner gives `DISALLOWED`; any other owner, and any mode that is already not `DISALLOWED` (for example `CREATIVE_ONLY`), keeps the current mode. The weapon items' projectile creation (`ArrowItem.createArrow`, bow, crossbow) does not touch the mode. Only the dispenser path (`asProjectile` of `ArrowItem`, `SpectralArrowItem`, `TridentItem`) sets `ALLOWED` explicitly; `TridentItem.releaseUsing` sets `CREATIVE_ONLY` after spawning when the thrower has infinite materials (a survival thrower gets `ALLOWED` from `setOwner`). Mob-owned arrows therefore stay `DISALLOWED`.

### 7.7 Tipped and spectral arrows

- **Tipped** (`Arrow`): the potion contents (component `potion_contents`) set the metadata colour (`getColor` of the contents, or -1 when empty); a client particle (colour = the potion colour) is emitted every tick while flying (2 particles) and every 5 ticks while in the ground (1). When the tipped arrow has been in the ground for **600 ticks** (`EXPOSED_POTION_DECAY_TIME`) and its contents are not empty, it loses the potion: Entity Event 0 (a puff of particles) is broadcast and the pickup stack becomes a plain `arrow` item (the entity then behaves as a plain arrow, no effects). `doPostHurtEffects` applies each effect of the contents with the arrow's `potion_duration_scale` component (0.125 for a tipped arrow item, 17 section 3.9; the effect source is the arrow's effect source).
- **Spectral**: Glowing for `duration` ticks, default **200** (`DEFAULT_DURATION`), saved as `Duration`.

## 8. Wind charges

Classes `AbstractWindCharge` (base), `WindCharge` (player item and dispenser), `BreezeWindCharge`. Both are `AbstractHurtingProjectile` with `accelerationPower = 0` and inertia **1.0** in air and water (no drag, no gravity: they fly straight at constant speed; 17 section 3.15 gives the player speed 1.5 and the dispense speed). They do not burn (`shouldBurn` false) and have no trail particle.

| Item | `WindCharge` | `BreezeWindCharge` |
|---|---|---|
| Radius | 1.2 | 3.0 |
| Knockback multiplier of the explosion calculator | 1.22 | none (default) |
| Spawn | at `(x, eyeY - 0.1, z)`-style position given by the thrower code, player item (17), or the dispenser (21) | `(breeze x, breeze.getFiringYPosition(), breeze z)` with the breeze as owner (20) |
| Explosion burst sound | `wind_charge.wind_burst` | `breeze_wind_charge.wind_burst` |
| No-deflect window | `noDeflectTicks = 5` after creation: `deflect` is refused while it is above 0; it decrements each tick | none |

- **Bounding box** (`makeBoundingBox`): the type size is 0.3125 x 0.3125; the box is centred horizontally (half width 0.15625) and its **bottom is 0.15 below the entity position** (`y - 0.15 .. y - 0.15 + 0.3125`), not centred on the position.
- **Collisions**: wind charges never collide with other wind charges (`canCollideWith`, `canHitEntity` return false for `AbstractWindCharge`), and never hit an end crystal (`canHitEntity` false for `end_crystal`); otherwise the hurting-projectile rule (target must be pickable and have physics).
- **Tick**: on the server, a wind charge whose block y is above `level.maxY + 30` explodes at its position and is discarded; otherwise the normal tick of 6.4 runs (and `WindCharge` decrements `noDeflectTicks`).
- **Entity hit**: server only. If the owner is a living entity, `owner.lastHurtMob = target`. `target.hurtServer(windCharge(source = this, owner) damage source, 1.0)`; if the hurt landed and the target is living: post-attack enchantment effects. Then **in every case** `explode(this.position)`. The generic `onHit` then discards the projectile (server).
- **Block hit**: server only. `explode(hitLocation + faceNormal x 0.25)` where `faceNormal` is the unit vector of the face that was hit (so the burst is centred 0.25 outside the face), then discard.
- **`explode(centre)`**: `Level.explode(source entity = the charge itself (`this`), explicit damage source = none (null), the shared damage calculator, x, y, z, radius, fire = false, interaction TRIGGER, small particle `gust_emitter_small`, large particle `gust_emitter_large`, weighted sound list empty, the burst sound)`. The calculator (`SimpleExplosionDamageCalculator(destroyBlocks true, damageEntities false, knockbackMultiplier (1.22 for the player charge, none for the breeze), immune blocks = block tag `blocks_wind_charge_explosions`)`) means: no entity damage from the explosion itself, entity knockback only, blocks are only triggered (doors, buttons, levers, trapdoors, candles and the like react) and never destroyed; tag members are immune to the trigger. Calculator rules (read, `SimpleExplosionDamageCalculator`): fields are `explodesBlocks`, `damagesEntities`, optional knockback multiplier, optional immune block set; `shouldBlockExplode` returns `explodesBlocks`, `shouldDamageEntity` returns `damagesEntities`; when an immune set is configured, `getBlockExplosionResistance` returns the value 3600000.0 for a member block and an empty result for any other block (the base calculator is consulted only when no immune set is configured); `getKnockbackMultiplier` returns **0 for a `Player` whose abilities have `flying` true**, otherwise the configured multiplier when present, else the base calculator value. A flying player (creative or spectator flight) is therefore not pushed by a wind charge. The explosion engine (rays, knockback arithmetic) is specified with 20 section 6 and later rounds; this document gives only the parameters.
- **Redirection**: wind charges are in `redirectable_projectile` (pickable by attack: a player attack on the charge redirects it, `AIM_DEFLECT` in the attacker's look direction with the attacker as the new owner) and in `impact_projectiles`. A charge flying into another **redirectable** projectile (fireball) calls `onRedirectProjectile` on it.
- `push(x, y, z)` is ignored (the charge cannot be pushed by fluids or explosions). It has no item (`getItem` returns the empty stack).
- **Render rule** (`WindCharge.shouldRenderAtSqrDistance`): not rendered while `tickCount < 2` and the squared distance to the camera is below `MIN_CAMERA_DISTANCE_SQUARED` = 3.5 squared = 12.25; otherwise the base rule of 6.4.

## 9. Fireballs and skulls: motion model

Per-mob launch and impact rules are in 21; this section supplies the common motion from 6.4 and the numbers not given there.

| Projectile | Class | Constants read here |
|---|---|---|
| Large fireball (`fireball`) | `LargeFireball` | field `explosionPower` (byte, saved `ExplosionPower`, default **1**); entity hit: `fireball(source, owner)` damage **6.0** then post-attack effects; on any hit (entity or block) on the server: `Level.explode(x, y, z, radius = explosionPower, fire = mob_griefing, interaction MOB)` then discard (the game rule `mob_griefing` gives both the fire flag and block destruction) |
| Small fireball | `SmallFireball` | entity hit 5.0 fire damage after igniting for 5 s (21 section 5.2); not detailed here |
| Dragon fireball | `DragonFireball` | splash range 4.0, box (4, 2, 4), cloud parameters in 21 section 6 (the area effect cloud itself is part 9) |
| Wither skull | `WitherSkull` | metadata 8 dangerous; block explosion resistance (`getBlockExplosionResistance`): when the skull is dangerous and `WitherBoss.canDestroy(state)` is true, `min(0.8, base resistance)`, otherwise the base resistance; inertia 0.73 when dangerous, **0.95** otherwise (section 1, item 4); entity hit with a living owner: 8.0 `wither_skull` damage, and if the target survives post-attack effects, else the owner heals 5.0; without a living owner: 5.0 `magic`; on a hit that damaged a living target: Wither effect `20 x seconds` ticks with seconds 10 on Normal and 40 on Hard (none on Easy and Peaceful), amplifier 1 (`MobEffectInstance(wither, 20 x seconds, 1)`: the third argument, 1, is the amplifier, so Wither II, as 21 section 7.2 states); on any hit: server explosion radius 1.0, no fire, interaction MOB, then discard |
| Wind charges | section 8 | |

`Fireball` items (`fireball`, `small_fireball`) hold their stack in metadata 8 for rendering (default `fire_charge`, saved `Item`).

**Velocity series of a default fireball** (accelerationPower 0.1): launched with speed 0.1; per tick `v' = (v + 0.1) x 0.95`: 0.19, 0.2755, 0.356725, 0.43388875, 0.50719, approaching 1.9 (worked example 12.6).

## 10. Thrown items

Common physics: 6.5. Item-specific rules are in 17 section 3.15 (impacts, damage, cooldowns) and 21 sections 8.13; the residual read here:

- **Ender pearl** (`ThrownEnderpearl`): while the owner is an offline-dead player: each server tick it looks up its owner by UUID including a dead player (`findOwnerIncludingDeadPlayer`); if the owner is a `ServerPlayer` that is not alive, has not `wonGame`, and the game rule `ender_pearls_vanish_on_death` is true, the pearl is discarded instead of ticking. The pearl keeps its chunk loaded for the owner: a `ticketTimer` counts down; when it is not positive or the pearl entered another chunk (section coordinates change), the owner's `registerAndUpdateEnderPearlTicket()` refreshes the chunk ticket (the ticket mechanics are the chunk engine's). The pearl is registered with and deregistered from the owner's pearl list when its owner changes or it is removed (except removal with reason `UNLOADED_WITH_PLAYER`). `canTeleport(from, to)`: a pearl may not carry its owner from the End to the Overworld through the End portal unless the owner has `seenCredits` (the base dimension check also applies). `onInsideBlock`: an `END_GATEWAY` block calls the owner's `onInsideBlock` (the pearl travels through a gateway: gateway logic is part of the End, 21 section 6). Landing teleport rules: 17 section 3.15.
- **Lingering potion** (`ThrownLingeringPotion.onHitAsPotion`): creates an `AreaEffectCloud` at the **hit entity's position** when it hit an entity and at the projectile's position otherwise; owner = the thrower when it is a living entity; **radius 3.0, `radiusOnUse` -0.5, duration 600, wait time 10, `radiusPerTick = -radius / duration = -0.005`**, components copied from the potion stack (the potion contents determine the cloud's effects and colour); the cloud is added to the level. The cloud's tick loop (application, shrinking, fusing) is part 9.
- **Thrown trident** (`ThrownTrident`, read): an arrow subclass; metadata loyalty (byte, 0 to 127, from the stack's return-to-owner enchantment effect, clamped) and foil; saved `DealtDamage` (default false). Base hit damage **8.0**, modified by the weapon's damage enchantment effects, damage source `trident(trident, owner)`. Water drag 0.99. Despawn: the generic arrow despawn only when the pickup mode is `ALLOWED` and loyalty <= 0. `findHitEntity` returns nothing once `dealtDamage` is true.
  - `onHitEntity`: set `dealtDamage`; hurt the target; if the hurt landed: on the server the post-attack effects (an enchantment effect may kill the trident), and for a living target `doKnockback` and `doPostHurtEffects` (7.3 step 7 rules); if the target receives projectile side effects: play `trident hit` (volume 1.0, pitch 1.0) and deflect with `REVERSE`, owner kept, vector `(0.02, 0.2, 0.02)`. The trident is **not** discarded by a hit.
  - `tick`: `dealtDamage` becomes true once `inGroundTime > 4`. If loyalty > 0 and (`dealtDamage` or no-physics) and an owner exists: if the owner is not acceptable (dead, or a spectating server player): on the server, with pickup `ALLOWED`, drop the pickup item at the trident (offset 0.1), then discard; otherwise: if the owner is **not** a player and the trident is within `owner.width + 1` of the owner's eye, discard; else set no-physics; with `d` = owner eye position minus trident position: `y += d.y x 0.015 x loyalty` (x and z unchanged), and `velocity = 0.95 x velocity + normalize(d) x 0.05 x loyalty`; the return sound plays (volume 10.0) on its first returning tick. Then the arrow tick runs.
  - Pickup: `tryPickup` = the arrow rule, or (no-physics and owned by that player and inventory accepts the pickup item). `playerTouch` only acts for the owner or an ownerless trident.
- **Splash potions and bottles**: gravity 0.05; the effect application arithmetic is in 17 section 3.15.
- **Experience bottle**: gravity 0.07 (21 section 8.13).

### 10.1 Fishing hook: residual rules (`FishingHook`; supplements 17 section 3.11)

| Rule | Value read |
|---|---|
| Owner check each server tick (`shouldStopFishing`) | the hook is discarded unless the owner can interact with the level **and** holds a fishing rod in the main hand or the off hand **and** the squared distance hook to owner is at most **1024.0** (32 blocks) |
| Which entities can be hooked (`canHitEntity`) | whatever the projectile base accepts, **plus any entity that is alive and is an item entity**, so a dropped item can be hooked (the base rule excludes the owner and entities that cannot be hit, 6.2) |
| Entity hit (`onHitEntity`) | server only: the entity becomes the hooked entity (metadata stores its id + 1, 0 for none); no damage is dealt |
| Block hit (`onHitBlock`) | the velocity becomes the normalised velocity scaled by the distance from the hook to the hit point, so the hook stops at the block face |
| Pull on retrieve (`pullEntity`) | only when the owner exists and the pulled entity simulates its own movement: `velocity += (owner position - hook position) x 0.1` (the vector uses the **hook's** position, not the pulled entity's: correction to 17 section 3.11, last bullet) |
| Gravity | 0.03 (stored as the float 0.03, `getDefaultGravity`) |

**Bite timer, differences from 17 section 3.11 (read in `catchingFish`):** the per-tick `amount` and the three states are as in 17, with these differences.

1. The particle ramp `0.15`, plus `(20 - t) x 0.05` for t below 20, else `(40 - t) x 0.02` for t below 40, else `(60 - t) x 0.01` for t below 60, is read on **`timeUntilLured`** (the **waiting for a fish to notice** phase, state 3 of 17), not on `timeUntilHooked`. Each tick of that phase, after `timeUntilLured -= amount`, with probability p (that ramp value): pick an angle `nextFloat(0, 360)` degrees and a distance `nextFloat(25, 60)`; the splash particle position is `(x + sin(angle) x distance x 0.1, floor(y) + 1, z + cos(angle) x distance x 0.1)`, spawned only if the block there is water (read: the splash particle count is `2 + nextInt(2)`, so 2 or 3 particles per spawn, with a position jitter of 0.1 in x and z and speed 0). When `timeUntilLured` reaches 0 the fish angle is set to `nextFloat(0, 360)` and `timeUntilHooked = nextInt(20, 80)` (inclusive).
2. **Fish approaching** (`timeUntilHooked > 0`): `timeUntilHooked -= amount`; if still positive the fish angle changes by `triangle(0, 9.188)` degrees and the fish position is `(x + sin(angle) x t x 0.1, floor(y) + 1, z + cos(angle) x t x 0.1)` with t = `timeUntilHooked`; when that block is water: with probability 0.15 a bubble particle at y - 0.1, and two fishing particles at fixed lateral offsets (cosmetic).
3. **The bite moment** (`timeUntilHooked` reaches 0 or below): sound `entity.fishing_bobber.splash` (volume 0.25, pitch `1 + (nextFloat - nextFloat) x 0.4`); a bubble burst and a fishing burst at y + 0.5 of `1 + width x 20` particles (cosmetic); `nibble = nextInt(20, 40)` inclusive; the **biting** metadata flag becomes true. The downward tug of the bobber is the BOBBING velocity term of 17 (the extra `(0, -0.1 x r1 x r2, 0)` while biting): the bite moment itself does not change the velocity.
4. When `nibble` counts down to 0 without a reel-in, the biting flag becomes false and `timeUntilLured`, `timeUntilHooked` and `nibble` are 0 (a new wait of 100 to 600 minus the Lure term starts on the next tick).

### 10.2 Thrown potion engine (`AbstractThrownPotion`, `ThrownSplashPotion`; supplements 17 section 3.15 and 10 above)

Shared by splash and lingering potions; gravity 0.05. Data in the potion stack: potion contents (effects, colour) and `potion_duration_scale` (default read as a float component, default value from the component's default); tag names `douses_fire`, `hurts_water_sensitive_entities`, `extinguishes_entities`, `rehydrates_axolotls` are potion tags of the data pack.

**On hitting a block** (server only, `onHitBlock`; runs before `onHit`): if the contents carry tag `douses_fire`, "douse" the block `B1` next to the hit face (the hit block position moved one step in the face direction), then the block on the other side of `B1` (that is, the hit block itself), then the four horizontal neighbours of `B1`. Douse of one position: a block in tag `fire` is destroyed without drops; a lit candle is extinguished; a lit campfire plays world event 1009 (fizz), is doused and its `lit` property set false.

**On any hit** (`onHit`, server only; entity or block), in this order:
1. `affectEntitiesAround`: (a) when the contents carry `hurts_water_sensitive_entities` or `extinguishes_entities`: for each living entity in the potion's **own** bounding box inflated by (4, 2, 4) that is water-sensitive or on fire, and whose squared distance from the potion is below 16.0: if the tag `hurts_water_sensitive_entities` holds and it is water-sensitive: hurt with `indirect_magic` (projectile and owner as source) for 1.0; if the tag `extinguishes_entities` holds and it is on fire and alive: extinguish. (b) when the contents carry `rehydrates_axolotls`: every axolotl in that same box (no distance test) is rehydrated.
2. If the contents have effects: `onHitAsPotion` (below for splash; the cloud for lingering is 10 above).
3. Level event: if the potion is a registered potion with instant effects: event **2007** (colour) and, unless silent, event **1054**; otherwise event **2002** (colour) and, unless silent, event **1053**.
4. The projectile is discarded.

**Splash `onHitAsPotion`:** the potion's bounding box moved to the hit location (`HitResult.getLocation`) and inflated by (4, 2, 4) selects all living entities; the effect source is the owner. For each entity that `isAffectedByPotions`: `d2` = squared distance between the entity's box inflated by `ProjectileUtil.computeMargin(potion)` and the moved box (an AABB gap distance, zero if overlapping); when `d2 < 16`, `t = 1 - sqrt(d2) / 4`; then for each effect of the contents: an instant effect is applied with `applyInstantaneousEffect(level, potion, owner, target, amplifier, t)`; any other effect is copied with its duration replaced by `(int)(duration x t x scale + 0.5)` (scale = `potion_duration_scale`, same amplifier, ambient and visibility flags) and added only if that new instance does **not** end within 20 ticks (`endsWithin(20)`), with the potion's effect source as the cause.

`calculateHorizontalHurtKnockbackDirection(target, source)` of the potion class returns the pair `(potion.x - target.x, potion.z - target.z)` (not normalised: the knockback direction of a hurt by this projectile points towards the potion). Used by the water-sensitive hurt in step 1a.

Worked example: a splash Slowness potion (duration 1800 ticks, scale 1.0) bursts 2.0 blocks from a pig's box edge: `t = 1 - 2/4 = 0.5`, new duration `(int)(1800 x 0.5 x 1.0 + 0.5) = 900`, applied. At 3.9 blocks: `t = 0.025`, duration `(int)(45.5) = 45`, applied (45 > 20). A 600-tick effect at distance 3.9: `(int)(15.5) = 15`, ends within 20, not applied.

### 10.3 Llama spit order (`LlamaSpit`; confirms 21 section 8.14)

Per tick: hit test along the velocity (a hit on the server discards the spit, an entity hit first hurts as in 21 section 8.14); position += velocity; rotation updated; if no block state in the spit's box is air: discard; if in water: discard; velocity x 0.99; gravity 0.06. On the client, when the Add Entity packet arrives, seven spit particles are spawned at the spit with a velocity of the packet's movement plus `0.4 x (0.1 per index step)` jitter (cosmetic).

### 10.4 Snowball, egg, experience bottle

| Entity | Rule |
|---|---|
| `Snowball` | On entity hit: `hurt` with the thrown damage source (owner as attacker) and amount **3** when the hit entity passes a type test (read as a comparison with one entity type; the type is the blaze, inferred, not seen as a constant name in the bytecode excerpt), else amount 0. On any hit (server): broadcast entity event 3 and discard. Client entity event 3: 8 item particles (the item particle of the stack, or the snowball particle when the stack is empty) with zero velocity. |
| `ThrownEgg` | On entity hit: `hurt` with the thrown source and amount 0. On any hit (server): if `nextInt(8) == 0`, the spawn count is 1, or 4 when a separate `nextInt(32) == 0`; each chicken is created with spawn reason `TRIGGERED`, `setAge(-24000)` (a baby), placed at the egg's position with the egg's yaw and pitch 0, takes its variant from the egg stack's chicken variant component when present, is nudged by `fudgePositionAfterSizeChange` against a zero-sized dimension and added. Then broadcast event 3 and discard. Client event 3: 8 item particles with per-axis velocity `(nextFloat - 0.5) x 0.08`. |
| `ThrownExperienceBottle` | Gravity 0.07. On hit (server): level event 2002 with colour data -13083194 at the block position, then level event 1053 (data 0) unless silent; the experience award is `3 + nextInt(5) + nextInt(5)` (read as two `nextInt(5)` additions to 3) via `ExperienceOrb.awardWithDirection`, directed along the hit face normal on a block hit (otherwise the negated motion, scaled by -1.0); then discard. |
| `ShulkerBullet` | `SPEED` 0.15 (matches 21). |

## 11. Mob ranged attacks

Which document specifies each `performRangedAttack` (all read; this table closes 18 Open question 12 by pointing to the numbers):

| Shooter | Projectile | Specified in | Launch parameters there |
|---|---|---|---|
| Skeleton, stray, bogged, parched (bow) | arrow (`getMobArrow`: held ammo or a plain arrow; stray adds Slowness, bogged Poison, parched its effect) | 20 bow goal and shot; base damage rule 7.1 here | aim and speed in 20; damage `power x 2 + triangle(difficulty x 0.11, 0.57425)` (7.1) |
| Pillager, piglin, illusioner with crossbow | arrow or firework rocket | 20 (crossbow goals), 18 section 4.5 `RangedCrossbowAttackGoal`, 17 section 3.9 | speed 1.6 / 3.15 as read there |
| Drowned (trident) | `ThrownTrident` | 20 drowned section | speed 1.6, inaccuracy from `rangedAttackUncertainty` |
| Snow golem | `Snowball` | 19 snow golem section | speed 1.6, arc term `sqrt(dx^2+dz^2) x 0.2` |
| Witch | splash potion | 20 witch section | aim at the target plus its velocity |
| Llama, trader llama | `LlamaSpit` | 19 llama row, 21 section 8.14 | velocity 1.5; spit gravity 0.06 |
| Ghast | `LargeFireball` | 21 section 5.1, 9 here | `explosionPower`, start speed 0.1 |
| Blaze | `SmallFireball` x3 | 21 section 5.2 | |
| Wither | `WitherSkull` | 21 section 7.2 | |
| Ender dragon | `DragonFireball` | 21 section 6 | |
| Breeze | `BreezeWindCharge` | 20 breeze section, section 8 here | |
| Shulker | `ShulkerBullet` | 21 section 6.2 | speed 0.15, homing |
| Evoker | evoker fangs (not a projectile entity) | 20 | |
| Player items | arrows, trident, pearl, snowball, egg, potions, xp bottle, wind charge, fishing hook, firework | 17 sections 3.9 to 3.15 | |

The shared helper of all mob shots (`Projectile.spawnProjectileUsingShoot` with `shoot(dx, dy, dz, power, uncertainty)`) is 6.1 here; where a shot reads "speed 1.6" it means `power` in 6.1 (the velocity is `(normalised direction + triangle noise) x power`). The `rangedAttackUncertainty` field used as the `uncertainty` argument is a mob field read in 19 and 20 as cited in the table; its value was not re-read.

## 12. Worked examples

### 12.1 Boat in still water: where it floats and how fast it can go

Boat 1.375 x 0.5625 sitting in `IN_WATER` with waterline `waterLevel - y = 0.28125` (half the height): `buoyancy = 0.28125 / 0.5625 = 0.5`. Start `vy = 0`: step 3: `vy = 0 + (-0.04) = -0.04`; step 4: `vy = (-0.04 + 0.5 x 0.0615385) x 0.75 = (-0.04 + 0.0307692) x 0.75 = -0.0069231`. The boat sinks until `buoyancy = 0.65`, because then `vy = 0` is a fixed point: `(-0.04 + 0.65 x 0.0615385) x 0.75 = 0`. That is a waterline of `0.65 x 0.5625 = 0.365625` above the boat origin.

Steering forward on the water: per tick the order is `floatBoat` (velocity x 0.9) then `controlBoat` (adds 0.04 along the heading) then `move`. `v' = 0.9 v + 0.04`, fixed point `0.04 / 0.1 = 0.4` blocks per tick = 8 blocks per second. After 10 ticks from rest: `v10 = 0.4 x (1 - 0.9^10) = 0.4 x 0.6513 = 0.2605`.
Turning (right held only): `f = 0.005`; `deltaRotation` goes 0.9 x d + 1 each tick (`floatBoat` first multiplies `deltaRotation` by the drag, 0.9 in water): fixed point 10 degrees per tick (200 degrees per second).
Heading yaw 90 degrees: `(sin(-90 deg) x f, 0, cos(90 deg) x f) = (-0.04, 0, ~0)`: the boat moves towards -x for yaw 90 (west), consistent with Minecraft's yaw convention 18.

### 12.2 Old behaviour minecart on level track

Empty cart on an `east_west` rail at block (10, 64, 10), position (10.5, 64.0625, 10.5), velocity (0.4, 0, 0), no powered rail.
- Step 4: no slope. Step 5: `first = W (-1,0,0)`, `second = E (1,0,0)`: `(dx, dz) = (2, 0)`, `len = 2`, `dot = 0.8 > 0` (no flip), `speed = min(2, 0.4) = 0.4`, `v = (0.4, 0, 0)`.
- Step 8: `p1 = (10, 10.5)`, `p2 = (11, 10.5)`, `ez = 0`, so `t = px - blockX = 0.5`: `px = 10 + 1 x 0.5 = 10.5`.
- Step 9: `f = 1`, move by `(clamp(0.4, -0.4, 0.4), 0, 0)`: the cart is at x = 10.9.
- Step 11: slowdown 0.96: `v = (0.384, 0, 0)`. Step 12: flat rail, `dy = 0`. Step 13: the cart is still in block 10. Stored speeds on later ticks: 0.36864, 0.35389...
With a rider the factor is 0.997 and the move uses `f = 0.75`: the cart moves 0.75 x 0.4 = 0.3 per tick while the stored speed is 0.3988.

### 12.3 Slope

An empty cart at rest on an `ascending_east` rail (high end east): step 4 gives `vx = -0.0078125` and `y = blockY + 1`; step 5: `first = W below (-1,-1,0)`, `second = E (1,0,0)`: `(dx, dz) = (2, 0)`, `dot = -0.0156 < 0` so `(dx, dz) = (-2, 0)`; `v = (-0.0078125, 0, 0)`: the cart rolls west (downhill) and keeps accelerating by 0.0078125 per tick (minus the 0.96 factor): Taking only the pull and the 0.96 slowdown, `v = 0.96 (v + 0.0078125)` would have the fixed point 0.1875, but that ignores step 12, which is **additive** on the horizontal speed: the velocity is scaled by `(h + dy) / h`, so the new horizontal speed is `h + dy` with `dy = 0.05 x (old railPoint height - new railPoint height)`. On a 1:1 slope the height drop equals the distance the cart actually moved, which step 9 clamps to 0.4 per tick. For an empty cart rolling down a long 1:1 slope, one tick gives `h' = 0.96 (h + 0.0078125) + 0.05 x min(h + 0.0078125, 0.4)`. Below 0.4 the net growth is about `1.01 x h` plus the pull, so 0.1875 is not a fixed point. Above 0.4 it becomes `h' = 0.96 h + 0.0275`, whose fixed point is `0.0275 / 0.04 = 0.6875`: the stored speed saturates near 0.6875 while the move stays 0.4 per tick. It does not reach the step-5 cap of 2.0 on a slope. Going up a slope the change is likewise additive: `h' = 0.96 (h + pull) - 0.05 x travel`.

### 12.4 Powered rail

Empty cart moving at stored speed 0.384 on a powered `powered_rail`: slowdown 0.96 gives 0.36864; step 14 adds 0.06: 0.42864. Next tick: the move is clamped to 0.4 (`m`), the stored speed is 0.42864, slowdown 0.41149, boost 0.47149, ... the stored speed converges to `0.06 / (1 - 0.96) = 1.5` while the cart moves 0.4 per tick; the align step (step 5) caps the stored speed at 2.0, a cap that only matters with powered rails or a rider push, never on a plain slope (12.3). A cart reaching an unpowered powered rail (`brake`): speed 1.5 becomes 0.75, 0.375, ... each tick (x 0.5) and stops below 0.03.
A cart stopped on a powered, powered-on `east_west` rail with a solid block to its west gets `vx = 0.02` and starts moving east.

### 12.5 Arrow piercing and knockback

A level-2 piercing crossbow arrow (launch speed 3.15, base damage 2.0, critical; the example assumes all hits happen on the launch tick, before air drag changes the speed, which falls by 0.99 per tick (7.2 step 9)) flies along a line through three zombies A, B, C and then reaches D in one flight. Per entity: `damage = ceil(3.15 x 2.0) = ceil(6.3) = 7`, crit adds `nextInt(7 / 2 + 2) = nextInt(5)` (0 to 4): 7 to 11. Hit A: ignore set size 0 < 3 add (size 1), damage; B: 1 < 3 add (2), damage; C: 2 < 3 add (3), damage; the arrow still lives (pierce > 0); D: size 3 >= 3: the arrow is **discarded with no damage**. With Punch giving `k = 1.0` (17 section 6.3 for the level mapping) against a zombie with knockback resistance 0 moving the arrow along +x: `dir = (1, 0, 0) x 1.0 x 0.6 x 1 = (0.6, 0, 0)`; `push(0.6, 0.1, 0)`. Against resistance 0.5: `dir = 0.3`, `push(0.3, 0.1, 0)`.
A shield-blocked arrow: with s = 0.2, `REVERSE` multiplies the velocity by `(-0.5 x 0.2)` = -0.1 on each axis, so an arrow of speed 3.0 leaves at 0.3 per tick in the opposite direction, its yaw turned by 170 to 190 degrees. It keeps flying (and falls under gravity) unless its squared speed is below 1e-7, in which case it is dropped or discarded (7.3 step 9).

### 12.6 Ghast fireball

Direction 1,0,0; `accelerationPower 0.1`. Velocity after ticks (applyInertia first, then the hit test uses the new velocity): tick 1: `(0.1 + 0.1) x 0.95 = 0.19`; tick 2: `(0.19 + 0.1) x 0.95 = 0.2755`; tick 3: `(0.2755 + 0.1) x 0.95 = 0.356725`; tick 4: `(0.356725 + 0.1) x 0.95 = 0.43388875`; tick 5: `(0.43388875 + 0.1) x 0.95 = 0.50719`; limit 1.9. Position after tick 3 relative to the launch point: 0.19 + 0.2755 + 0.356725 = 0.822 blocks.
In water: inertia 0.8: `v' = (v + 0.1) x 0.8`: limit 0.4.

### 12.7 Wind charge

Fired at speed 1.5 straight east from (0, 65, 0): constant velocity (1.5, 0, 0) (inertia 1, power 0), 10 ticks later at x = 15 (the first tick `applyInertia`: `(1.5, 0, 0) + normalize x 0 = 1.5`). Hitting the top face of a block at (15.3, 64, 3.2): the burst centre is `(15.3, 64.25, 3.2)`, radius 1.2, TRIGGER interaction. A cow in the burst takes knockback only (the 1.0 damage of a direct hit applies only when the charge hits the entity).

### 12.8 Camel seat

Adult camel, height of its standing dimensions 2.375, one passenger, not sitting, no transition: `h = 2.375 - 0.375 = 2.0`; `z = 0.5 x 1.0`; seat `(0, 2.0, 0.5)` rotated by -yaw. Two passengers: the first at z = 0.5, the second at z = -0.7, and an Animal in either seat adds 0.2 (0.7 and -0.5). Sitting (not in transition): `y = h' + 0.2` where `h'` uses the sitting dimensions. Baby camel (scale 0.6): `h = height - 0.09375`, `z` scaled by 0.6.

## 13. Validation

Checks an implementation can run against the text above.

| # | Check | Expected |
|---|---|---|
| V1 | Boat in `IN_WATER` with `buoyancy = 0.65` and `vy = 0` | `vy` stays 0 after one tick (12.1) |
| V2 | Boat held forward in water from rest, 1 tick | speed 0.04 along the heading; 100 ticks: 0.4 within 1e-4 |
| V3 | Boat `UNDER_WATER` for 60 ticks | passengers ejected at the 60th tick |
| V4 | Boat hurt with amounts summing to 4.1 (damage > 40) | destroyed; at 4.0 exactly not (`damage > 40` is strict) |
| V5 | Two passengers on a boat (a player first, a cow second) | seat z offsets 0.2 and -0.6 + 0.2 = -0.4 |
| V6 | Old minecart on a flat rail at stored speed 0.4, empty | position advances 0.4 per tick, stored speed x 0.96 per tick |
| V7 | Same with a rider | movement is 0.75 x the stored speed, stored x 0.997 |
| V8 | Cart at rest on `ascending_east` | `vx = -0.0078125` after the first tick's pull |
| V9 | Cart on a powered, unpowered powered rail at speed 0.5 | x 0.5 per tick, zero below 0.03 |
| V10 | Furnace minecart given fuel at 31000 ticks | not accepted (31000 + 3600 > 32000), item kept |
| V11 | TNT minecart falling 4 blocks | `explode(source, (4 / 10)^2)`; radius `4.0 + nextDouble x 1.5 x 0.4` |
| V12 | Piercing level 1 arrow through three mobs | damages the first two, discarded by the third hit attempt |
| V13 | Arrow knockback with `k = 1`, resistance 0 | `push(0.6 nx, 0.1, 0.6 nz)` |
| V14 | Fireball launched from rest with default power | velocities 0.19, 0.2755, 0.356725 over the first 3 ticks |
| V15 | Wind charge hits top face of a block | burst 0.25 above the hit point; the block is not destroyed |
| V16 | Lingering potion hit on a block | cloud radius 3.0, duration 600, wait 10, radius per tick -0.005 |
| V17 | Arrow stuck for 1200 ticks | discarded |
| V18 | Camel seat of a single adult passenger, standing | `(0, 2.0, 0.5)` before the yaw rotation |
| V19 | Splash potion at squared gap distance 4.0 (distance 2.0), 1800-tick effect, scale 1 | applied with duration 900 |
| V20 | Splash 600-tick effect at distance 3.9 | not applied (duration 15 ends within 20) |
| V21 | Hook farther than 32 blocks from its owner, or owner without a rod in either hand | hook discarded |

## 14. Open questions

Status key: items marked Closed were read; items marked Not read name what was searched or why they remain.

1. **`NewMinecartBehavior`** (not read): `stepAlongTrack` is described in 4.5 and the factor `Mth.SQRT_OF_TWO` is read there; `lerpSteps`, `getCurrentLerpStep`, `adjustToRails` and the client rotation lerps are readable in the same package (client-side presentation; runs only with the experimental pack). Vehicle interpolation handlers are item 18.
2. Closed: `DismountHelper` read (offsets, `isBlockFloorValid`, `canDismountTo`, `findCeilingFrom`; 4.6); the world's `getBlockFloorHeight` read, both forms (16.10.3).
3. **`Entity.move` collision, `EntitySelector.pushableBy`, `Entity.push`** and the server's move-vehicle validation belong to the entity framework and packet documents.
4. **Boat bubble-column triggers**: the block side (`BubbleColumnBlock` calling `onAboveBubbleColumn`) is block behaviour.
5. Closed: `Entity.getGravity()` read (3.1).
6. Closed: arrow bubble-column behaviour read (6.6, 7.5).
7. Closed: arrow pickup mode per shooter read (7.6); the touch range (player box inflated 1.0, 0.5, 1.0) is read (7.6).
8. Closed: effect constructor arguments (section 9).
9. Closed in part: the hopper pull and insert rules and the container comparator signal were read (4.6; `Mth.lerpDiscrete`: `floor(14 f) + 1` for a non-empty container). Not read: the hopper block's own tick, cooldown and push logic.
10. **Chest vehicle containers** (not read): `interactWithContainerVehicle`, loot generation on first open, `chestVehicleDestroyed` and `isChestVehicleStillValid` were seen only as call names (searched: `AbstractChestBoat`, `AbstractMinecartContainer`). Not read. The menu layout is GAP-19.
11. Closed: the boat dispenser (3.10) and the minecart dispenser (3.11) were read. Not read: other dispenser projectile behaviours (arrow dispensing sets pickup `ALLOWED`, 7.6).
12. **Spawner minecart** (not read): `MinecartSpawner` and its `BaseSpawner` delegation are readable in the same packages; schedule with the spawner block round.
13. Closed: up to 3 camel riders (section 5).
14. Closed in part: camel pose clock, travel and seat are read (section 5). Not read, readable: the base `AbstractHorse.travel` and `tickRidden` that the camel calls, `CamelAi`, `CamelPanic` and `RandomSitting`.
15. Closed: only `Entity` and `Breeze` override `deflection()`; the breeze's own deflection is read (6.3).
16. Thrown-item status.
    - Done: `FishingHook` (10.1), `AbstractThrownPotion` and `ThrownSplashPotion` (10.2), `LlamaSpit` (10.3), the lure-phase splash particle count (10.1: `2 + nextInt(2)`), and `Snowball`, `ThrownEgg`, `ThrownExperienceBottle` and the `ShulkerBullet` speed (10.4).
    - Not done: `FireworkRocketEntity` internals (constants seen in the class: 0.002297, 0.05, 1.5, 0.1, 0.5, 1.15, 0.04, life values 10/6/7, 3.0f) are those of 17 and remain "assumed correct" until they are decoded; the exact `potion_duration_scale` default; the blaze type test of `Snowball` (inferred, 10.4).
    - Not covered at all in this area and readable: `EvokerFangs` (11 only says it is not a projectile entity), `EyeOfEnder`, `SmallFireball` internals (section 9 says "not detailed here") and `ShulkerBullet` homing internals beyond the speed.
17. Closed by section 16: the `setInput` mapping and the tick in which it is applied (16.2), the Paddle Boat handler and the Player Input handler (16.3).
18. **Vehicle interpolation handlers**: closed by section 15 (the handlers of boats, the old minecart behaviour and every other type, the living-entity step counts, the stepped playback, head, body, walk and swing); only `NewMinecartBehavior.lerpSteps`/`adjustToRails` remain open (section 15, Open question 21).
19. Closed in part: the `SimpleExplosionDamageCalculator` meanings were read (section 8: field meanings, immune-block resistance 3600000.0, flying-player knockback 0). Not read: the explosion engine parameters for `TRIGGER` and `TNT` interactions; the engine is in 20 section 6 and later rounds.
20. Closed: armor stand, item frame, painting, display entities, interaction and marker, and the area effect cloud loop are covered by the part-9 file `44-residual-mob-questions-9-end-bosses-decorations.md` (its header Covers row confirmed by reading it).

Items 21 to 30 are in 15.10. Items of section 16:

31. **The movement flags of a rider** (16.2, 16.3): the on-ground and horizontal-collision flags a riding player reports in Move Player Rot are whatever its own, discarded movement step left. Their value in a boat was not traced (it needs the collision of the rider's box with the boat and the blocks under it). The server does not read them for a passenger (read), so an implementation may send false for both (inferred).
32. **Scale of the player's vehicle attachment** (16.2): `(0, 0.6, 0)` is the value at scale 1.0. How the scale attribute changes the attachment (`EntityDimensions.scale`) was not read.
33. **Who receives the tracker's Set Passengers** (16.1, 16.4): `ServerEntity.sendChanges` sends it to "the tracking players" through its synchronizer; whether that includes the riding player itself (who also gets the packet directly) was not read (the synchronizer's implementation). The client handler gives the same result for a repeated packet, except that the overlay text is shown only when the player was not riding the vehicle before.
34. **Fallback dismount search and underwater dismount** (16.4): `Level.findFreePosition` (used when the vehicle is removed or stands in a portal block) was not read; the server-side rule that makes a living rider leave a vehicle that "dismounts under water" (`LivingEntity.baseTick`, `Entity.dismountsUnderwater`) was seen and not expanded.
35. **Camera and small flags of a rider** (16.2, 16.7): the minecart branch of `Camera.alignWithEntity`, the readers of the local player's hands-busy flag, and the looping riding sounds of minecarts, the happy ghast and the nautilus (`RidingMinecartSoundInstance`, `RidingEntitySoundInstance`) were not read.

Items of section 16.10:

36. **Scale of the pose boxes** (16.10.5): the boxes are the pose dimensions times the entity's scale (`getScale`), and for a generic living entity also times its age scale. `EntityDimensions.scale` and the two scale getters were not read (the same gap as item 32); the sizes in 16.10.5 are those at scale 1.0.
37. **Entity-dependent block collisions** (16.10.2 step 6): the pose test asks for the block collision shapes with the passenger as the collision context (`CollisionContext.of(entity)`), while the floor height uses the context-free collision shape. Which blocks answer differently for a context (and how) was not read; for ordinary blocks the two are the same (inferred).
38. **The top of an empty shape** (16.10.3): what `VoxelShape.max` returns for an empty shape was not read. The result of the floor rule does not depend on it as long as it is below 1 or not a number (inferred from the comparison read), so 16.10.3 gives "no floor".
39. **Rotation after the dismount teleport** (16.4 step 6): not re-read in the 16.10 round; 16.4 stands as written.
40. **Block shapes used as examples** (16.10.3, 16.10.7, 16.10.8): the collision shapes of the full block, the slabs and the collision-free blocks were not read in the 16.10 round; the rows apply the read rule to a shape top of 1 or 0.5. V37 also assumes that a box whose bottom face only touches the top of a shape does not intersect it (inferred; the shape intersection test of `getBlockCollisions` was not read).
41. **Fluid state of a waterlogged cell** (16.10.2 step 3, V38): read: the tag `water` holds `water` and `flowing_water`; a slab's fluid state is source water when its `waterlogged` property is true (`SlabBlock.getFluidState`); the world asks the chunk for the fluid state of a cell (`Level.getFluidState`). Not read: the chunk's getter and the caching of a block state's fluid state (that the cell's fluid state is the one its block gives), and the same method of the other waterloggable blocks.

## 15. Client-side smoothing of entity movement: interpolation handlers, head, body, walk and swing

This section answers item 18 of section 14 (all but the experimental minecart behaviour, Open question 21) and 44-x2 item 14. Read in the artifact: `InterpolationHandler`, `AbstractInterpolationHandler`, `LinearInterpolationHandler`, `SteppedInterpolationHandler` and its inner `InterpolationData` and `Step`, `PositionPath`, `PositionStep`, `Entity.commonTick`, `moveOrInterpolateTo`, `snapTo`, `setRot`, `LivingEntity.tick`, `aiStep`, `tickHeadTurn`, `lerpHeadTo`, `lerpHeadRotationStep`, `baseTick`, the swing state, `WalkAnimationState` and its callers, `ClientPacketListener` (`handleMoveEntity`, `handleEntityPositionSync`, `handleTeleportEntity`, `handleRotateMob`, `setValuesFromPositionPacket`), `ClientLevel.tickNonPassenger` and `getRelativeTickSpeed`, `RemotePlayer`, `LivingEntityRenderer.extractRenderState` and `solveBodyRot`, `Mth.rotLerp` and `wrapDegrees`, `AbstractArrow`, `AbstractMinecart` with `OldMinecartBehavior` and `MinecartBehavior`, `Entity.isLocalInstanceAuthoritative` with `Player` and `LocalPlayer`, `PositionAndRotation`, `Player.getMaxHeadRotationRelativeToBody`, and the `EntityTypes` static initialiser. The wire forms of the packets are in 05a (Move Entity Pos, Pos Rot, Rot, Entity Position Sync with `PositionPath`, `VecDelta`) and 05b (Rotate Head, Teleport Entity); this section says what the client does with them. Everything here is client presentation: the server never runs it (a server-side handler is a no-op, or for living entities a tracker that only records, `SteppedInterpolationTracker`).

Notation: `lerp(t, a, b)` = a + t (b - a) (float); `rotLerp(t, a, b)` = a + t x `wrapDegrees`(b - a), where `wrapDegrees`(x) is x remainder 360 (the remainder keeps the sign of x, `fmod`), then minus 360 when the result is at least 180, plus 360 when it is below -180, so the rotation goes the short way round. Vec3 lerp is per component with a double t. A "client tick" runs at 20 Hz.

### 15.1 Which entity uses which handler

`Entity.createInterpolationHandler` is called once when the entity is constructed. Default `InterpolationHandler.NO_OP`: it never interpolates and reports "not handled", so the movement code falls back to snapping (15.2). Overrides:

| Entity | Handler | Steps |
|---|---|---|
| every `LivingEntity` (mobs, players, armour stands, the remote player) | Stepped (15.5), client side only | the entity type's `updateInterval` (15.1.1): 3 unless the table says otherwise |
| `AbstractBoat` (all boats, rafts, chest variants) | Linear (15.4) | 3 (explicit) |
| `AbstractMinecart` | when `useExperimentalMovement` of the level is true (4.3: only with the experimental pack): NO_OP (the new behaviour does its own smoothing, Open question 21); otherwise Linear (the standard world type) | 3 (the Linear default) |
| `ExperienceOrb`, `FishingHook` | Linear | 3 (the Linear default) |
| `Display` (block, item and text display) | Linear | 0 at creation, then set to the display's `teleport_duration` (44-9 section 6.2.1); 0 means snap |
| `Shulker` | NO_OP (`Shulker.createInterpolationHandler` returns the no-op handler; why was not read) | |
| everything else (arrows, items, falling blocks, fireballs, thrown projectiles, tnt, frames, paintings, lightning, area effect clouds, end crystals, the leash knot, evoker fangs, the eye of ender, the cushion) | NO_OP: the received position and rotation are applied at once with `setPos` and `setRot` | |

(The living-entity rule has no exceptions: `Shulker` is the only living entity that overrides it, and only to NO_OP.)

#### 15.1.1 The `updateInterval` table

`EntityType.Builder` starts with `updateInterval` 3; `noUpdateInterval()` sets 2147483647 (the value means "no update interval", `EntityType.hasUpdateInterval()` is false for it). The values below were extracted from every builder call of the `EntityTypes` static initialiser (161 types: 3 + 4 + 123 + 1 + 1 + 15 + 6 + 8). Doc 21 section 2 lists the same column per type.

| Interval | Types |
|---|---|
| 1 | `block_display`, `item_display`, `text_display` |
| 2 | `allay`, `evoker_fangs`, `mannequin`, `player` |
| 3 (default, 123 types) | every type not named in another row: all other mobs, `armor_stand`, all boats and minecarts, `interaction`, `marker` and the rest |
| 4 | `eye_of_ender` |
| 5 | `fishing_bobber` |
| 10 | `breeze_wind_charge`, `dragon_fireball`, `egg`, `ender_pearl`, `experience_bottle`, `fireball`, `firework_rocket`, `lingering_potion`, `llama_spit`, `small_fireball`, `snowball`, `splash_potion`, `tnt`, `wind_charge`, `wither_skull` |
| 20 | `arrow`, `experience_orb`, `falling_block`, `item`, `spectral_arrow`, `trident` |
| none (2147483647) | `area_effect_cloud`, `cushion`, `end_crystal`, `glow_item_frame`, `item_frame`, `leash_knot`, `lightning_bolt`, `painting` |

The same value is the server's tracking update interval of the type (18 section 9.2); on the client it matters here only for the living entities, whose step count follows it. Among the living entity types only `allay`, `mannequin` and `player` differ from 3 (they use 2); no living type has another value.

### 15.2 How movement packets reach the handler

All of these run on the client main thread before the entity ticks of the same client tick (15.3). Every row ignores a packet for an unknown entity id except Teleport Entity, which has one special case (below).

| Packet | Effect |
|---|---|
| Move Entity Pos (`handleMoveEntity`) | The VecDelta is decoded to a `PositionPath` against the entity's position codec (05a: the base is the last known position; the codec base is then set to the path's end position). If the entity is **locally authoritative** (`Entity.isLocalInstanceAuthoritative`; on the client: the entity has a controlling passenger and that passenger is locally authoritative, and for a `Player` that means `isLocalPlayer()`, true only for the local player: so the local player and any vehicle it controls) only the codec base is updated and nothing moves (not even the rotation, and the on-ground flag is not stored). Otherwise `moveOrInterpolateTo(path)` with the rotation flag **false** (rotation target = the base rotation, 15.3). The on-ground flag is stored after. |
| Move Entity Pos Rot | same, with the packet's yaw and pitch and the rotation flag true. |
| Move Entity Rot | `moveOrInterpolateTo(yRot, xRot)`: no path (the position target is the current base position), rotation flag true. |
| Entity Position Sync | The codec base is set to the path's end position. If the entity is locally authoritative, stop. Otherwise, with `d2` = squared distance from the entity's current position to the end position: if the entity is a ticking entity of the level and `d2` is at most 4096 (64 blocks) then `moveOrInterpolateTo(path, yRot, xRot)` (rotation flag true), else `snapTo(end, yRot, xRot)` (immediate, old position and rotation set equal). Afterwards: if the entity is not interpolating and the local player is an indirect passenger of it, the rider is repositioned and the local player's old position and rotation are reset; the on-ground flag is stored. |
| Teleport Entity | The absolute values are computed from the packet and its relative flags (05b). `interpolate` = the entity is a ticking entity, or it is not locally authoritative, or any of the X, Y, Z relative flags is set. When `interpolate` is true and the distance squared from the current position to the new one is at most 4096: `moveOrInterpolateTo(newPos, yRot, xRot)` and the delta movement is set. Otherwise the position, delta movement, yaw and pitch are set at once and the old position and rotation are set to the new absolute values adjusted by the same relative flags (so the next frame does not interpolate between old and new). The on-ground flag is stored. After a Teleport that was **not** interpolated (the second branch above), if the local player is an indirect passenger of the teleported entity, the rider is repositioned (`positionRider`) and the local player's old position and rotation are reset to its present ones; and when that entity is also locally authoritative the client sends a Move Vehicle packet (05c) with the entity's new position and rotation. (Entity Position Sync does the same repositioning when the entity is not interpolating, but never sends Move Vehicle.) **Unknown id:** when the id is not a known entity but equals the id of the vehicle the local player was riding when that entity was removed (the client remembers the id when Remove Entities removes an entity that carries the local player as a direct or indirect passenger; it forgets it when an Add Entity with that id arrives or when Set Passengers puts the local player on an entity), the teleport is applied to the **local player** instead, non-interpolated and with the same relative flags (no rider repositioning, no Move Vehicle). Any other unknown id is ignored. |
| Rotate Head | `lerpHeadTo(yHeadRot, 3)` (15.6). The step count is the constant 3 for every entity type, not the type's interval. |
| Set Entity Motion | `lerpMotion(velocity)`. `Entity`: stores the delta movement. `RemotePlayer`: blends it (15.6.2). `AbstractArrow`: stores it, then always sets its `life` counter to 0 (7.1) and, when the arrow is in the ground and the new velocity is not the zero vector (squared length above 0), clears the in-ground flag so it flies again. `AbstractMinecart`: delegates to its behaviour: the new behaviour (`NewMinecartBehavior`) overrides neither `lerpMotion` nor `onInterpolationStart` and so uses the versions of its abstract base class `MinecartBehavior`: `lerpMotion` stores the delta movement and `onInterpolationStart` is empty; the old behaviour (`OldMinecartBehavior`, the default) overrides both: it stores the velocity as its `targetDeltaMovement` **and** sets the delta movement now; the old behaviour also re-applies `targetDeltaMovement` as the delta movement every time the minecart's handler starts a new interpolation (the `onInterpolationStart` hook of 15.3, so the last received motion, initially zero, is the minecart's delta movement after every position packet that starts an interpolation), and `AbstractMinecart.recreateFromPacket` (Add Entity) calls the behaviour's `lerpMotion` with the entity's delta movement at that point. |

`Entity.moveOrInterpolateTo(path, yRot, xRot, rotationFlag)`: the handler's `interpolateTo` is tried first; if it returns "handled" (every real handler returns true) nothing else happens. A NO_OP handler returns "not handled": then the position is set to the path's end position (when there is a path) and, when the rotation flag is true, `setRot(yRot, xRot)` is applied (yaw remainder 360, pitch remainder 360 clamped to [-90, 90]). Without a flag the rotation is untouched.

### 15.3 What every real handler does (`AbstractInterpolationHandler`)

State: the step count `interpolationSteps`, a "last position and rotation" (the entity's state after the previous handler tick) and an interpolation target (the end position and rotation of the last request).

**`interpolateTo(path, yRot, xRot, rotationFlag)`** (from 15.2): the base is the current target when an interpolation is active, otherwise the entity's present position and rotation. A missing path means "the base position". The rotation is the given one when the flag is true, otherwise the base's. Then:
1. If the step count is 0: the entity snaps (`snapTo`, which also resets the old position) and any interpolation is cancelled.
2. If an interpolation is active and the new end position and rotation equal the active target exactly: nothing (no restart).
3. Otherwise the handler starts a new interpolation (15.4 or 15.5), records the entity's state as "last", and calls the entity's `onInterpolationStart` hook (empty in the base class; only `AbstractMinecart` overrides it, delegating to its behaviour: the old behaviour sets the delta movement to its stored `targetDeltaMovement`, see 15.2 Set Entity Motion; the new behaviour, `NewMinecartBehavior`, inherits the empty hook of its base class `MinecartBehavior` and does nothing).

**Per client tick** (`Entity.commonTick`, called by `ClientLevel.tickNonPassenger` before the entity's own `tick`, and by `tickPassenger` for riders before `rideTick`): 1. `invulnerableTime` is decremented if positive; 2. `setOldPosAndRot` stores the current position and rotation as the previous-tick values (`xo`, `yo`, `zo`, `yRotO`, `xRotO`: the values the renderer lerps from, 12 section 7); 3. the handler's `interpolate()` runs; 4. `tickCount` increases. So the interpolated position of this tick is the new current position and the position before it is the previous-tick value.

`interpolate()`: if no interpolation is active, any leftover is cancelled and nothing happens. Otherwise: (a) the **external movement since the last handler tick** is added to the target: `D` = the entity's present position minus the stored last position; when |D|^2 is greater than 9.999999747378752E-6 (the float 1e-5 widened) and the box of the entity placed at (target + D) has no collision with the level (`Level.noCollision`), the target (and for the stepped handler every queued step and the "last step" point) is moved by `D`; independently the rotation difference (entity yaw minus stored last yaw, entity pitch minus stored last pitch) is added to the target and every queued step. This lets code that moves the entity during the tick (for example riding, pushing) shift the whole path instead of being undone. (b) The handler performs its own step (15.4, 15.5). (c) The entity's resulting position and rotation are stored as the new "last".

`applyPredictedMovement(delta)` (used when the client predicts a movement of an interpolating entity): the same collision-guarded shift of the target by `delta`, and the same delta is added to the stored last position so the next tick does not add it twice.

### 15.4 The Linear handler (boats, rafts, minecarts of the old behaviour, experience orbs, fishing hooks, displays)

State: the target and `remainingSteps`. A new request overwrites the target with the request's end position and rotation and sets `remainingSteps` to the step count (a restart from wherever the entity is now; there is no queue). Each tick while `remainingSteps` is positive: `f` = 1 / `remainingSteps`; the position becomes the entity's current position lerped towards the target with the double `f`; the yaw becomes `rotLerp(f, current yaw, target yaw)` and the pitch `lerp(f, current pitch, target pitch)` (both computed in double and narrowed to float); `setPos` and `setRot` are applied; `remainingSteps` decreases by 1. With 3 steps the entity covers 1/3, then 1/2 of what is left, then all of it: three equal thirds of the original segment when no new request arrives. The interpolation is active while `remainingSteps` is above 0.

Worked example (boat, 3 steps): entity at x = 0, request x = 3 (yaw unchanged). Tick 1: f = 1/3, x = 1. Tick 2: f = 1/2, x = 1 + (3 - 1)/2 = 2. Tick 3: f = 1, x = 3 (exact); no interpolation is left. A request of x = 6 arriving at the start of tick 2 (after tick 1 left the entity at x = 1) makes tick 2 move 1/3 of the way from x = 1 to 6 (x = 2.667), tick 3 1/2 of the rest (x = 4.333), tick 4 all of it (x = 6): the target changed, the step count restarted at 3.

### 15.5 The Stepped handler (every living entity)

State of the `InterpolationData` (a position and rotation, the target, plus): a queue `remainingSteps` of `Step` = (position, yaw, pitch, `tickOffset`); `lastStepPosRot` = the position and rotation where the current segment starts; `currentStepTicks` (float) = how far into the current segment the playback is; `remainingTicks` (float) = the sum of the tick offsets still queued minus the playback consumed; `interpolationSpeed` (float, initial 1). `interpolationSteps` is the type's update interval (15.1.1).

**Starting** (a request with end position `E`, yaw `y`, pitch `p`): if no interpolation is active, `lastStepPosRot` is set to the entity's present position and rotation and `currentStepTicks` to **1** (not 0: the first handler tick after the request already plays one tick of the first segment). The "previous target" in this paragraph and the next is the `InterpolationData` target itself, **stale state**, not the entity's current pose: it starts at position (0, 0, 0), yaw 0, pitch 0, it is overwritten only at the end of each start (with that request's end position, yaw and pitch), and neither the end of an interpolation nor `cancel()` clears it (a `cancel()` empties the queue and resets `remainingTicks` and the speed only), and a `snapTo` or any other code that moves the entity leaves it alone. The comparisons are exact (`Vec3.equals`: every component compared as a double with `Double.compare`, so -0.0 differs from 0.0; yaw and pitch compared as floats with `==`). If `E` equals the previous target's position exactly, one step (E, y, p, `interpolationSteps`) is queued (whatever the path type). Otherwise `addSteps`:
- a LINEAR path queues one step (E, y, p) of `interpolationSteps` ticks;
- a STEPPED path (a list of (position, `tickOffset`) entries, 05a): if `y` and `p` equal the previous target's yaw and pitch exactly, each entry is queued with its own position, the unchanged rotation and its own offset; otherwise the rotation change is spread over the entries by the cumulative share of the offsets: with `T` = the sum of all offsets and `c_i` = the sum of the offsets up to and including entry i, entry i gets yaw `rotLerp(c_i / T, previous target yaw, y)` and pitch `lerp(c_i / T, previous target pitch, p)` (the previous target's rotation, which for the first request after the entity's creation is yaw 0 and pitch 0, not the entity's current one), position and offset as in the packet.
Each queued step adds its offset to `remainingTicks`. The target is then set to (E, y, p). A request made while an interpolation is active appends to the queue and keeps playing from where it is: the entity does not jump to a new segment, it finishes the earlier segment first.

**One handler tick** (`doInterpolate`), in this order:
1. *Position for this tick*: while the queue is not empty, look at its first step with offset `o`: if `currentStepTicks` is below `o`, the result is the lerp with `f` = `currentStepTicks` / `o` (float) from `lastStepPosRot` to that step: position lerped (double `f`), yaw `rotLerp`, pitch `lerp`; stop. Otherwise the step is complete: `currentStepTicks` decreases by `o`, `lastStepPosRot` becomes that step, the step is removed, and the loop continues with the next one. If the queue runs out, the result is the target itself (exact end position and rotation). The result is applied with `setPos` and `setRot`.
2. *Advance the playback* by `advance(relativeTickSpeed, interpolationSteps)`: `relativeTickSpeed` is `ClientLevel.getRelativeTickSpeed()`, = tick rate / 20 when the level's tick rate is above 20, else 1 (so 1 at the default 20 TPS). With `S` = `interpolationSteps`: the catch-up ratio `r` = max(`remainingTicks` / `S`, 1); `interpolationSpeed` = lerp(1 / `S`, `interpolationSpeed`, `r`); the amount `a` = `relativeTickSpeed` x `interpolationSpeed`; if `a` is below `remainingTicks` it is used, otherwise `remainingTicks` is used and `interpolationSpeed` is reset to 1. Then `currentStepTicks` += used and `remainingTicks` -= used. So when more than `S` ticks of path are queued the playback speeds up gradually (the speed approaches the ratio by a third of the gap per tick for `S` = 3) and relaxes back to 1; with at most `S` queued it plays at exactly 1 step per tick.
The interpolation is active while the queue is not empty. A `cancel()` empties the queue, sets `remainingTicks` to 0 and the speed to 1.

Worked examples (default `S` = 3, relative tick speed 1, entity at (0, 64, 0) yaw 0, no external movement; the first number is the tick after the packet):
- *One linear packet*, end (0.3, 64, 0), yaw 90. The start sets `currentStepTicks` = 1 and queues (end, yaw 90, offset 3), `remainingTicks` = 3. Tick 1: f = 1/3, position x 0.1, yaw 30; playback now 2 of 3 and `remainingTicks` 2. Tick 2: f = 2/3, x 0.2, yaw 60. Tick 3: `currentStepTicks` 3 is not below 3, the step completes, the queue is empty and the target is applied exactly: x 0.3, yaw 90. The same three equal thirds as 15.4.
- *Stepped path*: steps A = ((1, 64, 0), offset 1) and B = ((1, 64, 2), offset 2), yaw 90 (previous target yaw 0), pitch unchanged. `T` = 3, A's yaw = `rotLerp(1/3, 0, 90)` = 30, B's yaw = 90; `currentStepTicks` = 1, `remainingTicks` = 3. Tick 1: A (offset 1) is complete at once (1 is not below 1): `currentStepTicks` 0, last = A; B: f = 0, position (1, 64, 0), yaw 30. Tick 2: `currentStepTicks` 1, f = 1/2: position (1, 64, 1), yaw `rotLerp(1/2, 30, 90)` = 60. Tick 3: `currentStepTicks` 2 equals B's offset, complete, target exact: (1, 64, 2), yaw 90. A path of total offset 3 therefore ends exactly 3 ticks after the packet.
- *Two linear packets* (end x = 3, then x = 6 arriving at the start of tick 2 while the first is playing), x only: positions after ticks 1, 2, 3, 4, 5, 6 = 1.0, 2.0, 3.2222, 4.4568, 5.6132, 6.0. At the second packet the queue holds segments (0 to 3, offset 3) and (3 to 6, offset 3) with `remainingTicks` = 5, so `r` = 5/3, the speed becomes 1 + (5/3 - 1)/3 = 1.2222 and the entity runs slightly ahead of one step per tick (3.2222 at tick 3 instead of 3.0); it still arrives at tick 6.

### 15.6 Head yaw, and the remote player's motion

**15.6.1 Head turn.** `Entity.lerpHeadTo(yaw, steps)` does nothing for an entity that is not living (`setYHeadRot` of `Entity` is empty). `LivingEntity.lerpHeadTo` stores the target yaw (as a double, `lerpYHeadRot`) and `lerpHeadSteps` = the given steps (always 3 from 15.2). In `LivingEntity.aiStep` (and first thing in `RemotePlayer.aiStep`), each tick while `lerpHeadSteps` is above 0: `yHeadRot` = `rotLerp(1 / lerpHeadSteps, yHeadRot, lerpYHeadRot)` (double arithmetic, narrowed to float), then `lerpHeadSteps` decreases by 1. With 3 steps the head covers 1/3, then 1/2, then all of the remaining way: three equal thirds, taking the short way round. A new Rotate Head packet restarts from the present `yHeadRot` with 3 steps. Example: head yaw 0, packet 90: yaw after the three ticks = 30, 60, 90; a packet of 350 from yaw 0 goes the short way (wrapped difference -10): -3.33, -6.67, -10 (the stored value is not normalised to 0..360 by this step).
The previous-tick values used by the renderer: `LivingEntity.baseTick` ends with `yHeadRotO` = `yHeadRot` and `yBodyRotO` = `yBodyRot` (before `aiStep` changes them in the same tick), so the render lerp (15.7) runs between the head yaw before and after this tick's step. A freshly spawned living entity has `yHeadRot` and `yBodyRot` set to the spawn packet's head yaw (`recreateFromPacket`) and their old values equal.

**15.6.2 Remote player motion** (`RemotePlayer`). Set Entity Motion stores the velocity in `lerpDeltaMovement` and sets `lerpDeltaMovementSteps` = the type's update interval + 1 (that is 3 for the player: interval 2) when the type has an update interval, else 1. In `aiStep`, after the head step, while the step count is above 0 the delta movement gets `(lerpDeltaMovement - deltaMovement) / steps` added per axis and the count decreases by 1 (so over 3 ticks the delta movement reaches the packet's value exactly: a third, then half of the rest, then all). `LivingEntity.aiStep` of other entities, when the entity is neither interpolating nor able to simulate its own movement, multiplies the delta movement by 0.98 per tick.

### 15.7 Body yaw (`LivingEntity.tick`, `tickHeadTurn`) and the yaw values the renderer receives

After `aiStep` each tick (client and server alike) `LivingEntity.tick` turns the body towards the walking direction. With `dx`, `dz` = current position minus the previous-tick position (`xo`, `zo`, i.e. this tick's interpolated displacement on a client) and `m` = (float)(`dx`^2 + `dz`^2):
1. The target body yaw `B` starts as the present `yBodyRot`.
2. If `m` is greater than 0.0025000002 (displacement above 0.05 block per tick): `h` = `atan2`(`dz`, `dx`) x 57.295776 - 90 degrees; with `g` = |`wrapDegrees`(`yRot`) - `h`|: when 95 < `g` < 265 the entity is walking backwards and `B` = `h` - 180, otherwise `B` = `h`.
3. If the swing animation value (15.9) is above 0, `B` = `yRot` (the body faces the look direction while swinging).
4. `tickHeadTurn(B)`. **This step is the rule of `LivingEntity` only (players, the mannequin). Every `Mob` replaces it by its body rotation control and discards `B`, and the armour stand replaces it too: 15.11.1 and 15.11.2.** The `LivingEntity` rule: `d` = `wrapDegrees`(`B` - `yBodyRot`); `yBodyRot` += 0.3 `d`; then `e` = `wrapDegrees`(`yRot` - `yBodyRot`) and `lim` = `getMaxHeadRotationRelativeToBody()` (50.0 for `LivingEntity`; a `Player` that is blocking with a shield uses 15.0: Open question 23); if |`e`| > `lim` then `yBodyRot` += `e` - sign(`e`) x `lim`.
5. Range fix-up: for each of `yRotO`/`yRot`, `yBodyRotO`/`yBodyRot`, `xRotO`/`xRot`, `yHeadRotO`/`yHeadRot` the previous value is moved by +-360 until current minus previous lies in [-180, 180), so the render lerp takes the short way round.

The renderer's per-frame values (`LivingEntityRenderer.extractRenderState`, partial tick `t`): head yaw `H` = `rotLerp`(`t`, `yHeadRotO`, `yHeadRot`); body yaw: when the entity rides a **living** vehicle, with `V` = `rotLerp`(`t`, vehicle `yBodyRotO`, vehicle `yBodyRot`): `c` = clamp(`wrapDegrees`(`H` - `V`), -85, 85), body = `H` - `c`, and when |`c`| > 50 body += 0.2 `c`; otherwise body = `rotLerp`(`t`, `yBodyRotO`, `yBodyRot`). The state's head yaw relative to the body = `wrapDegrees`(`H` - body); pitch = `lerp`(`t`, `xRotO`, `xRot`) (`getXRot(t)`); both are multiplied by -1 for an upside-down entity (name rule of 34-1). `walkAnimationPos`/`walkAnimationSpeed` come from 15.8 (zero when the entity is a passenger or dead).

### 15.8 Walk animation (`WalkAnimationState`, limb swing)

State: `speedOld`, `speed`, `position` (accumulated), `positionScale` (initial 1). Each client tick, at the end of `LivingEntity.aiStep` (and in `RemotePlayer.tick`), `calculateEntityAnimation(includeY)`: `v` = the length of (`x - xo`, (`y - yo` when `includeY`, else 0), `z - zo`) as a float; if the entity is a passenger or not alive the state is `stop()`ed (all three to 0), otherwise `updateWalkAnimation(v)` runs. `includeY` is `omnidirectionalAirMover()`: false for `Entity`, true for `Bee` and `Parrot`, and for `SulfurCube` while it has a body item; the remote player passes false. `WalkAnimationState.update(target, factor, scale)`: `speedOld` = `speed`; `speed` += (`target` - `speed`) x `factor`; `position` += `speed`; `positionScale` = `scale`.

The base `updateWalkAnimation(v)`: target = min(4 `v`, 1), factor 0.4, scale 3 for a baby and 1 otherwise. Overrides: **Camel**: target = min(6 `v`, 1) when the pose is standing and the dash animation has not started, else 0; factor 0.2; scale 3 baby / 1 adult. **Frog**: target 0 while the jump animation state is started, else min(25 `v`, 1); factor 0.4; scale 3 baby / 1. **Creaking**: target = min(25 `v`, 3.0); factor 0.4; scale 1.

Reading it with partial tick `t` (what the renderer passes to the model as `walkAnimationPos` and `walkAnimationSpeed`): speed(`t`) = min(`lerp`(`t`, `speedOld`, `speed`), 1); position(`t`) = (`position` - `speed` x (1 - `t`)) x `positionScale`. (`position()` without argument = `position` x `positionScale`; `isMoving` = `speed` > 1.0E-5.) So the swing phase advances by `speed` per tick and the partial-tick value subtracts the part of the last tick's advance not yet shown. Worked example: a zombie walking 0.1 block per tick from rest: tick 1: `v` 0.1, target 0.4, `speed` = 0 + 0.4 x 0.4 = 0.16, `position` 0.16. Tick 2: `speed` = 0.16 + (0.4 - 0.16) 0.4 = 0.256, `position` 0.416. At t = 0.5 after tick 2: speed = lerp(0.5, 0.16, 0.256) = 0.208, position = 0.416 - 0.256 x 0.5 = 0.288. A baby with the same movement has the same `speed` and a `position` scale of 3: `position()` after tick 2 is 0.416 x 3 = 1.248, and the partial-tick value at t = 0.5 is 0.288 x 3 = 0.864.

### 15.9 Swing animation (`LivingEntity$SwingState`)

State: the current swing (hand, animation, duration in ticks, or none), `ticks`, `oldAnimation`, `animation`. The duration modifiers and the swing types are in 12 section 6.4.
- **Start** (`startIfAble`): a swing starts unless one is running and `ticks` is above 0 and at most half the duration (integer division of the duration by 2): so a new swing is accepted when none is running, when the running one is past half its duration, or when `ticks` is 0. Starting sets `ticks` to 0; when the new swing description (hand, swing animation and `durationTicks` together) is not equal to the previous one, or when no swing was running (there is no previous description), `oldAnimation` and `animation` are also reset to 0; a restart with an identical description keeps them.
- **Each tick** (`SwingState.tick`, once per entity tick): `oldAnimation` = `animation`; if a swing is running: when the duration is positive `animation` = min(`ticks` / duration, 1); then `ticks` increases by 1 and, if the value of `ticks` **before** that increment was greater than the duration, the swing ends (swing cleared, `animation` = 0); if no swing is running `animation` = 0.
- **Value for drawing** (`getSwingAnimation(t)`): `lerp`(`t`, `oldAnimation`, `animation`) when `animation` is at least `oldAnimation`; when it is smaller (the end of a swing: the value dropped to 0) `lerp`(`t`, `oldAnimation`, `animation` + 1).
- `isSwinging` = a swing is running; `LivingEntity.tick` step 3 of 15.7 reads `animation` > 0.

Worked example (default 6-tick swing, started between ticks): `animation` after ticks 1 to 8 = 0, 1/6, 2/6, 3/6, 4/6, 5/6, 1, then the end (0) at tick 8 (at tick 7 `ticks` before the increment is 6, not greater than 6, so the swing continues one more tick showing 1; at tick 8 it is 7, greater than 6, so it ends). The drawn value at t = 0.5 between tick 3 (2/6) and tick 4 (3/6) is 0.4167; at the end, between tick 7 (animation 1) and tick 8 (0), the drawn value is `lerp`(t, 1, 0 + 1) = 1 for every t.

### 15.10 Open questions of this section

(Items 25 to 30 belong to 15.11, which follows this list.)

21. **The new minecart behaviour**: with `useExperimentalMovement` true the minecart has no handler of its own and `NewMinecartBehavior` smooths the movement itself (the Move Minecart Along Track packet fills its `lerpSteps` list; 05a `MinecartStep`): the playback of those steps, `adjustToRails` and the client rotation lerps were not read. Which levels use the experimental movement is in 4.3 (the standard world type runs the old behaviour, hence the Linear handler).
22. **Closed.** `Entity.isLocalInstanceAuthoritative` is final: on the client it is `isLocalClientAuthoritative`, which is true when the entity has a controlling passenger and that passenger is itself locally authoritative; on a server it is the negation of `isClientAuthoritative` (true when the controlling passenger is client authoritative: `Player` always is). `Player` overrides the client test to `isLocalPlayer()` (false for `Player`, true for `LocalPlayer`; remote players are not), so on a client only the local player and a vehicle it controls (directly or through the chain of controlling passengers) are locally authoritative. `PositionAndRotation.is` (the "same target, no restart" test of 15.3) compares yaw and pitch as floats with `==` and the position with `Vec3.equals` (exact, per double component, `Double.compare`). Still not read: the single other `cancel()` call site in `ClientPacketListener`.
23. **Closed in part.** `getMaxHeadRotationRelativeToBody` is overridden only by `Player`: 15.0 while the player is blocking, otherwise the inherited 50.0 (`LivingEntity`, read). Blocking = using an item with the `blocks_attacks` data component, for at least that component's `blockDelayTicks` of use (`LivingEntity.getItemBlockingWith`). The mob part is **closed by 15.11**: a mob's `yBodyRot` is set on each side by its body rotation control (15.11.2), which replaces 15.7 step 4; the client receives the head yaw by Rotate Head and the entity yaw by the movement packets, and never the body yaw (15.11.5).
24. **`LivingEntityRenderer`** values other than the yaw, pitch, walk and swing ones of 15.7 to 15.9 (death time, shaking, red overlay) are not covered here.
25. **Special look controls** (15.11.4): the wanted yaw and pitch computation of the shulker's look control (it uses the attach face), and the part of the happy ghast's look control that runs when it is not on its still timeout (it sets `yRot` from the look target or calls `Ghast.faceMovementDirection`), were seen but not expanded. `SmoothSwimmingLookControl` was not re-read in this round (18 section 4.4 has it).
26. **Other writers of `yBodyRot`** (the list in 15.11.1: swimming and flying move controls, ridden mobs, squid, ender dragon, endermite, silverfish, ghast, `EntityType.create`, mob conversion): found by a scan for writes of the field, not read. For a mob in that list the body yaw may be overwritten before or after the rule of 15.11.2 in the same tick; the order per mob was not traced.
27. **`Mob.clampHeadRotationToBody`** (a public helper that pulls the head yaw to within `getMaxHeadYRot()` of the body yaw): read, but its callers were not traced (none is in `Mob`, `LivingEntity` or the look control). Likewise not traced (15.11.2, "Teleports and snaps"): which server actions relocate a mob through `Entity.teleportSetPosition`, which through `Entity.snapTo`, and which by a plain position set that leaves the previous-tick position alone (and so counts as movement in the body rule).
28. **The yaw values of a newly created mob**: closed for the common paths by 15.11.8 (natural and chunk-generation spawn, `EntityType.create` and `spawn`, spawn egg, breeding, summon, load from disk, spawner block, single-entity conversion). Still not traced: the per-mob overrides of `finalizeSpawn` (a scan for head-yaw writes found one only in `Shulker.finalizeSpawn`, not read; writes of `yRot` there were not scanned), the other callers of `EntityType.spawn` and of the plain `EntityType.create(level, reason)` (structure and event spawns, trial spawners, mob-specific reinforcements), the second conversion type (`ConversionType` split, as used when one mob becomes several), and what the `PostSpawnProcessor` of a spawn egg with custom entity data changes.
29. **The search of `LookAtPlayerGoal`** (15.11.6): `getNearestPlayer`, `getNearestEntity`, the non-combat `TargetingConditions` and `EntitySelector.notRiding` were not re-read in this round; 18 section 4.3 is the reference.
30. **`Mth.atan2`** (used for the wanted yaw and pitch, 15.11.4, and for 15.7 step 2) is a table-based approximation of the arc tangent; its table and correction step were seen and not expanded. The worked examples use the exact arc tangent.

### 15.11 Body and head yaw of a mob

This subsection answers Open question 23 and completes 15.7 for every `Mob`. It was read in the same artifact (`minecraft-26.3-client.jar`, SHA-256 `4508d006323f24fa02876310c192d739af56516eb259000ac50f0909a68c9a2d`, the artifact recorded in [README.md](README.md)), by static reading with `javap` and no execution: `LivingEntity.tick`, `aiStep`, `tickHeadTurn`, `recreateFromPacket`, `lerpHeadTo`, `getYHeadRot`; `Mob` (constructor, `tickHeadTurn`, `serverAiStep`, `createBodyControl`, `getMaxHeadYRot`, `getMaxHeadXRot`, `getHeadRotSpeed`); `BodyRotationControl` and its six subclasses; `Entity.snapTo`, `teleportSetPosition` and `load`; the creation paths named in 15.11.8; `Control`; `LookControl` and its subclasses; `LookAtPlayerGoal`, `InteractGoal`, `RandomLookAroundGoal`, `Goal.adjustedTickDelay`; `Mth` (`wrapDegrees`, `degreesDifference`, `rotateIfNecessary`, `clamp`, `packDegrees`, `unpackDegrees`, `positiveCeilDiv`); `PathNavigation.isDone`, `Path.isDone`; `ServerEntity.sendChanges` and its constructor; the `ClientboundAddEntityPacket` constructors; `ClientboundEntityPositionSyncPacket.of`; `PositionMoveRotation.of`; `ClientPacketListener.handleRotateMob`; `ServerLevel.tickNonPassenger`; `LivingEntityRenderer.extractRenderState` and `solveBodyRot`; and, for the tables, the signatures of every class under `net.minecraft.world.entity` and `net.minecraft.client.player`.

A living entity has three yaw values, all floats in degrees, none of them normalised to a fixed range by the rules below: the **entity yaw** `yRot` (the direction of travel and of the hit box; the only yaw in the movement packets), the **head yaw** `yHeadRot` and the **body yaw** `yBodyRot`. Each has a previous-tick copy (15.6.1, 15.7 step 5). The body yaw is never sent: each side computes its own.

Two angle helpers are used throughout (`wrapDegrees` is in the notation of section 15; `clamp(v, lo, hi)` is `lo` when `v` < `lo`, otherwise the smaller of `v` and `hi`):
- **turn towards**, `towards(from, to, max)` = `from` + clamp(`wrapDegrees`(`to` - `from`), -`max`, `max`): `from` moved the short way round towards `to` by at most `max` (`Control.rotateTowards`).
- **keep within**, `within(a, centre, max)` = `centre` - clamp(`wrapDegrees`(`centre` - `a`), -`max`, `max`): `a` when it lies within `max` degrees of `centre` (the result is then `a` plus a whole multiple of 360 degrees), otherwise the point exactly `max` degrees from `centre` on the side of `a` (`Mth.rotateIfNecessary`). With `max` = 0 the result is `centre`.

#### 15.11.1 Which rule sets the body yaw

`LivingEntity.tick` is the same on the client and on the server: after `aiStep` it computes the target body yaw `B` of 15.7 steps 1 to 3 and passes it to `tickHeadTurn`; step 5 follows. Which `tickHeadTurn` runs depends only on the class, never on the side:

| Class | `tickHeadTurn` | What it does |
|---|---|---|
| `LivingEntity` (players, the mannequin: every living entity that is neither a `Mob` nor an armour stand) | the base rule | 15.7 step 4 |
| `Mob` and every subclass (no subclass of `Mob` overrides the method) | replaced | ignores `B` and runs the mob's body rotation control (15.11.2). Steps 1 to 3 of 15.7 are still computed for a mob, and their result is discarded: neither the walking direction `h`, nor the backwards test, nor the swing rule, nor the 0.3 easing and the 50 degree limit of step 4 has any effect on a mob |
| `ArmorStand` | replaced | sets `yBodyRotO` = `yRotO` and `yBodyRot` = `yRot` |

The control's method is named `clientTick`, but `Mob.tickHeadTurn` calls it without any test of the side, and the `Mob` constructor creates the control on both sides. So the **server** runs 15.11.2 for each mob each tick on its own values (the head yaw of 15.11.4, its own `yRot` and position), and the **client** runs the same rule on its values (the interpolated position and `yRot` of 15.5, the head yaw of 15.6.1). The two results are independent; nothing synchronises them after the spawn packet (15.11.5). A mob without AI (`isEffectiveAi` false) or immobile still runs the control, because the call is in `LivingEntity.tick`, outside `serverAiStep`.

The control is created by `Mob.createBodyControl`. Overrides (all the subclasses of `BodyRotationControl` in the artifact):

| Mob | Control behaviour |
|---|---|
| every other mob | the default rule (15.11.2) |
| `Shulker` | does nothing: the control never changes any yaw |
| `Phantom` | each tick, in this order: `yHeadRot` = `yBodyRot` (the body yaw of before this step), then `yBodyRot` = `yRot`. No state, no thresholds |
| `Camel` | the default rule, skipped entirely (no state change) on a tick when the camel refuses to move (`refuseToMove`: it is sitting or in a pose transition) |
| `Armadillo` | the default rule, skipped entirely on a tick when the armadillo is scared (`isScared`: its state is anything but idle) |
| `Creaking` | the default rule, run only on a tick when its synchronised `CAN_MOVE` flag is true; skipped otherwise |
| `HappyGhast` | when it has any passenger (`isVehicle`): first `yHeadRot` = `yRot` and `yBodyRot` = that same value; then, always, the default rule |

Other code that writes `yBodyRot` directly, seen by name only and not expanded here (Open question 26): the swimming and flying move controls (`SmoothSwimmingMoveControl` and `SmoothSwimmingLookControl` of 18 section 4.4, and the move controls of `AbstractFish`, `Turtle`, `Guardian`, `Phantom`, `Vex`, `Drowned`, `AbstractCubeMob`), `Ghast.faceMovementDirection`, `Squid.aiStep`, `EnderDragon.aiStep`, `Endermite.tick`, `Silverfish.tick`, the `tickRidden` of `AbstractHorse`, `Pig`, `Strider`, `HappyGhast` and `AbstractNautilus`, the `rideTick` of `AbstractSkeleton` and `Drowned`, the `positionRider` of `AbstractHorse` and `Chicken`, `AbstractBoat.clampRotation`, `Shulker`, `AbstractCubeMob.onSyncedDataUpdated`, `Entity.load` (sets head and body yaw to the loaded `yRot`), `EntityType.create`, mob conversion, and `LivingEntity.lookAt` (the command helper). Two setters differ from the plain store: `Endermite.setYBodyRot` and `Silverfish.setYBodyRot` also set `yRot` to the same value; `ArmorStand.setYBodyRot` and `ArmorStand.setYHeadRot` both set `yRotO`, `yBodyRotO`, `yHeadRot` and `yHeadRotO` to the value and do not store `yBodyRot`; `Goat.setYHeadRot(v)` stores `yBodyRot` + clamp(`wrapDegrees`(`v` - `yBodyRot`), -15, 15) (its head never leaves 15 degrees of the body, whoever sets it, including the client's head lerp of 15.6.1).

#### 15.11.2 The default body rotation rule (`BodyRotationControl`)

**State** (per mob, per side, not saved, not sent): a counter `headStableTime` (integer, initial 0) and a remembered head yaw `lastStableYHeadRot` (float, initial 0, whatever the mob's yaw at creation). **Constants:** the head-stable angle 15 degrees, the delay 10 ticks, the turn duration 10 ticks, and the mob's head limit `M` = `getMaxHeadYRot()` (15.11.3; 75 unless overridden), read at each use.

**Inputs** each tick, at the moment `tickHeadTurn` runs (after `aiStep`, so after this tick's movement and after this tick's change of the head yaw): the position, the previous-tick position `xo`, `zo` (stored by `setOldPosAndRot` at the start of the same tick on both sides, 15.3: so the difference is this tick's displacement; on a client it is the interpolated step), `yRot`, `yHeadRot`, `yBodyRot`, and the first passenger.

**Moving test.** With `dx` = x - `xo` and `dz` = z - `zo` (doubles): the mob is moving when `dx`^2 + `dz`^2 > 2.500000277905201E-7 (strictly; a horizontal displacement above about 0.0005 block in the tick; the vertical displacement and the velocity are not used). This is not the 0.0025000002 threshold of 15.7 step 2.

**Passenger test.** The mob "carries a mob" when its first passenger (`getFirstPassenger`) is a `Mob`. A player or any other non-mob first passenger, or no passenger, does not count; later passengers are not looked at.

One of three cases applies:

1. **Moving** (whatever the passenger). In this order: `yBodyRot` = `yRot` (the body takes the entity yaw at once, with no turn rate); `yHeadRot` = `within`(`yHeadRot`, `yBodyRot`, `M`) (the head is pulled to at most `M` degrees from the new body yaw); `lastStableYHeadRot` = the resulting `yHeadRot`; `headStableTime` = 0.
2. **Not moving and not carrying a mob.** Let `a` = |`yHeadRot` - `lastStableYHeadRot`|, a plain float difference with no wrap (so head yaws that differ by a whole turn count as far apart).
   - If `a` > 15 (the head turned since it was last remembered): `headStableTime` = 0; `lastStableYHeadRot` = `yHeadRot`; `yBodyRot` = `within`(`yBodyRot`, `yHeadRot`, `M`) (the body is dragged along only as far as needed to stay within `M` degrees of the head).
   - Otherwise (the head is stable): `headStableTime` increases by 1; then, if `headStableTime` > 10: with `r` = clamp((`headStableTime` - 10) / 10, 0, 1) (float) and the limit `L` = `M` x (1 - `r`): `yBodyRot` = `within`(`yBodyRot`, `yHeadRot`, `L`). `lastStableYHeadRot` is not changed. The limit shrinks linearly from `M` to 0 over the counter values 10 to 20, so on the counter values 11 to 19 the body is at most 0.9 `M`, 0.8 `M`, ..., 0.1 `M` degrees from the head, and from the counter value 20 on (`L` = 0) `yBodyRot` equals `yHeadRot` every tick. The counter keeps increasing without bound while the head stays within 15 degrees of the remembered yaw; the remembered yaw does not follow slow drift, so a head that creeps more than 15 degrees away from it in steps of any size triggers the first bullet once.
3. **Not moving and carrying a mob.** Nothing: no yaw and no state changes.

What the rule never does: it never writes `yRot`; in case 2 it never writes `yHeadRot`; the only resets of the state are those listed (case 1 and the first bullet of case 2); there is no reset on teleport, on a change of dimension or when a goal starts.

**Teleports and snaps.** The moving test compares the position with the previous-tick position, and the code that relocates an entity sets both: `Entity.snapTo` (position with yaw and pitch) and `Entity.teleportSetPosition` (the entity teleport routine; its callers were not traced) make the previous-tick position and rotation equal to the new ones, and `Entity.load` does the same. So a relocation by one of these is never seen as movement: after it the displacement of the tick is only what the mob moves afterwards in that tick, and when it happens between two ticks the next tick starts from the new position anyway (15.3: the previous-tick values are stored at the start of each tick). A plain position change inside the tick that does not go through them counts as movement like any other. `teleportSetPosition` also sets `yHeadRot` to the new `yRot` and leaves `yBodyRot` and the control's state alone; the body then follows by the rule: at once when the mob moves (case 1), otherwise through case 2 (a head jump of more than 15 degrees from the remembered yaw restarts the counter and drags the body to within `M` degrees; the body reaches the head after the counter passes 10 and runs to 20). `snapTo` changes neither the head yaw nor the body yaw.

Consequences:
- A walking mob's body yaw equals its entity yaw on every tick in which it moved, on both sides. The body turn rate while walking is therefore the turn rate of `yRot` (the move control's 90 degrees per tick, 18 section 4.4), on the client smoothed only by the rotation interpolation of 15.5.
- A standing mob that looks aside keeps its `yRot`; its body stays where it was until the head has been still for more than 10 ticks, then follows the head over 10 ticks (unless the head is more than `M` degrees away, when the body is dragged at once to `M` degrees from it). After that `yBodyRot` differs from `yRot` for as long as the mob stands. On the first tick in which it moves again the body snaps back to `yRot` (case 1) and the head is clamped to it.
- A mob with `M` = 0 (the scared armadillo's limit, though its control is skipped then) would have the body equal to the head.

**Worked example A (standing, head turns 60 degrees).** A mob with `M` = 75, `yRot` = `yBodyRot` = `yHeadRot` = 0, state (0, 0), does not move; the head yaw before each tick's body step is 10, 20, 30, 40, 50, 60 on ticks 1 to 6 and 60 afterwards (a look target 60 degrees aside, 15.11.4).

| Tick | `yHeadRot` | Case 2 branch | `headStableTime` | `lastStableYHeadRot` | `L` | `yBodyRot` |
|---|---|---|---|---|---|---|
| 1 | 10 | stable (10 <= 15) | 1 | 0 | | 0 |
| 2 | 20 | turned (20 > 15) | 0 | 20 | | 0 (within 75) |
| 3 | 30 | stable | 1 | 20 | | 0 |
| 4 | 40 | turned | 0 | 40 | | 0 |
| 5 | 50 | stable | 1 | 40 | | 0 |
| 6 | 60 | turned | 0 | 60 | | 0 |
| 7 to 16 | 60 | stable | 1 to 10 | 60 | | 0 |
| 17 | 60 | stable | 11 | 60 | 67.5 | 0 |
| 18 | 60 | stable | 12 | 60 | 60 | 0 |
| 19 | 60 | stable | 13 | 60 | 52.5 | 7.5 |
| 20 | 60 | stable | 14 | 60 | 45 | 15 |
| 21 | 60 | stable | 15 | 60 | 37.5 | 22.5 |
| 22 | 60 | stable | 16 | 60 | 30 | 30 |
| 23 | 60 | stable | 17 | 60 | 22.5 | 37.5 |
| 24 | 60 | stable | 18 | 60 | 15 | 45 |
| 25 | 60 | stable | 19 | 60 | 7.5 | 52.5 |
| 26 and later | 60 | stable | 20, 21, ... | 60 | 0 | 60 |

`yRot` is 0 on every tick. (The values are exact to float rounding: `r` is a float quotient, so for example tick 22 gives 30.000002.)

**Worked example B (head turns 120 degrees).** Same mob, head yaw 10, 20, ..., 120 on ticks 1 to 12, then 120. The "turned" branch runs on the even ticks 2 to 12. On ticks 2, 4, 6 the head is within 75 degrees of the body and the body stays 0. Tick 8 (head 80): body = 80 - 75 = 5. Tick 10 (head 100): 25. Tick 12 (head 120): 45. Ticks 13 to 22 count 1 to 10 with the body at 45. Then the body is `within` the shrinking limit: ticks 23 to 32 give 52.5, 60, 67.5, 75, 82.5, 90, 97.5, 105, 112.5, 120.

**Worked example C (the look ends before the body follows).** As example A, but the head yaw goes back by 10 degrees a tick from tick 13 (15.11.4: no look target, head returns to the body yaw 0): head 50, 40, 30, 20, 10, 0 on ticks 13 to 18. Tick 13: |50 - 60| = 10, stable, counter 7. Tick 14: |40 - 60| = 20, turned, counter 0, remembered 40. Tick 15 stable (1), tick 16 turned (remembered 20), tick 17 stable, tick 18 turned (remembered 0). The body yaw is 0 throughout: a glance shorter than 11 stable ticks never turns the body.

**Worked example D (walking).** A mob with `M` = 75 moves 0.1 block in the tick, `yRot` = 90, `yBodyRot` = 20, `yHeadRot` = -30 before the step. Case 1: `yBodyRot` = 90; `yHeadRot` = `within`(-30, 90, 75) = 90 - clamp(120, -75, 75) = 15; state (0, 15).

#### 15.11.3 Head limits per mob

`Mob` defaults: `getMaxHeadYRot()` 75 (how far the head yaw may be from the body yaw), `getHeadRotSpeed()` 10 (head yaw degrees per tick), `getMaxHeadXRot()` 40 (the pitch limit of 15.11.4). All three return integers. Every override in the artifact (the scan covered every class under `net.minecraft.world.entity`); a blank cell is the default:

| Mob | `getMaxHeadYRot` | `getHeadRotSpeed` | `getMaxHeadXRot` |
|---|---|---|---|
| `Armadillo` | 0 while scared (15.11.1), otherwise 32 | | |
| `Axolotl` | 1 | | 1 |
| `Breeze` | 30 | 25 | |
| `Camel` | 30 | | |
| `Dolphin` | 1 | | 1 |
| `Frog` | 5 | 35 | |
| `Goat` | 15 | | |
| `Guardian` (and so the elder guardian, by inheritance) | | | 180 |
| `Ravager` | 45 | | |
| `Shulker` | 180 | | 180 |
| `Sniffer` | 50 | | |
| `AbstractCubeMob` (the cube mobs: slime, magma cube, sulfur cube, by inheritance) | | | 0 |
| `Wolf` | | | 20 while in the sitting pose, otherwise 40 |

#### 15.11.4 The look control (`LookControl`, server only)

The head yaw of a mob is set on the server by its look control, which runs only inside `Mob.serverAiStep`, and `LivingEntity.aiStep` calls that only on the server, for a mob that is not immobile and has effective AI. **Order within one server tick of a mob** (`Mob.serverAiStep`, the same order as 18 section 2.7 steps 2 to 6): the sensing; the target selector, then the goal selector (a full evaluation or only the running goals that ask for every tick; goals may call `setLookAt` here); the navigation; the per-mob hook `customServerAiStep` (a brain mob ticks its brain here, so its behaviours call `setLookAt` after the navigation); the move control (which may turn `yRot`); the **look control**; the jump control; then, still inside `aiStep`, the movement of the tick (`travel`); and only after `aiStep` returns, the **body rotation step** (15.11.2). So the body step of a tick sees that tick's new head yaw, new `yRot` and new position, and the look control of a tick sees the body yaw left by the previous tick.

**State:** the wanted point (`wantedX`, `wantedY`, `wantedZ`, doubles), the yaw speed `yMaxRotSpeed` and the pitch limit `xMaxRotAngle` (floats), and `lookAtCooldown` (integer, initial 0).

**Setting a look target** (`setLookAt`): stores the point, the two limits and `lookAtCooldown` = 2. The forms without limits use the mob's `getHeadRotSpeed()` and `getMaxHeadXRot()` (15.11.3) read at that moment; the forms that take an entity use the entity's x, eye y and z. A caller must repeat the call at least every second tick to keep the head on the target; the goals do (15.11.6).

**Each tick** (`LookControl.tick`), in this order:
1. The pitch `xRot` is set to 0 (the base control always does this: `resetXRotOnTick` is true; the frog, bee and fox controls make it conditional, table below).
2. If `lookAtCooldown` > 0: it decreases by 1. With `dx`, `dz` = wanted point minus the mob's position and `dy` = `wantedY` minus the mob's eye y (doubles):
   - *Yaw*: unless both |`dx`| and |`dz`| are at most 9.999999747378752E-6 (then the head yaw is left alone), the wanted yaw is `w` = (float)(`Mth.atan2`(`dz`, `dx`) x 57.2957763671875) - 90 and `yHeadRot` = `towards`(`yHeadRot`, `w`, `yMaxRotSpeed`).
   - *Pitch*: with `hd` = sqrt(`dx`^2 + `dz`^2): unless both |`dy`| and `hd` are at most 9.999999747378752E-6, the wanted pitch is `p` = (float)(-(`Mth.atan2`(`dy`, `hd`) x 57.2957763671875)) and `xRot` = `towards`(`xRot`, `p`, `xMaxRotAngle`). Because step 1 has just set `xRot` to 0, the pitch of the tick is `p` limited to [-`xMaxRotAngle`, `xMaxRotAngle`]: the pitch has a limit and no turn rate.
3. Otherwise (`lookAtCooldown` is 0: no look target for two ticks): `yHeadRot` = `towards`(`yHeadRot`, `yBodyRot`, 10): the head returns to the **body yaw** (not to `yRot`) by at most 10 degrees a tick, the constant 10 whatever the mob's head speed.
4. Then, in both cases, if the navigation is **not done**: `yHeadRot` = `within`(`yHeadRot`, `yBodyRot`, `getMaxHeadYRot()`). "The navigation is done" (`PathNavigation.isDone`) means the mob has no path, or its path's next-node index has reached the node count (the path was walked to its end, 18 section 5.5). So the clamp applies while the mob follows a path; a mob with no path may turn its head any angle from the body as far as this step is concerned (the body rule of 15.11.2 then drags the body to within `M` degrees).

The control writes only `yHeadRot` and `xRot`. It never writes `yRot` or `yBodyRot`.

Variants (the subclasses of `LookControl` in the artifact):

| Mob | Difference from the rule above |
|---|---|
| `Phantom` | the tick does nothing at all |
| `Camel` | the tick is skipped while the camel has a controlling passenger |
| `Creaking` | the tick is skipped while its `CAN_MOVE` flag is false |
| `Fox` | the tick is skipped while the fox sleeps; step 1 is skipped while it pounces, crouches, is interested or is faceplanted |
| `Bee` | the tick is skipped while the bee is angry; step 1 is skipped while it pollinates |
| `Frog` | step 1 is done only when the frog has no tongue target |
| `SulfurCube` | with a body item: instead of the rule, `yRot` becomes `yRot` - `wrapDegrees90`(`yRot`) and `yHeadRot` is set to the new `yRot`, where `wrapDegrees90`(x) is x remainder 90 (sign of x), minus 90 when that is at least 45, plus 90 when it is below -45: the yaw snaps to the nearest multiple of 90 degrees; without a body item: the rule above |
| `Shulker` | step 4 never clamps; it replaces the computation of the wanted yaw and of the wanted pitch by its own, which use its attach face (not expanded, Open question 25) |
| `HappyGhast` | while it is on its still timeout (`isOnStillTimeout`): the same snap of `yRot` to a multiple of 90 degrees as the sulfur cube, and `yHeadRot` = `yRot`; otherwise its own rule, which sets `yRot` from the look target or from the movement direction (not expanded, Open question 25) |
| `Axolotl`, and the users of `SmoothSwimmingLookControl` | 18 section 4.4; the axolotl skips the tick while it plays dead |

**Worked example.** A mob with the default limits (`M` 75, speed 10, pitch limit 40) stands at (0.5, 64, 0.5) with no path, `yHeadRot` = `yBodyRot` = 0, its eye at y 65.3 (a value chosen for the arithmetic, not a mob's eye height), and a goal sets the look target (-2.5, 65.3, 3.5) every second tick. `dx` = -3, `dz` = 3: `w` = `atan2`(3, -3) in degrees - 90 = 135 - 90 = 45; `dy` = 0 so `p` = 0. Head yaw after the look control on successive ticks: 10, 20, 30, 40, 45, 45. With a target 2 blocks higher and the same horizontal offset (`hd` = 4.243): `p` = -`atan2`(2, 4.243) = -25.2 degrees on every tick from the first (no easing).

#### 15.11.5 What the packets carry and what the client does

`getYHeadRot()` is 0 for a non-living entity (`Entity`) and the field `yHeadRot` for every `LivingEntity`; no `Mob` or other class overrides it. The server's tracker (18 section 9.2) reads the following:

| Packet | Yaw it carries for a living entity | Client effect on the yaw values |
|---|---|---|
| Add Entity | body angles: the tracker's **last sent** packed `yRot` and `xRot`, unpacked (byte x 360 / 256); head yaw field: the tracker's last sent packed head yaw, unpacked. The tracker's last sent values start, when the tracker is created, as the packed `yRot`, `xRot` and `getYHeadRot()` of that moment and change only when a packet carrying them is sent | `LivingEntity.recreateFromPacket`: `yBodyRot` = `yHeadRot` = the packet's **head yaw**, and both previous-tick copies the same; then the position, `yRot` and `xRot` of the packet are snapped. So a new mob's body yaw is the server's head yaw at that moment, not its body yaw and not its `yRot` (confirms 15.6.1) |
| Move Entity Rot, Move Entity Pos Rot | the packed `yRot` and `xRot` (`packDegrees`(v) = floor(v x 256 / 360), kept as a signed byte) | 15.2: the rotation target of the Stepped handler, which changes `yRot` and `xRot` only |
| Entity Position Sync | the unpacked floats `yRot` and `xRot` of the entity | 15.2, likewise `yRot` and `xRot` only |
| Teleport Entity | the `yRot` and `xRot` of the entity's position and rotation record (`PositionMoveRotation.of`) | 15.2, likewise |
| Rotate Head | the packed `getYHeadRot()` (`packDegrees`, one signed byte) | the byte is unpacked (byte x 360 / 256, so a value in [-180, 178.59375] in steps of 1.40625) and given to `lerpHeadTo(yaw, 3)` (15.2, 15.6.1): the target of the head lerp; changes `yHeadRot` only, over 3 ticks. It never writes `yBodyRot` |

No packet carries the body yaw after the spawn, and no packet carries the head pitch separately (`xRot` serves). On the client, the body yaw of a mob changes only through the client's own run of 15.11.2 (and the special writers listed in 15.11.1).

**When Rotate Head is sent.** The head test is part of the movement block of `ServerEntity.sendChanges` (18 section 9.2 steps 4 to 8): it runs only on a tick when that block runs, that is when the entity needs a sync, or the tracker's tick count is a multiple of the type's update interval (15.1.1: every third tick for most mobs), or the entity's metadata is dirty. On such a tick, for a passenger and a non-passenger alike, after the movement packets: when the packed head yaw differs from the last sent packed head yaw, Rotate Head is sent to the tracking players and the last sent value is updated. One packed unit is 1.40625 degrees.

**A standing mob that looks aside.** Nothing in 15.11.2 or 15.11.4, and nothing else read in `LivingEntity.tick`, `LivingEntity.aiStep` or `Mob.serverAiStep`, changes `yRot` because of the look: with the base controls only the move control turns `yRot`, and only while it has a position to go to (18 section 4.4). So the server sends no Move Entity Rot for the look; the client learns of it only by Rotate Head, and the client's body yaw follows through the client's own body rule: the client's `yHeadRot` moves towards each received yaw in three equal steps, the client's counter and remembered yaw see those steps, and the client's body turns when its own counter passes 10. The server's `yBodyRot` and the client's are therefore close but not equal tick for tick. Example (client, `M` 75, all yaws 0, no movement, a single Rotate Head with the byte 64, which unpacks to exactly 90 degrees; the example is idealised in that the whole turn arrives in one packet): the head is 30, 60, 90 on the three ticks after the packet, each a "turned" tick (differences 30); the body stays 0 on the first two (within 75) and becomes 90 - 75 = 15 on the third; the counter then runs 1 to 10 on the next ten ticks with the body at 15; on the following ticks the counter is 11, 12, ..., 20, the limit `L` is 67.5, 60, ..., 0 and the body is 22.5, 30, 37.5, 45, 52.5, 60, 67.5, 75, 82.5, 90. On the server a head turn of 90 degrees takes nine ticks at 10 degrees a tick, and the server sends Rotate Head only on its due ticks with floor-packed yaws, so a real client receives several packets for such a turn, each restarting the three-step lerp, and its counter restarts at each step larger than 15 degrees from the remembered yaw (derived from 15.11.2, 15.11.4 and the sending rule above).

#### 15.11.6 The two look goals (`LookAtPlayerGoal`, `RandomLookAroundGoal`)

Both run in the goal selector of 18 section 4.1 and draw from the mob's own random source (`Mob.getRandom()`, the entity's generator) in the order given. Which mobs have them, with which priority and parameters, is in the goal tables of documents 19, 20 and 21 (19 and 21 name them `LookAtPlayer(type, distance)` or `LookAtPlayerGoal(type, distance [, probability])` and `RandomLookAround`; 20 lists them as "look at player" and "random look around"); those tables were not re-derived here.

**`LookAtPlayerGoal(mob, type, distance [, probability = 0.02 [, onlyHorizontal = false]])`.** Flag LOOK. It does not ask for an update every tick, so its `tick` runs only on the selector's full evaluations (every second server tick, 18 section 4.1). State: the entity looked at, and `lookTime`.
- *Conditions object*, built once: non-combat targeting conditions with range = `distance`; when `type` is the player class, also the selector "not riding this mob" (`EntitySelector.notRiding(mob)`).
- *Can start* (each evaluation while not running): one draw `nextFloat()`; the goal fails when the draw is at least `probability` (it goes on when the draw is below it). This draw is made on every evaluation, whether or not anyone is near. Then the entity looked at is searched: for the player type, the nearest player that meets the conditions, measured from (mob x, mob eye y, mob z) (`getNearestPlayer`); for another type, the nearest entity that meets the conditions among all entities of that class whose box intersects the mob's bounding box inflated by (`distance`, 3.0, `distance`), measured from the same point (`getNearestEntity`). The goal starts when one was found. (The code also stores the mob's attack target as the entity looked at just before the search, but the search result always replaces it, found or not; the attack target has no effect.) The search rules themselves are those of 18 section 4.3 (not re-read, Open question 29).
- *On start*: one draw: `lookTime` = `adjustedTickDelay`(40 + `nextInt(40)`) = ceil((40 + n) / 2) with n in 0..39, so 20 to 40.
- *Each goal tick*: if the entity looked at is not alive, nothing (and `lookTime` is not decreased). Otherwise the look target is set to (its x, y, its z) with y = the mob's own eye y when `onlyHorizontal`, else its eye y, using the mob's default head speed and pitch limit (15.11.4); then `lookTime` decreases by 1.
- *Keeps running* while the entity looked at is alive, the squared distance between the two entities' positions (`distanceToSqr`) is at most `distance` x `distance` (the product is a float), and `lookTime` > 0.
- *On stop*: the entity looked at is forgotten. The head then returns by 15.11.4 step 3 once the cooldown has run out.
- Timing (derived from 18 section 4.1): the goal ticks on the evaluation that starts it and on each later evaluation until `lookTime` reaches 0, so the look target is set `lookTime` times, every second tick, over 40 to 80 server ticks; each setting gives the look control two ticks of turning, so the head turns on every tick in between.
- `InteractGoal(mob, type, distance [, probability])` is the same goal with the flags LOOK and MOVE.

**`RandomLookAroundGoal(mob)`.** Flags MOVE and LOOK; asks for an update every tick. State: a direction (`relX`, `relZ`, doubles) and `lookTime`.
- *Can start*: one draw `nextFloat()` per evaluation; starts when it is below 0.02.
- *On start*, two draws in this order: `a` = 6.283185307179586 x `nextDouble()`, `relX` = cos `a`, `relZ` = sin `a` (the platform cosine and sine in double precision, not the game's sine table); then `lookTime` = 20 + `nextInt(20)` (20 to 39; no tick-delay scaling is applied).
- *Each tick* (every server tick): `lookTime` decreases by 1, then the look target is set to (mob x + `relX`, mob eye y, mob z + `relZ`), computed from the mob's position of that tick: a point one block away at eye height, so the wanted pitch is 0 and the wanted yaw is the direction of (`relX`, `relZ`) = `a` in degrees minus 90.
- *Keeps running* while `lookTime` >= 0. There is no stop action.
- Timing (derived from 18 section 4.1): the continue test is made only on the full evaluations, every second tick, so the goal ticks 2 x floor(`lookTime` / 2) + 2 times counted from its starting value: 22 to 40 server ticks.

Worked example: a mob draws `nextFloat()` = 0.013 (below 0.02, the goal starts), `nextDouble()` = 0.25 and `nextInt(20)` = 7. `a` = 1.5708 rad: `relX` = 0 (6.1E-17 in double arithmetic), `relZ` = 1; the look target is one block towards +z, wanted yaw 0 degrees (`atan2`(1, 0) = 90 degrees, minus 90). `lookTime` = 27: the goal ticks 2 x 13 + 2 = 28 times. With `nextDouble()` = 0.5 the direction is -x and the wanted yaw is 90 degrees.

#### 15.11.7 The renderer

The last paragraph of 15.7 holds for a mob unchanged: `LivingEntityRenderer.extractRenderState` and `solveBodyRot` do not test for `Mob`, and no entity renderer under `net.minecraft.client.renderer.entity` other than `LivingEntityRenderer` writes the render state's body yaw. Per frame, for a mob that does not ride a living vehicle: body = `rotLerp`(`t`, `yBodyRotO`, `yBodyRot`), head = `rotLerp`(`t`, `yHeadRotO`, `yHeadRot`), and the head yaw given to the model is `wrapDegrees`(head - body). The values lerped are the client's own: `yBodyRot` from 15.11.2, `yHeadRot` from 15.6.1. The entity yaw `yRot` enters the drawing of a mob only through the body rule (case 1 of 15.11.2). (What individual models and renderers do with these values is in the 34 family.)

#### 15.11.8 The yaw values of a newly created mob on the server

What `yRot`, `yHeadRot` and `yBodyRot` are when a mob is first tracked decides the first Add Entity (15.11.5: its yaw is the packed `yRot`, its head yaw the packed `yHeadRot`, and the client makes that head yaw its body yaw too). Read: the `LivingEntity` constructor, `Entity.load`, `Entity.snapTo`, `Entity.copyPosition`, `EntityType.create` and `spawn`, `NaturalSpawner.spawnCategoryForPosition` and `spawnMobsForChunkGeneration`, `SummonCommand.createEntity`, `SpawnEggItem`, `Animal.spawnChildFromBreeding`, `BaseSpawner`, `Mob.convertTo` with the single-entity conversion type, and `Mob.finalizeSpawn`. In every path the entity is added to the level after these steps and before its first tick, so the tracker's first packed values (18 section 9.4) are the values of the table.

Building blocks:
- **Constructor** (`LivingEntity`): `yRot` = `c`, where `c` = `nextFloat()` of the entity's own random source x 6.2831855 (a number below 6.29, used as degrees); `yHeadRot` = `c`; `yBodyRot` is not assigned and so is 0.
- **Snap** (`snapTo(x, y, z, yaw, pitch)`): sets the position, `yRot` and `xRot` and makes the previous-tick position and rotation equal to them. It does not touch `yHeadRot` or `yBodyRot`.
- **Load** (`Entity.load`): `yRot` = the first value of the saved `Rotation` pair, `xRot` = the second (both 0 when the tag has no `Rotation`); the previous-tick values are made equal; then `yHeadRot` = `yBodyRot` = that `yRot`; later in the load `setRot` is applied to the entity's own yaw and pitch: `setRot` reduces each to its remainder by 360 and stores it through the plain setters; the clamp of the pitch to [-90, 90] is done by the pitch setter `setXRot` on every store (remainder by 360, then clamp), and the yaw setter `setYRot` stores the value as given (both setters ignore a value that is not finite). None of this changes the head or body yaw already stored.
- `Mob.finalizeSpawn` (the base method) changes none of the three. Overrides of it in subclasses were not traced, except that a scan for writes of the head yaw found one only in the shulker's (Open question 28).

| Path | `yRot` | `yHeadRot` | `yBodyRot` |
|---|---|---|---|
| Natural spawn (18 section 6.5), and the spawns of chunk generation (18 section 6.10) | `R` x 360, with `R` one `nextFloat()` of the level's random source (natural) or of the generation random (chunk generation); in [0, 360), not wrapped; pitch 0 | `c` (the constructor value: between 0 and 6.29) | 0 |
| `EntityType.create` with a block position, and `EntityType.spawn` which calls it (a spawn egg used on a block; other callers of `spawn` were not listed) | `wrapDegrees`(`R` x 360), `R` one `nextFloat()` of the level's random source; in [-180, 180); pitch 0 | = `yRot` | = `yRot` |
| A spawn egg used on a mob (the baby it makes), and breeding offspring (`spawnChildFromBreeding`) | 0 (snap with yaw 0, pitch 0) | `c` | 0 |
| The summon command | load from the command's tag: the tag's `Rotation` yaw, 0 when absent; then a snap to the command position with that same yaw and pitch | = `yRot` as loaded | = `yRot` as loaded |
| Load from disk | the saved `Rotation` yaw | = the saved yaw | = the saved yaw (the body and head yaw of before the save are not stored separately by this rule) |
| Spawner block (`BaseSpawner`) | load from the spawn data tag, then a snap with yaw `R` x 360 (`R` one `nextFloat()` of the level's random source), pitch 0 | the loaded yaw (0 when the tag has no `Rotation`) | the same |
| Mob conversion, single-entity type (`convertTo`) | the old mob's `yRot` and `xRot` (snap to the old mob's position and rotation) | `c` of the new mob (not copied) | the old mob's `yBodyRot` (copied) |

Worked example (natural spawn): `R` = 0.5 and `c` = 3.0. Server: `yRot` 180, `yHeadRot` 3.0, `yBodyRot` 0. Add Entity: yaw byte floor(180 x 256 / 360) = 128, stored as the signed byte -128 and unpacked to -180 degrees; head yaw byte floor(3.0 x 256 / 360) = 2, unpacked to 2.8125 degrees. Client: `yRot` -180, `yHeadRot` = `yBodyRot` = 2.8125. So a naturally spawned mob that stands still is drawn with body and head near yaw 0 on both sides whatever its `yRot`; its body takes the entity yaw on the first tick in which it moves (15.11.2 case 1). On the server's first tick the look control, with no look target, turns the head from 3.0 to the body yaw 0 (15.11.4 step 3), and the body rule counts a stable head (|0 - 0| is not above 15); the next due tick sends Rotate Head with byte 0.

## 16. The local player as a passenger

This section closes the gap behind `tickets/CC-0131`: what the client does when the **local player** rides, and the matching server side. It is written for a player in a boat; a rule that holds for every vehicle says "general". It does not repeat the boat (sections 3.1 to 3.9), the server's Move Vehicle validation (44-7 section 10.4.1), the wire forms (05b 0x6D Set Passengers, 05a 0x3A clientbound Move Vehicle, 05b 0x49 Player Position with its TeleportFlags, 05c 0x20 Move Player Rot, 0x22 Move Vehicle, 0x23 Paddle Boat, 0x2A Player Command, 0x2B Player Input), the player's own tick (59 section 2.2, where 59 in this section always means `59-player-movement-simulation.md` unless the sound document is named), the poses (53) or the interpolation handlers (section 15).

Read in the artifact of the header (`minecraft-26.3-client.jar`, SHA-256 `4508d006323f24fa02876310c192d739af56516eb259000ac50f0909a68c9a2d`, version 26.3, protocol 777, the artifact already recorded in [README.md](README.md)), by static reading of the bytecode only: `ClientPacketListener` (`handleSetEntityPassengersPacket`, `handleMoveVehicle`, `handleMovePlayer`), `ClientLevel` (`tickNonPassenger`, `tickPassenger`, the entity loop), `Minecraft.tick` (the place of `sendChanges`), `LocalPlayer` (`startRiding`, `removeVehicle`, `rideTick`, `sendChanges`, `sendIsSprintingIfNeeded`, `isShiftKeyDown`, `aiStep`, `applyInput`, `isSprintingPossible`, `vehicleCanSprint`), `KeyboardInput.tick`, `Input`, `Player` (`rideTick`, `wantsToStopRiding`, `removeVehicle`, `tick`, `aiStep`, `travel`, `updatePlayerPose`, `getDesiredPose`), `LivingEntity` (`rideTick`, `stopRiding`, `dismountVehicle`, `aiStep`, `calculateEntityAnimation`, `getPassengerRidingPosition`), `Entity` (`rideTick`, `positionRider`, `getVehicleAttachmentPoint`, `getPassengerRidingPosition`, `startRiding`, `canRide`, `ejectPassengers`, `removeVehicle`, `stopRiding`, `addPassenger`, `removePassenger`, `getControlledVehicle`, `isLocalInstanceAuthoritative`, `isClientAuthoritative`, `baseTick`, `turn`, `dismountTo`, `getDismountLocationForPassenger`, `absSnapTo`, `getClientPositionAndRotation`, `canSprint`), `EntityAttachments`, `Avatar` (the pose dimensions), `AbstractBoat` (`tick`, `positionRider`, `clampRotation`, `setInput`, `getControllingPassenger`), `ServerPlayer` (`startRiding`, `removeVehicle`, `rideTick`, `teleportTo`), `ServerLevel.tickPassenger`, `ServerEntity.sendChanges` (its first step), `ServerGamePacketListenerImpl` (`handlePlayerInput`, `handlePaddleBoat`, `handleMovePlayer`, the passenger branch of `handlePlayerPositionChange`, `teleport`), `Relative`, `ServerboundMoveVehiclePacket.fromEntity`. Nothing here is recalled; deductions are marked "(inferred)".

Terms. **Rider**: the passenger. **Controlling passenger** of a boat: its first passenger when that is a player, otherwise none (3.5). **Controlled vehicle** of a player (`getControlledVehicle`): the player's direct vehicle when the player is that vehicle's controlling passenger, otherwise none. **Root vehicle**: the vehicle at the bottom of the riding chain (for a player in a boat: the boat; for an entity that rides nothing: itself). **Locally authoritative** (15.2): on the client, the local player, and any vehicle whose controlling passenger is the local player; on the server, every entity except a player and a vehicle controlled by a player.

### 16.1 Boarding: what the server sends and what the client does with Set Passengers

**Server, general** (`Entity.startRiding(vehicle, force, sendEvents)`, called with force false by the boat's interact, 3.9). The request is refused when any of these holds: the vehicle is already the rider's vehicle; the vehicle cannot take passengers at all; the vehicle's type is not serialisable; the vehicle rides the rider, directly or through a chain; and, when not forced, the rider may not ride (`canRide`: its shift-key flag is set, or its `boardingCooldown` is above 0) or the vehicle refuses (`canAddPassenger`, 3.1). Otherwise, in order: a rider that already rides something stops riding it first; the rider's pose becomes `STANDING`; the vehicle is recorded on the rider; the rider joins the vehicle's passenger list; the game event `ENTITY_MOUNT` is emitted at the vehicle's position; then every server player among the vehicle's direct and indirect passengers fires the advancement criterion `START_RIDING_TRIGGER` (read; advancements are not part of this section).

Passenger list order: a rider joins at the **end**, with one exception that exists only on the server: a player who joins a vehicle whose first passenger is not a player is inserted at the **front** (so the player becomes the controlling passenger of a boat that already carries a mob).

**Server, for a player** (`ServerPlayer.startRiding`), after the above succeeded, in this order to the player's own connection:

1. The server positions its copy of the player on the seat (16.2 formula).
2. A **Player Position** packet (a teleport with a new teleport id, 59 section 13.2): position = the seat position, absolute; velocity (0, 0, 0), absolute; yaw 0 and pitch 0 with the two rotation flags `Y_ROT` and `X_ROT` set (flag numbers 3 and 4 of the nine `Relative` values X 0, Y 1, Z 2, Y_ROT 3, X_ROT 4, DELTA_X 5, DELTA_Y 6, DELTA_Z 7, ROTATE_DELTA 8), so the rotation is unchanged.
3. Only when the vehicle is a living entity: the vehicle's active effects. Not for a boat.
4. **Set Passengers** for the vehicle with its new list.

Other clients learn of the change from the entity tracker: each tracker tick first compares the vehicle's passenger list with the list it last sent and, when they differ, sends Set Passengers to the tracking players (`ServerEntity.sendChanges`; whether that group includes the rider is Open question 33).

**Client, Set Passengers** (`handleSetEntityPassengersPacket`; general, every vehicle and every passenger):

1. An unknown vehicle id: a warning is logged and the packet is ignored.
2. `wasRiding` = the local player was a direct or indirect passenger of this vehicle before the packet.
3. **Every** current passenger of the vehicle stops riding, from the last to the first. A client-side stop only unlinks: the rider's vehicle is cleared, it leaves the list, its `boardingCooldown` becomes 60 (a player then sets it to 0), and the local player clears its hands-busy flag. Position, velocity, rotation and pose are **not** touched. This is all the client does for a passenger that is no longer listed.
4. Each listed id, in packet order: an unknown entity is skipped silently; a known one starts riding the vehicle with force true (no `canRide` and no `canAddPassenger` test) and no game event. That sets its pose to `STANDING` and appends it to the list, so the client's list order is the packet's order. A passenger that stays listed is thus removed and added again by every packet.
5. Only for the local player, when it is listed: the remembered id of a removed vehicle is forgotten (15.2, Teleport Entity). Then, only when `wasRiding` is false:
   - when the vehicle is a boat, raft or chest variant: the player's previous-tick yaw, yaw and head yaw are all set to the **boat's yaw** (the player faces the bow, and the frame does not turn towards it); the pitch is kept;
   - the overlay message (the action-bar text, whose display rules are in document 57; it is set with the animate flag false) is set to the translatable text with key `mount.onboard` and one argument (`%1$s`), the display name of the key bound to sneak; for a `Cushion` vehicle the key is `mount.sit`. The same text is given to the narrator.

No sound is played for a boat. `LocalPlayer.startRiding` starts looping sounds only for other vehicles: two for a minecart (the inside and the inside-underwater sound), one for a happy ghast, one for a nautilus (the sound document `59-sounds-and-music-1-data-engine-and-music.md` covers sound instances).

The handler does **not** move the local player. On the vanilla server the Player Position of step 2 arrives first, while the client is not yet a passenger, and is applied as usual (the player jumps to the seat and answers Accept Teleportation); without it the player is put on the seat by its first rider tick (16.2). The client answers the teleport before it sends its first Move Vehicle, which matters because the server ignores Move Vehicle while a teleport is unanswered (44-7 section 10.4.1 step 2).

The client never starts riding by itself: its boat interaction only reports success (3.9).

### 16.2 The rider's tick on the client

**Order (general).** The client's entity loop ticks only entities that are not passengers. For each such entity: its common tick (15.3) and its own tick; then each of its passengers in list order, each followed at once by its own passengers. A passenger is handled thus: when it is removed, or its recorded vehicle is not the entity that is ticking it, it stops riding and is not ticked; a passenger that is not a player and not in the ticking list is skipped; otherwise its common tick (15.3: previous-tick position and rotation saved, interpolation step, tick count) and then its **ride tick**. So within one client tick the boat's whole tick of 3.2, including its move, comes **before** the rider's tick, and the rider is placed on the boat's new position in the same tick. The server uses the same order (`ServerLevel.tickPassenger`).

**The ride tick of the local player**, in order:

1. The rider's velocity is set to (0, 0, 0) (`Entity.rideTick`).
2. The rider's normal tick runs: all of 59 section 2.2, with the differences of the table below.
3. When the rider is still a passenger: the vehicle positions it (formula below) and, for a boat, adjusts its yaw (below).
4. The rider's fall distance is set to 0 (`LivingEntity.rideTick`).
5. The hands-busy flag is cleared. When the player's controlled vehicle is a boat: the boat receives the steering inputs (`setInput`): **left** = the left key, **right** = the right key, **up** = the forward key, **down** = the backward key, all taken from the key record read in step 12 of **this** tick (59 section 2.2; the seven-flag record forward, backward, left, right, jump, shift, sprint built from the bound keys by `KeyboardInput.tick`). The hands-busy flag is set when any of the four is held (its readers were not traced).

Because the boat ticks before the rider, an input set in step 5 is used by `controlBoat` (3.5) in the boat's **next** tick: steering lags the keys by one tick. A player who is the second passenger has no controlled vehicle and sets nothing.

What differs in step 2 while the player is a passenger (each row read; the step numbers are those of 59 section 2.2):

| Part of the tick | As a passenger |
|---|---|
| On-ground flag | set false at the start of the tick (step 2) |
| Vehicle gone | a passenger whose vehicle is removed stops riding at the start of its base tick; `boardingCooldown` counts down by 1 while positive (`Entity.baseTick`, both sides) |
| Movement sneak (`crouching`, step 11) | always false |
| Push out of blocks (step 14) | skipped |
| Sprint (step 16) | can start only when the vehicle allows sprinting and is locally authoritative; a boat never allows it (`Entity.canSprint` is false and the boat does not override it). The stop rules are those of 59 section 5.3 |
| Swimming flag (step 6) | cleared, never set (53 section 4) |
| Flight toggle (step 17) | the double jump toggles flight only when the vehicle is one that jumps on the jump key; not for a boat |
| Travel and move (step 27) | **still run**: `Player.travel` skips its own swimming and flight parts and runs the plain living-entity travel with the player's own key input, from the zero velocity of step 1. Its results do not last: the position is overwritten in step 3, the velocity is zeroed by step 1 of the next ride tick, the fall distance by step 4. The movement emission (step sounds and the like) is suppressed for a passenger, and the walk animation is stopped instead of advanced |
| Entity touch pass (end of `Player.aiStep`) | the search box is the union of the player's box and the vehicle's box, inflated by (1, 0, 1), instead of the player's box inflated by (1, 0.5, 1) |
| Pose (step 32) | the pose update of 53 section 3 runs with one difference: the per-pose fit test (and its fallback to crouching or swimming) is skipped, so the desired pose is used as it is. The outer guard still applies (no pose change at all in a tick in which the swimming-pose box does not fit), and so does the order of the desired-pose choice: sleeping, then the swimming flag (never set for a rider), fall flying, spin attack, then `CROUCHING` when the shift key is held and the player is not flying, else `STANDING`. For a rider in a boat that is `STANDING`, or `CROUCHING` while shift is held. Both poses carry the same vehicle attachment (below) |

An implementation may leave the travel and move of a rider out, since nothing of it survives the tick except the two movement flags reported in Move Player Rot (16.3), which the server does not read for a passenger (inferred; Open question 31).

**Rider position (general, `Entity.positionRider`).** With `B` the vehicle's position, `P` the vehicle's passenger attachment point for this rider and `V` the rider's own vehicle attachment point:

`rider position = B + P - V`, applied as a plain position set (no collision test, no interpolation).

- `P` for a boat is the point of 3.6 (computed with the boat's current dimensions; a vehicle that is not a living entity uses the scale factor 1.0, a living vehicle uses the dimensions of its pose and its scale times its age scale). With boat yaw `y` in degrees, ride height `h` (0.1875 boat, 0.5 raft) and seat offset `s` (3.6): `P = (-sin(y) x s, h, cos(y) x s)`.
- `V` is the first `VEHICLE` attachment of the rider's current dimensions, rotated about the vertical axis by the **rider's** yaw (the same rotation rule as `P`, with the rider's yaw). For a player it is `(0, 0.6, 0)` in the standing and in the crouching pose (`Avatar.DEFAULT_VEHICLE_ATTACHMENT`, attached to both pose dimensions; section 5), so the rotation has no effect. The value is for the default scale 1.0 (Open question 32).

So a player alone in a boat stands at `(B.x, B.y + 0.1875 - 0.6, B.z)` = 0.4125 below the boat's origin, on a raft at `B.y - 0.1`; the first of two passengers at `(B.x - 0.2 sin(y), B.y - 0.4125, B.z + 0.2 cos(y))` and the second at `(B.x + 0.6 sin(y), B.y - 0.4125, B.z - 0.6 cos(y))`.

**Rider yaw in a boat (`AbstractBoat.positionRider`), after the position, every tick:**

1. A rider whose entity type is in tag `can_turn_in_boats`: nothing more.
2. When the **rider** is locally authoritative (on the client: the local player; on the server: never a player): the rider's yaw and head yaw each increase by the boat's `deltaRotation` as it stands after this tick's boat tick (3.4, 3.5; it is 0 for a boat that is not locally authoritative, 16.6).
3. In **every** case, authoritative or not: `clampRotation` (3.6 steps 1 to 3): the body yaw is set to the boat's yaw and a player's yaw is brought within 105 degrees of it. (3.6 read as if the clamp ran only for an authoritative rider; it runs for every rider that is not in the tag, on both sides.)

A mouse turn of a rider ends by calling the vehicle's `onPassengerTurned` (3.6), which clamps at once and shifts the previous-tick yaw by the same amount (`Entity.turn`, general).

### 16.3 Packets the client sends while the local player is a passenger

All of the per-tick sending below happens once per client tick in `LocalPlayer.sendChanges`, which runs **after** the entity ticks and the block entity ticks of that tick, and does nothing until the client has reported itself loaded. The Paddle Boat packet is sent earlier, inside the boat's tick. Order within one client tick:

| # | Packet | Sent when | Values |
|---|---|---|---|
| 1 | Paddle Boat (05c 0x23) | **every tick**, not on change, and only when the boat is locally authoritative (the local player is its controlling passenger); sent in the boat's tick right after `controlBoat` (3.2 step 6c, which is correct as written) | the two paddle states of 3.5 step 6 as just computed |
| 2 | Player Input (05c 0x2B) | when the key record differs from the record last sent (any of the seven flags); this rule is the same whether riding or not | the new record; it becomes the record last sent |
| 3 | Move Player Rot (05c 0x20) | **every tick** while a passenger, without comparing with anything | the player's yaw and pitch; the flags carry the player's present on-ground and horizontal-collision flags |
| 4 | Move Vehicle (05c 0x22) | **every tick**, without comparing, when the player's **root** vehicle is not the player and is locally authoritative | the root vehicle's position, yaw and pitch (the target of its interpolation when one exists, else its present values) and the root vehicle's on-ground flag |
| 5 | Player Command, start or stop sprinting (05c 0x2A) | only in a tick in which packet 4 was sent, and only when the sprint state differs from the state last reported | action 1 or 2; the state becomes the state last reported |

While a passenger the client sends **no** Move Player Pos, Pos Rot or Status Only: the selection of 05c (`sendPosition`) is not run, its last-sent position, rotation and flags are not updated, and its 20-tick reminder counter does not advance. After a dismount the first selection therefore compares with the values sent before boarding. A passenger that does not control its vehicle (the second player in a boat) sends only packets 2 and 3, and no sprint command at all.

**What the server does with them** (read):

- Move Player from a passenger (`handleMovePlayer`, then `handlePlayerPositionChange`): the handler's general exits come first, in this order: invalid values disconnect the player; a player who has won the game is ignored; a client that has not loaded is ignored; while a teleport is unanswered only the rotation is taken (the reported yaw and pitch, wrapped, are snapped onto the player) and nothing else runs. That last case is the normal one right after boarding, until the Accept Teleportation of 16.1 is processed; for a passenger it has the same visible result as the passenger branch. Past those exits, for a passenger: only the yaw and pitch are used. The player is snapped to its **own** present position with the reported rotation (wrapped to degrees); the reported position and both flags are ignored, and none of the movement checks runs.
- Player Input (`handlePlayerInput`): the record is stored as the player's last client input; when the client has loaded, the idle timer is reset and the player's **shift-key flag** is set to the record's shift flag.
- Paddle Boat (`handlePaddleBoat`): when the player's controlled vehicle is a boat, its two paddle states are set to the packet's values (they reach other clients as the boat's metadata, 3.1); otherwise the packet is ignored.
- Move Vehicle: 44-7 section 10.4.1.

### 16.4 Dismount

**The server decides.** On the client the shift key does not end the ride: the test below is skipped on the client side (`Player.rideTick`). Locally the key only (a) goes into the key record, so a Player Input is sent (16.3), and (b) makes the rider's pose `CROUCHING` while held (16.2). The client stops riding only when told so by Set Passengers (16.1 step 3), or when the vehicle is removed (16.2 table; 15.2 for the remembered vehicle id), or when its riding link is found broken by the tick order rule of 16.2.

**Server, where the ride ends.** At the very start of the player's ride tick (so after the vehicle's tick of that server tick): when the player wants to stop riding (`wantsToStopRiding`: its shift-key flag, set only by the Player Input handler, 16.3) and is a passenger, it stops riding and the rest of that ride tick is skipped. After every ride tick of a server player, ended or not, the riding statistic is updated: when the player is still a passenger and its position changed during the ride tick, the distance moved in that tick, in centimetres (the length of the position change times 100, rounded), is added to the statistic of the vehicle kind (`BOAT_ONE_CM` for a boat; minecart, pig, horse, strider, happy ghast and nautilus have their own). Because `canRide` (16.1) also tests the shift-key flag, a player cannot board while shift is held. Other ends of a ride are in 3.2 step 3 (60 ticks under water), 3.7 (drag bubble column) and the removal of the vehicle.

**Server, stop riding of a player** (`LivingEntity.stopRiding`, `ServerPlayer.removeVehicle`, `Player.removeVehicle`, `Entity.removeVehicle`), in order:

1. The riding link is cleared and the player leaves the vehicle's passenger list; `boardingCooldown` is set to 60 by the generic rule and then to **0** for a player (a mob keeps 60, so it cannot re-board for 3 seconds; a player can at once).
2. The game event `ENTITY_DISMOUNT` is emitted at the vehicle's position (not when the rider itself is being removed for a reason that does not destroy it).
3. Only when the vehicle was a living entity: one Remove Mob Effect packet per active effect of the vehicle.
4. **Set Passengers** for the old vehicle, with its remaining passengers, to the player's own connection.
5. The dismount location is chosen:
   - the rider itself is removed: its present position;
   - the vehicle is removed, or the block at the vehicle's block position is in block tag `portals`: the point (vehicle x, the greater of the rider's y and the vehicle's y, vehicle z), improved by a free-position search around it when the rider is at most 4 wide and 4 high (the search was not read, Open question 34);
   - otherwise the vehicle's own rule: for a boat 16.10, whose fallback, the **base vehicle location**, is `(vehicle x, the top of the vehicle's box, vehicle z)`: for a boat at `B` that is `(B.x, B.y + 0.5625, B.z)`.
6. The player is moved there with a **Player Position** packet (`ServerPlayer.teleportTo`, a new teleport id): position absolute; velocity (0, 0, 0) with the flags `DELTA_X`, `DELTA_Y`, `DELTA_Z` and `ROTATE_DELTA` set; yaw 0 and pitch 0 with `Y_ROT` and `X_ROT` set. Every flag except X, Y and Z is set: only the position changes, the client keeps its velocity and rotation.

The tracker then sends Set Passengers to the other tracking players as in 16.1.

**Client, on that Set Passengers** (the local player is not in the list): step 3 of 16.1 and nothing else. The player keeps the position of its last rider tick, its velocity (whatever the last rider tick left, 16.2), its rotation and its pose. The Player Position that follows is now applied, since the player is no longer a passenger (59 section 13.2), and answered. From the next tick the player ticks as a normal entity: the pose update of that tick picks the pose (53), and the position sending of 05c resumes (16.3).

A Player Position that arrives while the client is **still** a passenger is not applied, but is still answered with Accept Teleportation (59 section 13.2).

### 16.5 Clientbound Move Vehicle (05a 0x3A)

`handleMoveVehicle`, with `R` the local player's root vehicle:

1. The packet is ignored unless `R` is not the player itself and `R` is locally authoritative (so a passenger that does not steer ignores it).
2. When the distance between the packet's position and `R`'s client position (the target of `R`'s interpolation when one exists, else its present position) is greater than 9.999999747378752E-6: an active interpolation of `R` is cancelled and `R` is **snapped** to the packet's position, yaw and pitch (x and z clamped to +-3.0E7; the yaw is taken modulo 360 and the pitch clamped to -90..90; the previous-tick position and rotation are set to the same values, so nothing is interpolated). A packet that differs only in rotation changes nothing.
3. In both cases of step 2 the client replies at once, in the packet phase, with a serverbound Move Vehicle built as packet 4 of 16.3 from `R`'s state after step 2.

The handler does not reposition the rider; the rider's next ride tick does (16.2).

### 16.6 The boat's tick: steered by the local player, or not

Section 3.2 step 6 and 15.2 give the two branches; what they mean for a rider:

| | The local player is the first passenger | The local player is the second passenger, or rides behind a mob |
|---|---|---|
| Boat locally authoritative on this client | yes | no (`getControllingPassenger` is the first passenger when it is a player, else none; `isLocalInstanceAuthoritative` follows the controlling passenger) |
| Boat's velocity, `deltaRotation` | simulated here: `floatBoat`, `controlBoat`, move (3.2 step 6) | both set to zero every tick |
| Boat's position | from the local simulation; Move Entity and Entity Position Sync packets for the boat only update the codec base (15.2) | from the server's packets through the Linear handler in 3 steps (15.4) |
| `setInput`, Paddle Boat, Move Vehicle, sprint command | sent or set by this client (16.2, 16.3) | never |
| Paddle animation | from the local paddle states | from the boat's metadata |
| Rider yaw | carried by `deltaRotation`, then clamped | not carried (`deltaRotation` is 0), only clamped to within 105 degrees of the boat's yaw |

How a passenger that does not steer follows the boat: in each client tick the boat's common tick performs its interpolation step first (15.3), then the rider's ride tick places the rider at `B + P - V` with the boat's new, interpolated position (16.2). The rider has no path of its own; it is exactly on its seat every tick, and the frame interpolates both between their previous-tick and present positions.

On the server a boat steered by a player is **not** authoritative: its velocity and `deltaRotation` are zeroed every tick, its position comes from the Move Vehicle handler (44-7 section 10.4.1), and the server's copy of each rider is placed and yaw-clamped by the same rules in the rider's server tick. When the steering player leaves, the server simulates the boat again from that zero velocity (inferred from 3.2 step 6).

### 16.7 Eye height and camera of a riding player

The rider's pose is `STANDING` (set on boarding, kept by the pose update), so its box is 0.6 x 1.8 and its eye height 1.62 (section 5); while shift is held it is `CROUCHING`, 0.6 x 1.5 with eye height 1.27 (read in `Avatar`), until the server ends the ride. The eye of a player alone in a boat is therefore at `B.y + 0.1875 - 0.6 + 1.62 = B.y + 1.2075`. On boarding the previous-tick yaw is set together with the yaw (16.1), so the view does not swing to the bow over a frame.

The camera class has no boat rule: the only vehicle test found in `Camera` is for a minecart of the new behaviour (`alignWithEntity`; not expanded, Open question 35). The rest of the camera (eye-height easing, third person) is unchanged for a rider and belongs to the rendering and pose documents (12, 53).

### 16.8 Worked example

An oak boat is at rest at `B` = (10.5, 62.523, 10.5), yaw 0, floating at its vertical equilibrium (12.1, so `y` stays). A player with id `p` boards it; the boat has id `b`. The forward key goes down before client tick 1 and stays down. Numbers are rounded to the digits shown; the y in each Move Vehicle is the boat's actual y of that tick, constant here only to the rounding of 62.523.

**Boarding.** Server to the player: Player Position (position (10.5, 62.1105, 10.5) since 62.523 + 0.1875 - 0.6 = 62.1105; velocity 0; yaw 0 and pitch 0 with `Y_ROT` and `X_ROT` set), then Set Passengers (`b`, [`p`]). Client: the teleport puts the player at (10.5, 62.1105, 10.5) and is answered with Accept Teleportation; Set Passengers makes the player ride, sets its yaw, previous-tick yaw and head yaw to 0, and shows the `mount.onboard` overlay. Eye at y = 63.7305.

| Client tick | Boat tick (3.4, 3.5) | Rider after its ride tick | Packets sent, in order |
|---|---|---|---|
| 1 | inputs still all false: velocity 0 x 0.9 = 0; paddles (false, false); boat stays | (10.5, 62.1105, 10.5); keys read: forward; `setInput(left false, right false, up true, down false)` | Paddle Boat (false, false); Player Input (forward: mask 0x01); Move Player Rot (yaw 0, the player's pitch); Move Vehicle (10.5, 62.523, 10.5, yaw 0, pitch 0) |
| 2 | velocity z = 0 x 0.9 + 0.04 = 0.04; paddles (true, true); boat z = 10.54 | (10.5, 62.1105, 10.54) | Paddle Boat (true, true); Move Player Rot (yaw 0, pitch); Move Vehicle (10.5, 62.523, 10.54, yaw 0, pitch 0) |
| 3 | velocity z = 0.04 x 0.9 + 0.04 = 0.076; boat z = 10.616 | (10.5, 62.1105, 10.616) | Paddle Boat (true, true); Move Player Rot (yaw 0, pitch); Move Vehicle (10.5, 62.523, 10.616, yaw 0, pitch 0) |

The boat first moves in tick 2: the one-tick lag of 16.2. No Player Input is sent in ticks 2 and 3 (the record did not change), no Move Player position packet in any tick, and `deltaRotation` stays 0 so the rider's yaw stays 0. The on-ground flag of Move Vehicle is the boat's (false for a floating boat, inferred); the two flags of Move Player Rot are Open question 31.

**Leaving.** The player presses shift in tick 4: the client sends Player Input (forward and shift) in that tick and keeps riding. The server sets the shift-key flag and, in the player's next server ride tick, ends the ride: Set Passengers (`b`, []) and a Player Position to the location of 16.10 (worked in 16.10.7; or, failing that, (boat x, boat y + 0.5625, boat z)) with every flag but X, Y, Z. The client stops riding on the first packet and moves on the second.

### 16.9 Validation

| # | Check | Expected |
|---|---|---|
| V22 | Set Passengers lists the local player on a boat with yaw 37, the player was not riding it | player yaw, previous-tick yaw and head yaw 37; pitch and position unchanged; overlay `mount.onboard` |
| V23 | The same packet again while riding | no overlay, no yaw change; the player still rides |
| V24 | Player alone in a boat at (0, 64, 0) | rider at (0, 63.5875, 0); on a raft (0, 63.9, 0) |
| V25 | Second of two passengers, boat at the origin height 64, yaw 90 | rider at (0.6, 63.5875, 0) (the stern of a boat facing -x is at +x) |
| V26 | Forward pressed at tick 1 by the controlling passenger, boat at rest in water | boat displacement 0 in tick 1, 0.04 in tick 2, 0.076 in tick 3 |
| V27 | Any tick as a controlling passenger | exactly one Paddle Boat, one Move Player Rot and one Move Vehicle, in that order, and no Move Player with a position |
| V28 | Any tick as the second passenger | one Move Player Rot; no Paddle Boat, no Move Vehicle |
| V29 | Shift pressed while riding (client) | Player Input with the shift flag; the client still rides until Set Passengers arrives |
| V30 | Clientbound Move Vehicle 2 blocks away, local player steering | boat snapped there with no interpolation; one serverbound Move Vehicle with the snapped values |
| V31 | Clientbound Move Vehicle while the local player is the second passenger | ignored, no reply |

### 16.10 The boat's dismount location

This subsection gives the rule that 16.4 step 5 calls "the vehicle's own rule" for a boat, with every helper it needs. It closes the follow-up of `tickets/CC-0131`. It was read in the artifact of the header (`minecraft-26.3-client.jar`, SHA-256 `4508d006323f24fa02876310c192d739af56516eb259000ac50f0909a68c9a2d`, version 26.3, protocol 777, the artifact already recorded in [README.md](README.md)), by static reading of the bytecode only; the classes and methods are in the header's Method row. Nothing here is recalled; deductions are marked "(inferred)". It does not repeat 16.4 (when a ride ends, the packets, the other two choices of step 5) or the `DismountHelper` facts of 4.6 (`isBlockFloorValid`, `canDismountTo`).

**Who uses it.** The rule is a method of `AbstractBoat`. `Boat`, `Raft`, `ChestBoat`, `ChestRaft` and `AbstractChestBoat` do not replace it (their member lists were read): boats, rafts and both chest variants use the same rule with the same size (3.1: width 1.375, height 0.5625). It runs on the server, once, at the moment of 16.4 step 5.

Terms. A **cell** is a block position (integer x, y, z). `floor(v)` is the greatest integer not above `v` (`Mth.floor`, so -0.5 gives -1). Coordinates are doubles unless "float" is written.

#### 16.10.1 The escape vector (`Entity.getCollisionHorizontalEscapeVector`)

Inputs: a vehicle width `vw` and a passenger width `pw` (blocks, doubles) and a yaw `yaw` (degrees, float; any value, not reduced to a range first). Output: a horizontal vector `(ex, 0, ez)` in blocks.

| Step | Value |
|---|---|
| Reach | `h = (vw + pw + 0.00001) / 2`. The small constant is the float 1.0E-5 widened to a double (9.999999747378752E-6) |
| Direction | `s = -sin(yaw x 0.017453292)`, `c = cos(yaw x 0.017453292)`. The product is a float multiplication (0.017453292 is the float pi / 180); `sin` and `cos` are the game's table functions (below), giving floats |
| Scale | `m = max(abs(s), abs(c))` |
| Result | `ex = s x h / m`, `ez = c x h / m`, the y component is 0 (multiply first, then divide, in doubles) |

The vector points where the passenger looks, horizontally (the yaw convention of the protocol: yaw 0 looks toward +z). It is not of length `h`: it is scaled so that its **larger** component has magnitude exactly `h`. The end point therefore lies on a square of half-side `h` around the vehicle's centre, and on a diagonal both components have magnitude `h`.

The table functions (`Mth.sin`, `Mth.cos`): a table of 65536 floats, entry `i` = the sine of `i / 10430.378350470453` radians, rounded to float (10430.378350470453 is 65536 / (2 pi)). `sin(r)` is the entry with index `trunc(r x 10430.378350470453)` reduced to its low 16 bits; `cos(r)` is the entry with index `trunc(r x 10430.378350470453 + 16384.0)` reduced to its low 16 bits (truncation toward zero to a 64-bit integer, then the bit mask, which also handles negative angles). At a multiple of 90 degrees the component that should be 0 can come out as a tiny non-zero number (magnitude below 0.0002 x h, from the table step; inferred); it never moves the point out of its cell unless the vehicle's coordinate is that close to a cell boundary.

For a boat the arguments are: `vw` = the boat's width as a float times the float square root of 2 (`Mth.SQRT_OF_TWO` = the float nearest to sqrt(2), 1.4142135), the float product widened: 1.375 x 1.4142135 = 1.9445436; `pw` = the passenger's present box width (`getBbWidth`: the width of the dimensions the entity holds at that moment, which are those of its current pose (inferred: the pose-to-dimensions refresh was not read in this round); for a player 0.6 in the standing, crouching and swimming poses, as the float 0.6 widened: 0.6000000238; the pose table of `Avatar` also gives 0.6 for fall flying and spin attack and 0.2 for dying, and the sleeping width was not read); `yaw` = the passenger's present yaw. So for a player leaving a boat `h = (1.9445436 + 0.6000000 + 0.00001) / 2` = **1.2722768**.

| Passenger yaw | Looks toward | `(s, c)` | Escape vector `(ex, ez)` for a player and a boat |
|---|---|---|---|
| 0 | +z | (0, 1) | (0, +1.2722768) |
| 90 | -x | (-1, 0) | (-1.2722768, 0) |
| 180 | -z | (0, -1) | (0, -1.2722768) |
| 270 (or -90) | +x | (1, 0) | (+1.2722768, 0) |
| 45 | -x and +z | (-0.7071068, 0.7071068) | (-1.2722768, +1.2722768) |
| 30 | | (-0.4999723, 0.8660414) | (-0.7344952, +1.2722768) |

The zeros of the first four rows are exact or of magnitude at most 2E-16 in this artifact's table (computed from the table rule above). The last two rows are the two worked values: at 45 degrees both components reach `h`; at 30 degrees `m = 0.8660414`, so `ex = -0.4999723 x 1.2722768 / 0.8660414`.

#### 16.10.2 The rule (`AbstractBoat.getDismountLocationForPassenger`)

Inputs: the boat (position `B`, its box) and the passenger (its width, yaw, and its list of dismount poses). Output: a point, and possibly a new pose of the passenger.

1. **Horizontal point.** `(ex, ez)` = the escape vector of 16.10.1. `px = B.x + ex`, `pz = B.z + ez`. These two values are final: every candidate below has exactly this x and z (they are not moved to a cell centre).
2. **Upper cell and lower cell.** The upper cell `U` is `(floor(px), floor(top), floor(pz))` where `top` is the top of the boat's box (`B.y + 0.5625`). The lower cell `L` is the cell directly below `U`.
3. **Water test.** When the fluid in `L` is in fluid tag `water` (`isWaterAt`: the fluid state of the cell is tested against the tag, whose members are `water` and `flowing_water`, read in `data/minecraft/tags/fluid/water.json`; so source water and flowing water count, and so does a waterlogged block: read for the slab, whose fluid state is source water when its `waterlogged` property is true; that the world's fluid state of a cell is the fluid state of its block state, and the same for other waterloggable blocks, is inferred, Open question 41), nothing more is tried: go to step 7. Only `L` is tested, not `U`.
4. **Candidate points**, at most two, kept in this order:
   - first `U`: `f` = the block floor height of `U` (16.10.3, the form taking a cell: the block's own collision shape, not the non-climbable shape of 4.6). When `isBlockFloorValid(f)` (finite and below 1, 4.6) the point `(px, U.y + f, pz)` is a candidate; otherwise `U` gives none;
   - then `L`, in the same way: the point `(px, L.y + f', pz)` with `f'` the block floor height of `L`, when that is valid.

   "Kept" means the whole point is kept; a cell whose floor height is not valid contributes nothing, and the other cell is still examined. The list can be empty.
5. **Search order.** The passenger's dismount poses are taken in their order (16.10.5) as the **outer** loop, the candidate points in their order as the **inner** loop: first pose at the `U` point, first pose at the `L` point, second pose at the `U` point, and so on.
6. **Test.** For a pose and a point: the passenger's box for that pose (16.10.5) is placed with its bottom centre at the point, and `canDismountTo` (4.6) is asked: no non-empty block collision shape may intersect the box, and the box must be inside the world border. Only blocks are tested: entities, the boat among them, do not block. On the first success the passenger's pose is **set** to that pose (`setPose`) and the point is the result.
7. **Fallback.** When step 3 found water, the list is empty, or no pair passed: the result is the base vehicle location (16.10.6). The passenger's pose is not touched on this path.

Consequences worth stating (all inferred from the steps above and the block shapes of Open question 40). The upper cell is level with the top of the boat: for a floating boat (y about 62.52 on water cells of y 62) `U` is at y 63 and `L` is the water-level cell at y 62. A candidate over open water therefore always ends on the boat. On land beside the water, `U` is normally air over a full block: floor height 0, the point is at the block's top. The `L` candidate matters when `L` holds a low block (a bottom slab in `L` gives the point `L.y + 0.5`) or is empty over a full block one further down (the point `L.y`).

#### 16.10.3 The block floor height (`BlockGetter.getBlockFloorHeight`)

It answers "how high above the bottom of this cell is the surface one would stand on", as a double, and has two forms.

**General form** (a shape for the cell, and a way to get the shape of the cell below, which is asked for only when needed):

| The cell's shape | Result |
|---|---|
| not empty | the greatest y of the shape (its top, in cell units), whatever is below |
| empty, and the top `t` of the shape below is at least 1 | `t - 1` (0 for a full block below; 0.5 for a shape below that rises to 1.5) |
| empty, and the shape below is lower than 1 or empty | **negative infinity** (the double value, not a number such as -1): there is no floor |

**Form taking a cell** (the one the boat uses): the general form with the block's **collision shape** in that cell (context-free) and the collision shape of the block in the cell below.

Only one cell below is ever consulted; the search does not go further down. With `isBlockFloorValid` (finite and below 1):

| Cell holds | Cell below holds | Floor height | Valid |
|---|---|---|---|
| nothing with collision (air, water, grass plants) | full block | 0 | yes |
| nothing with collision | bottom slab, or nothing with collision | negative infinity | no |
| nothing with collision | top slab (top at 1) | 0 | yes |
| nothing with collision | shape rising to 1.5 | 0.5 | yes |
| full block | anything | 1.0 | no (not below 1) |
| bottom slab | anything | 0.5 | yes |
| top slab | anything | 1.0 | no |

The minecart rule of 4.6 and `findSafeDismountLocation` use the general form with `nonClimbableShape` for both shapes; the boat does not.

The top of an empty shape was not read (Open question 38); the third row of the first table holds for any value below 1 (inferred). The second table applies the rule to shapes by their top: the collision shapes of the named blocks (a full block's top at 1, a bottom slab's at 0.5, a top slab's at 1, which blocks have no collision) were not read in this round and come from the block shape documents (Open question 40).

#### 16.10.4 `Vec3.upFromBottomCenterOf(cell, dy)`

The point `(cell.x + 0.5, cell.y + dy, cell.z + 0.5)`: the centre of the cell's bottom face raised by `dy`. The boat's rule does **not** use it (its points keep `px` and `pz`); the minecart rule and `findSafeDismountLocation` of 4.6 do.

#### 16.10.5 Dismount poses and their boxes (`getDismountPoses`, `getLocalBoundsForPose`)

| Entity | Poses, in order |
|---|---|
| Player (`Player`) | `STANDING`, `CROUCHING`, `SWIMMING` |
| Any other living entity (`LivingEntity`) | `STANDING` only. No other class replaces the list: every class of the jar was searched and only `LivingEntity` and `Player` declare `getDismountPoses` |

The box of a pose is `width` wide in x and z, centred on the point (from `-width / 2` to `+width / 2`), and reaches from the point's y up to `y + height`.

| Player pose | Width | Height |
|---|---|---|
| `STANDING` | 0.6 | 1.8 |
| `CROUCHING` | 0.6 | 1.5 |
| `SWIMMING` | 0.6 | 0.6 |

(`Avatar`, the pose table; the values are floats widened to doubles.) For another living entity the box is its type's width and height. Both are multiplied by the entity's scale, and the generic one also by its age scale (Open question 36); at scale 1.0 the table holds.

So a player gets up to six tests: standing, then crouching, then swimming, each at the `U` point and then the `L` point. A player that only fits crouched or prone is given that pose by the server; from the next tick its normal pose update (53) applies (inferred: the pose update was not read in this round).

#### 16.10.6 The base vehicle location (`Entity.getDismountLocationForPassenger`)

Confirmed as 16.4 states it: `(vehicle x, the top of the vehicle's box, vehicle z)`, for a boat `(B.x, B.y + 0.5625, B.z)`. `VehicleEntity` does not replace it (its member list was read), so the boat's fallback is this point. No block or collision test is made for it and no pose is set.

#### 16.10.7 Worked example

A boat at `B` = (10.5, 62.523, 10.5) floats on a pool whose water cells are at y 62. The player (width 0.6, scale 1.0) has yaw 90 when the ride ends.

- Escape vector: `h` = 1.2722768, yaw 90 looks toward -x: `(ex, ez)` = (-1.2722768, 0).
- Point: `px` = 10.5 - 1.2722768 = **9.2277232**, `pz` = **10.5**.
- Top of the boat's box: 62.523 + 0.5625 = 63.0855. Upper cell `U` = (9, 63, 10); lower cell `L` = (9, 62, 10).

Note the reach: from the centre of cell x = 10 the point lands in cell x = 9, the cell **next to** the boat's cell, not two cells away. A grass block two cells toward -x (x = 8, top at y 63) with water at x = 9 is therefore not reached: that layout is case (a).

**(a) `L` is a water cell** (open water at (9, 62, 10); also the layout "grass at x = 8, water elsewhere"). Step 3 finds water; no candidate is built. Result: the base vehicle location **(10.5, 63.0855, 10.5)**, the pose is not set by this rule.

**(b) `L` is a solid block with air above** (the grass block is at (9, 62, 10), its top at y 63; (9, 63, 10) and (9, 64, 10) are air). Step 3: no water in `L`. Candidates: `U` is empty over a full block, floor height 0, valid, point (9.2277232, 63.0, 10.5); `L` is a full block, floor height 1.0, not valid, no second point. First pair: `STANDING` at that point. The box spans x 8.9277232 to 9.5277232, y 63.0 to 64.8, z 10.2 to 10.8, which touches the cells x 8 and 9, y 63 and 64, z 10. With those cells free of collision the test passes. Result: **(9.2277232, 63.0, 10.5)**, pose **`STANDING`**. If (8, 63, 10) held a full block, the standing, crouching and swimming boxes would all intersect it (they share the same x range and all start at y 63.0), and the result would be the fallback of (a). If only (8, 64, 10) held a full block, the standing box (to y 64.8) and the crouching box (to y 64.5) would intersect it but the swimming box (y 63.0 to 63.6) would not reach cell y 64: the result would be (9.2277232, 63.0, 10.5) with pose `SWIMMING`, as in V36.

The packets that carry the result are those of 16.4 steps 4 and 6.

#### 16.10.8 Validation

| # | Check | Expected |
|---|---|---|
| V32 | Escape vector, boat and player, yaw 0, 90, 180, 270 | (0, +1.2722768), (-1.2722768, 0), (0, -1.2722768), (+1.2722768, 0), the zeros to within 0.0003 |
| V33 | Escape vector, yaw 45 and yaw 30 | (-1.2722768, +1.2722768) and (-0.7344952, +1.2722768) |
| V34 | Boat at (10.5, 62.523, 10.5), yaw 90, water at (9, 62, 10) | (10.5, 63.0855, 10.5), pose unchanged |
| V35 | The same, full block at (9, 62, 10); air at (9, 63, 10), (9, 64, 10), (8, 63, 10) and (8, 64, 10); (8, 62, 10) is water (its content does not matter here: the box starts at y 63.0) | (9.2277232, 63.0, 10.5), `STANDING` |
| V36 | The same as V35 (same cells at x = 8: water at (8, 62, 10), air at (8, 63, 10) and (8, 64, 10)) with a full block at (9, 64, 10) in place of the air (headroom 1.0) | (9.2277232, 63.0, 10.5), `SWIMMING` (standing 1.8 and crouching 1.5 do not fit, 0.6 does) |
| V37 | The same as V34 but: bottom slab (not waterlogged) at (9, 62, 10) over a full block at (9, 61, 10); air at (9, 63, 10), (9, 64, 10), (8, 63, 10) and (8, 64, 10); (8, 62, 10) holds nothing with collision (water) | `U` gives no candidate (empty over a shape lower than 1); `L` gives (9.2277232, 62.5, 10.5), `STANDING` (the box spans x 8.9277232 to 9.5277232 and y 62.5 to 64.3, so it reaches into cell (8, 62, 10), which must be free of collision) |
| V37b | The same as V37 with a full block at (8, 62, 10) | fallback (10.5, 63.0855, 10.5), pose unchanged: the standing, crouching and swimming boxes at the `L` point all start at y 62.5 with the same x range and intersect that block, and `U` gives no candidate |
| V38 | The same as V34 but a waterlogged bottom slab at (9, 62, 10) | fallback (10.5, 63.0855, 10.5): the fluid of `L` is water (inferred for the step from the slab's fluid state to the world's fluid state of the cell, Open question 41) |
| V39 | Floor height of an empty cell over an empty cell | negative infinity, not valid |
| V40 | A chest raft in place of the boat in V35 | the same result |
