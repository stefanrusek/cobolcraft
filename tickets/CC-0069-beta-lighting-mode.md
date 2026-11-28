---
spile: ticket
id: CC-0069
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: [CC-0066]
  relates_to: []
  supersedes: []
implementation:
  branch:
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

## Open Questions
- What does "that" in the operator's sentence refer to: the present rendering of CobolCraft, or the vanilla mode?
- Where do the Beta values come from? No document under `docs/` describes Beta lighting.

## Notes
> [!NOTE]
> Current state (survey of 2026-11-28): today's terrain is already flat per face (`client/src/mesher.cob:1-18`), with brightness `max(factor × block/15, 0.1)` and `factor × sky/15` and a daylight of 0.2 to 1.0 (`client/src/sky.cob`). `docs/design/` and `docs/protocol/` hold nothing on a Beta-like mode.
