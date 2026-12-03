---
spile: ticket
id: CC-0158
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0157]
  supersedes: []
implementation:
  branch: 021-lane-endpoem
  pr:
---

# CC-0158: The end poem

## Summary
A player who leaves the End through the exit portal for the first time reads CobolCraft's own end poem on a scrolling text screen before arriving in the overworld.

## User Stories

### As a Player, I want to read the end poem when I first leave the End through the exit portal
- Given I am in the End and have not left it through the exit portal before
- When I step into the exit portal
- Then the end poem screen opens and its lines scroll up from the bottom edge, stanza after stanza
- Given the end poem screen is open
- When the last line has left the top edge
- Then the screen closes and I arrive at my respawn point in the overworld
- Given the end poem screen is open
- When I press Escape
- Then the screen closes and I arrive at my respawn point in the overworld
- Given I have read the end poem once
- When I step into the exit portal again
- Then I arrive at my respawn point at once and no screen opens

## Functional Requirements
- FR-001 (story 1): the poem's text, its keys and the screen (rows, scroll, end, Escape) are those of docs/design/builtin-ui-art.md section 6.3 (Decision UI-30). The text the standard game shows at this point is not used.
- FR-002 (story 1): the screen opens on Game Event 4 `WIN_GAME` (docs/protocol/05a-play-clientbound-00-71.md "Game Event"; docs/protocol/39-portals.md section 7.3 step 1 and section 7.5), and closing it sends Client Command `PERFORM_RESPAWN` (docs/protocol/05c-play-serverbound.md; 39 section 7.5).
- FR-003 (story 1): between `WIN_GAME` and the Client Command the end portal does not move the player (39 section 7.5: `showEndCredits` takes the player out of the level, and the respawn of `PERFORM_RESPAWN` puts her into the destination level).

## Notes
> [!NOTE]
> Observed by the operator in a play-test on 2026-12-03 (branch 019-integration): "the end portal worked but no poem (If small we should make our own poem)". After the dragon's death the exit portal returned the player to the overworld and nothing was shown in between.
