#===============================================================================
# denverplugin - Summary Stats Page
#===============================================================================
# Adds a separate STATS page to the native Essentials v22 Pokémon Summary.
# This is independent of Enhanced Pokémon UI.
#===============================================================================

class UI::PokemonSummaryVisuals
  DENVERPLUGIN_STATS_STAT_IDS = [
    :HP, :ATTACK, :DEFENSE,
    :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED
  ]

  #-----------------------------------------------------------------------------
  # Additional EVS page.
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
        highlight_x = Settings::DENVERPLUGIN_STATS_LABEL_X - 8
        highlight_y = selected_y + Settings::DENVERPLUGIN_STATS_SELECTOR_Y_OFFSET
        highlight_width = Settings::DENVERPLUGIN_STATS_SELECTOR_WIDTH
        highlight_height = 30
        # Draw the highlight in two overlapping bars, leaving a transparent
        # 2x2 pixel cutout at each corner to match the stat-block shape.
        @sprites[:overlay].bitmap.fill_rect(
          Rect.new(highlight_x + 2, highlight_y,
                   highlight_width - 4, highlight_height),
          highlight
        )
        @sprites[:overlay].bitmap.fill_rect(
          Rect.new(highlight_x, highlight_y + 2,
                   highlight_width, highlight_height - 4),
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

    # Eighth row: the Pokémon's independently stored Hidden Power type.
    # Leave extra vertical room for the full-size type icon.
    hidden_power_y = total_y + Settings::DENVERPLUGIN_STATS_ROW_SPACING +
                     Settings::DENVERPLUGIN_STATS_HIDDEN_POWER_Y_OFFSET
    draw_text(_INTL("Hidden Power"),
              Settings::DENVERPLUGIN_STATS_LABEL_X, hidden_power_y,
              theme: :white)
    hidden_power_data = GameData::Type.get(@pokemon.hidden_power_type)
    hidden_power_icon_y = hidden_power_y +
                         Settings::DENVERPLUGIN_STATS_HIDDEN_POWER_ICON_Y_OFFSET
    draw_image(@bitmaps[:types], Settings::DENVERPLUGIN_STATS_HIDDEN_POWER_ICON_X,
               hidden_power_icon_y, 0,
               hidden_power_data.icon_position * GameData::Type::ICON_SIZE[1],
               *GameData::Type::ICON_SIZE)
  end

  #-----------------------------------------------------------------------------
  # EVS page controls.
  #
  # Use enters/leaves EVP distribution mode. Outside that mode, native summary
  # controls (including Up/Down and page navigation) work normally. In
  # distribution mode, Up/Down chooses a stat, Left/Right adjusts one point,
  # and the shoulder buttons adjust up to ten points at a time.
  #-----------------------------------------------------------------------------
  alias denverplugin_native_update_input update_input
  def update_input
    return denverplugin_native_update_input if @page != :denverplugin_stats || @mode == :in_battle

    unless @denverplugin_distribution_mode
      # Confirm enters distribution mode instead of opening the native
      # "give item / change nickname" interaction menu.
      if Input.trigger?(Input::USE)
        @denverplugin_distribution_mode = true
        @denverplugin_selected_stat = :ATTACK
        pbPlayCursorSE
        refresh
        return nil
      end
      # Keep all other controls on their normal Summary-screen behavior.
      return denverplugin_native_update_input
    end

    # In distribution mode, Up/Down moves the highlighted stat row.
    if Input.repeat?(Input::UP)
      index = DENVERPLUGIN_STATS_STAT_IDS.index(@denverplugin_selected_stat) || 0
      @denverplugin_selected_stat = DENVERPLUGIN_STATS_STAT_IDS[
        (index - 1) % DENVERPLUGIN_STATS_STAT_IDS.length
      ]
      pbPlayCursorSE
      refresh
      return nil
    elsif Input.repeat?(Input::DOWN)
      index = DENVERPLUGIN_STATS_STAT_IDS.index(@denverplugin_selected_stat) || 0
      @denverplugin_selected_stat = DENVERPLUGIN_STATS_STAT_IDS[
        (index + 1) % DENVERPLUGIN_STATS_STAT_IDS.length
      ]
      pbPlayCursorSE
      refresh
      return nil
    end

    # Left/Right retain the fine-grained one-point adjustment.
    if Input.repeat?(Input::LEFT)
      if denverplugin_adjust_stat_evs(@denverplugin_selected_stat, -1)
        pbPlayCursorSE
        refresh
      end
      return nil
    elsif Input.repeat?(Input::RIGHT)
      if denverplugin_adjust_stat_evs(@denverplugin_selected_stat, 1)
        pbPlayCursorSE
        refresh
      end
      return nil
    end

    # QUICK_UP is the previous/left shoulder: undo up to 10 applied EVs.
    # QUICK_DOWN is the next/right shoulder: apply up to 10 available EVPs.
    if Input.trigger?(Input::QUICK_UP)
      if denverplugin_adjust_stat_evs(@denverplugin_selected_stat, -1, 10)
        pbPlayCursorSE
        refresh
      end
      return nil
    elsif Input.trigger?(Input::QUICK_DOWN)
      if denverplugin_adjust_stat_evs(@denverplugin_selected_stat, 1, 10)
        pbPlayCursorSE
        refresh
      end
      return nil
    end

    # Use or Back leaves distribution mode. Back a second time exits Summary.
    if Input.trigger?(Input::USE) || Input.trigger?(Input::BACK)
      @denverplugin_distribution_mode = false
      @denverplugin_selected_stat = nil
      pbPlayCancelSE
      refresh
      return nil
    end
    return nil
  end

  # Adjust a stat by up to the requested amount, respecting the shared
  # per-stat EV + EVP cap and the 510-point applied-EV cap.
  def denverplugin_adjust_stat_evs(stat_id, direction, requested_amount = 1)
    if direction > 0
      # Convert available EVPs into applied EVs.
      amount = [
        requested_amount,
        @pokemon.evp[stat_id],
        Pokemon::EV_STAT_LIMIT - @pokemon.ev[stat_id],
        Pokemon::EV_LIMIT - @pokemon.denverplugin_total_evs
      ].min
      return false if amount <= 0
      @pokemon.evp[stat_id] -= amount
      @pokemon.ev[stat_id] += amount
    else
      # Convert applied EVs back into the stat's EVP pool.
      amount = [requested_amount, @pokemon.ev[stat_id]].min
      return false if amount <= 0
      @pokemon.ev[stat_id] -= amount
      @pokemon.evp[stat_id] += amount
    end
    @pokemon.calc_stats
    return true
  end

  # Reset distribution mode and the selected row when changing Pokémon.
  alias denverplugin_native_set_party_index set_party_index
  def set_party_index(new_index)
    @denverplugin_distribution_mode = false
    @denverplugin_selected_stat = nil
    denverplugin_native_set_party_index(new_index)
  end
end
