---
spile: ticket
id: CC-0216
type: feature
status: unverified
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

> [!NOTE]
> State of the implementation (2026-12-04, branch 032-lane-vibrantdefault). The default column of row 161 of `client/copy/CLOPTS.cpy` is `"vibrant"`; `OPTIONS-APPLY` takes `"beta"` as mode 0, `"vanilla"` as mode 1 and any other stored value as mode 2; `contract/fixtures/client/options-default.txt` holds `lightingMode:"vibrant"` and `options-full.txt` (every value other than the default) holds `lightingMode:"vanilla"`, both written by `tools/make_client_fixtures.py`. An `options.txt` that has no `lightingMode` line (one written before CC-0066 and not written since) now starts in the vibrant mode; an `options.txt` written since CC-0066 holds the line, because `OPTIONS-SAVE` writes every option, and keeps the mode it names. The `--light-shots` path keeps and puts back the player's mode (`CL-CMP-SAVED-MODE`) whatever the default is. Tests: `client/tests/acc_cc0216_default_mode.cob` (no file, a file without the line, a line naming no mode, the three named modes, the options screen's first button, the file a new installation saves) and `client/tests/acc_cc0216_default_dimensions.cob` (a default start presents a frame with the floor in the picture in the overworld, the Nether and the End, through the real window). Before the change 12 of their 19 cases failed; after it 19 pass.

> [!NOTE]
> Tests written for the earlier default (2026-12-04). Their expected values are unchanged; they select the vanilla mode themselves: `TEST-LIGHT-VANILLA` (`client/tests/CLTEST.cpy`: the option set to `"vanilla"` and applied) is called by `TEST-PLAY`, `TEST-SP-START` and `TEST-PACK-START` after `CL-START`, and by `test_submit`, `test_mesher` and `acc_f2us16_options_screen`, which start their client themselves; `CV-CLIENT-ADD` of `tests/convergence/convharness.cob` sets and applies the same option. With the default changed and the helpers selecting the vanilla mode, 5 cases of those three test programs failed and the other 94387 client cases passed; with the three programs selecting it too, 94392 pass.

