---
spile: ticket
id: CC-0145
type: bug
status: draft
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
(docs/protocol/12-client-rendering.md section 3.3, the Water row), and the fog colour is lifted by the water vision (section
3.3, fog colour step 4). The client takes the water vision from a documented rule in both places, in the beta, vanilla and
vibrant lighting modes.

## User Stories

### As a Player, I want the water around me to fog the view when my eyes are under water, so that being under water looks like being under water

- Given my eyes are in water, When the frame is drawn in any lighting mode, Then the water fog's end distance is 96 times
  max(0.25, water vision) with the water vision of the documented rule, times the biome's multiplier (43 section 5).
- Given my eyes are in water, When the frame is drawn, Then the fog colour is the one of 12 section 3.3 steps 1 to 4 with
  that water vision.
- Given my feet are in water and my eyes are not, When the frame is drawn, Then the fog is the atmospheric one.

## Functional Requirements
- FR-001: `RENDER-LIST-BUILD` (`client/src/render-list.cob`) computes the water fog's end distance and the fog colour's
  lift from the local player's water vision.
- FR-002: the water vision's value comes from docs/protocol (constitution Principle II).
- FR-003: `client/tests/acc_cc0145_underwater.cob` asserts the end distance in the three lighting modes.

## Notes
> [!NOTE]
> Current behaviour (play-test of the local merge bc36b61e, 2026-12-02: "there is no underwater fog effect at all"):
> `RENDER-LIST-BUILD` takes the water vision as the constant 1 for the end distance (`COMPUTE RL-FOG(6) = 96 * WS-FOG-MUL`,
> comment "water vision 1") and as 0 for the colour (step 4 is not applied). The fog handed to the shim with the eye in water is
> colour #050533, strength 1, start -8, end 96 in all three modes; a surface 20.5 blocks away gets a fog share of
> (20.5 + 8) / 104 = 0.27, one 10 blocks away 0.17. The statement is the same on origin/main, origin/006-lighting-wrapup and
> origin/003-lane-movement (commit 4c81a287 introduced it); the movement lane only renamed the field it reads
> (`PL-EYE-WATER` to `PL-EYES-WATER`).

> [!NOTE]
> Gap in the docs: 12 section 1.8 (NightVisionFactor), section 3.3 (the Water row and fog colour step 4) name the local
> player's "water vision"; no document under docs/protocol or docs/design gives its value (its range, how it changes while the
> eyes are in water and after they leave it). CC-0067 records the same gap.

- `client/tests/acc_cc0145_underwater.cob` (branch 018-lane-underwater) puts the player on the floor of a trench of water
  through the server's teleport and asserts the fog's colour, strength and start and the picture's blue shift with distance
  in the three modes; it prints the end distance and does not assert it.
