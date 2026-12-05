---
spile: ticket
id: CC-0181
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0157, CC-0180]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0181: A living ender dragon is the fight's dragon again after the world is opened again

## Summary
A world saved while the ender dragon is alive holds that one dragon, with her health, when it is opened again, and the fight goes on with her.

## User Stories

### As a Player, I want the dragon I was fighting to still be there, as hurt as I left her, when I come back to my world
- Given the ender dragon of my world is alive and has lost health
- When I save and leave the world and open it again
- Then the End holds exactly one ender dragon, with the health she had, and the boss bar shows it

## Functional Requirements
- The saved form of the dragon and of the fight's reference to her (`dragon_uuid`) is in docs/protocol/45-entity-nbt-9-bosses-and-decorations.md (section 3.1 for the fight; the dragon's own section of that document) and docs/protocol/38-end.md section 9.1 item 7. Which sections cover the dragon's own saved fields was not checked when this ticket was written.

## Notes
> [!NOTE]
> Found on 2026-12-03 (branch 024-lane-endsave, with the change of CC-0180) by an experiment that is not in the repository (source and log: /Users/stefanrusek/Code/gatefast-logs/endsave/test_tmp_dragon_reload.cob.txt, core-green2.log). A standard world, a player in the End, the fight's dragon made, her health set to 150, the world saved and opened again, the player joined, 40 ticks. Observed: right after the open one ender dragon entity is in the tracker (read from the entity files); after 40 ticks there are two, and the dragon the fight knows has health 200.
>
> Read in the code: the dragon's running state (DG-STATE, core/copy/DRAGSTATE.cpy) and the fight's knowledge of a dragon (FR-HAS-DRAGON, core/copy/FIGHTRT.cpy) are memory only; the saved fight state never holds `dragon_uuid` (EF-HAS-UUID is not set by core/src/fight-44.cob). The entity read back from the files is not the fight's dragon, so the fight makes a new one (38 section 9.1 item 7: no dragon UUID).
>
> Not investigated: what the earlier version did in the same case, and whether the entity read back is drawn or moves.
