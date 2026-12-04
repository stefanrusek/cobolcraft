---
spile: ticket
id: CC-0180
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0157, CC-0158]
  supersedes: []
implementation:
  branch: 024-lane-endsave
  pr:
---

# CC-0180: The open exit portal of the End stays open after the world is opened again

## Summary
After the ender dragon was killed, the exit portal on the End's main island is still an open portal when the world is saved, left and opened again, and it still takes a player to the overworld.

## User Stories

### As a Player, I want the exit portal I opened by killing the dragon to still be open when I come back to my world, so that I can leave the End
- Given I killed the ender dragon in my world and the exit portal on the End's main island is open
- When I save and leave the world, or quit the game, and open the world again
- Then the exit portal is still open, no dragon and no boss bar have come back, and stepping into the portal takes me to the overworld
- Given the end poem was showing for me when the world was saved
- When I open the world again and join
- Then the portal I stand in takes me to the overworld without showing the poem again
- Given my world was saved by an earlier version with the exit portal closed again after a reload
- When I open it and enter the End's main island
- Then the dragon is there again, and killing her opens the exit portal

## Functional Requirements
- FR-001 (story 1): the state scan of the dragon fight runs while the saved fight state asks for it (`needs_state_scanning`), clears that flag, and the flag is saved with the rest of the fight state (docs/protocol/45-entity-nbt-9-bosses-and-decorations.md sections 3.1 and 3.3; docs/protocol/38-end.md section 9.1 item 6).
- FR-002 (story 1): the scan follows 45-9 section 3.3 steps 1 to 3: an active exit portal means previously killed, otherwise not previously killed and the inactive portal is built; no living dragon means dragon killed; a living dragon is adopted with an active portal and discarded without one; a fight not previously killed is not killed.
- FR-003 (story 1): the boss bar is visible only while the dragon is not killed (45-9 section 3.3, tick order 1).
- FR-004 (story 1): a player with `seenCredits` set who is inside an end portal block of the End is taken to her respawn point (docs/protocol/39-portals.md sections 7.3 and 7.4); `wonGame` is not saved.
- FR-005 (story 1): the running state of the fight (the bar and its players, the counters, the dragon it knows) is that of the open world: it starts again when a world is opened (45-9 section 3.2).

## Notes
> [!NOTE]
> Observed by the operator in a play-test on 2026-12-03 (release build of 019-integration, a standard single-player world): "saving and reloading reverted the end portal, so now I'm stuck in the end". The dragon had been killed and the exit portal had worked before the reload.
>
> Found on 2026-12-03 (branch 024-lane-endsave), reproduced by core/tests/acc_cc0180_end_reload.cob, which saves such a world and opens it in a new process. The fight controller (core/src/fight-44.cob) ran its state scan on the first fight tick of every process: it kept a flag of its own in memory (FR-SCANNED) and never read or cleared the saved `needs_state_scanning`, which was written as true on every save. The scan looked for an active portal only at the stored portal location itself, which is the bedrock pillar and never an end_portal block, so it always found none and placed the inactive podium again: the 20 end_portal blocks became air. The saved flags stayed killed and previously killed, so no dragon was made and nothing could open the portal again.
>
> The fight state file itself (dragon killed, previously killed, portal location, gateways) was written and read back correctly, and the per-player `wonGame` flag of CC-0158 was not involved: it is not saved, and a player whose `seenCredits` was saved is taken out by the portal at once.
>
> Built on that branch: FR-001 to FR-005. The scan's test for an active portal looks at the 5 x 5 cells round the stored portal location at its height, not at every chunk from -8 to 8 as the docs describe, and the inactive podium is placed whenever no active portal is found (the docs place it only when no portal pattern is found; the pattern is not in the docs).
>
> A world saved by the earlier version: its fight file says scan pending. If its exit portal blocks are still there, the scan finds them and nothing changes. If they were already turned to air and saved, the scan follows 45-9 section 3.3 step 3: not previously killed, not killed, and the fight makes a new dragon on that tick; her death opens the portal (third story; the last cases of acc_cc0180_end_reload.cob). A world saved with a living dragon and scan pending loses that dragon to the scan and gets a new one on the same tick (step 2).
>
> Also found: the fight's running state outlived the world it belonged to when another world was opened in the same run; in a world without the End the fight then kept ticking on the dimension row of the earlier world (core/tests/test_fight_reset.cob). CORE-WORLD-OPEN now starts it again (FIGHT-RESET).
