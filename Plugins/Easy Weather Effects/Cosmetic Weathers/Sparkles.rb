#===============================================================================
# Sparkles                                                    [COSMETIC WEATHER]
# :Sparkles   - twinkling stars in mixed colours drifting down
# :SparklesUp - the same, drifting up
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class SparklesLayer < ClassicLayer
    COUNT   = 80
    COLOURS = [:blue, :lavender, :pink, :green, :white]
    DIRECTION = 1   # 1 = down, -1 = up

    SPARKLE_PALETTES = {
      blue: [
        Color.new(77, 136, 225), Color.new(126, 197, 235), Color.new(181, 244, 255),
        Color.new(255, 255, 255)
      ],
      lavender: [
        Color.new(187, 77, 234), Color.new(171, 126, 234), Color.new(197, 181, 255),
        Color.new(255, 255, 255)
      ],
      pink: [
        Color.new(232, 76, 110), Color.new(232, 125, 178), Color.new(255, 181, 234),
        Color.new(255, 255, 255)
      ],
      green: [
        Color.new(85, 226, 74), Color.new(157, 226, 122), Color.new(222, 255, 181),
        Color.new(255, 255, 255)
      ],
      white: [
        Color.new(210, 210, 210), Color.new(218, 218, 218), Color.new(236, 236, 236),
        Color.new(255, 255, 255)
      ]
    }
    SPARKLE_SHAPES = [
      %w[
        ....
        ....
        ....
        ...0
      ],
      %w[
        .....
        .....
        ...0.
        ..010
        ...0.
      ],
      %w[
        ......
        .0...0
        ..1.1.
        ...2..
        ..1.1.
        .0...0
      ],
      %w[
        ......
        ...0..
        ...1..
        .01210
        ...1..
        ...0..
      ],
      %w[
        ......
        .0...0
        ..101.
        ..020.
        ..101.
        .0....
      ],
      %w[
        ......
        ..010.
        .01210
        .12321
        .01210
        ..010.
      ],
      %w[
        ...0...
        ..101..
        .12121.
        0013100
        .12121.
        ..101..
        ...0...
      ]
    ]

    def self.build_bitmaps
      ret = {}
      COLOURS.each do |colour|
        ret[colour] = SPARKLE_SHAPES.map { |rows| Paint.pixel_art(rows, SPARKLE_PALETTES[colour]) }
      end
      return ret
    end

    def reset(p)
      p.pool   = @bitmaps[COLOURS.sample]
      p.frame  = rand(SPARKLE_SHAPES.size)
      p.bitmap = p.pool[p.frame]
      p.timer  = rand(15)
    end

    def move(p)
      p.timer = (p.timer + 1) % 15
      if p.timer == 0
        p.frame  = (p.frame + 1) % SPARKLE_SHAPES.size
        p.bitmap = p.pool[p.frame]
      end
      p.y += self.class::DIRECTION
      p.opacity -= 1
    end
  end

  class SparklesUpLayer < SparklesLayer
    DIRECTION = -1
  end

  cosmetic_weather(:Sparkles,   layer: SparklesLayer)
  cosmetic_weather(:SparklesUp, layer: SparklesUpLayer)
end
