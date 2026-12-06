---
spile: ticket
id: CC-0161
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0131]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0161: A press of the use button on a boat with a throwable item in hand follows the documented rule

## Summary
A player who holds an ender pearl and presses the use button while a boat is under the crosshair boards the boat, and the
pearl is thrown by the same press. docs/protocol holds no rule that was found for a use press whose entity target takes
the interaction (searched: 13, 17, 44-8 section 16, 58 section 2); the rule is to be read into the docs first
(constitution Principle II), then the client and the core follow it.

## User Stories

### As a Player, I want a press on a boat to do what the documented rule says for the item in my hand, so that boarding a boat does not cost me a pearl by accident.
- Given a survival player who holds ender pearls and aims at a boat within reach
- When the player presses the use button once
- Then what happens to the held item is what docs/protocol states for a use press whose entity target took the interaction

## Functional Requirements
- FR-1: docs/protocol states what a use press does with the held item when the entity under the crosshair takes the
  interaction (clean-room round).
- FR-2: The client's packets for that press (`client/src/controls.cob`) and the core's answer to them follow FR-1.
- FR-3: A test presses the use button on a boat with a throwable item in hand and asserts the documented outcome.

## Notes
> [!NOTE]
> Current behaviour (branch `019-integration` at 1c4d340b, 2026-12-03): in `tests/convergence/acc_bugusein_use` a press
> with yaw 0 and pitch 50, three ender pearls in hand and the boat of the test's first part under the crosshair
> (`TG-ENTITY-HIT` 1) left two pearls in the stack and put the player on the boat (player y = boat y - 0.4125, not on the
> ground). The test now presses beside the boat (commit 5c710f9c).

## Source
Found by the gate run on the first integration branch (`019-integration`), handoff `scratchpad/handoffs/integ019-1.md`.
