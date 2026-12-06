---
spile: ticket
id: CC-0206
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0173, CC-0205]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0206: The view left by a teleport is written after the arrival is served

## Summary
When a player teleports in a single-player world, the chunks of the view they left are written to the save and
released without holding back the teleport: the client receives its new position, and the feed sends the first
arrival chunks, before or while the old view is written, not after.

## User Stories

### As a Player, I want my new position to reach me at once after a teleport, so that the game does not stand still on the old view

- Given a single-player world with a full view at render distance 12, some of its chunks changed
- When I teleport more than a view away
- Then the client receives the Player Position of the teleport in the tick of the teleport, and the changed chunks of
  the old view are written over the following ticks or after the arrival chunks are sent

## Functional Requirements
- `CHUNKS-UNLOAD` of the view a teleport leaves does not run to its end inside the teleport's tick before the
  teleport's packets are sent; the work is spread or put behind the arrival.
- No changed chunk is lost: every changed chunk of the old view is written before it is released, and a save or a
  shutdown in between writes the rest.
- The time from the teleport command to the Player Position held by the client is measured in the release build with
  the default host, before and after.

## Notes
> [!NOTE]
> Measured on 2026-12-04 while working CC-0205 (release build, default host, render distance 12, load average 9 to
> 28, one run of each case): after `tp` to a place 187 chunks away the client received the Player Position 0.619 s
> after the command on 019-integration at c11d1881, and 0.730 s and 0.797 s after it in two runs with CC-0205; on a
> second visit 0.052 s at c11d1881 and 0.531 s with CC-0205. In the trace of c11d1881 the first request for an arrival chunk came 0.597 s after
> the command, after `CHUNKS-UNLOAD` of the old view; with CC-0205 the requests are made before it (0.007 s) and the
> workers generate during it.

- The operator's report behind CC-0205: "teleporting into new chunks take so long that you think it didn't work".
- The generation of the arrival chunk (1.3 to 1.6 s in these runs) runs in the workers during this time, so the time
  to the first drawn arrival chunk is not bounded by this step in the measured runs.
