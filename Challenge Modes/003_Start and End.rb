#-------------------------------------------------------------------------------
# Record the Monotype run against the numbered Hall of Fame entry.
# The Hall of Fame's saveHallEntry method first saves the team and increments
# hallOfFameLastNumber. Record the challenge against that exact number.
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
