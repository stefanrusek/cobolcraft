---
spile: ticket
id: CC-0174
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

# CC-0174: A chorus plant breaks when its support is broken

## Summary
Breaking a block of a chorus plant in the End breaks the parts of the plant that it supported, with the drops the
docs give, as the docs describe for chorus plants and chorus flowers.

## User Stories

### As a Player, I want a chorus plant to come down when I break it low on its stem, so that I can harvest it the way I expect

- Given a chorus plant growing on end stone in the End
- When I break a block of its stem
- Then the plant blocks and flowers that the broken block supported break as well, as the docs describe, and their
  drops appear

## Functional Requirements
- The support rule of chorus plant and chorus flower blocks, and what each drops when it breaks for lack of support,
  are taken from docs/protocol and docs/design. Doc section not located when this ticket was written.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-03 in the release build of 019-integration at 4b758fe5, in the outer End: "the
> chorus fruit doesn't break like itis supposed to". Which block was broken and what stayed standing was not recorded.
