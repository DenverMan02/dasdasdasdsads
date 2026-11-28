# DBK / Enhanced Battle UI — Essentials v22 port notes

## Scope

Branch: `dbk-ebui-v22`

Target: Essentials v22.

This is an Enhanced Battle UI compatibility port, not a full port of the v21.1 Deluxe Battle Kit engine. All six EBUI scripts and the original UI graphics/audio assets are retained. The old DBK Core Ruby scripts and its v21.1 plugin metadata have been removed from this branch to prevent legacy patches from loading over native v22 systems.

The original v21.1 Core and the original catalogue remain on `main`.

## Compatibility work completed

- Moved the EBUI extensions from the obsolete `Battle::Scene` namespace to Essentials v22's `Battle::Visuals` class. The sprite initializer (`pbInitSprites`) and its input/frame/fight hooks now alias methods on the correct v22 class.
- Moved the custom prompt animations under `Battle::Visuals::Animation` and the prompt sprite under `Battle::Visuals`.
- Replaced the old `pbCommandMenuEx` implementation with a v22-style command loop based on `set_index_and_commands`. EBUI's Battle Info shortcut and quick Poké Ball action are handled in that loop so a selected ball exits through v22's normal `:bag` / item-action path.
- Removed the old command-window API calls (`setTexts`, `setIndexAndMode`) that do not match v22.
- Ported Move Info's base-power preview from the old `pbBaseDamage` / `pbModifyDamage` calls to v22's `pbBasePower` and `pbBasePowerMultiplier` hooks. The preview remains informational, not an exact damage simulator.
- Adapted the quick-ball pocket helper to v22's hash-based `PokemonBag#pockets` storage and pocket IDs.
- Respect v22's `disable_bag` battle rule so the quick-ball shortcut cannot bypass item restrictions.
- Used native v22 battler ownership/party helpers and native `PBEffects::ExtraType` / `PBEffects::GemConsumed`; no old DBK PBEffects hash is loaded.
- Audited every direct `PBEffects::...` reference in EBUI against v22. Every direct reference exists in v22. The legacy optional IDs `SplintersType` and `SyrupyUser` now use guarded dynamic lookups; Dynamax is also checked dynamically.
- Added fail-soft guards for optional boss HP, raid shield, Dynamax, Tera, Ultra Burst, Wonder Launcher, Mementos, and other cosmetic integrations.
- Guarded optional sprite-pattern helpers so missing add-ons do not break ordinary icons or outlines.
- Confirmed the six EBUI scripts retain their complete UI implementation and the original 69 image assets and 4 audio assets remain in the branch.

## Follow-up fixes from in-engine testing

- Made the Battle Info effect list self-contained: it now uses the DBK registry when present, otherwise it falls back to an EBUI-owned list of displayable PBEffects. Missing/unsupported effect IDs and nil effect values are skipped safely.
- Moved EBUI's panel, icons, arrows, Poké Ball icons, outlines, and command prompts to z=20,300 so they render above v22's native battle menu/data-box/battler layers (which use z-values around 10,000 and above).

## Further battle UI corrections

- Fixed opponent-side battler icons being hidden by the selection panel: their outline-positioning path now uses the same v22 foreground z-layer as player-side icons.
- Corrected Helping Hand for Essentials v22, where it is an integer counter initialized to 0 rather than a boolean. Zero no longer displays as active, and active Helping Hand stacks show their count instead of a generic "--".
- Restored the original "Used:" label for consistency with EBUI's original UI, while retaining the v22 last-move lookup and regular-move fallback. This field is per selected Pokémon; it does not mean the most recent move used globally by any battler.

## Deliberately not ported from DBK Core

These systems are not needed for the base EBUI and have not been ported into this branch: DBK's broad damage-calculation refactor, move-effect and AI rewrites, command-menu refactor, debug/trainer-editor/compiler patches, Deluxe Battle Rules, Wild Boss attributes, custom Mega/Primal systems, Shadow pattern engine, Databox Styles, and Midbattle Scripting.

This does not imply those features are unavailable in Essentials v22 or through separate compatible addons. It means this EBUI branch does not install v21.1 implementations of them.

## Optional integrations and current limits

Raid/boss, Dynamax, Terastallization, Z-Power/Ultra, Wonder Launcher, and Mementos integrations remain optional. The UI only displays their extra rows or visuals when the corresponding methods, settings, or graphics exist. The base UI must not require these plugins.

The old Shadow/Dynamax/Tera sprite-pattern overlays are not supplied by native v22. The EBUI calls these APIs only when a compatible pattern provider exposes them. Without one, normal Pokémon icons and EBUI outlines still display, but those specialized overlays are absent.

Move Info's base v22 preview is wired to the selected native move. Addon-specific Z/Dynamax/Tera conversions still depend on those addons exposing their expected conversion and current-action state; the native v22 default Fight Menu only exposes its own special-action state. This needs a dedicated follow-up if those mechanic addons are part of the target project.

## Verification status

- Source comparison was made against the upstream Essentials v22 battle, battler, move, bag, and PBEffects scripts.
- The branch tree and GitHub commits were verified. All six EBUI scripts and metadata are present; the DBK Core folder contains only its explanatory README.
- Static source audit found no remaining calls to the old v21.1 command-window methods, old `pbFightMenu_*` hooks, or old `pbBaseDamage` / `pbModifyDamage` preview calls.
- A local Ruby syntax check could not be run from this environment because the container could not resolve GitHub to clone the branch.
- This is not yet an in-engine test. The branch still needs to be installed into a clean Essentials v22 project and tested through battle startup, command selection, Fight menu shortcuts, quick Poké Ball selection, disabled-bag rules, battler info, and Move Info.
