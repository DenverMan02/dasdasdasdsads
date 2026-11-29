#===============================================================================
# Feathers                                                    [COSMETIC WEATHER]
# Tiny white feathers wandering on the breeze.
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class FeathersLayer < ClassicLayer
    COUNT = 60

    FEATHER_PALETTE = [
        Color.new(214, 217, 217, 150), Color.new(255, 255, 255)
    ]
    FEATHER_SHAPES = [
      %w[
        ...
        ..0
        10.
      ],
      %w[
        1.
        0.
        .0
      ],
      %w[
        .01
        0..
      ],
      %w[
        .0.
        ..0
        ..1
      ]
    ]

    def self.build_bitmaps
      return FEATHER_SHAPES.map { |rows| Paint.pixel_art(rows, FEATHER_PALETTE) }
    end

    def reset(p)
      p.frame  = rand(4)
      p.bitmap = @bitmaps[p.frame]
      p.timer  = rand(15)
      p.phase  = rand(50)   # First half drifts up-left, second half down-right
    end

    def move(p)
      p.timer = (p.timer + 1) % 15
      if p.timer == 0
        p.frame  = (p.frame + 1) % 4
        p.bitmap = @bitmaps[p.frame]
      end
      p.x -= 1 if rand(100) == 0
      p.y -= 1 if rand(100) == 0
      step = (p.phase < 50) ? -1 : 1
      if rand(2) == 0
        p.x += step
      else
        p.y += step
      end
      p.phase = (p.phase + 1) % 100
    end
  end

  cosmetic_weather(:Feathers, layer: FeathersLayer)
end
