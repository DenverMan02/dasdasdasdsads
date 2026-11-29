#===============================================================================
# denverplugin - Ability Page
#===============================================================================
# Adds a dedicated Summary page for the full Pokémon ability description.
#
# Original Bigger Ability Description Page concept and v22 instructions:
#   Willøw (credited as WillowLee)
# Additional credits from the original resource:
#   Skyflyer (La Base de Sky)
#   Hedgie (v22 helper)
#
# Resource: https://eeveeexpo.com/resources/1752/
#
# This integration keeps the ability name in the original Essentials v22 Skills
# panel. Only the expanded description is moved to the new Ability page.
#===============================================================================

class UI::PokemonSummaryVisuals
  #-------------------------------------------------------------------------
  # Additional Ability page.
  #-------------------------------------------------------------------------
  PAGE_HANDLERS.add(:ability, {
    :name       => proc { next _INTL("ABILITY") },
    # Put this immediately after Skills and before the denverplugin EVS page.
    :order      => 24,
    # Reuses the page icon slot from the original resource.
    :icon_index => 3,
    :draw       => [
      :draw_common_page_contents,
      :draw_ability_description
    ]
  })

  # Use a custom bg_ability graphic when one is supplied. Otherwise, reuse the
  # stock Skills background so the page works without an extra graphics asset.
  # This aliases the existing denverplugin background handler, preserving the
  # EVS page's bg_stats override.
  alias denverplugin_ability_page_native_background_filename page_background_filename
  def page_background_filename
    if @page == :ability
      return "bg_ability" if pbResolveBitmap(graphics_folder + "bg_ability")
      return "bg_skills"
    end
    denverplugin_ability_page_native_background_filename
  end

  # Keep the ability name in the original v22 Skills-page panel. The native
  # method also draws the description, so this override intentionally draws
  # only the label and name at the stock coordinates.
  def draw_ability
    draw_text(_INTL("Ability"), 224, 262, theme: :white)
    ability = @pokemon.ability
    return if !ability
    ability_name = crop_text(ability.name, 182)
    draw_text(ability_name, 328, 262, theme: :black)
  end

  # Expanded ability display for the dedicated page.
  def draw_ability_description
    draw_text(_INTL("Ability"), 238, 86, theme: :white)
    ability = @pokemon.ability
    return if !ability
    draw_text(crop_text(ability.name, 152), 344, 86, theme: :black)
    draw_formatted_text(ability.description, 240, 117, 250, theme: :black)
  end
end
