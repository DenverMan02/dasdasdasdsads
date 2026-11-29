#===============================================================================
# denverplugin - Gen 1ification
#===============================================================================
# Generation I's Hyper Beam exception:
# If a move using the AttackAndSkipNextTurn function code knocks out a target,
# the user skips the recharge turn.
#
# This is attached to the shared move function code, not individual move IDs.
# It therefore applies to Hyper Beam, Roar of Time, Giga Impact, Eternabeam,
# and any other move configured with FunctionCode = AttackAndSkipNextTurn.
#
# The native recharge behavior is otherwise preserved.
#===============================================================================

class Battle::Move::AttackAndSkipNextTurn < Battle::Move
  # Move objects may be reused, so reset the KO flag at the start of each use.
  alias denverplugin_gen1ification_native_pbOnStartUse pbOnStartUse
  def pbOnStartUse(user, targets)
    @denverplugin_gen1ification_target_fainted = false
    denverplugin_gen1ification_native_pbOnStartUse(user, targets)
  end

  # This hook runs after damage is applied and before pbEffectGeneral applies
  # the recharge effect. A fainted target means this hit knocked it out.
  alias denverplugin_gen1ification_native_pbEffectAgainstTarget pbEffectAgainstTarget
  def pbEffectAgainstTarget(user, target)
    @denverplugin_gen1ification_target_fainted = true if target.fainted?
    denverplugin_gen1ification_native_pbEffectAgainstTarget(user, target)
  end

  # Keep Essentials' native recharge behavior unless this move knocked out
  # at least one target.
  alias denverplugin_gen1ification_native_pbEffectGeneral pbEffectGeneral
  def pbEffectGeneral(user)
    return if @denverplugin_gen1ification_target_fainted
    denverplugin_gen1ification_native_pbEffectGeneral(user)
  end
end
