#===============================================================================
# Sun                                                         [VANILLA OVERRIDE]
# Adds rising golden motes to Essentials' :Sun. Its tone and battle weather are
# unchanged.
#===============================================================================
module CustomWeather
  class SunLayer < ParticleLayer
    COUNT = 80

    COLOURS = [
      Color.new(255, 240, 100, 200),
      Color.new(255, 220,  60, 180),
      Color.new(255, 255, 180, 210),
      Color.new(255, 250, 220, 220),
      Color.new(255, 200,  50, 170)
    ]

    # Per colour: 1px dot, 2px dot, horizontal glint, vertical glint.
    def self.build_bitmaps
      ret = []
      COLOURS.each do |c|
        dim = Paint.fade(c, 0.4)
        bm = Bitmap.new(1, 1)
        bm.set_pixel(0, 0, c)
        ret.push(bm)
        bm = Bitmap.new(2, 2)
        bm.fill_rect(0, 0, 2, 2, c)
        ret.push(bm)
        bm = Bitmap.new(6, 1)
        bm.fill_rect(0, 0, 6, 1, dim)
        bm.fill_rect(1, 0, 4, 1, c)
        ret.push(bm)
        bm = Bitmap.new(1, 4)
        bm.fill_rect(0, 0, 1, 4, dim)
        bm.fill_rect(0, 1, 1, 2, c)
        ret.push(bm)
      end
      return ret
    end

    def spawn(p, opacity = rand(160) + 40)
      p.bitmap  = random_bitmap
      p.opacity = opacity
      p.x       = random_x
      p.y       = random_y
      p.phase   = rand(80)      # Sideways drift
      p.phase2  = rand(50)      # Opacity pulse
      p.delay   = rand(3) + 1   # Rises 1px every delay frames
    end

    def update_particle(p)
      p.y -= 1 if every?(p, p.delay)
      p.phase = (p.phase + 1) % 80
      p.x -= 1 if p.phase < 20
      p.x += 1 if p.phase >= 60
      p.phase2 = (p.phase2 + 1) % 50
      p.opacity += (p.phase2 < 25) ? 3 : -3
      p.opacity = p.opacity.clamp(20, 230)
      if sy(p) < -p.height   # Restart below the screen
        spawn(p, rand(60) + 20)
        p.y = @cam_y + Graphics.height + rand(30)
      elsif panned_away_rising?(p)
        spawn(p, rand(60) + 20)
      end
    end
  end

  override_weather(:Sun, layer: SunLayer)
end
