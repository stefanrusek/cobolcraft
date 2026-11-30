---
spile: ticket
id: CC-0091
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-30
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch: 010-lane-icefaces
  pr:
---

# CC-0091: Ice surfaces beside flowing water render correctly

## Summary
Along the boundary between an ice sheet and flowing water the client draws a row of sloped wedge faces dropping from the ice top towards the water. Ice is a full block and its faces must not follow the fluid level.

## User Stories

### As a Player, I want ice to look like full blocks next to water
- Given an ice block beside flowing water
- When the chunk is meshed and drawn
- Then the ice faces are the plain full-block faces; only the fluid surface follows its level

## Functional Requirements
- FR-001: the mesher does not give ice the fluid slope.
- FR-002: a mesher test with ice beside a flowing water cell checks the ice faces.
- FR-003: the check against a real window is the operator's.

## Notes
> [!NOTE]
> Operator play-test, 2026-11-30, release build of 006-lane-vibrant bd57cb1c with leaves and optpage (contains 006-lighting 80229540), standard world: "2 bugs, one is worldgen that should have been fixed a long time ago, but seems not to have. The water next to ice sheets is always flowing instead of being a source. The other bug is that the ice surfaces are rendered wrong when next to flowing water." Evidence: /Users/stefanrusek/Code/gatefast-logs/lighting/playtest/rec-1452.mov and rec-1452-sheet1.png to sheet3.png. Reported by fabolcraft; block states were not checked, and no earlier ticket on this was found in tickets/ (searched 2026-11-30): confirm before fixing, and if an older ticket exists this is a regression with relates_to.

> [!NOTE]
> Operator addition, 2026-11-30: "the ice bug occurs from the opposite direction".

> [!NOTE]
> Lane 010-lane-icefaces, 2026-11-30. Two causes were found; the first is fixed on the branch, the second is not.
> 1. Fixed. 29a section 10.2 leaves a solid neighbour out of a fluid corner height (-1.0); the fluid mesher did so only for a neighbour that occludes, so ice (and glass, and every solid block that does not occlude) counted as 0.0 and pulled the water's corners at the ice down: a source's edge at the ice stood at 0.808 instead of 0.889, flowing water of amount n at n / 18 instead of n / 9. The same with the ice on the north, south, east and west side of the water (red run: 36 of 144 cases failed, 9 per side). The state tables now hold isSolid of every state (24 part 1 section 5.2: forceSolidOn, forceSolidOff, dynamicShape, then the bounding box of the collision shape) and the mesher reads it. Test: client/tests/acc_cc0091_ice_water.cob (ice on each of the four sides, levels 0 to 7 and falling; water edge heights, 30 ice faces, every ice vertex on a cube corner).
> 2. Not fixed: the row of wedges of the recording. The translucent mesh of a section is drawn in the order the mesher made it, without depth write; only whole sections are sorted back to front. Where an ice face and a water face overlap on the screen the one meshed later is painted over the other, whichever is nearer, and half of each wall quad between ice and water shows: one triangle per block. It depends on the direction of view: a trough along z between two rows of ice shows the wedges on both banks seen from the south and none seen from the north (pictures after-four-from-south.png, after-four-from-north.png, and the same before fix 1, in /Users/stefanrusek/Code/gatefast-logs/lighting/icefaces/). The mesh is as the docs say (the ice face toward the water is one full quad, the water's side a quad up to its corner heights). docs/protocol holds no rule for the order of the translucent terrain quads inside a section (12, 29a, 08 and 24 part 1 searched for sort and depth write).
> The pictures show a scene placed by commands (ice beside a source that flows along it), not the frozen ocean of the recording. No real window was used.
> Counts for fix 1 (2026-11-30, default FPFAST=1): acc_cc0091_ice_water red 108 passed 36 failed, green 144 passed 0 failed; `make cover-changed SINCE=origin/010-ice-bugs JOBS=4`: passed 92390 failed 4, coverage 298 objects, 0 uncovered changed lines; the 4 failed programs (acc_f2us3_skin, acc_f2us3_user_pack, acc_f2us4_open_folder, acc_f2us5_seams) were coverage binaries built before the change of CLSTATE.cpy ("LINKAGE item CLIENT-STATE too small in the caller") and pass rebuilt: passed 19 failed 0; client lint 935 files, 0 failed; convergence acc_bugmesh_faces passed 4 failed 0, acc_bugmesh_distance passed 4 failed 0. The status stays implementing: cause 2 is open.
