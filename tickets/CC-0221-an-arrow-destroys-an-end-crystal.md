---
spile: ticket
id: CC-0221
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-07
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch: 039-lane-crystalarrow
  pr:
---

# CC-0221: An arrow destroys an end crystal

## Summary

An arrow a player shoots at an end crystal destroys it: the crystal is removed and explodes with power 6.0, as
docs/protocol/21 section 6.3 says for any hit that is not refused. The crystal is pickable (61 section 4), so the
projectile base rule lets an arrow or a thrown trident hit it (44 part 8 sections 6.1 and 7.3). This is how a player
takes the crystals off the towers in the dragon fight. A permanently invulnerable crystal refuses the hit and the arrow
is deflected back (44 part 8 section 7.3 step 9).

## User Stories

### As a Player, I want my arrows to destroy the end crystals

- Given an end crystal on a tower in the End (on bedrock, fire in its cell) and a player with a bow
- When the player shoots an arrow that reaches the crystal
- Then the crystal is removed and explodes with power 6.0, the shooter counts as the attacker (the dragon fight's
  crystal-destroyed rule runs), and the arrow, unless it pierces, is gone

### As a Player, I want a thrown trident to destroy an end crystal

- Given an end crystal and a player holding a trident
- When the player throws the trident at the crystal
- Then the crystal is removed with its explosion, and the trident is deflected and stays in the world (it is not
  discarded by the hit)

### As a Player, I want an invulnerable crystal to turn my arrow back

- Given a permanently invulnerable end crystal (the respawn pillars)
- When an arrow reaches it
- Then the crystal stays and the arrow is deflected back towards the shooter

## Functional Requirements

- FR-001: An arrow or a thrown trident in flight hits an end crystal whose box, inflated by the arrow's margin, holds
  a point of its path; a crystal whose box already holds the arrow at the start of the tick is not hit.
- FR-002: The hit runs the crystal's hurt rule (21 section 6.3) with the shooter as the attacker.
- FR-003: A refused hit deflects an arrow (REVERSE, s = 0.2); a trident is deflected after any hit.
- FR-004: Tests through the real core path (a bow draw and release, a trident throw) show the destroyed crystal, its
  explosion and the projectile's fate; they fail on the code before the fix.

## Notes

> [!NOTE]
> Operator, playing v0.3.0 (main at b9df9d4f) in the End: "arrow don't damage end crystals". The arrow flew through
> the crystal: the arrow's hit search looked only at players and standard mobs, so the crystal (a thrown-entity row)
> was never hit.

Other projectiles, by the same docs: a snowball or an egg hurts what it hits with amount 0 (44 part 8 section 10.4),
which per 21 section 6.3 would also destroy a crystal; their hit search in CobolCraft does not see crystals either,
and is not changed by this ticket. A wind charge never hits an end crystal (44 part 8 section 8). A small fireball's
fire damage is refused by a fire-immune entity (41 section 5.2, `isInvulnerableToBase`), so a fire charge from a dispenser leaves
a crystal standing; a player cannot throw a fire charge.
