#===============================================================================
# Leaves                                                      [COSMETIC WEATHER]
# :FallingLeaves  - green leaves drifting down
# :AutumnLeaves   - autumn/yellow/red leaves drifting down
# :BlowingLeaves  - autumn leaves blown sideways
# :SwirlingLeaves - green leaves caught in swirling gusts
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class LeavesLayer < ClassicLayer
    COUNT   = 60
    COLOURS = [:green]   # Keys of LEAF_PALETTES, picked at random per leaf

    LEAF_PALETTES = {
      green: [
        Color.new(62, 76, 31), Color.new(76, 91, 43), Color.new(105, 114, 66),
        Color.new(128, 136, 88), Color.new(146, 154, 106)
      ],
      yellow: [
        Color.new(110, 104, 3), Color.new(205, 194, 23), Color.new(186, 176, 14),
        Color.new(218, 207, 36), Color.new(227, 217, 56)
      ],
      autumn: [
        Color.new(248, 88, 0), Color.new(144, 80, 56), Color.new(152, 0, 0),
        Color.new(232, 160, 128), Color.new(72, 40, 0)
      ],
      red_maple: [
        Color.new(255, 0, 0), Color.new(179, 17, 17), Color.new(141, 9, 9),
        Color.new(179, 17, 17), Color.new(141, 9, 9)
      ]
    }
    LEAF_SHAPES = [
      %w[
        .0.....
        .10....
        ..202..
        ..1112.
        ..11032
        ...1023
        ....103
        ......2
      ],
      %w[
        ........
        .1......
        .1223...
        ..0033..
        ..10233.
        ...1023.
        .....022
      ],
      %w[
        .......
        .0.....
        .11....
        ..101..
        ..1103.
        ...1022
        ....113
        ......2
      ],
      %w[
        ........
        ........
        ........
        0.......
        01230..1
        .0134321
        ..11321.
      ],
      %w[
        ........
        ........
        ......10
        ....112.
        ..02232.
        .12341..
        ..011...
      ],
      %w[
        ........
        ........
        ......11
        ....112.
        ...1234.
        .12443..
        ..123...
      ],
      %w[
        .......
        ......1
        ....110
        ...1120
        ..1231.
        .1211..
        .01....
      ],
      %w[
        .......
        ......1
        ....111
        ...0111
        ..0122.
        .0133..
        ..13...
      ],
      %w[
        .......
        ......1
        ....110
        ...1120
        ..1231.
        .1211..
        .01....
      ],
      %w[
        ........
        ........
        ......11
        ....112.
        ...1234.
        .12443..
        ..123...
      ],
      %w[
        ........
        ........
        ......10
        ....112.
        ..02232.
        .12341..
        ..011...
      ],
      %w[
        ........
        ........
        ........
        0.......
        01230..1
        .0134321
        ..11321.
      ],
      %w[
        .......
        .0.....
        .11....
        ..101..
        ..1103.
        ...1022
        ....113
        ......2
      ]
    ]

    def self.build_bitmaps
      ret = {}
      self::COLOURS.each do |colour|
        ret[colour] = LEAF_SHAPES.map { |rows| Paint.pixel_art(rows, LEAF_PALETTES[colour]) }
      end
      return ret
    end

    def reset(p)
      p.pool   = @bitmaps[self.class::COLOURS.sample]
      p.frame  = rand(LEAF_SHAPES.size)
      p.bitmap = p.pool[p.frame]
      p.phase  = rand(50)   # Swirl position
    end

    def move(p)
      return if rand(20) != 0   # Tumble to the next leaf shape
      p.frame  = (p.frame + 1) % LEAF_SHAPES.size
      p.bitmap = p.pool[p.frame]
    end
  end

  class FallingLeavesLayer < LeavesLayer
    def move(p)
      super
      p.y += 1
    end
  end

  class AutumnLeavesLayer < FallingLeavesLayer
    COLOURS = [:autumn, :yellow, :red_maple]
  end

  class BlowingLeavesLayer < LeavesLayer
    COLOURS = [:autumn, :yellow, :red_maple]

    def move(p)
      super
      p.x -= 10
      p.y += rand(4)
    end
  end

  class SwirlingLeavesLayer < LeavesLayer
    # [last swirl step, dx, dy]: one loop of the swirl, 87 frames long
    SWIRL = [
      [10, -4, -2], [16, -2, -4], [20,  0, -3], [30,  1, -2], [36,  3, -1], [40,  5,  0],
      [46,  3,  1], [58,  1,  2], [64,  0,  3], [70, -1,  2], [81, -3,  1], [87, -5,  0]
    ]

    def move(p)
      super
      if p.phase == 0   # Blowing along until the next gust
        p.phase = 1 if rand(200) == 0
        p.x -= 5
        p.y += 1
        return
      end
      _, dx, dy = SWIRL.find { |step| p.phase <= step[0] }
      p.x += dx
      p.y += dy
      p.phase = (p.phase + 1) % 88
    end
  end

  cosmetic_weather(:FallingLeaves,  layer: FallingLeavesLayer)
  cosmetic_weather(:AutumnLeaves,   layer: AutumnLeavesLayer)
  cosmetic_weather(:BlowingLeaves,  layer: BlowingLeavesLayer)
  cosmetic_weather(:SwirlingLeaves, layer: SwirlingLeavesLayer)
end
