---
spile: ticket
id: CC-0200
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0157, CC-0180]
  supersedes: []
implementation:
  branch: 028-lane-gateway
  pr:
---

# CC-0200: An end gateway of the main island takes its user to the outer islands

## Summary
The gateway that appears near the End's main island when the ender dragon dies takes a player who enters it to the outer islands, about a thousand blocks out in the gateway's direction, where a return gateway stands that leads back. The place is found on the first use, kept by the gateway, and still used after the world is saved and opened again.

## User Stories

### As a Player, I want the gateway the dragon's death leaves on the main island to take me to the outer islands, so that I can reach them without building a bridge
- Given I killed the ender dragon in a standard world and a gateway stands near the main island
- When I enter the gateway for the first time
- Then I stand on ground on the outer islands, in the direction of the gateway from the middle of the End, and not on the obsidian entry platform
- Given I arrived on the outer islands through the gateway
- When I look up
- Then a gateway in its bedrock frame stands above the place, and entering it takes me back beside the gateway of the main island
- Given I used the gateway before
- When I enter it again
- Then I arrive at the same place, and no second return gateway is built

### As a Player, I want my gateways to lead to the same places after I save and come back, so that the way to the outer islands stays open
- Given a gateway of the main island that I used, and its return gateway
- When I save and leave the world, or quit the game, and open the world again
- Then both gateways lead where they led before
- Given a gateway of the main island that nobody used when the world was saved
- When I open the world again and enter it
- Then it takes me to the outer islands as a first use does

## Functional Requirements
- FR-001 (story 1): a gateway of the End whose block entity has no exit finds one on its first use: `findOrCreateValidTeleportPos` (docs/protocol/31-block-entities-5-beacon-conduit-end-piston-creaking.md section 4.4 and 4.4a items 2 to 6): the tentative position 1024 blocks out along the gateway's direction, stepped back past chunks that hold blocks and forward past empty chunks; the end stone cell of that chunk nearest to the origin with two free cells above it, or an `end_island` made at y 75 when the chunk has none; the tallest block within 16 columns of it.
- FR-002 (story 1): a gateway (docs/protocol/35-worldgen-features-7-nether-end-misc.md section 10.4) is placed ten blocks above that block; its exit is the position of the gateway that was used, not exact; that position becomes the used gateway's exit (31-5 section 4.4 step 1, 4.4a item 2).
- FR-003 (story 1): the player arrives at the bottom centre of the cell above the tallest full block that is not bedrock within 5 columns of the exit raised by 2, the exit's own column left out; with no such block, three above the exit (31-5 section 4.4 `findExitPosition`). The gateway's cooldown is 40 ticks and the player's 10 (docs/protocol/39-portals.md section 7.6).
- FR-004 (story 1): the chunks the search reads are generated before they are read, so the player does not arrive before the ground exists (31-5 section 4.4a item 5).
- FR-005 (story 2): the exit and the exact flag of a gateway are saved with its chunk as `exit_portal` and `ExactTeleport` (31-5 section 4.2) and read back; a loaded exit outside the spawnable bounds is dropped (4.4a item 1).
- FR-006 (story 2): the gateways the dragon fight makes have no exit and are not exact (`end_gateway_delayed`, 31-5 section 4.4 last paragraph); the return gateways of the generator have the exit (100, 50, 0), exact (`end_gateway_return`).
- FR-007 (story 2): the gateway entities in memory are those of the open world: none is left when another world is opened.

## Notes
> [!NOTE]
> Observed by the operator in a play-test on 2026-12-03 (release build of 019-integration, a standard single-player world, creative mode, after the world had been saved and opened again in that session): "End gateway teleported me to the entry platform rather than the other islands." The sidecar picture `operator-2026-12-03_21.47.54-entry-platform.png` (a small copy of the operator's screenshot of 21.47.54) shows the obsidian entry platform; `2026-12-03_21.47.38` shows the same place.
