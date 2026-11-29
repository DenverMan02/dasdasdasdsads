#===============================================================================
# Starbursts                                                  [COSMETIC WEATHER]
# :Starburst          - prismatic twinkling stars drifting down
# :StarburstUp        - the same, drifting up
# :StarburstRain      - the same, falling fast (Starstorm without battle effects)
# :MonoStarburst      - single-colour stars drifting down
# :MonoStarburstUp    - the same, drifting up
# :MonoStarburstRain  - the same, falling fast
# Set MONO_STARBURST_COLOUR below to pick the single colour.
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  # :yellow, :green, :aqua, :blue, :violet, :red or :black
  MONO_STARBURST_COLOUR = :yellow

  class StarburstLayer < ClassicLayer
    COUNT = 80
    MOVE  = [0, 1]   # [dx, dy] per frame

    def self.build_bitmaps
      return StarstormLayer.bitmaps
    end

    def reset(p)
      p.frame  = rand(@bitmaps.size)
      p.bitmap = @bitmaps[p.frame]
      p.timer  = rand(15)
    end

    def move(p)
      p.timer = (p.timer + 1) % 15
      if p.timer == 0   # Next frame (shape and colour)
        p.frame  = (p.frame + 1) % @bitmaps.size
        p.bitmap = @bitmaps[p.frame]
      end
      p.x += self.class::MOVE[0]
      p.y += self.class::MOVE[1]
      p.opacity -= 1
    end
  end

  class StarburstUpLayer < StarburstLayer
    MOVE = [0, -1]
  end

  class StarburstRainLayer < StarburstLayer
    MOVE = [-2, 8]
  end

  class MonoStarburstLayer < StarburstLayer
    MONO_PALETTES = {
      yellow: [
        Color.new(242, 229, 190), Color.new(233, 210, 142), Color.new(219, 191, 95)
      ],
      green: [
        Color.new(198, 239, 189), Color.new(159, 232, 141), Color.new(115, 216, 95)
      ],
      aqua: [
        Color.new(189, 237, 231), Color.new(139, 229, 217), Color.new(94, 214, 202)
      ],
      blue: [
        Color.new(187, 195, 234), Color.new(138, 153, 226), Color.new(93, 108, 211)
      ],
      violet: [
        Color.new(221, 185, 232), Color.new(205, 139, 224), Color.new(189, 94, 209)
      ],
      red: [
        Color.new(229, 183, 196), Color.new(221, 139, 161), Color.new(206, 92, 117)
      ],
      black: [
        Color.new(85, 0, 0), Color.new(0, 0, 0), Color.new(0, 0, 0)
      ]
    }
    MONO_SHAPES = [
      %w[
        ....
        ....
        ....
        ...0
      ],
      %w[
        .....
        .....
        ...1.
        ..101
        ...1.
      ],
      %w[
        ......
        .2...2
        ..2.2.
        ...1..
        ..1.1.
        .1...0
      ],
      %w[
        ......
        ...2..
        ...1..
        .21012
        ...1..
        ...2..
      ],
      %w[
        ......
        ..212.
        .21012
        .10001
        .21012
        ..212.
      ],
      %w[
        ...2...
        ..121..
        .10101.
        2210122
        .10101.
        ..121..
        ...2...
      ],
      %w[
        .....
        .....
        ...1.
        ..101
        ...1.
      ],
      %w[
        ....
        ....
        ....
        ...0
      ]
    ]

    def self.build_bitmaps
      palette = MONO_PALETTES[MONO_STARBURST_COLOUR]
      return MONO_SHAPES.map { |rows| Paint.pixel_art(rows, palette) }
    end
  end

  class MonoStarburstUpLayer < MonoStarburstLayer
    MOVE = [0, -1]
  end

  class MonoStarburstRainLayer < MonoStarburstLayer
    MOVE = [-2, 8]
  end

  cosmetic_weather(:Starburst,         layer: StarburstLayer)
  cosmetic_weather(:StarburstUp,       layer: StarburstUpLayer)
  cosmetic_weather(:StarburstRain,     layer: StarburstRainLayer)
  cosmetic_weather(:MonoStarburst,     layer: MonoStarburstLayer)
  cosmetic_weather(:MonoStarburstUp,   layer: MonoStarburstUpLayer)
  cosmetic_weather(:MonoStarburstRain, layer: MonoStarburstRainLayer)
end
