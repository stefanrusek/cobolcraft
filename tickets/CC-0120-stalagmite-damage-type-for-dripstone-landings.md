---
spile: ticket
id: CC-0120
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0120: Stalagmite damage type for a landing on an upward dripstone tip

## Summary
docs/protocol/59 section 12.4 gives a landing on an upward pointed dripstone tip the damage type `stalagmite`
(distance + 2.5, multiplier 2.0). The server's fall step (`core/src/player-fall.cob`, feature 003 task T189) deals the
amount of that row as fall damage (`CAUSE-FALL`): the player damage causes of `core/copy/RULES.cpy` hold no stalagmite
cause, so the Damage Event names the type `fall` and a death shows the fall message.

## Wanted
A player damage cause for `stalagmite` (damage type id, death message, the rules of 17 that name the type) and its use
in `PLAYER-FALL-STEP` when `BSH-FALL-ON` answers damage kind 2.

## Source
Recorded while implementing specs/003-vanilla-movement task T189 (deferred work, constitution Development Workflow).
