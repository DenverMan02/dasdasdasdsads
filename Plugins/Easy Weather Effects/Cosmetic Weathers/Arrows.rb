#===============================================================================
# Arrows                                                      [COSMETIC WEATHER]
# A volley of arrows raining down-left.
# Bitmap from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class ArrowsLayer < ClassicLayer
    COUNT = 30

    ARROW_PALETTE = [
        Color.new(255, 255, 255), Color.new(180, 180, 180), Color.new(80, 50, 20),
        Color.new(38, 0, 0), Color.new(73, 10, 42)
    ]
    ARROW_SHAPES = [
      %w[
        ...................01.2
        ..................1012.
        .................010211
        .................012000
        .................02111.
        .................2000..
        ................2......
        ...............2.......
        ..............2........
        .............2.........
        ............2..........
        ...........2...........
        ..........2............
        .........2.............
        ........2..............
        .......2...............
        ......2................
        .....2.................
        ....2..................
        .333...................
        3413...................
        3143...................
        333....................
      ]
    ]

    def self.build_bitmaps
      return ARROW_SHAPES.map { |rows| Paint.pixel_art(rows, ARROW_PALETTE) }
    end

    def reset(p)
      p.bitmap = @bitmaps[0]
    end

    def move(p)
      p.x -= 7
      p.y += 10
    end
  end

  cosmetic_weather(:Arrows, layer: ArrowsLayer)
end
