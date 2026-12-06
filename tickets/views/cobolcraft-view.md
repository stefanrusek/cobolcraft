---
spile: view
project: CobolCraft
---

# CobolCraft view

> Generated, do not hand-edit. Built from the tickets in `tickets/` by `.claude/skills/spile/scripts/view.py`.

## Needs Attention

| ID | Title | Type | Owner | Blocked | PR |
|---|---|---|---|---|---|
| [CC-0001](../CC-0001-client-polish.md) | Client polish: visuals, controls and missing gameplay | feature | stefanrusek |  | 2 |
| [CC-0009](../CC-0009-block-placement-orientation-attachment.md) | Block placement honours orientation and attachment | bug | stefanrusek |  |  |
| [CC-0010](../CC-0010-swim-crawl-mining-target.md) | Mining, placing and attacking while swimming or crawling hit the block in front | bug | stefanrusek |  |  |
| [CC-0011](../CC-0011-stairs-fall-damage.md) | Walking down stairs or an incline fast deals no fall damage | bug | stefanrusek |  |  |
| [CC-0012](../CC-0012-farmland-trample.md) | Farmland turns to dirt when an entity lands on it | bug | stefanrusek |  |  |
| [CC-0013](../CC-0013-tree-flicker.md) | A tree does not flicker while the camera moves | bug | stefanrusek |  |  |
| [CC-0014](../CC-0014-goat-horn-in-hand.md) | A goat horn in the hand is raised to the mouth when used | bug | stefanrusek |  |  |
| [CC-0015](../CC-0015-player-model-scale.md) | Other players and the third-person figure have the vanilla height | bug | stefanrusek |  |  |
| [CC-0016](../CC-0016-item-icon-3d-shading.md) | 3D block icons in slots are shaded per face | bug | stefanrusek |  |  |
| [CC-0017](../CC-0017-use-item-in-air.md) | Boats, bows, shields and other held items start their use from the real window | bug | stefanrusek |  | --- |
| [CC-0018](../CC-0018-skyblock-world-stays-void.md) | A void world stays void around its saved island | bug | stefanrusek |  |  |
| [CC-0021](../CC-0021-block-and-fluid-fixes-on-lanes.md) | Block placement, update and fluid fixes saved on lanes reach the tree | bug | stefanrusek |  | --- |
| [CC-0022](../CC-0022-container-tool-and-ui-fixes-on-lanes.md) | Furnace, brush, recipe book and F3 fixes saved on lanes reach the tree | bug | stefanrusek |  | --- |
| [CC-0023](../CC-0023-superflat-spawn-rates.md) | Superflat worlds spawn slimes and hostile mobs at the standard rates | bug | stefanrusek |  | --- |
| [CC-0026](../CC-0026-single-player-second-process.md) | The single-player world runs in a second process | feature | stefanrusek |  | https://github.com/stefanrusek/cobolcraft/pull/8 |
| [CC-0046](../CC-0046-older-play-test-reports-unverified.md) | Play-test reports of try8 to try11 are checked against a current build | bug | stefanrusek |  | --- |
| [CC-0047](../CC-0047-first-chunk-fill-step-within-tick-budget.md) | The first fill step of a freshly loaded chunk stays inside the per-tick step budget | bug | stefanrusek |  |  |
| [CC-0052](../CC-0052-mob-tick-within-tick-cpu-budget.md) | A mob tick stays inside the per-tick CPU budget however many chunks are loaded | bug | stefanrusek |  |  |
| [CC-0066](../CC-0066-lighting-mode-setting-and-shared-light-pipeline.md) | Lighting mode setting and shared light pipeline | feature | stefanrusek |  | --- |
| [CC-0068](../CC-0068-light-engine-of-doc-32-serves-the-world.md) | The light engine of doc 32 serves the world | feature | stefanrusek |  | --- |
| [CC-0069](../CC-0069-beta-lighting-mode.md) | Beta lighting mode | feature | stefanrusek |  | --- |
| [CC-0070](../CC-0070-renderer-with-several-passes.md) | Renderer with several passes | feature | stefanrusek |  | --- |
| [CC-0071](../CC-0071-vibrant-lighting-mode.md) | Vibrant lighting mode | feature | stefanrusek |  | --- |
| [CC-0074](../CC-0074-integer-expressions-in-the-arithmetic-overlay.md) | Integer expressions in the arithmetic overlay | feature | stefanrusek |  | --- |
| [CC-0079](../CC-0079-the-client-decodes-and-plays-sound-and-music.md) | The client decodes and plays the game's sounds and music | feature | stefanrusek | blocked: [CC-0078] | --- |
| [CC-0080](../CC-0080-test-world-templates.md) | Test programs reuse a world template instead of generating the same world again | feature | stefanrusek |  | --- |
| [CC-0089](../CC-0089-leaves-shed-falling-leaf-particles.md) | Leaves shed falling leaf particles | feature | stefanrusek |  | --- |
| [CC-0091](../CC-0091-ice-faces-beside-flowing-water-render-correctly.md) | Ice surfaces beside flowing water render correctly | bug | stefanrusek |  | --- |
| [CC-0098](../CC-0098-mobs-move-in-every-frame.md) | Mobs move in every frame | bug | stefanrusek |  | --- |
| [CC-0099](../CC-0099-fireflies-rise-from-firefly-bushes.md) | Fireflies rise from firefly bushes | feature | stefanrusek |  | --- |
| [CC-0100](../CC-0100-attacks-show-their-particles.md) | Attacks show their particles | feature | stefanrusek |  | --- |
| [CC-0101](../CC-0101-critical-hits-show-their-particles.md) | Critical hits show their particles | feature | stefanrusek |  | --- |
| [CC-0102](../CC-0102-explosions-show-their-particles.md) | Explosions show their particles | feature | stefanrusek |  | --- |
| [CC-0104](../CC-0104-mobs-turn-their-head-to-look.md) | Mobs turn their head to look | bug | stefanrusek |  | --- |
| [CC-0105](../CC-0105-a-mobs-body-is-drawn-at-its-body-yaw.md) | A mob's body is drawn at its body yaw | bug | stefanrusek |  | --- |
| [CC-0117](../CC-0117-skeletons-carry-a-bow-raise-it-and-draw-before-they-fire.md) | Skeletons carry a bow, raise it and draw before they fire | bug | stefanrusek |  | --- |
| [CC-0118](../CC-0118-zombies-hold-their-arms-as-the-reference-shows-and-swing-when-they-attack.md) | Zombies hold their arms as the reference shows and swing when they attack | bug | stefanrusek |  | --- |
| [CC-0125](../CC-0125-render-list-upload-table-overrun-after-a-respawn.md) | The render list's upload table holds every frame's uploads after a respawn | bug | stefanrusek |  | --- |
| [CC-0126](../CC-0126-render-list-draw-table-holds-a-frame-full-of-section-draws.md) | The render list's draw table holds a frame with more section draws than it has entries | bug | stefanrusek |  | --- |
| [CC-0130](../CC-0130-no-water-is-drawn-inside-a-boat.md) | No water is drawn inside a boat | bug | stefanrusek |  | --- |
| [CC-0131](../CC-0131-the-player-rides-a-boat.md) | The player rides a boat | bug | stefanrusek |  | --- |
| [CC-0132](../CC-0132-the-boat-i-steer-turns-in-every-frame.md) | The boat I steer turns in every frame | bug | stefanrusek |  | --- |
| [CC-0134](../CC-0134-players-stand-on-boats.md) | Players stand on boats | bug | stefanrusek |  | --- |
| [CC-0135](../CC-0135-water-mirror-while-the-view-bobs.md) | The water's mirror image while the view bobs | bug | stefanrusek |  | --- |
| [CC-0140](../CC-0140-bees-parrots-and-allays-fly-at-the-documented-speed.md) | Bees, parrots and allays fly at the documented speed | bug | stefanrusek |  | --- |
| [CC-0145](../CC-0145-water-fog-end-distance-follows-the-water-vision.md) | The water fog's end distance follows the player's water vision | bug | stefanrusek |  | --- |
| [CC-0146](../CC-0146-the-water-overlay-with-the-eyes-under-water.md) | The water overlay with the eyes under water | feature | stefanrusek |  | --- |
| [CC-0155](../CC-0155-boats-and-their-rider-are-as-they-were-after-a-world-is-loaded.md) | Boats and their rider are as they were after a world is loaded | bug | stefanrusek |  | --- |
| [CC-0157](../CC-0157-the-ender-dragon-fight.md) | The ender dragon fight | bug | stefanrusek |  | --- |
| [CC-0158](../CC-0158-the-end-poem.md) | The end poem | bug | stefanrusek |  | --- |
| [CC-0160](../CC-0160-every-line-of-the-boat-riding-code-is-run-by-a-test.md) | Every line of the boat riding code is run by a test | bug | stefanrusek |  | --- |
| [CC-0162](../CC-0162-the-death-frames-test-does-not-depend-on-how-fast-the-machine-is.md) | The death frames test does not depend on how fast the machine is | bug | stefanrusek |  | --- |
| [CC-0163](../CC-0163-a-mob-step-never-reads-the-world-with-dimension-0.md) | A mob step never reads the world with dimension 0 | bug | stefanrusek |  | --- |
| [CC-0170](../CC-0170-the-render-distance-setting-is-the-view-distance-of-a-single-player-world.md) | The render distance setting is the view distance of a single-player world | bug | stefanrusek |  | --- |
| [CC-0175](../CC-0175-locate-structure-in-the-end-searches-the-ends-structures.md) | `/locate structure` in the End searches the End's structures | bug | stefanrusek |  | --- |
| [CC-0180](../CC-0180-the-open-exit-portal-of-the-end-stays-open-after-the-world-is-opened-again.md) | The open exit portal of the End stays open after the world is opened again | bug | stefanrusek |  | --- |
| [CC-0190](../CC-0190-the-ends-obsidian-towers-are-whole-across-chunk-borders.md) | The End's obsidian towers are whole across chunk borders | bug | stefanrusek |  | --- |
| [CC-0195](../CC-0195-an-end-crystal-is-drawn-with-the-pose-of-its-renderer.md) | An end crystal is drawn with the pose of its renderer | bug | stefanrusek |  | --- |
| [CC-0196](../CC-0196-a-crystal-placed-by-a-player-has-no-base-slab.md) | A crystal placed by a player has no base slab | bug | stefanrusek |  | --- |
| [CC-0200](../CC-0200-an-end-gateway-of-the-main-island-takes-its-user-to-the-outer-islands.md) | An end gateway of the main island takes its user to the outer islands | bug | stefanrusek |  | --- |
| [CC-0205](../CC-0205-the-arrival-chunk-of-a-teleport-comes-first.md) | The arrival chunk of a teleport comes first | bug | stefanrusek |  | --- |
| [CC-0209](../CC-0209-a-mob-read-from-entity-data-without-a-health-key-has-its-maximum-health.md) | A mob read from entity data without a Health key has its maximum health | bug | stefanrusek |  | --- |
| [CC-0211](../CC-0211-a-shulker-and-an-elder-guardian-are-not-removed-for-distance.md) | A shulker and an elder guardian are not removed for distance | bug | stefanrusek |  | --- |
| [CC-0212](../CC-0212-a-player-aims-at-an-item-frame-and-acts-on-it.md) | A player aims at an item frame and acts on it | bug | stefanrusek |  | --- |
| [CC-0213](../CC-0213-an-item-frame-keeps-its-facing-item-and-rotation-across-save-and-load.md) | An item frame keeps its facing, item and rotation across save and load | bug | stefanrusek |  | --- |
| [CC-0216](../CC-0216-vibrant-lighting-mode-is-the-default.md) | Vibrant lighting mode is the default | feature | stefanrusek |  | --- |
| [CC-0217](../CC-0217-a-vanilla-client-can-join-and-stay.md) | A vanilla 26.3 client can join a CobolCraft world and stay | bug | stefanrusek |  | --- |

## Board

### draft

| ID | Title | Type | Owner | Blocked | PR |
|---|---|---|---|---|---|
| [CC-0002](../CC-0002-chunk-meshing-performance.md) | Chunk mesh building fast enough to play | feature | stefanrusek |  |  |
| [CC-0004](../CC-0004-shutdown-disconnect-delivery.md) | Players reliably see why the server shut down | bug | stefanrusek |  |  |
| [CC-0007](../CC-0007-lighting-sky-and-clouds.md) | Lighting, sky, fog and clouds | feature | stefanrusek |  |  |
| [CC-0019](../CC-0019-sleeping-on-the-client.md) | Sleeping in a bed works on the client and with villagers | feature | stefanrusek |  |  |
| [CC-0020](../CC-0020-ci-workflow.md) | Continuous integration builds and tests the packages that need no client jar | feature | stefanrusek |  |  |
| [CC-0024](../CC-0024-block-shapes-doc-51-round-4.md) | Block shapes follow doc 51 round 4: offset rule, scaffolding, shulker lid, light data, step-up | feature | stefanrusek |  |  |
| [CC-0025](../CC-0025-client-closures-doc-57-hud.md) | Chat, title, boss bar and scoreboard HUD, particle options and piglin crossbow pose | feature | stefanrusek |  |  |
| [CC-0027](../CC-0027-jigsaw-memo-redesign.md) | A jigsaw structure start is not assembled again after an unrelated start | feature | stefanrusek |  |  |
| [CC-0028](../CC-0028-mob-travel-input.md) | Mob movement uses the travel input of the doc (zza and xxa) | feature | stefanrusek |  |  |
| [CC-0029](../CC-0029-piston-sculk-crafter-leftovers.md) | Pistons stick to honey, sculk occlusion and the shrieker work, and the redstone leftovers of lane p46h | feature | stefanrusek |  |  |
| [CC-0030](../CC-0030-lectern-and-written-books.md) | A lectern opens a window and holds a book with pages | feature | stefanrusek |  |  |
| [CC-0031](../CC-0031-scaffolding-stack-placement.md) | Placing scaffolding on scaffolding builds a column up to the limit | feature | stefanrusek |  |  |
| [CC-0032](../CC-0032-dispenser-leftovers.md) | Dispensers use shears and brushes and the remaining doc 30-4 behaviours | feature | stefanrusek |  |  |
| [CC-0033](../CC-0033-shim-depth-only-pipeline.md) | A depth-only pipeline gives the boat water patch and the painting back depth bias | feature | stefanrusek |  |  |
| [CC-0034](../CC-0034-glint-and-held-items-rest.md) | Compass and clock glint, fox and panda held items and the creeper swirl | feature | stefanrusek |  |  |
| [CC-0035](../CC-0035-player-appearance-cape-and-options.md) | Players show their cape, ears and elytra, and the skin options screen exists | feature | stefanrusek |  |  |
| [CC-0039](../CC-0039-wire-uncalled-mob-rule-libraries.md) | The built mob rule functions are called by the tick | feature | stefanrusek |  |  |
| [CC-0040](../CC-0040-mob-behaviour-long-tail.md) | The remaining mob behaviours of docs 44 and 19 to 21 are built | feature | stefanrusek |  |  |
| [CC-0041](../CC-0041-game-event-emitters.md) | Game events and vibrations are emitted by the actions that cause them | feature | stefanrusek |  |  |
| [CC-0042](../CC-0042-entity-persistence-leftovers.md) | Saved entities and players keep the values the docs list and act on them | feature | stefanrusek |  |  |
| [CC-0043](../CC-0043-structure-generation-leftovers.md) | Structure generation leftovers: mineshaft loot, test bookkeeping and the cut families | feature | stefanrusek |  |  |
| [CC-0044](../CC-0044-client-small-leftovers.md) | Small client leftovers: slot counts, sign editor, bed item, heads, slime bounce | feature | stefanrusek |  |  |
| [CC-0045](../CC-0045-polish-run-closing-inventory.md) | The open task lines of the polish run are decided: build, cut or keep as tickets | feature | stefanrusek |  |  |
| [CC-0048](../CC-0048-mob-tick-dimension-zero.md) | A standard world keeps running while its mobs move | bug | stefanrusek |  |  |
| [CC-0049](../CC-0049-standard-registry-data-for-clients-without-core-pack.md) | A standard world sends NBT Registry Data to a client without the core pack | bug | stefanrusek |  |  |
| [CC-0050](../CC-0050-real-player-skins.md) | A player's own skin is shown to the others | feature | stefanrusek |  |  |
| [CC-0051](../CC-0051-vanilla-client-actions-ignored.md) | The actions of a vanilla client that the server discards take effect | feature | stefanrusek |  |  |
| [CC-0053](../CC-0053-other-players-see-held-items-and-armour.md) | Other players see what a player holds and wears at all times | bug | stefanrusek |  |  |
| [CC-0054](../CC-0054-steady-client-frame-rate.md) | The client holds a steady frame rate at the agreed target in a standard world | bug | stefanrusek |  |  |
| [CC-0055](../CC-0055-keep-alive-across-finish-configuration.md) | A keep-alive due while Finish Configuration is on its way is still answered | bug | stefanrusek |  |  |
| [CC-0056](../CC-0056-registry-data-is-network-nbt.md) | Registry Data of a standard world is network NBT for every registry | bug | stefanrusek |  | --- |
| [CC-0057](../CC-0057-entity-and-hook-pushes.md) | Crowding entities, boats, minecarts and fishing hooks push the Player | feature | stefanrusek |  |  |
| [CC-0058](../CC-0058-auto-jump-option.md) | The Auto-Jump option makes the Player jump up obstacles | feature | stefanrusek |  |  |
| [CC-0059](../CC-0059-spectator-passes-through-blocks.md) | A spectator flies through blocks | bug | stefanrusek |  |  |
| [CC-0060](../CC-0060-movement-and-fall-sources-outside-003.md) | Weapons, commands and teleports change movement and fall damage as in Minecraft | feature | stefanrusek |  |  |
| [CC-0061](../CC-0061-client-ticks-at-low-frame-rate.md) | The Player moves at full speed when the frame rate is low | bug | stefanrusek |  |  |
| [CC-0062](../CC-0062-non-player-pushes-by-moving-blocks.md) | Mobs, items and other entities are moved by pistons, shulker boxes and growing blocks as in Minecraft | bug | stefanrusek |  |  |
| [CC-0063](../CC-0063-moving-piston-blocks-drawn.md) | The Player sees pistons and the blocks they push move | feature | stefanrusek |  |  |
| [CC-0065](../CC-0065-blocks-that-grow-taller.md) | Farmland, paths, mud, snow and sculk change into taller blocks as in Minecraft | bug | stefanrusek |  |  |
| [CC-0072](../CC-0072-readme-screenshots-and-own-title-panorama.md) | README screenshots and an own title-screen panorama | feature | stefanrusek |  | --- |
| [CC-0073](../CC-0073-no-stalled-frame-at-join-in-process-mode.md) | Joining a single-player world has no stalled frame while the client builds its block shape tables | bug | stefanrusek |  | --- |
| [CC-0075](../CC-0075-mobs-stay-inside-a-fence-pen.md) | Mobs stay inside a pen of fences | bug | stefanrusek |  | --- |
| [CC-0076](../CC-0076-saved-entity-record-is-not-cut-short-on-restore.md) | A saved and restored entity record keeps all of its data | bug | stefanrusek |  | --- |
| [CC-0077](../CC-0077-sleeping-state-reaches-the-fire-overlay.md) | The first-person fire overlay follows the player's sleeping state | feature | stefanrusek |  | --- |
| [CC-0078](../CC-0078-exporter-takes-the-launcher-assets-folder-for-sound.md) | The extraction tool takes the launcher's assets folder and writes the game's sound data into the generated tree | feature | stefanrusek |  | --- |
| [CC-0079](../CC-0079-the-client-decodes-and-plays-sound-and-music.md) | The client decodes and plays the game's sounds and music | feature | stefanrusek | blocked: [CC-0078] | --- |
| [CC-0085](../CC-0085-small-area-behaviour-tests-move-to-in-game-tests.md) | Small-area behaviour tests move from world tests to in-game tests | feature | stefanrusek |  | --- |
| [CC-0086](../CC-0086-world-generation-is-its-own-package.md) | World generation is its own package | feature | stefanrusek |  | --- |
| [CC-0087](../CC-0087-convergence-tests-pin-their-seed-and-do-not-sleep.md) | Convergence tests pin their world seed and do not wait in sleeps | feature | stefanrusek |  | --- |
| [CC-0088](../CC-0088-the-remaining-test-subcommands.md) | The remaining /test subcommands | feature | stefanrusek |  | --- |
| [CC-0090](../CC-0090-water-beside-ice-is-a-source-block.md) | Generated water beside ice sheets is a source block | bug | stefanrusek |  | --- |
| [CC-0094](../CC-0094-vibrant-water-beside-ice-reflects-like-the-water-around-it.md) | Vibrant water beside ice, glass, leaves and open edges reflects like the water around it | bug | stefanrusek |  | --- |
| [CC-0095](../CC-0095-render-distance-fog-measures-height-along-world-up.md) | The render-distance fog measures height along the world's up direction | bug | stefanrusek |  | --- |
| [CC-0096](../CC-0096-vibrant-no-lit-line-where-shadow-edge-meets-wall-front-edge.md) | Vibrant shows no lit line on a wall where a shadow edge meets the wall's front edge | bug | stefanrusek |  | --- |
| [CC-0097](../CC-0097-vibrant-water-mirrors-every-level-surface-from-the-first-frame.md) | Vibrant water shows the mirrored world on every level water surface in view, from the first frame | bug | stefanrusek |  | --- |
| [CC-0103](../CC-0103-entities-turn-and-ride-as-the-reference-client-draws-them.md) | Entities turn and ride as the reference client draws them | bug | stefanrusek |  | --- |
| [CC-0110](../CC-0110-an-end-crystal-explodes-from-any-damage.md) | An end crystal explodes from any damage | bug | stefanrusek |  | --- |
| [CC-0111](../CC-0111-setblock-updates-the-neighbours.md) | The setblock command updates the neighbours | bug | stefanrusek |  | --- |
| [CC-0112](../CC-0112-summon-tnt-takes-the-fuse-tag.md) | A summoned TNT takes the fuse of its tag | bug | stefanrusek |  | --- |
| [CC-0113](../CC-0113-fire-lights-tnt.md) | Fire lights TNT | feature | stefanrusek |  | --- |
| [CC-0114](../CC-0114-a-creative-player-lands-critical-hits.md) | A creative player lands critical hits | bug | stefanrusek |  | --- |
| [CC-0115](../CC-0115-the-enchant-command-works-in-a-hosted-world.md) | The enchant command works in a hosted world | bug | stefanrusek |  | --- |
| [CC-0116](../CC-0116-the-docs-state-the-sky-darkness-of-the-client-level.md) | The docs state the sky darkness of the client level | feature | stefanrusek |  | --- |
| [CC-0119](../CC-0119-a-drawn-bow-shows-its-pulling-pictures.md) | A drawn bow shows its pulling pictures | feature | stefanrusek |  | --- |
| [CC-0120](../CC-0120-stalagmite-damage-type-for-dripstone-landings.md) | Stalagmite damage type for a landing on an upward dripstone tip | feature | stefanrusek |  | --- |
| [CC-0121](../CC-0121-server-geyser-launch-of-a-player.md) | The server's geyser launch of a player (MOTION-GEYSER in the block entity phase) | feature | stefanrusek |  | --- |
| [CC-0122](../CC-0122-build-limit-overlay-for-use-item-on-while-a-teleport-is-unconfirmed.md) | The build limit overlay for a Use Item On while a teleport is unconfirmed | feature | stefanrusek |  | --- |
| [CC-0123](../CC-0123-sounds-drops-and-break-effect-of-a-piston-move-on-the-client.md) | Sounds, item drops and the break effect of a piston move on the client | feature | stefanrusek |  | --- |
| [CC-0133](../CC-0133-the-local-player-rides-minecarts-and-mounts.md) | The local player rides minecarts and mounts | feature | stefanrusek |  | --- |
| [CC-0150](../CC-0150-a-shulker-lid-record-ends-when-the-client-removes-its-block.md) | A shulker lid record ends when the client itself removes the box's block | bug | stefanrusek |  | --- |
| [CC-0151](../CC-0151-a-moving-piston-entry-with-an-invalid-property-carries-the-default-state.md) | A moving piston entry of a chunk with an invalid property carries the block's default state | bug | stefanrusek |  | --- |
| [CC-0152](../CC-0152-shulkers-and-happy-ghasts-are-solid-for-players.md) | Shulkers and happy ghasts are solid for players | feature | stefanrusek |  | --- |
| [CC-0153](../CC-0153-a-moving-boat-is-stopped-by-entities.md) | A moving boat is stopped by entities | feature | stefanrusek |  | --- |
| [CC-0154](../CC-0154-water-is-drawn-without-lines-at-chunk-corners.md) | Water is drawn without lines at chunk corners | bug | stefanrusek |  | --- |
| [CC-0156](../CC-0156-elytra-flight-rocket-wall-collision-and-landing.md) | Elytra flight: rocket use, wall collision and landing | bug | stefanrusek |  | --- |
| [CC-0159](../CC-0159-a-vehicle-with-a-long-save-goes-into-its-riders-file.md) | A vehicle with a long save goes into its rider's file | bug | stefanrusek |  | --- |
| [CC-0161](../CC-0161-a-press-on-a-boat-with-a-throwable-item-in-hand-follows-the-documented-rule.md) | A press of the use button on a boat with a throwable item in hand follows the documented rule | bug | stefanrusek |  | --- |
| [CC-0165](../CC-0165-a-player-reading-the-end-poem-is-out-of-the-end.md) | A player reading the end poem is out of the End | bug | stefanrusek |  | --- |
| [CC-0171](../CC-0171-a-render-distance-above-16-chunks-up-to-the-settings-32.md) | A render distance above 16 chunks, up to the setting's 32 | feature | stefanrusek |  | --- |
| [CC-0172](../CC-0172-a-render-distance-change-reaches-the-open-single-player-world.md) | A render distance change reaches the open single-player world | feature | stefanrusek |  | --- |
| [CC-0173](../CC-0173-chunks-of-a-single-player-world-load-faster.md) | The chunks of a single-player world load faster | bug | stefanrusek |  | --- |
| [CC-0174](../CC-0174-a-chorus-plant-breaks-when-its-support-is-broken.md) | A chorus plant breaks when its support is broken | bug | stefanrusek |  | --- |
| [CC-0176](../CC-0176-locate-structure-in-the-nether-searches-the-nethers-structures.md) | `/locate structure` in the Nether searches the Nether's structures | bug | stefanrusek |  | --- |
| [CC-0181](../CC-0181-a-living-ender-dragon-is-the-fights-dragon-again-after-the-world-is-opened-again.md) | A living ender dragon is the fight's dragon again after the world is opened again | bug | stefanrusek |  | --- |
| [CC-0182](../CC-0182-opening-another-world-starts-every-features-running-state-again.md) | Opening another world starts every feature's running state again | bug | stefanrusek |  | --- |
| [CC-0185](../CC-0185-the-ender-dragon-deals-and-takes-the-damage-of-26-3.md) | The ender dragon deals and takes the damage of 26.3 | bug | stefanrusek |  | --- |
| [CC-0186](../CC-0186-the-dragons-death-rays-are-blended-additively.md) | The dragon's death rays are blended additively | feature | stefanrusek |  | --- |
| [CC-0187](../CC-0187-the-dying-dragon-dissolves.md) | The dying dragon dissolves | feature | stefanrusek |  | --- |
| [CC-0188](../CC-0188-the-client-ticks-a-dragons-death-only-within-the-simulation-distance.md) | The client ticks a dragon's death only within the simulation distance | feature | stefanrusek |  | --- |
| [CC-0206](../CC-0206-the-view-left-by-a-teleport-is-written-after-the-arrival-is-served.md) | The view left by a teleport is written after the arrival is served | bug | stefanrusek |  | --- |
| [CC-0207](../CC-0207-an-end-city-has-its-shulkers-and-the-end-ship-its-dragon-head.md) | An end city has its shulkers and the end ship its dragon head | bug | stefanrusek |  | --- |
| [CC-0208](../CC-0208-an-item-frame-is-drawn-gives-up-its-item-and-breaks-with-its-support.md) | An item frame is drawn, gives up its item and breaks with its support | bug | stefanrusek |  | --- |
| [CC-0210](../CC-0210-a-structures-spawn-override-holds-for-a-chunk-read-back-from-its-region-file.md) | A structure's spawn override holds for a chunk read back from its region file | bug | stefanrusek |  | --- |
| [CC-0214](../CC-0214-a-shulker-takes-no-knockback-and-opens-and-closes.md) | A shulker takes no knockback and opens and closes | bug | stefanrusek |  | --- |
| [CC-0215](../CC-0215-status-effects-end-when-the-player-dies.md) | Status effects end when the player dies | bug | stefanrusek |  | --- |
| [CC-0218](../CC-0218-throwing-an-experience-bottle-works-in-the-cobolcraft-client.md) | Throwing an experience bottle works in the CobolCraft client | bug | stefanrusek |  | --- |

### ready

| ID | Title | Type | Owner | Blocked | PR |
|---|---|---|---|---|---|
| [CC-0081](../CC-0081-the-gate-runs-tests-in-tiers.md) | The gate runs tests in four tiers and only the cheap tiers count for coverage | feature | stefanrusek |  | --- |
| [CC-0082](../CC-0082-redundant-expensive-tests-are-purged.md) | Redundant expensive tests are purged by fixed rules and unit tests carry the coverage | feature | stefanrusek |  | --- |
| [CC-0083](../CC-0083-an-intermediate-gate-runs-only-reachable-tests.md) | An intermediate gate runs only the tests a change can reach | feature | stefanrusek |  | --- |
| [CC-0084](../CC-0084-in-game-tests-run-from-test-blocks-on-one-server.md) | In-game tests run from test blocks on one server and one superflat world | feature | stefanrusek |  | --- |

### implementing

| ID | Title | Type | Owner | Blocked | PR |
|---|---|---|---|---|---|
| [CC-0067](../CC-0067-vanilla-lighting-mode.md) | Vanilla lighting mode | feature | stefanrusek |  | --- |
| [CC-0092](../CC-0092-core-test-helpers-are-compiled-once.md) | Core test helpers are compiled once per build tree | feature | stefanrusek |  | https://github.com/stefanrusek/cobolcraft/pull/13 |
| [CC-0093](../CC-0093-optional-ccache-for-the-c-compile.md) | Optional ccache for the C compile, shared across worktrees | feature | stefanrusek |  | https://github.com/stefanrusek/cobolcraft/pull/13 |

### unverified

| ID | Title | Type | Owner | Blocked | PR |
|---|---|---|---|---|---|
| [CC-0001](../CC-0001-client-polish.md) | Client polish: visuals, controls and missing gameplay | feature | stefanrusek |  | 2 |
| [CC-0009](../CC-0009-block-placement-orientation-attachment.md) | Block placement honours orientation and attachment | bug | stefanrusek |  |  |
| [CC-0010](../CC-0010-swim-crawl-mining-target.md) | Mining, placing and attacking while swimming or crawling hit the block in front | bug | stefanrusek |  |  |
| [CC-0011](../CC-0011-stairs-fall-damage.md) | Walking down stairs or an incline fast deals no fall damage | bug | stefanrusek |  |  |
| [CC-0012](../CC-0012-farmland-trample.md) | Farmland turns to dirt when an entity lands on it | bug | stefanrusek |  |  |
| [CC-0013](../CC-0013-tree-flicker.md) | A tree does not flicker while the camera moves | bug | stefanrusek |  |  |
| [CC-0014](../CC-0014-goat-horn-in-hand.md) | A goat horn in the hand is raised to the mouth when used | bug | stefanrusek |  |  |
| [CC-0015](../CC-0015-player-model-scale.md) | Other players and the third-person figure have the vanilla height | bug | stefanrusek |  |  |
| [CC-0016](../CC-0016-item-icon-3d-shading.md) | 3D block icons in slots are shaded per face | bug | stefanrusek |  |  |
| [CC-0017](../CC-0017-use-item-in-air.md) | Boats, bows, shields and other held items start their use from the real window | bug | stefanrusek |  | --- |
| [CC-0018](../CC-0018-skyblock-world-stays-void.md) | A void world stays void around its saved island | bug | stefanrusek |  |  |
| [CC-0021](../CC-0021-block-and-fluid-fixes-on-lanes.md) | Block placement, update and fluid fixes saved on lanes reach the tree | bug | stefanrusek |  | --- |
| [CC-0022](../CC-0022-container-tool-and-ui-fixes-on-lanes.md) | Furnace, brush, recipe book and F3 fixes saved on lanes reach the tree | bug | stefanrusek |  | --- |
| [CC-0023](../CC-0023-superflat-spawn-rates.md) | Superflat worlds spawn slimes and hostile mobs at the standard rates | bug | stefanrusek |  | --- |
| [CC-0026](../CC-0026-single-player-second-process.md) | The single-player world runs in a second process | feature | stefanrusek |  | https://github.com/stefanrusek/cobolcraft/pull/8 |
| [CC-0046](../CC-0046-older-play-test-reports-unverified.md) | Play-test reports of try8 to try11 are checked against a current build | bug | stefanrusek |  | --- |
| [CC-0047](../CC-0047-first-chunk-fill-step-within-tick-budget.md) | The first fill step of a freshly loaded chunk stays inside the per-tick step budget | bug | stefanrusek |  |  |
| [CC-0052](../CC-0052-mob-tick-within-tick-cpu-budget.md) | A mob tick stays inside the per-tick CPU budget however many chunks are loaded | bug | stefanrusek |  |  |
| [CC-0066](../CC-0066-lighting-mode-setting-and-shared-light-pipeline.md) | Lighting mode setting and shared light pipeline | feature | stefanrusek |  | --- |
| [CC-0068](../CC-0068-light-engine-of-doc-32-serves-the-world.md) | The light engine of doc 32 serves the world | feature | stefanrusek |  | --- |
| [CC-0069](../CC-0069-beta-lighting-mode.md) | Beta lighting mode | feature | stefanrusek |  | --- |
| [CC-0070](../CC-0070-renderer-with-several-passes.md) | Renderer with several passes | feature | stefanrusek |  | --- |
| [CC-0071](../CC-0071-vibrant-lighting-mode.md) | Vibrant lighting mode | feature | stefanrusek |  | --- |
| [CC-0074](../CC-0074-integer-expressions-in-the-arithmetic-overlay.md) | Integer expressions in the arithmetic overlay | feature | stefanrusek |  | --- |
| [CC-0080](../CC-0080-test-world-templates.md) | Test programs reuse a world template instead of generating the same world again | feature | stefanrusek |  | --- |
| [CC-0089](../CC-0089-leaves-shed-falling-leaf-particles.md) | Leaves shed falling leaf particles | feature | stefanrusek |  | --- |
| [CC-0091](../CC-0091-ice-faces-beside-flowing-water-render-correctly.md) | Ice surfaces beside flowing water render correctly | bug | stefanrusek |  | --- |
| [CC-0098](../CC-0098-mobs-move-in-every-frame.md) | Mobs move in every frame | bug | stefanrusek |  | --- |
| [CC-0099](../CC-0099-fireflies-rise-from-firefly-bushes.md) | Fireflies rise from firefly bushes | feature | stefanrusek |  | --- |
| [CC-0100](../CC-0100-attacks-show-their-particles.md) | Attacks show their particles | feature | stefanrusek |  | --- |
| [CC-0101](../CC-0101-critical-hits-show-their-particles.md) | Critical hits show their particles | feature | stefanrusek |  | --- |
| [CC-0102](../CC-0102-explosions-show-their-particles.md) | Explosions show their particles | feature | stefanrusek |  | --- |
| [CC-0104](../CC-0104-mobs-turn-their-head-to-look.md) | Mobs turn their head to look | bug | stefanrusek |  | --- |
| [CC-0105](../CC-0105-a-mobs-body-is-drawn-at-its-body-yaw.md) | A mob's body is drawn at its body yaw | bug | stefanrusek |  | --- |
| [CC-0117](../CC-0117-skeletons-carry-a-bow-raise-it-and-draw-before-they-fire.md) | Skeletons carry a bow, raise it and draw before they fire | bug | stefanrusek |  | --- |
| [CC-0118](../CC-0118-zombies-hold-their-arms-as-the-reference-shows-and-swing-when-they-attack.md) | Zombies hold their arms as the reference shows and swing when they attack | bug | stefanrusek |  | --- |
| [CC-0125](../CC-0125-render-list-upload-table-overrun-after-a-respawn.md) | The render list's upload table holds every frame's uploads after a respawn | bug | stefanrusek |  | --- |
| [CC-0126](../CC-0126-render-list-draw-table-holds-a-frame-full-of-section-draws.md) | The render list's draw table holds a frame with more section draws than it has entries | bug | stefanrusek |  | --- |
| [CC-0130](../CC-0130-no-water-is-drawn-inside-a-boat.md) | No water is drawn inside a boat | bug | stefanrusek |  | --- |
| [CC-0131](../CC-0131-the-player-rides-a-boat.md) | The player rides a boat | bug | stefanrusek |  | --- |
| [CC-0132](../CC-0132-the-boat-i-steer-turns-in-every-frame.md) | The boat I steer turns in every frame | bug | stefanrusek |  | --- |
| [CC-0134](../CC-0134-players-stand-on-boats.md) | Players stand on boats | bug | stefanrusek |  | --- |
| [CC-0135](../CC-0135-water-mirror-while-the-view-bobs.md) | The water's mirror image while the view bobs | bug | stefanrusek |  | --- |
| [CC-0140](../CC-0140-bees-parrots-and-allays-fly-at-the-documented-speed.md) | Bees, parrots and allays fly at the documented speed | bug | stefanrusek |  | --- |
| [CC-0145](../CC-0145-water-fog-end-distance-follows-the-water-vision.md) | The water fog's end distance follows the player's water vision | bug | stefanrusek |  | --- |
| [CC-0146](../CC-0146-the-water-overlay-with-the-eyes-under-water.md) | The water overlay with the eyes under water | feature | stefanrusek |  | --- |
| [CC-0155](../CC-0155-boats-and-their-rider-are-as-they-were-after-a-world-is-loaded.md) | Boats and their rider are as they were after a world is loaded | bug | stefanrusek |  | --- |
| [CC-0157](../CC-0157-the-ender-dragon-fight.md) | The ender dragon fight | bug | stefanrusek |  | --- |
| [CC-0158](../CC-0158-the-end-poem.md) | The end poem | bug | stefanrusek |  | --- |
| [CC-0160](../CC-0160-every-line-of-the-boat-riding-code-is-run-by-a-test.md) | Every line of the boat riding code is run by a test | bug | stefanrusek |  | --- |
| [CC-0162](../CC-0162-the-death-frames-test-does-not-depend-on-how-fast-the-machine-is.md) | The death frames test does not depend on how fast the machine is | bug | stefanrusek |  | --- |
| [CC-0163](../CC-0163-a-mob-step-never-reads-the-world-with-dimension-0.md) | A mob step never reads the world with dimension 0 | bug | stefanrusek |  | --- |
| [CC-0170](../CC-0170-the-render-distance-setting-is-the-view-distance-of-a-single-player-world.md) | The render distance setting is the view distance of a single-player world | bug | stefanrusek |  | --- |
| [CC-0175](../CC-0175-locate-structure-in-the-end-searches-the-ends-structures.md) | `/locate structure` in the End searches the End's structures | bug | stefanrusek |  | --- |
| [CC-0180](../CC-0180-the-open-exit-portal-of-the-end-stays-open-after-the-world-is-opened-again.md) | The open exit portal of the End stays open after the world is opened again | bug | stefanrusek |  | --- |
| [CC-0190](../CC-0190-the-ends-obsidian-towers-are-whole-across-chunk-borders.md) | The End's obsidian towers are whole across chunk borders | bug | stefanrusek |  | --- |
| [CC-0195](../CC-0195-an-end-crystal-is-drawn-with-the-pose-of-its-renderer.md) | An end crystal is drawn with the pose of its renderer | bug | stefanrusek |  | --- |
| [CC-0196](../CC-0196-a-crystal-placed-by-a-player-has-no-base-slab.md) | A crystal placed by a player has no base slab | bug | stefanrusek |  | --- |
| [CC-0200](../CC-0200-an-end-gateway-of-the-main-island-takes-its-user-to-the-outer-islands.md) | An end gateway of the main island takes its user to the outer islands | bug | stefanrusek |  | --- |
| [CC-0205](../CC-0205-the-arrival-chunk-of-a-teleport-comes-first.md) | The arrival chunk of a teleport comes first | bug | stefanrusek |  | --- |
| [CC-0209](../CC-0209-a-mob-read-from-entity-data-without-a-health-key-has-its-maximum-health.md) | A mob read from entity data without a Health key has its maximum health | bug | stefanrusek |  | --- |
| [CC-0211](../CC-0211-a-shulker-and-an-elder-guardian-are-not-removed-for-distance.md) | A shulker and an elder guardian are not removed for distance | bug | stefanrusek |  | --- |
| [CC-0212](../CC-0212-a-player-aims-at-an-item-frame-and-acts-on-it.md) | A player aims at an item frame and acts on it | bug | stefanrusek |  | --- |
| [CC-0213](../CC-0213-an-item-frame-keeps-its-facing-item-and-rotation-across-save-and-load.md) | An item frame keeps its facing, item and rotation across save and load | bug | stefanrusek |  | --- |
| [CC-0216](../CC-0216-vibrant-lighting-mode-is-the-default.md) | Vibrant lighting mode is the default | feature | stefanrusek |  | --- |
| [CC-0217](../CC-0217-a-vanilla-client-can-join-and-stay.md) | A vanilla 26.3 client can join a CobolCraft world and stay | bug | stefanrusek |  | --- |

## Recently Closed

| ID | Title | Resolution |
|---|---|---|
| [CC-0064](../CC-0064-doc-round-sounds-and-music.md) | Reference docs state the game's sound events, sound definitions and music | done |
| [CC-0038](../CC-0038-doc-round-blocks-items-and-worldgen.md) | Reference docs settle the block, container, item and worldgen conflicts and gaps | done |
| [CC-0037](../CC-0037-doc-round-client-and-rendering.md) | Reference docs state the client rendering and HUD rules that code had to skip | done |
| [CC-0036](../CC-0036-doc-round-mobs-and-entities.md) | Reference docs state the mob and entity behaviour that code had to skip | done |
| [CC-0008](../CC-0008-gravity-blocks-fall.md) | Gravity blocks fall when the block beneath them is broken | done |
| [CC-0006](../CC-0006-creative-cursor-throws.md) | A creative player's carried stack can be thrown out of the inventory window | done |
| [CC-0005](../CC-0005-tests-free-port.md) | Server tests do not depend on port 25565 being free | done |
| [CC-0003](../CC-0003-weather-atlas-size.md) | Weather atlas stays small with any pack image sizes | done |
