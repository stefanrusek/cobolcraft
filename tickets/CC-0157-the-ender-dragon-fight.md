---
spile: ticket
id: CC-0157
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0158, CC-0185]
  supersedes: []
implementation:
  branch: 025-lane-dragon
  pr:
---

# CC-0157: The ender dragon fight

## Summary
In the End's dragon fight the whole dragon is drawn and the dragon's death shows the light beams and the explosions. The damage the dragon deals and takes is CC-0185.

## User Stories

### As a Player, I want to see the whole ender dragon
- Given I am in the End while the dragon lives
- When the dragon is in my view
- Then I see its head, neck, body, both wings, legs and tail

### As a Player, I want to see the dragon's death sequence
- Given I dealt the killing blow to the dragon
- When the dragon dies
- Then I see it rise with beams of light growing out of it, and explosions around it at the end

## Functional Requirements
- FR-001 (first story): the dragon is drawn with the model parts, the pose and the passes of docs/protocol/34-entity-models-7-nether-end-bosses.md sections 8.1 to 8.5 (flight history, render state, model parts, renderer), with the entity-side inputs of section 8.8.
- FR-002 (second story): the death sequence follows docs/protocol/21-mobs-aquatic-nether-end-bosses-and-entities.md section 6.4.4 (200 ticks, the rise of 0.1 a tick, the global world event 1028, the experience awards), the death rays of docs/protocol/34-entity-models-7-nether-end-bosses.md section 8.6 and the particles of docs/protocol/42-particles-7-emitters-entities-events-commands.md rows 6.29 and 6.30 with section 6.29a (made by the client: explosion each tick while the health is 0 or less, explosion_emitter on the death ticks 180 to 200, explosion_emitter on the first and every 10th tick of the death phase while the health is above 0); the server sends the dragon's phase (21 section 6.4: metadata 16).

## Notes
> [!NOTE]
> Observed by the operator in a play-test on 2026-12-03 (v0.2.1 line, branch 019-integration): "most of the dragon doesn't render. Also she deals damage like 1.9 dragon fight rather than the 26.3 dragon fight. I had to go into creative mode to make any sort of progress." and "the cool laser explosion of the dragon wasn't visible."
>
> Screenshot `CC-0157-the-ender-dragon-fight/2026-12-03_09.13.12.png`: in the End with the boss bar "Ender Dragon" showing and hitbox outlines on, a row of neck or spine segments and, further right, a tail are drawn; no body, wings or head are recognisable.
>
> Observed again by the operator on the evening of 2026-12-03: "Dragons wings and torso don't render" and "No drain light show".
>
> Found on 2026-12-03 and 2026-12-04 (branch 025-lane-dragon), each by a test that failed before the change:
> - The baked mesh of a model held 40 boxes; the dragon has 65 (34-7 section 8.3). The boxes after the 40th were dropped: the last tail scale, the body, both wings and all legs. The mesh now holds 65.
> - The figure cull of the view dropped a figure whose position was more than 6 blocks outside the view; the dragon is not culled by the view (34-7 section 8.5).
> - Figures were not drawn beyond 64 blocks (horizontal); the dragon follows the distance rule of 34-1 section 7.5.2.1 (853 blocks and more, by the render distance).
> - The death rays (34-7 section 8.6) and the death particles (42-7 rows 6.29 and 6.30) were not drawn or made by anything.
> - The server did not send the dragon's phase (metadata 16), and did not send a health that changed to 1.0 (the killing blow).
>
> Clean-room round for the particles' sides, counters and order: docs/protocol/42-particles-7-emitters-entities-events-commands.md section 6.29a (reader and reviewer, commit 561992fa).
>
> Not in this ticket: the additive blend of the rays (CC-0186), the dissolve of the model while dying (CC-0187), the client's death ticks only within the server's simulation distance (CC-0188).
>
> Pictures from scripted runs in a superflat world (a summoned dragon): `CC-0157-the-ender-dragon-fight/fixed-living-dragon.png` (head, neck, body, both wings, legs, tail), `fixed-death-phase-explosions.png` (the explosions of the death phase), `fixed-death-beams.png` (the rays of the death, at night).
