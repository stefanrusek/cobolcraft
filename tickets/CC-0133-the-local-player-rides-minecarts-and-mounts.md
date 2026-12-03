---
spile: ticket
id: CC-0133
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0131, CC-0103]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0133: The local player rides minecarts and mounts

## Summary
A player who rides a minecart, a horse, a pig or another mount sits on its seat on the client, steers what the rider steers, and leaves it at the vehicle's dismount location.

## User Stories

### As a Player, I want to sit on the vehicle I ride
- Given I ride a minecart or a mount
- When the vehicle moves
- Then I am on its seat in every tick

### As a Player, I want to steer a saddled mount
- Given I ride a mount that its rider controls
- When I hold the movement keys
- Then the mount moves and the server has it where my client has it

### As a Player, I want to leave at the vehicle's dismount location
- Given I ride a minecart or a mount
- When I press sneak
- Then I stand at the place the vehicle's dismount rule gives

## Functional Requirements
- FR-001 (first story): the client's ride tick (docs/protocol/44-residual-mob-questions-8-vehicles-and-projectiles.md section 16.2) seats the local player on every vehicle, with the passenger attachment of the vehicle's type (18 section 1.1.1; 34-9 for minecarts).
- FR-002 (second story): a vehicle the local player controls is moved by the client and reported with Move Vehicle (section 16.3; the mount's travel of 18 section 8.4 and 44-7 section 10.4).
- FR-003 (third story): the core places a player who leaves such a vehicle by the vehicle's rule (44-8 section 4.6 for minecarts) and sends Player Position (section 16.4).

## Notes
> [!NOTE]
> State on branch 015-lane-boats (2026-12-02), after CC-0131: client/src/riding.cob handles boats and rafts only (RIDE-BOAT-ROW). For any other vehicle the client keeps PL-VEHICLE, shows the overlay message of boarding, lets the vehicle's movement packets apply at once, does not seat the player and sends no Move Vehicle; the core ends such a ride in place (MOB-RIDE-STOP, core/src/mob-18-ride.cob).
