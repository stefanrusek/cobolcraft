---
spile: ticket
id: CC-0152
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0134]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0152: Shulkers and happy ghasts are solid for players

## Summary
A living shulker and a happy ghast that its rule makes solid stop a player as a boat does: the player stands on them, is stopped by their sides and steps up onto them.

## User Stories

### As a Player, I want a shulker to be solid
- Given a living shulker
- When I walk into it or fall onto it
- Then I am stopped by its box and stand on top of it

### As a Player, I want to stand on a happy ghast
- Given a grown, living happy ghast and my feet at or above the top of its box
- When I fall onto it
- Then I stand on it

## Functional Requirements
- FR-001 (first story): the client and the core list the box of every living shulker among the entity colliders of a player's move (docs/protocol/59-player-movement-simulation.md section 8.5.2, the `Shulker` row; 8.5.1 rule 6: the entity's current box).
- FR-002 (second story): the happy ghast is listed by its rule (section 8.5.2, the happy ghast rule: never a baby or a dead one; on the client for a player at or above its top; with a passenger for another happy ghast; else while it is on its still timeout).
- FR-003 (all stories): the core's support test of a claimed ground flag and its "collides with something new" test count them as they count a boat (sections 8.5.3 and 8.5.4).

## Notes
> [!NOTE]
> State on branch 015-lane-boats (2026-12-02), after CC-0134: the engine's collider list (content/src/motion-entities.cob) takes any box; its callers list boats and rafts only (client PHYS-ENTITY-COLLIDERS in client/src/physics-world.cob; core BOAT-COLLIDERS, BOAT-UNDER-FEET and BOAT-COLLIDES-NEW in core/src/boat-dismount.cob).
>
> Not in the docs: when the happy ghast's still counter is set (59 Open question 15), and whether a shulker or a happy ghast carries an entity standing on it (59 Open question 16).
