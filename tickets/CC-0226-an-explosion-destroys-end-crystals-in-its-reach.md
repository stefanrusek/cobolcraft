---
spile: ticket
id: CC-0226
type: bug
status: unverified
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-08
relations:
  depends_on: []
  relates_to: [CC-0221, CC-0223]
  supersedes: []
implementation:
  branch: 043-lane-crystalchain
  pr:
---

# CC-0226: An explosion destroys the end crystals in its reach

## Summary

Every explosion that deals entity damage destroys the end crystals whose feet lie within its reach (twice its power
from the centre): an exploding end crystal, primed TNT, a creeper, a bed or respawn anchor, a fireball, a wither and so
on. Explosion damage hurts every entity in the reach except the explosion's own source and entities that ignore
explosions; the damage is at least 1 whatever the exposure (docs/protocol/20 section 6.2). An end crystal hurt by
anything is removed; it explodes itself only when the damage is not an explosion, so a crystal a blast destroys does
not explode in turn and blasts do not chain past the first one's reach (docs/protocol/21 section 6.3). A permanently
invulnerable crystal (the respawn pillars) ignores the damage. Explosions whose calculator deals no entity damage
(wind charges, 20 section 16) do not touch crystals.

## User Stories

### As a Player, I want shooting one crystal to take the crystals beside it too

- Given several end crystals standing together on one tower
- When I shoot one of them and it explodes
- Then every crystal within 12 blocks of it is destroyed as well, and a crystal farther away stays

### As a Player, I want other explosions to destroy crystals

- Given an end crystal 2 blocks from a primed TNT
- When the TNT explodes
- Then the crystal is gone, without an explosion of its own

## Functional Requirements

- FR-001: The entity damage pass of an explosion (EXPLODE-RUN) hurts every end crystal of its dimension whose feet
  are within 2 x power of the centre, other than the explosion's source.
- FR-002: A crystal hurt by an explosion is removed without exploding, unless it is permanently invulnerable; the
  dragon's crystal-destroyed hook runs for it.
- FR-003: The respawn sequence's last stage still explodes every respawn crystal at its own place, although the first
  blast already removes the others (21 section 6.4.5, SUMMONING_DRAGON).
- FR-004: An acceptance test (a real arrow, a real primed TNT) fails on the code before the fix.

## Notes

> [!NOTE]
> Operator, on the 041-integration build: "crystals blow up nearby crystals, so all 2 or 3 should have blown up";
> shooting one of several crystals on one tower exploded only that one. Cause: `EXPLODE-RUN`
> (core/src/explode.cob) hurt only players and standard mobs; an end crystal is a thrown-entity row (kind 16,
> core/src/crystal-44.cob), so no explosion ever reached one. Red run of `acc_cc0226_crystal_chain`: 5 passed,
> 2 failed (the crystal beside the shot one and the crystal beside the TNT stayed).

Per the docs the crystals beside the shot one are destroyed but do not explode themselves; the operator's "all should
have blown up" holds for their removal, not for a chain of explosions.

Several crystals on one tower in an old world are most likely the doubles of CC-0223: a world saved by 041 before
042 holds an `end_crystal` compound for the real crystal and one for the plain row at the same place. The current
loader (ENTITY-NBT-ONE) makes every `end_crystal` compound a real crystal (CRYSTAL-SPAWN; never MOB-SPAWN), so such a
world comes back with two (or more) real crystals stacked at one place, and with this fix one shot removes the stack.

Gaps left: the explosion's attacker is not passed to the crystal (the dragon hook takes the nearest player), and
`EnderDragonFight.onCrystalDestroyed` (aborting a respawn when a respawn crystal is destroyed) is still not wired.

Play test, 2026-12-09 (operator, build eb7c2476): "crystals broke normally". Arrows shot onto the top of a crystal's
cage fell when the cage was broken, and the falling arrow destroyed the crystal. Bed explosions are CC-0229.
