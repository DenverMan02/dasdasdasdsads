# Monotype + Level Cap — Changelog

## Version 3.0 — Essentials v22 refactor

- Reduced the plugin to two challenge modifiers: Monotype and Level Cap.
- Removed Randomizer, Permafaint, One Capture, Shiny/Dupes/Gift Clauses, forced nickname/set battle options, trainer item restrictions, white-out handling, Trainer Scaling, No Pokémon Centers, No Legendaries, Limited Healing, Species Clause, Hardcore Mode, Raid Battle Fix, and Level 50 Mode.
- Preserved Monotype type selection, battle restrictions, catch/gift restrictions, and evolution-line eligibility.
- Preserved Level Caps EX integration, including Hard Cap, EXP Cap, and Obedience Cap selection.
- Preserved Hall of Fame victory tracking, now automatically associating a Monotype victory and selected type with the numbered Hall of Fame entry.
- Replaced the old in-memory challenge toggle with saved global metadata so active challenges remain active after loading a save.
- Replaced the large custom selector with a small Essentials message menu.

## Compatibility notes

- Written for Pokémon Essentials v22.
- Level Cap remains optional and is only offered when Level Caps EX is installed.
- The Level Caps EX integration expects the `LevelCapsEX` module and its `LEVEL_CAP_VARIABLE` and `LEVEL_CAP_MODE_VARIABLE` constants.
- Hall of Fame victory tracking hooks the project's `HallOfFame_Scene#saveHallEntry` method.
- Ruby syntax checks do not replace in-game testing. Please test starting/loading a challenge, receiving Pokémon, switching in battle, catching Pokémon, Level Caps EX modes, and a Hall of Fame entry.
