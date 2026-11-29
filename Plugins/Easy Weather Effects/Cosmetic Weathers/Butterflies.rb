#===============================================================================
# Butterflies                                                 [COSMETIC WEATHER]
# Fluttering butterflies in mixed colours.
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class ButterfliesLayer < ClassicLayer
    COUNT   = 30
    COLOURS = [:violet, :red, :yellow, :aqua, :green]

    BUTTERFLY_PALETTES = {
      violet: [
        Color.new(163, 53, 204), Color.new(173, 73, 204), Color.new(247, 163, 255),
        Color.new(121, 33, 165), Color.new(209, 128, 242)
      ],
      red: [
        Color.new(204, 53, 55), Color.new(206, 76, 74), Color.new(255, 178, 163),
        Color.new(175, 35, 49), Color.new(252, 131, 137)
      ],
      yellow: [
        Color.new(209, 190, 75), Color.new(254, 228, 131), Color.new(255, 255, 162),
        Color.new(177, 141, 34), Color.new(205, 178, 52)
      ],
      aqua: [
        Color.new(53, 204, 201), Color.new(73, 204, 204), Color.new(163, 241, 255),
        Color.new(34, 173, 159), Color.new(129, 249, 243)
      ],
      green: [
        Color.new(63, 204, 53), Color.new(77, 204, 73), Color.new(163, 255, 173),
        Color.new(54, 170, 34), Color.new(138, 247, 128)
      ]
    }
    BUTTERFLY_SHAPES = [
      %w[
        .00...00.
        0120.0210
        022202220
        .3113113.
        .023.320.
        .00...00.
      ],
      %w[
        ..00.00..
        022202220
        022101220
        .3003003.
        .013.310.
        ..0...0..
      ],
      %w[
        .00...00.
        0120.0210
        022202220
        .3113113.
        .023.320.
        .00...00.
      ],
      %w[
        .00.00.
        022.220
        0220220
        .31013.
        .11311.
        .03.30.
      ],
      %w[
        .00...00.
        .023.320.
        .3113113.
        022202220
        0120.0210
        .00...00.
      ],
      %w[
        ..0...0..
        .013.310.
        .3003003.
        022101220
        022202220
        ..00.00..
      ],
      %w[
        .00...00.
        .023.320.
        .3113113.
        022202220
        0120.0210
        .00...00.
      ],
      %w[
        .03.30.
        .11311.
        .31013.
        0220220
        022.220
        .00.00.
      ],
      %w[
        ..400..
        441210.
        442220.
        432210.
        .31103.
        ..30110
        ...300.
      ],
      %w[
        .110...
        41214..
        431214.
        ..3414.
        ....414
        .....41
      ],
      %w[
        ..443..
        441223.
        412224.
        .421414
        ..44114
        ....44.
      ],
      %w[
        .110...
        44214..
        431214.
        ..3414.
        ....414
        .....44
      ],
      %w[
        ..004..
        .012144
        .022244
        .012234
        .30113.
        01103..
        .003...
      ],
      %w[
        ...011.
        ..41214
        .412134
        .4143..
        414....
        14.....
      ],
      %w[
        ..344..
        .322144
        .422214
        414124.
        41144..
        .44....
      ],
      %w[
        ...011.
        ..41244
        .412134
        .4143..
        414....
        44.....
      ]
    ]

    # Shapes are 4 wing frames for each direction: up, down, left, right.
    # [dx, dy] per frame, then extra [dx, dy] on wing frames 0 and 2.
    MOVES = [
      [[0, -1], [-1, 0], [1, 0]],   # Up
      [[0, 1],  [1, 0],  [-1, 0]],  # Down
      [[-1, 0], [0, -1], [0, 1]],   # Left
      [[1, 0],  [0, -1], [0, 1]]    # Right
    ]

    def self.build_bitmaps
      ret = {}
      COLOURS.each do |colour|
        ret[colour] = BUTTERFLY_SHAPES.map { |rows| Paint.pixel_art(rows, BUTTERFLY_PALETTES[colour]) }
      end
      return ret
    end

    def reset(p)
      p.pool   = @bitmaps[COLOURS.sample]
      p.family = rand(4)   # Direction
      p.frame  = rand(4)   # Wing frame
      p.bitmap = p.pool[(p.family * 4) + p.frame]
    end

    def move(p)
      p.frame = (p.frame + 1) % 4 if every?(p, 5)
      p.family = (p.family + 1) % 4 if rand(20) == 0   # Change direction
      p.bitmap = p.pool[(p.family * 4) + p.frame]
      step, frame0, frame2 = MOVES[p.family]
      extra = { 0 => frame0, 2 => frame2 }[p.frame] || [0, 0]
      p.x += step[0] + extra[0]
      p.y += step[1] + extra[1]
    end
  end

  cosmetic_weather(:Butterflies, layer: ButterfliesLayer)
end
