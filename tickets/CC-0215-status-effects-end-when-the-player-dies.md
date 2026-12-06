---
spile: ticket
id: CC-0215
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0215: Status effects end when the player dies

## Summary
A player who dies with a status effect respawns without it, as the docs describe for death and respawn.

## User Stories

### As a Player, I want my status effects to end when I die, so that I respawn in a normal state

- Given I have the levitation effect from a shulker's bullet
- When I die and respawn
- Then I have no levitation effect, and no other effect I had when I died

## Functional Requirements
- Which player state is cleared on death and respawn is taken from docs/protocol and docs/design. Doc section not
  located when this ticket was written.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-04 in the release build of 019-integration at a78c6887: "dying with the
> levetation effect causes you to respawn with the levatation effect". Whether other effects are kept as well was not
> recorded.
