---
spile: ticket
id: CC-0208
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0207]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0208: An item frame is drawn, gives up its item and breaks with its support

## Summary
An item frame and the item in it are drawn, a Player can take the item out by hitting the frame (the elytra of the
end ship), and the frame breaks and drops when the block it is attached to is broken, as the docs describe for item
frames (docs/protocol/34-entity-models-9-non-living-entities.md section 10;
docs/protocol/44-residual-mob-questions-9-end-bosses-decorations.md sections 5.1 to 5.3).

## User Stories

### As a Player, I want to see an item frame and what is in it, so that I can find the elytra of an end ship

- Given an item frame on a wall with an item in it
- When I look at it
- Then the frame is drawn against the wall and the item is drawn in it, as the docs describe (34-9 section 10)

### As a Player, I want to take the item out of an item frame, so that I can have the elytra of the end ship

- Given the item frame of an end ship, holding an elytra
- When I hit the frame
- Then the elytra drops as an item and the frame stays, empty (44-9 section 5.3, Damage)
- And when I hit the empty frame, the frame breaks and drops as an item (44-9 sections 5.1 and 5.3)
- And when I use an item on an empty frame the item goes into it, and a use on a filled frame turns the item one
  step (44-9 section 5.3, Interaction)

### As a Player, I want an item frame to come off when I break the block behind it, so that it does not hang in the air

- Given an item frame attached to a block
- When the block is broken
- Then the frame breaks and drops, with the item it held, at the frame's next survival check (44-9 sections 5.1 and
  5.3)

## Functional Requirements
- Drawing: docs/protocol/34-entity-models-9-non-living-entities.md section 10 (`ItemFrameRenderer`): the frame model
  (step 1 of the submit: the fake block state of the item frame or glow item frame block with the property `map`),
  then the map or the item (steps 2 to 4), the light of a glow frame.
- Hitting and using: docs/protocol/44-residual-mob-questions-9-end-bosses-decorations.md section 5.3 (Interaction,
  Damage), with the base rules of 5.1 (`hurtServer`, `skipAttackInteraction`, `isPickable` true).
- Support: 44-9 section 5.1 (every tick the counter rises; at 100 it resets and, when `survives()` is false, the
  entity is discarded and drops its item) with the frame's survival rule of 5.3 (no level collision in the pop box;
  the block behind solid, or a diode for a horizontal direction; no other hanging entity of the direction). The same
  check is in docs/protocol/45-entity-nbt-9-bosses-and-decorations.md section 6.4. The painting uses the base rule of
  44-9 section 5.2.
- Saving: docs/protocol/45-entity-nbt-9-bosses-and-decorations.md section 7 (`Item`, `ItemRotation`,
  `ItemDropChance`, `Facing`, `Invisible`, `Fixed`).
- Doc gap: 34-9 section 10 names the frame model as the fake block state resolved "with block display context" and
  drawn with `submitWithZOffset`; no document says which block state definition and model files that state resolves
  to, nor the amount of the z offset (a search of docs/ for `getItemFrameFakeState` and `submitWithZOffset` finds
  34-9 section 10 only).
- Doc gap: the box a client aims at for a frame is the entity's bounding box of 44-9 section 5.3 (depth 0.0625, size
  0.75, centred on the entity position); no document was found that lists which entity types the client's crosshair
  picks beyond `isPickable` true in 44-9 section 5.1.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-04, playing from the release build of the 019-integration worktree, at the item
> frame of an end ship: "found an end city. bugs to report not fix, no shulkers, no dragon head on boat, item frame
> doesn't render, and I can't pop the eltyra out of it , and the item frame doesn't break when the block its attached
> to breaks. might be worth researching the item frame thing". The shulkers and the dragon head are CC-0207. Whether
> the elytra itself was drawn in the place of the frame was not recorded.

Read in the code on 2026-12-04 at 64d4ca68 (nothing was built or run for this ticket):

1. The server creates item frames and sends them.
   - End ship: `ENDCITY-MARKER` handles the `Elytra` prefix with `GENT-ADD-FRAME` (core/src/struct-endcity-place.cob:
     252-264), which asks for `{id: "minecraft:item_frame", Facing, Item: {id: "minecraft:elytra", count: 1}}` at the
     marker cell's centre moved 0.46875 against the facing (core/src/gen-ent.cob:85-125). `GENT-APPLY` makes it with
     `ENTITY-NBT-ONE` when the chunk is installed (core/src/world.cob:177; core/src/gen-ent.cob:236-333), which
     spawns the frame with `DECOR-SPAWN` and stores the item in `PJ-I2` (core/src/entity-data.cob:714-729).
   - By hand: Use Item On with an `item_frame` or `glow_item_frame` item goes from core/src/blocks.cob:598 to
     `DECOR-ITEM-USE` (core/src/decor-44c.cob:67-71, 131-135) and `ITEM-FRAME-PLACE` (core/src/decor-44b.cob:129-195:
     side faces only, a solid block behind, the cell free, no other frame or painting of the direction in it).
   - `/summon`: core/src/summon.cob:690-711 (`Facing`, `Item`, `ItemRotation`).
   - From a save: `ENTITY-NBT-ONE` reads `id`, `Pos`, `Facing` and `Item` of a frame (core/src/entity-data.cob:
     573-584, 604-605, 627-660, 714-729); `ItemRotation`, `Fixed` and `Invisible` are not read there, and a compound
     without `Facing` gives a frame facing south (563). The writer `ENTITY-COMPOUND-KEYS`
     (core/src/entity-data.cob:84-196) writes the base keys of a frame and no `Facing`, `Item` or `ItemRotation`; no
     program of core/src writes those keys for a frame (the header of core/src/entity-nbt-9.cob lists item frames
     under "Not modelled").
   - To the client: Set Entity Data (packet 101) with entry 8 the direction, entry 9 the item stack and entry 10 the
     rotation (`DECOR-DATA-BUILD`, core/src/mob-21-8-9.cob:303-319); sent to the viewers when the state changes
     (`DECOR-DATA-SYNC`, 462-487, called every tick for kinds 11 to 13 by `THROWN-TICK`,
     core/src/thrown-44-use.cob:280-281) and to a new viewer after Add Entity (`ENTITY-EXTRA-NEEDED` and
     `ENTITY-EXTRA-DATA`, core/src/entity-extra.cob:35-39, 80-82; core/src/entities.cob:452).
2. The client draws the item of a frame and no frame.
   - The model rows `item_frame` and `glow_item_frame` have the code F, "draw no model" (client/copy/CLMODELS.cpy:34,
     1984, 1993); the entity mesh skips them (client/src/entities-render.cob:304-306). Step 1 of the 34-9 section 10
     submit (the frame's block model) has no program in client/src.
   - The item: the client keeps entry 9 as the frame's stack (client/src/entities-replica.cob:370-378), entry 8 and
     entry 10 as its direction and rotation (client/src/entities-variant.cob:97-100), and `ENTITY-FRAME-EMIT`
     (client/src/item-held.cob:562-651) draws the stack into the ground item mesh for every frame row with a count
     above 0 (client/src/entities-render.cob:751-756), full bright for a glow frame. A map in a frame is not drawn
     (the header of `ENTITY-FRAME-EMIT`). client/tests/test_entity_frame.cob and client/tests/test_entmodel_34_9_10.cob
     cover the item's placement.
3. The server handles a hit and a use; the client never sends one for a frame.
   - Server, hit: Interact (attack) reaches `DECOR-ATTACK` (core/src/health.cob:1073; core/src/decor-44c.cob:236-274)
     and `ITEM-FRAME-HURT` (core/src/decor-44b.cob:273-333): a filled frame drops its item at the face and stays (a
     creative attacker drops nothing), an empty one drops the frame item and is removed; a fixed frame ignores a
     survival player.
   - Server, use: Interact reaches `DECOR-INTERACT` (core/src/mob-18-8.cob:1652; core/src/decor-44c.cob:184-234) and
     `ITEM-FRAME-INTERACT` (core/src/decor-44b.cob:197-227): the held item goes into an empty frame, a filled frame
     turns by one step (mod 8). core/tests/acc_us16_frames.cob covers placement, filling, turning and hitting.
   - Client: the crosshair takes an entity only when its row has `EN-BOX-ATTACK` 1 (client/src/raycast.cob:196-241).
     `ENTITY-ATTACK-BOX` (client/src/entities-replica.cob:93-122) sets it for a type whose category is not MISC, for
     a player, and for the MISC keys that contain boat, raft, minecart, armor_stand, end_crystal, villager, _golem
     or mannequin. `item_frame`, `glow_item_frame` and `painting` are MISC (content/copy/gen/entities.cpy) and are
     not in that list. The attack and the use of an entity both need `TG-ENTITY-HIT`
     (client/src/controls.cob:93, 139, 143; client/src/hand.cob:31).
   - The box the client would test is the registry size, centred on x and z, from the entity's y up
     (client/src/raycast.cob:213-218; `item_frame` 0.5 x 0.5); the server's reach test uses the same form
     (core/src/health.cob:1044-1065). The frame's position is its box centre (decor-44b.cob:181-183).
4. No rule removes a hanging entity when its support goes. The header of core/src/decor-44b.cob (lines 10-12) lists
   "the 100 tick survival check and the push and move kill" among its gaps, for frames and paintings alike; the tick
   of kinds 11 to 13 is the data sync only (core/src/thrown-44-use.cob:280-281); no program of core/src tests the
   support of a frame or a painting after placement (`ITEM-FRAME-PLACE` and `PAINTING-FITS` test it at placement,
   decor-44b.cob:175-180, 419-424). Breaking a block does not look for hanging entities.
5. The docs: drawing in 34-9 section 10; behaviour in 44-9 sections 5.1 to 5.3; save keys in 45-9 sections 6 and 7;
   the End ship's frame in 36-8 section 9.4; the fixed display transform in 12 (the `fixed` row of the display
   transform table). The gaps are the two under Functional Requirements.

Inferred from the reading, not observed in a run:

- "item frame doesn't render": the frame itself is never drawn, by design of the model row. The elytra should be
  drawn in its place once the client has entry 9; whether it was is not known.
- "I can't pop the eltyra out of it": the client does not aim at a frame, so no Interact packet leaves the client;
  the server's hit and use rules are not reached.
- "doesn't break when the block its attached to breaks": the survival check is not built.
- A frame that is saved and loaded again comes back empty and facing south, because its own keys are not written.

What a fix would have to touch:

- Client: a draw path for the frame's block model (34-9 section 10 step 1), after a clean-room round on the fake
  state's model files and the z offset; client/copy/CLMODELS.cpy rows and client/src/entities-render.cob.
- Client: client/src/entities-replica.cob `ENTITY-ATTACK-BOX` and client/src/raycast.cob, so that frames and
  paintings are aimed at with the box of 44-9 section 5.3 (and 5.4 for a painting).
- Core: the reach test of core/src/health.cob for a hanging entity's box; the 100 tick survival check of 44-9
  section 5.1 for kinds 12 and 13 in the tick of core/src/thrown-44-use.cob with the rules of 5.2 and 5.3 in
  core/src/decor-44b.cob.
- Core: the frame's save keys of 45-9 section 7 in the writer and the reader of core/src/entity-data.cob.
- Tests first for each: client tests for the frame model and the aim, core tests for the survival check and the save
  round trip.
