#===============================================================================
# Deluxe Battle Rules - Essentials v22 compatibility layer.
#
# This file extends Essentials v22's native battle-rule table. It deliberately
# does not replace Game_Temp#add_battle_rule, setBattleRule, or battle setup.
#===============================================================================

#-------------------------------------------------------------------------------
# Compatibility rule names.
#-------------------------------------------------------------------------------
class Game_Temp
  # DBK's original names for capture/Bag rules are retained as aliases to the
  # equivalent native Essentials v22 rules.
  BATTLE_RULES["alwayscapture"] = BATTLE_RULES.fetch("certaincapture")
  BATTLE_RULES["nobag"]         = BATTLE_RULES.fetch("disablebag")

  # DBK-specific rules that have no direct native v22 equivalent.
  BATTLE_RULES["nevercapture"] = [
    :dbk_never_capture,
    proc { |rules, _var| rules[:dbk_never_capture] = true }
  ]
  BATTLE_RULES["tutorialcapture"] = [
    :dbk_tutorial_capture,
    proc { |rules, _var| rules[:dbk_tutorial_capture] = true }
  ]
end

#-------------------------------------------------------------------------------
# Capture behavior.
#-------------------------------------------------------------------------------
module Battle::CatchAndStoreMixin
  # Return zero shakes for any attempted capture when neverCapture is active.
  # Otherwise preserve the full native v22 capture calculation, including
  # certainCapture and all ball-specific modifiers.
  alias dbk_v22_pbCaptureCalc pbCaptureCalc
  def pbCaptureCalc(*args)
    return 0 if @rules && @rules[:dbk_never_capture]
    return dbk_v22_pbCaptureCalc(*args)
  end

  # Tutorial captures still resolve as captures in battle, but are not recorded
  # in the Pokédex or stored in the player's party/PC.
  alias dbk_v22_pbRecordAndStoreCaughtPokemon pbRecordAndStoreCaughtPokemon
  def pbRecordAndStoreCaughtPokemon
    return if @rules && @rules[:dbk_tutorial_capture]
    dbk_v22_pbRecordAndStoreCaughtPokemon
  end
end
