---
spile: ticket
id: CC-0156
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0156: Elytra flight: rocket use, wall collision and landing

## Summary
A player who glides with an elytra sees the use animation and the particles of a firework rocket used in flight, collides with a wall flown into, and takes only the fall damage the reference gives when landing.

## User Stories

### As a Player, I want to see my rocket when I boost an elytra glide
- Given I glide with an elytra and hold a firework rocket
- When I use the rocket
- Then the hand shows the use animation and the rocket's particles are drawn while it flies with me

### As a Player, I want to hit a wall when I glide into it
- Given I glide with an elytra towards a wall
- When I reach the wall
- Then I collide with it and do not bounce off it

### As a Player, I want to land from a glide without dying of it
- Given I glide with an elytra
- When I land
- Then I take only the fall damage the reference gives for the landing

## Functional Requirements
- FR-001 (first story): Use Item with a firework rocket while gliding spawns the rocket entity attached to the player (docs/protocol/17-tools-weapons-and-combat.md section 3.13; docs/protocol/21-mobs-aquatic-nether-end-bosses-and-entities.md section 8.7).
- FR-002 (first story): the client draws the rocket's particles each tick of its flight (docs/protocol/42-particles-7-emitters-entities-events-commands.md section 6, row 6.9 FireworkRocketEntity).
- FR-003 (first story): the hand shows the use animation. Doc section not located for the swing of a firework rocket use.
- FR-004 (second story): the glide step replaces the normal travel step and its move collides with blocks as every move does (docs/protocol/17-tools-weapons-and-combat.md section 3.13, flight step).
- FR-005 (second story): after a glide move with a horizontal collision the damage is (speed before - speed after) x 10 - 3, dealt with the damage type `fly_into_wall` when above 0 (docs/protocol/60-sounds-and-music-2-block-entity-and-event-sounds.md section 2.7, "Elytra into a wall"). docs/protocol/53-player-poses.md section 13.5 lists the `fly_into_wall` damage trigger as not answered there.
- FR-006 (third story): the fall distance of a gliding player and the damage of its landing follow the reference (docs/protocol/59-player-movement-simulation.md section 12, fall distance and fall damage). Doc section not located for the fall distance of a player while gliding: 59 marks gliding as out of scope and docs/protocol/17-tools-weapons-and-combat.md section 3.13 gives the flight step without the fall distance.
- FR-007 (all stories): the check against a real window is the operator's.

## Notes
> [!NOTE]
> Reported by the operator on 2026-12-03 from a play-test of elytra flight: "no rocket use animation or particles, rather than colliding with walls I bound off, and die from fall damage when I land".
>
> Observed:
> - neither the use animation nor the rocket particles appear when a firework rocket is used while gliding;
> - a gliding player who flies into a wall bounces off it;
> - the player dies from fall damage when landing from a glide.
>
> Operator decision (2026-12-03): the three symptoms are one scope and one ticket.
>
> The causes are not investigated.
