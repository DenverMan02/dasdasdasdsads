#===============================================================================
# Thick Fog                                                   [COSMETIC WEATHER]
# Three parallax layers of soft cloud banks drifting right.
#===============================================================================
module CustomWeather
  class ThickFogLayer < ParticleLayer
    VIEWPORT_Z = 190

    # [key, cloud count, sprite z, speed range]. Nearer layers are bigger,
    # more opaque and faster.
    LAYERS = [
      [:far,  6, 100, 3..5],
      [:mid,  5, 200, 5..8],
      [:near, 4, 300, 9..13]
    ]
    COUNT = LAYERS.sum { |l| l[1] }

    # Each cloud is [width, height, blobs]; each blob is an ellipse [cx, cy, rx, ry].
    CLOUDS = {
      far: [Color.new(240, 245, 250, 100), [
        [160, 55, [[55, 28, 55, 22], [105, 22, 45, 18], [25, 32, 30, 15]]],
        [130, 45, [[50, 22, 50, 18], [95, 18, 35, 14], [20, 28, 25, 12]]],
        [180, 60, [[70, 30, 65, 24], [130, 25, 50, 20], [30, 38, 40, 16]]],
        [110, 40, [[42, 20, 42, 16], [82, 16, 30, 12]]],
        [200, 65, [[80, 32, 70, 26], [145, 28, 60, 22], [30, 40, 40, 17], [170, 40, 35, 15]]],
        [150, 50, [[60, 25, 58, 20], [108, 20, 45, 17], [25, 32, 32, 14]]]
      ]],
      mid: [Color.new(235, 242, 248, 140), [
        [220, 80, [[85, 40, 80, 32], [160, 34, 65, 26], [35, 50, 50, 20], [185, 52, 40, 18]]],
        [190, 70, [[75, 35, 72, 28], [140, 30, 58, 24], [30, 44, 42, 18]]],
        [260, 90, [[100, 45, 90, 36], [185, 38, 80, 30], [40, 58, 55, 22], [220, 58, 50, 20]]],
        [170, 65, [[65, 32, 62, 25], [120, 28, 52, 21], [28, 40, 38, 16]]],
        [240, 85, [[95, 42, 85, 34], [175, 36, 70, 28], [38, 55, 52, 21], [200, 55, 45, 19]]]
      ]],
      near: [Color.new(230, 238, 245, 180), [
        [310, 110, [[120, 55, 110, 44], [230, 46, 90, 36], [50, 70, 65, 26], [265, 70, 55, 22], [80, 80, 50, 20]]],
        [280, 100, [[110, 50, 100, 40], [210, 42, 85, 34], [45, 64, 60, 24], [245, 64, 50, 20]]],
        [350, 120, [[135, 60, 120, 48], [260, 50, 100, 40], [55, 76, 70, 28], [295, 76, 60, 24], [90, 88, 55, 22]]],
        [300, 105, [[115, 52, 105, 42], [220, 44, 88, 35], [48, 66, 62, 25], [252, 66, 52, 21]]]
      ]]
    }

    def self.build_bitmaps
      ret = {}
      CLOUDS.each do |key, (color, clouds)|
        ret[key] = clouds.map { |w, h, blobs| draw_cloud(w, h, color, blobs) }
      end
      return ret
    end

    # Each blob is drawn as three nested ellipses of increasing opacity.
    def self.draw_cloud(w, h, color, blobs)
      bm = Bitmap.new(w, h)
      blobs.each do |cx, cy, rx, ry|
        [[1.00, 0.35], [0.70, 0.65], [0.40, 1.00]].each do |size, alpha|
          c = Color.new(color.red, color.green, color.blue, (color.alpha * alpha).round)
          Paint.ellipse(bm, cx, cy, (rx * size).round, (ry * size).round, c)
        end
      end
      return bm
    end

    def layer_for(index)
      LAYERS.each do |key, count, z, speeds|
        return [key, z, speeds] if index < count
        index -= count
      end
    end

    def spawn(p)
      key, z, speeds = layer_for(p.index)
      p.pool     = @bitmaps[key]
      p.bitmap   = random_bitmap(p.pool)
      p.sprite.z = z
      p.speed    = rand(speeds)
      p.phase    = rand(200)   # Vertical drift/opacity cycle
      p.opacity  = rand(80) + 120
      p.x        = @cam_x + rand(Graphics.width + p.width) - p.width
      p.y        = random_y - (p.height / 2)
    end

    # Pixels moved this frame for a given speed value.
    def step(p)
      fc = @frame_count
      ret = case p.speed
            when 3 then (every?(p, 2)) ? 1 : 0
            when 4 then (fc % 3 != 0) ? 1 : 0
            else        1
            end
      case p.speed
      when 6      then ret += 1 if every?(p, 2)
      when 7      then ret += 1 if every?(p, 3)
      when 8      then ret += 1
      when 9      then ret += (fc % 3 == 0) ? 2 : 1
      when 10     then ret += 2
      when 11..20 then ret += p.speed - 7
      end
      return ret
    end

    def update_particle(p)
      p.x += step(p)
      p.phase = (p.phase + 1) % 200
      p.y -= 1 if p.phase < 50 && p.phase % 4 == 0
      p.y += 1 if p.phase >= 150 && p.phase % 4 == 0
      p.opacity += (p.phase < 100) ? 1 : -1
      p.opacity = p.opacity.clamp(80, 220)
      if sx(p) > Graphics.width + p.width + 20 || off_top?(p) || off_bottom?(p)
        p.bitmap  = random_bitmap(p.pool)   # Restart off the left edge
        p.x       = @cam_x - p.width - rand(60)
        p.y       = random_y - (p.height / 2)
        p.opacity = rand(60) + 100
        p.phase   = rand(200)
      end
    end
  end

  cosmetic_weather(:ThickFog,
    layer:    ThickFogLayer,
    category: :Fog,
    tone:     proc { |s| Tone.new(-s / 10, -s / 12, -s / 8, s / 4) }
  )
end
