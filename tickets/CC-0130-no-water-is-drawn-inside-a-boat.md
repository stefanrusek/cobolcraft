---
spile: ticket
id: CC-0130
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0033, CC-0131]
  supersedes: []
implementation:
  branch: 015-lane-boats
  pr:
---

# CC-0130: No water is drawn inside a boat

## Summary
A boat that floats on water is dry inside: the water's surface is not drawn within its hull, so the boat is seen floating and not sunk.

## User Stories

### As a Player, I want a boat on water to look afloat
- Given a boat that rests on water
- When I look into it from above
- Then I see its planks, not water

### As a Player, I want a sunk boat to look sunk
- Given a boat that is under water
- When I look at it
- Then water is drawn inside it

## Functional Requirements
- FR-001 (first story): the client draws the water patch of a boat and a chest boat (docs/protocol/34-entity-models-8-aquatic-nautilus-boats.md section 7.1: the hull's bottom box 6 pixels higher) in the boat's pose with a depth-only draw, after the entity figures and before the translucent sections (section 7.4 step 7), in the three lighting modes.
- FR-002 (second story): a boat that is under water and a raft have no water patch.
- FR-003 (first story): the shim's depth-only pipeline exists in the main pass and in the HDR pass, where it writes depth and no colour.
- FR-004 (first story): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-02 from a play-test of the local merge bc36b61e (release build, world "New World (2)"): "the boat looks sunk". Picture: /Users/stefanrusek/.cobolcraft/screenshots/2026-12-02_18.28.07.png.
>
> Behaviour before this ticket (bc36b61e): the core's boat rested where 44-8 sections 3.4 and 12.1 put it (measured through the real core by client/tests/acc_cc0131_board_boat.cob: y -60.476733 for a water surface at -60.111111, the rule gives -60.476736), and the client drew the model at the offset of 34-8 section 7.4. The water patch was not drawn (CC-0033: EF8-BOAT-PATCH-DRAWN was library only, the shim had the depth-only pipeline in the shadow pass alone), so the water's surface, 0.197 below the rim, was drawn across the inside of the hull and hid the planks.

> [!NOTE]
> Built on branch 015-lane-boats (2026-12-02).
>
> Shim: shim/src/cc_vk.c creates CC_PIPE_DEPTH for CC_PASS_MAIN and CC_PASS_HDR with colour write mask 0 (shim-abi section 9); shim/tests/test_cc_vk_water_mask.c.
> Client: client/src/water-mask.cob (WATER-MASK-MESH: one box of 36 vertices a boat, through ENTITY-BOAT-SEQUENCE), drawn by client/src/render-list.cob from mesh slot MESH-SLOT-WATER-MASK with CC-PIPE-DEPTH on the UI atlas's white swatch; client/tests/acc_cc0130_boat_water_mask.cob.
> The mirror pass and the shadow pass of the vibrant mode do not draw the mask. The depth bias of a painting's back (the other half of CC-0033) is not part of this ticket.
> Commit f0f5adbb left the mask in the list the mirror pass replays (client/src/mirror.cob), and the pass has no depth-only pipeline: a frame of the vibrant mode with a boat over level water ended with "FATAL cc_vk_draw: the pass does not have the pipeline" (client/tests/acc_cc0130_boat_vibrant.cob, real window). The next commit leaves the mask out of the mirror pass and keeps it in the comparison pictures that keep the entities (client/src/light-shots.cob).
> Pictures of scripted runs (an oak boat on a pool: before and after in the default lighting mode, after in the beta, vanilla and vibrant modes): gatefast-logs/boats/sheet-boats.png.
