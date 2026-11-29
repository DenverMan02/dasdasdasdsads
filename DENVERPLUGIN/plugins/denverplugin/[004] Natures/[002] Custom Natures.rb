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
  {
    :id           => :DETERMINED,
    :name         => "Determined",
    :rarity       => :COMMON
  },
  {
    :id           => :RECKLESS,
    :name         => "Reckless",
    :stat_changes => [[:ATTACK, 10], [:HP, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :HEADSTRONG,
    :name         => "Headstrong",
    :stat_changes => [[:DEFENSE, 10], [:HP, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :BRASH,
    :name         => "Brash",
    :stat_changes => [[:SPECIAL_ATTACK, 10], [:HP, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :STUBBORN,
    :name         => "Stubborn",
    :stat_changes => [[:SPECIAL_DEFENSE, 10], [:HP, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :IMPULSIVE,
    :name         => "Impulsive",
    :stat_changes => [[:SPEED, 10], [:HP, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :PEACEFUL,
    :name         => "Peaceful",
    :stat_changes => [[:HP, 10], [:ATTACK, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :DELICATE,
    :name         => "Delicate",
    :stat_changes => [[:HP, 10], [:DEFENSE, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :SILLY,
    :name         => "Silly",
    :stat_changes => [[:HP, 10], [:SPECIAL_ATTACK, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :INNOCENT,
    :name         => "Innocent",
    :stat_changes => [[:HP, 10], [:SPECIAL_DEFENSE, -10]],
    :rarity       => :COMMON
  },
  {
    :id           => :PLACID,
    :name         => "Placid",
    :stat_changes => [[:HP, 10], [:SPEED, -10]],
    :rarity       => :COMMON
  }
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
