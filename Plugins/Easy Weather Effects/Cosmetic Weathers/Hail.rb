#===============================================================================
# Hail                                                        [COSMETIC WEATHER]
# Fast-falling hailstones. Its :Hail category makes battles start in hail
# (or snow, with USE_SNOWSTORM_WEATHER_INSTEAD_OF_HAIL), like Essentials' Snow.
# Bitmap from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class HailLayer < ClassicLayer
    COUNT = 150

    HAIL_PALETTE = [
        Color.new(215, 227, 227, 150), Color.new(222, 239, 243, 250), Color.new(233, 233, 233, 250),
        Color.new(214, 217, 217, 150)
    ]
    HAIL_SHAPES = [
      %w[
        .00.
        0123
        0223
        .33.
      ]
    ]

    def self.build_bitmaps
      return HAIL_SHAPES.map { |rows| Paint.pixel_art(rows, HAIL_PALETTE) }
    end

    def reset(p)
      p.bitmap = @bitmaps[0]
    end

    def move(p)
      p.x -= 1
      p.y += 18
      p.opacity -= 15
    end
  end

  cosmetic_weather(:Hail,
    layer:    HailLayer,
    category: :Hail,
    tone:     proc { |s| Tone.new(s / 4, s / 4, s / 4, 0) }
  )
end
