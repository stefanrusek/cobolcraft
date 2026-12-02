---
spile: ticket
id: CC-0122
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0122: The build limit overlay for a Use Item On while a teleport is unconfirmed

## Summary
docs/protocol/29 section 9.1 step 10: a Use Item On that arrives while the server awaits the client's position (or that
`mayInteract` refuses) shows the red overlay message `build.tooHigh` with the dimension's maximum y as its argument, before
the two Block Updates of step 11. specs/003-vanilla-movement task T236 built the refusal in `BLOCK-USE-ON`
(`core/src/blocks.cob`): the sequence is acknowledged (step 2) and the two Block Updates are sent (step 11); the overlay
message is not sent.

## Wanted
The overlay message of step 10 (`BU29-OVERLAY`, `core/src/blockupd-29-use.cob`, holds the text rule) sent to the player in
that case, with a core test.

## Source
Recorded while implementing specs/003-vanilla-movement task T236 (deferred work, constitution Development Workflow).
