---
spile: ticket
id: CC-0190
type: bug
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0157]
  supersedes: []
implementation:
  branch: 026-lane-endspikes
  pr:
---

# CC-0190: The End's obsidian towers are whole across chunk borders

## Summary
Each of the ten obsidian towers on the End's main island is generated complete, as
docs/protocol/35-worldgen-features-7-nether-end-misc.md section 8.2 describes it, whatever chunk borders it crosses
and in whatever order its chunks are generated: the obsidian disc up to the tower's height, the cleared air above
y 65, the bedrock and fire on top, the end crystal, and the iron bars cage of a guarded tower.

## User Stories

### As a Player, I want the obsidian towers of the End to be whole, so that the main island looks and plays as I expect

- Given a standard world with the End
- When the chunks of the main island are generated, in any order
- Then every tower holds obsidian in every cell of its disc (dx^2 + dz^2 <= r^2 + 1) below its height, on both sides
  of every chunk border it crosses
- And the box above y 65 around it holds air, except the bedrock at the centre of the top, the fire above it and, for a
  guarded tower, the 73 iron bars of its cage
- And one end crystal stands above the bedrock of each tower

## Functional Requirements
- The tower list (centres, radius, height, guarded) and the placement are those of 35-7 sections 8.1 and 8.2.
- The generator's level holds one chunk; a tower that crosses a chunk border is built in parts, each chunk writing
  its own cells of the tower when it is generated. The float draw, the crystal, the bedrock and the fire belong to the
  chunk of the tower's centre.
- The regenerated tower of a dragon respawn (written into the loaded world) is unchanged.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-03 in the End of a standard world: "Towers cut off maybe along chunk borders".
> The sidecar's screenshot `2026-12-03_21.47.54.png` shows the top of a tower as a rectangle with straight edges
> instead of a disc. Cause found: the End's decoration wrote a tower only into the chunk of its centre and the cells
> in the neighbouring chunks were discarded (`core/src/end-38c.cob` END-SPIKE-PLACE in mode 0); with world seed 12345
> six of the ten towers lacked between 237 and 2884 obsidian cells and two cages lacked 20 of their 73 bars, the
> same in both orders of generation tested.

> [!NOTE]
> Chunks already saved keep their blocks: a world saved with cut towers keeps them cut. The tower that a dragon
> respawn regenerates (21 section 6.4.6) is written whole into the loaded chunks.
