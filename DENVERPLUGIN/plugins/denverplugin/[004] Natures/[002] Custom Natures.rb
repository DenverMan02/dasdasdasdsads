#===============================================================================
# denverplugin [004] Natures - Custom nature registrations
#===============================================================================
# Add custom natures to this list. Stat modifiers are integer percentages:
# +20 means a 20% increase, while -5 means a 5% decrease.
# Rarity must match a key in DENVERPLUGIN_NATURE_RARITY_BRACKETS.
#
# Example:
# {
#   :id           => :FOCUSED,
#   :name         => "Focused",
#   :stat_changes => [[:SPECIAL_ATTACK, 20], [:SPEED, -5]],
#   :rarity       => :RARE
# }
#===============================================================================
module DenverPlugin
  module CustomNatures
    DEFINITIONS = [
      # Add custom nature hashes here.
    ]

    DEFINITIONS.each do |nature_data|
      nature_id = nature_data[:id]
      raise ArgumentError, "A custom nature is missing its :id." if !nature_id
      raise ArgumentError, "Custom nature #{nature_id} is missing its :name." if !nature_data[:name]
      if GameData::Nature.exists?(nature_id)
        raise ArgumentError, "Custom nature #{nature_id} is already registered."
      end
      data = nature_data.dup
      data[:rarity] ||= :COMMON
      data[:stat_changes] ||= []
      GameData::Nature.register(data)
    end
  end
end
