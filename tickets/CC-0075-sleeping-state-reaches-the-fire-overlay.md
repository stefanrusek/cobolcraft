---
spile: ticket
id: CC-0075
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: []
  relates_to: [CC-0037]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0075: The first-person fire overlay follows the player's sleeping state

## Summary
The client now keeps a sleeping state for the player (`PL-SLEEP`, from the sleeping work merged on 2026-11-28), but the fire overlay still behaves as if the client had none. The overlay follows the sleeping rule of 57-client-closures-1 §1.2.

## User Stories

### As a Player, I want the overlays to match what I am doing
- Given the player is on fire and in the sleeping state
- When the first-person view is drawn
- Then the fire overlay follows the sleeping rule of 57-client-closures-1 §1.2, not the standing rule

## Functional Requirements
- FR-001: the overlay reads the sleeping state of the client.
- FR-002: the comment in `client/src/fire-overlay.cob` that says the client keeps no sleeping state is corrected.
- FR-003: a test covers the overlay in the sleeping state.

## Notes
> [!NOTE]
> From the lane integrator's report (2026-11-28): `fire-overlay.cob` still says the client keeps no sleeping state; `PL-SLEEP` now exists, so the 57-1 §1.2 sleeping test is not wired. What the doc says in §1.2 was not re-read for this ticket.
