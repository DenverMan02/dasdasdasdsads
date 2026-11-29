#===============================================================================
# Easy Weather Effects - settings
#===============================================================================
module CustomWeather
  # Frames a weather's particles take to fade in when it starts and fade out
  # when it ends (or when you walk onto a map with different weather).
  FADE_FRAMES = 20

  # Draws a black/white overlay matching the screen tone ("Change Screen Tone"
  # events), so weather particles are darkened/brightened along with the map.
  SCREEN_TONE_OVERLAY = true

  # Looping BGS played when an overworld weather starts. When the weather
  # changes to one without a BGS, the previous weather's BGS fades out.
  WEATHER_BGS = {
    Rain:      "Rain",
    Storm:     "Storm",
    HeavyRain: "HeavyStorm",
    Snow:      "Snow",
    Blizzard:  "Blizzard",
    Sandstorm: "Sandstorm",
    Sun:       "Sunny",
    Fog:       "Fog"
  }

  # SE played with each lightning flash during :Storm (nil = silent flash).
  THUNDER_SE = ["OWThunder1", "OWThunder2", nil]

  # Maps that always have a particular weather.
  #   maps:     map IDs in this zone
  #   weather:  weather ID
  #   strength: 0-9, same as "Set Weather Effects" (affects the screen tone)
  #   spread:   how many connected-map hops away from these maps the weather
  #             also appears (0 = only these maps)
  MAP_WEATHER = {
    spore_zone: {
      maps:     [32, 34, 33, 26, 108],
      weather:  :Spores,
      strength: 9,
      spread:   2
    },
    diamond_zone: {
      maps:     [55, 75],
      weather:  :DiamondDust,
      strength: 6,
      spread:   0
    }
  }
end
