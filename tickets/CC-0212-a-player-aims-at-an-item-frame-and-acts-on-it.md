---
spile: ticket
id: CC-0212
type: bug
status: implementing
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
sections 5.1 to 5.4).

## User Stories

### As a Player, I want to take the item out of an item frame, so that I can have the elytra of the end ship

- Given an item frame holding an elytra, on any of its six facings, within reach
- When I aim at it and press the attack button
- Then the client sends Interact (attack) for the frame, the elytra drops as an item and the frame stays, empty
- And when I hit the empty frame, the frame breaks and drops as an item

### As a Player, I want to put an item into an item frame and turn it, so that I can show it

- Given an empty item frame within reach and an item in my hand
- When I aim at it and press the use button
- Then the client sends Interact for the frame and the item goes into the frame
- And when I use the filled frame again, the item turns one step

## Functional Requirements
- Which entities the crosshair picks, and the box of a hanging entity by facing: the clean-room round of this
  ticket (the sections are listed under Notes once the round is committed).
- Hitting and using on the server: 44-9 section 5.3 (Interaction, Damage), with the base rules of 5.1.

## Out of Scope
- Drawing the frame's body, maps in frames, and the support check that breaks a frame when its block goes: CC-0208.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-04, playing from the release build of the 019-integration worktree, at the item
> frame of an end ship: "item frame doesn't render, and I can't pop the eltyra out of it , and the item frame doesn't
> break when the block its attached to breaks." This ticket is the second part; the first and the third stay in
> CC-0208.
