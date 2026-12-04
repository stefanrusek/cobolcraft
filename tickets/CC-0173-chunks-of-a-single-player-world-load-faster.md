---
spile: ticket
id: CC-0173
type: bug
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

# CC-0173: The chunks of a single-player world load faster

## Summary
Since CC-0170 a single-player world is loaded out to the render distance setting, up to 16 chunks (1089 chunks instead
of the 289 of the former fixed distance of 8). The chunks further out arrive and appear slowly. This ticket asks for
the view to fill faster, and first for a measurement of what bounds the rate in the release build.

## User Stories

### As a Player, I want the terrain out to my render distance to appear soon after I join or move, so that the world does not fill in around me for a long time

- Given a single-player world and a render distance setting of 16
- When I join the world, or travel so that new chunks come into the view
- Then the chunks of the view are loaded and drawn at a rate that is measured and recorded here, in the release build
  with the default host, and that the operator accepts in play

### As a Player, I want the place I teleport to to appear promptly, so that I can tell the teleport worked

- Given a single-player world
- When I teleport to a place whose chunks were never generated (new chunks)
- Then the chunks around the arrival point are generated, sent and drawn first, soon enough that the arrival is seen

## Functional Requirements
- The time from a teleport into chunks that were never generated until the chunk under the player and its neighbours are drawn is
  measured in the release build with the default host, and recorded. The same teleport into chunks that exist in the
  save but are not loaded is measured beside it, so that the share of generation is known.
- The rate at which the view fills is measured in the release build with the child-process host (the default host), at
  render distances 12 and 16, standing still after a join and while travelling: chunks generated, sent, held and with
  meshes over time.
- The measurement names which step bounds the rate: generation (`gen-queue.cob`, bound by the wall clock), the chunk
  feed (`CF-SENDS` 8 a tick, `CF-BUDGET-US` 6000, `CF-LOOKS` 12 in `core/copy/CHUNKFEED.cpy`), or the client's meshing
  (`CL-MESH-BUDGET-US` 4000, `CL-MESH-CREDIT-US` 7000 in `client/copy/CLCONST.cpy`).
- The bound is raised or removed without the frame rate or the tick rate dropping; the numbers before and after are
  recorded.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-03 in the release build of 019-integration at 4b758fe5, render distance fixed by
> CC-0170: "render distance is much better", and "the chunk load in a bit to slow, this is a ticket not something to
> fix right now".

> [!NOTE]
> Observed by the operator on 2026-12-03 in the same build: "teleporting into new chunks take so long that you think
> it didn't work".

- Measured so far, in a debug build under machine load only (CC-0171, "Measured"): with a hosted view distance of 16
  the last chunk arrived 614 to 660 s after the join; with 8 it arrived 125 to 133 s after the join. The release build
  and the child-process host were not measured.
- Which of the three steps bounds the rate is not known.
