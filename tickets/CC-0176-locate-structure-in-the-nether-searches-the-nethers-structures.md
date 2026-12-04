---
spile: ticket
id: CC-0176
type: bug
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0175]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0176: `/locate structure` in the Nether searches the Nether's structures

## Summary
`/locate structure` searches the structures of the dimension the command is run in (CC-0175 did this for the End). Run
in the Nether it finds the nearest fortress, bastion remnant, nether fossil or Nether ruined portal and reports a
position where that structure stands; a structure that only the overworld holds is not found from the Nether.

## User Stories

### As a Player, I want `/locate structure minecraft:fortress` typed in the Nether to tell me where the nearest fortress is, so that I can go there

- Given a standard world with the Nether, and me standing in the Nether
- When I run `/locate structure minecraft:fortress` (or `minecraft:bastion_remnant`, `minecraft:nether_fossil`,
  `minecraft:ruined_portal_nether`)
- Then the chat shows "The nearest <structure> is at [x, ~, z] (n blocks away)"
- And that structure stands at that position in the Nether

### As a Player, I want `/locate structure` in the Nether to answer only for structures the Nether holds, so that I am not sent to a place where nothing stands

- Given a standard world with the Nether, and me standing in the Nether
- When I run `/locate structure` with a structure that only the overworld holds
- Then the chat shows `Could not find a structure of type "<structure>" nearby`

## Functional Requirements
- With the source in the Nether the structure search uses the Nether's structure state (docs/protocol/36-structures-1
  section 4.1 and section 11): the possible sets are those with one of the Nether's five biomes
  (docs/protocol/37-nether-6 section 2: `nether_complexes`, `nether_fossils` and the Nether member of
  `ruined_portals`), and the biome of a start's stub is read from the Nether's biome source.
- The position the search reports for a structure is one where the Nether's chunk generation places that structure.

## Notes
> [!NOTE]
> Found while fixing CC-0175 (2026-12-03): the structure search reads the overworld's structure state whatever the
> source's dimension is, except for the End since CC-0175.

- Measured on 023-lane-endcity after CC-0175, seed 424242, through the real command chain, a player in the Nether at
  (0, 100, 0) (a probe that is not kept; log `gatefast-logs/endcity/05-nether-probe.log`):

  | Command | Reply |
  |---|---|
  | `locate structure minecraft:fortress` | `commands.locate.structure.not_found` |
  | `locate structure minecraft:bastion_remnant` | `commands.locate.structure.not_found` |
  | `locate structure minecraft:nether_fossil` | `commands.locate.structure.not_found` |
  | `locate structure minecraft:ruined_portal_nether` | `commands.locate.structure.not_found` |
  | `locate structure minecraft:village_plains` | `commands.locate.structure.success`, [-496, ~, 576], 760 blocks |
- The search takes the biome source from `SDM-KIND` (`core/copy/STRUCTDIM.cpy`; `CXC-LOCATE-DIM-KIND` in
  `core/src/cmd-locate.cob` gives 2 for the End and 0 for every other dimension). Kind 1, the Nether's source
  (`NETHER-STRUCT-BIOME-AT`), exists for the Nether's chunk generation.
- The Nether's chunk generation finds its starts with its own programs (`core/src/nether-struct.cob`
  `NETHER-GEN-STRUCTURES`: `NETHER-STRUCTURE-CANDIDATE`, `NETHER-STRUCTURE-PICK`, the biome of the candidate chunk's
  first quart in place of the stub's; `NETHER-GEN-FOSSIL`), not with the programs the search uses (`STRUCT-IS-CHUNK`,
  `STRUCT-ENTRY-ORDER`, `STRUCT-STUB-OK`). Whether both name the same chunks was not measured.
- `NETHER-GEN-STRUCTURES` places the fortress, the bastion remnant and the nether fossil. No placement of
  `ruined_portal_nether` in a Nether chunk was found in it.
