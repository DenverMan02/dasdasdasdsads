#===============================================================================
# denverplugin [004] Natures - Settings
#===============================================================================
module Settings
  #-----------------------------------------------------------------------------
  # Percentage changes to existing natures.
  # Values are percentage points added to the native 100% stat multiplier.
  # For example, +20 means 120% and -5 means 95%.
  #-----------------------------------------------------------------------------
  DENVERPLUGIN_NATURE_STAT_OVERRIDES = {
    # :ADAMANT => [[:ATTACK, 20], [:SPECIAL_ATTACK, -5]],
  }

  #-----------------------------------------------------------------------------
  # Nature rarity brackets. Weights are percentages and must total 100.
  # Common must remain at least 75% of all wild nature rolls.
  # A bracket with no assigned natures falls back to Common.
  #-----------------------------------------------------------------------------
  DENVERPLUGIN_NATURE_RARITY_BRACKETS = {
    :COMMON   => { :name => "Common",   :weight => 75 },
    :UNCOMMON => { :name => "Uncommon", :weight => 20 },
    :RARE     => { :name => "Rare",     :weight => 5 }
  }

  # Existing Essentials natures default to Common. Assign individual natures
  # to another bracket here, e.g. :JOLLY => :UNCOMMON.
  DENVERPLUGIN_NATURE_RARITY_OVERRIDES = {
    # :JOLLY => :UNCOMMON,
  }
end
