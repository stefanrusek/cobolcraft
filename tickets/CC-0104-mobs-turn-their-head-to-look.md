---
spile: ticket
id: CC-0104
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-01
relations:
  depends_on: []
  relates_to: [CC-0098, CC-0103, CC-0105]
  supersedes: []
implementation:
  branch: 011-lane-mobsmooth
  pr:
---

# CC-0104: Mobs turn their head to look

## Summary
A mob of a standard world turns its head towards a player or a point it looks at while its body and its direction of travel stay as they are, and its head comes back when the look ends. The server keeps the head yaw of a mob apart from its entity yaw and sends it in Rotate Head.

## User Stories

### As a Player, I want a mob to look at me with its head
- Given a cow that stands within 6 blocks of the player
- When the cow looks at the player
- Then its head turns towards the player by at most 10 degrees a tick and the direction its body faces does not jump to the player

### As a Player, I want a mob's head to come back when it stops looking
- Given a mob whose head is turned aside
- When it has no look target for two ticks
- Then its head turns back to its body by at most 10 degrees a tick

### As a Player, I want a walking mob to keep its head near its body
- Given a mob that walks
- When its body takes the direction of travel
- Then its head is at most 75 degrees from its body (the mob's own limit where docs/protocol/44-residual-mob-questions-8-vehicles-and-projectiles.md section 15.11.3 gives one)

## Functional Requirements
- FR-001 (all stories): the core keeps a head yaw and a body yaw per standard mob apart from the entity yaw, and runs the look control (44-8 section 15.11.4) and the default body rotation rule (15.11.2) each tick for every standard mob that 15.11.1 puts under the default rule.
- FR-002 (first story): the mobs whose goal tables in documents 19, 20 and 21 list LookAtPlayerGoal for the player or RandomLookAroundGoal run those goals as 44-8 section 15.11.6 describes.
- FR-003 (all stories): Rotate Head carries the head yaw and is sent on a tick when the mob's movement is processed and the packed head yaw differs from the one last sent; Add Entity carries the head yaw last sent (15.11.5).
- FR-004 (all stories): a new mob's head and body yaw are those of 15.11.8 for its creation path.
- FR-005 (all stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Operator play-test, 2026-12-01: "the mobs movement is choppy"; "the hostile mobs have the same problem". Split from CC-0103 (its FR-002 as drafted).
>
> Behaviour before this ticket (branch 011-lane-mobsmooth at 0d5fe41d): the core kept one yaw per mob and sent it as the head yaw too (core/src/entities.cob, Add Entity and Rotate Head); no mob had a look goal.
>
> Documents: the draft of CC-0103 named 44-8 section 15.7 (three tenths of the way a tick, 50 degrees) as the rule of a mob's body. A clean-room round of 2026-12-01 (commit 0fb8087d, 44-8 section 15.11; 18 sections 2.3, 3.2.1, 4.2, 4.4 and 9.2 corrected) found that rule to be the one of players and the mannequin; a mob's body follows the body rotation control of 15.11.2 on the server and on the client.
>
> Scope of the change (core/src/mob-look.cob, its header): the default rule for every standard mob but the 37 types with a control of their own, a move control that writes the body yaw (44-8 Open question 26) or facing code of their own (villager, wandering trader), which keep the one yaw. A look goal runs only while the standard step (core/src/stdmobs.cob) takes its stroll branch; the stroll in progress stands for "the navigation is not done". Not carried: the pitch of the look control, case 3 of 15.11.2 (a mob that carries a mob), the head yaw of the constructor (taken as 0), the distance from the mob's eye (the two positions are compared), the targeting conditions of 18 section 4.3 beyond "alive, same dimension", the look goals of brain mobs, of the fox and the panda, of the look at other mobs, and of zombified piglin and skeleton horse (their goal lists are marked inferred in the extraction from documents 20 and 21).
>
> Chosen values, not from the documents: the draws are RNG-HASH of the entity id, the world's tick count and a number per draw (31 to 35), the core having no random source per entity.
>
> Tests: core/tests/test_mob_look.cob (30 cases; the first 20 failed to link before the code, 10 were added after it). No existing core test or fixture changed. The client tests that join the real core (33 programs) passed unchanged after the core change. The frame measurement is in CC-0105.
>
> Proof, 2026-12-02: core and client lint exit 0; `make cover-changed SINCE=origin/main JOBS=3` passed 133690, failed 0, 0 uncovered changed lines.
