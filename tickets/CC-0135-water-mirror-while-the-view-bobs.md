---
spile: ticket
id: CC-0135
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0071]
  supersedes: []
implementation:
  branch: 016-lane-reflmove
  pr:
---

# CC-0135: The water's mirror image while the view bobs

## Summary
In the vibrant lighting mode the mirror image in level water (the planar mirror of CC-0071, thirteenth stage) is the same while
the player walks as while the player stands: the view effects of the camera (`VIEW-POSE`: view bobbing, the hurt tilt, the death
roll) move and turn the picture and its mirror image together.

## User Stories

### As a Player, I want the water's mirror image to stay in place while I walk

- Given the vibrant mode and level water whose mirror image shows an object, when the player walks and the view bobs, then every
  frame shows the object's mirror image in the water where the frame's own view puts it.
- Given the same water, when the player is hurt and the view tilts, then the mirror image tilts with the picture.

## Functional Requirements

- FR-001: The mirror pass and the water's shader take the world's up direction and the mirror plane's height in the view as it is
  drawn, the view effects included: the up direction is the second column of `RL-VIEW` after `VIEW-POSE` is multiplied in, and the
  plane's height (float 36 of the parameter block, `p[8].w`) is its height from the eye plus the part of the view's fourth column
  along that direction.
- FR-002: A frame whose view effects put the view's origin on the plane or under it has no mirror pass.
- FR-003: The beta and the vanilla mode draw as before.

## Acceptance

- `client/tests/acc_cc0135_walk.cob`: the scene of `acc_cc0071_planar` with a fixed camera while the player walks backwards; six
  pictures of the walk, each with the wall's mirror image in the water (redness of the water before the wall minus beside it, 15
  levels of 255 or more).
- `client/tests/test_shadow.cob`: `MIRROR-FRAME` with a moved view origin (float 36, `RL-MR-DY`, no plane when the origin is under
  the plane).

## Notes

> [!NOTE]
> Observed (operator play-test of the local merge bc36b61e, release build, screen recording of 2026-12-02 18:29): while the player
> walks along a shore, the water's mirror image changes from frame to frame: straight-edged bands and wedges cross the water in
> which the mirror image of the far bank is missing or cut off, and they move with the steps; at rest the mirror image is whole.
> Cause: `RENDER-LIST-BUILD` set the world's up direction for the shaders (`RL-FOG(9)` to `(11)`) from the view before `VIEW-POSE`
> was multiplied in, and `MIRROR-FRAME` set the plane's height from the eye, while the shaders work in the view after it. With the
> bob the water's faces no longer lay within 0.02 of the plane for the shader (they then follow the screen-space ray, which cannot
> show what is outside the picture), and the mirror pass mirrored at a plane tilted and shifted by the bob.
> Measured by `acc_cc0135_walk` before the change: redness difference 557 (tenths of a level) at rest, 126, 513, 503, 85, 198 and
> 564 in the six pictures of the walk; after it: 557 at rest, 554, 556, 553, 555, 559 and 563.

> [!NOTE]
> The beta and the vanilla mode keep the up direction of the view without the view effects for their render-distance fog
> (FR-003); the vibrant mode's fog uses the direction of the view as drawn.
