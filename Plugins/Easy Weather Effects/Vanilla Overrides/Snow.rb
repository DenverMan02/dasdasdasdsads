#===============================================================================
# Snow                                                        [VANILLA OVERRIDE]
# Replaces the particles of Essentials' :Snow. Its tone and battle weather are
# unchanged.
#===============================================================================
module CustomWeather
  class SnowLayer < ParticleLayer
    COUNT = 290

    FALL_SPEED = [1, 3, 5, 7]       # Per flake size; bigger flakes are nearer
    SWAY_RANGE = [40, 30, 20, 10]

    def self.build_bitmaps
      c1 = Color.new(255, 255, 255, 255)
      c2 = Color.new(255, 255, 255, 200)
      c3 = Color.new(255, 255, 255, 130)
      ret = []
      bm = Bitmap.new(3, 3)
      bm.fill_rect(0, 0, 3, 3, c3)
      Paint.cross(bm, 1, 1, 1, c2)
      bm.set_pixel(1, 1, c1)
      ret.push(bm)
      bm = Bitmap.new(4, 4)
      Paint.cross(bm, 1, 1, 1, c3, 2)
      bm.fill_rect(1, 1, 2, 2, c1)
      ret.push(bm)
      bm = Bitmap.new(5, 5)
      Paint.cross(bm, 1, 1, 1, c3, 3)
      bm.fill_rect(1, 1, 3, 3, c2)
      Paint.cross(bm, 2, 2, 1, c1)
      ret.push(bm)
      bm = Bitmap.new(7, 7)
      bm.fill_rect(1, 1, 5, 5, c3)
      Paint.cross(bm, 2, 2, 2, c3, 3)
      bm.fill_rect(2, 1, 3, 5, c2)
      bm.fill_rect(1, 2, 5, 3, c2)
      bm.fill_rect(2, 2, 3, 3, c1)
      Paint.cross(bm, 3, 3, 2, c1)
      ret.push(bm)
      return ret
    end

    def reset_look(p)
      p.family  = rand(4)   # Flake size
      p.bitmap  = @bitmaps[p.family]
      p.opacity = rand(120) + 100
      p.phase   = rand(80)  # Sway
    end

    def spawn(p)
      reset_look(p)
      p.x = spawn_x
      p.y = random_y
    end

    def update_particle(p)
      p.y += FALL_SPEED[p.family]
      range = SWAY_RANGE[p.family]
      p.phase = (p.phase + 1) % 80
      if p.phase < range
        p.x -= 1
      elsif p.phase >= 80 - range
        p.x += 1
      end
      p.opacity -= 3
      # Wrap around the camera
      wrapped = p.opacity <= 0
      if p.y > @cam_y + Graphics.height + p.height
        p.y = @cam_y - p.height - rand(20)
        wrapped = true
      elsif p.y < @cam_y - p.height - 30
        p.y = random_y
        wrapped = true
      end
      if p.x < @cam_x - SPAWN_PAD || p.x > @cam_x + Graphics.width + SPAWN_PAD
        p.x = spawn_x
        wrapped = true
      end
      reset_look(p) if wrapped
    end
  end

  override_weather(:Snow, layer: SnowLayer)
end
