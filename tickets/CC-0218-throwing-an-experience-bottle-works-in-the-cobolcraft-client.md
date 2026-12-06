---
spile: ticket
id: CC-0218
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-05
relations:
  depends_on: []
  relates_to: [CC-0217]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0218: Throwing an experience bottle works in the CobolCraft client

## Summary

A player using the CobolCraft client can throw a bottle o' enchanting the same way a player using the vanilla 26.3
client can on the same server: the bottle flies, breaks where it lands and releases experience orbs. In a play test on
2026-12-05 the throw worked from a vanilla client joined to a CobolCraft world, and did not work from the CobolCraft
client. The server side therefore handles the throw, and the fault is in the CobolCraft client.

## User Stories

### As a Player, I want to throw a bottle o' enchanting from the CobolCraft client

- Given a player in the CobolCraft client holding a bottle o' enchanting
- When the player uses the item
- Then the bottle is thrown, one bottle is taken from the stack outside creative mode, the thrown bottle is drawn in
  flight, and where it lands it breaks and experience orbs appear, as for a vanilla client on the same server

## Functional Requirements

- FR-001: Using a throwable item in the CobolCraft client sends what docs/protocol says a client sends for that use,
  so the server's existing throw handling runs.
- FR-002: The thrown bottle and the orbs it releases are drawn by the CobolCraft client.
- FR-003: A test through the real client and server shows the throw, the bottle in flight and the orbs; it fails on
  the code before the fix.
- FR-004: Other throwable items (snowball, egg, ender pearl, splash and lingering potions, wind charge) are checked
  the same way; any that also fail are fixed or listed.

## Notes

> [!NOTE]
> Operator, 2026-12-05, after the first successful vanilla join on build 3aacb86a: "some features worked on vanila
> that don't work in CC, such as throwing an xp potion". Which step fails in the CobolCraft client (the use not sent,
> the throw not drawn, or the orbs not drawn) is not known.
