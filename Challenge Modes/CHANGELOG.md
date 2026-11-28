# Monotype + Level Cap — Changelog

## Version 3.3 — Capture rejection UI

- Invalid Monotype Poké Ball targets now close the Bag before showing the rejection messages.
- The capture is still rejected before the ball is consumed, and command selection resumes so the player can choose another action.

## Version 3.2 — Duplicate start and capture fixes

- Made `begin_challenge` safe to call more than once; it no longer reopens the Monotype type selector after the challenge has started or a type has already been chosen.
- Cancelling Monotype selection clears the pending rules so a legacy start command cannot reopen the selector unexpectedly.
- Invalid Monotype Poké Ball targets are rejected in `pbRegisterItem`, before Essentials consumes the ball or commits the turn.
- Kept the later `pbThrowPokeBall` validation as a fallback for scripted or unusual capture calls.

## Version 3.1 — Level Cap behavior

- Selecting Level Cap now always activates Level Caps EX Hard Cap mode (mode variable = 1).
- The Hard/EXP/Obedience mode selection prompt has been removed.
- Not selecting Level Cap explicitly sets the Level Caps EX mode variable to 0 (Off).
- Confirming the challenge starts it immediately; the player no longer needs to obtain a Poké Ball first.
- Cancelling the Monotype type selection aborts the challenge and leaves Level Caps EX turned Off.
- Ending a Level Cap challenge sets its mode to Off without clearing the actual cap value, preserving Level Caps EX badge-cap progression.

## Version 3.0 — Essentials v22 refactor

- Reduced the plugin to two challenge modifiers: Monotype and Level Cap.
- Removed Randomizer, Permafaint, One Capture, Shiny/Dupes/Gift Clauses, forced nickname/set battle options, trainer item restrictions, white-out handling, Trainer Scaling, No Pokémon Centers, No Legendaries, Limited Healing, Species Clause, Hardcore Mode, Raid Battle Fix, and Level 50 Mode.
- Preserved Monotype type selection, battle restrictions, catch/gift restrictions, and evolution-line eligibility.
- Preserved Level Caps EX integration.
- Preserved Hall of Fame victory tracking, associating each Monotype victory and selected type with the numbered Hall of Fame entry.
- Replaced the large custom selector with a small Essentials message menu.

## Compatibility notes

- Written for Pokémon Essentials v22.
- Level Cap is optional and only offered when Level Caps EX is installed.
- The Level Caps EX integration expects the `LevelCapsEX` module and its `LEVEL_CAP_VARIABLE` and `LEVEL_CAP_MODE_VARIABLE` constants.
- Hall of Fame victory tracking hooks the project's `HallOfFame_Scene#saveHallEntry` method.
- Ruby syntax checks do not replace in-game testing. Please test challenge start/cancel, Monotype receiving and switching, Level Caps EX Hard Cap behavior, turning the cap off, and a Hall of Fame entry.
