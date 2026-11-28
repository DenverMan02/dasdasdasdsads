################################################################################
# "Berry Pots for Essentials"
# Version 2.0
# By Caruban
#-------------------------------------------------------------------------------
# Run with:      pbBerryPots
#
# Add more pot by using this script:
# pbReceivePots or pbReceivePots(qty) for more than 1 pots. (Max. 10)
################################################################################
# SETTINGS
#===============================================================================
module Settings
  # The count of Pots the player starts with. (Default: 4)
  INITIAL_BERRYPOT_COUNT = 4

  # Set any item in BerryPlant data as a plantable on Berry Pots. (Default: false)
  BERRYPOT_CAN_PLANT_ITEMS = false
end

#===============================================================================
# Berry Pots Command
#===============================================================================
def pbBerryPots
  pbFadeOutIn do
    UI::BerryPots.new.main
  end
end

def pbReceivePots(count=1)
  $PokemonGlobal.berrypot_count = Settings::INITIAL_BERRYPOT_COUNT if !$PokemonGlobal.berrypot_count
  return false if $PokemonGlobal.berrypot_count >= 10
  count.times{|i|
    $PokemonGlobal.berrypot_count += 1
    break if $PokemonGlobal.berrypot_count == 10
  }
  return true
end

#===============================================================================
# Item Handlers
#===============================================================================
ItemHandlers::UseInField.add(:BERRYPOTS,proc { |item|
  pbBerryPots
  next 1
})

#===============================================================================
# PokemonGlobalMetadata
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :berrypots
  attr_accessor :berrypot_count
  attr_accessor :berrypots_can

  def berrypots
    @berrypots = [] if !@berrypots
    return @berrypots
  end

  def get_berrypot(index)
    berrypots = self.berrypots
    berrypots[index] = BerryPlantData.new if !berrypots[index] || !berrypots[index].is_a?(BerryPlantData)
    return berrypots[index]
  end

  def berrypot_count
    @berrypot_count = Settings::INITIAL_BERRYPOT_COUNT if !@berrypot_count
    return @berrypot_count
  end

  def berrypots_can
    return nil if @berrypots_can && !$bag.has?(@berrypots_can)
    return @berrypots_can
  end
end