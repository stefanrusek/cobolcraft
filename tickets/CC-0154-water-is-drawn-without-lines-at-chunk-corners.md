---
spile: ticket
id: CC-0154
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch: 
  pr:
---

# CC-0154: Water is drawn without lines at chunk corners

## Summary
A water surface is drawn as one unbroken surface across chunk borders and chunk corners: no line appears where chunks meet.

## User Stories

### As a Player, I want a water surface without lines where chunks meet
- Given a water surface that spans the corner where chunks meet
- When I look down at it
- Then I see the water's surface only, with no line along the chunk borders

## Functional Requirements
- FR-001 (first story): the client draws no line on a water surface along a chunk border or at a chunk corner.
- FR-002 (first story): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-03 from a play-test: "at chunk corners there is a water render glitch. we don't need to fix it just make a ticket".
>
> Observed (picture in this ticket's folder: CC-0154-water-is-drawn-without-lines-at-chunk-corners/2026-12-03_08.25.34.png, taken from a boat, looking down at a water surface): two thin dark lines meet at a right angle near the centre of the screen, one running horizontally and one running down the screen. The horizontal line turns orange towards its right end.
>
> The cause is not investigated.
