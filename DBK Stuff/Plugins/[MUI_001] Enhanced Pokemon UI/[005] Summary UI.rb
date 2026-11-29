#===============================================================================
# Enhanced Summary UI - Essentials v22
#===============================================================================
# Extends the native UI::PokemonSummaryVisuals class instead of the old
# PokemonSummary_Scene class. The v22 summary layout, navigation and move
# handling remain native; EPUI only adds its own optional displays.
#===============================================================================

class UI::PokemonSummaryVisuals
  #-----------------------------------------------------------------------------
  # Shiny leaf/crown display.
  #-----------------------------------------------------------------------------
  alias epui_v22_draw_common_page_contents draw_common_page_contents
  def draw_common_page_contents
    epui_v22_draw_common_page_contents
    return if !Settings::SUMMARY_SHINY_LEAF
    pbDisplayShinyLeaf(@pokemon, @sprites[:overlay].bitmap, 182, 124)
  end

  #-----------------------------------------------------------------------------
  # Happiness meter. Put the friendship hearts on the Memo page, in the
  # lower-left portrait panel, rather than beside the Info page's EXP bar.
  #-----------------------------------------------------------------------------
  alias epui_v22_draw_memo draw_memo
  def draw_memo
    epui_v22_draw_memo
    return if !Settings::SUMMARY_HAPPINESS_METER
    pbDisplayHappiness(@pokemon, @sprites[:overlay].bitmap, 40, 320)
  end

  #-----------------------------------------------------------------------------
  # HP number and rating on the Skills page.
  #-----------------------------------------------------------------------------
  alias epui_v22_draw_hp_numbers draw_hp_numbers
  def draw_hp_numbers
    if @page == :skills && Settings::SUMMARY_IV_RATINGS
      hp_text = sprintf("%d/%d", @pokemon.hp, @pokemon.totalhp)
      hp_text_x = 156
      hp_text_y = 366
      draw_number_from_image(@bitmaps[:numbers], hp_text,
                             hp_text_x, hp_text_y, align: :right)
      # Keep the HP star beside the moved number and vertically center it
      # against the number graphic. Other pages retain native positioning.
      star_x = hp_text_x + 8
      star_y = hp_text_y + [(@bitmaps[:numbers].height - 16) / 2, 0].max
      pbDisplayIVRatings(@pokemon, @sprites[:overlay].bitmap,
                         0, 0, false, { :HP => [star_x, star_y] })
    else
      epui_v22_draw_hp_numbers
    end
  end

  #-----------------------------------------------------------------------------
  # IV ratings and enhanced stats display.
  #-----------------------------------------------------------------------------
  alias epui_v22_draw_stats draw_stats
  def draw_stats
    if @epui_enhanced_stats
      draw_epui_enhanced_stats
    else
      epui_v22_draw_stats
      if Settings::SUMMARY_IV_RATINGS
        # Place the five non-HP IV stars beside their corresponding v22
        # Skills-page stat values. The stars sit a little higher to align
        # with the text rather than the bottom half of each row.
        iv_positions = {
          :ATTACK          => [480, 90],
          :DEFENSE         => [480, 122],
          :SPECIAL_ATTACK  => [480, 154],
          :SPECIAL_DEFENSE => [480, 186],
          :SPEED           => [480, 218]
        }
        pbDisplayIVRatings(@pokemon, @sprites[:overlay].bitmap,
                           0, 0, false, iv_positions)
      end
    end
  end

  alias epui_v22_draw_ability draw_ability
  def draw_ability
    return if @epui_enhanced_stats
    epui_v22_draw_ability
  end

  def draw_epui_enhanced_stats
    ev_total = 0
    iv_total = 0
    draw_text(_INTL("STAT"), 238, 72, theme: :white)
    draw_text(_INTL("VALUE"), 352, 72, align: :right, theme: :white)
    draw_text(_INTL("EV"), 420, 72, align: :right, theme: :white)
    draw_text(_INTL("IV"), 490, 72, align: :right, theme: :white)
    stat_index = 0
    GameData::Stat.each_main do |stat|
      ypos = 98 + (stat_index * 25)
      stat_theme = :white
      if !@pokemon.shadowPokemon? || @pokemon.heartStage <= 3
        @pokemon.nature_for_stats.stat_changes.each do |change|
          next if stat.id != change[0]
          stat_theme = (change[1] > 0) ? :raised_stat : :lowered_stat
        end
      end
      draw_text(stat.name_semi_brief, 238, ypos, theme: stat_theme)
      draw_text(@pokemon.stat(stat.id), 352, ypos, align: :right, theme: :black)
      draw_text(@pokemon.ev[stat.id], 420, ypos, align: :right, theme: :black)
      draw_text(@pokemon.iv[stat.id], 490, ypos, align: :right, theme: :black)
      ev_total += @pokemon.ev[stat.id]
      iv_total += @pokemon.iv[stat.id]
      stat_index += 1
    end
    draw_text(_INTL("EV Total: {1}/{2}", ev_total, Pokemon::EV_LIMIT),
              238, 258, theme: :white)
    draw_text(_INTL("IV Total: {1}", iv_total),
              490, 258, align: :right, theme: :white)
    draw_text(_INTL("EVs Remaining:"), 238, 290, theme: :white)
    draw_text(Pokemon::EV_LIMIT - ev_total, 490, 290,
              align: :right, theme: :black)
    hidden_power = pbHiddenPower(@pokemon)
    draw_text(_INTL("Hidden Power:"), 238, 322, theme: :white)
    type_number = GameData::Type.get(hidden_power[0]).icon_position
    draw_image(@bitmaps[:types], 350, 320,
               0, type_number * GameData::Type::ICON_SIZE[1],
               *GameData::Type::ICON_SIZE)
    draw_text(_INTL("Power: {1}", hidden_power[1]), 490, 326,
              align: :right, theme: :black)
  end

  # The old summary screen toggled this display from its Skills page action.
  # v22 uses ACTION for the same shortcut while the Skills page is open.
  alias epui_v22_update_interaction update_interaction
  def update_interaction(input)
    if input == Input::ACTION && @page == :skills && @mode != :in_battle &&
       $game_switches[Settings::ENHANCED_STATS_SWITCH]
      @epui_enhanced_stats = !@epui_enhanced_stats
      pbPlayDecisionSE
      refresh
      return nil
    end
    epui_v22_update_interaction(input)
  end

  alias epui_v22_draw_input_helpers draw_input_helpers
  def draw_input_helpers
    epui_v22_draw_input_helpers
    return if @page != :skills || @mode == :in_battle
    return if !$game_switches[Settings::ENHANCED_STATS_SWITCH]
    draw_input_icon(22, Graphics.height - 74,
                    Input::ACTION, _INTL("Enhanced Stats"),
                    theme: :white)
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
