---
spile: ticket
id: CC-0170
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0171, CC-0172]
  supersedes: []
implementation:
  branch: 022-lane-viewdist
  pr:
---

# CC-0170: The render distance setting is the view distance of a single-player world

## Summary
The view distance of a single-player world is the Player's render distance setting (`renderDistance` of `options.txt`,
docs/protocol/13 section 7.2: 2 to 32, default 12), as docs/design/world-types.md section 11.1 records ("the view distance
is the larger of 2 and the host's render distance"), up to the 16 chunks the client holds (CC-0171). The Client
Information packet carries the setting (docs/protocol/09 section 3.1: "view distance = the client's view distance
setting").

## User Stories

### As a Player, I want the world shown as far as my render distance setting says

- Given the render distance setting 5, when I open a single-player world, then the world is loaded and drawn out to 5
  chunks in every direction (121 chunks) and the distance fog ends at 80 blocks.
- Given the render distance setting 16, when I open a single-player world, then the world is loaded and drawn out to
  16 chunks in every direction.
- Given a render distance setting above 16, when I open a single-player world, then the world is loaded and drawn out
  to 16 chunks in every direction.
- Given any render distance setting, when I join a server, then the server is told that setting as my requested view
  distance.

## Functional Requirements
- `SP-OPEN` (`client/src/sp-host.cob`) sets `CS-VIEW-DISTANCE` of the hosted world from `SP-VIEW-DISTANCE`: the option
  `renderDistance`, at least 2, at most `CL-VIEW-MAX` (16: `CL-MAX-CHUNKS` 1089 replica rows are the 33 x 33 chunks of
  distance 16). It applies to the in-process host and to the child process (the settings record of the handshake).
- `CLP-CONFIG-START` and `CLP-CLIENT-INFO` write the option `renderDistance` as the view distance byte of Client
  Information (docs/protocol/03).
- The Login packet's view distance is the hosted world's (docs/protocol/09 section 3.2), so the render-distance fog of
  docs/protocol/12 section 3.3 ends at that distance x 16 blocks.
- The setting is read when the world is opened. A change of the setting while the world is open is CC-0172.

## Notes
> [!NOTE]
> Before the fix `SP-DEFAULTS` set the view distance of every hosted world to 8 and both Client Information builders
> wrote the byte 8; the option `renderDistance` was read by nothing. Play-test report of 2026-12-03 (release build of
> `006-lane-intfast` at e3f87d6e, standard world, `options.txt` with `renderDistance:32`): "rendering is set to 32
> chunks, but that feels like a lot smaller".

- Measured before the fix (`client/tests` probe on 022-lane-viewdist at 90e4e76a, debug build, in-process host,
  standard world of seed text `viewdist`, option `renderDistance` 32, the client stepped at 16 ms a frame in real time,
  machine load average 7 to 9): hosted view distance 8; Login view distance 8; the core sent 289 chunks (17 x 17), the
  client held 289 and had meshes for 289; the frame listed 873 draws; render-distance fog from 115.2 to 128 blocks; far
  plane 512 blocks.
- Measured with the hosted view distance forced to 16, same set-up: Login 16; 1089 chunks sent, held and meshed; 3026
  draws in the frame (`CL-MAX-DRAWS` 8192); fog from 230.4 to 256 blocks. The 289th chunk arrived between 125 and
  133 s after the join at distance 8; the 1089th between 614 and 660 s after the join at distance 16 (debug build
  under the load named above; the release build was not measured).
- Tests: `client/tests/acc_cc0170_render_distance.cob`, `client/tests/test_client_info_distance.cob` (9 of their 15
  cases failed with the entry points present and the three call sites not yet changed; 15 pass).
- Checks on 0f003916 (2026-12-03): the client package's tests 94213 passed, 1 failed (`test_render_list_digest`, "with the
  translucent sort on": the same observed digest as on 019-integration before this change); client lint 0 failed;
  `make cover-changed SINCE=origin/019-integration` 0 uncovered changed lines.
- Not checked: the release build, the child-process host and a window on screen at the distances 12 and 16 (frame
  rate, time to fill).
- `TEST-SP-START` (`client/tests/CLTEST.cpy`) sets the option to 2; `TEST-RENDER-DISTANCE` sets it in a test.
