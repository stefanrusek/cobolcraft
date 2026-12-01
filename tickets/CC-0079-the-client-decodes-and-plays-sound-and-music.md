---
spile: ticket
id: CC-0079
type: feature
status: draft
owner: stefanrusek
resolution:
blocked_by: [CC-0078]
created: 2026-11-28
relations:
  depends_on: [CC-0078]
  relates_to: [CC-0064, CC-0014]
  supersedes: []
implementation:
  branch:
  pr:
---

# CC-0079: The client decodes and plays the game's sounds and music

## Summary
The client plays no sound and no music today. With the sound data in the generated tree (CC-0078), the client decodes the audio and plays it as docs 59 and 60 describe: sound events from the server, the events the client itself creates (steps, hits, block and item sounds), categories and volumes, positional audio, subtitles, background music and ambience.

## User Stories

### As a Player, I want to hear the game
- Given the sound data is set up (CC-0078)
- When something in the world makes a sound the server names, or the player acts (walks, mines, places, attacks, uses an item)
- Then the client plays the matching sound at the right place, volume and pitch, and music plays between the pauses 59 §7 describes
- And without the sound data the game starts and plays silently, with one message that says why

## Functional Requirements
- FR-001: the audio format of the data is decoded inside the project (how the decoding is provided, in COBOL or in the shim, is decided in the plan; the jar contains no decoder, 59 §1).
- FR-002: the sound event registry (46 §14) and the definitions of 59 §3 drive which file plays, with weights, volume and pitch ranges, streaming and the rules for events with no definition.
- FR-003: categories, the volume options and the positional rules follow 59 §4 and §5; the sounds of block entities, items and world events follow 60.
- FR-004: background music, the delay between tracks and the interruptions follow 59 §7; ambience, mood and weather sounds follow 59 §8.
- FR-005: subtitles follow 59 §6.
- FR-006: audio output goes through the shim (the shim ABI is extended and the contract gates run); the headless tests use a null output.

## Notes
> [!NOTE]
> Blocked by CC-0078 (the data). Whether to decode in the shim (C) or in COBOL, and which audio library the shim uses, is for the plan and needs the operator's decision (constitution: dependencies). Only a run with sound output confirms what is heard; that check is the operator's.
