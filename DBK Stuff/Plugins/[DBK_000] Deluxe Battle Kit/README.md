# Deluxe Battle Kit Core — v22 port status

**Port preview 0.1.0 — incomplete; not feature-complete**

The original v21.1 DBK Core source is preserved on `main`. This working branch contains an initial Essentials v22 foundation and several compatibility slices:

- `Settings.rb` — DBK graphics and presentation settings.
- `[001] Deluxe Utilities/[000] PBEffects Hash.rb` — a v22-aware display registry for battlefield, side, position, and battler effects.
- `[001] Deluxe Utilities/[003] Deluxe Battle Rules.rb` — adapters for `alwaysCapture`, `neverCapture`, `tutorialCapture`, and `noBag`, plus the `editWildPokemon` / `editWildPokemon2` / `editWildPokemon3` rule registrations.
- `[001] Deluxe Utilities/[004] Wild Boss Attributes.rb` — boss HP multipliers, normalized HP accessors, immunity flags, and v22 battler hooks.
- `[001] Deluxe Utilities/[005] Wild Pokémon Editing.rb` — applies the numbered editing rules through v22's native `:on_wild_pokemon_created` event, including DBK-style moves, ribbon, Pokérus, IV, and EV values.
- `meta.txt` — preview metadata declaring Essentials v22 compatibility, without the obsolete v21.1 Hotfixes dependency.

The new files extend Essentials v22's native systems rather than replacing its battle-rule table, wild-Pokémon generator, damage formula, or core Pokémon/battler classes wholesale. The preview metadata is not a claim that the full DBK feature set has been ported.

## Not implemented yet

The following systems remain unported or incomplete:

- DBK compiler/PBS and trainer-editor patches.
- Damage-calculation adapters and move-effect/AI differences.
- Special-action extensions beyond the native v22 command system.
- Remaining Deluxe Battle Rules, including raid-style capture, temporary player/Bag/party data, custom battle music and intro/win/lose text, databox/slide styles, and action restrictions.
- DBK-exclusive Mega/Primal presentation and statistics.
- Shadow Pokémon sprite patterns and custom databox styles.
- Midbattle Scripting and its extensive battle/scene hooks.
- Debug/developer tools.

**Do not copy the original v21.1 Core scripts into the v22 project.** They apply broad engine, command-menu, damage-calculation, move-effect, AI, and scene overrides that do not match v22's APIs.

## Porting approach

Essentials v22 is the engine. DBK should extend native v22 systems instead of replacing them with v21.1 implementations.

The initial audit has confirmed:

- Native v22 battle visuals use `Battle::Visuals`, not `Battle::Scene`.
- The command phase already has special-action hooks and Mega Evolution handling.
- The damage formula already has a modular multiplier pipeline.
- Pokémon Mega Evolution and Primal Reversion form helpers already exist.
- Wild Pokémon generation still provides the `:on_wild_pokemon_created` event used by DBK's editing rules.
- Battler sprites and databoxes have moved into `Battle::Visuals`.

See [`DBK_V22_PORTING_NOTES.md`](../../DBK_V22_PORTING_NOTES.md) for the compatibility findings and staged plan.

## Runtime testing

User-reported tests on the current branch:

- A regular wild battle starts and completes.
- `neverCapture` blocks even a Master Ball.
- `noBag` disables the Bag command.
- A 10× boss HP multiplier takes effect.
- The `:SLEEP` immunity blocks Spore.
- Both `:ESCAPE` and `:RAIDBOSS` prevent running.
- `alwaysCapture` still needs a conclusive test against a difficult-to-catch Pokémon with an ordinary Poké Ball.
- `tutorialCapture` still needs confirmation that the caught Pokémon is neither stored nor registered as owned.

The newly added wild-Pokémon editing rules have only been source-mapped and committed; they have **not** yet been runtime-tested. Boss HP rounding, the remaining immunity categories, numbered editing rules, and optional Dynamax/raid integrations also need targeted tests. Treat 0.1.0 as a development preview, not a finished DBK release.
