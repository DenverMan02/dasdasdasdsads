# Bigger Ability Description Page

A modular Pokémon Essentials v22 plugin adaptation of Willøw's **Bigger Ability Description Page** resource.

## What it does

- Adds a dedicated **Ability** page to the Pokémon Summary screen, positioned between **Skills** and **Moves**.
- Moves the compact ability-name display to the bottom of the **Skills** page.
- Displays the full ability description on the new page using Essentials v22's formatted-text renderer, which wraps the text without the stock Skills-page three-line paragraph limit.
- Does not require Modular UI Scenes, the Gen 9 Pack, or edits to Essentials' base scripts.

## Installation

Place this folder in the game's `Plugins` directory. The plugin is designed for the standard Essentials v22 Summary UI.

## Background graphic

The plugin will use `Graphics/UI/Summary/bg_ability.png` when that graphic exists. If it does not, the new page automatically uses the built-in `bg_skills` background instead, so no extra image is required for the plugin to run.

To customize the page, add your own `bg_ability.png` to `Graphics/UI/Summary/`.

The new tab reuses icon index 3 from the stock Summary page icon sheet. Change `:icon_index => 3` in `000_Core.rb` if you add a dedicated icon. This is a larger, wrapped text area rather than a scrolling text window, so exceptionally long descriptions can still run past the bottom edge.

## Compatibility notes

This adaptation targets the stock Essentials v22 `UI::PokemonSummaryVisuals` implementation. A separate plugin that replaces the Summary UI or rewrites its page handlers may need a small compatibility adjustment.

The plugin safely replaces the stock Skills-page `:draw_ability` entry with `:draw_ability_name`; it does not draw both versions on top of each other.

## Credits

- **Willøw** — original Bigger Ability Description Page concept and layout.
- **Skyflyer (La Base de Sky)** — original credits.
- **Hedgie** — v22 adaptation guidance.
