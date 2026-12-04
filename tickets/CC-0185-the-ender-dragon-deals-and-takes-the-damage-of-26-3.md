---
spile: ticket
id: CC-0185
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0157]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0185: The ender dragon deals and takes the damage of 26.3

## Summary
In the End's dragon fight the damage the dragon deals and the damage it takes follow the documents for 26.3. This part was moved out of CC-0157 on 2026-12-03 so that CC-0157 holds only what is drawn (the model and the death sequence).

## User Stories

### As a Player, I want the dragon to deal and take the damage of 26.3
- Given I fight the dragon in survival mode
- When the dragon's head, neck or a wing reaches me
- Then I lose the health the documents give for that contact
- Given I fight the dragon in survival mode
- When I hit the dragon's head, its neck or another part of it, or destroy the crystal that heals it
- Then the boss bar drops by the amount the documents give for that hit

## Functional Requirements
- FR-001: contact damage and knock back follow docs/protocol/21-mobs-aquatic-nether-end-bosses-and-entities.md section 6.4 ("Wing and head contact": 10.0 for the head and neck boxes, 5.0 with the wing knock back, not while the dragon was hurt recently); the attacks of the phases follow section 6.4.3.
- FR-002: damage to the dragon follows section 6.4 of the same document ("Taking damage": none in the dying phase, the phase's filter, `amount / 4 + min(amount, 1)` for a part that is not the head or the neck, only a player's damage or a type in `always_hurts_ender_dragons`, the sitting-damage limit of 50, the killing blow) and "Healing crystals" (1 health every 10 ticks, 10.0 when its nearest crystal is destroyed).

## Notes
> [!NOTE]
> Observed by the operator in a play-test on 2026-12-03 (v0.2.1 line, branch 019-integration): "she deals damage like 1.9 dragon fight rather than the 26.3 dragon fight. I had to go into creative mode to make any sort of progress."
