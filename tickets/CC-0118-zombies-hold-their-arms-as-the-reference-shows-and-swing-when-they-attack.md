---
spile: ticket
id: CC-0118
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0117]
  supersedes: []
implementation:
  branch: 013-lane-mobarms
  pr:
---

# CC-0118: Zombies hold their arms as the reference shows and swing when they attack

## Summary
A zombie of a standard world holds its arms forward at all times, raises them further while it attacks a target, and swings its arm on every hit.

## User Stories

### As a Player, I want a zombie's arms raised further when it comes for me
- Given a zombie that has taken me as its target
- When it has had the target for 5 ticks
- Then its arms are raised from the forward pose (-pi/2.25) to the aggressive pose (-pi/1.5)

### As a Player, I want to see a zombie swing when it hits me
- Given a zombie in melee range of its target
- When it attacks
- Then its main hand swings, and its arms are back at the forward pose until half the attack interval has passed

### As a Player, I want a zombie without a target to hold the forward pose
- Given a zombie that loses its target
- When it is drawn
- Then its arms are at the forward pose

## Functional Requirements
- FR-001 (first and third story): the core runs the raise-arm counter of the zombie attack goal (docs/protocol/18-mob-framework.md ZombieAttackGoal): the aggressive bit (4) of the mob flags (Set Entity Data index 15) is set while the counter is 5 or more and the attack timer is below half the attack interval (10), and cleared otherwise and when the target is lost; for the zombie, the husk, the zombie villager and the zombified piglin.
- FR-002 (second story): a melee attack of those mobs sends Swing Animation (0x7B: main hand, whack, 6 ticks; 54-client-gap-closures.md section 2.1) to the viewers just before the damage.
- FR-003 (first story): a viewer who starts to track an aggressive zombie gets the bit.
- FR-004 (all stories): the client draws the zombie arms of 34-entity-models-2-humanoids-zombies-skeletons-piglins.md section 4.3 from the bit and the swing.
- FR-005 (all stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-02 as an assumption: "I would assume zombies also don't raise their arms to attack."
>
> Behaviour before this ticket (branch 011-lane-mobsmooth at dd8e2523): the client drew the forward pose, the aggressive pose and the swing of 34-2 section 4.3 from the mob flags and Swing Animation (client/src/entities-models.cob, entmodel-34-2-anim.cob), so a zombie's arms were forward at all times. The core never sent the aggressive bit and sent no Swing Animation for a mob's attack (core/src/stdmobs.cob), so the arms never rose further and never swung. ZOMBIE-ARMS (core/src/mob-18-4.cob) held the rule and had no caller.
>
> Not covered: the drowned (its own attack goal, 20 section 4.5), a mob with a spear (the swing of the spear's own attack animation), the swing of the other melee mobs, the baby zombie with an item in its hand (34-2 section 4.3 step 2: the client's models take the main hand as empty).

> [!NOTE]
> Built on branch 013-lane-mobarms (2026-12-02).
>
> Core: core/src/mob-arms.cob runs the raise-arm counter (aggressive bit from 5 ticks with the target while the attack timer is below 10) and sends Swing Animation (main hand) just before the melee damage (core/src/stdmobs.cob); a new viewer gets the bit (core/src/entities.cob).
> Client: no change. client/tests/acc_cc0118_zombie_arms.cob passed on its first valid run, because the client already drew 34-2 section 4.3 from the mob flags and Swing Animation: through the real core the hand ends of the arms are about 1.4 blocks above the feet without a target (-pi/2.25) and about 1.8 with one (-pi/1.5), and the attack arrives as a swing. Pictures: gatefast-logs/mobarms/sheet-mobarms.png (zombie idle, zombie attacking).
>
> Not carried: the drowned (its own attack goal), a mob with a spear, the swing of the other melee mobs, the baby zombie with an item in its hand.
