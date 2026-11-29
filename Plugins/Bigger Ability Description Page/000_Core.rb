#===============================================================================
# Bigger Ability Description Page
# Essentials v22
#
# Adds a dedicated Summary page for the full ability description. The Skills
# page retains the stock v22 ability-name layout; only the description moves
# to the new page.
#
# Based on the v22 instructions by Willøw, with the modular plugin integration
# and background fallback added for this project.
#===============================================================================

module BiggerAbilityDescriptionPage
  PAGE_ID = :ability

  #-------------------------------------------------------------------------
  # Register the extra page. The stock :draw_ability method remains in the
  # Skills page handler and is overridden below to preserve the stock ability
  # label/name placement while omitting its description.
  #-------------------------------------------------------------------------
  def self.install!
    visuals_class = UI::PokemonSummaryVisuals
    return if !visuals_class.const_defined?(:PAGE_HANDLERS, false)

    handlers = visuals_class.const_get(:PAGE_HANDLERS)
    return if handlers.keys.include?(PAGE_ID)

    handlers.add(PAGE_ID, {
      :name       => proc { next _INTL("ABILITY") },
      :order      => 25,
      # Reuses the stock Summary icon sheet's third icon slot. Change this
      # index if a custom page icon is added to page_icons.png.
      :icon_index => 3,
      :draw       => [
        :draw_common_page_contents,
        :draw_ability_description
      ]
    })
  end

  #-------------------------------------------------------------------------
  # If a custom bg_ability graphic is not supplied, use the stock Skills page
  # background instead. This keeps the plugin working without requiring users
  # to manually create or copy an extra graphic.
  #-------------------------------------------------------------------------
  module BackgroundFallback
    def page_background_filename
      filename = super
      return filename if @page != BiggerAbilityDescriptionPage::PAGE_ID
      return filename if pbResolveBitmap(graphics_folder + filename)
      return "bg_skills"
    end
  end
end

#===============================================================================
# Summary drawing methods
#===============================================================================
class UI::PokemonSummaryVisuals
  # Keep the ability name exactly where Essentials v22 normally draws it,
  # inside the existing Skills-page ability panel. Only the description has
  # been moved to the dedicated page.
  def draw_ability
    draw_text(_INTL("Ability"), 224, 262, theme: :white)
    ability = @pokemon.ability
    return if !ability
    ability_name = crop_text(ability.name, 182)
    draw_text(ability_name, 328, 262, theme: :black)
  end

  # Full ability description shown on the new Ability page.
  def draw_ability_description
    draw_text(_INTL("Ability"), 238, 86, theme: :white)
    ability = @pokemon.ability
    return if !ability
    draw_text(crop_text(ability.name, 152), 344, 86, theme: :black)
    draw_formatted_text(ability.description, 240, 117, 250, theme: :black)
  end
end

UI::PokemonSummaryVisuals.prepend(BiggerAbilityDescriptionPage::BackgroundFallback)
BiggerAbilityDescriptionPage.install!
