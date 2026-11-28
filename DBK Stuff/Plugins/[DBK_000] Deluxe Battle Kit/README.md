# Deluxe Battle Kit Core — v22 port status

**Port preview 0.1.0 — incomplete; not feature-complete**

The original v21.1 DBK Core source is preserved on `main`. This working branch now contains the first Essentials v22 foundation and runtime-adapter slices:

- `Settings.rb` — DBK graphics and presentation settings.
- `[001] Deluxe Utilities/[000] PBEffects Hash.rb` — a v22-aware display registry for battlefield, side, position, and battler effects.
- `[001] Deluxe Utilities/[003] Deluxe Battle Rules.rb` — initial v22 adapters for `alwaysCapture`, `neverCapture`, `tutorialCapture`, and the legacy `noBag` alias.
- `[001] Deluxe Utilities/[004] Wild Boss Attributes.rb` — boss HP multipliers, normalized HP accessors, immunity flags, and v22 battler hooks.
- `meta.txt` — preview metadata declaring Essentials v22 compatibility, without the obsolete v21.1 Hotfixes dependency.

The new files extend Essentials v22's native systems rather than replacing its battle-rule parser, damage formula, or core Pokémon/battler classes wholesale. The preview metadata is not a claim that the full DBK feature set has been ported.

## Not implemented yet

The following systems remain unported or incomplete:

- DBK compiler/PBS and trainer-editor patches.
- Damage-calculation adapters and move-effect/AI differences.
- Special-action extensions beyond the native v22 command system.
- The remaining Deluxe Battle Rules, including raid-style capture, temporary player/Bag/party data, custom battle music and intro text, wild Pokémon editing, and action restrictions.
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
- Battler sprites and databoxes have moved into `Battle::Visuals`.

See [`DBK_V22_PORTING_NOTES.md`](../../DBK_V22_PORTING_NOTES.md) for the complete inventory, compatibility findings, and staged plan.

**Testing status:** these adapters have been compared against the exported v22 source, but have not yet been validated in the RPG Maker runtime. In particular, boss HP scaling and each immunity flag need targeted battle tests. Treat 0.1.0 as a development preview, not a finished DBK release.
