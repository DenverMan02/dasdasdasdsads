#===============================================================================
# Sparkling Ice                                                 [BATTLE WEATHER]
# Tiny pulsing ice glints falling slowly.
# Battle: physical moves deal x0.9 damage (defense x1.1).
#===============================================================================
module CustomWeather
  class SparklingIceLayer < ParticleLayer
    COUNT = 200

    def self.build_bitmaps
      ret = []
      [Color.new(255, 255, 255, 230), Color.new(200, 235, 255, 200)].each do |c|   # 1px dots
        bm = Bitmap.new(1, 1)
        bm.set_pixel(0, 0, c)
        ret.push(bm)
      end
      [Color.new(255, 255, 255, 220), Color.new(180, 220, 255, 190)].each do |c|   # 3px plus
        bm = Bitmap.new(3, 3)
        Paint.cross(bm, 1, 1, 1, c)
        ret.push(bm)
      end
      bm = Bitmap.new(2, 2)                                                        # 2px square
      bm.fill_rect(0, 0, 2, 2, Color.new(220, 245, 255, 210))
      ret.push(bm)
      return ret
    end

    def spawn(p, opacity = rand(200) + 30)
      p.bitmap  = random_bitmap
      p.opacity = opacity
      p.x       = spawn_x
      p.y       = random_y
      p.phase   = rand(120)   # Pulse
    end

    def update_particle(p)
      p.phase = (p.phase + 1) % 120
      p.opacity += if p.phase < 30    then 3
                   elsif p.phase < 60 then -1
                   elsif p.phase < 90 then -3
                   else                    1
                   end
      p.y += 1 if (@frame_count + p.phase) % 4 == 0
      p.x += rand(3) - 1 if @frame_count % 30 == p.phase % 30
      if p.opacity <= 0 || sy(p) > Graphics.height   # Restart above the screen
        spawn(p, rand(60) + 10)
        p.y = @cam_y - p.height
        p.phase = 0
      elsif panned_away_falling?(p)
        spawn(p, rand(60) + 10)
        p.phase = 0
      end
    end
  end

  battle_weather(:SparklingIce,
    layer:        SparklingIceLayer,
    name:         "Sparkling Ice",
    tone:         proc { |s| Tone.new(s / 5, s / 5, s / 3, s / 6) },
    messages:     { start:    "Ice crystals began glittering in the air!",
                    continue: "Tiny ice crystals glitter in the cold air.",
                    end:      "The glittering crystals melted away." },
    defense_mult: proc { |user, target, move| next (move.physicalMove?) ? 1.1 : 1.0 }
  )
end
