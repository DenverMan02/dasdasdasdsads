#===============================================================================
# denverplugin - Skills Page Ability Preview
#===============================================================================
# Reworks the old dedicated Ability Summary page into a temporary view that
# occupies the native Skills page. The selected ability is preview-only: it
# does not change the Pokémon's actual ability or ability index.
#
# Original resource inspiration: Bigger Ability Description Page by Willøw
# https://eeveeexpo.com/resources/1752/
#===============================================================================

class UI::PokemonSummaryVisuals
  #-------------------------------------------------------------------------
  # Ability preview state.
  #-------------------------------------------------------------------------

  # Enter the temporary ability view using a valid ability ID.
  def denverplugin_show_ability_subpage(ability_id)
    ability_data = GameData::Ability.try_get(ability_id)
    return false if !ability_data
    @denverplugin_ability_subpage = true
    @denverplugin_selected_ability = ability_data.id
    return true
  end

  # Leave the temporary view and restore the normal Skills page.
  def denverplugin_clear_ability_subpage
    @denverplugin_ability_subpage = false
    @denverplugin_selected_ability = nil
  end

  # The temporary ability view reuses the Skills page's common header,
  # background, title, and icon. It replaces only the Skills-page content.
  alias denverplugin_ability_native_draw_page_contents draw_page_contents
  def draw_page_contents
    if @page == :skills && @denverplugin_ability_subpage
      draw_common_page_contents
      draw_ability_description
      draw_input_helpers
      return
    end
    denverplugin_ability_native_draw_page_contents
  end

  # Using the Skills page opens the custom ability menu. When the temporary
  # ability view is already open, Use returns to the normal Skills page.
  alias denverplugin_ability_native_update_interaction update_interaction
  def update_interaction(input)
    if input == Input::USE && @page == :skills && @mode != :in_battle
      if @denverplugin_ability_subpage
        denverplugin_clear_ability_subpage
        pbPlayCancelSE
        refresh
        return nil
      end
      pbPlayDecisionSE
      return :denverplugin_choose_ability_preview
    end
    return denverplugin_ability_native_update_interaction(input)
  end

  # Any real page change exits the temporary ability view before refreshing.
  alias denverplugin_ability_native_go_to_next_page go_to_next_page
  def go_to_next_page
    denverplugin_clear_ability_subpage if @denverplugin_ability_subpage
    denverplugin_ability_native_go_to_next_page
  end

  alias denverplugin_ability_native_go_to_previous_page go_to_previous_page
  def go_to_previous_page
    denverplugin_clear_ability_subpage if @denverplugin_ability_subpage
    denverplugin_ability_native_go_to_previous_page
  end

  # A different Pokémon must never inherit the previous Pokémon's preview.
  alias denverplugin_ability_native_set_party_index set_party_index
  def set_party_index(new_index)
    denverplugin_clear_ability_subpage if @denverplugin_ability_subpage
    denverplugin_ability_native_set_party_index(new_index)
  end

  # Keep the original v22 Skills-page ability panel limited to the label and
  # active ability name. The expanded description is shown only in preview.
  def draw_ability
    draw_text(_INTL("Ability"), 224, 262, theme: :white)
    ability = @pokemon.ability
    return if !ability
    ability_name = crop_text(ability.name, 182)
    draw_text(ability_name, 328, 262, theme: :black)
  end

  # Draw the selected ability on the temporary Skills-page view. The heading
  # and ability name sit 2 pixels higher; the description keeps its old Y.
  def draw_ability_description
    draw_text(_INTL("Ability"), 238, 84, theme: :white)
    ability = GameData::Ability.try_get(@denverplugin_selected_ability)
    return if !ability
    draw_text(crop_text(ability.name, 152), 344, 84, theme: :black)
    draw_formatted_text(ability.description, 240, 117, 250, theme: :black)
  end
end

#-----------------------------------------------------------------------------
# Summary interaction: choose from the abilities this Pokémon's species/form
# can have, then display the selected ability without changing the Pokémon.
#-----------------------------------------------------------------------------

UI::PokemonSummary::ACTIONS.add(:denverplugin_choose_ability_preview, {
  :effect => proc { |screen|
    menu_options = {
      :available_abilities => _INTL("Abilities the Pokémon currently has"),
      :cancel              => _INTL("Cancel")
    }
    choice = screen.show_menu(_INTL("View abilities"), menu_options, 0)
    next if choice != :available_abilities

    ability_list = screen.pokemon.getAbilityList
    if ability_list.empty?
      screen.show_message(_INTL("This Pokémon has no available abilities."))
      next
    end

    ability_commands = {}
    ability_list.each do |ability_entry|
      ability_id = ability_entry[0]
      ability_index = ability_entry[1]
      ability_name = GameData::Ability.get(ability_id).name
      ability_name = "(H) " + ability_name if ability_index >= 2
      ability_commands[ability_index] = ability_name
    end

    current_index = screen.pokemon.ability_index
    default_index = ability_commands.keys.index(current_index) || 0
    selected_index = screen.show_menu(
      _INTL("Choose an ability."),
      ability_commands,
      default_index
    )
    next if selected_index.nil?

    selected_entry = ability_list.find { |entry| entry[1] == selected_index }
    next if !selected_entry
    next if !screen.visuals.denverplugin_show_ability_subpage(selected_entry[0])
    screen.refresh
  }
})
