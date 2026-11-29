#===============================================================================
# Deluxe Battle Rules - additional Essentials v22 adapters.
#
# Native v22 rules remain native. This file restores DBK rules that do not have
# a direct v22 equivalent, using v22 battle, trainer, capture and visuals APIs.
# Midbattle scripting is intentionally not registered; it is a separate,
# optional five-script subsystem and is not part of this compatibility slice.
#===============================================================================

#===============================================================================
# Battle-rule registry.
#===============================================================================
class Game_Temp
  BATTLE_RULES["towerbattle"] = [
    :dbk_tower_battle,
    proc { |rules, _var| rules[:dbk_tower_battle] = true }
  ]
  BATTLE_RULES["inversebattle"] = [
    :dbk_inverse_battle,
    proc { |rules, _var| rules[:dbk_inverse_battle] = true }
  ]
  BATTLE_RULES["wildmegaevolution"] = [
    :dbk_wild_mega_evolution,
    proc { |rules, _var| rules[:dbk_wild_mega_evolution] = true }
  ]

  {
    "raidstylecapture"  => :dbk_raid_style_capture,
    "setslidesprite"    => :dbk_slide_sprite_style,
    "databoxstyle"      => :dbk_databox_style,
    "battleintrotext"   => :dbk_battle_intro_text,
    "opponentwintext"   => :dbk_opponent_win_text,
    "opponentlosetext"  => :dbk_opponent_lose_text,
    "tempplayer"        => :dbk_temp_player,
    "tempbag"           => :dbk_temp_bag,
    "tempparty"         => :dbk_temp_party,
    "battlebgm"         => :dbk_battle_bgm,
    "victorybgm"        => :dbk_victory_bgm,
    "captureme"         => :dbk_capture_me,
    "lowhealthbgm"      => :dbk_low_health_bgm,
    "nomegaevolution"   => :dbk_no_mega_evolution
  }.each do |rule_name, rule_key|
    BATTLE_RULES[rule_name] = [
      rule_key,
      proc { |rules, value| rules[rule_key] = value }
    ]
  end
end

#===============================================================================
# setBattleRule argument parsing.
#
# Extend the native value-taking list only for DBK rules. Native rule values
# (weather, terrain, backdrop, etc.) continue to use the same native registry.
#===============================================================================
DBK_V22_EXTRA_VALUE_RULES = %w[
  raidstylecapture setslidesprite databoxstyle battleintrotext
  opponentwintext opponentlosetext tempplayer tempbag tempparty
  battlebgm victorybgm captureme lowhealthbgm nomegaevolution
].freeze

DBK_V22_NATIVE_VALUE_RULES = %w[
  terrain weather environment environ backdrop battleback base outcome outcomevar
].freeze

alias dbk_v22_setBattleRule_before_extra_rules setBattleRule
def setBattleRule(*args)
  value_rules = DBK_V22_EXTRA_VALUE_RULES + DBK_V22_NATIVE_VALUE_RULES +
                DBK_V22_WILD_EDIT_RULES
  has_extended_value_rule = args.any? do |arg|
    value_rules.include?(arg.to_s.downcase)
  end
  return dbk_v22_setBattleRule_before_extra_rules(*args) if !has_extended_value_rule

  waiting_for_value = nil
  args.each do |arg|
    if waiting_for_value
      case waiting_for_value.to_s.downcase
      when "editwildpokemon2"
        if !$game_temp.battle_rules[:dbk_edit_wild_pokemon]
          $game_temp.add_battle_rule("editwildpokemon", {})
        end
      when "editwildpokemon3"
        if !$game_temp.battle_rules[:dbk_edit_wild_pokemon]
          $game_temp.add_battle_rule("editwildpokemon", {})
        end
        if !$game_temp.battle_rules[:dbk_edit_wild_pokemon2]
          $game_temp.add_battle_rule("editwildpokemon2", {})
        end
      end
      $game_temp.add_battle_rule(waiting_for_value, arg)
      waiting_for_value = nil
    elsif value_rules.include?(arg.to_s.downcase)
      waiting_for_value = arg
    else
      $game_temp.add_battle_rule(arg)
    end
  end
  if waiting_for_value
    raise _INTL("Argument {1} expected a variable after it.", waiting_for_value)
  end
end

#===============================================================================
# Battle attributes and rule application.
#===============================================================================
class Battle
  attr_accessor :raidStyleCapture, :raidCaptureMode
  attr_accessor :wildBattleMode, :slideSpriteStyle, :databoxStyle, :introText
  attr_accessor :default_bgm, :playing_bgm, :bgm_paused, :bgm_position, :low_hp_bgm

  # Resolves the track used as the normal battle music, allowing low-HP music
  # to pause and later resume at the original playback position.
  def pbGetBattleBGM
    return nil if nil_or_empty?(@default_bgm)
    return pbResolveAudioFile(@default_bgm)
  end

  def pbGetBattleLowHealthBGM
    return "" if nil_or_empty?(@low_hp_bgm)
    return pbResolveAudioFile(@low_hp_bgm)
  end

  def pbPauseAndPlayBGM(track)
    return if @bgm_paused
    track = pbResolveAudioFile(track) if !track.is_a?(RPG::AudioFile)
    return if !track.is_a?(RPG::AudioFile)
    begin
      @bgm_position = Audio.bgm_pos
    rescue
      @bgm_position = 0
    end
    @bgm_paused = true
    track_name = canonicalize("Audio/BGM/" + track.name)
    $game_system.bgm_play_internal2(track_name, track.volume, track.pitch, 0)
    @playing_bgm = track.name
    Graphics.frame_reset
  end

  def pbResumeBattleBGM
    return if !@bgm_paused
    track = pbGetBattleBGM
    return if !track.is_a?(RPG::AudioFile)
    track_name = canonicalize("Audio/BGM/" + track.name)
    $game_system.bgm_play_internal2(track_name, track.volume, track.pitch, @bgm_position)
    @bgm_position = 0
    @bgm_paused = false
    @playing_bgm = track.name
    Graphics.frame_reset
  end

  def pbAnyBattlerLowHP?(idxBattler)
    allSameSideBattlers(idxBattler, true).each do |battler|
      return true if battler.hasLowHP?
    end
    return false
  end

  def dbk_update_low_hp_music
    return if !Settings::PLAY_LOW_HP_MUSIC
    return if !@low_hp_bgm || @low_hp_bgm == ""
    track = pbGetBattleLowHealthBGM
    return if !track.is_a?(RPG::AudioFile)
    low_hp = allSameSideBattlers(0, true).any? { |battler| battler.hasLowHP? }
    if low_hp
      pbPauseAndPlayBGM(track) if @playing_bgm != track.name
    elsif @playing_bgm == track.name
      pbResumeBattleBGM
    end
  end
  private :dbk_update_low_hp_music
end

class Battle::Battler
  def hasLowHP?
    return false if fainted?
    return @hp <= (@totalhp / 4).floor
  end

  # During the short raid capture phase, boss items and abilities are inactive.
  alias dbk_v22_raid_itemActive? itemActive?
  def itemActive?(ignoreFainted = false)
    return false if @battle.respond_to?(:raidCaptureMode) && @battle.raidCaptureMode
    return dbk_v22_raid_itemActive?(ignoreFainted)
  end

  alias dbk_v22_raid_abilityActive? abilityActive?
  def abilityActive?(ignore_fainted = false, check_ability = nil)
    return false if @battle.respond_to?(:raidCaptureMode) && @battle.raidCaptureMode
    return dbk_v22_raid_abilityActive?(ignore_fainted, check_ability)
  end
end

# Update low-HP music from the v22 battle visuals frame loop. v22 no longer
# updates battlers with the old per-battler pbUpdate callback.
class Battle::Visuals
  alias dbk_v22_pbFrameUpdate_low_hp pbFrameUpdate
  def pbFrameUpdate(cw = nil)
    dbk_v22_pbFrameUpdate_low_hp(cw)
    @battle.send(:dbk_update_low_hp_music)
  end
end

#===============================================================================
# Apply DBK battle rules after Essentials v22 has prepared the native battle.
#===============================================================================
module BattleCreationHelperMethods
  class << self
    alias dbk_v22_prepare_battle_extra_rules prepare_battle
  end

  def self.prepare_battle(battle)
    dbk_v22_prepare_battle_extra_rules(battle)
    rules = $game_temp.battle_rules

    battle.internalBattle = false if rules[:dbk_tower_battle]
    battle.wildBattleMode = :mega if rules[:dbk_wild_mega_evolution]
    battle.raidStyleCapture = rules[:dbk_raid_style_capture] if rules.key?(:dbk_raid_style_capture)
    battle.slideSpriteStyle = rules[:dbk_slide_sprite_style] if rules.key?(:dbk_slide_sprite_style)
    battle.databoxStyle = rules[:dbk_databox_style] if rules.key?(:dbk_databox_style)
    battle.introText = rules[:dbk_battle_intro_text] if rules.key?(:dbk_battle_intro_text)
    battle.low_hp_bgm = rules[:dbk_low_health_bgm] if rules.key?(:dbk_low_health_bgm)

    # Disable Mega Evolution for selected trainer sides. Native v22 uses -1 for
    # an available trainer slot and -2 for a slot that cannot Mega Evolve.
    if rules[:dbk_no_mega_evolution]
      sides = case rules[:dbk_no_mega_evolution].to_s.downcase
              when "all"      then [0, 1]
              when "player"   then [0]
              when "opponent" then [1]
              else                 []
              end
      sides.each do |side|
        next if !battle.megaEvolution[side]
        battle.megaEvolution[side].length.times do |i|
          battle.megaEvolution[side][i] = -2
        end
      end
    end

    # Apply per-battle trainer dialogue.
    if battle.opponent
      [:dbk_opponent_win_text, :dbk_opponent_lose_text].each do |rule_key|
        next if !rules[rule_key]
        texts = rules[rule_key]
        battle.opponent.each_with_index do |trainer, i|
          text = (texts.is_a?(Array)) ? texts[i] : ((i == 0) ? texts : nil)
          next if text.nil?
          if rule_key == :dbk_opponent_win_text
            trainer.win_text = text if trainer.respond_to?(:win_text=)
          else
            trainer.lose_text = text if trainer.respond_to?(:lose_text=)
          end
        end
      end
    end

    # Essentials v22 already owns these three next-battle audio fields. DBK
    # stores and restores their previous values rather than creating a second
    # audio-selection system.
    saved_audio = {}
    {
      :dbk_battle_bgm  => :nextBattleBGM,
      :dbk_victory_bgm => :nextBattleVictoryBGM,
      :dbk_capture_me  => :nextBattleCaptureME
    }.each do |rule_key, global_property|
      next if !rules.key?(rule_key)
      saved_audio[global_property] = $PokemonGlobal.public_send(global_property)
      $PokemonGlobal.public_send("#{global_property}=", rules[rule_key])
    end
    $game_temp.instance_variable_set(:@dbk_saved_next_battle_audio, saved_audio)

    # Remember the normal track so that low-HP music can resume it later.
    track = battle.wildBattle? ? pbGetWildBattleBGM(battle.pbParty(1)) :
                                pbGetTrainerBattleBGM(battle.opponent)
    battle.default_bgm = track.is_a?(String) ? track : track&.name
    battle.playing_bgm = battle.default_bgm
    battle.bgm_paused = false
    battle.bgm_position = 0
    battle.low_hp_bgm = "Battle low HP" if battle.low_hp_bgm.nil?
  end
end

# Display custom intro and send-out text using the v22 Battle methods.
# The native Battle::Visuals intro animation is left intact.
class Battle
  alias dbk_v22_pbStartBattleSendOut_with_intro pbStartBattleSendOut
  def pbStartBattleSendOut(sendOuts)
    if !@introText || @introText.to_s.empty?
      return dbk_v22_pbStartBattleSendOut_with_intro(sendOuts)
    end

    foes = trainerBattle? ? (@opponent || []) : pbParty(1)
    foe_names = foes.map { |foe| trainerBattle? ? foe.full_name : foe.name }
    pbDisplayPaused(_INTL(@introText.to_s, *foe_names))

    [1, 0].each do |side|
      next if side == 1 && wildBattle?
      message = ""
      to_send_out = []
      trainers = (side == 0) ? @player.reverse : @opponent
      trainers.each_with_index do |trainer, i|
        message += "\\r\\n" if message.length > 0
        if side == 0 && i == trainers.length - 1
          message += "Go! "
          sent = sendOuts[side][0]
        else
          message += "#{trainer.full_name} sent out "
          sent = (side == 0) ? sendOuts[0][1] : sendOuts[1][i]
        end
        sent.each_with_index do |idx_battler, j|
          if j > 0
            message += (j == sent.length - 1) ? " and " : ", "
          end
          battler = @battlers[idx_battler]
          if battler.respond_to?(:name_title)
            message += battler.name_title
          else
            message += battler.name
          end
        end
        message += "!"
        to_send_out.concat(sent)
      end
      pbDisplayBrief(_INTL("{1}", message)) if message.length > 0
      animations = to_send_out.map { |idx_battler| [idx_battler, @battlers[idx_battler].pokemon] }
      pbSendOut(animations, true) if !animations.empty?
    end
  end
end

# Restore temporary battle state and the native next-battle audio values.
EventHandlers.add(:on_start_battle, :dbk_temporary_player_data,
  proc {
    rules = $game_temp.battle_rules
    old_data = {}
    if rules[:dbk_temp_player]
      old_data[:player] = [$player.name, $player.outfit]
      value = rules[:dbk_temp_player]
      case value
      when String
        $player.name = value
      when Integer
        $player.outfit = value
      when Array
        value.each do |entry|
          $player.name = entry if entry.is_a?(String)
          $player.outfit = entry if entry.is_a?(Integer)
        end
      end
    end

    if rules[:dbk_temp_bag]
      old_data[:bag] = $bag.clone
      value = rules[:dbk_temp_bag]
      if value.is_a?(PokemonBag)
        $bag = value
      elsif value.is_a?(Array)
        $bag = PokemonBag.new
        value.each_with_index do |item, i|
          next if !item.is_a?(Symbol)
          quantity = value[i + 1]
          quantity = 1 if !quantity.is_a?(Integer)
          $bag.add(item, quantity)
        end
      else
        # Original DBK also accepts a prebuilt custom bag object.
        $bag = value
      end
    end

    if rules[:dbk_temp_party]
      old_data[:party] = $player.party.clone
      value = rules[:dbk_temp_party]
      new_party = []
      species = nil
      Array(value).each do |entry|
        case entry
        when Pokemon
          new_party.push(entry)
        when Symbol, String
          species = entry if GameData::Species.exists?(entry)
        when Integer
          if species
            new_party.push(Pokemon.new(species, entry))
            species = nil
          end
        end
      end
      $player.party = new_party if !new_party.empty?
    end
    $game_temp.instance_variable_set(:@dbk_temporary_player_data, old_data)
  }
)

EventHandlers.add(:on_end_battle, :dbk_restore_temporary_player_data,
  proc { |_decision, _can_lose|
    old_data = $game_temp.instance_variable_get(:@dbk_temporary_player_data) || {}
    if old_data[:player]
      $player.name = old_data[:player][0]
      $player.outfit = old_data[:player][1]
    end
    $bag = old_data[:bag] if old_data[:bag]
    $player.party = old_data[:party] if old_data[:party]
    $game_temp.instance_variable_set(:@dbk_temporary_player_data, nil)

    saved_audio = $game_temp.instance_variable_get(:@dbk_saved_next_battle_audio) || {}
    saved_audio.each do |property, value|
      $PokemonGlobal.public_send("#{property}=", value)
    end
    $game_temp.instance_variable_set(:@dbk_saved_next_battle_audio, nil)
  }
)

# Inverse battles reverse the final effectiveness category while preserving
# native type chart calculations and the normal no-type fallback.
module GameData
  class Type
    alias dbk_v22_inverse_effectiveness effectiveness
    def effectiveness(other_type)
      ret = dbk_v22_inverse_effectiveness(other_type)
      return ret if !$game_temp || !$game_temp.battle_rules[:dbk_inverse_battle]
      case ret
      when Effectiveness::INEFFECTIVE, Effectiveness::NOT_VERY_EFFECTIVE
        return Effectiveness::SUPER_EFFECTIVE
      when Effectiveness::SUPER_EFFECTIVE
        return Effectiveness::NOT_VERY_EFFECTIVE
      end
      return ret
    end
  end
end

#===============================================================================
# Configurable sprite entrance styles.
#===============================================================================
class Battle::Visuals::Animation::Intro
  alias dbk_v22_makeSlideSprite makeSlideSprite

  def dbk_find_top(bitmap)
    return 0 if !bitmap
    bitmap.height.times do |y|
      bitmap.width.times do |x|
        return y if bitmap.get_pixel(x, y).alpha > 0
      end
    end
    return 0
  end

  def makeSlideSprite(spriteName, deltaMult, appearTime, origin = nil)
    style_value = @battle.respond_to?(:slideSpriteStyle) ? @battle.slideSpriteStyle : nil
    return dbk_v22_makeSlideSprite(spriteName, deltaMult, appearTime, origin) if style_value.nil? || deltaMult >= 0
    return dbk_v22_makeSlideSprite(spriteName, deltaMult, appearTime, origin) if !@sprites[spriteName]

    style_parts = style_value.to_s.split("_")
    style = style_parts[0]
    hide_base = style_parts[1] == "hideBase"
    is_base_or_shadow = spriteName.include?("base_") || spriteName.include?("shadow_")
    sprite = addSprite(@sprites[spriteName], origin)

    case style
    when "still"
      sprite.setVisible(0, false) if is_base_or_shadow && hide_base
      sprite.setDelta(0, 0, (Graphics.height * deltaMult).floor)
      sprite.moveDelta(0, 0, 0, (-Graphics.height * deltaMult).floor)
    when "side"
      sprite.setVisible(0, false) if is_base_or_shadow && hide_base
      sprite.setDelta(0, (Graphics.width * deltaMult).floor, 0)
      sprite.moveDelta(0, appearTime, (-Graphics.width * deltaMult).floor, 0)
    when "top"
      if hide_base
        sprite.setVisible(0, false) if is_base_or_shadow
      elsif spriteName.include?("shadow_")
        sprite.setOpacity(0, 0)
        sprite.moveOpacity(0, appearTime, 255)
      end
      appearTime = 0 if is_base_or_shadow
      sprite.setDelta(0, 0, (Graphics.height * deltaMult).floor)
      sprite.moveDelta(0, appearTime, 0, (-Graphics.height * deltaMult).floor)
    when "bottom"
      if spriteName.include?("base_")
        sprite.setVisible(0, false) if hide_base
        sprite.setDelta(0, 0, (Graphics.height * deltaMult).floor)
        sprite.moveDelta(0, 0, 0, (-Graphics.height * deltaMult).floor)
      elsif spriteName.include?("shadow_")
        sprite.setVisible(0, false)
        sprite.setDelta(0, 0, (Graphics.height * deltaMult).floor)
        sprite.moveDelta(0, 0, 0, (-Graphics.height * deltaMult).floor)
        sprite.setVisible(appearTime, true) if !hide_base
      else
        bitmap = @sprites[spriteName].bitmap
        return dbk_v22_makeSlideSprite(spriteName, deltaMult, appearTime, origin) if !bitmap
        height = bitmap.height
        delta_y = height - dbk_find_top(bitmap)
        sprite.setDelta(0, 0, delta_y)
        sprite.moveDelta(0, appearTime - 3, 0, (delta_y * deltaMult).floor)
        frame_height = (height / appearTime).floor
        visible_height = 0
        appearTime.times do |i|
          if i + 1 < appearTime
            sprite.setSrcSize(i, bitmap.width, visible_height)
            visible_height += frame_height
          else
            sprite.setSrcSize(i, bitmap.width, height)
          end
        end
      end
    else
      return dbk_v22_makeSlideSprite(spriteName, deltaMult, appearTime, origin)
    end
  end
end

#===============================================================================
# Raid-style capture.
#===============================================================================
class Battle
  attr_accessor :captureSuccess
end

module Battle::CatchAndStoreMixin
  alias dbk_v22_raid_pbCaptureCalc pbCaptureCalc
  def pbCaptureCalc(*args)
    return dbk_v22_raid_pbCaptureCalc(*args) if @rules && @rules[:dbk_never_capture]
    if @rules && @rules.key?(:dbk_raid_capture_success_override)
      return @rules[:dbk_raid_capture_success_override] ? 4 : 0
    end
    return dbk_v22_raid_pbCaptureCalc(*args)
  end

  alias dbk_v22_raid_pbStorePokemon pbStorePokemon
  def pbStorePokemon(pkmn)
    return dbk_v22_raid_pbStorePokemon(pkmn) if !@raidStyleCapture
    pkmn.makeUnmega if pkmn.respond_to?(:makeUnmega)
    pkmn.makeUnprimal if pkmn.respond_to?(:makeUnprimal)
    pkmn.makeUnUltra if pkmn.respond_to?(:makeUnUltra) && pkmn.respond_to?(:ultra?) && pkmn.ultra?
    pkmn.dynamax = false if pkmn.respond_to?(:dynamax=) && pkmn.respond_to?(:dynamax?) && pkmn.dynamax?
    pkmn.terastallized = false if pkmn.respond_to?(:terastallized=) && pkmn.respond_to?(:tera?) && pkmn.tera?
    if pkmn.respond_to?(:hp_level) && pkmn.respond_to?(:hp_level=) && pkmn.hp_level.to_i > 0
      pkmn.hp_level = 0
      pkmn.calc_stats
      pkmn.hp = pkmn.hp.clamp(1, pkmn.totalhp)
    end
    pkmn.immunities = nil if pkmn.respond_to?(:immunities=)
    pkmn.name = nil if pkmn.respond_to?(:nicknamed?) && pkmn.nicknamed?
    if Settings.const_defined?(:HEAL_STORED_POKEMON) && Settings::HEAL_STORED_POKEMON
      old_ready_evo = pkmn.ready_to_evolve if pkmn.respond_to?(:ready_to_evolve)
      pkmn.heal
      pkmn.ready_to_evolve = old_ready_evo if pkmn.respond_to?(:ready_to_evolve=)
    else
      pkmn.hp = 1
    end
    stored_box = @peer.pbStorePokemon(pbPlayer, pkmn)
    box_name = @peer.pbBoxName(stored_box)
    pbDisplayPaused(_INTL("{1} has been sent to Box \"{2}\"!", pkmn.name, box_name))
  end
end

class Battle::Battler
  def canRaidCapture?
    return false if !@battle.raidStyleCapture
    return false if @battle.trainerBattle?
    return false if @battle.decision != Battle::Outcome::UNDECIDED
    return false if @battle.pbAllFainted?
    return false if !wild?
    return false if @hp > 0 || @fainted
    return true
  end

  def pbRaidStyleCapture(target, chance = nil, flee_msg = nil, capture_bgm = nil)
    @battle.raidCaptureMode = true if @battle.pbAbleCount(target.index) <= 1
    if @battle.raidCaptureMode
      @battle.field.initialize
      2.times { |i| @battle.sides[i].initialize }
      @battle.eachSameSideBattler do |battler|
        battler.pbInitEffects(false)
        @battle.positions[battler.index].initialize
      end
    end

    @battle.pbPauseAndPlayBGM(capture_bgm) if capture_bgm && @battle.respond_to?(:pbPauseAndPlayBGM)
    box = @battle.visuals.sprites["dataBox_#{target.index}"]
    box.visible = false if box
    @battle.pbDisplayPaused(_INTL("{1} is weak!\nThrow a Poké Ball now!", target.pbThis))
    command = @battle.pbShowCommands(
      _INTL("Capture {1}?", target.pbThis(true)), ["Catch", "Don't Catch"], 1
    )
    pbPlayDecisionSE

    if command != 0
      target.wild_flee(flee_msg)
      return
    end

    @battle.sendToBoxes = 1
    if $PokemonStorage.full?
      @battle.pbDisplay(_INTL("But there is no room left in the PC!"))
      target.wild_flee(flee_msg)
      return
    end

    ball = nil
    visuals = @battle.visuals
    if visuals.respond_to?(:pbToggleBallInfo)
      ball = visuals.pbToggleBallInfo(target.index, true)
    else
      pbFadeOutIn do
        scene = PokemonBag_Scene.new
        screen = PokemonBagScreen.new(scene, $bag)
        ball = screen.pbChooseItemScreen(
          proc { |item| GameData::Item.get(item).is_poke_ball? }
        )
      end
    end

    if !ball
      target.wild_flee(flee_msg)
      return
    end

    $bag.remove(ball, 1)
    if !chance.nil?
      chance = chance.to_f.clamp(0.0, 100.0)
      @battle.rules[:dbk_raid_capture_success_override] =
        (ball == :MASTERBALL || ($DEBUG && Input.press?(Input::CTRL)) || rand(100) < chance)
    end
    @battle.pbThrowPokeBall(target.index, ball)
    @battle.rules.delete(:dbk_raid_capture_success_override)
    target.wild_flee(flee_msg) if @battle.poke_ball_failed
  ensure
    @battle.rules.delete(:dbk_raid_capture_success_override) if @battle&.rules
  end

  def wild_flee(flee_msg = nil)
    return if !wild?
    pokemon_sprite = @battle.visuals.sprites["pokemon_#{@index}"]
    data_box = @battle.visuals.sprites["dataBox_#{@index}"]
    pokemon_sprite.visible = false if pokemon_sprite
    data_box.visible = false if data_box
    @hp = 0
    pbInitEffects(false)
    self.status = :NONE if respond_to?(:status=)
    self.statusCount = 0
    @battle.pbClearChoice(@index)
    if @battle.pbAbleCount(@index) > 1
      @battle.pbEndPrimordialWeather
      @battle.pbRemoveFromParty(@index, @pokemonIndex)
    else
      @battle.decision = (isRaidBoss?) ? Battle::Outcome::WIN : Battle::Outcome::FLEE
      @battle.pbDisplayPaused(_INTL("{1} fled!", pbThis)) if flee_msg.nil? || flee_msg == ""
      @battle.pbDisplayPaused(_INTL(flee_msg, pbThis)) if flee_msg && flee_msg != ""
    end
  end

  alias dbk_v22_raid_pbFaint pbFaint
  def pbFaint(showMessage = true)
    if canRaidCapture?
      self.hp = 1
      raid = @battle.raidStyleCapture
      if raid.is_a?(Hash)
        pbRaidStyleCapture(
          self,
          raid[:capture_chance] || raid["capture_chance"],
          raid[:flee_msg] || raid["flee_msg"],
          raid[:capture_bgm] || raid["capture_bgm"]
        )
      else
        pbRaidStyleCapture(self)
      end
    else
      dbk_v22_raid_pbFaint(showMessage)
      continue_if_lose = @battle.rules && @battle.rules[:continue_if_lose]
      if @battle.raidStyleCapture && @battle.pbAllFainted? && !continue_if_lose
        @battle.caughtPokemon.clear
      end
    end
  end
end

class Battle
  alias dbk_v22_raid_pbEORStatusProblemDamage pbEORStatusProblemDamage
  def pbEORStatusProblemDamage(priority)
    return if @raidCaptureMode
    dbk_v22_raid_pbEORStatusProblemDamage(priority)
  end
end

