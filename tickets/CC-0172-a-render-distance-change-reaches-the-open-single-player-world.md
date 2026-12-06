---
spile: ticket
id: CC-0172
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0170, CC-0171]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0172: A render distance change reaches the open single-player world

## Summary
docs/design/world-types.md section 11.1: the integrated server's view distance is the larger of 2 and the host's render
distance and its simulation distance the larger of 2 and the host's simulation distance, "both re-read every tick".
Since CC-0170 the render distance setting is read once, when the world is opened (`SP-OPEN`, `client/src/sp-host.cob`);
a change on the options screen of the pause menu shows in the world only after it is left and opened again.

## Wanted
- A changed render distance setting applied to the open single-player world: the chunks of the new distance sent or
  forgotten, the Player told the new radius (Set Chunk Cache Radius, docs/protocol/05b 0x61) and the fog following it.
- The simulation distance setting (`simulationDistance`, docs/protocol/13 section 7.2) used the same way; the Login
  packet carries the view distance in both fields today (docs/protocol/09 section 3.2).

## What exists (022-lane-viewdist, 2026-12-03)
- The core has no entry point that changes `CS-VIEW-DISTANCE` of an open world; the hosted child process gets its
  settings once, in the handshake (`SPP-START`, `client/src/sp-proc.cob`).
- `CLIENT-INFO-BROADCAST` (`client/src/protocol-play.cob`) sends Client Information in play only when the skin parts
  byte changed, not when the render distance did.
- The client reads the view distance from Login only (`PL-VIEW-DISTANCE`, `client/src/protocol-world.cob`); it has no
  reader for Set Chunk Cache Radius or Set Simulation Distance.

## Source
Recorded while fixing CC-0170 (deferred work, constitution Development Workflow: the change is in the core package and
the host protocol of the child process, which CC-0170 does not touch).
