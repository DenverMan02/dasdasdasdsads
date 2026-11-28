# Deluxe Battle Kit Core — v22 port status

<badge>Port in progress — not ready to install</badge>

The original v21.1 DBK Core source is preserved on `main`. This working branch is now beginning a deliberate Essentials v22 port.

**Do not install the original v21.1 Core scripts or metadata into the v22 project.** They apply broad engine, command-menu, damage-calculation, move-effect, AI, and scene overrides that do not match v22's APIs.

The initial port audit has confirmed several important native v22 equivalents:

- Native v22 battle visuals use `Battle::Visuals`, not `Battle::Scene`.
- The command phase already has special-action hooks and Mega Evolution handling.
- The damage formula already has a modular multiplier pipeline.
- Pokémon Mega Evolution and Primal Reversion form helpers already exist.
- Battler sprites and databoxes have moved into `Battle::Visuals`.

The port will preserve DBK-specific features while extending native v22 systems where possible. Large legacy overrides will be compared against the exported v22 scripts and rewritten or omitted when v22 already provides the behavior.

See [`DBK_V22_PORTING_NOTES.md`](../../DBK_V22_PORTING_NOTES.md) for the inventory, compatibility findings, and staged plan.

**Current status:** no loadable DBK Core scripts or v22 plugin metadata have been added yet. The working Enhanced Battle UI remains independently functional and tested; keep it that way while the Core is ported in stages.
