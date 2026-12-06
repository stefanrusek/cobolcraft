---
spile: ticket
id: CC-0212
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0208]
  supersedes: []
implementation:
  branch: 031-lane-itemframe
  pr:
---

# CC-0212: A player aims at an item frame and acts on it

## Summary
The crosshair of a Player picks an item frame, a glow item frame or a painting, so that a hit on a frame takes its
item out (the elytra of the end ship), a hit on an empty frame breaks it, and a use puts the held item in or turns
the item one step, as the docs describe (docs/protocol/44-residual-mob-questions-9-end-bosses-decorations.md
sections 5.1 to 5.4; docs/protocol/61-crosshair-entity-pick.md).

## User Stories

### As a Player, I want to take the item out of an item frame, so that I can have the elytra of the end ship

- Given an item frame holding an elytra, on any of its six facings, within reach
- When I aim at it and press the attack button
- Then the client sends Attack for the frame, the elytra drops as an item and the frame stays, empty
- And when I hit the empty frame, the frame breaks and drops as an item

### As a Player, I want to put an item into an item frame and turn it, so that I can show it

- Given an empty item frame within reach and an item in my hand
- When I aim at it and press the use button
- Then the client sends Interact for the frame and the item goes into the frame
- And when I use the filled frame again, the item turns one step

## Functional Requirements
- Which entities the crosshair picks: 61 sections 4.1 to 4.3 (the rule and the 161 entity types by rule).
- The box of an item frame, a glow item frame and a painting by facing: 61 sections 5.1 to 5.3; the pick radius
  1.0 of the redirectable projectiles and the shulker bullet: 61 section 4.2.
- The packets of the attack click and the use click on an entity: 61 sections 6.1 and 6.2.
- Hitting and using on the server: 44-9 section 5.3 (Interaction, Damage), with the base rules of 5.1.

## Out of Scope
- Drawing the frame's body, maps in frames, and the support check that breaks a frame when its block goes: CC-0208.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-04, playing from the release build of the 019-integration worktree, at the item
> frame of an end ship: "item frame doesn't render, and I can't pop the eltyra out of it , and the item frame doesn't
> break when the block its attached to breaks." This ticket is the second part; the first and the third stay in
> CC-0208.

> [!NOTE]
> Before the change, seen in runs of client/tests/acc_cc0212_frame_target.cob and
> client/tests/acc_cc0212_frame_hit.cob: the client's replica marked item_frame, glow_item_frame and painting as not
> targetable, the look ray never chose them, and neither Attack nor Interact left the client. The core's rules for
> the hit and the use of a frame were already there and ran once the packets arrived.

- Clean-room round: document 61, commit 4646bac1; its message holds the review trail. Both reviewers asked for the
  abstract arrow row of 44-8 section 7.1 to be corrected in place; that edit was not made.
- Not changed by this ticket: the client's entity reach (4 blocks; 61 section 2.2 gives 3.0 in survival and 5.0 in
  creative); the Interact location (the client sends 0, 0, 0; 61 section 6.2 gives the hit point minus the entity
  position); the box of a frame holding a map (1.0 by 1.0, 61 section 5.2); the pick rules that depend on state (a
  spectator player, a marker armor stand, an arrow in the ground, 61 section 4.2); the eye-inside and vehicle rules
  of 61 section 2.6; the ender dragon's own row stays the target, its parts are not rows of the replica; the
  core's reach test of an attack uses the registry size of the entity type (core/src/health.cob).
