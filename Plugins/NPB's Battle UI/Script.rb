#===============================================================================
# Graphical Plugin Port for Pokémon Essentials v22
# Version 1.3
#
# Ported from the supplied pre-v22 plugin snippet and updated to use the
# project's battle UI graphics:
#   Graphics/UI/Battle/overlay_message
#   Graphics/UI/Battle/overlay_command
#   Graphics/UI/Battle/overlay_fight (used by Essentials v22 already)
#
# Preserved features:
# - Battle message text: black base with gray shadow.
# - Battle menu default text: black base with semi-transparent gray shadow.
# - Move names do not sample their color from the move-button graphic.
# - Shiny icon positioning on both battler data boxes.
# - 24-pixel status icon rows (requires a matching 24-pixel status sheet, WHY DID WE DO THIS).
# - Trainer Card text, play time/date, and badge layout.
#
# Added UI backgrounds:
# - Replaces the standard battle message frame with overlay_message.
# - Adds overlay_command behind the Fight/Pokémon/Bag/Run command menu.
# - Leaves the stock v22 overlay_fight background on the move-selection menu.
#===============================================================================

module DeltaGraphicalPortV22
  module_function

  # Replace an existing constant without leaving the old value in place.
  def replace_constant(klass, name, value)
    klass.send(:remove_const, name) if klass.const_defined?(name, false)
    klass.const_set(name, value)
  end
end

#-------------------------------------------------------------------------------
# Battle message and move-name colours.
# Use one shared pair so messages such as "You ran away!" render with exactly
# the same base and shadow colours as move names such as "Flamethrower" and
# "Thunderbolt" in the Fight menu. In v22, the message display function also
# prepends a text-colour tag based on the message windowskin. That tag overrides
# Window_AdvancedTextPokemon#baseColor, so v1.2's constant change alone was not
# enough. v1.3 overrides that generated tag for the marked battle message window.
#-------------------------------------------------------------------------------
shared_battle_text_theme = [Color.new(0, 0, 0), Color.new(160, 160, 168, 50)]
DeltaGraphicalPortV22.replace_constant(
  Battle::Visuals, :MESSAGE_BASE_COLOR, shared_battle_text_theme[0]
)
DeltaGraphicalPortV22.replace_constant(
  Battle::Visuals, :MESSAGE_SHADOW_COLOR, shared_battle_text_theme[1]
)

#-------------------------------------------------------------------------------
# Battle menu colours.
# v22 uses TEXT_COLOR_THEMES instead of TEXT_BASE_COLOR/TEXT_SHADOW_COLOR.
# Update the default theme used by the base menu and its menu subclasses.
# The Fight Menu's move-name overlay also uses this default theme when
# BATTLE_MOVE_NAME_COLOR_FROM_GRAPHIC is false (as configured below).
#-------------------------------------------------------------------------------
menu_default_theme = shared_battle_text_theme

menu_base_themes = Battle::Visuals::MenuBase::TEXT_COLOR_THEMES.dup
menu_base_themes[:default] = menu_default_theme
DeltaGraphicalPortV22.replace_constant(
  Battle::Visuals::MenuBase, :TEXT_COLOR_THEMES, menu_base_themes
)

# These classes define their own theme hashes, so update their default entries
# while preserving their other themes (e.g. PP colours in the Fight Menu).
[Battle::Visuals::FightMenu, Battle::Visuals::TargetMenu].each do |menu_class|
  themes = menu_class.const_get(:TEXT_COLOR_THEMES, false).dup
  themes[:default] = menu_default_theme
  DeltaGraphicalPortV22.replace_constant(menu_class, :TEXT_COLOR_THEMES, themes)
end

# Old GET_MOVE_TEXT_COLOR_FROM_MOVE_BUTTON = false setting.
# v22 reads this setting when drawing move names onto the move buttons.
DeltaGraphicalPortV22.replace_constant(
  Settings, :BATTLE_MOVE_NAME_COLOR_FROM_GRAPHIC, false
)

#-------------------------------------------------------------------------------
# Replace the standard battle message window frame with overlay_message.
#
# Essentials v22 creates "messageBox" as a Window_AdvancedTextPokemon frame in
# Battle::Visuals#pbInitSprites. The separate "messageWindow" remains in place
# for drawing text; only its decorative frame is replaced here.
#-------------------------------------------------------------------------------
class Battle::Visuals
  unless method_defined?(:delta_graphical_port_original_pbInitSprites)
    alias_method :delta_graphical_port_original_pbInitSprites, :pbInitSprites
  end

  def pbInitSprites
    delta_graphical_port_original_pbInitSprites

    # Mark the actual text window used by Battle::Visuals. Essentials v22's
    # pbMessageDisplay_SetDefaultProperties normally chooses text colours from
    # the windowskin and prepends those colours as a formatting tag. The marker
    # lets the wrapper below override that tag for battle messages only.
    message_window = @sprites["messageWindow"]
    if message_window
      message_window.instance_variable_set(:@delta_graphical_port_battle_message, true)
      move_name_theme = Battle::Visuals::FightMenu::TEXT_COLOR_THEMES[:default]
      message_window.baseColor = move_name_theme[0]
      message_window.shadowColor = move_name_theme[1]
    end

    # Dispose of the original speech-frame window and replace it with an image
    # sprite using the same sprite key. pbShowWindow will continue to control
    # its visibility without needing any other changes to Essentials.
    old_message_box = @sprites.delete("messageBox")
    old_message_box.dispose if old_message_box && !old_message_box.disposed?

    message_box = pbAddSprite(
      "messageBox", 0, Graphics.height - 96,
      "Graphics/UI/Battle/overlay_message", @viewport
    )
    message_box.z = 10_195

    # pbInitSprites called pbShowWindow before the replacement was created.
    # Call it again so the new image has the correct initial visibility.
    pbShowWindow(MESSAGE_BOX)
  end
end

#-------------------------------------------------------------------------------
# Make battle message text use the exact Fight-menu move-name theme.
#
# Essentials v22's pbMessageDisplay_SetDefaultProperties builds a colour tag
# from the message windowskin and pbMessageDisplay prepends that tag to every
# message. This happens even if msg_window.baseColor/shadowColor were already
# set to the desired colours. Wrap the original method and replace only that
# generated tag when the message window belongs to Battle::Visuals.
#-------------------------------------------------------------------------------
class Object
  unless private_method_defined?(:delta_graphical_port_original_set_message_properties)
    alias_method :delta_graphical_port_original_set_message_properties,
                 :pbMessageDisplay_SetDefaultProperties
  end

  def pbMessageDisplay_SetDefaultProperties(msg_window, text, control_params)
    delta_graphical_port_original_set_message_properties(msg_window, text, control_params)
    return if !msg_window || !msg_window.instance_variable_get(:@delta_graphical_port_battle_message)

    move_name_theme = Battle::Visuals::FightMenu::TEXT_COLOR_THEMES[:default]
    control_params[:color_tag] = shadowc3tag(move_name_theme[0], move_name_theme[1])
  end

  private :pbMessageDisplay_SetDefaultProperties
end

#-------------------------------------------------------------------------------
# Add the command-menu background.
# The Fight Menu already uses overlay_fight in its own initialize_background
# method. This gives the Fight/Pokémon/Bag/Run menu the equivalent background.
#-------------------------------------------------------------------------------
class Battle::Visuals::CommandMenu
  def initialize_sprites
    # Draw this first so it sits behind the party icons and command overlay.
    add_icon_sprite(:bg, 0, 0, graphics_folder + "overlay_command")
    record_values(:bg)
    initialize_overlay
  end
end

#-------------------------------------------------------------------------------
# Battle Pokémon data box.
#-------------------------------------------------------------------------------
class Battle::Visuals::PokemonDataBox
  # The supplied plugin uses a 24-pixel status icon sheet.
  # Change this to 16 if Graphics/UI/Battle/statuses uses the stock v22 layout.
  # DeltaGraphicalPortV22.replace_constant(self, :STATUS_ICON_HEIGHT, 16)

  # v22 replaced @spriteBaseX with @draw_offset_x and changed opposes?(0) to
  # opposes?. The old offsets are retained relative to the new side padding.
  def draw_shiny_icon
    return if !@battler.shiny?
    shiny_x = (@battler.opposes?) ? 206 : -6   # Foe's/player's
    pbDrawImagePositions(self.bitmap, [["Graphics/UI/shiny", @draw_offset_x + shiny_x, 44]])
  end
end

#-------------------------------------------------------------------------------
# Trainer Card.
# v22's UI::TrainerCardVisuals replaces PokemonTrainerCard_Scene.
# Keep the supplied plugin's white text, positions, date style and badge layout.
#-------------------------------------------------------------------------------
class UI::TrainerCardVisuals
  trainer_card_themes = const_get(:TEXT_COLOR_THEMES, false).dup
  trainer_card_themes[:ported_white] = [Color.new(255, 255, 255), Color.new(160, 160, 160)]
  DeltaGraphicalPortV22.replace_constant(self, :TEXT_COLOR_THEMES, trainer_card_themes)

  def draw_ID
    draw_text(_INTL("Name"), 34, 70, theme: :ported_white)
    draw_text($player.name, 302, 70, align: :right, theme: :ported_white)
    draw_text(_INTL("ID No."), 332, 70, theme: :ported_white)
    draw_text(sprintf("%05d", $player.public_ID), 468, 70, align: :right, theme: :ported_white)
  end

  def draw_stats
    total_sec = $stats.play_time.to_i
    hour = total_sec / 60 / 60
    min = total_sec / 60 % 60
    time_text = (hour > 0) ? _INTL("{1}h {2}m", hour, min) : _INTL("{1}m", min)
    $PokemonGlobal.startTime = pbGetTimeNow if !$PokemonGlobal.startTime
    start_time_text = _INTL("{1} {2}, {3}",
                            pbGetAbbrevMonthName($PokemonGlobal.startTime.mon),
                            $PokemonGlobal.startTime.day,
                            $PokemonGlobal.startTime.year)

    draw_text(_INTL("Money"), 34, 118, theme: :ported_white)
    draw_text(_INTL("${1}", $player.money.to_s_formatted), 302, 118,
              align: :right, theme: :ported_white)
    draw_text(_INTL("Pokédex"), 34, 166, theme: :ported_white)
    draw_text(sprintf("%d/%d", $player.pokedex.owned_count, $player.pokedex.seen_count),
              302, 166, align: :right, theme: :ported_white)
    draw_text(_INTL("Time"), 34, 214, theme: :ported_white)
    draw_text(time_text, 302, 214, align: :right, theme: :ported_white)
    draw_text(_INTL("Started"), 34, 262, theme: :ported_white)
    draw_text(start_time_text, 302, 262, align: :right, theme: :ported_white)
  end

  def draw_badges
    x = 72
    region = pbGetCurrentRegion(0)
    8.times do |i|
      if $player.badges[i + (region * 8)]
        draw_image(graphics_folder + "icon_badges", x, 310,
                   i * 32, region * 32, 32, 32)
      end
      x += 48
    end
  end
end
