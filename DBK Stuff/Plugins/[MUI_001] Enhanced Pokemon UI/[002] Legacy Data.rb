#===============================================================================
# Adds various trackers for Legacy data.
#===============================================================================

#-------------------------------------------------------------------------------
# Tracks item consumption.
#-------------------------------------------------------------------------------
module ItemHandlers
  def self.triggerUseOnPokemon(item, qty, pkmn, scene)
    return false if !UseOnPokemon[item]
    ret = UseOnPokemon.trigger(item, qty, pkmn, scene)
    if GameData::Item.get(item).consumed_after_use?
      pkmn.legacy_data[:item_count] += qty
    end
    return ret
  end
  
  def self.triggerBattleUseOnBattler(item, battler, scene)
    return false if !BattleUseOnBattler[item]
    ret = BattleUseOnBattler.trigger(item, battler, scene)
    if ret && GameData::Item.get(item).consumed_after_use?
      battler.pokemon.legacy_data[:item_count] += 1
    end
    return ret
  end

  def self.triggerBattleUseOnPokemon(item, pkmn, battler, choices, scene)
    return false if !BattleUseOnPokemon[item]
    ret = BattleUseOnPokemon.trigger(item, pkmn, battler, choices, scene)
    if ret && GameData::Item.get(item).consumed_after_use?
      pkmn.legacy_data[:item_count] += 1
    end
    return ret
  end
end

class Battle::Battler
  alias legacy_pbConsumeItem pbConsumeItem
  def pbConsumeItem(*args)
    @pokemon.legacy_data[:item_count] += 1
    legacy_pbConsumeItem(*args)
  end
end

#-------------------------------------------------------------------------------
# Tracks moves learned.
#-------------------------------------------------------------------------------
class Pokemon
  alias legacy_learn_move learn_move
  def learn_move(move_id)
    if GameData::Move.exists?(move_id) && !hasMove?(move_id)
      legacy_data[:move_count] += 1
    end
    legacy_learn_move(move_id)
  end
end

# Essentials v22 forgets moves directly on the Pokémon object.
if Pokemon.method_defined?(:forget_move_at_index)
  class Pokemon
    alias legacy_epui_forget_move_at_index forget_move_at_index
    def forget_move_at_index(index)
      ret = legacy_epui_forget_move_at_index(index)
      legacy_data[:move_count] += 1 if ret
      return ret
    end
  end
end

#-------------------------------------------------------------------------------
# Tracks eggs produced.
#-------------------------------------------------------------------------------
class DayCare
  class DayCareSlot
    def add_egg_count(amt = 1)
      return if !@pokemon
      @pokemon.legacy_data[:egg_count] += amt
    end
  end

  # Preserve the native v22 egg-generation and Exp-sharing implementation.
  alias epui_legacy_update_on_step_taken update_on_step_taken
  def update_on_step_taken
    was_egg_generated = @egg_generated
    epui_legacy_update_on_step_taken
    if !was_egg_generated && @egg_generated
      @slots.each { |slot| slot.add_egg_count }
    end
  end
end

#-------------------------------------------------------------------------------
# Tracks number of trades.
#-------------------------------------------------------------------------------
def pbStartTrade(pokemonIndex, newpoke, nickname, trainerName, trainerGender = 0)
  $stats.trade_count += 1
  myPokemon = $player.party[pokemonIndex]
  myPokemon.legacy_data[:trade_count] += 1
  yourPokemon = nil
  resetmoves = true
  if newpoke.is_a?(Pokemon)
    newpoke.owner = Pokemon::Owner.new_foreign(trainerName, trainerGender)
    yourPokemon = newpoke
    resetmoves = false
  else
    species_data = GameData::Species.try_get(newpoke)
    raise _INTL("Species {1} does not exist.", newpoke) if !species_data
    yourPokemon = Pokemon.new(species_data.id, myPokemon.level)
    yourPokemon.owner = Pokemon::Owner.new_foreign(trainerName, trainerGender)
  end
  yourPokemon.name          = nickname
  yourPokemon.obtain_method = 2
  yourPokemon.reset_moves if resetmoves
  yourPokemon.record_first_moves
  yourPokemon.legacy_data[:trade_count] += 1
  pbFadeOutInWithMusic do
    evo = PokemonTrade_Scene.new
    evo.pbStartScreen(myPokemon, yourPokemon, $player.name, trainerName)
    evo.pbTrade
    evo.pbEndScreen
  end
  $player.party[pokemonIndex] = yourPokemon
end

#-------------------------------------------------------------------------------
# Tracks opponents defeated.
#-------------------------------------------------------------------------------
class Battle::Battler
  alias legacy_pbEffectsOnMakingHit pbEffectsOnMakingHit
  def pbEffectsOnMakingHit(move, user, target)
    legacy_pbEffectsOnMakingHit(move, user, target)
    if target.opposes?(user) && target.damageState.calcDamage > 0 && target.fainted?
      user.pokemon.legacy_data[:defeated_count] += 1
    end
  end
  
#-------------------------------------------------------------------------------
# Tracks number of times fainted.
#-------------------------------------------------------------------------------
  alias legacy_pbFaint pbFaint
  def pbFaint(showMessage = true)
    preFainted = pbOwnedByPlayer? && fainted? && !@fainted
    legacy_pbFaint(showMessage)
    @pokemon.legacy_data[:fainted_count] += 1 if preFainted
  end
end

#-------------------------------------------------------------------------------
# Tracks supereffective hits dealt.
#-------------------------------------------------------------------------------
class Battle::Move
  alias legacy_pbEffectivenessMessage pbEffectivenessMessage
  def pbEffectivenessMessage(user, target, numTargets = 1)
    legacy_pbEffectivenessMessage(user, target, numTargets = 1)
    return if self.is_a?(Battle::Move::FixedDamageMove)
    return if target.damageState.disguise || target.damageState.iceFace
    if Effectiveness.super_effective?(target.damageState.typeMod)
      user.pokemon.legacy_data[:supereff_count] += 1
    end
  end

#-------------------------------------------------------------------------------
# Tracks critical hits dealt.
#-------------------------------------------------------------------------------
  alias legacy_pbHitEffectivenessMessages pbHitEffectivenessMessages
  def pbHitEffectivenessMessages(user, target, numTargets = 1)
    legacy_pbHitEffectivenessMessages(user, target, numTargets = 1)
    return if target.damageState.disguise || target.damageState.iceFace
    if target.damageState.critical
      user.pokemon.legacy_data[:critical_count] += 1
    end
  end
end

#-------------------------------------------------------------------------------
# Tracks number of times retreated.
#-------------------------------------------------------------------------------
class Battle
  alias legacy_pbRun pbRun
  def pbRun(idxBattler, duringBattle = false)
    ret = legacy_pbRun(idxBattler, duringBattle)
    pkmn = @battlers[idxBattler].pokemon
    pkmn.legacy_data[:retreat_count] += 1 if ret == 1 && !pkmn.fainted?
    return ret
  end
  
  alias legacy_pbMessageOnRecall pbMessageOnRecall
  def pbMessageOnRecall(battler)
    legacy_pbMessageOnRecall(battler)
    if battler.pbOwnedByPlayer?
      battler.pokemon.legacy_data[:retreat_count] += 1
    end
  end
  
#-------------------------------------------------------------------------------
# Tracks a variety of statistics.
#-------------------------------------------------------------------------------
  alias legacy_pbEndOfBattle pbEndOfBattle
  def pbEndOfBattle
    ret = legacy_pbEndOfBattle
    case ret
    when 1
      #-------------------------------------------------------------------------
      # Tracks trainer and Gym Leader battle victories.
      #-------------------------------------------------------------------------
      if trainerBattle?
        @opponent.each_with_index do |trainer, i|
          ttype = trainer.trainer_type
          tname = GameData::TrainerType.get(ttype).name
          pbParty(0).each_with_index do |pkmn, i|
            next if !pkmn || pkmn.egg?
            pkmn.legacy_data[:trainer_count] += 1
            if tname == _INTL("Gym Leader")
              pkmn.legacy_data[:leader_count] += 1
            end
          end
        end
      #-------------------------------------------------------------------------
      # Tracks wild legendary battle victories. (defeated)
      #-------------------------------------------------------------------------
      else
        pbParty(1).each do |foe|
          sp_data = foe.species_data
          if sp_data.has_flag?("Legendary") || sp_data.has_flag?("Mythical")
            pbParty(0).each_with_index do |pkmn, i|
              next if !pkmn || pkmn.egg?
              pkmn.legacy_data[:legend_count] += 1
            end
          end
        end
      end
    when 2, 5
      #-------------------------------------------------------------------------
      # Tracks total draws/losses.
      #-------------------------------------------------------------------------
      pbParty(0).each_with_index do |pkmn, i|
        next if !pkmn || pkmn.egg?
        pkmn.legacy_data[:loss_count] += 1
      end
    end
    return ret
  end
end

#-------------------------------------------------------------------------------
# Tracks wild legendary battle victories. (captured)
#-------------------------------------------------------------------------------
module Battle::CatchAndStoreMixin
  alias legacy_pbRecordAndStoreCaughtPokemon pbRecordAndStoreCaughtPokemon
  def pbRecordAndStoreCaughtPokemon
    @caughtPokemon.each do |caught|
      sp_data = caught.species_data
      if sp_data.has_flag?("Legendary") || sp_data.has_flag?("Mythical")
        pbParty(0).each_with_index do |pkmn, i|
          next if !pkmn || pkmn.egg?
          pkmn.legacy_data[:legend_count] += 1
        end
      end
    end
    legacy_pbRecordAndStoreCaughtPokemon
  end
end

#-------------------------------------------------------------------------------
# Tracks inductions into Hall of Fame.
#-------------------------------------------------------------------------------
alias legacy_pbHallOfFameEntry pbHallOfFameEntry
def pbHallOfFameEntry
  legacy_pbHallOfFameEntry
  $player.pokemon_party.each do |pkmn|
    pkmn.legacy_data[:champion_count] += 1
  end
end

#-------------------------------------------------------------------------------
# Tracks time spent in party.
#-------------------------------------------------------------------------------
class Player < Trainer
  def update_party_time
    @party.each { |pkmn| pkmn.update_party_time }
  end

  def last_update_time(time = nil)
    time = System.uptime if !time
    @party.each { |pkmn| pkmn.last_update_time = time }
  end
end

#-------------------------------------------------------------------------------
# Recalculates party time when the v22 pause menu or storage UI is opened.
# A process ID is stored with each timestamp so old saved uptime values are
# reset safely after the game is restarted.
#-------------------------------------------------------------------------------
class UI::PauseMenu
  alias epui_legacy_main main
  def main
    $player.update_party_time if $player
    epui_legacy_main
  ensure
    $player.last_update_time(System.uptime) if $player
  end
end

class UI::PokemonStorage
  alias epui_legacy_main main
  def main
    $player.update_party_time if $player
    epui_legacy_main
  ensure
    $player.last_update_time(System.uptime) if $player
  end
end

#-------------------------------------------------------------------------------
# Recalculates party time when depositing/withdrawing at the Day Care.
# Wrap the v22 implementations instead of replacing their behavior.
#-------------------------------------------------------------------------------
class DayCare
  class << self
    alias epui_legacy_deposit deposit
    def deposit(party_index)
      pkmn = $player.party[party_index]
      if pkmn
        pkmn.update_party_time
        pkmn.last_update_time = System.uptime
      end
      epui_legacy_deposit(party_index)
    end

    alias epui_legacy_withdraw withdraw
    def withdraw(index)
      pkmn = $PokemonGlobal.day_care[index].pokemon
      epui_legacy_withdraw(index)
      pkmn.last_update_time = System.uptime if pkmn
    end
  end
end


#===============================================================================
# Pokemon data.
#===============================================================================
class Pokemon
  #-----------------------------------------------------------------------------
  # Shiny leaf data.
  #-----------------------------------------------------------------------------
  attr_accessor :shiny_leaf
  
  def shiny_leaf;   return @shiny_leaf || 0; end
  def shiny_leaf?;  return shiny_leaf > 0;   end
  def shiny_crown?; return shiny_leaf == 6;  end
  
  def shiny_leaf=(value)
    @shiny_leaf = value.clamp(0, 6)
  end
  
  #-----------------------------------------------------------------------------
  # Tracks time spent in party.
  #-----------------------------------------------------------------------------
  def last_update_time
    return @last_update_time || 0.0
  end

  def last_update_time=(value)
    @last_update_time = value
    @last_update_pid = Process.pid
  end

  def update_party_time
    now = System.uptime
    # System.uptime resets whenever the game process restarts. Avoid recording
    # a huge/negative interval from a timestamp saved by a previous process.
    if @last_update_pid != Process.pid
      self.last_update_time = now
      return
    end
    elapsed = now - last_update_time
    legacy_data[:party_time] += elapsed if elapsed > 0
  end
  
  #-----------------------------------------------------------------------------
  # Legacy data.
  #-----------------------------------------------------------------------------
  def legacy_data
    resetLegacyData if !@legacy_data
    return @legacy_data
  end
  
  def resetLegacyData
    @legacy_data = {
      :party_time     => 0,
      :item_count     => 0,
      :move_count     => 0,
      :egg_count      => 0,
      :trade_count    => 0,
      :defeated_count => 0,
      :fainted_count  => 0,
      :supereff_count => 0,
      :critical_count => 0,
      :retreat_count  => 0,
      :trainer_count  => 0,
      :leader_count   => 0,
      :legend_count   => 0,
      :champion_count => 0,
      :loss_count     => 0
    }
  end
  
  #-----------------------------------------------------------------------------
  # Initializes new data.
  #-----------------------------------------------------------------------------
  alias enhanced_initialize initialize  
  def initialize(*args)
    enhanced_initialize(*args)
    @shiny_leaf = 0
    @last_update_time = System.uptime
    @last_update_pid = Process.pid
    resetLegacyData
  end
end