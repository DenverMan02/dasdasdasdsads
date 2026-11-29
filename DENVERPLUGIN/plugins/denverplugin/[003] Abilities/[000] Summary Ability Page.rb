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

  # The temporary ability view keeps the Skills page's title and icon, but
  # switches to the Ability artwork for its page background.
  alias denverplugin_ability_native_page_background_filename page_background_filename
  def page_background_filename
    if @page == :skills && @denverplugin_ability_subpage
      return "bg_ability" if pbResolveBitmap(graphics_folder + "bg_ability")
      return "bg_skills"
    end
    denverplugin_ability_native_page_background_filename
  end

  # The temporary ability view replaces only the Skills-page content.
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

  # Enhanced Pokémon UI normally draws IV stars on the Skills page. The
  # ability preview reuses that page but replaces its contents, so suppress
  # only the IV-rating overlay while the preview is active.
  if method_defined?(:epui_summary_iv_ratings_enabled?)
    alias denverplugin_ability_native_epui_summary_iv_ratings_enabled? epui_summary_iv_ratings_enabled?
    def epui_summary_iv_ratings_enabled?
      return false if @denverplugin_ability_subpage
      denverplugin_ability_native_epui_summary_iv_ratings_enabled?
    end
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
# Summary interaction: display the Pokémon's currently assigned ability,
# then preview it without changing the Pokémon's actual ability.
#-----------------------------------------------------------------------------

UI::PokemonSummary::ACTIONS.add(:denverplugin_choose_ability_preview, {
  :effect => proc { |screen|
    # Essentials has one currently assigned ability per Pokémon. Use that
    # value, rather than getAbilityList (which lists the species' possibilities).
    current_ability = screen.pokemon.ability
    next if !current_ability

    # show_choice displays only the right-side command window, with no
    # left-hand speech-box prompt. Back returns -1 for an Array of options.
    ability_options = [current_ability.name]
    selected_index = screen.show_choice(ability_options, 0)
    next if selected_index.nil? || selected_index < 0
    next if selected_index >= ability_options.length

    next if !screen.visuals.denverplugin_show_ability_subpage(current_ability.id)
    screen.refresh
  }
})
