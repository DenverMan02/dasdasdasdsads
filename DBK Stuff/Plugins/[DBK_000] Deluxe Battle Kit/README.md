# Deluxe Battle Kit Core — v22 port status

This directory intentionally contains **no loadable DBK Core scripts or plugin metadata** on the `dbk-ebui-v22` branch.

The supplied Core was written for Essentials v21.1 and applies broad battle-engine, command-menu, damage-calculation, move-effect, AI, and scene overrides. Those are not safe to load unchanged on Essentials v22, and the Enhanced Battle UI does not need most of them.

For this port, the Core scripts and their v21.1 metadata were removed from this branch rather than being carried forward speculatively. The original files remain intact on `main`. See `DBK Stuff/DBK_FEATURE_CATALOG.md` for the complete inventory of the original plugin.

The goal of this branch is narrower: preserve the complete Enhanced Battle UI while relying on native v22 APIs wherever possible. Optional boss, raid, Dynamax, Tera, Wonder Launcher, and cosmetic integrations are guarded and are not requirements for the base UI.

Do not copy the old Core scripts back into this branch as a group. Any future Core feature should be ported individually, only after its v22 dependency and compatibility requirements are understood.
