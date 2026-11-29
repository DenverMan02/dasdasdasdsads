#===============================================================================
# Enhanced Summary UI - Essentials v22
#===============================================================================
# Extends the native UI::PokemonSummaryVisuals class instead of the old
# PokemonSummary_Scene class. The v22 summary layout, navigation and move
# handling remain native; EPUI only adds its own optional displays.
#===============================================================================

class UI::PokemonSummaryVisuals
  #-----------------------------------------------------------------------------
  # Additional purple Stats page. The source icon index is zero-based:
  # native Skills is 1, and this page uses the seventh icon (1 + 5 = 6).
  #-----------------------------------------------------------------------------
  PAGE_HANDLERS.add(:epui_stats, {
    :name        => proc { next _INTL("SKILLS") },
    :order       => 25,
    :icon_index  => 6,
    :should_show => proc { |pokemon|
      next $game_switches[Settings::ENHANCED_STATS_SWITCH]
    },
    :draw        => [
      :draw_common_page_contents,
      :draw_epui_stats_table,
      :draw_input_helpers
    ]
  })

  alias epui_v22_page_background_filename page_background_filename
  def page_background_filename
    return "bg_stats" if @page == :epui_stats
    epui_v22_page_background_filename
  end

  # The custom page_icons sheet has seven 28x32 cells per row and three
  # rows: inactive, active in one of the five original slots, and active in
  # an extra slot to the left. Draw each cell at the native 56x64 size.
  # The final visible tab is always anchored in slot 4; extra tabs extend
  # into slots -1, -2, etc. without shrinking.
  alias epui_v22_draw_page_icons draw_page_icons
  def draw_page_icons
    pages = all_pages
    return epui_v22_draw_page_icons if @new_move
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

  def draw_epui_stats_table
    # Follow the native Skills order, then append HP as the sixth row.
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
      y = Settings::EPUI_ENHANCED_STATS_FIRST_ROW_Y +
          (i * Settings::EPUI_ENHANCED_STATS_ROW_SPACING)
      draw_text(stat_data.name_semi_brief,
                Settings::EPUI_ENHANCED_STATS_LABEL_X, y,
                theme: nature_themes[stat_id])
      draw_text(@pokemon.ev[stat_id], Settings::EPUI_ENHANCED_STATS_EV_X, y,
                align: :right, theme: :black)
      draw_text(@pokemon.iv[stat_id], Settings::EPUI_ENHANCED_STATS_IV_X, y,
                align: :right, theme: :black)
    end
  end

  #-----------------------------------------------------------------------------
  # Shiny leaf/crown display.
  #-----------------------------------------------------------------------------
  alias epui_v22_draw_common_page_contents draw_common_page_contents
  def draw_common_page_contents
    epui_v22_draw_common_page_contents
    if Settings::SUMMARY_SHINY_LEAF
      pbDisplayShinyLeaf(@pokemon, @sprites[:overlay].bitmap, 182, 124)
    end
    draw_epui_configurable_page_elements
  end

  # This is called on the standard pages and explicitly from Egg Memo,
  # whose native page handler does not call draw_common_page_contents.
  def draw_epui_configurable_page_elements
    if Settings::SUMMARY_HAPPINESS_METER &&
       @page == Settings::EPUI_SUMMARY_HAPPINESS_PAGE
      x, y = Settings::EPUI_SUMMARY_HAPPINESS_POSITION
      pbDisplayHappiness(@pokemon, @sprites[:overlay].bitmap, x, y)
    end
    if Settings::SUMMARY_IV_RATINGS &&
       @page == Settings::EPUI_SUMMARY_IV_PAGE
      pbDisplayIVRatings(@pokemon, @sprites[:overlay].bitmap,
                         0, 0, false, Settings::EPUI_SUMMARY_IV_POSITIONS)
    end
  end

  alias epui_v22_draw_egg_memo draw_egg_memo
  def draw_egg_memo
    epui_v22_draw_egg_memo
    draw_epui_configurable_page_elements
  end

  #-----------------------------------------------------------------------------
  # HP number position. Its page and offsets are configured in Settings.
  #-----------------------------------------------------------------------------
  alias epui_v22_draw_hp_numbers draw_hp_numbers
  def draw_hp_numbers
    if @page == Settings::EPUI_SUMMARY_HP_NUMBER_PAGE &&
       Settings::SUMMARY_IV_RATINGS
      hp_text = sprintf("%d/%d", @pokemon.hp, @pokemon.totalhp)
      hp_text_x = 182 + Settings::EPUI_SUMMARY_HP_NUMBER_HORIZONTAL_OFFSET
      hp_text_y = 366 + Settings::EPUI_SUMMARY_HP_NUMBER_VERTICAL_OFFSET
      draw_number_from_image(@bitmaps[:numbers], hp_text,
                             hp_text_x, hp_text_y, align: :right)
    else
      epui_v22_draw_hp_numbers
    end
  end

  #-----------------------------------------------------------------------------
  # Legacy Data screen overlay.
  #-----------------------------------------------------------------------------
  alias epui_v22_initialize_sprites initialize_sprites
  def initialize_sprites
    epui_v22_initialize_sprites
    @sprites[:legacy_overlay] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    @sprites[:legacy_overlay].z = 1500
    @sprites[:legacy_overlay].visible = false
    pbSetSystemFont(@sprites[:legacy_overlay].bitmap)
    @sprites[:legacy_icon] = PokemonIconSprite.new(@pokemon, @viewport)
    @sprites[:legacy_icon].setOffset(PictureOrigin::CENTER)
    @sprites[:legacy_icon].z = 1501
    @sprites[:legacy_icon].visible = false
  end

  def show_legacy_data
    return if !Settings::SUMMARY_LEGACY_DATA
    return if !@pokemon
    legacy_overlay = @sprites[:legacy_overlay]
    legacy_icon = @sprites[:legacy_icon]
    legacy_overlay.bitmap.clear
    legacy_overlay.visible = true
    legacy_icon.pokemon = @pokemon
    legacy_icon.x = 64
    legacy_icon.y = 126
    legacy_icon.visible = true
    index = 0
    needs_refresh = true
    loop do
      Graphics.update
      Input.update
      update_visuals
      break if Input.trigger?(Input::BACK)
      if Input.trigger?(Input::UP) && index > 0
        index -= 1
        pbPlayCursorSE
        needs_refresh = true
      elsif Input.trigger?(Input::DOWN) && index < 2
        index += 1
        pbPlayCursorSE
        needs_refresh = true
      end
      if needs_refresh
        draw_legacy_data_page(index)
        needs_refresh = false
      end
    end
    legacy_overlay.bitmap.clear
    legacy_overlay.visible = false
    legacy_icon.visible = false
  end

  def legacy_data_menu_available?
    return [:memo, :egg_memo].include?(@page)
  end

  def draw_legacy_data_page(index)
    data = @pokemon.legacy_data
    base = Color.new(64, 64, 64)
    shadow = Color.new(176, 176, 176)
    base2 = Color.new(248, 248, 248)
    shadow2 = Color.new(64, 64, 64)
    path = Settings::POKEMON_UI_GRAPHICS_PATH
    ypos = 62
    case index
    when 0
      name = _INTL("General")
      hours = data[:party_time].to_i / 60 / 60
      minutes = data[:party_time].to_i / 60 % 60
      entries = [
        [_INTL("Total time in party:"), "#{hours} hrs #{minutes} min"],
        [_INTL("Items consumed:"), data[:item_count]],
        [_INTL("Moves learned:"), data[:move_count]],
        [_INTL("Eggs produced:"), data[:egg_count]],
        [_INTL("Number of times traded:"), data[:trade_count]]
      ]
    when 1
      name = _INTL("Battle History")
      entries = [
        [_INTL("Opponents defeated:"), data[:defeated_count]],
        [_INTL("Number of times fainted:"), data[:fainted_count]],
        [_INTL("Supereffective hits dealt:"), data[:supereff_count]],
        [_INTL("Critical hits dealt:"), data[:critical_count]],
        [_INTL("Total number of retreats:"), data[:retreat_count]]
      ]
    else
      name = _INTL("Team History")
      entries = [
        [_INTL("Trainer battle victories:"), data[:trainer_count]],
        [_INTL("Gym Leader battle victories:"), data[:leader_count]],
        [_INTL("Wild legendary battle victories:"), data[:legend_count]],
        [_INTL("Total Hall of Fame inductions:"), data[:champion_count]],
        [_INTL("Total draws or losses:"), data[:loss_count]]
      ]
    end
    textpos = [
      [_INTL("{1}'S LEGACY", @pokemon.name.upcase),
       295, ypos + 38, :center, base2, shadow2],
      [name, Graphics.width / 2, ypos + 90, :center, base, shadow]
    ]
    entries.each_with_index do |entry, i|
      text_y = ypos + 134 + (i * 32)
      textpos.push([entry[0], 38, text_y, :left, base, shadow])
      textpos.push([_INTL("{1}", entry[1]), Graphics.width - 38,
                    text_y, :right, base, shadow])
    end
    imagepos = [[path + "bg_legacy", 0, ypos]]
    imagepos.push([path + "arrows_legacy", 118, ypos + 84, 0, 0, 32, 32]) if index > 0
    imagepos.push([path + "arrows_legacy", 362, ypos + 84, 32, 0, 32, 32]) if index < 2
    bitmap = @sprites[:legacy_overlay].bitmap
    bitmap.clear
    pbDrawImagePositions(bitmap, imagepos)
    pbDrawTextPositions(bitmap, textpos)
  end
end

#===============================================================================
# Add the Legacy Data option to the native v22 summary interaction menu.
#===============================================================================
class UI::PokemonSummary
  ACTIONS.add(:view_legacy_data, {
    :effect => proc { |screen| screen.visuals.show_legacy_data }
  })
end

MenuHandlers.add(:summary_screen_interact, :view_legacy_data, {
  "name"      => _INTL("View Legacy"),
  "order"     => 60,
  "condition" => proc { |screen|
    next Settings::SUMMARY_LEGACY_DATA && screen.visuals.legacy_data_menu_available?
  },
  "action"    => :view_legacy_data
})
