---
spile: ticket
id: CC-0195
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0196]
  supersedes: []
implementation:
  branch: 027-lane-crystal
  pr:
---

# CC-0195: An end crystal is drawn with the pose of its renderer

## Summary
An end crystal is drawn as docs/protocol/34-entity-models-7 sections 7.1 to 7.3 and 11.6 give it: the model is scaled
by 2 and moved by (0, -0.5, 0) in the scaled frame, it is not flipped and not turned by the entity's yaw, so the base
slab lies below the entity origin (-1.0 to -0.5 block, 1.5 blocks wide) and the nested glass cubes bob above it (the
glass centre 0.90 block above the origin at age 0).

## User Stories

### As a Player, I want the end crystals on the obsidian towers to look like end crystals, so that I recognise what I have to destroy

- Given an end crystal on top of an obsidian tower in the End
- When I look at it
- Then the base slab lies around the bedrock block under the crystal, the rotating glass cubes float above the
  bedrock inside the fire, and nothing is drawn above the cubes

## Functional Requirements
- The render sequence of an `end_crystal` is scale (2, 2, 2) then translate (0, -0.5, 0) (34-7 section 7.3); the
  living-entity sequence (rotate by the yaw, scale (-1, -1, 1), translate (0, -1.501, 0)) is not used for it.
- The parts and positions of the render list of a crystal are those of 34-7 sections 7.1, 7.2 and 11.6: the outer
  glass (8 px cube), the inner glass (0.875 of it) and the cube (0.765625 x 0.875 of it) about the centre
  2 + getY(age) blocks above the entity origin, and the base slab (12 x 4 x 12 px at scale 2) from -1.0 to -0.5.
- The model is not flipped, so the up face of a cuboid is the lit top face and the down face the bottom face.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-03 in the End, in their words: "End crystal has a hat". The screenshots
> `operator-2026-12-03_21.47.54.png` and `operator-2026-12-03_21.47.38.png` in this ticket's sidecar show a tower
> top: on the bedrock block stands the fire, above the fire lies a light, speckled slab one block wide and a quarter
> block high (the base slab, 1.25 to 1.5 blocks above the entity origin), and inside the fire a small set of glass
> cubes half the documented size. The client drew the crystal through the living-entity sequence, which flips the
> model and applies no scale.

> [!NOTE]
> Measured before the fix by client/tests/test_entity_crystal.cob: the base slab spanned y 1.251 to 1.501 above the
> entity origin and 0.75 block in x and z (turned with the entity's yaw), and the outer glass spanned y 0.12 to 0.98.
> After the fix the sidecar picture `fixed-scripted-run.png` (a scripted run in a superflat world: bedrock, fire and a
> summoned crystal on obsidian at the right; a crystal with `ShowBottom:0b` at the left) shows the result.
