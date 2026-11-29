#===============================================================================
# Starstorm                                                     [BATTLE WEATHER]
# A rain of prismatic stars that twinkle through every colour as they fall.
# Battle: Psychic moves x1.1.
# Star bitmaps from Zer0 Advanced Weather's Starburst (ForeverZer0/Ccoa).
#===============================================================================
module CustomWeather
  class StarstormLayer < ParticleLayer
    COUNT = 200

    STARBURST_PALETTE = [
        Color.new(242, 229, 190), Color.new(233, 210, 142), Color.new(219, 191, 95),
        Color.new(88, 221, 89), Color.new(205, 246, 205), Color.new(44, 166, 0),
        Color.new(102, 181, 221), Color.new(189, 225, 242), Color.new(5, 88, 168),
        Color.new(155, 107, 255), Color.new(216, 197, 255), Color.new(71, 0, 222),
        Color.new(196, 55, 84), Color.new(241, 185, 187), Color.new(178, 15, 56),
        Color.new(255, 180, 85), Color.new(255, 220, 177), Color.new(222, 124, 0)
    ]
    STARBURST_SHAPES = [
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
        .1...1
        ..2.1.
        ...0..
        ..2.2.
        .1...1
      ],
      %w[
        ......
        ...1..
        ...1..
        .22022
        ...1..
        ...1..
      ],
      %w[
        ......
        .1...2
        ..111.
        ..202.
        ..111.
        .2....
      ],
      %w[
        .....
        .....
        ...1.
        ..101
        ...1.
      ],
      %w[
        .....
        .....
        ...3.
        ..343
        ...3.
      ],
      %w[
        ......
        .5...5
        ..5.5.
        ...3..
        ..3.3.
        .3...4
      ],
      %w[
        ......
        ...5..
        ...3..
        .53435
        ...3..
        ...5..
      ],
      %w[
        ......
        ..535.
        .53435
        .34443
        .53435
        ..535.
      ],
      %w[
        ......
        .3...5
        ..555.
        ..343.
        ..555.
        .5....
      ],
      %w[
        .....
        .....
        ...3.
        ..343
        ...3.
      ],
      %w[
        .....
        .....
        ...6.
        ..676
        ...6.
      ],
      %w[
        ......
        .8...8
        ..8.8.
        ...6..
        ..6.6.
        .6...7
      ],
      %w[
        ......
        ...8..
        ...6..
        .86768
        ...6..
        ...8..
      ],
      %w[
        ......
        ..868.
        .86768
        .67776
        .86768
        ..868.
      ],
      %w[
        .....
        .....
        ...6.
        ..676
        ...6.
      ],
      %w[
        .....
        .....
        ...9.
        ..9a9
        ...9.
      ],
      %w[
        ......
        .b...b
        ..b.b.
        ...9..
        ..9.9.
        .9...a
      ],
      %w[
        ......
        ...b..
        ...9..
        .b999b
        ...9..
        ...b..
      ],
      %w[
        ......
        ..b9b.
        .b9a9b
        .9aaa9
        .b9a9b
        ..b9b.
      ],
      %w[
        ...b...
        ..9b9..
        .9a9a9.
        bb9a9bb
        .9a9a9.
        ..9b9..
        ...b...
      ],
      %w[
        .....
        .....
        ...9.
        ..9a9
        ...9.
      ],
      %w[
        .....
        .....
        ...c.
        ..cdc
        ...c.
      ],
      %w[
        ......
        .e...e
        ..e.e.
        ...c..
        ..c.c.
        .c...d
      ],
      %w[
        ......
        ...e..
        ...c..
        .ecdce
        ...c..
        ...e..
      ],
      %w[
        ......
        ..ece.
        .ecdce
        .cdddc
        .ecdce
        ..ece.
      ],
      %w[
        ...e...
        ..cec..
        .cdcdc.
        eecdcee
        .cdcdc.
        ..cec..
        ...e...
      ],
      %w[
        .....
        .....
        ...c.
        ..cdc
        ...c.
      ],
      %w[
        .....
        .....
        ...f.
        ..fgf
        ...f.
      ],
      %w[
        ......
        .h...h
        ..h.h.
        ...f..
        ..f.f.
        .f...g
      ],
      %w[
        ......
        ...h..
        ...f..
        .hfgfh
        ...f..
        ...h..
      ],
      %w[
        ......
        ..hfh.
        .hfgfh
        .fgggf
        .hfgfh
        ..hfh.
      ],
      %w[
        ...h...
        ..fhf..
        .fgfgf.
        hhfgfhh
        .fgfgf.
        ..fhf..
        ...h...
      ],
      %w[
        .....
        .....
        ...f.
        ..fgf
        ...f.
      ],
      %w[
        ....
        ....
        ....
        ...g
      ]
    ]

    def self.build_bitmaps
      return STARBURST_SHAPES.map { |rows| Paint.pixel_art(rows, STARBURST_PALETTE) }
    end

    # Shows the next star frame every 15 frames; going through all of them
    # cycles both the shape and the colour.
    def twinkle(p)
      p.timer = (p.timer + 1) % 15
      return if p.timer != 0
      p.frame  = (p.frame + 1) % @bitmaps.size
      p.bitmap = @bitmaps[p.frame]
    end

    def new_star(p)
      p.frame   = rand(@bitmaps.size)
      p.bitmap  = @bitmaps[p.frame]
      p.timer   = rand(15)
      p.opacity = rand(160) + 95
    end

    def spawn(p)
      new_star(p)
      p.x = spawn_x
      p.y = random_y
    end

    def respawn(p)
      new_star(p)
      if rand(4) == 0   # From the right edge
        p.x = @cam_x + Graphics.width + rand(20)
        p.y = random_y
      else              # From above
        p.x = @cam_x + rand(Graphics.width + 100)
        p.y = @cam_y - p.height - rand(20)
      end
    end

    def update_particle(p)
      twinkle(p)
      p.x -= 2
      p.y += 8
      p.opacity -= 1
      respawn(p) if p.opacity <= 0 || sy(p) > Graphics.height || sx(p) < -p.width ||
                    off_top?(p) || sx(p) > Graphics.width + 40
    end
  end

  battle_weather(:Starstorm,
    layer:      StarstormLayer,
    name:       "Starstorm",
    tone:       proc { |s| Tone.new(s / 12, -s / 14, s / 10, 0) },
    messages:   { start:    "Stars fell from the sky!",
                  continue: "Stars continue falling from above!",
                  end:      "The stars stopped falling." },
    type_boost: { PSYCHIC: 1.1 }
  )
end
