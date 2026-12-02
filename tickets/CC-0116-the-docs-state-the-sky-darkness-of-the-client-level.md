---
spile: ticket
id: CC-0116
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-02
relations:
  depends_on: []
  relates_to: [CC-0099]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0116: The docs state the sky darkness of the client level

## Summary
The reference docs say which sky darkness the client level uses when a client-side block step asks for the raw brightness of a position, so the firefly bush's brightness test follows a stated rule.

## User Stories

### As a Contributor, I want the client level's sky darkness in the docs
- Given the firefly bush's block step runs on the client, when I read the docs, then they say whether the client level recomputes `skyDarken` each tick and from which values.

## Functional Requirements
- FR-001: `docs/protocol` states whether the client level recomputes `skyDarken` (33 section 3.5 describes the recompute in step 4 of the server level tick) and which time and weather values it uses.
- FR-002: `LEVEL-RAW-BRIGHTNESS` (`client/src/particles-firefly.cob`) follows that statement.

## Open Questions
- None open.

## Notes
> [!NOTE]
> Found while building CC-0099 (2026-12-01, branch 012-lane-particles). `docs/protocol/32-light-engine.md` section 1.2 gives the one-argument `getMaxLocalRawBrightness` as using `skyDarken`; `docs/protocol/33-world-simulation.md` sections 2.1 and 3.5 describe the recompute of `skyDarken` in the server level tick and do not name the client level. `LEVEL-RAW-BRIGHTNESS` applies section 3.5 and 3.6 with the client's time of day, rain level and thunder level.
