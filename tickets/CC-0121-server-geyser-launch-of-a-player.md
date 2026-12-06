---
spile: ticket
id: CC-0121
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

# CC-0121: The server's geyser launch of a player (MOTION-GEYSER in the block entity phase)

## Summary
specs/003-vanilla-movement task T218 and contracts/motion-engine.md section 4 name a call of `MOTION-GEYSER` in the
server's block entity phase, on the server velocity of a player (59 sections 10.5 and 12.2; 31 part 8 section 9.6). The
core ticks no potent_sulfur block entity (`core/src/be-31-8.cob` holds the rule programs only), so T218 built the player's
own tick (`PLAYER-OWN-TICK`, `core/src/player-motion.cob`) without that call: an erupting geyser changes neither the server
velocity nor the server fall distance of a player.

## Wanted
A pass in the block entity phase of `CORE-TICK` that calls `MOTION-GEYSER` with the motion record of every player for each
erupting or continuous potent_sulfur block under the player (the client's scan: `PHYS-GEYSER`, `client/src/physics.cob`),
with a core test of the velocity gain and of the fall distance cap of 59 section 12.2.

## Source
Recorded while implementing specs/003-vanilla-movement task T218 (deferred work, constitution Development Workflow).
