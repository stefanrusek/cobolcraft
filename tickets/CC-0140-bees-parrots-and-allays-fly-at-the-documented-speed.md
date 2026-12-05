---
spile: ticket
id: CC-0140
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch: 017-lane-bees
  pr:
---

# CC-0140: Bees, parrots and allays fly at the documented speed

## Summary
A bee, a parrot and an allay of a standard world cover the distance per tick that docs/protocol/18-mob-framework.md section 3.2.2 gives for the flying move control: in steady flight at speed modifier 1.0 a bee 0.1333 blocks a tick (2.67 blocks a second), a parrot 0.0889 and an allay 0.1111, with the same vertical rate.

## User Stories

### As a Player, I want bees to fly at the speed of the reference game
- Given a bee flies to a wanted point at speed modifier 1.0
- When it has reached its steady speed
- Then it covers 0.1333 blocks a tick forward, and 0.1333 blocks a tick up or down while the point is above or below it

### As a Player, I want parrots and allays to fly at the speed of the reference game
- Given a parrot or an allay flies to a wanted point at speed modifier 1.0
- When it has reached its steady speed
- Then the parrot covers 0.0889 blocks a tick and the allay 0.1111 blocks a tick

## Functional Requirements
- FR-001 (both stories): the flying move control's input is (0, +f or -f, f) with f = speed modifier x flying_speed (bee 0.6, parrot 0.4, allay 0.1); the vertical part is +f when the wanted point is above the mob and -f otherwise, a level point included (18 section 3.2.2).
- FR-002 (both stories): the input is zeroed when its squared length is below 1.0E-7 and normalised when it is above 1 (a bee at modifier 1.4: 0.1571 blocks a tick in steady flight).
- FR-003 (first story): a bee and a parrot gain k x the input a tick with k = 0.02 (the generic travelInAir row of the table).
- FR-004 (second story): an allay gains k x the input a tick with k = f (the travelFlying row of the table).
- FR-005 (both stories): the velocity of a flier takes one drag of 0.91 a tick on every axis, also in the whole mob tick (STDMOB-STEP).
- FR-006 (both stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-02 from a play-test of the local merge bc36b61e (release build): "bees flying around crazy fast". The recording shows bees that move smoothly from frame to frame, with no jumps between positions and no spinning, and cross the view of a river bank in a fraction of a second.
>
> Behaviour before this ticket (core/src/mob-44-f.cob M44-FLY-MOVE, the same text on origin/main, from commit 3a6a919f): the velocity gained f itself along the yaw each tick (k = 1 in place of 0.02 for a bee and a parrot, 1 in place of f for an allay) and f x f vertically, the input was never normalised, and a level point gave no vertical input. STDMOB-STEP (core/src/stdmobs.cob) multiplied the flier's horizontal velocity by 0.91 before the flying control, which applies its own 0.91.
>
> Measured in core/tests/test_fly_speed.cob, blocks a tick in steady flight at modifier 1.0, before and after against the document: bee in M44-FLY-MOVE 6.6667 forward and 4.0 up, after 0.1333 and 0.1333 (document 0.1333); bee in the mob tick 3.4904, after 0.1333; parrot in the mob tick 2.3269, after 0.0889 (document 0.0889); allay in the mob tick 0.5817, after 0.1111 (document 0.1111).
>
> core/tests/test_mob_44_fly.cob held the old acceleration (modifier 0.1: 0.06 a tick); it now holds 0.02 x 0.06 = 0.0012.
>
> Not covered: the max turn of the three fliers (20 degrees a tick for bee and allay, 10 for parrot in M44-FLY-TICK) is not in docs/protocol; the pitch turn of the control; f = modifier x movement_speed for a flier on the ground; the allay's water and lava values (0.02 with drag 0.8 and 0.5). The vex, phantom, ghast and bat have their own move code and were not measured.
