#===============================================================================
# Weather registry.
#
# Every custom weather is one of three kinds:
#   :battle   - shows on the overworld AND becomes a battle weather with its
#               own messages/effects. Defined with CustomWeather.battle_weather.
#               Files live in "Battle Weathers/".
#   :cosmetic - overworld visuals only, no battle effect.
#               Defined with CustomWeather.cosmetic_weather.
#               Files live in "Cosmetic Weathers/".
#   :override - replaces the particles of a built-in Essentials weather (Rain,
#               Snow...). Its tone, category and battle weather are unchanged.
#               Defined with CustomWeather.override_weather.
#               Files live in "Vanilla Overrides/".
#===============================================================================
module CustomWeather
  #-----------------------------------------------------------------------------
  # One registered weather.
  #-----------------------------------------------------------------------------
  class Definition
    attr_reader :id, :kind, :layer, :damage, :type_boost, :attack_mult, :defense_mult

    def initialize(id, kind, layer, messages: {}, damage: nil, type_boost: {},
                   attack_mult: nil, defense_mult: nil)
      @id           = id
      @kind         = kind
      @layer        = layer
      @messages     = messages
      @damage       = damage
      @type_boost   = type_boost
      @attack_mult  = attack_mult
      @defense_mult = defense_mult
    end

    def battle?;   return @kind == :battle;   end
    def cosmetic?; return @kind == :cosmetic; end
    def override?; return @kind == :override; end

    # key is :start, :continue, :end or :damage.
    def message(key, *args)
      text = (key == :damage) ? @damage&.[](:message) : @messages[key]
      return text ? _INTL(text, *args) : nil
    end

    # Whether this weather's end-of-round damage hurts battler.
    def hurts?(battler)
      return false if !@damage || !battler.takesIndirectDamage?
      return false if @damage[:immune_types]&.any? { |type| battler.pbHasType?(type) }
      return false if @damage[:immune_abilities] && battler.hasActiveAbility?(@damage[:immune_abilities])
      return false if @damage[:immune_items] && battler.hasActiveItem?(@damage[:immune_items])
      return false if @damage[:immune]&.call(battler)
      return true
    end

    def damage_amount(battler)
      return battler.totalhp / (@damage[:fraction] || 16)
    end
  end

  @definitions = {}

  #-----------------------------------------------------------------------------
  # Registration.
  #-----------------------------------------------------------------------------

  # Overworld weather + battle weather of the same ID.
  #   name:         battle weather name
  #   category:     overworld category (:None, :Rain, :Hail, :Sandstorm, :Sun, :Fog)
  #   tone:         proc { |strength| Tone } for the overworld screen tone
  #   animation:    battle common animation name (default: the ID as a string)
  #   messages:     { start:, continue:, end: } battle messages
  #   damage:       end-of-round damage, { message: "{1} is ...", fraction: 16,
  #                 immune_types: [], immune_abilities: [], immune_items: [],
  #                 immune: proc { |battler| } }
  #   type_boost:   { TYPE: multiplier } for moves used in this weather
  #   attack_mult:  proc { |user, target, move| multiplier }
  #   defense_mult: proc { |user, target, move| multiplier }
  def self.battle_weather(id, layer:, name:, category: :None, tone: nil, animation: nil,
                          messages: {}, damage: nil, type_boost: {}, attack_mult: nil, defense_mult: nil)
    register_overworld(id, category, tone)
    GameData::BattleWeather.register({
      :id        => id,
      :name      => name,
      :animation => animation || id.to_s
    })
    @definitions[id] = Definition.new(id, :battle, layer, messages: messages, damage: damage,
                                      type_boost: type_boost, attack_mult: attack_mult,
                                      defense_mult: defense_mult)
  end

  # Overworld-only weather.
  def self.cosmetic_weather(id, layer:, category: :None, tone: nil)
    register_overworld(id, category, tone)
    @definitions[id] = Definition.new(id, :cosmetic, layer)
  end

  # New particles for a built-in weather.
  def self.override_weather(id, layer:)
    raise ArgumentError, "#{id} is not a built-in weather" if !GameData::Weather.exists?(id)
    @definitions[id] = Definition.new(id, :override, layer)
  end

  def self.register_overworld(id, category, tone)
    existing = GameData::Weather.try_get(id)
    id_number = existing&.id_number ||
                (GameData::Weather::DATA.keys.select { |k| k.is_a?(Integer) }.max || 0) + 1
    GameData::Weather.register({
      :id        => id,
      :id_number => id_number,
      :category  => category,
      :graphics  => [],
      :tone_proc => tone
    })
  end
  private_class_method :register_overworld

  #-----------------------------------------------------------------------------
  # Queries.
  #-----------------------------------------------------------------------------

  def self.definition(id);         return @definitions[id];                   end
  def self.kind(id);               return @definitions[id]&.kind;             end
  def self.battle_weather?(id);    return kind(id) == :battle;                end
  def self.cosmetic_weather?(id);  return kind(id) == :cosmetic;              end
  def self.override_weather?(id);  return kind(id) == :override;              end

  def self.battle_definition(id)
    defn = @definitions[id]
    return (defn&.battle?) ? defn : nil
  end

  # IDs of all weathers of a kind (:battle, :cosmetic, :override).
  def self.list(kind)
    return @definitions.values.select { |d| d.kind == kind }.map(&:id)
  end

  # Battle weather that this overworld weather causes, if it's a custom one.
  def self.get_battle_weather(overworld_weather)
    return battle_weather?(overworld_weather) ? overworld_weather : nil
  end

  # Old name, kept for other scripts.
  def self.custom_weather?(id); return battle_weather?(id); end

  #-----------------------------------------------------------------------------
  # Overworld helpers.
  #-----------------------------------------------------------------------------

  def self.setMapWeather(weather_id, probability = 100, strength = 9)
    return if probability < 100 && rand(100) >= probability
    $game_screen.weather(weather_id, strength, 0)
  end

  def self.weatherActive?(weather_id)
    return $game_screen.weather_type == weather_id
  end

  def self.currentWeather
    return $game_screen.weather_type
  end

  # Weather to use on the next map instead of the map's own weather.
  def self.set_arrival_weather(weather_id, strength = 9)
    @arrival_weather = (weather_id) ? [weather_id, strength] : nil
  end

  def self.consume_arrival_weather
    ret = @arrival_weather
    @arrival_weather = nil
    return ret
  end

  #-----------------------------------------------------------------------------
  # Icons/effect labels shown by other UI plugins.
  #-----------------------------------------------------------------------------
  unless defined?(CustomWeather::UIInfo)
    module UIInfo
      REGISTRY = {}
      def self.register(id, fx = []); REGISTRY[id] = fx;  end
      def self.get(id);               REGISTRY[id] || []; end
    end
  end
end

#===============================================================================
# Event helpers.
#===============================================================================
def pbSetCustomWeather(weather_id, strength = 9, duration = 0)
  $game_screen.weather(weather_id, strength, duration)
end

def pbSetBattleWeather(weather_id)
  if CustomWeather.cosmetic_weather?(weather_id)
    raise ArgumentError, "#{weather_id} is a cosmetic weather and has no battle version"
  end
  setBattleRule("weather", weather_id)
end

def pbClearWeather(duration = 20)
  $game_screen.weather(:None, 0, duration)
end
