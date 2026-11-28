#===============================================================================
# Wild Boss Attributes - Essentials v22 compatibility layer.
#
# The original DBK implementation was written against v21.1 method layouts.
# This version wraps only the v22 methods verified in the exported scripts and
# keeps all boss attributes inert unless they are explicitly assigned.
#===============================================================================

#===============================================================================
# Pokémon properties.
#===============================================================================
class Pokemon
  attr_accessor :hp_level
  attr_writer :immunities

  # HP values used by UI/raid systems that display normalized boss HP.
  def real_hp
    return (@hp / hp_boost).floor
  end

  def real_totalhp
    return (@totalhp / hp_boost).floor
  end

  def immunities
    return @immunities || []
  end

  # A value of 1 or less means normal HP. Higher values multiply calculated
  # maximum HP while individual damage/healing amounts are scaled accordingly.
  def hp_level
    return @hp_level || 0
  end

  def hp_boost
    return [1, hp_level].max
  end

  # Keep Essentials v22's own HP formula (including its generation/settings
  # behavior) and apply the boss multiplier afterward.
  alias dbk_v22_calcHP calcHP
  def calcHP(base, level, iv, ev)
    hp = dbk_v22_calcHP(base, level, iv, ev)
    return 1 if base == 1
    return hp * hp_boost
  end
end

#===============================================================================
# Battler properties.
#===============================================================================
class Battle::Battler
  def real_hp
    return @pokemon&.real_hp
  end

  def real_totalhp
    return @pokemon&.real_totalhp
  end

  # Whether an optional raid-capture integration has temporarily disabled
  # normal boss interactions.
  def dbk_raid_capture_mode?
    return @battle.respond_to?(:raidCaptureMode) && @battle.raidCaptureMode
  end

  # Resolve the active HP multiplier. Dynamax integrations may provide their
  # own temporary multiplier; otherwise use the Pokémon's DBK HP setting.
  def dbk_hp_scaling_factor
    if respond_to?(:dynamax?) && dynamax? && respond_to?(:dynamax_boost)
      return [dynamax_boost, 1].max
    end
    return [@pokemon&.hp_boost || 1, 1].max
  end
  private :dbk_raid_capture_mode?, :dbk_hp_scaling_factor

  # Scale incoming damage so a boss with multiplied maximum HP does not also
  # take multiplied damage. Perish Song's final tick bypasses this scaling.
  alias dbk_v22_pbReduceHP pbReduceHP
  def pbReduceHP(*args)
    if @effects[PBEffects::PerishSongUser] >= 0 &&
       @effects[PBEffects::PerishSong] == 0
      @stopBoostedHPScaling = true
    end
    if !@stopBoostedHPScaling
      factor = dbk_hp_scaling_factor
      args[0] = (args[0].to_f / factor).round if factor > 1
    end
    ret = dbk_v22_pbReduceHP(*args)
    @stopBoostedHPScaling = false
    return ret
  end

  alias dbk_v22_pbRecoverHP pbRecoverHP
  def pbRecoverHP(*args)
    if !@stopBoostedHPScaling
      factor = dbk_hp_scaling_factor
      args[0] = (args[0].to_f / factor).round if factor > 1
    end
    ret = dbk_v22_pbRecoverHP(*args)
    @stopBoostedHPScaling = false
    return ret
  end

  alias dbk_v22_pbRecoverHPFromDrain pbRecoverHPFromDrain
  def pbRecoverHPFromDrain(*args)
    @stopBoostedHPScaling = true
    begin
      return dbk_v22_pbRecoverHPFromDrain(*args)
    ensure
      @stopBoostedHPScaling = false
    end
  end

  # A raid boss is an opposing, single-position Pokémon with the RAIDBOSS
  # immunity flag. Other immunity flags can be queried independently.
  def isRaidBoss?
    return false if idxOwnSide == 0
    return false if @battle.pbSideBattlerCount(@index) > 1
    return @pokemon&.immunities&.include?(:RAIDBOSS) || false
  end

  def hasBossImmunity?(*immunities)
    return true if isRaidBoss?
    return true if respond_to?(:hasRaidShield?) && hasRaidShield?
    return false if immunities.empty?
    return immunities.any? { |immunity| @pokemon&.immunities&.include?(immunity) }
  end

  # Bosses with PPLOSS immunity keep their move PP. The old DBK Power Move PP
  # bookkeeping was tied to v21.1's special-action implementation and is not
  # carried over here.
  alias dbk_v22_pbReducePP pbReducePP
  def pbReducePP(move)
    return true if @pokemon && @pokemon.immunities.include?(:PPLOSS)
    return dbk_v22_pbReducePP(move)
  end

  # Primary status immunities.
  alias dbk_v22_pbCanInflictStatus? pbCanInflictStatus?
  def pbCanInflictStatus?(newStatus, user, showMessages, move = nil, ignoreStatus = false)
    return false if fainted?
    return false if dbk_raid_capture_mode?
    self_inflicted = (user && user.index == @index)
    flags = @pokemon&.immunities || []
    if (flags.include?(:ALLSTATUS) || flags.include?(newStatus)) &&
       !self_inflicted && !ignoreStatus
      msg = case newStatus
            when :SLEEP     then _INTL("{1} is completely immune to being put to sleep!", pbThis)
            when :POISON    then _INTL("{1} is completely immune to poisoning!", pbThis)
            when :BURN      then _INTL("{1} is completely immune to burns!", pbThis)
            when :PARALYSIS then _INTL("{1} is completely immune to paralysis!", pbThis)
            when :FROZEN    then _INTL("{1} is completely immune to being frozen!", pbThis)
            when :FROSTBITE then _INTL("{1} is completely immune to frostbite!", pbThis)
            when :DROWSY    then _INTL("{1} is completely immune to becoming drowsy!", pbThis)
            end
      @battle.pbDisplay(msg) if showMessages && msg
      return false
    end
    return dbk_v22_pbCanInflictStatus?(newStatus, user, showMessages, move, ignoreStatus)
  end

  alias dbk_v22_pbCanSynchronizeStatus? pbCanSynchronizeStatus?
  def pbCanSynchronizeStatus?(newStatus, user)
    return false if dbk_raid_capture_mode?
    flags = @pokemon&.immunities || []
    return false if flags.include?(:ALLSTATUS) || flags.include?(newStatus)
    return dbk_v22_pbCanSynchronizeStatus?(newStatus, user)
  end

  alias dbk_v22_pbCanSleepYawn? pbCanSleepYawn?
  def pbCanSleepYawn?
    return false if dbk_raid_capture_mode?
    flags = @pokemon&.immunities || []
    return false if flags.include?(:ALLSTATUS) || flags.include?(:SLEEP)
    return dbk_v22_pbCanSleepYawn?
  end

  # Secondary status immunities.
  alias dbk_v22_pbCanConfuse? pbCanConfuse?
  def pbCanConfuse?(*args)
    return false if fainted? || dbk_raid_capture_mode?
    flags = @pokemon&.immunities || []
    if flags.include?(:ALLSTATUS) || flags.include?(:CONFUSED)
      show_messages = (args.length > 1) ? args[1] : true
      @battle.pbDisplay(_INTL("{1} is completely immune to confusion!", pbThis)) if show_messages
      return false
    end
    return dbk_v22_pbCanConfuse?(*args)
  end

  alias dbk_v22_pbCanAttract? pbCanAttract?
  def pbCanAttract?(user, showMessages = true)
    return false if fainted? || !user || user.fainted? || dbk_raid_capture_mode?
    flags = @pokemon&.immunities || []
    if flags.include?(:ALLSTATUS) || flags.include?(:ATTRACT)
      @battle.pbDisplay(_INTL("{1} is completely immune to infatuation!", pbThis)) if showMessages
      return false
    end
    return dbk_v22_pbCanAttract?(user, showMessages)
  end

  # Flinch immunity and stat-drop immunity.
  alias dbk_v22_pbFlinch pbFlinch
  def pbFlinch(user = nil)
    return false if respond_to?(:dynamax?) && dynamax?
    return false if @pokemon && @pokemon.immunities.include?(:FLINCH)
    return dbk_v22_pbFlinch(user)
  end

  alias dbk_v22_pbCanLowerStatStage? pbCanLowerStatStage?
  def pbCanLowerStatStage?(*args)
    return false if fainted? || dbk_raid_capture_mode?
    flags = @pokemon&.immunities || []
    user = args[1]
    if (!user || user.index != @index) && flags.include?(:STATDROPS) &&
       !hasActiveAbility?(:CONTRARY)
      @battle.pbDisplay(_INTL("{1} is completely immune to having its stats lowered!", pbThis)) if args[3]
      return false
    end
    return dbk_v22_pbCanLowerStatStage?(*args)
  end

  # Type-changing moves and indirect damage.
  alias dbk_v22_canChangeType? canChangeType?
  def canChangeType?
    return false if respond_to?(:tera?) && tera?
    return false if dbk_raid_capture_mode?
    return false if @pokemon && @pokemon.immunities.include?(:TYPECHANGE)
    return dbk_v22_canChangeType?
  end

  alias dbk_v22_takesIndirectDamage? takesIndirectDamage?
  def takesIndirectDamage?(showMsg = false)
    return false if fainted? || dbk_raid_capture_mode?
    if @pokemon && @pokemon.immunities.include?(:INDIRECT)
      @battle.pbDisplay(_INTL("{1} is completely immune to indirect damage!", pbThis)) if showMsg
      return false
    end
    return dbk_v22_takesIndirectDamage?(showMsg)
  end

  # Destiny Bond and Grudge cannot affect a target immune to OHKO or PP loss.
  alias dbk_v22_pbEffectsOnMakingHit pbEffectsOnMakingHit
  def pbEffectsOnMakingHit(move, user, target)
    if target.opposes?(user)
      flags = user.pokemon&.immunities || []
      if target.effects[PBEffects::Grudge] && target.fainted? &&
         flags.include?(:PPLOSS)
        target.effects[PBEffects::Grudge] = false
      end
      if target.effects[PBEffects::DestinyBond] && target.fainted? &&
         ((user.respond_to?(:dynamax?) && user.dynamax?) || user.hasBossImmunity?(:OHKO))
        target.effects[PBEffects::DestinyBond] = false
      end
    end
    return dbk_v22_pbEffectsOnMakingHit(move, user, target)
  end

  alias dbk_v22_unlosableItem? unlosableItem?
  def unlosableItem?(check_item)
    return true if check_item && dbk_raid_capture_mode?
    return true if check_item && @pokemon && @pokemon.immunities.include?(:ITEMREMOVAL)
    return dbk_v22_unlosableItem?(check_item)
  end

  alias dbk_v22_unstoppableAbility? unstoppableAbility?
  def unstoppableAbility?(ability = nil)
    return true if dbk_raid_capture_mode?
    return true if @pokemon && @pokemon.immunities.include?(:ABILITYREMOVAL)
    return dbk_v22_unstoppableAbility?(ability)
  end
end

#===============================================================================
# Battle properties.
#===============================================================================
class Battle
  # Escape checks must inspect the opposing Pokémon, not the battler attempting
  # to flee. A RAIDBOSS is automatically treated as ESCAPE-immune.
  def dbk_escape_blocked_by_boss?(idxBattler)
    battler = @battlers[idxBattler]
    return false if !battler || battler.opposes?
    return allOtherSideBattlers(idxBattler).any? { |opponent| opponent.hasBossImmunity?(:ESCAPE) }
  end
  private :dbk_escape_blocked_by_boss?

  alias dbk_v22_pbCanRun? pbCanRun?
  def pbCanRun?(idxBattler)
    return false if dbk_escape_blocked_by_boss?(idxBattler)
    return dbk_v22_pbCanRun?(idxBattler)
  end

  # Essentials v22's actual Run command is handled by pbRun, which does not
  # call pbCanRun?. Block the action here as well so the restriction is real.
  alias dbk_v22_pbRun pbRun
  def pbRun(idxBattler, duringBattle = false)
    if dbk_escape_blocked_by_boss?(idxBattler)
      pbDisplayPaused(_INTL("You can't escape!"))
      return 0
    end
    return dbk_v22_pbRun(idxBattler, duringBattle)
  end

  def raidBattle?
    return allOtherSideBattlers.any? { |b| b.isRaidBoss? }
  end
end

#===============================================================================
# Move failure checks for effects that boss immunities explicitly block.
#===============================================================================
class Battle::Move
  alias dbk_v22_pbMoveFailedAromaVeil? pbMoveFailedAromaVeil?
  def pbMoveFailedAromaVeil?(user, target, showMessage = true)
    if target.pokemon && target.pokemon.immunities.include?(:DISABLE)
      @battle.pbDisplay(
        _INTL("{1} is completely immune to effects that may disable its moves!", target.pbThis)
      ) if showMessage
      return true
    end
    return dbk_v22_pbMoveFailedAromaVeil?(user, target, showMessage)
  end
end
