---
spile: ticket
id: CC-0117
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0118, CC-0119]
  supersedes: []
implementation:
  branch: 013-lane-mobarms
  pr:
---

# CC-0117: Skeletons carry a bow, raise it and draw before they fire

## Summary
A skeleton of a standard world is seen with a bow in its main hand. When it takes a target it raises both arms to the bow-and-arrow pose, draws the bow for 20 ticks and then shoots; when it loses the target its arms hang again.

## User Stories

### As a Player, I want to see the bow a skeleton holds
- Given a skeleton spawns near me
- When I look at it
- Then a bow is drawn in its main hand

### As a Player, I want to see a skeleton aim before it shoots
- Given a skeleton with a bow takes me as its target
- When it is drawn
- Then both its arms are raised to the bow-and-arrow pose from the tick it has the target, and the arrow leaves 20 ticks after it started to draw

### As a Player, I want a skeleton without a target to lower its bow
- Given a skeleton that aimed at me
- When it loses its target
- Then its arms hang again

## Functional Requirements
- FR-001 (first story): a spawned skeleton holds a bow (docs/protocol/20-mobs-overworld-hostile.md section 5) and its viewers, also the ones who start to track it later, get Set Equipment with the bow in slot 0; the client draws the item of slot 0 in the hand of the main arm.
- FR-002 (second and third story): while the bow goal runs (a target and a bow in the hand; 18-mob-framework.md RangedBowAttackGoal) the core sets the aggressive bit (4) of the mob flags (Set Entity Data index 15, 18 section 1.4, 54-client-gap-closures.md section 2.3) and clears it when the goal stops.
- FR-003 (second story): the core sets the "is using an item" bit (1) of the living flags (index 8; 58-in-use-item-models-and-arm-poses.md section 2.1) on the tick the skeleton starts to draw and clears it on the tick it shoots or stops; the skeleton shoots when it has used the bow for 20 ticks (20 section 5 step 5).
- FR-004 (second story): a viewer who starts to track an aggressive or drawing skeleton gets both bits.
- FR-005 (second and third story): the client's skeleton model takes the arm pose BOW_AND_ARROW for the main arm when the skeleton is aggressive and its main-hand stack is a bow (34-entity-models-2-humanoids-zombies-skeletons-piglins.md sections 4.2 and 5.4), for every model of the skeleton family.
- FR-006 (all stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-02: "the skeltons don't carry a bow and don't raise it and pullback an arror before firing".
>
> Behaviour before this ticket (branch 011-lane-mobsmooth at dd8e2523): the core gave a skeleton its bow (EN-HAND 4) and sent Set Equipment at spawn and to new viewers, and the client kept the stack and drew it in the hand (client/src/entities-render.cob, item-held.cob). The core never sent the aggressive bit and never sent the living flags of a mob; the client's model code read the aggressive bit but never set "holding a bow" or an arm pose for a skeleton (client/src/entities-models.cob), so the arms hung at all times. The core shot after 21 ticks of drawing (core/src/arrows.cob).
>
> The bow's three pulling pictures while it is drawn are CC-0119.
>
> Not covered: a skeleton without a bow (the melee goal sets the aggressive bit, 54 section 2.3), the drowned's trident goal, the crossbow goals.

> [!NOTE]
> Built on branch 013-lane-mobarms (2026-12-02).
>
> The missing bow: it was not reproduced as a missing draw. In a hosted superflat world of the standard content set the client receives Set Equipment for a summoned skeleton, for a skeleton the night spawned by itself and for one loaded from the save, keeps the stack and draws the bow in the main hand in the lighting modes beta, vanilla and vibrant (client/tests/acc_cc0117_skeleton_bow.cob; pictures in gatefast-logs/mobarms: shots/modes-night.png, sheet-mobarms.png). What was missing was the pose: the arms hung at all times, so the bow hung beside the leg, edge-on to a player the skeleton faces. The held item is lit with the light of the mob's cell like the mob itself; at night the dark bow texture comes out near black (shots/skel-night.png).
>
> Core: core/src/mob-arms.cob sets the aggressive bit (mob flags bit 4) while the bow goal runs and the using-item bit (living flags bit 1) from the tick the skeleton starts to draw until it shoots or stops; a new viewer gets both; the arrow leaves after 20 ticks of use (core/src/arrows.cob, was 21).
> Client: client/src/entities-bow.cob (ENTITY-HOLDS-BOW: the main-hand stack is minecraft:bow) and client/src/entities-models.cob: a model of the skeleton family (code K) gets state 19 (holding a bow) and, when aggressive, the arm pose BOW_AND_ARROW (3) for the main arm (34-2 section 4.2: main arm yRot -0.1 + head yRot, other arm 0.1 + head yRot + 0.4, both xRot -pi/2 + head xRot). Before the change an aggressive skeleton with a bow took the arms of 34-2 section 4.7 (0.2 between the arms' headings; the test reads 0.6 now).
>
> Not carried: the bow's pulling pictures (CC-0119, draft), the drowned's trident pose (THROW_TRIDENT), the crossbow mobs (piglin and pillager poses), mobs with a spear, a skeleton without a bow (the melee goal's aggressive bit).
