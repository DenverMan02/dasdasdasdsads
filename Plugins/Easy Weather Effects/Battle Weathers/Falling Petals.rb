#===============================================================================
# Falling Petals                                                [BATTLE WEATHER]
# Spinning crimson/rose/blue petals drifting down.
# Battle: messages only.
#===============================================================================
module CustomWeather
  class FallingPetalsLayer < ParticleLayer
    COUNT = 290

    PALETTES = [   # [core, highlight, shadow, vein]
      [Color.new(185,  45,  45, 225), Color.new(230, 105,  90, 205), Color.new(110,  10,  10, 215), Color.new(210,  80,  70, 185)],   # Crimson
      [Color.new(215, 110, 130, 215), Color.new(248, 178, 190, 205), Color.new(155,  60,  80, 200), Color.new(235, 145, 162, 185)],   # Rose
      [Color.new(100, 140, 195, 215), Color.new(160, 200, 238, 205), Color.new( 50,  80, 140, 205), Color.new(130, 168, 215, 185)]    # Blue
    ]

    # [width, height, rows]; each row is [y, x, width].
    SHAPES = [
      [10, 8,  [[0, 3, 4], [1, 2, 6], [2, 1, 8], [3, 1, 8], [4, 2, 6], [5, 3, 4], [6, 4, 2], [7, 4, 1]]],
      [6,  9,  [[0, 2, 2], [1, 1, 4], [2, 0, 6], [3, 0, 6], [4, 0, 6], [5, 1, 4], [6, 2, 2], [7, 2, 2], [8, 2, 1]]],
      [8,  9,  [[0, 2, 4], [1, 1, 6], [2, 0, 8], [3, 0, 8], [4, 1, 6], [5, 2, 4], [6, 3, 3], [7, 3, 2], [8, 3, 1]]],
      [7,  7,  [[0, 2, 3], [1, 1, 5], [2, 0, 7], [3, 0, 7], [4, 1, 5], [5, 3, 2], [6, 3, 1]]],
      [5,  10, [[0, 1, 3], [1, 0, 5], [2, 0, 5], [3, 0, 5], [4, 0, 5], [5, 0, 5], [6, 1, 3], [7, 1, 3], [8, 1, 2], [9, 2, 1]]]
    ]

    def self.build_bitmaps
      ret = []
      PALETTES.each do |core, highlight, shadow, vein|
        SHAPES.each do |w, h, rows|
          bm = Bitmap.new(w, h)
          rows.each do |y, x, rw|
            bm.fill_rect(x, y, rw, 1, core)
            if rw > 1   # Shaded edges
              bm.set_pixel(x, y, shadow)
              bm.set_pixel(x + rw - 1, y, shadow)
            end
            next if y >= h / 2   # Highlights on the top half
            bm.set_pixel(x + 1, y, highlight) if rw > 3
            bm.set_pixel(x + rw - 2, y, highlight) if rw > 4
          end
          rows.each { |y, x, rw| bm.set_pixel(x + (rw / 2), y, vein) if rw >= 2 }   # Centre vein
          ret.push(bm)
        end
      end
      return ret
    end

    def reset_look(p)
      p.bitmap        = random_bitmap
      p.sprite.ox     = p.width / 2
      p.sprite.oy     = p.height / 2
      p.sprite.angle  = rand(360)
      p.angle         = p.sprite.angle.to_f
      p.spin          = (rand(30) - 15) * 0.1
      p.opacity       = rand(170) + 50
      p.speed         = rand(2) + 1   # 1 = half speed, 2 = full speed
      p.phase         = rand(140)     # Sway
      p.phase2        = rand(60)      # Opacity wobble
    end

    def spawn(p)
      reset_look(p)
      p.x = spawn_x
      p.y = random_y
    end

    def update_particle(p)
      p.y += 1 if p.speed == 2 || every?(p, 2)
      p.phase = (p.phase + 1) % 140
      p.x -= 1 if p.phase < 35
      p.x += 1 if p.phase >= 105
      p.angle += p.spin
      p.sprite.angle = p.angle.round % 360
      p.phase2 = (p.phase2 + 1) % 60
      p.opacity += (p.phase2 < 30) ? 1 : -1
      # Wrap around the camera
      wrapped = false
      if p.y > @cam_y + Graphics.height + p.height
        p.y = @cam_y - p.height - rand(30)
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

  battle_weather(:FallingPetals,
    layer:    FallingPetalsLayer,
    name:     "Falling Petals",
    tone:     proc { |s| Tone.new(s / 6, -s / 12, -s / 8, 0) },
    messages: { start:    "Colourful petals began to flutter down!",
                continue: "Petals continue to drift gently through the air.",
                end:      "The petals settled on the ground." }
  )
end
