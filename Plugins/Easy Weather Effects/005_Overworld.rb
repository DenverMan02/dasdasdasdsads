#===============================================================================
# Runs weather layers. They live on Spriteset_Global, which survives map
# transfers, so weather carries smoothly across connected maps.
#===============================================================================
module CustomWeather
  module LayerManager
    @layers = {}   # weather ID => ParticleLayer (old ones fade out)
    @map_id = nil

    def self.update
      return if !$game_screen || !$game_map
      track_map_change
      current = $game_screen.weather_type
      layer_class = CustomWeather.definition(current)&.layer
      @layers[current] ||= layer_class.new if layer_class
      @layers.delete_if do |id, layer|
        next false if layer.update(id == current)
        layer.dispose
        next true
      end
    end

    # Drops a weather's layer immediately (it's rebuilt if still active).
    def self.remove(id)
      @layers.delete(id)&.dispose
    end

    def self.dispose
      @layers.each_value { |layer| layer.dispose }
      @layers.clear
      @map_id = nil
    end

    def self.track_map_change
      map_id = $game_map.map_id
      if @map_id && @map_id != map_id && !@layers.empty?
        dx, dy = $map_factory.getRelativePos(@map_id, 0, 0, map_id, 0, 0)
        if dx != 0 || dy != 0
          @layers.each_value do |layer|
            layer.shift(dx * Game_Map::TILE_WIDTH, dy * Game_Map::TILE_HEIGHT)
          end
        end
      end
      @map_id = map_id
    end
  end

  #=============================================================================
  # Map weather zones (see MAP_WEATHER in the config).
  #=============================================================================
  module MapWeather
    @cache = {}

    # [weather, strength] for map_id, or nil.
    def self.for_map(map_id)
      return @cache[map_id] if @cache.key?(map_id)
      @cache[map_id] = find(map_id)
      return @cache[map_id]
    end

    def self.zone_of(map_id)
      return MAP_WEATHER.values.find { |zone| zone[:maps].include?(map_id) }
    end

    def self.find(map_id)
      zone = zone_of(map_id)
      return [zone[:weather], zone[:strength] || 9] if zone
      max_hops = MAP_WEATHER.values.map { |z| z[:spread] || 0 }.max || 0
      visited = { map_id => true }
      frontier = [map_id]
      (1..max_hops).each do |hops|
        next_frontier = []
        frontier.each do |id|
          MapFactoryHelper.eachConnectionForMap(id) do |conn|
            other = (conn[0] == id) ? conn[3] : conn[0]
            next if visited[other]
            visited[other] = true
            zone = zone_of(other)
            return [zone[:weather], zone[:strength] || 9] if zone && (zone[:spread] || 0) >= hops
            next_frontier.push(other)
          end
        end
        frontier = next_frontier
        break if frontier.empty?
      end
      return nil
    end
  end
end

#===============================================================================
#
#===============================================================================
class Spriteset_Global
  alias __cw_update update unless method_defined?(:__cw_update)
  alias __cw_dispose dispose unless method_defined?(:__cw_dispose)

  def update
    __cw_update
    CustomWeather::LayerManager.update
    CustomWeather::ToneOverlay.update if CustomWeather::SCREEN_TONE_OVERLAY
  end

  def dispose
    CustomWeather::LayerManager.dispose
    CustomWeather::ToneOverlay.dispose
    __cw_dispose
  end
end

#===============================================================================
# Built-in weathers with an override layer don't draw their own particles.
#===============================================================================
module RPG
  class Weather
    alias __cw_prepare_bitmaps prepare_bitmaps unless method_defined?(:__cw_prepare_bitmaps)

    def prepare_bitmaps(new_type)
      if CustomWeather.override_weather?(new_type)
        @weatherTypes[new_type] = [GameData::Weather.get(new_type), [], []]
        return
      end
      __cw_prepare_bitmaps(new_type)
    end
  end
end

module GameData
  class Weather
    alias __cw_has_tiles? has_tiles? unless method_defined?(:__cw_has_tiles?)

    def has_tiles?
      return false if CustomWeather.override_weather?(@id)
      return __cw_has_tiles?
    end
  end
end

#===============================================================================
# Replaces Essentials' weather-on-map-change handler.
#===============================================================================
EventHandlers.add(:on_enter_map, :set_weather,
  proc { |old_map_id|   # 0 if no previous map
    arrival = CustomWeather.consume_arrival_weather
    next if old_map_id == 0 || old_map_id == $game_map.map_id
    zone = CustomWeather::MapWeather.for_map($game_map.map_id)
    if arrival
      new_weather, strength = arrival
    elsif zone
      new_weather, strength = zone
    else
      new_weather = :None
      strength = 9
      metadata = $game_map.metadata
      if metadata&.weather && rand(100) < metadata.weather[1]
        new_weather = metadata.weather[0]
      end
    end
    next if $game_screen.weather_type == new_weather
    $game_screen.weather(new_weather, strength, 0)
  }
)

#===============================================================================
# A custom battle weather on the overworld becomes the battle's weather (unless
# the "weather" battle rule was set).
#===============================================================================
module BattleCreationHelperMethods
  class << self
    alias __cw_prepare_battle prepare_battle unless method_defined?(:__cw_prepare_battle)

    def prepare_battle(battle)
      __cw_prepare_battle(battle)
      return if $game_temp.battle_rules[:default_weather]
      overworld = $game_screen.weather_type
      battle.defaultWeather = overworld if CustomWeather.battle_weather?(overworld)
    end
  end
end
