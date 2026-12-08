---
spile: ticket
id: CC-0222
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-07
relations:
  depends_on: []
  relates_to: [CC-0219]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0222: Villagers do not summon an iron golem while one is near

## Summary
The villager's golem detection (the GolemSensor rescan every 200 ticks, docs/protocol 44-3 section 4.3 and 19 section
22.10) is modelled, so villagers that slept do not summon another iron golem while a golem is beside them.

## User Stories

### As a Player, I want a village to keep a sensible number of iron golems
- Given villagers that slept and an iron golem near them, when the 599-tick summon timer runs out, then no further
  golem is summoned while the golem is detected (44-3 section 4.3, 19 section 22.10).

## Functional Requirements
- The golem-detected memory is set and refreshed by the 200-tick rescan as 44-3 section 4.3 and 19 section 22.10 state,
  and the summon checks it.

## Notes
> [!NOTE]
> Today villagers that slept summon an iron golem every 599 ticks even with a golem beside them: the 200-tick golem
> check is not modelled (core/src/mob-vil-golem.cob header says so). Found by lane entfull (CC-0219); bounded by time,
> not by chunks visited, so it was not the cause of CC-0219.
