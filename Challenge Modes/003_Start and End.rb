#-------------------------------------------------------------------------------
# Begin a queued challenge once the player obtains a Poké Ball.
#-------------------------------------------------------------------------------
class PokemonBag
  alias_method :challenge_modes_original_add, :add unless method_defined?(:challenge_modes_original_add)

  def add(item, qty = 1)
    ret = challenge_modes_original_add(item, qty)
    return ret if !ret || !$PokemonGlobal || !$PokemonGlobal.challenge_qued
    item_data = GameData::Item.try_get(item)
    ChallengeModes.begin_challenge if item_data && item_data.is_poke_ball?
    return ret
  end
end

#-------------------------------------------------------------------------------
# Record the Monotype run against the numbered Hall of Fame entry.
# The project's Hall of Fame saves the party and increments
# hallOfFameLastNumber in HallOfFame_Scene#saveHallEntry.
#-------------------------------------------------------------------------------
if defined?(HallOfFame_Scene) && HallOfFame_Scene.method_defined?(:saveHallEntry)
  class HallOfFame_Scene
    alias_method :challenge_modes_original_saveHallEntry, :saveHallEntry unless method_defined?(:challenge_modes_original_saveHallEntry)

    def saveHallEntry
      ret = challenge_modes_original_saveHallEntry
      ChallengeModes.set_victory if ChallengeModes.on?(:MONOTYPE_MODE)
      return ret
    end
  end
else
  echoln("[Challenge Modes] Hall of Fame hook not installed; Monotype victories will not be recorded.")
end
