---
spile: ticket
id: CC-0157
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0155]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0157: A vehicle with a long save goes into its rider's file

## Summary
The vehicle of a lone rider is saved in the rider's file as `RootVehicle` whatever the length of its save compound, so the rider rides it again on return.

## User Stories

### As a Player, I want to come back riding my vehicle whatever it carries
- Given I ride alone a vehicle whose save compound is longer than 1024 bytes
- When I save and leave the world and open it again
- Then I ride that vehicle

## Functional Requirements
- FR-001 (first story): `RootVehicle` holds the full save of the root vehicle with no length limit (docs/protocol/45-entity-nbt-1-shared-model-and-entity-base.md section 7.4; docs/protocol/45-entity-nbt-3-player-and-player-data.md section 3.3).
- FR-002 (first story): a `RootVehicle` of a player file read from a world of the game is kept and loaded whatever its length.

## Notes
> [!NOTE]
> Found while building CC-0155 (branch 020-lane-boatload, 2026-12-03).
>
> Behaviour on that branch: the known-player row keeps the payload of `RootVehicle` in 1024 bytes (`KK-ROOT-RAW`, core/copy/KKEEP.cpy). A vehicle whose `RootVehicle` payload is longer is not put into the rider's file: it stays in its chunk's entity list, and the rider comes back at the seat's position without riding (core/src/rider-keep.cob RIDER-KEEP; core/tests/acc_cc0155_boat_reload.cob, the two cases named CC-0157, with a boat that carries one tag of 895 characters). A `RootVehicle` longer than 1024 bytes in a player file read from disk is not kept (core/src/player-keep.cob PLAYER-KEEP-KEY).
>
> Measured on that branch: the `RootVehicle` of an oak boat and of a tamed, saddled horse without a chest fit (the same test). Not measured: a horse, donkey, mule or llama with a chest, a vehicle with mob passengers.
