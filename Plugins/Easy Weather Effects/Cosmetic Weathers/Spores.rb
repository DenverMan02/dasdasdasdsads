#===============================================================================
# Spores                                                      [COSMETIC WEATHER]
# Bright coloured specks wandering in random directions.
#===============================================================================
module CustomWeather
  class SporesLayer < ParticleLayer
    COUNT = 80

    COLOURS = [
      Color.new( 80, 220, 255, 230),
      Color.new( 60, 140, 255, 220),
      Color.new(255, 230,  60, 225),
      Color.new(100, 255, 120, 215),
      Color.new(255,  90, 180, 225),
      Color.new(255, 255, 255, 240),
      Color.new(185, 100, 255, 210),
      Color.new( 80, 255, 210, 215)
    ]

    # 1px, 2px, and 3px with a dim halo, for each colour.
    def self.build_bitmaps
      ret = []
      COLOURS.each do |c|
        bm = Bitmap.new(1, 1)
        bm.set_pixel(0, 0, c)
        ret.push(bm)
        bm = Bitmap.new(2, 2)
        bm.fill_rect(0, 0, 2, 2, c)
        ret.push(bm)
        bm = Bitmap.new(3, 3)
        bm.fill_rect(0, 0, 3, 3, Paint.fade(c, 0.55))
        bm.set_pixel(1, 1, c)
        ret.push(bm)
      end
      return ret
    end

    # Velocities are in tenths of a pixel per frame.
    def spawn(p)
      p.bitmap  = random_bitmap
      p.opacity = rand(160) + 60
      p.x       = spawn_x
      p.y       = random_y
      p.vx      = rand(5) - 2
      p.vy      = rand(5) - 2
      p.vx      = 1 if p.vx == 0 && p.vy == 0
      p.ax      = 0   # Sub-pixel accumulators
      p.ay      = 0
      p.phase   = rand(60)   # Twinkle
    end

    def update_particle(p)
      p.ax += p.vx
      p.ay += p.vy
      if p.ax.abs >= 10
        p.x += p.ax / 10
        p.ax %= 10
      end
      if p.ay.abs >= 10
        p.y += p.ay / 10
        p.ay %= 10
      end
      if (@frame_count + (p.index * 7)) % 90 == 0   # Change direction slightly
        p.vx = (p.vx + rand(3) - 1).clamp(-3, 3)
        p.vy = (p.vy + rand(3) - 1).clamp(-3, 3)
        p.vx = 1 if p.vx == 0 && p.vy == 0
      end
      p.phase = (p.phase + 1) % 60
      p.opacity += if p.phase < 15    then 3
                   elsif p.phase < 30 then -1
                   elsif p.phase < 45 then -3
                   else                    1
                   end
      p.opacity = p.opacity.clamp(30, 240)
      # Wrap around the camera
      p.x = @cam_x + Graphics.width  if p.x < @cam_x - 4
      p.x = @cam_x                   if p.x > @cam_x + Graphics.width + 4
      p.y = @cam_y + Graphics.height if p.y < @cam_y - 4
      p.y = @cam_y                   if p.y > @cam_y + Graphics.height + 4
    end
  end

  cosmetic_weather(:Spores,
    layer: SporesLayer,
    tone:  proc { |s| Tone.new(-s / 10, -s / 8, s / 8, s / 10) }
  )
end
