---
spile: ticket
id: CC-0069
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: [CC-0066]
  relates_to: []
  supersedes: []
implementation:
  branch: 006-lane-lightbeta
  pr:
---

# CC-0069: Beta lighting mode

## Summary
In the beta lighting mode the world is lit flat, one brightness per face, without smooth lighting or ambient occlusion, with light levels and a night modelled on Minecraft Beta.

## User Stories

### As a Player, I want the look of Minecraft Beta lighting
- Given the beta mode, when I look at terrain, then every face has one brightness and corners are not darkened.
- Given the beta mode, when a place has a light level, then its brightness is the Beta value of that level.
- Given the beta mode, when night falls, then sky-lit places darken as they did in Beta.

## Functional Requirements
- FR-001 (operator, 2026-11-28): "Beta will render most similar to that, but mimic Minecraft beta lighting".
- FR-002: flat per-face shading; no smooth lighting, no ambient occlusion.
- FR-003: the brightness of each light level and the night behaviour come from a written description of Beta lighting in `docs/`; no value is invented in code (constitution Principle II).
- FR-004: the look is reviewed by the operator from the screenshots of CC-0066.
- FR-005 (operator, 2026-11-29), asked what "that" in FR-001 refers to and where the Beta brightness values should come from: "I think the main difference between beta and vanila is the lack of smoothing, each face is lit evenly."
- FR-006 (the orchestrator's reading of FR-005, not the operator's words): the beta mode is the vanilla mode's lighting without smooth lighting and without ambient occlusion, every face one brightness; the brightness of a light level, the day and night behaviour and the tint come from the same documented light map as the vanilla mode (`docs/protocol/12-client-rendering.md` section 1.8), so FR-003 is met by the documents the vanilla mode already uses and no separate table of Beta values is needed.

## Open Questions
- What does "that" in the operator's sentence refer to: the present rendering of CobolCraft, or the vanilla mode? Answered by FR-005 (operator, 2026-11-29) as read in FR-006: the vanilla mode.
- Where do the Beta values come from? No document under `docs/` describes Beta lighting. Answered by FR-005 (operator, 2026-11-29) as read in FR-006: from the light map the vanilla mode uses; no Beta table.

## Notes
> [!NOTE]
> Current state (survey of 2026-11-28): today's terrain is already flat per face (`client/src/mesher.cob:1-18`), with brightness `max(factor × block/15, 0.1)` and `factor × sky/15` and a daylight of 0.2 to 1.0 (`client/src/sky.cob`). `docs/design/` and `docs/protocol/` hold nothing on a Beta-like mode.

> [!NOTE]
> State of the implementation (2026-11-29, branch 006-lane-lightbeta, on origin/006-lighting 1c55e0d5). Survey before the change, the beta mode against the vanilla mode with the `ao` option off: terrain and fluids were lit vertices in both, one light for the face and occlusion 255 (none) in both; the beta mode was drawn by the world vertex shader as max(max(shade x block / 15, 0.1), shade x sky / 15 x daylight) (daylight 0.2 to 1.0, grey), the vanilla mode as shade x the light map (12 section 1.8: block light curve and tint #ffd88c, night sky factor 0.24 with the colour #7a7aff, ambient #0a0a0a, the `gamma` option, flicker, Night Vision, boss darkening, the dimension's inputs); the beta mode had no emission floor (12 section 1.4) and kept the default face table in a dimension with the nether table (12 section 1.1), for blocks and for fluids; entities, ground items, the hand and the arm kept their scalar max(sky x daylight, block) / 15 with each program's floor of 0.1 in the beta mode (`LIGHT-MARK` returned at once) and were lit vertices in the vanilla mode; particles were full bright in the beta mode and had the default light of 42-1 section 4.3 in the vanilla mode.
> Now: the beta mode is the vanilla mode with the smooth lighting never on. `client/src/mesher.cob` takes the flat path of 12 section 1.6 for every block in the beta mode whatever the `ao` option says; `client/src/lit.cob` `LIT-SHADER-PATH` gives the world shaders the light map path (1) for the beta mode, `client/src/lightmap.cob` makes the vanilla light map for it, and `LIGHT-MARK`, `LIT-FLUSH`, `LIT-FLUSH-HAND` and `PARTICLES-MESH` no longer leave the beta mode out. Follows vanilla (nothing beta-specific was decided): the emission floor, the face table of the dimension type for blocks and fluids, the light map inputs (day and night, dimension, `gamma`, flicker, Night Vision, boss darkening), the light of entities, items, the hand and particles, the cell an entity's light is read from. The grey map max(max(x / 15, 0.1), y / 15 x daylight) is now made for the vibrant mode only. The mode 0 branch of `shim/shaders/world.vert` is no longer chosen by the client; the shim is unchanged.

