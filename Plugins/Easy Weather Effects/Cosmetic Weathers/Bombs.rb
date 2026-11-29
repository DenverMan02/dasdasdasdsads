#===============================================================================
# Bombs                                                       [COSMETIC WEATHER]
# :WaterBombs, :FlareBombs, :IceBombs - balls lobbed down-left that burst on
# landing.
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class BombsLayer < ClassicLayer
    COUNT  = 30
    COLOUR = :water

    BOMB_PALETTES = {
      water: [
        Color.new(197, 253, 254, 160), Color.new(197, 253, 254, 160)
      ],
      flare: [
        Color.new(205, 194, 23), Color.new(248, 88, 0)
      ],
      ice: [
        Color.new(181, 244, 255), Color.new(181, 244, 255)
      ]
    }
    BOMB_SHAPES = [
      %w[
        ..0000..
        ..0000..
        00000000
        00000000
        00001111
        00001111
        ..1100..
        ..1100..
      ]
    ]

    BOMB_IMPACT_PALETTES = {
      water: [
        Color.new(197, 253, 254, 160), Color.new(197, 253, 254, 160)
      ],
      flare: [
        Color.new(205, 194, 23), Color.new(248, 88, 0)
      ],
      ice: [
        Color.new(181, 244, 255), Color.new(181, 244, 255)
      ]
    }
    BOMB_IMPACT_SHAPES = [
      %w[
        .011111.
        0......0
        0......0
        0......0
        .111111.
      ]
    ]

    def self.build_bitmaps
      return { bomb:   Paint.pixel_art(BOMB_SHAPES[0], BOMB_PALETTES[self::COLOUR]),
               impact: Paint.pixel_art(BOMB_IMPACT_SHAPES[0], BOMB_IMPACT_PALETTES[self::COLOUR]) }
    end

    def reset(p)
      p.bitmap = @bitmaps[:bomb]
      p.timer  = rand(15) + 1   # > 0 = falling, < 0 = burst frames left
    end

    def move(p)
      if p.timer > 0
        if rand(20) == 0   # Land and burst
          p.bitmap = @bitmaps[:impact]
          p.timer  = -5
        else
          p.x -= 3
          p.y += 5
        end
      else
        p.timer += 1
        p.opacity = 0 if p.timer == 0   # Respawn
      end
    end
  end

  class WaterBombsLayer < BombsLayer; COLOUR = :water; end
  class FlareBombsLayer < BombsLayer; COLOUR = :flare; end
  class IceBombsLayer   < BombsLayer; COLOUR = :ice;   end

  cosmetic_weather(:WaterBombs, layer: WaterBombsLayer)
  cosmetic_weather(:FlareBombs, layer: FlareBombsLayer)
  cosmetic_weather(:IceBombs,   layer: IceBombsLayer)
end
