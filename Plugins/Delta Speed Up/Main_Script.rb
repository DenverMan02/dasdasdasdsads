#===============================================================================
# Delta Speed Up - Pokémon Essentials v22 compatibility update
#
# This version fixes the Options menu API and preserves Essentials' own
# Input.update method. The speed-up toggle defaults to Q through a dedicated
# logical input ID registered in Essentials' input mapping table.
#===============================================================================

#-------------------------------------------------------------------------------
# Configuration
#-------------------------------------------------------------------------------
module Settings
  # Whether the Options menu shows the speed-up settings (true by default).
  SPEED_OPTIONS = true
end

SPEEDUP_STAGES = [1, 2, 4]

# Pokémon Essentials v22 does not define Input::Q. Keyboard letters are SDL
# key symbols, so give this feature its own unused logical input ID and map
# that ID to the Q key.
module Input
  DELTA_SPEEDUP = 44 unless const_defined?(:DELTA_SPEEDUP)
  DEFAULT_INPUT_MAPPINGS[DELTA_SPEEDUP] = [[:Q], []]
end

$GameSpeed = 0
$CanToggle = true
$RefreshEventsForTurbo = false

#-------------------------------------------------------------------------------
# Set $CanToggle depending on the saved setting
#-------------------------------------------------------------------------------
module Game
  class << self
    alias_method :delta_speedup_original_load, :load unless method_defined?(:delta_speedup_original_load)

    def load(save_data)
      delta_speedup_original_load(save_data)
      $CanToggle = ($PokemonSystem.only_speedup_battles == 0)
    end
  end
end

#-------------------------------------------------------------------------------
# Handle incrementing speed stages if $CanToggle allows it.
# IMPORTANT: Essentials v22 already has Input.update logic (axis refresh and
# screenshot handling), so this aliases and calls the original method first.
#-------------------------------------------------------------------------------
module Input
  class << self
    alias_method :delta_speedup_original_update, :update unless method_defined?(:delta_speedup_original_update)
  end

  def self.update
    delta_speedup_original_update
    if $CanToggle && trigger?(Input::DELTA_SPEEDUP)
      $GameSpeed += 1
      $GameSpeed = 0 if $GameSpeed >= SPEEDUP_STAGES.size
      if $PokemonSystem && $PokemonSystem.only_speedup_battles == 1
        $PokemonSystem.battle_speed = $GameSpeed
      end
      $RefreshEventsForTurbo = true
    end
  end
end

#-------------------------------------------------------------------------------
# Return System.uptime with a multiplier to create an alternative timeline
#-------------------------------------------------------------------------------
module System
  class << self
    alias_method :unscaled_uptime, :uptime unless method_defined?(:unscaled_uptime)
  end

  def self.uptime
    return SPEEDUP_STAGES[$GameSpeed] * unscaled_uptime
  end
end

#-------------------------------------------------------------------------------
# Event handlers for in-battle speed-up restrictions
#-------------------------------------------------------------------------------
EventHandlers.add(:on_start_battle, :start_speedup, proc {
  $CanToggle = false
  $GameSpeed = $PokemonSystem.battle_speed if $PokemonSystem.only_speedup_battles == 1
})

EventHandlers.add(:on_end_battle, :stop_speedup, proc {
  $GameSpeed = 0 if $PokemonSystem.only_speedup_battles == 1
  $CanToggle = true if $PokemonSystem.only_speedup_battles == 0
})

#-------------------------------------------------------------------------------
# Can only change speed in battle during command phase (prevents animation glitches)
#-------------------------------------------------------------------------------
class Battle
  alias_method :delta_speedup_original_pbCommandPhase, :pbCommandPhase unless method_defined?(:delta_speedup_original_pbCommandPhase)

  def pbCommandPhase
    $CanToggle = true
    delta_speedup_original_pbCommandPhase
    $CanToggle = false
  end
end

#-------------------------------------------------------------------------------
# Fix for consecutive battle soft-lock glitch
#
# Essentials v22 defines pbBattleOnStepTaken at top level in 247_Overworld.rb.
# Top-level methods are private instance methods of Object. The method is
# called with different receivers (including Game_Player and the top-level
# direction-change event handler), so alias and wrap it on Object itself.
# This preserves the current Essentials/plugin implementation instead of
# copying its encounter logic into this plugin.
#-------------------------------------------------------------------------------
class Object
  unless private_method_defined?(:delta_speedup_original_pbBattleOnStepTaken)
    alias_method :delta_speedup_original_pbBattleOnStepTaken, :pbBattleOnStepTaken
  end

  def pbBattleOnStepTaken(repel_active)
    return if $game_temp && $game_temp.in_battle
    delta_speedup_original_pbBattleOnStepTaken(repel_active)
  end
  private :pbBattleOnStepTaken
end

class Game_Event < Game_Character
  def pbGetInterpreter
    return @interpreter
  end

  def pbResetInterpreterWaitCount
    @interpreter.pbRefreshWaitCount if @interpreter && @trigger == 4
  end
end

class Interpreter
  def pbRefreshWaitCount
    @wait_count = 0
    @wait_start = System.uptime
  end
end

class Window_AdvancedTextPokemon < SpriteWindow_Base
  def pbResetWaitCounter
    @wait_timer_start = nil
    @waitcount = 0
    @display_last_updated = nil
  end
end

$CurrentMsgWindow = nil

def pbMessage(message, commands = nil, cmdIfCancel = 0, skin = nil, defaultCmd = 0, &block)
  ret = 0
  msgwindow = pbCreateMessageWindow(nil, skin)
  $CurrentMsgWindow = msgwindow

  if commands
    ret = pbMessageDisplay(msgwindow, message, true,
                           proc { |msgwndw|
                             next Kernel.pbShowCommands(msgwndw, commands, cmdIfCancel, defaultCmd, &block)
                           }, &block)
  else
    pbMessageDisplay(msgwindow, message, &block)
  end

  pbDisposeMessageWindow(msgwindow)
  $CurrentMsgWindow = nil
  Input.update
  return ret
end

#-------------------------------------------------------------------------------
# Fix for scrolling fog speed
#-------------------------------------------------------------------------------
class Game_Map
  alias_method :delta_speedup_original_update, :update unless method_defined?(:delta_speedup_original_update)

  def update
    if $RefreshEventsForTurbo
      echoln "UNSCALED #{System.unscaled_uptime} * #{SPEEDUP_STAGES[$GameSpeed]} - #{$GameSpeed}"
      if $game_map&.events
        $game_map.events.each_value { |event| event.pbResetInterpreterWaitCount }
      end

      if (@scroll_distance_x || 0) != 0 || (@scroll_distance_y || 0) != 0
        @scroll_timer_start = System.uptime / SPEEDUP_STAGES[SPEEDUP_STAGES.size - 1]
      end

      $CurrentMsgWindow.pbResetWaitCounter if $game_temp.message_window_showing && $CurrentMsgWindow
      $RefreshEventsForTurbo = false
    end

    temp_timer = @fog_scroll_last_update_timer
    @fog_scroll_last_update_timer = System.uptime   # Don't scroll in the original update method.
    delta_speedup_original_update
    @fog_scroll_last_update_timer = temp_timer
    update_fog
  end

  def update_fog
    uptime_now = System.unscaled_uptime
    @fog_scroll_last_update_timer = uptime_now unless @fog_scroll_last_update_timer
    speedup_mult = ($PokemonSystem.only_speedup_battles == 1) ? 1 : SPEEDUP_STAGES[$GameSpeed]
    scroll_mult = (uptime_now - @fog_scroll_last_update_timer) * 5 * speedup_mult
    @fog_ox -= @fog_sx * scroll_mult
    @fog_oy -= @fog_sy * scroll_mult
    @fog_scroll_last_update_timer = uptime_now
  end
end

#-------------------------------------------------------------------------------
# Fix for animation index crash
#-------------------------------------------------------------------------------
class SpriteAnimation
  def update_animation
    new_index = ((System.uptime - @_animation_timer_start) / @_animation_time_per_frame).to_i
    if new_index >= @_animation_duration
      dispose_animation
      return
    end
    quick_update = (@_animation_index == new_index)
    @_animation_index = new_index
    frame_index = @_animation_index
    current_frame = @_animation.frames[frame_index]
    unless current_frame
      dispose_animation
      return
    end
    cell_data = current_frame.cell_data
    position = @_animation.position
    animation_set_sprites(@_animation_sprites, cell_data, position, quick_update)
    return if quick_update
    @_animation.timings.each do |timing|
      next if timing.frame != frame_index
      animation_process_timing(timing, @_animation_hit)
    end
  end
end

#-------------------------------------------------------------------------------
# PokemonSystem accessors
#-------------------------------------------------------------------------------
class PokemonSystem
  alias_method :delta_speedup_original_initialize, :initialize unless method_defined?(:delta_speedup_original_initialize)

  def initialize
    delta_speedup_original_initialize
    @only_speedup_battles = 0   # 0 = always, 1 = battle only
    @battle_speed = 0           # Index into SPEEDUP_STAGES
  end

  # Older save files may contain a PokemonSystem object created before these
  # settings existed. Reading a missing instance variable would return nil,
  # which crashes Essentials' :array options when it tries to increment or
  # decrement the option value. Normalize old/missing/invalid values on read.
  def only_speedup_battles
    value = @only_speedup_battles
    value = value.to_i if value.respond_to?(:to_i)
    value = 0 unless value == 0 || value == 1
    @only_speedup_battles = value
    return @only_speedup_battles
  end

  def only_speedup_battles=(value)
    value = value.to_i if value.respond_to?(:to_i)
    @only_speedup_battles = (value == 1) ? 1 : 0
  end

  def battle_speed
    value = @battle_speed
    value = value.to_i if value.respond_to?(:to_i)
    unless value.is_a?(Integer) && value >= 0 && value < SPEEDUP_STAGES.length
      value = 0
    end
    @battle_speed = value
    return @battle_speed
  end

  def battle_speed=(value)
    value = value.to_i if value.respond_to?(:to_i)
    value = 0 unless value.is_a?(Integer)
    value = 0 if value < 0
    value = SPEEDUP_STAGES.length - 1 if value >= SPEEDUP_STAGES.length
    @battle_speed = value
  end
end

#-------------------------------------------------------------------------------
# Options menu handlers (Essentials v22 uses :array, not EnumOption)
#-------------------------------------------------------------------------------
MenuHandlers.add(:options_menu, :only_speedup_battles, {
  "page" => :gameplay,
  "name" => _INTL("Speed Up Settings"),
  "order" => 25,
  "condition" => proc { next Settings::SPEED_OPTIONS },
  "type" => :array,
  "parameters" => [_INTL("Always"), _INTL("Only Battles")],
  "description" => _INTL("Choose which aspect is sped up."),
  "get_proc" => proc { next ($PokemonSystem) ? $PokemonSystem.only_speedup_battles : 0 },
  "set_proc" => proc { |value, _screen|
    $GameSpeed = 0 if value != $PokemonSystem.only_speedup_battles
    $PokemonSystem.only_speedup_battles = value
    $CanToggle = (value == 0)
  }
})

MenuHandlers.add(:options_menu, :battle_speed, {
  "page" => :gameplay,
  "name" => _INTL("Battle Speed"),
  "order" => 26,
  "condition" => proc { next Settings::SPEED_OPTIONS && $PokemonSystem && $PokemonSystem.only_speedup_battles == 1 },
  "type" => :array,
  "parameters" => [
    _INTL("x{1}", SPEEDUP_STAGES[0]),
    _INTL("x{1}", SPEEDUP_STAGES[1]),
    _INTL("x{1}", SPEEDUP_STAGES[2])
  ],
  "description" => _INTL("Choose the battle speed when the battle speed-up is set to 'Only Battles'."),
  "get_proc" => proc { next ($PokemonSystem) ? $PokemonSystem.battle_speed : 0 },
  "set_proc" => proc { |value, _screen|
    $PokemonSystem.battle_speed = value
  }
})

#-------------------------------------------------------------------------------
# Speed indicator
#-------------------------------------------------------------------------------
class Spriteset_Map
  alias_method :delta_speedup_original_map_initialize, :initialize unless method_defined?(:delta_speedup_original_map_initialize)

  def initialize(map = nil)
    @speed_indicator = BitmapSprite.new(Graphics.width, Graphics.height, @@viewport3)
    @speed_indicator.opacity = 150
    @speed_indicator.visible = false
    delta_speedup_original_map_initialize(map)
  end

  alias_method :delta_speedup_original_map_dispose, :dispose unless method_defined?(:delta_speedup_original_map_dispose)

  def dispose
    delta_speedup_original_map_dispose
    @speed_indicator.dispose
  end

  alias_method :delta_speedup_original_map_update, :update unless method_defined?(:delta_speedup_original_map_update)

  def update
    delta_speedup_original_map_update
    if $GameSpeed && $GameSpeed != 0
      pbDrawImagePositions(@speed_indicator.bitmap, [["Graphics/UI/speedIndicator", 0, 0, 0, ($GameSpeed - 1) * 32, 48, 32]])
      @speed_indicator.visible = true
    else
      @speed_indicator.visible = false
    end
  end
end
