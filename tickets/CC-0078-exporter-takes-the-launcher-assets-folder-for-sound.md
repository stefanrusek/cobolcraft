---
spile: ticket
id: CC-0078
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-11-28
relations:
  depends_on: []
  relates_to: [CC-0064, CC-0001]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0078: The extraction tool takes the launcher's assets folder and writes the game's sound data into the generated tree

## Summary
The game's audio files and its sound definition file are not in the client jar (59 §1.1). The extraction tool takes a second input, the assets folder of an installed Minecraft (the asset index and its hashed files, as the official launcher keeps them), the same way it takes the Faithful pack zip, and writes the sound definitions and the audio files it names into the generated tree, so that the client can play them without reading the assets folder at run time.

## User Stories

### As a Player, I want to give the tool my existing Minecraft assets folder once
- Given the player has the extraction tool, the Minecraft 26.3 client jar and an assets folder of an installed Minecraft that holds the asset index of that version
- When the player runs the tool with the assets folder as an extra input
- Then the generated tree holds the sound definitions and every audio file they name, and a check says so
- And a run without the assets folder still succeeds as before and says that sound is not set up

### As a Contributor, I want the sound data in the generated tree to follow the docs
- Given docs 59 and 60 describe the index, the object paths and the sound definition format
- When the tool writes the sound data
- Then the layout, the index lookup and the handling of a missing or incomplete folder follow those documents, and the tool refuses an index that does not belong to the jar's version (59 §1.2)

## Functional Requirements
- FR-001: a new optional input names the assets folder (default none); with it, the tool reads the index named for the jar's version under `indexes/`, resolves each wanted resource path to its hashed object file, and copies the sound definition file and the audio files into the generated tree.
- FR-002: which resources are copied (the sound definition file and the audio files under the sounds tree; whether the language files are also taken from this source is decided with the language work, 59 §1.1) is stated in 59 and recorded in the tool's check.
- FR-003: the tool does not download anything and does not write into the assets folder.
- FR-004: the packs check (`CONTENT-PACKS-CHECK`) reports whether sound data is present and whether it is complete; a missing object file is a reported error, not a skip.
- FR-005: tests use real data under `tmp/` where it exists and a small hand-built folder in the fixtures otherwise; the test for the real folder fails loudly when its input is absent, like the other real-data tests.

## Notes
> [!NOTE]
> Operator decision (2026-11-28): sound data is brought in through the jar exporter with the launcher's assets folder as input, no network fetch. Decoding the audio and playing it is CC-0079. The data engine (how the client uses the definitions) is 59; the block entity and event sounds are 60. Open questions of 59 that bear on the layout (the index format member names, case of paths) stay with the implementer's reading of 59 §1.2 and §3.
