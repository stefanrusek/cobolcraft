---
spile: ticket
id: CC-0216
type: feature
status: implementing
owner: stefanrusek
resolution:
blocked_by: []
created: 2026-12-04
relations:
  depends_on: []
  relates_to: [CC-0066, CC-0071]
  supersedes: []
implementation:
  branch: 032-lane-vibrantdefault
  pr:
---

# CC-0216: Vibrant lighting mode is the default

## Summary
A new installation of the client starts in the vibrant lighting mode. A player whose options file already names a lighting mode keeps that mode.

## User Stories

### As a Player, I want a new installation to start in the vibrant lighting mode
- Given a game directory without an options file, when I start the game, then the world is drawn in the vibrant lighting mode and the options screen shows the lighting mode as vibrant.
- Given an options file that has no lighting mode line, when I start the game, then the world is drawn in the vibrant lighting mode.
- Given an options file that names the vanilla or the beta lighting mode, when I start the game, then the world is drawn in that mode.
- Given a new installation, when I enter a dimension without sky light, then the world is drawn.

## Functional Requirements
- FR-001 (operator, 2026-12-04): the vibrant lighting mode is the default lighting mode of the client.
- FR-002: the default applies where no lighting mode is stored: no options file, an options file without the `lightingMode` line, or a `lightingMode` line whose value is not one of the three modes.
- FR-003: an options file that names a lighting mode decides the mode; the default does not replace it.
- FR-004: the options screen shows the lighting mode of a new installation as vibrant, in the first button of page 1.

## Notes
> [!NOTE]
> The operator's decision (2026-12-04), in their words: "our vibrant visuals lite support, which should also be changed to be the default. It is so freaking good and the frame rate is 60 fps all the time."

> [!NOTE]
> State before (2026-12-04, origin/019-integration 89f3d63b). The default of the option `lightingMode` was `"vanilla"` (CC-0066): the default column of row 161 of `client/copy/CLOPTS.cpy`, from which `OPTIONS-DEFAULTS` fills every option before `OPTIONS-LOAD` reads `options.txt` over it; `OPTIONS-APPLY` (`client/src/options.cob`) took any stored value other than `"beta"` and `"vibrant"` as the vanilla mode; `contract/fixtures/client/options-default.txt` (written by `tools/make_client_fixtures.py`) held `lightingMode:"vanilla"`. `options.txt` is written in full by `OPTIONS-SAVE`, which the options screen and the pack selection screen call when a value changes; a start alone writes no file.
