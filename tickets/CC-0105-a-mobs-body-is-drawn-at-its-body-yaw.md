---
spile: ticket
id: CC-0105
type: bug
status: unverified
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
>
> Built (client/src/entities-lerp.cob ENTITY-LERP-KIND, ENTITY-BODY-TICK, ENTITY-YAW-WITHIN; client/src/smooth.cob SMOOTH-ENTITIES; client/src/entities-replica.cob; client/copy/CLSTATE.cpy EN-BODY-*): the replica row keeps the body yaw, its value one client tick ago, the rule's counter and remembered head yaw, the rule and the head limit. The rule runs each client tick after the handler step of the row. For the frame's meshes SMOOTH-ENTITIES puts rotLerp of the two body yaws into EN-YAW, which every model reads as the body, and puts the entity yaw back afterwards; with interpolation off or at partial tick 1 it puts the body yaw of the tick there.
>
> Which rule a type has: a mob the default rule of 15.11.2 with the head limit of 15.11.3; player and mannequin 15.7 steps 1 to 4; phantom its own rule of 15.11.1; no rule (the body is the entity yaw, as before this ticket) for the armour stand, every non-living entity, the shulker, rows of a cobolcraft world, the local player's figure, and squid, glow squid, ender dragon, endermite and silverfish (44-8 Open question 26: their own writes of the body yaw are not described).
>
> Not carried: case 3 of 15.11.2 and the rider of a living vehicle (the replica has no passengers); the 15 degree limit of a player who blocks with a shield; the skipped ticks of the camel, the armadillo and the creaking and the happy ghast's passenger step (pose and passenger state the replica does not have: they run the default rule on every tick); the goat's head setter (15 degrees from the body); the scared armadillo's limit 0.
>
> Tests: client/tests/acc_cc0105_body_yaw.cob (12 cases; 9 failed before the code), client/tests/test_entity_body.cob (4 cases, written after the code: rule and limit per type, phantom, backwards walk, keep within), client/tests/acc_cc0105_turn_frames.cob (the measurement below). No existing client test or digest changed.
>
> Frame measurement (acc_cc0105_turn_frames: 200 frames at 5 a tick, packets every third tick; smallest / largest step of the drawn yaw from one frame to the next in degrees, and frames with no step). Before = the same test built from the sources of origin/main (72ccdb8e):
>
> | Drawn value | Before | After |
> |---|---|---|
> | Standing cow whose head turns 90 degrees in three Rotate Head: head | 0 / 18.56, 191 frames still | 0 / 2.06, 155 still |
> | The same cow: body | 0 / 0, 200 still | 0 / 3.56, 145 still |
> | Walking cow that turns 90 degrees in one send: head, same packets | 0 / 20.25, 191 still | 0 / 2.25, 155 still |
> | The same, with Rotate Head 90 sent with the turn as the core of origin/main sent it: head | 0 / 54.00, 197 still | not measured |
> | Walking cow that turns 90 degrees in one send: body | 0 / 54.00, 197 still | 0 / 6.00, 185 still |
>
> The core of origin/main sent no Rotate Head for a standing mob; the first two rows give what its client drew for the packets the core sends since CC-0104. The 3.56 degrees of the standing cow's body is the tick in which the rule's counter passes 10 with the head 85.3 degrees from the body (15.11.2: a stable tick drags nothing until then).
>
> Proof, 2026-12-02: client and core lint exit 0; `make cover-changed SINCE=origin/main JOBS=3` passed 133690, failed 0, 0 uncovered changed lines.
