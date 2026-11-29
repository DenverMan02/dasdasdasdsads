#===============================================================================
# Mark generation and mark-related gameplay hooks.
#===============================================================================

def pbGetPersonalityMark
  personalities = []
  GameData::Ribbon.each do |memento|
    personalities.push(memento.id) if memento.is_mark? && memento.is_personality_mark?
  end
  return personalities.sample
end

def pbGetTimeMark
  if PBDayNight.isMorning?
    return :DAWNMARK
  elsif PBDayNight.isAfternoon?
    return :LUNCHTIMEMARK
  elsif PBDayNight.isEvening?
    return :DUSKMARK
  elsif PBDayNight.isNight?
    return :SLEEPYTIMEMARK
  end
  return nil
end

def pbGetWeatherMark
  case $game_screen.weather_type
  when :Rain, :HeavyRain then return :RAINYMARK
  when :Storm            then return :STORMYMARK
  when :Snow              then return :SNOWYMARK
  when :Blizzard          then return :BLIZZARDMARK
  when :Sandstorm         then return :SANDSTORMMARK
  when :Sun               then return :DRYMARK
  when :Fog               then return :MISTYMARK
  when :Cloudy            then return :CLOUDYMARK
  end
  return nil
end

def pbMementoMarkRoll(denominator)
  return rand([denominator.to_i, 1].max) == 0
end

#===============================================================================
# Wild Pokémon marks.
#===============================================================================

class Game_Temp
  attr_accessor :used_sweet_scent

  alias improved_mementos_initialize initialize
  def initialize
    improved_mementos_initialize
    @used_sweet_scent = false
  end
end

alias improved_mementos_pbSweetScent pbSweetScent
def pbSweetScent
  $game_temp.used_sweet_scent = true
  begin
    improved_mementos_pbSweetScent
  ensure
    $game_temp.used_sweet_scent = false
  end
end

alias improved_mementos_pbGenerateWildPokemon pbGenerateWildPokemon
def pbGenerateWildPokemon(species, level, isRoamer = false)
  pokemon = improved_mementos_pbGenerateWildPokemon(species, level, isRoamer)
  pbApplyWildMarks(pokemon) if !isRoamer
  return pokemon
end

def pbApplyWildMarks(pokemon)
  return if !pokemon
  mark = nil
  attempts = 1 + (($bag.has?(:MARKCHARM)) ? 2 : 0)
  ratio = [Settings::BASE_MARK_GENERATION_RATIO.to_i, 1].max
  attempts.times do
    break if mark
    if pbMementoMarkRoll(ratio * 20)
      mark = :RAREMARK
    elsif pbMementoMarkRoll(ratio * 2)
      mark = pbGetPersonalityMark
    elsif pbMementoMarkRoll(ratio)
      mark = :UNCOMMONMARK
    elsif $game_screen.weather_type != :None && pbMementoMarkRoll(ratio)
      mark = pbGetWeatherMark
    elsif pbMementoMarkRoll(ratio)
      mark = pbGetTimeMark
    elsif pbMementoMarkRoll([ratio / 2, 1].max) && $game_temp.encounter_type
      encounter = GameData::EncounterType.try_get($game_temp.encounter_type)
      mark = :FISHINGMARK if encounter && encounter.type == :fishing
    elsif $game_temp.used_sweet_scent && pbMementoMarkRoll([ratio / 2, 1].max)
      mark = :CURRYMARK
    elsif $player.is_anniversary? && pbMementoMarkRoll([ratio / 2, 1].max)
      mark = :DESTINYMARK
    end
  end
  pokemon.giveMemento(mark) if mark
end

#===============================================================================
# Partner Mark after walking with a happy Pokémon.
#===============================================================================

class PokemonGlobalMetadata
  attr_accessor :partnerSteps

  alias improved_mementos_initialize initialize
  def initialize
    improved_mementos_initialize
    @partnerSteps = 0
  end
end

EventHandlers.add(:on_player_step_taken, :improved_mementos_partner_mark,
  proc {
    $PokemonGlobal.partnerSteps ||= 0
    $PokemonGlobal.partnerSteps += 1
    next if $PokemonGlobal.partnerSteps < 10_000
    odds = ($bag.has?(:MARKCHARM)) ? 1 : 2
    $player.able_party.each do |pokemon|
      next if pokemon.happiness < 200
      next if pokemon.hasMemento?(:PARTNERMARK)
      next if rand(Settings::BASE_MARK_GENERATION_RATIO * odds) > 0
      pokemon.giveMemento(:PARTNERMARK)
    end
    $PokemonGlobal.partnerSteps = 0
  }
)

#===============================================================================
# Itemfinder Mark on the first able Pokémon when an item is collected.
#===============================================================================

module ImprovedMementosItemBallHook
  def pbItemBall(item, quantity = 1)
    result = super
    if result
      pokemon = $player.first_able_pokemon
      odds = ($bag.has?(:MARKCHARM)) ? 1 : 2
      if pokemon && !pokemon.hasMemento?(:ITEMFINDERMARK) &&
         rand(Settings::BASE_MARK_GENERATION_RATIO * odds) == 0
        pokemon.giveMemento(:ITEMFINDERMARK)
      end
    end
    return result
  end
end

if Object.private_method_defined?(:pbItemBall) || Object.method_defined?(:pbItemBall)
  Object.prepend(ImprovedMementosItemBallHook)
end

#===============================================================================
# Gourmand Mark when picking or purchasing berries.
#===============================================================================

def pbApplyGourmandMarks
  odds = ($bag.has?(:MARKCHARM)) ? 4 : 2
  denominator = [Settings::BASE_MARK_GENERATION_RATIO / odds, 1].max
  $player.able_party.each do |pokemon|
    next if pokemon.hasMemento?(:GOURMANDMARK)
    next if !pbMementoMarkRoll(denominator)
    pokemon.giveMemento(:GOURMANDMARK)
  end
end

alias improved_mementos_pbPickBerry pbPickBerry
def pbPickBerry(berry, quantity = 1)
  result = improved_mementos_pbPickBerry(berry, quantity)
  pbApplyGourmandMarks if result
  return result
end

# Essentials v22 moved mart purchases into UI::Mart::ACTIONS rather than using
# PokemonMartAdapter#addItem. Grant the mark only if the bag count actually rises.
if defined?(UI::Mart::ACTIONS)
  interact_handler = UI::Mart::ACTIONS[:interact]
  if interact_handler && interact_handler[:effect]
    original_interact_effect = interact_handler[:effect]
    interact_handler[:effect] = proc do |screen|
      item_data = screen.item_data
      item_id = item_data&.id
      old_quantity = (item_id) ? screen.bag.quantity(item_id) : 0
      result = original_interact_effect.call(screen)
      if item_data && item_data.is_berry? &&
         screen.bag.quantity(item_id) > old_quantity
        pbApplyGourmandMarks
      end
      result
    end
  end
end
