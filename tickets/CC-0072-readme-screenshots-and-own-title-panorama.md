---
spile: ticket
id: CC-0072
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: [CC-0067]
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0072: README screenshots and an own title-screen panorama

## Summary
The README shows screenshots of the three lighting modes, and the title screen shows a panorama rendered by CobolCraft itself. The operator named both a follow-up to the lighting modes on 2026-11-28.

## User Stories

### As a Contributor, I want the README to show what the game looks like
- Given the README, when I read it, then it shows a screenshot of each lighting mode that exists, taken by CobolCraft.

### As a Player, I want a title screen panorama of the game's own world
- Given the title screen, when it is shown without a resource pack that brings a panorama, then the background is a panorama rendered by CobolCraft.

## Functional Requirements
- FR-001 (operator, 2026-11-28): the screenshots are added to the README, and CobolCraft generates its own title-screen panorama, as a follow-up.
- FR-002: the README screenshots are made with the comparison facility of CC-0066.
- FR-003: the panorama is six faces rendered by the client from one place in a CobolCraft world, stored as the built-in panorama.

## Notes
> [!NOTE]
> Which world and place the panorama shows is not decided.
