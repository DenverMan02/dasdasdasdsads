#===============================================================================
# Front-Sprite Battle Compatibility Fix
# For Pokémon Essentials v22 projects using mirrored front sprites on the
# player's side.
#
# Fixes:
# - Makes the Call command always available.
# - Keeps vanilla Shadow Pokémon Call behavior.
# - Gives non-Shadow Pokémon +1 Accuracy when Call wakes them from sleep.
# - Preserves the player's mirrored battler orientation during modern
#   AnimationPlayer animations.
# - Preserves the player's mirrored battler orientation during legacy
#   PBAnimationPlayerX animations.
# - Uses front-sprite files for modern animation USER_BACK/TARGET_BACK graphics.
#===============================================================================

#-------------------------------------------------------------------------------
# Always show Call in the battle command menu.
#-------------------------------------------------------------------------------
call_command_option = Battle::Visuals::COMMAND_MENU_OPTIONS[:call]
if call_command_option
  # A nil condition means this command is always available.
  call_command_option.delete(:condition)
end

#-------------------------------------------------------------------------------
# Call behavior.
#
# - Non-Shadow Pokémon: preserve Essentials' behavior. Call wakes a sleeping
#   Pokémon, but does not also raise its Accuracy. If it is already awake,
#   Call raises Accuracy by 1 stage when possible.
# - Shadow Pokémon in Hyper Mode: preserve Essentials' normal Call behavior
#   (calm the Pokémon and lower its heart gauge).
# - Shadow Pokémon not in Hyper Mode: give Call a chance to raise Accuracy
#   instead of displaying "But nothing happened!". The chance increases
#   linearly as the heart gauge empties: 0% at a full gauge, 100% at zero.
#-------------------------------------------------------------------------------
class Battle
  unless method_defined?(:front_sprite_call_original_pbCall)
    alias_method :front_sprite_call_original_pbCall, :pbCall
  end

  def front_sprite_call_accuracy_chance(battler)
    pkmn = battler.pokemon
    max_gauge = pkmn.max_gauge_size.to_f
    return 0.0 if max_gauge <= 0.0
    current_gauge = pkmn.heart_gauge.to_f.clamp(0.0, max_gauge)
    return ((max_gauge - current_gauge) / max_gauge) * 100.0
  end

  def pbCall(idxBattler)
    battler = @battlers[idxBattler]
    # Preserve all original behavior except the Shadow Pokémon's otherwise
    # unsuccessful Call, which can now become an Accuracy boost.
    if battler && battler.shadowPokemon? && !battler.inHyperMode? &&
       battler.pbCanRaiseStatStage?(:ACCURACY, battler)
      chance = front_sprite_call_accuracy_chance(battler)
      if chance >= 100.0 || (chance > 0.0 && pbRandom(100) < chance)
        clearStagesChangeRecords
        trainerName = pbGetOwnerName(idxBattler)
        pbDisplay(_INTL("{1} called {2}!", trainerName, battler.pbThis(true)))
        pbDisplay(_INTL("{1}!", battler.name))
        battler.pbRaiseStatStage(:ACCURACY, 1, battler)
        battler.pbItemStatRestoreCheck   # White Herb
        battler.pbItemOnStatDropped      # Eject Pack
        checkStatChangeResponses
        return
      end
    end
    # This retains vanilla sleep wake-up behavior without adding Accuracy,
    # as well as the normal Hyper Mode and failed-Call messages.
    front_sprite_call_original_pbCall(idxBattler)
  end
end

#-------------------------------------------------------------------------------
# Modern AnimationPlayer: make animation flips relative to the battler sprite's
# original orientation. The side-facing orientation is already built into the
# front-sprite mirroring, so foe_flip must not overwrite that baseline.
#-------------------------------------------------------------------------------
class AnimationPlayer::ParticleSprite
  unless method_defined?(:front_sprite_original_set_sprite)
    alias_method :front_sprite_original_set_sprite, :set_sprite
  end

  def set_sprite(sprite, is_battler = false)
    front_sprite_original_set_sprite(sprite, is_battler)
    @front_sprite_battler_mirror = sprite.mirror if is_battler
  end

  unless method_defined?(:front_sprite_original_apply_sprite_property)
    alias_method :front_sprite_original_apply_sprite_property, :apply_sprite_property
  end

  def apply_sprite_property(property, value)
    if property == :flip && is_battler_sprite? && @sprite && @sprite[0] &&
       !@front_sprite_battler_mirror.nil?
      # Preserve the battler's original facing direction. Explicit animation
      # flips and random animation flips are applied relative to that direction.
      new_mirror = !!@front_sprite_battler_mirror
      new_mirror = !new_mirror if value
      new_mirror = !new_mirror if @random_invert_flip
      @sprite[0].mirror = new_mirror
      # Keep any optional second layer in sync with the battler sprite.
      apply_sprite_property(:flip2, @values[:flip2])
      return
    end
    front_sprite_original_apply_sprite_property(property, value)
  end

  unless method_defined?(:front_sprite_original_dispose)
    alias_method :front_sprite_original_dispose, :dispose
  end

  def dispose
    if is_battler_sprite? && @sprite && @sprite[0] &&
       !@front_sprite_battler_mirror.nil? && !@sprite[0].disposed?
      @sprite[0].mirror = @front_sprite_battler_mirror
    end
    front_sprite_original_dispose
  end
end

#-------------------------------------------------------------------------------
# Modern AnimationPlayer: replace the legacy back-sprite filename with the
# corresponding front-sprite filename. The animation graphic selector below
# mirrors the image whenever it requests a back-facing view.
#-------------------------------------------------------------------------------
class AnimationPlayer
  unless method_defined?(:front_sprite_original_initialize_battler_sprite_names)
    alias_method :front_sprite_original_initialize_battler_sprite_names, :initialize_battler_sprite_names
  end

  def initialize_battler_sprite_names
    front_sprite_original_initialize_battler_sprite_names
    @battler_filenames.each do |filenames|
      next if !filenames || filenames.empty?
      filenames[1] = filenames[0]
    end
  end
end

#-------------------------------------------------------------------------------
# Modern AnimationPlayer: mirror stand-alone USER/TARGET sprite graphics to
# match the requested view, while always loading the front graphic.
#-------------------------------------------------------------------------------
module AnimationPlayer::Helper
  class << self
    unless method_defined?(:front_sprite_original_set_bitmap_and_origin)
      alias_method :front_sprite_original_set_bitmap_and_origin, :set_bitmap_and_origin
    end

    def set_bitmap_and_origin(particle, sprite, user_index, target_index, user_sprites, target_sprites)
      ret = front_sprite_original_set_bitmap_and_origin(
        particle, sprite, user_index, target_index, user_sprites, target_sprites
      )
      return ret if !sprite || !sprite.bitmap
      mirrored = case particle[:graphic]
                 when "USER"        then user_index && user_index.even?
                 when "USER_OPP"    then user_index && user_index.odd?
                 when "USER_FRONT"  then false
                 when "USER_BACK"   then true
                 when "TARGET"      then target_index && target_index.even?
                 when "TARGET_OPP"  then target_index && target_index.odd?
                 when "TARGET_FRONT" then false
                 when "TARGET_BACK" then true
                 else nil
                 end
      sprite.mirror = mirrored unless mirrored.nil?
      return ret
    end
  end
end

#-------------------------------------------------------------------------------
# Legacy PBAnimationPlayerX: apply animation-frame flips relative to the
# BattlerSprite's built-in side orientation instead of setting an absolute flip.
#-------------------------------------------------------------------------------
class Object
  unless private_method_defined?(:front_sprite_original_pbSpriteSetAnimFrame)
    alias_method :front_sprite_original_pbSpriteSetAnimFrame, :pbSpriteSetAnimFrame
  end

  def pbSpriteSetAnimFrame(sprite, frame, user = nil, target = nil, inEditor = false)
    ret = front_sprite_original_pbSpriteSetAnimFrame(sprite, frame, user, target, inEditor)
    if frame && sprite.is_a?(Battle::Visuals::BattlerSprite)
      player_side_mirror = (sprite.instance_variable_get(:@back) == true)
      animation_flip = (frame[AnimFrame::MIRROR] > 0)
      sprite.mirror = (player_side_mirror ^ animation_flip)
    end
    return ret
  end

  private :pbSpriteSetAnimFrame
end

#-------------------------------------------------------------------------------
# Restore each battler's mirror state after either animation engine completes.
# This also protects against an animation whose final frame deliberately has
# its flip flag enabled.
#-------------------------------------------------------------------------------
class Battle::Visuals
  def front_sprite_capture_animation_mirrors(user, targets = nil)
    battlers = [user]
    battlers.concat(targets.is_a?(Array) ? targets : [targets]) if targets
    state = {}
    battlers.compact.uniq.each do |battler|
      sprite = @sprites["pokemon_#{battler.index}"]
      next if !sprite
      state[sprite.object_id] = [sprite, sprite.mirror]
    end
    return state
  end

  def front_sprite_restore_animation_mirrors(state)
    return if !state
    state.each_value do |sprite, mirror|
      next if !sprite || sprite.disposed?
      sprite.mirror = mirror
    end
  end

  unless method_defined?(:front_sprite_original_play_better_animation)
    alias_method :front_sprite_original_play_better_animation, :play_better_animation
  end

  def play_better_animation(anim_data, user, targets)
    mirror_state = front_sprite_capture_animation_mirrors(user, targets)
    front_sprite_original_play_better_animation(anim_data, user, targets)
  ensure
    front_sprite_restore_animation_mirrors(mirror_state)
  end

  unless method_defined?(:front_sprite_original_pbAnimationCore)
    alias_method :front_sprite_original_pbAnimationCore, :pbAnimationCore
  end

  def pbAnimationCore(animation, user, target, oppMove = false)
    mirror_state = front_sprite_capture_animation_mirrors(user, target)
    front_sprite_original_pbAnimationCore(animation, user, target, oppMove)
  ensure
    front_sprite_restore_animation_mirrors(mirror_state)
  end
end
