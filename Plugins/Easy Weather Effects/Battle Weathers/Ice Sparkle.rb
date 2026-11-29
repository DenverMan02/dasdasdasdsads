#===============================================================================
# Ice Sparkle                                                   [BATTLE WEATHER]
# Near-still ice crystals that occasionally flash bright.
# Battle: messages only.
#===============================================================================
module CustomWeather
  class IceSparkleLayer < ParticleLayer
    COUNT      = 200
    VIEWPORT_Z = 160
    SPRITE_Z   = 800

    DIM_COLOURS = [
      Color.new(200, 230, 255, 140),
      Color.new(220, 240, 255, 120),
      Color.new(180, 210, 255, 100),
      Color.new(240, 248, 255, 130)
    ]
    BRIGHT_COLOURS = [
      Color.new(255, 255, 255, 240),
      Color.new(210, 240, 255, 230),
      Color.new(230, 245, 255, 220)
    ]

    def self.build_bitmaps
      dim = []
      DIM_COLOURS.each do |c|
        bm = Bitmap.new(1, 1)
        bm.set_pixel(0, 0, c)
        dim.push(bm)
        bm = Bitmap.new(3, 3)
        Paint.cross(bm, 1, 1, 1, c)
        dim.push(bm)
      end
      bright = BRIGHT_COLOURS.map do |c|   # Plus with faint corners
        bm = Bitmap.new(3, 3)
        faint = Paint.fade(c, 0.5)
        [[0, 0], [2, 0], [0, 2], [2, 2]].each { |x, y| bm.set_pixel(x, y, faint) }
        Paint.cross(bm, 1, 1, 1, c)
        bm
      end
      return { dim: dim, bright: bright }
    end

    def spawn(p)
      p.bitmap  = random_bitmap(@bitmaps[:dim])
      p.opacity = rand(100) + 60
      p.x       = spawn_x
      p.y       = random_y
      p.timer   = rand(120) + 20   # Frames until the next flash
      p.phase   = rand(200)        # Drift
    end

    def update_particle(p)
      p.phase = (p.phase + 1) % 200
      p.y += 1 if p.phase % 40 == 0
      p.x += 1 if p.phase % 80 == 0
      p.x -= 1 if p.phase == 120
      p.timer -= 1
      if p.timer == 10      # Flash
        p.bitmap  = random_bitmap(@bitmaps[:bright])
        p.opacity = 230
      elsif p.timer == 0    # Back to dim
        p.bitmap  = random_bitmap(@bitmaps[:dim])
        p.opacity = rand(100) + 60
        p.timer   = rand(80) + 40
      end
      p.opacity += rand(5) - 2
      p.opacity = p.opacity.clamp(40, 240)
      # Wrap around the camera
      p.y = @cam_y if p.y > @cam_y + Graphics.height + 2
      p.y = @cam_y + Graphics.height if p.y < @cam_y - 4
      p.x = spawn_x if p.x < @cam_x - 4 || p.x > @cam_x + Graphics.width + 4
    end
  end

  battle_weather(:IceSparkle,
    layer:    IceSparkleLayer,
    name:     "Ice Sparkle",
    tone:     proc { |s| Tone.new(-s / 8, -s / 16, s / 6, s / 10) },
    messages: { start:    "The air filled with glittering ice crystals!",
                continue: "Ice crystals sparkled through the air.",
                end:      "The ice crystals faded away." }
  )
end
