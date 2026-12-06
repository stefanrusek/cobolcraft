---
spile: ticket
id: CC-0145
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0067, CC-0146]
  supersedes: []
implementation:
  branch: 018-lane-underwater
  pr:
---

# CC-0145: The water fog's end distance follows the player's water vision

## Summary
With the eye in water the fog ends at `visual/water_fog_end_distance` (96) times max(0.25, water vision) of the local player
and the fog colour is lifted by the water vision (docs/protocol/12-client-rendering.md sections 3.3b to 3.3d). The water
vision is a counter of 0 to 600 client ticks with the eyes in water, read as a value of 0 to 1 (section 3.3b). The client
follows that rule in the beta, vanilla and vibrant lighting modes.

## User Stories

### As a Player, I want the water around me to fog the view when my eyes are under water, so that being under water looks like being under water

- Given my eyes have just gone under water (plains data), When the frame is drawn in any lighting mode, Then the fog starts at
  -8 and ends at 24 and its colour is (0.020078, 0.020078, 0.2048) (12 section 3.3g example 1).
- Given my eyes have been under water for 100, 200 and 600 ticks, When the frame is drawn, Then the fog ends at 57.6, 65.28
  and 96 and its colour is that of examples 2, 3 and 4.
- Given my eyes leave the water, When the next tick has run, Then the water vision reads 0 and its counter falls by 10 a tick.
- Given my feet are in water and my eyes are not, When the frame is drawn, Then the fog is the atmospheric one.

## Functional Requirements
- FR-001: `WATER-VISION-TICK` and `WATER-VISION` (`client/src/water-vision.cob`) keep and read the counter
  `PL-WATER-VISION-TIME` (12 section 3.3b); `PHYS-TICK` moves it after the tick's fluid update; `DIMENSION-ENTER` (Login,
  Respawn) restarts it at 0.
- FR-002: `RENDER-LIST-BUILD` (`client/src/render-list.cob`) multiplies the water fog's end distance by max(0.25, water
  vision) (section 3.3c) and lifts the fog colour (section 3.3d step 4).
- FR-003: `client/tests/acc_cc0145_underwater.cob` asserts the worked examples 1 to 4 of section 3.3g in the three lighting
  modes; `client/tests/test_water_vision.cob` asserts the worked values of section 3.3b.

## Notes
> [!NOTE]
> Behaviour before the change (play-test of the local merge bc36b61e, 2026-12-02: "there is no underwater fog effect at all"):
> `RENDER-LIST-BUILD` took the water vision as the constant 1 for the end distance and as 0 for the colour. The fog handed to
> the shim with the eye in water was colour #050533, strength 1, start -8, end 96 in all three modes at every moment. The
> statement was the same on origin/main, origin/006-lighting-wrapup and origin/003-lane-movement (commit 4c81a287 introduced
> it); the movement lane only renamed the field it reads (`PL-EYE-WATER` to `PL-EYES-WATER`).

- Not done, 12 section 3.3a: the Water row is chosen by the eye flag of the tick (`PL-EYES-WATER`), as before, not by the
  per-frame test at the camera position; in third person and at the surface the two differ.
- Not done, 12 section 3.3e: the water fog attributes are those of the biome cell of the eye, as before
  (`test_render_list_fog_eye`); the Gaussian blend over the surrounding biome cells and the lerp between the values of the
  last two ticks are not made. Open question 37 (the biome of a blend cell) and 39 (probe timing) of 12 belong to that part.
- Not done, 12 section 3.3c: a camera entity other than the local player (no factor, lift 1); the client has no spectating
  through another entity.
- Not done, 12 section 1.8b: the water vision as the light map's night vision factor under Conduit Power (CC-0067).
- 12 Open question 38 (inferred, not traced: whether the local player's tick runs while dead, sleeping, riding or paused): the
  client's counter moves in `PHYS-TICK`, which the client loop runs once per client tick while the player is loaded, not
  sleeping and the game is not paused.
- 12 Open question 40 (which draws use the world fog buffer under water) and 41 (field of view, particles, sounds) were not
  part of this change: every draw keeps the fog it had.
- `client/tests/test_render_list.cob`: the two cases of the eye under water expected the end 96 and 81.60 with a counter of
  0; they now expect 24.00 and 20.40 (12 section 3.3c, section 3.3g examples 1 and 5).
- The vibrant mode's shadows and light in the air under water are not changed.
