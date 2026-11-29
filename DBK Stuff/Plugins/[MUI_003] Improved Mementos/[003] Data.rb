#===============================================================================
# Memento data.
#===============================================================================
# Extends ribbon data with mark categories, ranked mementos and title metadata.
# This is a focused Essentials v22 port for the native Summary Ribbons page.
#-------------------------------------------------------------------------------
module GameData
  class Ribbon
    attr_reader :prev_ranks
    attr_reader :real_title, :prefix_title
    attr_reader :mark

    SCHEMA["Title"]         = [:real_title,   "s"]
    SCHEMA["PrefixTitle"]   = [:prefix_title, "s"]
    SCHEMA["PreviousRanks"] = [:prev_ranks,   "*m"]
    SCHEMA["IsMark"]        = [:mark,         "b"]

    alias improved_mementos_initialize initialize
    def initialize(hash)
      improved_mementos_initialize(hash)
      @real_title   = hash[:prefix_title] || hash[:real_title]
      @prefix_title = !hash[:prefix_title].nil?
      @prev_ranks   = hash[:prev_ranks] || []
      @mark         = hash[:mark] || false
    end

    # Returns this memento's translated title, with optional dynamic segments.
    # Use / to separate segments such as Owner, Player or Variable_5.
    def title(pkmn = nil)
      return "" if !@real_title
      value = pbGetMessageFromHash(MessageTypes::MEMENTO_TITLES, @real_title)
      return value if !value.include?("/")
      parts = value.split("/")
      parts.map! do |part|
        case part
        when "Owner"
          (pkmn) ? pkmn.owner.name : part
        when "Player"
          ($player) ? $player.name : part
        else
          if part.include?("Variable_")
            variable_id = part.split("_").last.to_i
            variable_value = ($game_variables) ? $game_variables[variable_id] : nil
            part = variable_value.to_s if !nil_or_empty?(variable_value)
          end
          part
        end
      end
      return _INTL("{1}", parts.join)
    end

    def title_upcase(pkmn = nil)
      value = title(pkmn)
      return "" if nil_or_empty?(value)
      return _INTL("{1}{2}", value[0].upcase, value[1..-1])
    end

    def max_rank
      return 1 + @prev_ranks.length
    end

    #---------------------------------------------------------------------------
    # Ribbon/mark classification.
    #---------------------------------------------------------------------------
    def is_ribbon?;           return !@mark; end
    def is_contest_ribbon?;   return has_flag?("ContestRibbon"); end
    def is_league_ribbon?;    return has_flag?("LeagueRibbon"); end
    def is_frontier_ribbon?;  return has_flag?("FrontierRibbon"); end
    def is_memorial_ribbon?;  return has_flag?("MemorialRibbon"); end
    def is_gift_ribbon?;      return has_flag?("GiftRibbon"); end

    def is_mark?;             return @mark; end
    def is_rarity_mark?;      return has_flag?("RarityMark"); end
    def is_encounter_mark?;   return has_flag?("EncounterMark"); end
    def is_time_mark?;        return has_flag?("TimeMark"); end
    def is_weather_mark?;     return has_flag?("WeatherMark"); end
    def is_personality_mark?; return has_flag?("PersonalityMark"); end
    def is_size_mark?;        return has_flag?("SizeMark"); end
    def is_party_mark?;       return has_flag?("PartyMark"); end
    def is_boss_mark?;        return has_flag?("BossMark"); end
  end
end


#===============================================================================
# Memento support on Pokémon.
#===============================================================================
class Pokemon
  attr_accessor :memento
  attr_reader :scale

  # Pokémon size value, ranging from 0 (smallest) to 255 (largest).
  def scale
    return (@scale.nil?) ? 128 : @scale
  end

  def scale=(value)
    @scale = [[value.to_i, 0].max, 255].min
  end

  # Returns the Pokémon's name with its currently conferred title.
  def name_title(withColor = true)
    name = self.name
    return name if shadowPokemon? || !@memento
    memento_data = GameData::Ribbon.try_get(@memento)
    return name if !memento_data
    title = memento_data.title(self)
    return name if nil_or_empty?(title)
    full_title = (memento_data.prefix_title) ?
      _INTL("{1} {2}", title, name) : _INTL("{1} {2}", name, title)
    return full_title if !withColor
    case Settings::TITLE_COLORATION
    when 1 then return "<c2=043c3aff>#{full_title}</c2>"
    when 2 then return "<c2=06644bd2>#{full_title}</c2>"
    when 3 then return "<c2=65467b14>#{full_title}</c2>"
    end
    return full_title
  end

  # Attaches a title-bearing memento to this Pokémon.
  def memento=(value)
    return if shadowPokemon?
    if value.nil?
      @memento = nil
      return
    end
    memento_data = GameData::Ribbon.try_get(value)
    return if !memento_data || nil_or_empty?(memento_data.real_title)
    @memento = memento_data.id
    giveRibbon(memento_data.id) if !@ribbons.include?(memento_data.id)
  end

  # Returns the Pokémon's mementos with lower ranks collapsed into their
  # highest owned rank.
  def collapsed_mementos
    ret = @ribbons.clone
    @ribbons.each do |ribbon_id|
      ribbon_data = GameData::Ribbon.try_get(ribbon_id)
      next if !ribbon_data
      ribbon_data.prev_ranks.each { |previous_id| ret.delete(previous_id) }
    end
    return ret
  end

  # Checks whether the Pokémon has a memento matching the requested category
  # or exact ID.
  def hasMementoType?(filter = nil)
    @ribbons.each do |ribbon_id|
      memento_data = GameData::Ribbon.try_get(ribbon_id)
      next if !memento_data
      case filter
      when :rank        then return true if memento_data.max_rank > 1
      when :ribbon      then return true if memento_data.is_ribbon?
      when :contest     then return true if memento_data.is_contest_ribbon?
      when :league      then return true if memento_data.is_league_ribbon?
      when :frontier    then return true if memento_data.is_frontier_ribbon?
      when :memorial    then return true if memento_data.is_memorial_ribbon?
      when :gift        then return true if memento_data.is_gift_ribbon?
      when :mark        then return true if memento_data.is_mark?
      when :rarity      then return true if memento_data.is_rarity_mark?
      when :size         then return true if memento_data.is_size_mark?
      when :time        then return true if memento_data.is_time_mark?
      when :weather     then return true if memento_data.is_weather_mark?
      when :personality then return true if memento_data.is_personality_mark?
      when :boss        then return true if memento_data.is_boss_mark?
      else
        return true if filter && memento_data.id == filter
      end
    end
    return false
  end

  # Returns the current rank of a memento.
  def getMementoRank(memento)
    memento_data = GameData::Ribbon.try_get(memento)
    return 0 if !memento_data
    rank = 1
    memento_data.prev_ranks.each { |previous_id| rank += 1 if @ribbons.include?(previous_id) }
    return [rank, memento_data.max_rank].min
  end

  # Adds the appropriate Contest Memory or Battle Memory ribbon when a matching
  # contest/frontier ribbon is obtained.
  def giveMemoryRibbon(memento_data)
    return if !memento_data
    memory_id = nil
    case
    when memento_data.is_contest_ribbon? then memory_id = :CONTESTMEMORYGOLD
    when memento_data.is_frontier_ribbon? then memory_id = :BATTLEMEMORYGOLD
    end
    return if !memory_id
    memory_data = GameData::Ribbon.try_get(memory_id)
    return if !memory_data || @ribbons.include?(memory_id)
    return if !memory_data.prev_ranks.include?(memento_data.id)
    if getMementoRank(memory_id) >= memory_data.max_rank
      base_id = (memory_id == :CONTESTMEMORYGOLD) ? :CONTESTMEMORY : :BATTLEMEMORY
      index = @ribbons.index(base_id) || @ribbons.length
      @ribbons[index] = memory_id
    else
      base_id = (memory_id == :CONTESTMEMORYGOLD) ? :CONTESTMEMORY : :BATTLEMEMORY
      index = @ribbons.index(memento_data.id) || @ribbons.length
      @ribbons.insert(index, base_id) if !@ribbons.include?(base_id)
    end
  end

  # Overrides ribbon acquisition only to add memory-ribbon and title handling.
  # The normal Essentials ribbon storage format remains unchanged.
  def giveRibbon(ribbon)
    ribbon_data = GameData::Ribbon.try_get(ribbon)
    return if !ribbon_data || @ribbons.include?(ribbon_data.id)
    @ribbons.push(ribbon_data.id)
    giveMemoryRibbon(ribbon_data)
    if Settings::AUTO_SET_TITLES && !@memento && !nil_or_empty?(ribbon_data.real_title)
      @memento = ribbon_data.id
    end
  end
  alias giveMemento giveRibbon

  def takeRibbon(ribbon)
    ribbon_data = GameData::Ribbon.try_get(ribbon)
    return if !ribbon_data
    @ribbons.delete(ribbon_data.id)
    @memento = nil if @memento == ribbon_data.id
  end
  alias takeMemento takeRibbon

  def clearAllRibbons
    @ribbons.clear
    @memento = nil
  end
  alias clearAllMementos clearAllRibbons

  alias numMementos numRibbons
  alias hasMemento? hasRibbon?
  alias upgradeMemento upgradeRibbon

  # Newer fields are instance variables, so explicitly preserve the active
  # title when Essentials makes a Pokémon copy.
  alias improved_mementos_clone clone
  def clone
    ret = improved_mementos_clone
    ret.memento = @memento if @memento
    return ret
  end

  alias improved_mementos_initialize initialize
  def initialize(*args)
    improved_mementos_initialize(*args)
    @memento = nil
    @scale = rand(256)
    if Settings::GUARANTEED_WILD_SIZE_MARKS
      giveMemento(:MINIMARK) if @scale == 0
      giveMemento(:JUMBOMARK) if @scale == 255
    end
  end
end

#===============================================================================
# Player birthday support.
#===============================================================================
class Player
  def birthdate
    return @birthdate || $PokemonGlobal.startTime
  end

  def setBirthdate(day, month, year = 2000)
    @birthdate = Time.new(year, month, day)
  end

  def is_anniversary?
    birthday = birthdate
    now = pbGetTimeNow
    return now.year > birthday.year && now.month == birthday.month && now.day == birthday.day
  end
end

# Sets the player's birthday. The fixed leap year also permits February 29.
def pbSetPlayerBirthday
  months = [
    _INTL("January"), _INTL("February"), _INTL("March"), _INTL("April"),
    _INTL("May"), _INTL("June"), _INTL("July"), _INTL("August"),
    _INTL("September"), _INTL("October"), _INTL("November"), _INTL("December")
  ]
  month_index = pbMessage(_INTL("Which month is the player's birthday?"), months, -1)
  return false if month_index.nil? || month_index < 0
  month = month_index + 1
  days_in_month = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
  params = ChooseNumberParams.new
  params.setRange(1, days_in_month[month - 1])
  default_day = (month == $player.birthdate.month) ? $player.birthdate.day : 1
  params.setDefaultValue([default_day, days_in_month[month - 1]].min)
  day = pbMessageChooseNumber(_INTL("Which day of the month?"), params)
  return false if day.nil? || day <= 0
  return false if !pbConfirmMessage(_INTL("Set the player's birthday to {1} {2}?",
                                          months[month - 1], day))
  $player.setBirthdate(day, month)
  return true
end
