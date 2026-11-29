#===============================================================================
# Meteors                                                     [COSMETIC WEATHER]
# Meteors streaking down-left and bursting on impact.
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class MeteorsLayer < ClassicLayer
    COUNT = 25

    METEOR_PALETTE = [
        Color.new(179, 17, 17), Color.new(248, 88, 0), Color.new(232, 160, 128)
    ]
    METEOR_SHAPES = [
      %w[
        ...........000
        ..........000.
        .........000..
        .......1000...
        .....01000....
        ....010001....
        ...110101.....
        .21201011.....
        21100112......
        2112112.......
        2221222.......
        22222.........
      ]
    ]

    IMPACT_PALETTE = [
        Color.new(179, 17, 17), Color.new(248, 88, 0)
    ]
    IMPACT_SHAPES = [
      %w[
        ...............
        ......011111111
        ...010.........
        ..1............
        .1.............
        1..............
        11.............
        ..10...........
        ....1111.......
        .......00000000
      ]
    ]

    def self.build_bitmaps
      return { meteor: Paint.pixel_art(METEOR_SHAPES[0], METEOR_PALETTE),
               impact: Paint.pixel_art(IMPACT_SHAPES[0], IMPACT_PALETTE) }
    end

    def reset(p)
      p.bitmap = @bitmaps[:meteor]
      p.timer  = rand(15) + 1   # > 0 = falling, < 0 = impact frames left
    end

    def move(p)
      if p.timer > 0
        if rand(20) == 0   # Impact
          p.bitmap = @bitmaps[:impact]
          p.timer  = -5
        else
          p.x -= 6
          p.y += 10
        end
      else
        p.timer += 1
        p.opacity = 0 if p.timer == 0   # Respawn
      end
    end
  end

  cosmetic_weather(:Meteors, layer: MeteorsLayer)
end
