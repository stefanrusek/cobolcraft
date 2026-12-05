---
spile: ticket
id: CC-0171
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0170, CC-0172, CC-0126]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0171: A render distance above 16 chunks, up to the setting's 32

## Summary
The render distance setting goes to 32 chunks (docs/protocol/13 section 7.2), and the view distance of a single-player
world is that setting (docs/design/world-types.md section 11.1). Since CC-0170 a single-player world is loaded and
drawn out to the setting, but no further than 16 chunks: fixed table sizes of the client and the core hold no more.
This ticket records the limits and the measured numbers. The options screen shows the stored setting (for example
"32 Chunks") while the world is 16 chunks.

## Wanted
A single-player world loaded and drawn out to the render distance setting for every value of the setting (17 to 32),
or the setting's range ending where the game's does (docs/protocol/13 section 7.2 describes a range that ends at 16 or
at 32 by a memory test).

## The limits (read from the sources at 022-lane-viewdist, 2026-12-03)

A view distance d is (2d + 1) x (2d + 1) chunks: 16 is 1089, 22 is 2025, 32 is 4225.

| Limit | Where | Value | Distance it allows | For 32 |
|---|---|---|---|---|
| Replica chunk rows | `CL-MAX-CHUNKS`, `WR-CHUNK` (`client/copy/CLCONST.cpy`, `CLSTATE.cpy`) | 1089 | 16 | 4225 |
| Mesh slot ids of the sections | `MESH-SLOT-BASE` + 48 a row, below `MESH-SLOT-ENTITIES` 65000; the shim's ids end at 65535 (`CLCONST.cpy`) | 1354 rows | 17 (1225 rows) | 202,800 ids |
| Chunk feed square | `CF-MAX-D`, `CF-CELLS`, `WS-OLD-FLAG` of `CHUNK-FEED-MOVE` (`core/copy/CHUNKFEED.cpy`, `core/src/chunk-feed.cob`) | 22, 2025 | 22 | 32, 4225 |
| Core chunk cache rows | `CORE-MAX-CHUNKS`, `CK-ENTRY`, `CK-BUCKET` (`core/copy/CORESTATE.cpy`) | 4096 | 31 for one player with nothing else loaded (3969) | 4225 and the chunks outside the view |
| Chunk cells | `CE-CHUNK-BYTES` (`contract/copy/CELLS.cpy`), one area a chunk in the replica and one in the core cache | 304,640 bytes | 331.8 MB for 1089 chunks, in each of the two | 1287.1 MB in each of the two |
| Frame draw list | `CL-MAX-DRAWS` (CC-0126) | 8192 | 3026 draws measured at 16 | not measured |
| Frame upload list, shadow draw lists | `CL-MAX-UPLOADS`, `CL-MAX-SHADOW-DRAWS` | 4096, 2048 | not measured | not measured |
| Far plane | `WS-FAR` of `RENDER-LIST-BUILD` (`client/src/render-list.cob`) | 512 blocks | the corner of the square of 16 is 373 blocks away | docs/protocol/12 section 6.9: max(render distance x 64, cloud range x 16) |
| Chunks sent a tick | `CF-SENDS`, `CF-BUDGET-US`, `CF-LOOKS` (`CHUNKFEED.cpy`) | 8, 6000 us, 12 | see the measured rates | see the measured rates |
| Meshing a frame | `CL-MESH-BUDGET-US`, `CL-MESH-CREDIT-US` (`CLCONST.cpy`) | 4000 us, 7000 us | see the measured rates | see the measured rates |

When the replica has no free row `WORLD-ROW-NEW` (`client/src/world-replica.cob`) gives the new chunk the row of the
chunk farthest from the player; the core does not learn of it and does not send that chunk again.

## Measured (2026-12-03)
Probe: a client test on 022-lane-viewdist at 90e4e76a, debug build, in-process host (`CC_SP_PROCESS=0`), new standard
world of seed text `viewdist`, the player standing where they joined, the client stepped at 16 ms a frame in real time
with the generation workers of `GEN-WORKERS-AUTO`; machine load average 7 to 11 from other test runs. The release
build and the child-process host were not measured. Logs: `gatefast-logs/viewdist/probe-std-*.log` on the operator's
machine.

| Hosted view distance | Login view distance | Feed distance | Chunks the core sent | Chunks the client held | Chunks with meshes | Draws in the frame | Fog start to end (blocks) | Seconds from the join to the last chunk |
|---|---|---|---|---|---|---|---|---|
| 8 (every world before CC-0170) | 8 | 8 | 289 | 289 | 289 | 873 | 115.2 to 128 | 125 to 133 |
| 16 | 16 | 16 | 1089 | 1089 | 1089 | 3026 | 230.4 to 256 | 614 to 660 |
| 32 (forced past `CL-VIEW-MAX`) | 32 | 22 | 1560 of 2025 when the probe ended | 1089 | 1089 | 2747 | 460.8 to 512 | the 1089th row was taken after 697 to 708; the probe ended 1132 after the join |

At 32 the fog ended at 512 blocks while chunks were held no further than the replica's 1089 rows, and the draws fell
from 3006 to 2747 while the core went on sending (rows of nearer chunks given to farther ones).

## Notes
- The same limits apply to a server whose `view-distance` is above 16: the core sends its configured distance to every
  player (`CS-VIEW-DISTANCE`), whatever view distance the player's Client Information asks for (`PL-VIEW-DISTANCE` of
  `CORESTATE.cpy` is stored and read by nothing). docs/protocol/09 section 3.1 says the server reads that view
  distance; no document says what the server does with it.
- Source: play-test report of 2026-12-03 ("rendering is set to 32 chunks, but that feels like a lot smaller"),
  diagnosed on 022-lane-viewdist.
