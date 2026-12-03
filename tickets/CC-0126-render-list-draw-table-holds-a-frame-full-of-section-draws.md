---
spile: ticket
id: CC-0126
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0125]
  supersedes: []
implementation:
  branch: 014-lane-deathcrash
  pr:
---

# CC-0126: The render list's draw table holds a frame with more section draws than it has entries

## Summary
A frame's render list never lists more draws than `RL-DRAW` has entries (`CL-MAX-DRAWS`, 8192). The section draws leave
room for every draw the frame lists after them: the entity mesh, the hand's depth clear, the UI mesh and the 19 meshes
of `RENDER-MESH-ADD` (22).

## User Stories

### As a Player, I want every frame drawn at a large view distance

- Given more section meshes in view than the draw list holds, when the frame also draws entities, rain, the block
  highlight, the hitboxes, the hand, the UI and the icons, then the frame lists no more than `CL-MAX-DRAWS` draws in
  the beta, vanilla and vibrant lighting modes.

## Functional Requirements
- `CL-DRAW-RESERVE` is the number of draws a frame may list after the section draws (22).
- The other guards of the draw tables are unchanged: the sky's draws (`sky-render.cob`) are listed only while the list
  has room for them beside the reserve; `RL-MR-DRAW`, `RL-SH-DRAW` and `RL-SH-FAR-DRAW` (2048 entries each) are
  written only below `CL-MAX-SHADOW-DRAWS` (`MIRROR-SECTION`, `shadow.cob`).

## Notes
> [!NOTE]
> Before the fix `CL-DRAW-RESERVE` was 7 (the meshes after the sections at commit 279961a9). The opaque section draws
> stop at `CL-MAX-DRAWS - CL-DRAW-RESERVE` (8185); a frame with 8 or more draws after them wrote past `RL-DRAW`, whose
> next field is `RL-UPLOAD-COUNT`.

- Test: `client/tests/acc_cc0126_draw_list_full.cob` (400 constructed rows of 24 opaque sections in the player's chunk
  of a hosted world; 11 draws after the section draws). Under `-debug` it ended with `subscript of 'RL-D-SLOT' out of
  bounds: 8193` at `src/render-list.cob:852` (`RENDER-MESH-ADD`) before the fix.
- No play-test run reached this state; found by counting while fixing CC-0125.
