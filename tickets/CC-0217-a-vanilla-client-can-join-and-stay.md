---
spile: ticket
id: CC-0217
type: bug
status: closed
owner: stefanrusek
resolution: done
blocked_by: []
created: 2026-12-05
relations:
  depends_on: []
  relates_to: []
  supersedes: []
implementation:
  branch: 034-lane-crossplay
  pr:
---

# CC-0217: A vanilla 26.3 client can join a CobolCraft world and stay

## Summary
An unmodified vanilla 26.3 client joins a CobolCraft server or a world opened to others and stays in play. Every
clientbound packet it gets decodes exactly as docs/protocol describes; in particular Recipe Book Add (05b 0x4B) holds
exactly the entries its count announces, including recipes whose ingredient cells accept several items. Messages with CobolCraft's own keys
(`cobolcraft.*`) are readable on a vanilla client: they carry the English text as the `fallback` of 00 §9.3.

## User Stories

### As a Player, I want to join a CobolCraft world with the vanilla client
- Given a standard world, when a vanilla 26.3 client logs in with a name that is not the host's, then login,
  configuration and play complete and the client is not disconnected.
- Given a player who knows every recipe, when the server sends Recipe Book Add, then its Entries count equals the
  entries in the packet and the Replace Boolean ends it.
- Given a recipe with an ingredient cell that accepts several items (a composite SlotDisplay), when it is sent in the
  recipe book, then the composite is written before its items and the entry is not dropped.

### As a Player, I want CobolCraft's own messages to be readable in the vanilla client
- Given a world opened to others whose host is named Alice, when a vanilla client logs in as Alice, then the refusal
  reads "The name Alice belongs to the host of this world", not the key `cobolcraft.disconnect.name_is_host`.
- Given any server message with a `cobolcraft.*` key (disconnect, system chat, command reply), when a vanilla client
  shows it, then it shows the English text with its arguments.
- Given CobolCraft's own client, when it shows the same messages, then it shows its own pack text as before.

## Functional Requirements
- FR-001: Recipe Book Add's Entries count is the number of entries the packet holds (05b 0x4B).
- FR-002: A composite SlotDisplay node is numbered before its children, so PB-PUT-SLOT-DISPLAY-NODE writes it (05b
  SlotDisplay).
- FR-003: A cross-play regression test drives a vanilla-shaped login over real sockets and reads the join packets
  strictly per docs/protocol.
- FR-004: A `translate` text with a `cobolcraft.*` key carries `fallback` = the key's en_us text, in the JSON and NBT
  forms (09 §1 "Fallback for CobolCraft keys"); standard keys carry none.

## Notes
> [!NOTE]
> Broken behaviour (2026-12-05): a vanilla client joining a hosted world was disconnected with "Failed to decode packet
> 'clientbound/minecraft:recipe_book_add'". The composite node of a multi-item ingredient was numbered after its
> children, PB-PUT-RECIPE-ENTRY refused that entry (132 of the standard displays) and left PB-ERROR set, so every later
> entry was dropped while the count still announced them all (1709 announced, 120 present).
