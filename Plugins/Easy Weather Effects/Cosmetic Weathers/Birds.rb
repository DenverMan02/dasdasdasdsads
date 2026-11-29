#===============================================================================
# Birds                                                       [COSMETIC WEATHER]
# A flock flying left, bobbing up and down.
# Bitmaps from Zer0 Advanced Weather (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class BirdsLayer < ClassicLayer
    COUNT = 15

    BIRD_PALETTE = [
        Color.new(100, 100, 100), Color.new(170, 170, 170), Color.new(136, 136, 136),
        Color.new(204, 204, 204), Color.new(255, 255, 255), Color.new(73, 51, 87),
        Color.new(240, 240, 240), Color.new(191, 90, 97), Color.new(223, 130, 142)
    ]
    BIRD_SHAPES = [
      %w[
        .......000..
        .....01120..
        ...012344444
        ...524233415
        .2201413415.
        .44414231...
        .5144310....
        ..04444140..
        ....511140..
        ......5.55..
      ],
      %w[
        .....0.30.
        .....1043.
        .....12460
        .....13330
        ....014340
        ....141360
        ....40332.
        ..2012320.
        .7243120..
        .5144320..
        ...1444341
        ....213013
        ......57.5
      ],
      %w[
        ....2000....
        ...24313....
        ...744410...
        ..2144441...
        034144213441
        .52421231140
        ..5515555.55
      ],
      %w[
        ...22.......
        ...3410.....
        ..8144440...
        ...214434411
        ..2244441043
        012446145715
        ..443310....
        .264100.....
        2400........
      ]
    ]

    def self.build_bitmaps
      return BIRD_SHAPES.map { |rows| Paint.pixel_art(rows, BIRD_PALETTE) }
    end

    def reset(p)
      p.frame  = rand(4)
      p.bitmap = @bitmaps[p.frame]
      p.phase  = rand(50)   # Bob, cycles every 120 frames
    end

    def move(p)
      if every?(p, 5)
        p.frame  = (p.frame + 1) % 4
        p.bitmap = @bitmaps[p.frame]
      end
      p.x -= rand(2) + 3
      p.y += if p.phase < 20    then -1
             elsif p.phase == 20 then 0
             elsif p.phase < 40  then 1
             elsif p.phase == 40 then 0
             elsif p.phase < 70  then -1
             elsif p.phase == 70 then 0
             else                     1
             end
      p.phase = (p.phase + 1) % 120
    end
  end

  cosmetic_weather(:Birds, layer: BirdsLayer)
end
