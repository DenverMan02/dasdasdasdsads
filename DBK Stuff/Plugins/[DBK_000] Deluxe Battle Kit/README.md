# Deluxe Battle Kit Core — v22 port status

**Port preview 0.1.0 — incomplete; not feature-complete**

The original v21.1 DBK Core source is preserved on `main`. This working branch contains the first Essentials v22 foundation files:

- `Settings.rb` — DBK graphics and presentation settings.
- `[001] Deluxe Utilities/[000] PBEffects Hash.rb` — a v22-aware display registry for battlefield, side, position, and battler effects.
- `meta.txt` — preview metadata declaring Essentials v22 compatibility, without the obsolete v21.1 Hotfixes dependency.

These files establish the plugin skeleton; they do **not** mean the full DBK feature set has been ported or is ready to use.

## Not implemented yet

The following systems remain unported or incomplete:

- DBK compiler/PBS and trainer-editor patches.
- Damage-calculation adapters and move-effect/AI differences.
- Special-action extensions beyond the native v22 command system.
- Deluxe Battle Rules and their battle lifecycle/capture hooks.
- Wild Boss boosted HP and immunity behavior.
- DBK-specific Mega/Primal presentation and statistics.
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

**Testing status:** the initial files have been source-reviewed against the exported v22 scripts, but the plugin has not yet been validated in the RPG Maker runtime. Treat 0.1.0 as a development preview, not a finished DBK release.
