---
spile: ticket
id: CC-0105
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: [CC-0104]
  relates_to: [CC-0098, CC-0103, CC-0104]
  supersedes: []
implementation:
  branch: 011-lane-mobsmooth
  pr:
---

# CC-0105: A mob's body is drawn at its body yaw

## Summary
The client keeps a body yaw for every living entity of a standard world and draws the model at it: a mob's body takes the direction of travel while it moves and follows its head after the head has been still, and a player's body turns towards the walk a part of the way each tick. The head is drawn relative to that body.

## User Stories

### As a Player, I want a standing mob to turn its head without its body
- Given a mob that stands and turns its head by Rotate Head
- When it is drawn
- Then its body stays where it was until the head has been still for more than 10 ticks, then turns to the head over 10 ticks

### As a Player, I want a walking mob's body to face the way it walks
- Given a mob that moves
- When it is drawn
- Then its body is at the entity yaw of the frame and its head at most its head limit from it

### As a Player, I want another player's body to turn over several ticks
- Given another player who starts to walk in a new direction
- When they are drawn
- Then their body turns three tenths of the remaining way each client tick and stays within 50 degrees of their yaw

## Functional Requirements
- FR-001 (first and second story): the client keeps a body yaw per living entity and runs, each client tick, the default body rotation rule of docs/protocol/44-residual-mob-questions-8-vehicles-and-projectiles.md section 15.11.2 for a mob (with the variants of 15.11.1 and the head limits of 15.11.3) on its own position, entity yaw and head yaw.
- FR-002 (third story): for a living entity that is no mob (a player, the mannequin) the rule is 44-8 section 15.7 steps 1 to 4; an armour stand's body yaw is its entity yaw (15.11.1).
- FR-003 (all stories): a new living entity's body yaw is the head yaw of its Add Entity (15.11.5).
- FR-004 (all stories): the model is drawn at rotLerp of the body yaw of the last two ticks and the head relative to it (15.7 last paragraph, 15.11.7).
- FR-005 (all stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Split from CC-0103 (its FR-001 as drafted, which named 44-8 section 15.7 for mobs; 15.11, added 2026-12-01, gives a mob the body rotation control instead).
>
> Current behaviour on branch 011-lane-mobsmooth: every model reads EN-YAW as the body (client/src/entities-models.cob, entities-sequence.cob, entities-hands.cob, entities-render.cob) and the head as EN-HEAD-YAW minus EN-YAW; there is no body yaw in the replica row (client/copy/CLSTATE.cpy).
>
> Not in the replica: the passengers of an entity, which the rule for the rider of a living vehicle (15.7) and case 3 of 15.11.2 need.
