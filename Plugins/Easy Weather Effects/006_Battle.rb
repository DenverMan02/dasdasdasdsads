#===============================================================================
# Battle effects of custom battle weathers. Built-in weathers are untouched.
#===============================================================================
class Battle
  alias __cw_pbStartWeather pbStartWeather unless method_defined?(:__cw_pbStartWeather)
  alias __cw_pbEndWeather pbEndWeather unless method_defined?(:__cw_pbEndWeather)
  alias __cw_pbEOREndWeather pbEOREndWeather unless method_defined?(:__cw_pbEOREndWeather)
  alias __cw_pbEORWeatherDamage pbEORWeatherDamage unless method_defined?(:__cw_pbEORWeatherDamage)

  def pbStartWeather(user, new_weather, fixedDuration = false, showAnim = true, message = nil)
    defn = CustomWeather.battle_definition(new_weather)
    if defn
      # Field Effects plugin compatibility
      if respond_to?(:field_blocks_weather?) && field_blocks_weather?(new_weather)
        msg = field_weather_block_message(new_weather) if respond_to?(:field_weather_block_message)
        pbDisplay(msg) if msg
        return
      end
      message ||= defn.message(:start)
    end
    old_weather = @field.weather
    __cw_pbStartWeather(user, new_weather, fixedDuration, showAnim, message)
    return if !defn || !fixedDuration || old_weather == new_weather || @field.weather != new_weather
    cw_extend_weather_duration(user, new_weather)
  end

  def cw_extend_weather_duration(user, weather)
    if @field.weatherDuration == 5 && user&.hasActiveItem?(:WEATHEREXTENDER)
      @field.weatherDuration = 8
    end
    if respond_to?(:has_field?) && has_field? && respond_to?(:current_field)
      field_data = current_field
      if field_data.respond_to?(:weatherDuration)
        ext = field_data.weatherDuration[weather]
        @field.weatherDuration = ext if ext && ext > @field.weatherDuration
      end
    end
  end

  def pbEndWeather
    defn = CustomWeather.battle_definition(@field.weather)
    return __cw_pbEndWeather if !defn
    old_weather = @field.weather
    msg = defn.message(:end)
    pbDisplay(msg) if msg
    @field.weather = :None
    allBattlers(true).each { |b| b.pbCheckFormOnWeatherChange }
    allBattlers(true).each { |b| b.pbAbilityOnWeatherChange(old_weather) }
    allBattlers(true).each { |b| b.pbItemOnWeatherChange(old_weather) }
  end

  def pbEOREndWeather(priority)
    return __cw_pbEOREndWeather(priority) if !CustomWeather.battle_definition(@field.weather)
    @field.weatherDuration -= 1 if @field.weatherDuration > 0
    if @field.weatherDuration == 0
      pbEndWeather
      pbStartWeather(nil, @field.defaultWeather, false) if @field.defaultWeather != :None
      return if @field.weather == :None
      # The default weather is permanent, so this won't count it down again
      return __cw_pbEOREndWeather(priority) if !CustomWeather.battle_definition(@field.weather)
    end
    defn = CustomWeather.battle_definition(@field.weather)
    weather_data = GameData::BattleWeather.try_get(@field.weather)
    pbCommonAnimation(weather_data.animation) if weather_data
    msg = defn.message(:continue)
    pbDisplay(msg) if msg
    priority.each do |battler|
      if battler.abilityActive?
        Battle::AbilityEffects.triggerEndOfRoundWeather(battler.ability, battler.effectiveWeather, battler, self)
        battler.pbFaint if battler.fainted?
      end
      pbEORWeatherDamage(battler)
    end
  end

  def pbEORWeatherDamage(battler)
    defn = CustomWeather.battle_definition(battler.effectiveWeather)
    return __cw_pbEORWeatherDamage(battler) if !defn
    return if battler.fainted? || !defn.hurts?(battler)
    pbDisplay(defn.message(:damage, battler.pbThis))
    @visuals.pbDamageAnimation(battler)
    battler.pbReduceHP(defn.damage_amount(battler), false)
    battler.pbItemHPHealCheck
    battler.pbFaint if battler.fainted?
  end
end

#===============================================================================
#
#===============================================================================
class Battle::Move
  alias __cw_pbCalcDamageMultipliers pbCalcDamageMultipliers unless method_defined?(:__cw_pbCalcDamageMultipliers)

  def pbCalcDamageMultipliers(user, target, numTargets, type, baseDmg, multipliers)
    __cw_pbCalcDamageMultipliers(user, target, numTargets, type, baseDmg, multipliers)
    defn = CustomWeather.battle_definition(user.effectiveWeather)
    if defn
      boost = defn.type_boost[type] if type
      multipliers[:final_damage_multiplier] *= boost if boost
      multipliers[:attack_multiplier] *= defn.attack_mult.call(user, target, self) if defn.attack_mult
    end
    defn = CustomWeather.battle_definition(target.effectiveWeather)
    if defn&.defense_mult
      multipliers[:defense_multiplier] *= defn.defense_mult.call(user, target, self)
    end
  end
end
