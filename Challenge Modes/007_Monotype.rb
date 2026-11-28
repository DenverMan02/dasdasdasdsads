#-------------------------------------------------------------------------------
# Enforce Monotype restrictions in battle and when receiving Pokémon.
#-------------------------------------------------------------------------------
class Battle
  alias_method :challenge_modes_original_pbCanSwitchIn?, :pbCanSwitchIn? unless method_defined?(:challenge_modes_original_pbCanSwitchIn?)

  def pbCanSwitchIn?(idxBattler, idxParty, party_screen = nil)
    return false if !challenge_modes_original_pbCanSwitchIn?(idxBattler, idxParty, party_screen)
    return true if !ChallengeModes.on?(:MONOTYPE_MODE)
    return true if idxParty < 0
    return true if !pbOwnedByPlayer?(idxBattler)

    pokemon = pbParty(idxBattler)[idxParty]
    return true if !pokemon || ChallengeModes.valid_monotype_battle?(pokemon)

    type_name = GameData::Type.get($PokemonGlobal.challenge_monotype_type).name
    party_screen&.show_message(_INTL("The Monotype Challenge only allows {1}-type Pokémon in battle.", type_name))
    return false
  end

  # Reject an invalid capture target before Essentials registers the item.
  # In v22, pbRegisterItem consumes Poké Balls immediately, and the command
  # phase treats a successfully registered ball as the player's whole turn.
  alias_method :challenge_modes_original_pbRegisterItem, :pbRegisterItem unless method_defined?(:challenge_modes_original_pbRegisterItem)

  def pbRegisterItem(idxBattler, item, idxTarget = nil, idxMove = nil)
    if ChallengeModes.on?(:MONOTYPE_MODE) && item && GameData::Item.get(item).is_poke_ball?
      target = (idxTarget.is_a?(Integer)) ? @battlers[idxTarget] : nil
      target_pokemon = target&.pokemon
      if target_pokemon && !ChallengeModes.valid_monotype_catch?(target_pokemon)
        type_name = GameData::Type.get($PokemonGlobal.challenge_monotype_type).name
        # Store the warning for pbItemMenu to display after Essentials closes
        # the Bag. Returning true here makes its UI loop exit, but deliberately
        # does NOT register the action or consume the item.
        @challenge_modes_capture_rejection = [
          _INTL("The Monotype Challenge prevents you from catching {1}.", target_pokemon.species_data.name),
          _INTL("You can only obtain Pokémon that are {1}-type or can evolve into that type.", type_name)
        ]
        return true
      end
    end
    return challenge_modes_original_pbRegisterItem(idxBattler, item, idxTarget, idxMove)
  end

  # When pbRegisterItem flags an invalid capture, let Essentials close its Bag
  # screen first. Then show the warning on the battle scene and return false,
  # so the command phase asks the player to choose an action again.
  alias_method :challenge_modes_original_pbItemMenu, :pbItemMenu unless method_defined?(:challenge_modes_original_pbItemMenu)

  def pbItemMenu(idxBattler, firstAction)
    @challenge_modes_capture_rejection = nil
    ret = challenge_modes_original_pbItemMenu(idxBattler, firstAction)
    if @challenge_modes_capture_rejection
      @challenge_modes_capture_rejection.each { |message| pbDisplay(message) }
      @challenge_modes_capture_rejection = nil
      return false
    end
    return ret
  end

  alias_method :challenge_modes_original_pbThrowPokeBall, :pbThrowPokeBall unless method_defined?(:challenge_modes_original_pbThrowPokeBall)

  def pbThrowPokeBall(idxBattler, ball, *args)
    if ChallengeModes.on?(:MONOTYPE_MODE)
      battler = @battlers[idxBattler]
      battler = battler.pbDirectOpposing(true) if battler && !battler.opposes?
      battler = battler.allAllies[0] if battler && battler.fainted?
      if battler && battler.pokemon && !ChallengeModes.valid_monotype_catch?(battler.pokemon)
        type_name = GameData::Type.get($PokemonGlobal.challenge_monotype_type).name
        pbDisplay(_INTL("The Monotype Challenge prevents you from catching {1}.", battler.pokemon.species_data.name))
        pbDisplay(_INTL("You can only obtain Pokémon that are {1}-type or can evolve into that type.", type_name))
        return
      end
    end
    return challenge_modes_original_pbThrowPokeBall(idxBattler, ball, *args)
  end
end

#-------------------------------------------------------------------------------
# Block invalid gifts, eggs, and scripted Pokémon rewards.
#-------------------------------------------------------------------------------
alias challenge_modes_original_pbAddPokemon pbAddPokemon unless defined?(challenge_modes_original_pbAddPokemon)
def pbAddPokemon(pkmn, *args)
  return false if !ChallengeModes.allow_received_pokemon?(pkmn)
  return challenge_modes_original_pbAddPokemon(pkmn, *args)
end

alias challenge_modes_original_pbAddPokemonSilent pbAddPokemonSilent unless defined?(challenge_modes_original_pbAddPokemonSilent)
def pbAddPokemonSilent(pkmn, *args)
  return false if !ChallengeModes.allow_received_pokemon?(pkmn)
  return challenge_modes_original_pbAddPokemonSilent(pkmn, *args)
end

alias challenge_modes_original_pbAddToParty pbAddToParty unless defined?(challenge_modes_original_pbAddToParty)
def pbAddToParty(pkmn, *args)
  return false if !ChallengeModes.allow_received_pokemon?(pkmn)
  return challenge_modes_original_pbAddToParty(pkmn, *args)
end

alias challenge_modes_original_pbAddToPartySilent pbAddToPartySilent unless defined?(challenge_modes_original_pbAddToPartySilent)
def pbAddToPartySilent(pkmn, *args)
  return false if !ChallengeModes.allow_received_pokemon?(pkmn)
  return challenge_modes_original_pbAddToPartySilent(pkmn, *args)
end

alias challenge_modes_original_pbAddForeignPokemon pbAddForeignPokemon unless defined?(challenge_modes_original_pbAddForeignPokemon)
def pbAddForeignPokemon(pkmn, *args)
  return false if !ChallengeModes.allow_received_pokemon?(pkmn)
  return challenge_modes_original_pbAddForeignPokemon(pkmn, *args)
end

alias challenge_modes_original_pbGenerateEgg pbGenerateEgg unless defined?(challenge_modes_original_pbGenerateEgg)
def pbGenerateEgg(pkmn, *args)
  return false if !ChallengeModes.allow_received_pokemon?(pkmn)
  return challenge_modes_original_pbGenerateEgg(pkmn, *args)
end

def pbAddEgg(*args)
  return pbGenerateEgg(*args)
end

def pbGenEgg(*args)
  return pbGenerateEgg(*args)
end
