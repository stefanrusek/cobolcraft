# Play phase: serverbound packets (ids 0–68)

This document covers every packet the client sends to the server in the **play** phase. Packet ids follow
registration order in `net.minecraft.network.protocol.game.GameProtocols` (the serverbound template,
`lambda$static$1`). That method registers 69 packets in a straight line with no conditional registration, so the ids
are fixed. Two entries have context-dependent decoders (ids 0x0F and 0x39). Their sections describe them.

Packets from the shared "common" package (`net.minecraft.network.protocol.common.*`) have the same layout as in
the configuration phase. Their entries here give only the id and point to [03-configuration.md](03-configuration.md).

Unless a section says otherwise:

- "Enum X" is a VarInt holding the constant's ordinal. Where the codec is an id mapper (`ByteBufCodecs.idMapper`),
  the id equals the ordinal for every enum in this file. The id mapper's out-of-range behaviour is given with the enum.
- "Position" is the packed-Long block position described in [00-data-types.md](00-data-types.md).
- "String(max N)" limits the length in characters. A plain `readUtf()` with no argument uses max 32767.
- A "Container id" is a VarInt (`FriendlyByteBuf.readContainerId` reads a VarInt).
- A "Prefixed Array" with a stated maximum makes the decoder reject a count above that maximum.

---

## 0x00 (0) Serverbound Accept Teleportation (ServerboundAcceptTeleportationPacket)

This packet confirms a clientbound Player Position (teleport) packet. The client sends it after applying the
teleport and includes the position and rotation that resulted.

| Field | Type | Notes |
|---|---|---|
| Teleport id | VarInt | Echo of the id in the clientbound Player Position packet. |
| X | Double | Player's absolute position after the teleport was applied. |
| Y | Double | |
| Z | Double | |
| Yaw (yRot) | Float | Degrees. |
| Pitch (xRot) | Float | Degrees. |

On a matching id, the server first requires an awaited position and values that pass `containsInvalidValues` (an
awaited position is missing, or X, Y or Z is NaN, or yaw or pitch is not finite: the server disconnects with
`multiplayer.disconnect.invalid_player_movement`); then it snaps the player to its own awaited position (keeping its own
rotation), takes that position as the last good one, clears the player's changing-dimension flag (`hasChangedDimension`; the speed test and the moved-wrongly test of 53 section 10.3 rules 5 and 6 skip a player who is still flagged; see 39), clears the awaited position and runs its normal movement handling
with the values in this packet (on-ground false, horizontal collision false). A packet whose id does not match is
ignored. The validity test is the same one the movement packets use and has no range limit: see "Movement values: the
validity test and the server's log lines" below.

## 0x01 (1) Serverbound Attack (ServerboundAttackPacket)

| Field | Type | Notes |
|---|---|---|
| Entity id | VarInt | Network entity id of the entity being attacked. |

## 0x02 (2) Serverbound Block Entity Tag Query (ServerboundBlockEntityTagQueryPacket)

| Field | Type | Notes |
|---|---|---|
| Transaction id | VarInt | Echoed in the clientbound Tag Query response. |
| Location | Position | Block entity to query. |

## 0x03 (3) Serverbound Bundle Item Selected (ServerboundSelectBundleItemPacket)

| Field | Type | Notes |
|---|---|---|
| Slot id | VarInt | Inventory slot that holds the bundle. |
| Selected item index | VarInt | Must be ≥ 0, or exactly −1 (no selection). Any other negative value makes the constructor throw, and the packet fails to decode. |

## 0x04 (4) Serverbound Change Difficulty (ServerboundChangeDifficultyPacket)

| Field | Type | Notes |
|---|---|---|
| Difficulty | Enum Difficulty (VarInt id) | 0 peaceful, 1 easy, 2 normal, 3 hard. The id mapper **wraps** out-of-range values (modulo). |

## 0x05 (5) Serverbound Change Game Mode (ServerboundChangeGameModePacket)

| Field | Type | Notes |
|---|---|---|
| Game mode | Enum GameType (VarInt id) | 0 survival, 1 creative, 2 adventure, 3 spectator. An out-of-range value maps to 0. |

## 0x06 (6) Serverbound Chat Ack (ServerboundChatAckPacket)

| Field | Type | Notes |
|---|---|---|
| Offset | VarInt | Number of received signed chat messages being acknowledged since the last acknowledgement. See "Signed chat". |

The vanilla client sends this packet only while its pending-acknowledgement offset is above 64, so that the server's
tracked list does not grow without bound. The client also sends it on entering configuration. If the server rejects the
offset (negative, or larger than the number of tracked messages), it logs an error and disconnects.

## 0x07 (7) Serverbound Chat Command (ServerboundChatCommandPacket)

This is an unsigned command, the form used when no argument needs a signature.

| Field | Type | Notes |
|---|---|---|
| Command | String(max 32767) | Command text without the leading `/`. |

## 0x08 (8) Serverbound Chat Command Signed (ServerboundChatCommandSignedPacket)

| Field | Type | Notes |
|---|---|---|
| Command | String(max 32767) | Without the leading `/`. Uses `ByteBufCodecs.STRING_UTF8`. |
| Timestamp | Long | `Instant` as milliseconds since the Unix epoch. |
| Salt | Long | Random salt used in each argument signature. |
| Argument signatures | ArgumentSignatures | See "Composite types introduced here". |
| Last seen messages | LastSeenMessagesUpdate | See "Composite types introduced here". |

## 0x09 (9) Serverbound Chat (ServerboundChatPacket)

| Field | Type | Notes |
|---|---|---|
| Message | String(max 256) | Chat text. |
| Timestamp | Long | `Instant` as milliseconds since the Unix epoch. |
| Salt | Long | |
| Signature | Optional MessageSignature | Boolean present flag, then exactly 256 raw bytes. Absent for unsigned chat. |
| Last seen messages | LastSeenMessagesUpdate | |

## 0x0A (10) Serverbound Chat Session Update (ServerboundChatSessionUpdatePacket)

This packet announces the client's chat-signing session and public key.

| Field | Type | Notes |
|---|---|---|
| Session id | UUID | Random per session. The client generates it with `UUID.randomUUID`. |
| Public key | ProfilePublicKeyData | See "Composite types introduced here". |

## 0x0B (11) Serverbound Chunk Batch Received (ServerboundChunkBatchReceivedPacket)

This packet acknowledges a clientbound Chunk Batch Finished packet.

| Field | Type | Notes |
|---|---|---|
| Desired chunks per tick | Float | Client's requested chunk send rate. The server clamps it to 0.01–64.0, and NaN becomes 0.01. |

The server's chunk sender starts at 9.0 chunks/tick and allows **one** unacknowledged batch. After the first
acknowledgement, the allowance rises to 10 unacknowledged batches. If the client never acknowledges, the server stops
sending chunks after the first batch.

## 0x0C (12) Serverbound Client Command (ServerboundClientCommandPacket)

| Field | Type | Notes |
|---|---|---|
| Action | Enum (VarInt ordinal) | 0 `PERFORM_RESPAWN`, 1 `REQUEST_STATS`, 2 `REQUEST_GAMERULE_VALUES`. |

## 0x0D (13) Serverbound Client Tick End (ServerboundClientTickEndPacket)

This packet has no fields (a unit codec). The vanilla client sends it at the end of every client tick while connected
and not paused (`Minecraft.tick`). The server uses it to close its per-tick movement bookkeeping: it clears the
"received movement / position this tick" flags, and if no movement arrived it sets the player's known movement to
zero.

## 0x0E (14) Serverbound Client Information (ServerboundClientInformationPacket)

Common packet. See [03-configuration.md](03-configuration.md).

## 0x0F (15) Serverbound Command Suggestion (ServerboundCommandSuggestionPacket)

| Field | Type | Notes |
|---|---|---|
| Transaction id | VarInt | Echoed in the clientbound Command Suggestions response. |
| Text | String(max 32500 or 256) | Partial command text. |

The codec depends on the context (`GameProtocols.dispatchCodec`). If the server context allows the player to use
command blocks, the decoder accepts up to 32500 characters. Otherwise it uses a "chat-only" decoder limited to
256 characters, and a decode failure raises `SkipPacketDecoderException`, so the packet is **dropped silently** rather
than disconnecting. The encoder always uses the 32500 limit.

## 0x10 (16) Serverbound Configuration Acknowledged (ServerboundConfigurationAcknowledgedPacket)

This packet has no fields (a unit codec). The client sends it in reply to the clientbound Start Configuration packet.
After sending it, the client switches its outbound protocol to configuration (see [01-transport.md](01-transport.md)).

## 0x11 (17) Serverbound Container Button Click (ServerboundContainerButtonClickPacket)

| Field | Type | Notes |
|---|---|---|
| Container id | VarInt | |
| Button id | VarInt | Meaning depends on the open menu. |

## 0x12 (18) Serverbound Container Click (ServerboundContainerClickPacket)

| Field | Type | Notes |
|---|---|---|
| Container id | VarInt | |
| State id | VarInt | Last state id the client received for this container. |
| Slot | Short | Clicked slot index (signed 16-bit; −999 means a click outside the window: `AbstractContainerMenu.SLOT_CLICKED_OUTSIDE`). |
| Button | Byte | Mouse button or hotbar key, interpreted with the click type. |
| Click type | Enum ContainerInput (VarInt id) | 0 `PICKUP`, 1 `QUICK_MOVE`, 2 `SWAP`, 3 `CLONE`, 4 `THROW`, 5 `QUICK_CRAFT`, 6 `PICKUP_ALL`. An out-of-range value maps to 0. |
| Changed slots | Prefixed Map of Short → HashedStack, max 128 | VarInt count (≤ 128), then that many (slot: Short, predicted contents: HashedStack) pairs. |
| Carried item | HashedStack | Client's predicted cursor stack. |

`HashedStack` is the hashed item-stack form defined in [00-data-types.md](00-data-types.md). The client does not send
full item data here. It sends the item id, the count, and a CRC-style hash of each data component in the patch, so
the server can detect a misprediction. The summary below is for convenience, and the data-types file is normative:

| Part | Type | Notes |
|---|---|---|
| Present | Boolean | False means the empty stack, and nothing follows. |
| Item | VarInt | Item registry id (`holderRegistry(ITEM)`: registry id only, with no inline form). |
| Count | VarInt | |
| Added components | Prefixed Array (max 256) of (VarInt, Int) | Data-component-type registry id and 32-bit hash of that component's value. |
| Removed components | Prefixed Array (max 256) of VarInt | Data-component-type registry ids. |

## 0x13 (19) Serverbound Container Close (ServerboundContainerClosePacket)

| Field | Type | Notes |
|---|---|---|
| Container id | VarInt | |

## 0x14 (20) Serverbound Container Slot State Changed (ServerboundContainerSlotStateChangedPacket)

| Field | Type | Notes |
|---|---|---|
| Slot id | VarInt | |
| Container id | VarInt | |
| New state | Boolean | Enabled or disabled state of a toggleable slot. |

## 0x15 (21) Serverbound Cookie Response (ServerboundCookieResponsePacket)

This is the cookie packet (package `protocol.cookie`). Its layout is the same as in login and configuration. See
[02-handshake-status-login.md](02-handshake-status-login.md).

| Field | Type | Notes |
|---|---|---|
| Key | Identifier | |
| Payload | Optional ByteArray(VarInt len, max 5120) | Boolean present flag (nullable), then the bytes. |

## 0x16 (22) Serverbound Custom Payload (ServerboundCustomPayloadPacket)

Common packet. See [03-configuration.md](03-configuration.md).

## 0x17 (23) Serverbound Debug Subscription Request (ServerboundDebugSubscriptionRequestPacket)

| Field | Type | Notes |
|---|---|---|
| Subscriptions | Prefixed Array (max 32) of VarInt | Registry ids in the `debug_subscription` registry (`ByteBufCodecs.registry`). Decoded into a set. |

## 0x18 (24) Serverbound Edit Book (ServerboundEditBookPacket)

| Field | Type | Notes |
|---|---|---|
| Slot | VarInt | Inventory slot that holds the book. |
| Pages | Prefixed Array (max 100) of String(max 1024) | |
| Title | Optional String(max 32) | Present when signing the book. |

## 0x19 (25) Serverbound Entity Tag Query (ServerboundEntityTagQueryPacket)

| Field | Type | Notes |
|---|---|---|
| Transaction id | VarInt | |
| Entity id | VarInt | |

## 0x1A (26) Serverbound Interact (ServerboundInteractPacket)

This packet is a use or interaction on an entity. Attacks have their own packet (0x01).

| Field | Type | Notes |
|---|---|---|
| Entity id | VarInt | |
| Hand | Enum InteractionHand (VarInt id) | 0 main hand, 1 off hand. An out-of-range value maps to 0. |
| Location | LpVec3 | Interaction point, encoded with the low-precision vector codec (`Vec3.LP_STREAM_CODEC`). See "Composite types introduced here". |
| Using secondary action | Boolean | Sneak state. |

## 0x1B (27) Serverbound Jigsaw Generate (ServerboundJigsawGeneratePacket)

| Field | Type | Notes |
|---|---|---|
| Location | Position | |
| Levels | VarInt | |
| Keep jigsaws | Boolean | |

## 0x1C (28) Serverbound Keep Alive (ServerboundKeepAlivePacket)

Common packet. See [03-configuration.md](03-configuration.md). The client must echo the Long id from the clientbound
Keep Alive. See "Minimum required serverbound traffic".

## 0x1D (29) Serverbound Lock Difficulty (ServerboundLockDifficultyPacket)

| Field | Type | Notes |
|---|---|---|
| Locked | Boolean | |

## 0x1E (30) Serverbound Move Player Pos (ServerboundMovePlayerPacket$Pos)

| Field | Type | Notes |
|---|---|---|
| X | Double | Feet position. |
| Y | Double | |
| Z | Double | |
| Flags | UByte | MoveFlags: see below. |

**MoveFlags** (all four move packets): the encoder writes a byte and the decoder reads it as unsigned.

| Bit (mask) | Meaning |
|---|---|
| 0 (0x01) | On ground. |
| 1 (0x02) | Horizontal collision. |
| 2–7 | Not used. The client writes 0, and the decoder ignores them. |

## 0x1F (31) Serverbound Move Player Pos Rot (ServerboundMovePlayerPacket$PosRot)

| Field | Type | Notes |
|---|---|---|
| X | Double | |
| Y | Double | |
| Z | Double | |
| Yaw (yRot) | Float | Degrees. |
| Pitch (xRot) | Float | Degrees. |
| Flags | UByte | MoveFlags. |

## 0x20 (32) Serverbound Move Player Rot (ServerboundMovePlayerPacket$Rot)

| Field | Type | Notes |
|---|---|---|
| Yaw (yRot) | Float | |
| Pitch (xRot) | Float | |
| Flags | UByte | MoveFlags. |

## 0x21 (33) Serverbound Move Player Status Only (ServerboundMovePlayerPacket$StatusOnly)

| Field | Type | Notes |
|---|---|---|
| Flags | UByte | MoveFlags. |

The vanilla client (`LocalPlayer.sendChanges`, then `sendPosition`) picks the variant once per client tick, for a player
that is not a passenger and is the camera entity, comparing with the values it **last sent**. Until the client counts
itself as loaded, `sendChanges` returns at once: nothing is sent and the reminder counter does not advance. A position
is due when the squared distance from the last sent position is above the square of 2.0E-4 (4.0E-8, so a distance above
0.0002), or when the reminder counter, raised by 1 on each of these calls, has reached 20. A rotation is due when yaw or
pitch differs. Both due: Pos Rot. Position only: Pos. Rotation only: Rot. Neither, but the on-ground or
horizontal-collision flag differs from the last tick's: Status Only. Otherwise nothing. A sent position is stored and
zeroes the counter; a sent rotation is stored; the two flags are stored every time. (corrected in the feature 003 round
against the jar: an earlier text compared the squared distance with 2.0E-4 itself.)

## 0x22 (34) Serverbound Move Vehicle (ServerboundMoveVehiclePacket)

| Field | Type | Notes |
|---|---|---|
| X | Double | `PositionAndRotation`: Vec3 as three Doubles … |
| Y | Double | |
| Z | Double | |
| Yaw | Float | … then yaw … |
| Pitch | Float | … then pitch. |
| On ground | Boolean | |

## 0x23 (35) Serverbound Paddle Boat (ServerboundPaddleBoatPacket)

| Field | Type | Notes |
|---|---|---|
| Left paddle | Boolean | |
| Right paddle | Boolean | |

## 0x24 (36) Serverbound Pick Item From Block (ServerboundPickItemFromBlockPacket)

| Field | Type | Notes |
|---|---|---|
| Location | Position | |
| Include data | Boolean | |

## 0x25 (37) Serverbound Pick Item From Entity (ServerboundPickItemFromEntityPacket)

| Field | Type | Notes |
|---|---|---|
| Entity id | VarInt | |
| Include data | Boolean | |

## 0x26 (38) Serverbound Ping Request (ServerboundPingRequestPacket)

This is the ping packet (package `protocol.ping`), the same packet as in the status phase. See
[02-handshake-status-login.md](02-handshake-status-login.md).

| Field | Type | Notes |
|---|---|---|
| Time | Long | Echoed by the clientbound Pong Response. |

## 0x27 (39) Serverbound Place Recipe (ServerboundPlaceRecipePacket)

| Field | Type | Notes |
|---|---|---|
| Container id | VarInt | |
| Recipe | VarInt | `RecipeDisplayId`: an index the server assigned in its recipe-book packets. |
| Use max items | Boolean | |

## 0x28 (40) Serverbound Player Abilities (ServerboundPlayerAbilitiesPacket)

| Field | Type | Notes |
|---|---|---|
| Flags | Byte | Only bit 0x02 (flying) is written and read. Other bits are ignored. |

## 0x29 (41) Serverbound Player Action (ServerboundPlayerActionPacket)

| Field | Type | Notes |
|---|---|---|
| Action | Enum (VarInt ordinal) | See table below. |
| Location | Position | Target block. The client still sends it for non-block actions. |
| Face | UByte | Direction 3D data value: 0 down, 1 up, 2 north, 3 south, 4 west, 5 east. The decoder takes the absolute value modulo 6. |
| Sequence | VarInt | Block-change sequence number. The server acknowledges it with the clientbound Block Changed Ack. |

| Ordinal | Action |
|---|---|
| 0 | `START_DESTROY_BLOCK` |
| 1 | `CHANGE_DESTROY_DIRECTION` |
| 2 | `ABORT_DESTROY_BLOCK` |
| 3 | `STOP_DESTROY_BLOCK` |
| 4 | `DROP_ALL_ITEMS` |
| 5 | `DROP_ITEM` |
| 6 | `RELEASE_USE_ITEM` |
| 7 | `SWAP_ITEM_WITH_OFFHAND` |
| 8 | `STAB` |

## 0x2A (42) Serverbound Player Command (ServerboundPlayerCommandPacket)

| Field | Type | Notes |
|---|---|---|
| Entity id | VarInt | The player's own entity id. |
| Action | Enum (VarInt ordinal) | 0 `STOP_SLEEPING`, 1 `START_SPRINTING`, 2 `STOP_SPRINTING`, 3 `START_RIDING_JUMP`, 4 `STOP_RIDING_JUMP`, 5 `OPEN_INVENTORY`, 6 `START_FALL_FLYING`. |
| Data | VarInt | Extra value. Used with riding jump as jump strength (inferred). Otherwise 0. |

## 0x2B (43) Serverbound Player Input (ServerboundPlayerInputPacket)

| Field | Type | Notes |
|---|---|---|
| Input | Byte | Bit flags. See below. |

| Mask | Key held |
|---|---|
| 0x01 | Forward |
| 0x02 | Backward |
| 0x04 | Left |
| 0x08 | Right |
| 0x10 | Jump |
| 0x20 | Shift (sneak) |
| 0x40 | Sprint |

## 0x2C (44) Serverbound Player Loaded (ServerboundPlayerLoadedPacket)

This packet has no fields (a unit codec). The client sends it once, when its level-load tracker reports the level ready
after joining or respawning (`ClientPacketListener.tick`, then `notifyPlayerLoaded`). See "Minimum required
serverbound traffic".

## 0x2D (45) Serverbound Pong (ServerboundPongPacket)

Common packet. See [03-configuration.md](03-configuration.md).

## 0x2E (46) Serverbound Punch (ServerboundPunchPacket)

This packet has no fields (a unit codec).

## 0x2F (47) Serverbound Recipe Book Change Settings (ServerboundRecipeBookChangeSettingsPacket)

| Field | Type | Notes |
|---|---|---|
| Book type | Enum RecipeBookType (VarInt ordinal) | 0 crafting, 1 furnace, 2 blast furnace, 3 smoker. |
| Is open | Boolean | |
| Is filtering | Boolean | |

## 0x30 (48) Serverbound Recipe Book Seen Recipe (ServerboundRecipeBookSeenRecipePacket)

| Field | Type | Notes |
|---|---|---|
| Recipe | VarInt | `RecipeDisplayId` index. |

## 0x31 (49) Serverbound Rename Item (ServerboundRenameItemPacket)

| Field | Type | Notes |
|---|---|---|
| Name | String(max 32767) | |

## 0x32 (50) Serverbound Resource Pack (ServerboundResourcePackPacket)

Common packet. See [03-configuration.md](03-configuration.md).

## 0x33 (51) Serverbound Seen Advancements (ServerboundSeenAdvancementsPacket)

| Field | Type | Notes |
|---|---|---|
| Action | Enum (VarInt ordinal) | 0 `OPENED_TAB`, 1 `CLOSED_SCREEN`. |
| Tab | Identifier | **Present only when Action = 0 (`OPENED_TAB`).** |

## 0x34 (52) Serverbound Select Trade (ServerboundSelectTradePacket)

| Field | Type | Notes |
|---|---|---|
| Selected offer | VarInt | Index into the merchant's offer list. |

## 0x35 (53) Serverbound Set Beacon (ServerboundSetBeaconPacket)

| Field | Type | Notes |
|---|---|---|
| Primary effect | Optional VarInt | Boolean present flag, then the mob-effect registry id (`holderRegistry(MOB_EFFECT)`: registry id only). |
| Secondary effect | Optional VarInt | Same encoding. |

## 0x36 (54) Serverbound Set Carried Item (ServerboundSetCarriedItemPacket)

| Field | Type | Notes |
|---|---|---|
| Slot | Short | Selected hotbar slot. |

## 0x37 (55) Serverbound Set Command Block (ServerboundSetCommandBlockPacket)

| Field | Type | Notes |
|---|---|---|
| Location | Position | |
| Command | String(max 32767) | |
| Mode | Enum (VarInt ordinal) | 0 `SEQUENCE`, 1 `AUTO`, 2 `REDSTONE`. |
| Flags | Byte | 0x01 track output, 0x02 conditional, 0x04 automatic. |

## 0x38 (56) Serverbound Set Command Minecart (ServerboundSetCommandMinecartPacket)

| Field | Type | Notes |
|---|---|---|
| Entity id | VarInt | |
| Command | String(max 32767) | |
| Track output | Boolean | |

## 0x39 (57) Serverbound Set Creative Mode Slot (ServerboundSetCreativeModeSlotPacket)

| Field | Type | Notes |
|---|---|---|
| Slot | Short | |
| Item | ItemStack (optional form) | `ItemStack.OPTIONAL_UNTRUSTED_STREAM_CODEC` wrapped in `validatedStreamCodec`. A count of 0 means empty. See [00-data-types.md](00-data-types.md). |

This packet is registered with the `HAS_INFINITE_MATERIALS` codec modifier (`GameProtocols$1`). If the server-side
context reports that the player lacks infinite materials, decoding throws `SkipPacketDecoderException` and the
packet is **dropped** without disconnecting. On the encoding side, the matching `SkipPacketEncoderException` means
the client does not send it at all.

## 0x3A (58) Serverbound Set Game Rule (ServerboundSetGameRulePacket)

| Field | Type | Notes |
|---|---|---|
| Entries | Prefixed Array of GameRuleEntry | No explicit maximum. |

GameRuleEntry:

| Field | Type | Notes |
|---|---|---|
| Rule | Identifier | Resource key in the `game_rule` registry (`ResourceKey.streamCodec`: the Identifier only). |
| Value | String(max 32767) | Value as text. |

## 0x3B (59) Serverbound Set Jigsaw Block (ServerboundSetJigsawBlockPacket)

| Field | Type | Notes |
|---|---|---|
| Location | Position | |
| Name | Identifier | |
| Target | Identifier | |
| Pool | Identifier | |
| Final state | String(max 32767) | |
| Joint type | String(max 32767) | Serialized name, `rollable` or `aligned`. An unknown name decodes as `aligned`. |
| Selection priority | VarInt | |
| Placement priority | VarInt | |

## 0x3C (60) Serverbound Set Structure Block (ServerboundSetStructureBlockPacket)

| Field | Type | Notes |
|---|---|---|
| Location | Position | |
| Update type | Enum (VarInt ordinal) | 0 `UPDATE_DATA`, 1 `SAVE_AREA`, 2 `LOAD_AREA`, 3 `SCAN_AREA`. |
| Mode | Enum StructureMode (VarInt ordinal) | 0 save, 1 load, 2 corner, 3 data. |
| Name | String(max 32767) | |
| Offset X | Byte | The decoder clamps it to −48..48. |
| Offset Y | Byte | Clamped −48..48. |
| Offset Z | Byte | Clamped −48..48. |
| Size X | Byte | Clamped 0..48. |
| Size Y | Byte | Clamped 0..48. |
| Size Z | Byte | Clamped 0..48. |
| Mirror | Enum Mirror (VarInt ordinal) | 0 none, 1 left_right, 2 front_back. |
| Rotation | Enum Rotation (VarInt id) | 0 none, 1 clockwise 90, 2 180, 3 counterclockwise 90. The id mapper wraps. |
| Metadata | String(max 128) | |
| Integrity | Float | Clamped 0.0–1.0. |
| Seed | VarLong | |
| Flags | Byte | 0x01 ignore entities, 0x02 show air, 0x04 show bounding box, 0x08 strict. |

## 0x3D (61) Serverbound Set Test Block (ServerboundSetTestBlockPacket)

| Field | Type | Notes |
|---|---|---|
| Location | Position | |
| Mode | Enum TestBlockMode (VarInt id) | 0 start, 1 log, 2 fail, 3 accept. An out-of-range value maps to 0. |
| Message | String(max 32767) | |

## 0x3E (62) Serverbound Sign Update (ServerboundSignUpdatePacket)

| Field | Type | Notes |
|---|---|---|
| Location | Position | |
| Lines | 4 × String(max 384) | **Fixed-size list. No count prefix.** Exactly four strings follow, and the encoder rejects any other count. |
| Side | Enum SignTextSlot (VarInt id) | 0 back, 1 front. An out-of-range value maps to 0. |

## 0x3F (63) Serverbound Spectator Action (ServerboundSpectatorActionPacket)

| Field | Type | Notes |
|---|---|---|
| Spectate entity | OptionalVarInt | A single VarInt. 0 means absent, and n > 0 means entity id n − 1 (`ByteBufCodecs.OPTIONAL_VAR_INT`). |

## 0x40 (64) Serverbound Teleport To Entity (ServerboundTeleportToEntityPacket)

| Field | Type | Notes |
|---|---|---|
| Target | UUID | Entity UUID (spectator teleport). |

## 0x41 (65) Serverbound Test Instance Block Action (ServerboundTestInstanceBlockActionPacket)

| Field | Type | Notes |
|---|---|---|
| Location | Position | |
| Action | Enum (VarInt id) | 0 `INIT`, 1 `QUERY`, 2 `SET`, 3 `RESET`, 4 `SAVE`, 5 `EXPORT`, 6 `RUN`. An out-of-range value maps to 0. |
| Data | TestInstanceData | See "Composite types introduced here". |

## 0x42 (66) Serverbound Use Item On (ServerboundUseItemOnPacket)

| Field | Type | Notes |
|---|---|---|
| Hand | Enum InteractionHand (VarInt id) | 0 main, 1 off. |
| Hit | BlockHitResult | See below. |
| Sequence | VarInt | Block-change sequence number. |

**BlockHitResult** encoding (`BlockHitResult.STREAM_CODEC`):

| Field | Type | Notes |
|---|---|---|
| Block | Position | Block that was hit. |
| Face | Enum Direction (VarInt id) | 0 down, 1 up, 2 north, 3 south, 4 west, 5 east. The id mapper wraps. **This is a VarInt here, but a UByte in Player Action.** |
| Cursor X | Float | Hit point minus the block's integer X. The receiver adds the block coordinate back. Normally 0.0–1.0. |
| Cursor Y | Float | Hit point minus the block's Y. |
| Cursor Z | Float | Hit point minus the block's Z. |
| Inside | Boolean | The hit started inside the block. |
| World border hit | Boolean | |

The "miss" flag of a hit result is not transmitted. The decoder always constructs a non-miss result.

## 0x43 (67) Serverbound Use Item (ServerboundUseItemPacket)

| Field | Type | Notes |
|---|---|---|
| Hand | Enum InteractionHand (VarInt id) | |
| Sequence | VarInt | Block-change sequence number. |
| Yaw (yRot) | Float | Player's rotation at the moment of use. |
| Pitch (xRot) | Float | |

## 0x44 (68) Serverbound Custom Click Action (ServerboundCustomClickActionPacket)

Common packet. See [03-configuration.md](03-configuration.md).

---

## Signed chat

Signed chat applies to packets 0x06, 0x08, 0x09 and 0x0A. This section describes only what the bytecode shows. Servers
that do not enforce secure chat accept unsigned chat: an absent signature in 0x09, and plain 0x07 for commands.

**Session setup.** On each new session, the client generates a random session UUID and sends Chat Session Update
(0x0A) with that UUID and its profile public key data. The data contains the expiry instant, the RSA public key, and
the key signature issued by the account service. The client signs with algorithm `SHA256withRSA` using the private key
of the profile key pair (`LocalChatSession`). A server that enforces secure chat checks the key signature against the
service's key (inferred). A COBOL client without a service-issued key pair therefore cannot satisfy such a server and
should send unsigned chat.

**What a message signature covers.** The signed byte stream is built by `PlayerChatMessage.updateSignature`,
`SignedMessageLink.updateSignature`, `SignedMessageBody.updateSignature` and `LastSeenMessages.updateSignature`. It is
the concatenation of these parts, with all integers big-endian:

| Order | Bytes | Content |
|---|---|---|
| 1 | 4 | Int constant 1 (signature format version). |
| 2 | 16 | Sender UUID (the player's profile UUID), most significant half first. |
| 3 | 16 | Session UUID (from 0x0A). |
| 4 | 4 | Int link index: the message's position in this session's chain. It starts at 0 and increases by one per signed message (inferred from `SignedMessageChain`). |
| 5 | 8 | Long salt (same as the packet's Salt field). |
| 6 | 8 | Long timestamp in **seconds** since the epoch (`Instant.getEpochSecond`). The packet itself carries milliseconds. |
| 7 | 4 | Int byte length of the message text in UTF-8. |
| 8 | n | Message text, UTF-8. |
| 9 | 4 | Int count of last-seen signatures. |
| 10 | 256 × count | Each last-seen message signature, in list order. |

The resulting 256-byte RSA signature is the MessageSignature in 0x09.

**Signed commands (0x08).** The client signs each signable command argument separately
(`ArgumentSignatures.signCommand`). The value that is signed is the argument's text, used as the message text in the
structure above, together with the packet's timestamp, salt and last-seen list (inferred). Each argument signature is
sent with the argument's name (max 16 chars). At most 8 arguments can be signed.

**Last-seen tracking.** The server keeps a window of 20 tracked messages. In LastSeenMessagesUpdate:

- Offset: the number of new messages the client has received since its last update. The server discards that many
  entries from the front of its tracking list.
- Acknowledged: a 20-bit set over that window that marks which messages the client has seen. A set bit for an
  untracked slot is an error.
- Checksum: a one-byte check over the acknowledged signatures. It starts with h = 1. For each acknowledged signature in
  order, h = 31·h + H, where H is the standard Java `Arrays.hashCode` of the 256 signed bytes, computed with 32-bit
  wrap-around. The checksum is the low byte of h, and 1 is used if that byte is 0. A checksum of 0 (`IGNORE_CHECKSUM`)
  tells the server not to verify it. A mismatch is a validation error, and the server disconnects.

Chat Ack (0x06) carries only an offset. It advances the window without sending a chat message.

---

## Minimum required serverbound traffic

The obligations below come from `ClientPacketListener`, `ClientCommonPacketListenerImpl` and `Minecraft.tick` (what
the vanilla client sends), checked against the server's handlers (`ServerCommonPacketListenerImpl`,
`ServerGamePacketListenerImpl`, `PlayerChunkSender`).

**Keep Alive (0x1C).** This is the one hard requirement for staying connected. The server sends a clientbound Keep Alive
with a Long challenge every 15000 ms. If the previous challenge is still unanswered when the next 15-second interval
arrives, the server disconnects with a timeout. A reply with the wrong id also disconnects. The client must echo each
challenge as soon as it arrives (`handleKeepAlive`).

**Accept Teleportation (0x00).** The server sends a clientbound Player Position on join and on every forced teleport.
The vanilla client replies at once, from `handleMovePlayer`, with the teleport id and the position and rotation it
applied. It does not send a separate Move Player packet for that teleport. Until the server receives a matching Accept
Teleportation, the teleport is unconfirmed:

- a Move Player packet changes only the server's yaw and pitch; its position and flags are discarded;
- a Move Vehicle packet is dropped;
- Use Item On does not use the item or the block (29 section 9.1, steps 9 to 11);
- the teleport is re-sent only from the handlers of Move Player and Move Vehicle (`updateAwaitingTeleport`), when one of
  those packets arrives and **strictly more than 20** server ticks have passed since the last send. With neither packet
  arriving, nothing is re-sent. The re-send is not a copy: it has a new teleport id, no relative flags, zero velocity,
  the awaited position and the server's current yaw and pitch, and it restarts the 20-tick timer.

The connection does not drop, but the player stays where the server put it. A Move Player packet reaches this test only
once the server counts the client as loaded (see Player Loaded below). (corrected in the feature 003 round against the
jar: the teleport is not re-sent every 20 ticks on a timer, and not every effect of a movement packet is ignored.)

**Chunk Batch Received (0x0B).** The server sends chunks in batches framed by Chunk Batch Start / Chunk Batch Finished.
The vanilla client answers each Chunk Batch Finished with Chunk Batch Received (`handleChunkBatchFinished`). Without
this acknowledgement, the server stops after the first batch, so the client would never receive the chunks around
the player. A fixed value such as 9.0 (the server's starting rate) is acceptable (inferred).

**Player Loaded (0x2C).** The vanilla client sends this once per join or respawn, when it considers the level ready.
The server starts a 60-tick "client loaded" timer on join or respawn. While the timer runs and Player Loaded has not
arrived, the server treats the player as not loaded and skips or ignores several kinds of input, including player
input and vehicle movement. When the timer expires, the server treats the player as loaded anyway, so a missing Player
Loaded delays play by about 3 seconds but does not disconnect. Clients should send it promptly once chunks around the
spawn point have arrived.

**Client Tick End (0x0D).** The vanilla client sends this once per client tick, but only when the client has a connection and the game is not paused (read: `Minecraft.tick`, which tests the connection and the `pause` flag). The game counts as paused only when the client hosts an integrated single-player server that is not opened to LAN and an open screen or overlay pauses the game (`Gui.isPausing`: `Screen.isPauseScreen` or `Overlay.isPausing`; the flag is recomputed after each frame in `Minecraft.runTick`); a client connected to a remote server is never paused (57-5 section 1.3 describes the same flag, `Minecraft.isPaused`). It is not needed to stay connected. The server
uses it to reset per-tick movement state, and sending it after each tick's movement packets matches vanilla behavior.

**Configuration Acknowledged (0x10).** When the server sends Start Configuration during play, the client must reply
with Configuration Acknowledged and switch to the configuration protocol. Otherwise the server never moves the
connection back to configuration (see [03-configuration.md](03-configuration.md)).

**Pong (0x2D), Cookie Response (0x15), Resource Pack (0x32).** These answer the matching clientbound requests. The
vanilla client always answers them (`ClientCommonPacketListenerImpl.handlePing`, `handleRequestCookie`,
`handleResourcePackPush`). See 02 and 03 for each request's semantics.

**Movement.** No movement packet is required to stay connected. The vanilla client sends a position packet at least
every 20 ticks as a reminder, even when standing still.

A minimal join therefore sends: Accept Teleportation for the initial position packet, Chunk Batch Received after each
batch, Player Loaded once the spawn area has loaded, and Keep Alive replies forever after. Client Tick End once per
tick and periodic Move Player Status Only or Pos are recommended for vanilla-like behavior.

---

## Composite types introduced here

### LpVec3
Defined in [00-data-types.md §4.6](00-data-types.md#46-lpvec3-low-precision-velocity-vector).

### MessageSignature

| Field | Type | Notes |
|---|---|---|
| Bytes | 256 raw bytes | Fixed length. No length prefix. |

### LastSeenMessagesUpdate (`LastSeenMessages$Update`)

| Field | Type | Notes |
|---|---|---|
| Offset | VarInt | |
| Acknowledged | FixedBitSet(20) | Exactly 3 bytes (ceil(20/8)), with no prefix. Bit i is bit (i mod 8) of byte (i div 8), least significant bit first (`BitSet.valueOf` order). The encoder rejects a set with a bit at index 20 or higher. |
| Checksum | Byte | See "Signed chat". 0 means "do not verify". |

### ArgumentSignatures

| Field | Type | Notes |
|---|---|---|
| Entries | Prefixed Array (max 8) of ArgumentSignatureEntry | |

ArgumentSignatureEntry:

| Field | Type | Notes |
|---|---|---|
| Argument name | String(max 16) | Name of the command argument node. |
| Signature | MessageSignature | 256 raw bytes. |

### ProfilePublicKeyData (`ProfilePublicKey$Data`)

| Field | Type | Notes |
|---|---|---|
| Expires at | Long | `Instant` as milliseconds since the epoch. |
| Public key | ByteArray(VarInt len, max 512) | The key's `getEncoded()` bytes: X.509 SubjectPublicKeyInfo DER for an RSA key (inferred from the JDK encoding). |
| Key signature | ByteArray(VarInt len, max 4096) | Signature over the key, issued by the account service. |

### TestInstanceData (`TestInstanceBlockEntity$Data`)

| Field | Type | Notes |
|---|---|---|
| Test | Optional Identifier | Resource key in the `test_instance` registry. |
| Size | 3 × VarInt | `Vec3i.STREAM_CODEC`: x, y, z. |
| Rotation | Enum Rotation (VarInt id) | 0 none, 1 cw 90, 2 180, 3 ccw 90. Wraps. |
| Ignore entities | Boolean | |
| Status | Enum (VarInt id) | 0 cleared, 1 running, 2 finished. An out-of-range value maps to 0. |
| Error message | Optional TextComponent | `ComponentSerialization.STREAM_CODEC`. |

### OptionalVarInt

This is a single VarInt `v`. If v is 0, the value is absent. If v > 0, the value is v − 1.

---

## Movement values: the validity test and the server's log lines

Read in `ServerGamePacketListenerImpl` (`containsInvalidValues`, `clampHorizontal`, `clampVertical`,
`handleAcceptTeleportPacket`, `handleMovePlayer`, `handlePlayerPositionChange`, `handleMoveVehicle`, `tick`,
`getMaximumFlyingTicks`). The rules that decide when a move is rejected or corrected are in 53 section 10.3 (player) and
44-7 section 10.4.1 (ridden vehicle); this section gives the validity test, the disconnects and the log texts.

**The validity test.** `containsInvalidValues(x, y, z, yRot, xRot)` returns true ("invalid") when **x, y or z is NaN**, or
when **yRot or xRot is not finite** (NaN, positive infinity or negative infinity). Nothing else is tested: the function has
no world-border, magnitude or range limit, and an **infinite coordinate is not invalid** by this test. A position then
passes through `clampHorizontal` (x and z limited to the range -3.0E7 to 3.0E7) and `clampVertical` (y limited to -2.0E7
to 2.0E7), and rotations pass through `Mth.wrapDegrees`, before they are used. Every finite number of any size is
therefore accepted by the test.

| Packet | When the test runs | On an invalid value |
|---|---|---|
| Accept Teleportation (0x00) | only for a packet whose teleport id equals the awaited id; an awaited position must also exist | disconnect `multiplayer.disconnect.invalid_player_movement` (the same disconnect when the id matches but no position is awaited) |
| Move Player (0x1E to 0x21) | first, before anything else; the fields a variant does not carry are read as 0.0 (position 0, 0, 0, rotation 0, 0), so a packet without position or without rotation is never invalid for that part | `multiplayer.disconnect.invalid_player_movement`; the same disconnect for a second position-carrying packet in one tick (53 section 10.3 rule 1) |
| Move Vehicle (0x22) | first | disconnect `multiplayer.disconnect.invalid_vehicle_movement` |

**Log lines** (all at WARN level in the server log, except the last; `{}` is replaced in order by the arguments, numbers
by the default text of a Java `double`; "plain name" is the entity's display name without formatting). These texts are not
part of the wire protocol; they are listed so that an implementation can produce the same diagnostics.

| Event | Text | Arguments in order |
|---|---|---|
| player moved too fast (53 section 10.3 rule 5) | `{} moved too quickly! {},{},{}` | the player's plain name; then dx, dy, dz = the clamped claimed position minus the position at the start of the tick |
| player moved wrongly (53 section 10.3 rule 6) | `{} moved wrongly!` | the player's plain name |
| ridden vehicle moved too fast (44-7 section 10.4.1 step 4) | `{} (vehicle of {}) moved too quickly! {},{},{}` | the vehicle's plain name; the player's plain name; dx, dy, dz = the clamped claimed position minus the vehicle's position at the start of the tick |
| ridden vehicle moved wrongly (step 5) | `{} (vehicle of {}) moved wrongly! {}` | the vehicle's plain name; the player's plain name; the length of the position error (square root of the squared error that exceeded 0.0625) |
| a vehicle report from a player who is not controlling it (step 2) | `{} was expected to be controlling vehicle {} but was not. Resetting vehicle position.` | the player's plain name; the vehicle's name component `Entity.getName()` passed to the logger as an object, so the log shows its debug form, not its text: for an unnamed vehicle `translation{key='entity.minecraft.<type>', args=[]}` (the entity type's description id; `TranslatableContents.toString` prints `translation{key='<key>', fallback='<f>', args=<list>}`, with the `, fallback='<f>'` clause directly after the key only when the component has a fallback string, which an entity type's description does not); for a custom name, that name component with its click events removed (siblings too), printed as `literal{<name>}` for a literal name, followed by `[style=<style>]`, `[siblings=<list>]` or `[style=<style>,siblings=<list>]` only when the style is not empty or siblings exist |
| floating too long | `{} was kicked for floating too long!` (player) and `{} was kicked for floating a vehicle too long!` (vehicle); each is followed by the disconnect `multiplayer.disconnect.flying` | the player's plain name |
| too many move packets (DEBUG level) | `{} is sending move packets too frequently ({} packets since last tick)` | the player's plain name; the packet count (when it exceeds 5 the count used by the speed test is replaced by 1) |

**Floating limit.** The server counts ticks in which the client's reported movement leaves the player (or the ridden
vehicle) floating (53 section 10.3 rule 7; 44-7 section 10.4.1 step 6). Player count: raised once per server tick of the
connection while the floating flag holds and the player is not sleeping, not a passenger and not dying; a tick that
fails one of those tests clears the flag and the count. Vehicle count: raised once per server tick while the vehicle's own
floating flag holds and the player's root vehicle is controlled by the player; otherwise the vehicle flag and count are
cleared. The kick happens when the count **exceeds** the
maximum `ceil(80 x max(0.08 / g, 1.0))`, where `g` is the gravity of the entity (`getGravity()`: 0.08 for a player gives
80 ticks); an entity whose gravity is below 9.999999747378752E-6 (the float 1.0E-5) is never kicked (the maximum is the
largest int). For a vehicle the count belongs to the controlling passenger and uses the vehicle's gravity.

**Two further rules of the movement checks.** (1) A moved-wrongly comparison never sees a vertical
error: the code zeroes the vertical difference whenever it is greater than -0.5 **or** smaller than 0.5, which every
finite value satisfies, so only the horizontal distance counts, for the player and for the vehicle (53 section 10.3
rule 6 and 44-7 section 10.4.1 step 5 state the same). (2) The player's speed test, with its packet counter, runs only
while `TickRateManager.runsNormally()` holds. That flag is recomputed at every tick of the manager as "not frozen, or the
number of frozen ticks still to run is above 0", so it is also true during a pending `/tick step`: the test is skipped
only while the tick rate is frozen and no step is pending.

## Open questions

1. Resolved: the validity test is specified in "Movement values" above (NaN coordinates and non-finite rotations are
   invalid; there is no range limit).
2. **Argument-signature link indices.** Each signed command argument is probably signed with its own chain link index,
   so the index rises once per argument, but this was inferred and not traced through
   `ClientPacketListener.sendCommand` / `SignedMessageChain$Encoder`. Implementers who need signed commands should
   confirm it.
3. **Player Command "data" field.** Its meaning for actions other than riding jump was not traced. Vanilla appears to
   send 0 for those actions.
4. **Container Click slot −999.** The "outside window" slot value is conventional and was not read from this jar.
5. **Secure-chat enforcement.** This document does not trace how a server that enforces secure chat treats a client
   that never sends Chat Session Update (rejection message versus disconnect).
6. **HashedStack component hash.** The hash function for each component, which the server compares against its own,
   is defined in [00-data-types.md](00-data-types.md) (the `HashedPatchMap$HashGenerator` path) and was not re-derived
   here.
