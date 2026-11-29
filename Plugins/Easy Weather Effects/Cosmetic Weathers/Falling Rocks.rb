#===============================================================================
# Falling Rocks                                               [COSMETIC WEATHER]
# Rocks of three sizes falling straight down; bigger ones fall faster.
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class FallingRocksLayer < ClassicLayer
    COUNT = 50
    FALL_SPEED = [10, 5, 7]   # Per rock shape

    ROCK_PALETTE = [
        Color.new(173, 145, 127), Color.new(180, 180, 180), Color.new(193, 177, 180),
        Color.new(195, 159, 153), Color.new(214, 181, 150), Color.new(128, 120, 112),
        Color.new(99, 92, 116), Color.new(107, 89, 79), Color.new(155, 129, 112),
        Color.new(130, 110, 97)
    ]
    ROCK_SHAPES = [
      %w[
        ...000....
        .001230...
        0444223566
        5141230766
        7752308566
        .67755776.
        ...66666..
      ],
      %w[
        .809.
        90307
        6997.
        6666.
      ],
      %w[
        ..6589.
        .583286
        5832296
        9342966
        792966.
        97766..
      ]
    ]

    def self.build_bitmaps
      return ROCK_SHAPES.map { |rows| Paint.pixel_art(rows, ROCK_PALETTE) }
    end

    def reset(p)
      p.frame  = rand(ROCK_SHAPES.size)
      p.bitmap = @bitmaps[p.frame]
    end

    def move(p)
      p.y += FALL_SPEED[p.frame]
      p.opacity -= 1
    end
  end

  cosmetic_weather(:FallingRocks, layer: FallingRocksLayer)
end
