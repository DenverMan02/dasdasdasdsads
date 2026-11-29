#===============================================================================
# denverplugin - Innate Abilities
#===============================================================================
# Species-defined Innates are permanent and active together with the normal
# ability. The normal ability slot remains fully compatible with Essentials.
#===============================================================================

# PBS support. Forms inherit the base species' Innates when the form omits the
# field; an explicit empty field overrides the inherited list.
module DenverPlugin
  module InnateAbilities
    module SpeciesSchema
      def schema(compiling_forms = false)
        ret = super(compiling_forms)
        ret["Innates"] = [:innate_abilities, "*e", :Ability]
        return ret
      end
    end
    module SpeciesData
      attr_reader :innate_abilities
      def initialize(hash)
        super
        @innate_abilities = hash[:innate_abilities]
      end
    end
  end
end
GameData::Species.singleton_class.prepend(DenverPlugin::InnateAbilities::SpeciesSchema)
GameData::Species.prepend(DenverPlugin::InnateAbilities::SpeciesData)

class Pokemon
  def innate_ability_ids
    data = species_data
    return [] if !data
    ids = data.innate_abilities
    if ids.nil? && data.form > 0
      base_data = GameData::Species.try_get(data.species)
      ids = base_data.innate_abilities if base_data
    end
    return [] if !ids
    return ids.compact.uniq.select { |id| GameData::Ability.exists?(id) }
  end

  def innate_abilities
    return innate_ability_ids.filter_map { |id| GameData::Ability.try_get(id) }
  end

  def hasInnateAbility?(check_ability = nil)
    ids = innate_ability_ids
    return !ids.empty? if check_ability.nil?
    check_ids = check_ability.is_a?(Array) ? check_ability : [check_ability]
    check_ids = check_ids.map { |ability| ability.respond_to?(:id) ? ability.id : ability }
    return ids.any? { |id| check_ids.include?(id) }
  end
end

module DenverPlugin
  module InnateAbilities
    module Battler
      # The currently executing Innate is exposed as the active context only.
      # The underlying @ability_id remains the normal mutable ability slot.
      def ability_id
        innate_id = instance_variable_get(:@denverplugin_triggering_ability_id)
        return innate_id if innate_id
        super
      end

      def ability
        return GameData::Ability.try_get(ability_id)
      end

      def innate_ability_ids
        return [] if !@pokemon || !@pokemon.respond_to?(:innate_ability_ids)
        return @pokemon.innate_ability_ids
      end

      def innate_abilities
        return innate_ability_ids.filter_map { |id| GameData::Ability.try_get(id) }
      end

      def hasActiveInnateAbility?(check_ability, ignore_fainted = false)
        return false if !abilityActive?(ignore_fainted, check_ability)
        check_ids = check_ability.is_a?(Array) ? check_ability : [check_ability]
        check_ids = check_ids.map { |ability| ability.respond_to?(:id) ? ability.id : ability }
        return innate_ability_ids.any? { |id| check_ids.include?(id) }
      end

      # Preserve Essentials' fainting, Gastro Acid and Neutralizing Gas rules.
      # An Innate Neutralizing Gas counts as this battler's own source of gas.
      def abilityActive?(ignore_fainted = false, check_ability = nil)
        return false if fainted? && !ignore_fainted
        return false if @effects[PBEffects::GastroAcid]
        own_gas = (@ability_id == :NEUTRALIZINGGAS) ||
                  innate_ability_ids.include?(:NEUTRALIZINGGAS)
        if check_ability != :NEUTRALIZINGGAS && !own_gas &&
           @battle.pbCheckGlobalAbility(:NEUTRALIZINGGAS)
          return false
        end
        return true
      end

      # Existing active ability checks now query both the normal ability and
      # every Innate. Ability assignment/replacement still affects only @ability_id.
      def hasActiveAbility?(check_ability, ignore_fainted = false)
        return false if !abilityActive?(ignore_fainted, check_ability)
        if check_ability.nil?
          return true if @ability_id || !innate_ability_ids.empty?
          return false
        end
        check_ids = check_ability.is_a?(Array) ? check_ability : [check_ability]
        check_ids = check_ids.map { |ability| ability.respond_to?(:id) ? ability.id : ability }
        return true if check_ids.include?(ability_id)
        return innate_ability_ids.any? { |id| check_ids.include?(id) }
      end

      def hasWorkingAbility(check_ability, ignore_fainted = false)
        return hasActiveAbility?(check_ability, ignore_fainted)
      end
      def hasWorkingAbility?(check_ability, ignore_fainted = false)
        return hasActiveAbility?(check_ability, ignore_fainted)
      end

      # Once-only ability records use the Innate currently in handler context.
      def withAbilityContext(selected_ability_id)
        previous_context = instance_variable_get(:@denverplugin_triggering_ability_id)
        instance_variable_set(:@denverplugin_triggering_ability_id, selected_ability_id)
        yield
      ensure
        instance_variable_set(:@denverplugin_triggering_ability_id, previous_context)
      end

      def markAbilityUsedThisSwitchIn(selected_ability_ids = ability_id)
        ids = selected_ability_ids.is_a?(Array) ? selected_ability_ids : [selected_ability_ids]
        used = @battle.abilitiesUsedPerSwitchIn[idxOwnSide][@pokemonIndex]
        ids.each { |id| used.push(id) if id && !used.include?(id) }
      end
      def abilityUsedThisSwitchIn?(selected_ability_ids = ability_id)
        ids = selected_ability_ids.is_a?(Array) ? selected_ability_ids : [selected_ability_ids]
        used = @battle.abilitiesUsedPerSwitchIn[idxOwnSide][@pokemonIndex]
        return ids.any? { |id| used.include?(id) }
      end
      def markAbilityUsedOnce(selected_ability_ids = ability_id)
        ids = selected_ability_ids.is_a?(Array) ? selected_ability_ids : [selected_ability_ids]
        used = @battle.abilitiesUsedOnce[idxOwnSide][@pokemonIndex]
        ids.each { |id| used.push(id) if id && !used.include?(id) }
      end
      def abilityUsedOnce?(selected_ability_ids = ability_id)
        ids = selected_ability_ids.is_a?(Array) ? selected_ability_ids : [selected_ability_ids]
        used = @battle.abilitiesUsedOnce[idxOwnSide][@pokemonIndex]
        return ids.any? { |id| used.include?(id) }
      end
    end
  end
end
Battle::Battler.prepend(DenverPlugin::InnateAbilities::Battler)

# Current ability handler first, followed by all Innates in PBS order.
module DenverPlugin
  module InnateAbilities
    module AbilityHandlerDispatch
      TABLE_OWNER_ARGUMENT_INDEX = {
        Battle::AbilityEffects::SpeedCalc => 0,
        Battle::AbilityEffects::WeightCalc => 0,
        Battle::AbilityEffects::Trace => 0,
        Battle::AbilityEffects::OnHPDroppedBelowHalf => 0,
        Battle::AbilityEffects::StatusCheckNonIgnorable => 0,
        Battle::AbilityEffects::StatusImmunity => 0,
        Battle::AbilityEffects::StatusImmunityNonIgnorable => 0,
        Battle::AbilityEffects::StatusImmunityFromAlly => 2,
        Battle::AbilityEffects::OnStatusInflicted => 0,
        Battle::AbilityEffects::OnDealingStatus => 0,
        Battle::AbilityEffects::StatusCure => 0,
        Battle::AbilityEffects::StatLossImmunity => 0,
        Battle::AbilityEffects::StatLossImmunityNonIgnorable => 0,
        Battle::AbilityEffects::StatLossImmunityFromAlly => 0,
        Battle::AbilityEffects::OnStatGain => 0,
        Battle::AbilityEffects::OnStatLoss => 0,
        Battle::AbilityEffects::CopyStatChanges => 0,
        Battle::AbilityEffects::PriorityChange => 0,
        Battle::AbilityEffects::PriorityBracketChange => 0,
        Battle::AbilityEffects::PriorityBracketUse => 0,
        Battle::AbilityEffects::OnFlinch => 0,
        Battle::AbilityEffects::MoveBlocking => 0,
        Battle::AbilityEffects::MoveImmunity => 1,
        Battle::AbilityEffects::ModifyMoveBaseType => 0,
        Battle::AbilityEffects::AccuracyCalcFromUser => 1,
        Battle::AbilityEffects::AccuracyCalcFromAlly => 5,
        Battle::AbilityEffects::AccuracyCalcFromTarget => 2,
        Battle::AbilityEffects::DamageCalcFromUser => 0,
        Battle::AbilityEffects::DamageCalcFromAlly => 6,
        Battle::AbilityEffects::DamageCalcFromTarget => 1,
        Battle::AbilityEffects::DamageCalcFromTargetNonIgnorable => 1,
        Battle::AbilityEffects::DamageCalcFromTargetAlly => 6,
        Battle::AbilityEffects::CriticalCalcFromUser => 0,
        Battle::AbilityEffects::CriticalCalcFromTarget => 1,
        Battle::AbilityEffects::OnTargetedForHit => 1,
        Battle::AbilityEffects::OnBeingHit => 1,
        Battle::AbilityEffects::OnDealingHit => 0,
        Battle::AbilityEffects::OnEndOfUsingMove => 0,
        Battle::AbilityEffects::AfterMoveUseFromTarget => 0,
        Battle::AbilityEffects::EndOfRoundWeather => 1,
        Battle::AbilityEffects::EndOfRoundHealing => 0,
        Battle::AbilityEffects::EndOfRoundEffect => 0,
        Battle::AbilityEffects::EndOfRoundGainItem => 0,
        Battle::AbilityEffects::CertainSwitching => 0,
        Battle::AbilityEffects::TrappingByTarget => 1,
        Battle::AbilityEffects::OnSwitchInNeutralizingGas => 0,
        Battle::AbilityEffects::OnSwitchInUnnerve => 0,
        Battle::AbilityEffects::OnSwitchIn => 0,
        Battle::AbilityEffects::OnSwitchInDelayed => 0,
        Battle::AbilityEffects::OnSwitchOut => 0,
        Battle::AbilityEffects::ChangeOnBattlerFainting => 0,
        Battle::AbilityEffects::OnBattlerFainting => 0,
        Battle::AbilityEffects::OnWeatherChange => 0,
        Battle::AbilityEffects::OnTerrainChange => 0,
        Battle::AbilityEffects::OnIntimidated => 0,
        Battle::AbilityEffects::CertainEscapeFromBattle => 0
      }

      BOOLEAN_RETURN_TABLES = [
        Battle::AbilityEffects::OnHPDroppedBelowHalf,
        Battle::AbilityEffects::StatusCheckNonIgnorable,
        Battle::AbilityEffects::StatusImmunity,
        Battle::AbilityEffects::StatusImmunityNonIgnorable,
        Battle::AbilityEffects::StatusImmunityFromAlly,
        Battle::AbilityEffects::StatLossImmunity,
        Battle::AbilityEffects::StatLossImmunityNonIgnorable,
        Battle::AbilityEffects::StatLossImmunityFromAlly,
        Battle::AbilityEffects::MoveBlocking,
        Battle::AbilityEffects::MoveImmunity,
        Battle::AbilityEffects::CertainSwitching,
        Battle::AbilityEffects::TrappingByTarget,
        Battle::AbilityEffects::CertainEscapeFromBattle
      ]
      NON_IGNORABLE_TABLES = [
        Battle::AbilityEffects::StatusCheckNonIgnorable,
        Battle::AbilityEffects::StatusImmunityNonIgnorable,
        Battle::AbilityEffects::StatLossImmunityNonIgnorable
      ]
      CHAIN_ARGUMENT_INDEX = {
        Battle::AbilityEffects::SpeedCalc => 1,
        Battle::AbilityEffects::WeightCalc => 1,
        Battle::AbilityEffects::PriorityChange => 2,
        Battle::AbilityEffects::ModifyMoveBaseType => 2,
        Battle::AbilityEffects::CriticalCalcFromUser => 3,
        Battle::AbilityEffects::CriticalCalcFromTarget => 3
      }
      ADDITIVE_RETURN_TABLES = [Battle::AbilityEffects::PriorityBracketChange]

      def trigger(ability_id, *args)
        owner_index = TABLE_OWNER_ARGUMENT_INDEX[self]
        owner = owner_index ? args[owner_index] : nil
        base_result = super
        return base_result if !owner || !owner.respond_to?(:innate_ability_ids)
        innate_ids = owner.innate_ability_ids
        return base_result if innate_ids.empty?
        if !NON_IGNORABLE_TABLES.include?(self) && !owner.abilityActive?
          return base_result
        end

        requested_id = ability_id.respond_to?(:id) ? ability_id.id : ability_id
        normal_id = owner.instance_variable_get(:@ability_id)
        result = base_result
        bool_true = (base_result == true)
        bool_seen = (base_result == true || base_result == false)
        additive_total = base_result.is_a?(Numeric) ? base_result : 0
        additive_seen = base_result.is_a?(Numeric)
        chain_index = CHAIN_ARGUMENT_INDEX[self]
        handler_args = args.dup

        innate_ids.each do |innate_id|
          next if innate_id == requested_id || innate_id == normal_id
          next if !self[innate_id]
          previous_context = owner.instance_variable_get(:@denverplugin_triggering_ability_id)
          owner.instance_variable_set(:@denverplugin_triggering_ability_id, innate_id)
          begin
            innate_result = super(innate_id, *handler_args)
          ensure
            owner.instance_variable_set(:@denverplugin_triggering_ability_id, previous_context)
          end

          if BOOLEAN_RETURN_TABLES.include?(self)
            if innate_result == true || innate_result == false
              bool_seen = true
              bool_true ||= innate_result
            end
          elsif ADDITIVE_RETURN_TABLES.include?(self)
            if innate_result.is_a?(Numeric)
              additive_total += innate_result
              additive_seen = true
            end
          else
            result = innate_result if !innate_result.nil?
            handler_args[chain_index] = innate_result if chain_index && !innate_result.nil?
          end
        end

        return true if BOOLEAN_RETURN_TABLES.include?(self) && bool_true
        return false if BOOLEAN_RETURN_TABLES.include?(self) && bool_seen
        return additive_total if ADDITIVE_RETURN_TABLES.include?(self) && additive_seen
        return result
      end
    end
  end
end
AbilityHandlerHash.prepend(DenverPlugin::InnateAbilities::AbilityHandlerDispatch)

# Ally handlers need the precise battler which owns the Innate.
module DenverPlugin
  module InnateAbilities
    module AllyHandlerOwners
      def triggerStatusImmunityFromAlly(ability, battler, status, bearer = nil)
        return super(ability, battler, status) if !bearer
        Battle::AbilityEffects::StatusImmunityFromAlly.trigger(ability, battler, status, bearer)
      end
      def triggerAccuracyCalcFromAlly(ability, modifiers, user, target, move, type, bearer = nil)
        return super(ability, modifiers, user, target, move, type) if !bearer
        Battle::AbilityEffects::AccuracyCalcFromAlly.trigger(ability, modifiers, user, target, move, type, bearer)
      end
      def triggerDamageCalcFromAlly(ability, user, target, move, multipliers, power, type, bearer = nil)
        return super(ability, user, target, move, multipliers, power, type) if !bearer
        Battle::AbilityEffects::DamageCalcFromAlly.trigger(ability, user, target, move, multipliers, power, type, bearer)
      end
      def triggerDamageCalcFromTargetAlly(ability, user, target, move, multipliers, power, type, bearer = nil)
        return super(ability, user, target, move, multipliers, power, type) if !bearer
        Battle::AbilityEffects::DamageCalcFromTargetAlly.trigger(ability, user, target, move, multipliers, power, type, bearer)
      end
    end
  end
end
Battle::AbilityEffects.singleton_class.prepend(DenverPlugin::InnateAbilities::AllyHandlerOwners)

class Battle
  alias denverplugin_innates_native_pbAllActiveAbilities pbAllActiveAbilities
  def pbAllActiveAbilities
    ret = denverplugin_innates_native_pbAllActiveAbilities
    allBattlers.each do |battler|
      next if !battler || !battler.abilityActive?
      ret.concat(battler.innate_ability_ids)
    end
    return ret.uniq
  end
end
