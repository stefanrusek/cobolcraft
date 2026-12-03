---
spile: ticket
id: CC-0095
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0071]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0095: The render-distance fog measures height along the world's up direction

## Summary
The fog at the render distance is cylindrical: it measures the horizontal distance and the height from the eye separately. The height is measured along the world's up direction at every pitch of the camera, in all three lighting modes.

## User Stories

### As a Player, I want the fog at the render distance to stay the same when I look up or down
- Given a world drawn to the render distance in any lighting mode
- When the player changes the camera's pitch
- Then the fog at the render distance covers the same parts of the world as with a level camera

## Functional Requirements
- FR-001: `shim/shaders/world.frag` and `shim/shaders/world_hdr.frag` compute the fog's height `h` from the view position and the world's up direction in view space (the pushed up vector with the sign of z that fits the view position).
- FR-002: a test shows the render-distance fog of a fixed scene at two pitches.

## Notes
> [!NOTE]
> Current behaviour, 006-lane-vibrant 0db4d521 (2026-12-01): `h = dot(in_view, vec3(push.up_x, push.up_y, push.up_z))` in `shim/shaders/world.frag` (line 42) and the same expression over `fog_view` in `shim/shaders/world_hdr.frag` (line 171). The pushed vector is the view matrix's second column, whose third row is that of -forward; `in_view` is (x, y up, depth), so the vector's z has the wrong sign for it. The twelfth stage of CC-0071 corrected the sign for the mirror test and the ambient weight in `world_hdr.frag` (`world_up`) and left the fog's height unchanged. Shared code, all three modes. The effect on pictures was not measured. Source: `/Users/stefanrusek/Code/cobolcraft/scratchpad/handoffs/vibrant-12.md`.
