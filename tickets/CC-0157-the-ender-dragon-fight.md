---
spile: ticket
id: CC-0157
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0158]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0157: The ender dragon fight

## Summary
In the End's dragon fight the whole dragon is drawn, the damage the dragon deals and takes follows the documents for 26.3, and the dragon's death shows the light beams and the explosions.

## User Stories

### As a Player, I want to see the whole ender dragon
- Given I am in the End while the dragon lives
- When the dragon is in my view
- Then I see its head, neck, body, both wings and tail

### As a Player, I want the dragon to deal and take the damage of 26.3
- Given I fight the dragon in survival mode
- When the dragon's head, neck or a wing reaches me
- Then I lose the health the documents give for that contact
- Given I fight the dragon in survival mode
- When I hit the dragon's head, its neck or another part of it, or destroy the crystal that heals it
- Then the boss bar drops by the amount the documents give for that hit

### As a Player, I want to see the dragon's death sequence
- Given I dealt the killing blow to the dragon
- When the dragon dies
- Then I see it rise with beams of light growing out of it, and explosions around it at the end

## Functional Requirements
- FR-001 (first story): the dragon is drawn with the model parts, the pose and the passes of docs/protocol/34-entity-models-7-nether-end-bosses.md sections 8.1 to 8.5 (flight history, render state, model parts, renderer), with the entity-side inputs of section 8.8.
- FR-002 (second story): contact damage and knock back follow docs/protocol/21-mobs-aquatic-nether-end-bosses-and-entities.md section 6.4 ("Wing and head contact": 10.0 for the head and neck boxes, 5.0 with the wing knock back, not while the dragon was hurt recently); the attacks of the phases follow section 6.4.3.
- FR-003 (second story): damage to the dragon follows section 6.4 of the same document ("Taking damage": none in the dying phase, the phase's filter, `amount / 4 + min(amount, 1)` for a part that is not the head or the neck, only a player's damage or a type in `always_hurts_ender_dragons`, the sitting-damage limit of 50, the killing blow) and "Healing crystals" (1 health every 10 ticks, 10.0 when its nearest crystal is destroyed).
- FR-004 (third story): the death sequence follows docs/protocol/21-mobs-aquatic-nether-end-bosses-and-entities.md section 6.4.4 (200 ticks, the rise of 0.1 a tick, the global world event 1028, the experience awards), the death rays of docs/protocol/34-entity-models-7-nether-end-bosses.md section 8.6 and the particles of docs/protocol/42-particles-7-emitters-entities-events-commands.md rows 6.29 and 6.30 (explosion each tick while dying, explosion_emitter every 10th tick of the death phase).

## Notes
> [!NOTE]
> Observed by the operator in a play-test on 2026-12-03 (v0.2.1 line, branch 019-integration): "most of the dragon doesn't render. Also she deals damage like 1.9 dragon fight rather than the 26.3 dragon fight. I had to go into creative mode to make any sort of progress." and "the cool laser explosion of the dragon wasn't visible."
>
> Screenshot `CC-0157-the-ender-dragon-fight/2026-12-03_09.13.12.png`: in the End with the boss bar "Ender Dragon" showing and hitbox outlines on, a row of neck or spine segments and, further right, a tail are drawn; no body, wings or head are recognisable.
