---
spile: ticket
id: CC-0125
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch: 014-lane-deathcrash
  pr:
---

# CC-0125: The render list's upload table holds every frame's uploads after a respawn

## Summary
A frame's render list never lists more mesh uploads than `RL-UPLOAD` has entries (`CL-MAX-UPLOADS`, 4096). A row whose
mesh slots are to be freed is taken in a frame only while the list has room for all of its uploads (two for each of the
`CL-MAX-SECTIONS` sections, 48), and the section uploads leave room for every upload the frame lists after them (the
entity mesh, the UI mesh and the 19 meshes of `RENDER-MESH-ADD`: 21).

## User Stories

### As a Player, I want the game to keep running after I die and respawn

- Given a single-player world at a view distance of 7 or more in the vibrant lighting mode, when a zombie kills me and
  I respawn, then every frame is drawn and the game keeps running.
- Given rows of the replica whose mesh slots are still to be freed, when new section meshes are uploaded in the same
  frame, then the frame lists no more than `CL-MAX-UPLOADS` uploads and the remaining rows are freed in later frames.
- Given more new section meshes in one frame than the upload list holds, when every other mesh of the frame is uploaded
  too, then the frame lists no more than `CL-MAX-UPLOADS` uploads.

## Functional Requirements
- `RENDER-LIST-BUILD` frees a row's mesh slots only when `RL-UPLOAD-COUNT <= CL-MAX-UPLOADS - CL-UPLOAD-RESERVE -
  2 * CL-MAX-SECTIONS`.
- `CL-UPLOAD-RESERVE` is the number of uploads a frame may list after the section meshes (21).

## Notes
> [!NOTE]
> Before the fix: the release build of the local play-test merge bc36b61e ended with `bus error (signal)` under
> `SUBMIT-FRAME` after "BackTickMC was slain by Zombie" (crash report cobolcraft-2026-12-02-182554.ips: `cc_vk_mesh`,
> `memmove` from the address 0x290000315c). `client/src/render-list.cob` freed a row while `RL-UPLOAD-COUNT <=
> CL-MAX-UPLOADS - CL-UPLOAD-RESERVE - 32` (commit 279961a9, when a row had 16 sections); a row has had 24 sections
> (48 uploads) since commit 0909dcb5. A frame that started a row at a count of 4049 to 4057 wrote up to entry 4105 of
> the 4096; the entries past the table lie over `RL-EN-COUNT`, `RL-EN-UPLOADED`, `RL-EN-BAKES` and `RL-EN-SHIFTS`,
> which `SUBMIT-FRAME` then read as an upload's slot, address and count. `CL-UPLOAD-RESERVE` was 7 (the meshes after
> the sections at commit 279961a9); the frame lists up to 21 uploads after the sections.

- Test: `client/tests/acc_cc0125_death_frames.cob`. Under `-debug` it ended with `subscript of 'RL-U-SLOT' out of
  bounds: 4097` at `src/render-list.cob:390` before the fix of the row guard, and at `src/render-list.cob:845`
  (`RENDER-MESH-ADD`) with the row guard fixed and `CL-UPLOAD-RESERVE` 7.
- `CL-DRAW-RESERVE` is 7 and was not changed; the draws a frame lists after the section draws were not counted here.
- Not verified in the release build with a window (the play-test of the operator).
