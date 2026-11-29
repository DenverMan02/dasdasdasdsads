#===============================================================================
# denverplugin [004] Natures - HP stat support
#===============================================================================
# Essentials normally excludes HP from its nature multiplier. Apply the nature
# percentage to the already-calculated maximum HP instead, preserving the
# native HP formula and its special Shedinja handling.
module DenverPlugin
  module NatureHPModifier
    def calcHP(base, level, iv, ev)
      calculated_hp = super
      return calculated_hp if base == 1   # Shedinja always has 1 HP.
      nature = nature_for_stats
      hp_change = nature&.stat_changes&.find { |change| change[0] == :HP }
      return calculated_hp if !hp_change || hp_change[1] == 0
      multiplier = [100 + hp_change[1], 0].max
      modified_hp = (calculated_hp * multiplier) / 100
      return [modified_hp, 1].max
    end
  end
end

Pokemon.prepend(DenverPlugin::NatureHPModifier)
