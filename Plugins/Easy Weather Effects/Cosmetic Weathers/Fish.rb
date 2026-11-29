#===============================================================================
# Fish                                                        [COSMETIC WEATHER]
# Small fish swimming left in waves, darting every so often. For underwater maps.
# Bitmap from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class FishLayer < ClassicLayer
    COUNT = 25

    FISH_PALETTE = [
        Color.new(114, 114, 114), Color.new(86, 86, 86), Color.new(177, 170, 170),
        Color.new(113, 154, 170), Color.new(143, 166, 191), Color.new(149, 175, 202),
        Color.new(133, 138, 132), Color.new(207, 208, 206), Color.new(160, 166, 160),
        Color.new(229, 229, 231), Color.new(176, 173, 184)
    ]
    FISH_SHAPES = [
      %w[
        ...000000000.......
        .102334554460011620
        162708227777222601.
        127706777799977260.
        .111202228660011026
        ...a11000000.......
      ]
    ]

    def self.build_bitmaps
      return FISH_SHAPES.map { |rows| Paint.pixel_art(rows, FISH_PALETTE) }
    end

    def reset(p)
      p.bitmap = @bitmaps[0]
      p.phase  = rand(200)
    end

    def move(p)
      p.phase = (p.phase + 1) % 200
      p.x -= rand(2) + 1
      p.x -= 3 if p.phase >= 180   # Dart
      p.y -= 1 if p.phase < 75
      p.y += 1 if p.phase.between?(75, 150)
    end
  end

  cosmetic_weather(:Fish, layer: FishLayer)
end
