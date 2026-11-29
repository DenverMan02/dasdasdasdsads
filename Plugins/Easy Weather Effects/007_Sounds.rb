#===============================================================================
# Weather BGS and storm thunder.
#===============================================================================
class Game_Screen
  alias __cw_weather weather unless method_defined?(:__cw_weather)

  def weather(type, power, duration)
    old_type = @weather_type
    __cw_weather(type, power, duration)
    return if @weather_type == old_type
    bgs = CustomWeather::WEATHER_BGS[@weather_type]
    if bgs
      pbBGSPlay(bgs)
    elsif CustomWeather::WEATHER_BGS[old_type]
      pbBGSFade(duration / 20.0)   # duration is in 1/20ths of a second
    end
  end
end

module RPG
  class Weather
    alias __cw_update update unless method_defined?(:__cw_update)

    def update
      if @type == :Storm && !@fading && @time_until_flash > 0 &&
         @time_until_flash - Graphics.delta <= 0
        se = CustomWeather::THUNDER_SE.sample
        pbSEPlay(se) if se
      end
      __cw_update
    end
  end
end
