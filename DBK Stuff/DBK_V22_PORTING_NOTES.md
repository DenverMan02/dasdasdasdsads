# DBK / Enhanced Battle UI — Essentials v22 port notes

## Scope

Branch: `dbk-ebui-v22`

Target: Essentials v22.

This is an Enhanced Battle UI compatibility port, not a full port of the v21.1 Deluxe Battle Kit engine. All six EBUI scripts and their graphics are retained. The old DBK Core Ruby scripts and its v21.1 plugin metadata have been removed from this branch to prevent legacy patches from loading over native v22 systems.

The original v21.1 Core and the original catalogue remain on `main`.

## Compatibility work completed

- Replaced EBUI's v21.1 fight-menu callbacks with hooks on the v22 `Battle::Scene#pbInputUpdate`, `#pbFrameUpdate`, and `#pbFightMenu`.
- Replaced the old `pbCommandMenuEx` implementation with a v22-style command loop based on `set_index_and_commands`. EBUI's Battle Info shortcut and quick Poké Ball action are handled in that loop so a selected ball exits through v22's normal `:bag` / item-action path.
- Removed the old command-window API calls (`setTexts`, `setIndexAndMode`) that do not match v22.
- Ported Move Info's base-power preview from the old `pbBaseDamage` / `pbModifyDamage` calls to v22's `pbBasePower` and `pbBasePowerMultiplier` hooks. The preview remains informational, not an exact damage simulator.
- Adapted the quick-ball pocket helper to v22's hash-based `PokemonBag#pockets` storage and pocket IDs.
- Used native v22 battler ownership/party helpers and native `PBEffects::ExtraType` / `PBEffects::GemConsumed`; no old DBK PBEffects hash is loaded.
- Added fail-soft guards for optional boss HP, raid shield, Dynamax, Tera, Ultra Burst, Wonder Launcher, Mementos, and other cosmetic integrations.
- Guarded optional sprite-pattern helpers so missing add-ons do not break ordinary icons or outlines.

## Deliberately not ported from DBK Core

These systems are not needed for the base EBUI and have not been ported into this branch: DBK's broad damage-calculation refactor, move-effect and AI rewrites, command-menu refactor, debug/trainer-editor/compiler patches, Deluxe Battle Rules, Wild Boss attributes, custom Mega/Primal systems, Shadow pattern engine, Databox Styles, and Midbattle Scripting.

This does not imply those features are unavailable in Essentials v22 or through separate compatible addons. It means this EBUI branch does not install v21.1 implementations of them.

## Optional integrations

Raid/boss, Dynamax, Terastallization, Z-Power/Ultra, Wonder Launcher, and Mementos integrations remain optional. The UI only displays their extra rows or visuals when the corresponding methods, settings, or graphics exist. The base UI must not require these plugins.

## Verification status

- Source comparison was made against the upstream Essentials v22 battle, battler, move, and bag scripts.
- GitHub branch commits were verified.
- A local Ruby syntax check could not be run from this environment because the container could not resolve GitHub to clone the branch.
- This is not yet an in-engine test. The branch still needs to be installed into a clean Essentials v22 project and tested through command selection, Fight menu shortcuts, quick Poké Ball selection, battler info, and Move Info.
