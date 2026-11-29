#===============================================================================
# denverplugin [004] Natures - HP stat support
#===============================================================================
# Essentials normally excludes HP from its nature multiplier. Apply the nature
# percentage after the normal stat recalculation has completed. Doing this in
# calc_stats, rather than wrapping calcHP, is important for compatibility with
# plugins such as DBK Wild Boss Attributes that alias and extend calcHP.
module DenverPlugin
  module NatureHPModifier
    def calc_stats
      super
      return if !@totalhp || @totalhp <= 0

      nature = nature_for_stats
      hp_change = nature&.stat_changes&.find { |change| change[0] == :HP }
      return if !hp_change || hp_change[1] == 0

      # Apply the nature percentage to the maximum HP produced by Essentials
      # and any other calcHP extensions (e.g. the DBK boss HP multiplier).
      old_totalhp = @totalhp
      multiplier = [100 + hp_change[1], 0].max
      @totalhp = [(@totalhp * multiplier) / 100, 1].max

      # Match Essentials' native max-HP-difference behavior when stats change.
      hp_difference = @totalhp - old_totalhp
      self.hp = [@hp + hp_difference, 1].max if @hp > 0 || hp_difference > 0
    end
  end
end

Pokemon.prepend(DenverPlugin::NatureHPModifier)
