#===============================================================================
# Falling Ash                                                 [COSMETIC WEATHER]
# Grey flecks of ash drifting down.
#===============================================================================
module CustomWeather
  class FallingAshLayer < ParticleLayer
    COUNT = 320

    FLECKS = [   # [width, height, colour, irregular]
      [2, 2, Color.new(200, 200, 200, 160), false],
      [2, 2, Color.new(180, 180, 180, 140), false],
      [2, 2, Color.new(210, 205, 200, 130), false],
      [3, 2, Color.new(160, 160, 160, 170), false],
      [2, 3, Color.new(170, 165, 160, 160), false],
      [4, 3, Color.new(140, 140, 140, 175), true],
      [3, 4, Color.new(130, 125, 120, 185), true],
      [4, 4, Color.new(110, 110, 110, 145), true],
      [5, 3, Color.new(150, 148, 145, 155), true],
      [3, 5, Color.new(120, 118, 115, 165), true]
    ]

    # Irregular flecks have no corners and slightly uneven alpha.
    def self.build_bitmaps
      return FLECKS.map do |w, h, c, irregular|
        bm = Bitmap.new(w, h)
        if irregular
          w.times do |x|
            h.times do |y|
              next if [0, w - 1].include?(x) && [0, h - 1].include?(y)
              alpha = (c.alpha + rand(40) - 20).clamp(0, 255)
              bm.set_pixel(x, y, Color.new(c.red, c.green, c.blue, alpha))
            end
          end
        else
          bm.fill_rect(0, 0, w, h, c)
        end
        bm
      end
    end

    def spawn(p)
      p.bitmap  = random_bitmap
      p.opacity = rand(160) + 40
      p.x       = spawn_x
      p.y       = random_y
      p.speed   = rand(2) + 1   # 1 = half speed, 2 = full speed
      p.phase   = rand(120)     # Sway
    end

    def update_particle(p)
      p.y += 1 if p.speed == 2 || every?(p, 2)
      p.phase = (p.phase + 1) % 120
      p.x -= 1 if p.phase < 30
      p.x += 1 if p.phase >= 90
      p.opacity += rand(3) - 1
      if sy(p) > Graphics.height + p.height   # Restart above the screen
        spawn(p)
        p.y = @cam_y - p.height - rand(20)
      elsif panned_away_falling?(p)
        spawn(p)
      end
    end
  end

  cosmetic_weather(:FallingAsh,
    layer: FallingAshLayer,
    tone:  proc { |s| Tone.new(-s / 8, -s / 10, -s / 12, s / 5) }
  )
end
