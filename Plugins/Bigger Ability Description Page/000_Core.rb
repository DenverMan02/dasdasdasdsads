#===============================================================================
# Bigger Ability Description Page
# Essentials v22
#
# Adds a dedicated Summary page for the full ability description. The Skills
# page keeps the ability's name, while this page displays the full description
# using Essentials' formatted-text renderer.
#
# Based on the v22 instructions by Willøw, with the modular plugin integration
# and background fallback added for this project.
#===============================================================================

module BiggerAbilityDescriptionPage
  PAGE_ID        = :ability
  SKILLS_PAGE_ID = :skills

  #-------------------------------------------------------------------------
  # Register the extra page and move the compact ability name to the Skills
  # page. The stock v22 Skills page already draws :draw_ability, so that method
  # is replaced there rather than drawn a second time.
  #-------------------------------------------------------------------------
  def self.install!
    visuals_class = UI::PokemonSummaryVisuals
    return if !visuals_class.const_defined?(:PAGE_HANDLERS, false)

    handlers = visuals_class.const_get(:PAGE_HANDLERS)

    skills_handler = handlers[SKILLS_PAGE_ID]
    if skills_handler && skills_handler[:draw].is_a?(Array)
      draw_methods = skills_handler[:draw]
      draw_methods.delete(:draw_ability)
      draw_methods.delete(:draw_ability_name)
      helper_index = draw_methods.index(:draw_input_helpers) || draw_methods.length
      draw_methods.insert(helper_index, :draw_ability_name)
    end

    return if handlers.keys.include?(PAGE_ID)

    handlers.add(PAGE_ID, {
      :name       => proc { next _INTL("ABILITY") },
      :order      => 25,
      # Reuses the stock Summary icon sheet's third icon slot. Change this
      # index if a custom page icon is added to page_icons.png.
      :icon_index => 3,
      :draw       => [
        :draw_common_page_contents,
        :draw_ability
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
  # Compact ability name shown at the bottom of the Skills page.
  def draw_ability_name
    draw_text(_INTL("Ability"), 220, 325, theme: :white)
    ability = @pokemon.ability
    return if !ability
    ability_name = crop_text(ability.name, 182)
    draw_text(ability_name, 328, 325, theme: :black)
  end

  # Full ability description shown on the new Ability page.
  def draw_ability
    draw_text(_INTL("Ability"), 238, 86, theme: :white)
    ability = @pokemon.ability
    return if !ability
    draw_text(crop_text(ability.name, 152), 344, 86, theme: :black)
    draw_formatted_text(ability.description, 240, 117, 250, theme: :black)
  end
end

UI::PokemonSummaryVisuals.prepend(BiggerAbilityDescriptionPage::BackgroundFallback)
BiggerAbilityDescriptionPage.install!
