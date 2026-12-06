---
spile: ticket
id: CC-0214
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0207]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0214: A shulker takes no knockback and opens and closes

## Summary
A shulker stays in its place when it is hit, and its shell is seen opening and closing as the docs describe for its
peek states.

## User Stories

### As a Player, I want a shulker to stay attached when I hit it, so that fighting one in an end city goes the way I expect

- Given a shulker attached to a block in an end city
- When I hit it
- Then it takes the damage the docs give and is not moved by knockback

### As a Player, I want to see a shulker open and close its shell, so that I can tell when it is about to shoot and when it is shielded

- Given a shulker within my view
- When it peeks, opens to shoot and closes again
- Then its shell is drawn opening and closing, following the peek amount the server sends

## Functional Requirements
- The knockback rule of the shulker and the peek states with their shell positions are taken from docs/protocol and
  docs/design. Doc sections not located when this ticket was written.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-04 in the release build of 019-integration at a78c6887, in an end city:
> "shulkers take knockback, don't in vanila" and "it doesn't look like shulkers open and close". Whether the peek
> amount is sent by the server or not drawn by the client was not looked at.
