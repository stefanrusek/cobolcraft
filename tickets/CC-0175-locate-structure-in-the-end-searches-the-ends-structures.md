---
spile: ticket
id: CC-0175
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-03
relations:
  depends_on: []
  relates_to: [CC-0176]
  supersedes: []
implementation:
  branch: 023-lane-endcity
  pr:
---

# CC-0175: `/locate structure` in the End searches the End's structures

## Summary
`/locate structure` searches the structures of the dimension the command is run in. Run in the End it finds the
nearest end city and reports its position; a structure that only the overworld holds is not found from the End.

## User Stories

### As a Player, I want `/locate structure minecraft:end_city` typed in the End to tell me where the nearest end city is, so that I can go there

- Given a standard world with the End, and me standing in the End
- When I run `/locate structure minecraft:end_city`
- Then the chat shows "The nearest minecraft:end_city is at [x, ~, z] (n blocks away)"
- And an end city stands at that position in the End

### As a Player, I want `/locate structure` in the End to answer only for structures the End holds, so that I am not sent to a place where nothing stands

- Given a standard world with the End, and me standing in the End
- When I run `/locate structure` with a structure that only the overworld holds (for example `minecraft:village_plains`
  or `minecraft:stronghold`)
- Then the chat shows `Could not find a structure of type "minecraft:village_plains" nearby`

## Functional Requirements
- The structure search of `/locate structure` uses the structure state of the source's dimension
  (docs/protocol/36-structures-1 section 4.1: one state per dimension generator, whose possible structure sets are those
  with a biome of that generator's biome source; section 11 step 2: no placement, no answer).
- With the source in the End the possible sets are those with one of the End's five biomes (docs/protocol/38-end
  section 7), which is the set `end_cities` (38 section 10), and the biome of a start's stub is read from the End's
  biome source.
- With the source in the overworld the search is unchanged.

## Notes
> [!NOTE]
> Observed by the operator on 2026-12-03 in the End of a standard single-player world (release build of
> 019-integration), creative mode, "trying to find end cities": `/locate structure minecraft:end_city` "didn't find
> anything".

- Measured before the change, seed 424242, through the real command chain, a player in the End
  (`core/tests/test_cmd_locate_end.cob`, log `gatefast-logs/endcity/01-red-test_cmd_locate_end.log`): at (0, 80, 0),
  (1000, 100, 0), (10000, 100, 0) and (100000, 100, 0) the reply was
  `commands.locate.structure.not_found(minecraft:end_city)`; `locate structure minecraft:village_plains` in the End
  replied `commands.locate.structure.success(minecraft:village_plains,[100336, ~, 544],639)` and
  `locate structure minecraft:stronghold` in the End replied
  `commands.locate.structure.success(minecraft:stronghold,[22768, ~, 2368],77268)`
  (log `gatefast-logs/endcity/07-red-stronghold-case.log`: 6 cases fail, 4 pass).
- Cause: the search read the overworld's structure state whatever the source's dimension was. The set `end_cities`
  was not one of the possible sets (`SS-POSSIBLE`, built from the overworld's climate points), and the biome of a
  start's stub was read from the overworld's biome source (`STRUCT-BIOME-AT`).
- Measured after the change, same seed and places (log `gatefast-logs/endcity/03-measured-after-fix.log`):

  | Player in the End at | Reply | Purpur blocks in the End chunk at the answer |
  |---|---|---|
  | (0, 80, 0) | success, [384, ~, 1056], 1123 blocks | 704 |
  | (1000, 100, 0) | success, [1312, ~, 672], 740 blocks | 382 |
  | (10000, 100, 0) | success, [9392, ~, -224], 647 blocks | 500 |
  | (100000, 100, 0) | success, [99600, ~, -272], 483 blocks | 472 |

  `locate structure minecraft:village_plains` and `locate structure minecraft:stronghold` in the End:
  `commands.locate.structure.not_found`.
- End city generation was present before the change (`core/src/struct-endcity-place.cob` `END-GEN-STRUCTURES`,
  `core/tests/test_struct_36_8_regend.cob`); only the search was wrong.
- The positions depend on the world seed. The seed of the operator's world was not read.
- Checks on 023-lane-endcity (logs under `gatefast-logs/endcity/`): `test_cmd_locate_end` 34 cases pass; the core
  package's tests 42023 cases pass, 0 fail (run before the stronghold case was added to the test; no production line
  changed after it); the locate tests, `test_cmd_execute_in_dim` and `test_struct_36_8_regend` 368 cases pass; core
  lint passes; `make cover-changed SINCE=origin/019-integration ONLY="test_cmd_locate_end"`: 0 uncovered changed
  lines.
- The search run in the Nether is CC-0176.
- Not verified: the operator's play test in the release build.
