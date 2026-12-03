---
spile: ticket
id: CC-0159
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0158]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0159: A player reading the end poem is out of the End

## Summary
While the end poem screen is open, the player is no longer in the End: nothing there can hurt or move her, and other players do not see her there.

## User Stories

### As a Player, I want nothing in the End to reach me while I read the end poem
- Given the end poem screen opened when I stepped into the exit portal
- When a mob reaches the place where I stood, or damage would be dealt there
- Then I lose no health and I am not moved
- Given another player is in the End while I read the end poem
- When they look at the exit portal
- Then they do not see me there

## Functional Requirements
- FR-001 (story 1): `showEndCredits` dismounts the player and removes her from her level with the reason `CHANGED_DIMENSION` while she stays in the player list (docs/protocol/39-portals.md section 7.5 step 1); the respawn of Client Command `PERFORM_RESPAWN` puts her into the destination level (section 7.5, `PlayerList.respawn` steps 1 to 8).

## Notes
> [!NOTE]
> State on branch 021-lane-endpoem (2026-12-03), after CC-0158: between Game Event 4 and Client Command `PERFORM_RESPAWN` the core keeps the player's entity in the End. Only the end portal stops acting on her (END-PLAYER-TICK, core/src/end-travel.cob). She can be hurt and killed there, she is sent to the other players, and a player who dies then gets the death respawn (END-CREDITS-RESPAWN clears wonGame; core/tests/acc_cc0158_end_exit.cob holds that case).
