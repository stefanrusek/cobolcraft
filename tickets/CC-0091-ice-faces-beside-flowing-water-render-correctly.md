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
