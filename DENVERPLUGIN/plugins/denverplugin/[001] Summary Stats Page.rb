#===============================================================================
# denverplugin - Summary Stats Page
#===============================================================================
# Adds a separate STATS page to the native Essentials v22 Pokémon Summary.
# This is independent of Enhanced Pokémon UI.
#===============================================================================

class UI::PokemonSummaryVisuals
  DENVERPLUGIN_STATS_STAT_IDS = [
    :ATTACK, :DEFENSE, :SPECIAL_ATTACK,
    :SPECIAL_DEFENSE, :SPEED, :HP
  ]

  #-----------------------------------------------------------------------------
  # Additional Stats page.
  #-----------------------------------------------------------------------------
  PAGE_HANDLERS.add(:denverplugin_stats, {
    :name        => proc { next _INTL("EVS") },
    :order       => 25,
    :icon_index  => 6,
    :should_show => proc { |pokemon|
      next $game_switches[Settings::DENVERPLUGIN_STATS_SWITCH]
    },
    :draw        => [
      :draw_common_page_contents,
      :draw_denverplugin_stats_table,
      :draw_input_helpers
    ]
  })

  alias denverplugin_page_background_filename page_background_filename
  def page_background_filename
    return "bg_stats" if @page == :denverplugin_stats
    denverplugin_page_background_filename
  end

  # The custom page_icons sheet has seven 28x32 cells per row and three
  # rows: inactive, active in one of the five original slots, and active in
  # an extra slot to the left. Draw each cell at the native 56x64 size.
  # The final visible tab is always anchored in slot 4; extra tabs extend
  # into slots -1, -2, etc. without shrinking.
  alias denverplugin_draw_page_icons draw_page_icons
  def draw_page_icons
    pages = all_pages
    return denverplugin_draw_page_icons if @new_move
    source_width  = 28
    source_height = 32
    display_width  = 56
    display_height = 64
    start_x = 226 + ((5 - pages.length) * display_width)
    start_y = 2
    overlay = @sprites[:overlay].bitmap
    pages.each_with_index do |this_page, i|
      source_index = PAGE_HANDLERS[this_page][:icon_index]
      next if source_index.nil?
      slot_index = i + 5 - pages.length
      source_row = 0
      if @page == this_page
        source_row = (slot_index < 0) ? 2 : 1
      end
      source = Rect.new(source_index * source_width,
                        source_row * source_height,
                        source_width, source_height)
      destination = Rect.new(start_x + (i * display_width), start_y,
                             display_width, display_height)
      overlay.stretch_blt(destination, @bitmaps[:page_icons].bitmap, source)
    end
  end

  #-----------------------------------------------------------------------------
  # Interactive EV/EVP table.
  #-----------------------------------------------------------------------------
  def draw_denverplugin_stats_table
    selected_stat = @denverplugin_selected_stat
    if selected_stat
      row_index = DENVERPLUGIN_STATS_STAT_IDS.index(selected_stat)
      if row_index
        selected_y = Settings::DENVERPLUGIN_STATS_FIRST_ROW_Y +
                     (row_index * Settings::DENVERPLUGIN_STATS_ROW_SPACING)
        highlight = Color.new(112, 56, 160, 112)
        @sprites[:overlay].bitmap.fill_rect(
          Rect.new(Settings::DENVERPLUGIN_STATS_LABEL_X - 8,
                   selected_y + Settings::DENVERPLUGIN_STATS_SELECTOR_Y_OFFSET,
                   Settings::DENVERPLUGIN_STATS_SELECTOR_WIDTH, 30),
          highlight
        )
      end
    end

    DENVERPLUGIN_STATS_STAT_IDS.each_with_index do |stat_id, i|
      stat_data = GameData::Stat.get(stat_id)
      y = Settings::DENVERPLUGIN_STATS_FIRST_ROW_Y +
          (i * Settings::DENVERPLUGIN_STATS_ROW_SPACING)
      stat_theme = :white
      if !@pokemon.shadowPokemon? || @pokemon.heartStage <= 3
        @pokemon.nature_for_stats.stat_changes.each do |change|
          next if change[0] != stat_id
          stat_theme = (change[1] > 0) ? :raised_stat : :lowered_stat
        end
      end
      draw_text(stat_data.name_semi_brief,
                Settings::DENVERPLUGIN_STATS_LABEL_X, y,
                theme: stat_theme)
      draw_text(@pokemon.ev[stat_id],
                Settings::DENVERPLUGIN_STATS_EV_X, y,
                align: :right, theme: :black)
      draw_text(@pokemon.evp[stat_id],
                Settings::DENVERPLUGIN_STATS_EVP_X, y,
                align: :right, theme: :black)
    end

    # Seventh row: applied EV total.
    total_y = Settings::DENVERPLUGIN_STATS_FIRST_ROW_Y +
              (DENVERPLUGIN_STATS_STAT_IDS.length * Settings::DENVERPLUGIN_STATS_ROW_SPACING)
    draw_text(_INTL("Total EVs"),
              Settings::DENVERPLUGIN_STATS_LABEL_X, total_y,
              theme: :white)
    draw_text(@pokemon.denverplugin_total_evs,
              Settings::DENVERPLUGIN_STATS_EV_X, total_y,
              align: :right, theme: :black)
  end

  #-----------------------------------------------------------------------------
  # Stats page controls.
  #
  # With no stat selected, Left/Right retain normal page navigation. Up/Down
  # selects a stat. With a stat selected, Left moves one applied EV back into
  # that stat's EVP pool and Right converts one EVP into an applied EV.
  # Use clears the selection. L/R switch Pokémon while on this page.
  #-----------------------------------------------------------------------------
  alias denverplugin_native_update_input update_input
  def update_input
    return denverplugin_native_update_input if @page != :denverplugin_stats || @mode == :in_battle
    if Input.repeat?(Input::UP)
      if @denverplugin_selected_stat.nil?
        @denverplugin_selected_stat = :HP
      else
        index = DENVERPLUGIN_STATS_STAT_IDS.index(@denverplugin_selected_stat) || 0
        @denverplugin_selected_stat = DENVERPLUGIN_STATS_STAT_IDS[
          (index - 1) % DENVERPLUGIN_STATS_STAT_IDS.length
        ]
      end
      pbPlayCursorSE
      refresh
      return nil
    elsif Input.repeat?(Input::DOWN)
      if @denverplugin_selected_stat.nil?
        @denverplugin_selected_stat = :ATTACK
      else
        index = DENVERPLUGIN_STATS_STAT_IDS.index(@denverplugin_selected_stat) || 0
        @denverplugin_selected_stat = DENVERPLUGIN_STATS_STAT_IDS[
          (index + 1) % DENVERPLUGIN_STATS_STAT_IDS.length
        ]
      end
      pbPlayCursorSE
      refresh
      return nil
    end

    if Input.repeat?(Input::LEFT)
      if @denverplugin_selected_stat
        if denverplugin_adjust_stat_evs(@denverplugin_selected_stat, -1)
          pbPlayCursorSE
          refresh
        end
      else
        go_to_previous_page
      end
      return nil
    elsif Input.repeat?(Input::RIGHT)
      if @denverplugin_selected_stat
        if denverplugin_adjust_stat_evs(@denverplugin_selected_stat, 1)
          pbPlayCursorSE
          refresh
        end
      else
        go_to_next_page
      end
      return nil
    end

    # PageUp/PageDown (QUICK_UP/QUICK_DOWN) continue to let the player change
    # Pokémon while the directional pad is used for the stat list and EV editing.
    if Input.trigger?(Input::QUICK_UP)
      return :go_to_previous_pokemon
    elsif Input.trigger?(Input::QUICK_DOWN)
      return :go_to_next_pokemon
    end

    if Input.trigger?(Input::USE)
      if @denverplugin_selected_stat
        @denverplugin_selected_stat = nil
        pbPlayCancelSE
        refresh
        return nil
      end
      return update_interaction(Input::USE)
    elsif Input.trigger?(Input::BACK)
      if @denverplugin_selected_stat
        @denverplugin_selected_stat = nil
        pbPlayCancelSE
        refresh
        return nil
      end
      return update_interaction(Input::BACK)
    elsif Input.trigger?(Input::ACTION)
      return update_interaction(Input::ACTION)
    end
    return nil
  end

  def denverplugin_adjust_stat_evs(stat_id, direction)
    if direction > 0
      # Convert one unspent EVP into an applied EV.
      return false if @pokemon.evp[stat_id] <= 0
      return false if @pokemon.ev[stat_id] >= Pokemon::EV_STAT_LIMIT
      return false if @pokemon.denverplugin_total_evs >= Pokemon::EV_LIMIT
      @pokemon.evp[stat_id] -= 1
      @pokemon.ev[stat_id] += 1
    else
      # Convert one applied EV back into an unspent EVP.
      return false if @pokemon.ev[stat_id] <= 0
      @pokemon.ev[stat_id] -= 1
      @pokemon.evp[stat_id] += 1
    end
    @pokemon.calc_stats
    return true
  end

  # Reset the selection when the player changes Pokémon.
  alias denverplugin_native_set_party_index set_party_index
  def set_party_index(new_index)
    @denverplugin_selected_stat = nil
    denverplugin_native_set_party_index(new_index)
  end
end
