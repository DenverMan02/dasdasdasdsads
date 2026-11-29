#===============================================================================
# Fireflies                                                   [COSMETIC WEATHER]
# Glowing motes rising slowly and blinking.
#===============================================================================
module CustomWeather
  class FirefliesLayer < ParticleLayer
    COUNT = 60

    BLINK_LEVELS = [   # Alphas: [core, inner, outer, halo]
      [240, 160, 80, 25],
      [180, 100, 45, 15],
      [ 80,  40, 15,  5]
    ]
    TARGET_OPACITY = [200, 140, 60]   # Per blink level

    def self.build_bitmaps
      return BLINK_LEVELS.map do |core, inner, outer, halo|
        bm = Bitmap.new(11, 11)
        Paint.disc(bm, 5, 5, 5, Color.new(220, 240, 255, halo))
        Paint.disc(bm, 5, 5, 3, Color.new(230, 245, 255, outer))
        Paint.disc(bm, 5, 5, 2, Color.new(245, 252, 255, inner))
        Paint.cross(bm, 5, 5, 1, Color.new(255, 255, 255, core))
        bm
      end
    end

    def setup_fly(p, frame, opacity)
      p.frame          = frame
      p.bitmap         = @bitmaps[frame]
      p.sprite.ox      = 5
      p.sprite.oy      = 5
      p.opacity        = opacity
      p.speed          = rand(20) + 15   # Frames per blink level
      p.timer          = p.speed
      p.phase          = rand(120)       # Sideways drift
      p.delay          = rand(4) + 1     # Rises 1px every delay frames
      p.phase2         = rand(80)        # Bob
    end

    def spawn(p)
      setup_fly(p, rand(3), rand(180) + 50)
      p.x = random_x
      p.y = random_y
    end

    def update_particle(p)
      p.y -= 1 if every?(p, p.delay)
      p.phase = (p.phase + 1) % 120
      p.x -= 1 if p.phase < 30
      p.x += 1 if p.phase >= 90
      p.phase2 = (p.phase2 + 1) % 80
      p.y -= 1 if p.phase2 == 20
      p.y += 1 if p.phase2 == 60
      p.timer -= 1
      if p.timer <= 0
        p.frame  = (p.frame + 1) % 3
        p.bitmap = @bitmaps[p.frame]
        p.timer  = p.speed + rand(10) - 5
      end
      p.opacity += (TARGET_OPACITY[p.frame] > p.opacity) ? 4 : -4
      if sy(p) < -20   # Restart below the screen
        setup_fly(p, 2, 30)
        p.x = random_x
        p.y = @cam_y + Graphics.height + rand(40) + 20
      elsif panned_away_rising?(p)
        setup_fly(p, 2, 30)
        p.x = random_x
        p.y = random_y
      end
    end
  end

  cosmetic_weather(:Fireflies,
    layer: FirefliesLayer,
    tone:  proc { |s| Tone.new(-s / 16, -s / 12, s / 10, 0) }
  )
end
