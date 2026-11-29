#===============================================================================
# denverplugin - Summary Stats Page
#===============================================================================
# Adds a separate STATS page to the native Essentials v22 Pokémon Summary.
# This is independent of Enhanced Pokémon UI.
#===============================================================================

class UI::PokemonSummaryVisuals
  #-----------------------------------------------------------------------------
  # Additional Stats page.
  #-----------------------------------------------------------------------------
  PAGE_HANDLERS.add(:denverplugin_stats, {
    :name        => proc { next _INTL("STATS") },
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
  # Stats table.
  # The current layout is preserved during the extraction. The planned EV
  # editor redesign will replace this read-only EV/IV table separately.
  #-----------------------------------------------------------------------------
  def draw_denverplugin_stats_table
    stat_ids = [:ATTACK, :DEFENSE, :SPECIAL_ATTACK,
                :SPECIAL_DEFENSE, :SPEED, :HP]
    nature_themes = {}
    stat_ids.each { |id| nature_themes[id] = :white }
    if !@pokemon.shadowPokemon? || @pokemon.heartStage <= 3
      @pokemon.nature_for_stats.stat_changes.each do |change|
        nature_themes[change[0]] = (change[1] > 0) ? :raised_stat : :lowered_stat
      end
    end
    stat_ids.each_with_index do |stat_id, i|
      stat_data = GameData::Stat.get(stat_id)
      y = Settings::DENVERPLUGIN_STATS_FIRST_ROW_Y +
          (i * Settings::DENVERPLUGIN_STATS_ROW_SPACING)
      draw_text(stat_data.name_semi_brief,
                Settings::DENVERPLUGIN_STATS_LABEL_X, y,
                theme: nature_themes[stat_id])
      draw_text(@pokemon.ev[stat_id], Settings::DENVERPLUGIN_STATS_EV_X, y,
                align: :right, theme: :black)
      draw_text(@pokemon.iv[stat_id], Settings::DENVERPLUGIN_STATS_IV_X, y,
                align: :right, theme: :black)
    end
  end
end
