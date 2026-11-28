---
spile: ticket
id: CC-0076
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: []
  relates_to: [CC-0036]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0076: A saved and restored entity record keeps all of its data

## Summary
The client saves an entity record into a working buffer and restores it afterwards (the preview, the local figure and the entity render path). The buffer is shorter than the record, so a restore returns a record with its tail cut off. Every save and restore pair keeps the whole record, whatever the record's size is.

## User Stories

### As a Player, I want the figure I see to match the entity I picked
- Given an entity record that is saved to a working buffer and later restored (inventory preview, local figure, entity render)
- When the record is restored
- Then every field of the record, including those at the end, holds the value it had before the save

## Functional Requirements
- FR-001: the working buffer of each save and restore pair is sized from the record itself, so it cannot fall behind when the record grows.
- FR-002: a test fails when the record is longer than its save buffer.

## Notes
> [!NOTE]
> Found by the lane integrator while merging old lane work (2026-11-28). In `client/src/entities-render.cob`, `client/src/local-figure.cob` and `client/src/preview.cob` the saved copy `WS-SAVED` is `PIC X(1024)` while the entity record `EN-ENTITY` is 1495 bytes on main before the lane merge and 1508 bytes after it, so a restore truncates the record. Which fields sit in the cut tail was not checked; the visible effect (if any) is not known.
