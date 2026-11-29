#===============================================================================
# denverplugin [004] Natures - Nature data extensions
#===============================================================================
module DenverPlugin
  module NatureDataExtension
    def initialize(hash)
      super
      rarity = hash[:rarity]
      @denverplugin_rarity = rarity.to_s.upcase.to_sym if rarity
    end

    # Stat changes remain percentage-point offsets to the native 100% value.
    # This override lets existing Essentials natures be rebalanced in settings.
    def stat_changes
      overrides = Settings::DENVERPLUGIN_NATURE_STAT_OVERRIDES
      return overrides[@id] if overrides.key?(@id)
      return super
    end

    # Rarity IDs are symbols such as :COMMON or :RARE.
    def rarity
      value = @denverplugin_rarity
      value ||= Settings::DENVERPLUGIN_NATURE_RARITY_OVERRIDES.fetch(@id, :COMMON)
      return value.to_s.upcase.to_sym
    end

    def rarity_name
      bracket = Settings::DENVERPLUGIN_NATURE_RARITY_BRACKETS[rarity]
      return _INTL(bracket[:name] || rarity.to_s.capitalize)
    end
  end
end

GameData::Nature.prepend(DenverPlugin::NatureDataExtension)
